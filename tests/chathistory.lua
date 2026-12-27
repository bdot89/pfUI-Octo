-- pfUI Octo: chat history (modules/chat-history.lua) and its place in the whisper window (chat-whispers.lua),
-- run by tests\run.lua.
local ok = octo_ok
local CH = pfUI.chatHistory
ok(CH and CH.Add and CH.Prune and CH.People and CH.Lines, "chat history loaded (pfUI.chatHistory)")
if not CH then return end
local S = pfUI_config.chat.history
ok(S and S.days == "30" and S.max == "4000" and S.guild == "1" and S.say == "0", "defaults (C.chat.history): 30 days, say off")

local keep = { time = rawget(_G, "time"), date = rawget(_G, "date") }
local wall = 1795564800 + 10 * 3600
_G.time = function(t) if t then return keep.time(t) end return wall end
_G.date = os.date
local was, was2 = pfUI_cache.chathistory, pfUI_cache.octochat
pfUI_cache.chathistory = nil
pfUI_cache.octochat = nil

-- a line packs into one string and back, tabs in the text made safe
local line = CH.Pack(wall, "Thrall", "hello\tthere")
local t, who, text = CH.Unpack(line)
ok(t == wall and who == "Thrall" and text == "hello there", "a line in one string and back")

-- events: whispers both ways, guild, a raid warning; say is off
CH.OnEvent("CHAT_MSG_WHISPER", "bid 50", "Bidwell")
CH.OnEvent("CHAT_MSG_WHISPER_INFORM", "ok", "Bidwell")
CH.OnEvent("CHAT_MSG_GUILD", "raid at 8", "Gm")
CH.OnEvent("CHAT_MSG_RAID_WARNING", "pull in 5", "Lead")
CH.OnEvent("CHAT_MSG_SAY", "hi", "Someone")
local w = CH.Lines("whisper", "Bidwell")
local _, w1 = CH.Unpack(w[1])
local _, w2 = CH.Unpack(w[2])
ok(table.getn(w) == 2 and w1 == "<Bidwell" and w2 == ">Bidwell", "whispers kept both ways, per person")
local _, _, g = CH.Unpack(CH.Lines("guild")[1])
ok(g == "raid at 8", "guild kept")
local _, _, rw = CH.Unpack(CH.Lines("raid")[1])
ok(rw == "[Warning] pull in 5", "raid warnings kept in the raid history, marked")
ok(table.getn(CH.Lines("say")) == 0, "say is not kept unless switched on")
S.say = "1"
CH.OnEvent("CHAT_MSG_YELL", "for the horde", "Grunt")
local _, _, y = CH.Unpack(CH.Lines("say")[1])
ok(y == "[Yell] for the horde", "yells go with say when it is on")
S.say = "0"

-- people, newest first
wall = wall + 600
CH.OnEvent("CHAT_MSG_WHISPER", "hey", "Thrall")
local people = CH.People()
ok(people[1].name == "Thrall" and people[2].name == "Bidwell" and people[2].n == 2, "old whispers: newest person first")

-- 30 days, then gone; caps
CH.Add("guild", "Old", "long ago", wall - 40 * 86400)
CH.Prune()
local old = false
for _, l in ipairs(CH.Lines("guild")) do local _, _, x = CH.Unpack(l) if x == "long ago" then old = true end end
ok(not old and table.getn(CH.Lines("guild")) == 1, "lines older than 30 days go at login")
S.max = "500"
for i = 1, 600 do CH.Add("guild", "Spam", "line " .. i) end
CH.Prune()
local _, _, last = CH.Unpack(CH.Lines("guild")[table.getn(CH.Lines("guild"))])
ok(table.getn(CH.Lines("guild")) == 500 and last == "line 600", "a channel keeps at most its cap, the newest")
S.max = "4000"
S.enable = "0"
CH.Add("guild", "X", "not kept")
local _, _, l2 = CH.Unpack(CH.Lines("guild")[table.getn(CH.Lines("guild"))])
ok(l2 == "line 600", "history off: nothing new is kept")
S.enable = "1"

-- the whisper window: channel pages, old whispers, the list arrow
local WH = pfUI.whispers
ok(WH and WH.OpenChannel and WH.HistoryMenu and WH.ApplyList, "whisper window has channels, old whispers and the list arrow")
if WH and WH.OpenChannel then
  local good, err = pcall(WH.OpenChannel, "guild")
  ok(good, "a channel page opens" .. (good and "" or (": " .. tostring(err))))
  local c = WH.windows["#guild"]
  ok(c and c.chan and c.chan.key == "guild" and WH.active == "#guild", "the guild page is picked")
  local sent
  local env = getfenv(WH.Send)
  local keepSend, keepEnv = rawget(_G, "SendChatMessage"), rawget(env, "SendChatMessage")
  local fake = function(msg, kind) sent = kind .. ":" .. msg end
  _G.SendChatMessage = fake
  rawset(env, "SendChatMessage", fake)
  WH.Send("#guild", "hello guild")
  ok(sent == "GUILD:hello guild", "the box talks in the picked channel")
  _G.SendChatMessage = keepSend
  rawset(env, "SendChatMessage", keepEnv)
  -- a new guild line goes in while the page is made, counted when you look elsewhere
  local total = WH.Unread()
  CH.OnEvent("CHAT_MSG_GUILD", "new line", "Gm")
  ok(WH.Unread() == total, "channel lines never count as unread whispers (no pulsing)")
  local good2, err2 = pcall(WH.HistoryMenu, WH.hub and WH.hub.hist or UIParent)
  ok(good2, "the old whispers menu opens" .. (good2 and "" or (": " .. tostring(err2))))
  if WH.menu then
    local open1 = WH.menu:IsShown()
    WH.HistoryMenu(WH.hub and WH.hub.hist or UIParent)
    ok(open1 and not WH.menu:IsShown(), "clicking History again shuts the menu")
  end
  local H = WH.hub
  if H then
    -- (on a whisper's page: a channel's page has no people list at all)
    WH.Open("Bidwell", true)
    pfUI_config.chat.whisper.listhidden = "1"
    WH.ApplyList()
    ok(not H.list:IsShown(), "the arrow hides the list")
    pfUI_config.chat.whisper.listhidden = "0"
    WH.ApplyList()
    ok(H.list:IsShown(), "and brings it back")
  end
  -- an old conversation opens with its whole history
  WH.Open("Bidwell", true)
  local bc = WH.windows.Bidwell
  ok(bc and bc.day, "an old whisper opens with its kept lines and day dividers")
  WH.CloseAll()
  -- (23 Dec 2026) an evening of whispers: closed windows are used again, the tabs never pile up
  do
    for i = 1, 5 do WH.Add("Passing" .. i, "in", "hi " .. i) WH.Close("Passing" .. i) end
    local n = table.getn(Mock.frames)
    for i = 6, 60 do WH.Add("Passing" .. i, "in", "hi " .. i) WH.Close("Passing" .. i) end
    ok(table.getn(Mock.frames) == n, "60 people, closed after: no new windows (" .. table.getn(Mock.frames) - n .. ")")
    local c = WH.windows.Passing60
    ok(c and c.who == "Passing60" and c.tab.who == "Passing60" and c.tab.x.who == "Passing60" and not WH.windows.Passing50, "the window is that person's now")
    WH.CloseAll()
    for i = 1, 60 do WH.Add("Open" .. i, "in", "hi") WH.Seen(WH.windows["Open" .. i]) end
    local open = 0
    for _, w in pairs(WH.windows) do if w.open and not w.chan then open = open + 1 end end
    ok(open <= WH.MAXOPEN + 1, "read ones close by themselves over " .. WH.MAXOPEN .. " (" .. open .. ")")
    WH.CloseAll()
    for i = 1, 60 do WH.Add("Unread" .. i, "in", "hi") end
    local got = 0
    for i = 1, 60 do if WH.windows["Unread" .. i] then got = got + 1 end end
    ok(got == 60, "one you have not read is never closed (" .. got .. ")")
    WH.CloseAll()
  end
end

-- NEW STYLE (chat-bar.lua): the chat does not start in the mock, so a stand-in left chat with its tab strip,
-- and the bar's module started again on it
if WH and WH.Embed and pfUI.module and pfUI.module["chat-bar"] then
  local hadChat = pfUI.chat
  pfUI.chat = pfUI.chat or {}
  local hadLeft = pfUI.chat.left
  local left = CreateFrame("Frame", "pfChatLeftTest", UIParent)
  left:SetWidth(400) left:SetHeight(180)
  left.panelTop = CreateFrame("Frame", nil, left)
  left.panelTop:SetHeight(18)
  left.panelTop:SetPoint("TOPLEFT", left, "TOPLEFT", 2, -2)
  left.panelTop:SetPoint("TOPRIGHT", left, "TOPRIGHT", -2, -2)
  pfUI.chat.left = left
  local styleWas = pfUI_config.chat.style
  pfUI_config.chat.style = "new"
  local started, serr = pcall(pfUI.module["chat-bar"])
  ok(started and pfUI.chatBar and pfUI.chatBar.Apply, "the new chat bar starts" .. (started and "" or (": " .. tostring(serr))))
  local CB = pfUI.chatBar
  if started and CB then
    CB.Apply()
    ok(CB.bar:IsShown() and WH.embedded, "NEW STYLE: the bar is on the chat and the whisper window sits inside it")
    -- (5 Dec 2026) the same bar on the right chat, every layout
    do
      local hadRight, rightWas = pfUI.chat.right, pfUI_config.chat.right and pfUI_config.chat.right.enable
      pfUI.chat.right = pfUI.chat.right or CreateFrame("Frame", "pfChatRightTest", UIParent)
      pfUI_config.chat.right = pfUI_config.chat.right or {}
      pfUI_config.chat.right.enable = "1"
      pfUI_config.chat.bar.right = "1"
      local layoutWas = pfUI_config.chat.bar.layout
      local rok, rerr = true, nil
      for _, l in ipairs(CB.LAYOUTS or {}) do
        pfUI_config.chat.bar.layout = l.key
        local p, e = pcall(CB.Paint)
        if not p then rok, rerr = false, l.key .. ": " .. tostring(e) end
      end
      ok(rok and CB.RR and CB.RR.bar:IsShown(), "the right chat gets the same bar in every layout" .. (rerr and (" - " .. rerr) or ""))
      pfUI_config.chat.bar.right = "0"
      CB.Paint()
      ok(not CB.RR.bar:IsShown(), "switched off, the right chat's bar goes")
      pfUI_config.chat.bar.layout = layoutWas
      if pfUI_config.chat.right then pfUI_config.chat.right.enable = rightWas end
      pfUI.chat.right = hadRight
    end
    -- (28 Nov 2026) every design at full and no opacity, with fade on, on the bar, the strip and the previews
    local bw = pfUI_config.chat.bar
    local lookWas, fadeWas = bw.look, bw.fade
    ok(CB.DESIGNS and table.getn(CB.DESIGNS) == 10, "ten chat frames")
    local missing
    for _, d in ipairs(CB.DESIGNS or {}) do
      for _, k in ipairs(CB.KEYS) do if bw[d.key .. "_" .. k] == nil then missing = d.key .. "_" .. k end end
    end
    ok(not missing, "every design has its own defaults" .. (missing and (": " .. missing .. " missing") or ""))
    local hadPanel = pfUI.panel
    pfUI.panel = pfUI.panel or {}
    local hadPL = pfUI.panel.left
    if not pfUI.panel.left then
      local pl = CreateFrame("Frame", "pfPanelLeftTest", UIParent)
      pl.backdrop = CreateFrame("Frame", nil, pl)
      pl.left = CreateFrame("Button", nil, pl)
      pl.left.text = pl.left:CreateFontString(nil, "OVERLAY")
      pfUI.panel.left = pl
    end
    local pvRow = CreateFrame("Frame", nil, UIParent)
    local pv = CB.Preview(pvRow, 460, 112)
    -- (28 Nov 2026) five layouts x six frames, folded and not, every icon style, on the real chat and the previews
    ok(CB.LAYOUTS and table.getn(CB.LAYOUTS) == 9, "nine chat layouts")
    local layoutWas = bw.layout
    local frameWas = {}
    for _, l in ipairs(CB.LAYOUTS or {}) do frameWas[l.key] = bw[l.key .. "_frame"] end
    local bad
    for _, l in ipairs(CB.LAYOUTS or {}) do
      local tileL = CB.Preview(pvRow, 300, 100, { layout = l.key, passive = true, nofade = true, small = true })
      for _, d in ipairs(CB.DESIGNS or {}) do
        local look = d.key
        local tile = CB.Preview(pvRow, 300, 100, { look = look, passive = true, nofade = true, small = true })
        local kept = { bw[look .. "_alpha"], bw[look .. "_stripalpha"], bw[look .. "_icons"] }
        for _, a in ipairs({ "0", "1" }) do
          bw.layout, bw.fade = l.key, "1"
          bw[l.key .. "_frame"] = look
          bw[look .. "_alpha"], bw[look .. "_stripalpha"] = a, a
          bw[look .. "_icons"] = (a == "0") and "glyph" or "game"
          pfUI_config.chat.barfolded = (a == "0") and "1" or "0"
          for _, fn in ipairs({ CB.ApplyLook, pv.Draw, tile.Draw, tileL.Draw }) do
            local okd, derr = pcall(fn)
            if not okd and not bad then bad = l.key .. " / " .. look .. " / opacity " .. a .. ": " .. tostring(derr) end
          end
        end
        bw[look .. "_alpha"], bw[look .. "_stripalpha"], bw[look .. "_icons"] = kept[1], kept[2], kept[3]
      end
    end
    pfUI_config.chat.barfolded = "0"
    ok(not bad, "every layout draws in every frame, folded or not, on the chat and the previews" .. (bad and (" - " .. bad) or ""))
    -- the dock in Glass has round ends; the rail stands outside the chat; folder tabs stand on it
    bw.layout, bw.dock_frame = "dock", "glass"
    CB.ApplyLook()
    ok(CB.bar.round and CB.bar.capA:IsShown(), "Glass dock: round ends")
    bw.layout = "rail"
    CB.ApplyLook()
    local rp = CB.bar.points and CB.bar.points[1]
    local sides = { TOPRIGHT = 1, TOPLEFT = 1, BOTTOMRIGHT = 1, BOTTOMLEFT = 1 }
    ok(rp and rp[2] == left and sides[rp[3]] and rp[1] ~= rp[3], "Side rail: outside the chat's edge")
    -- (28 Nov 2026, user: the Slim rail "only has the guild tab") a short chat: the column grows up past its top and
    -- every channel shows; with growing off, the rest go behind #
    local histWas = {}
    for _, k in ipairs({ "guild", "officer", "party", "raid", "bg" }) do histWas[k] = pfUI_config.chat.history[k] pfUI_config.chat.history[k] = "1" end
    local lh, gt, gb = pfUI_config.chat.left.height, left.GetTop, left.GetBottom
    left.GetTop, left.GetBottom = function() return nil end, function() return nil end
    left.GetHeight = function() return 100 end
    pfUI_config.chat.left.height = "100"
    bw.layout = "slim"
    -- (28 Nov 2026, user: "they should only ever be as tall as the chat unless they purposley change it") as it comes:
    -- no growing; the channels that fit turn with the wheel / a right-click
    bw.railgrow = "0"
    CB.ApplyLook()
    local sp = CB.bar.points and CB.bar.points[1]
    ok(sp and not string.find(sp[1], "BOTTOM", 1, true), "Slim rail: as tall as the chat (anchored at its top)")
    local function Shown()
      local list = {}
      for _, x in ipairs(CB.chanBtns) do if x:IsShown() then table.insert(list, x.histKind.key) end end
      return list
    end
    local before = Shown()
    ok(table.getn(before) < 5 and (CB.R.chanFit or 0) == table.getn(before), "a short chat: as many channels as fit (" .. table.getn(before) .. ")")
    if table.getn(before) > 0 then
      CB.TurnChannels(1)
      local after = Shown()
      ok(after[1] ~= before[1], "the wheel / a right-click turns to the next channel (" .. tostring(before[1]) .. " -> " .. tostring(after[1]) .. ")")
      CB.R.chanOff = 0
    end
    bw.railgrow = "1"
    CB.ApplyLook()
    local shownC = table.getn(Shown())
    sp = CB.bar.points and CB.bar.points[1]
    ok(shownC >= 5 and sp and string.find(sp[1], "BOTTOM", 1, true), "growing switched on: up past the chat, every channel (" .. shownC .. ")")
    bw.railgrow = "0"
    -- (28 Nov 2026, in game: the tiles' columns grew out over the options window) a preview never grows
    bw.railgrow = "1"
    for _, lk in ipairs({ "rail", "slim", "sidebar" }) do
      local tp = CB.Preview(UIParent, 200, 88, { layout = lk, passive = true, nofade = true, small = true })
      local th = tp.inst.bar:GetHeight() or 999
      ok(th > 0 and not string.find((tp.inst.bar.points and tp.inst.bar.points[1] and tp.inst.bar.points[1][1]) or "", "BOTTOM", 1, true),
        lk .. " tile: the column never grows out of its picture")
    end
    bw.railgrow = "1"
    -- the raid chat button, channel buttons on / off, the # menu option, full words
    ok(CB.btns.raid:IsShown() == CB.realState.RaidAvail(), "the raid chat button shows when our raid chat is there")
    bw.layout = "bar"
    local lw0, gl0 = pfUI_config.chat.left.width, left.GetLeft
    left.GetLeft = function() return nil end
    pfUI_config.chat.left.width = "1400"
    bw.show_officer = "0"
    CB.ApplyLook()
    ok(not CB.btns["#officer"]:IsShown() and CB.btns["#guild"]:IsShown(), "a channel button off in What the chat shows")
    bw.show_officer = "1"
    bw.chanlabels = "word"
    CB.ApplyLook()
    ok(string.find(CB.btns["#guild"].text:GetText() or "", "Guild", 1, true), "channel names as full words")
    bw.chanlabels = "letter"
    bw.bar_chanmenu = "1"
    CB.ApplyLook()
    ok(CB.btns.chanmenu:IsShown() and not CB.btns["#guild"]:IsShown(), "Channels in a # menu: one # button, tidier")
    bw.bar_chanmenu = "0"
    pfUI_config.chat.left.height, left.GetTop, left.GetBottom, left.GetHeight = lh, gt, gb, nil
    pfUI_config.chat.left.width, left.GetLeft = lw0, gl0
    for k, v in pairs(histWas) do pfUI_config.chat.history[k] = v end
    bw.layout = "folder"
    CB.ApplyLook()
    local fp = CB.bar.points and CB.bar.points[1]
    ok(fp and fp[2] == left and fp[1] == "BOTTOMLEFT" and fp[3] == "TOPLEFT", "Folder tabs: standing on the chat's top edge")
    -- text styles keep colour codes working
    ok(CB.Case("Whispers |cff66ff663|r", "upper") == "WHISPERS |cff66ff663|r", "CAPITALS keep colour codes")
    ok(CB.Case("Ab", "spaced") == "A B", "S P A C E D")
    -- a frame keeps its own settings; Reset puts them back
    bw.layout = "bar"
    bw.bar_frame = "glass"
    CB.Set("fontsize", "16")
    ok(bw.glass_fontsize == "16" and bw.hd_fontsize ~= "16", "a frame's setting is its own")
    CB.ResetLook("glass")
    ok(bw.glass_fontsize == pfUI.ConfigDefault(bw, "glass_fontsize"), "Reset this frame puts its settings back")
    CB.SetLook("hd")
    ok(bw.bar_frame == "hd" and CB.Look() == "hd" and CB.btns.chat.px, "a frame picked for the layout in use; HD snaps to real pixels")
    ok(CB.btns.chat.isGlyph, "HD: our line icons")
    ok(type(CB.Busy()) == "boolean", "fade: busy or idle is known")
    -- the strips' words (Panels tab): capitals through the panel module's own SetText
    local pn = pfUI_config.panel
    local caseWas = pn.otcase
    pn.otcase = "upper"
    CB.ApplyStrip()
    local stext = pfUI.panel.left.left.text
    stext:SetText("Guild: 10")
    ok(stext:GetText() == "GUILD: 10", "Panels: the strip's words in capitals (" .. tostring(stext:GetText()) .. ")")
    -- (28 Nov 2026) label / value colours; words with their own colour codes are left alone
    pn.otcase, pn.otlabel, pn.otvalue = "normal", ".5,.5,.5,1", "1,1,1,1"
    ok(CB.StripWords("Guild: 10") == "|cff808080Guild:|r |cffffffff10|r", "Panels: label and value colours (" .. tostring(CB.StripWords("Guild: 10")) .. ")")
    ok(string.find(CB.StripWords("100% Armor"), "|cffffffff100%|cff808080", 1, true), "Panels: the number in a label-less word is the value")
    ok(CB.StripWords("|cff00ff0060|r fps") == "|cff00ff0060|r fps", "Panels: words UpsiUI colours itself keep their colours")
    pn.otglow = "soft"
    CB.ApplyStrip()
    stext:SetText("Guild: 10")
    ok(stext.cbGhost and stext.cbGhost:IsShown() and stext.cbGhost:GetText() == "Guild: 10", "Panels: the words' glow copies them")
    pn.otlabel, pn.otvalue, pn.otglow = "", "", "0"
    CB.ApplyStrip()
    -- the chat's background: one colour and opacity, live, "My own colours" turned on by it
    local G = pfUI_config.chat.global
    local bgWas, cbgWas, bdWas = G.background, G.custombg, G.border
    G.custombg = "0"
    CB.SetChatBG(nil, nil, nil, .25)
    local _, _, _, ba = CB.ChatBG()
    ok(G.custombg == "1" and math.abs(ba - .25) < .01, "Chat window: the opacity slider takes at once (" .. tostring(ba) .. ")")
    G.background, G.custombg, G.border = bgWas, cbgWas, bdWas
    -- alerts: a new whisper runs the chosen effect on the button
    local alertWas = bw.alert
    for _, style in ipairs({ "pulse", "glow", "shine", "flash", "none" }) do
      bw.alert = style
      local okA, aerr = pcall(function() CB.Draw(CB.R) CB.Animate(CB.R, 12.3) end)
      ok(okA, "alert " .. style .. " runs" .. (okA and "" or (": " .. tostring(aerr))))
    end
    bw.alert = alertWas
    -- a narrow chat: the row squeezes (no carets, icons, a count badge) instead of overlapping
    local lw = pfUI_config.chat.left.width
    local gl = left.GetLeft
    left.GetLeft = function() return nil end
    pfUI_config.chat.left.width = "150"
    CB.Draw(CB.R)
    ok((CB.R.level or 0) > 0, "a narrow chat squeezes the row (level " .. tostring(CB.R.level) .. ")")
    pfUI_config.chat.left.width = lw
    left.GetLeft = gl
    CB.Draw(CB.R)
    pn.otcase = caseWas
    bw.layout, bw.look, bw.fade = layoutWas, lookWas, fadeWas
    for k, v in pairs(frameWas) do bw[k .. "_frame"] = v end
    CB.ApplyLook()
    pfUI.panel.left = hadPL
    if not hadPanel then pfUI.panel = nil end
    -- (24 Nov 2026, user: "when the bar first loads up you have to minimize it and bring it back out to show the channels")
    -- straight after it loads, with no size from the game yet, every kept channel is there
    -- (at login the game has not laid the bar out: no edges yet - the room comes from the chat panel's set width.
    -- The mock counts colour codes as letters, so its labels measure far wider than in game: a wide chat here.)
    local barLeft, chatLeft, widthWas = CB.bar.GetLeft, left.GetLeft, pfUI_config.chat.left.width
    CB.bar.GetLeft = function() return nil end
    left.GetLeft = function() return nil end
    pfUI_config.chat.left.width = "1400"
    ok(CB.Width() == 1396, "no size from the game yet: the room is the chat panel's set width (" .. tostring(CB.Width()) .. ")")
    CB.Paint()
    local shownCh = 0
    for _, b in ipairs(CB.chanBtns) do if b:IsShown() then shownCh = shownCh + 1 end end
    ok(shownCh >= 5, "every kept channel shows on the first layout, no folding needed (" .. shownCh .. ")")
    CB.bar.GetLeft, left.GetLeft, pfUI_config.chat.left.width = barLeft, chatLeft, widthWas
    -- ("the text is overlapping") each button hangs on the one before it, so a longer name pushes the rest along
    local wp = CB.btns.whispers.points and CB.btns.whispers.points[1]
    ok(wp and wp[2] == CB.btns.chat and wp[3] == "RIGHT", "Whispers hangs on the chat button's right edge")
    CB.btns.chat:SetLabel("Loot & Spam  v")
    ok(CB.btns.chat:GetWidth() > 60, "a longer chat name makes its button wider")
    left.panelTop:Show()
    ok(not left.panelTop:IsShown(), "the mouse-over tab strip stays away under the bar")
    -- (24 Nov 2026, in game: the view opened under the chat's text) above the chat windows, pinned over the panel
    local p1 = WH.hub.points and WH.hub.points[1]
    local p2 = WH.hub.points and WH.hub.points[2]
    ok(WH.hub:GetFrameStrata() == "MEDIUM" and p1 and (p1[2] == CB.bar or (CB.R and p1[2] == CB.R.room) or p1[2] == left.panelTop or p1[2] == left) and p2 and p2[2] == left
      and not WH.hub:IsShown(), "the view sits above the chat windows, over the chat panel, closed until you open it")
    -- a whisper while you look at your chat: counted on the bar, the chat stays in view
    WH.Add("Quietguy", "in", "psst")
    ok(not WH.hub:IsShown() and WH.windows.Quietguy and WH.windows.Quietguy.unread == 1, "a new whisper waits on the bar (no pop-up)")
    CB.Paint()
    -- (28 Nov 2026: in words, or on a count badge when the row is squeezed - the mock measures labels wide)
    ok(string.find(CB.btns.whispers.text:GetText() or "", "66ff661", 1, true) or CB.btns.whispers.count:GetText() == "1", "the Whispers button counts it")
    -- Whispers: the oldest new one opens in the chat; Chat: back; Chat again: the same conversation (quick toggle)
    -- (5 Dec 2026) Whispers brings up the Whispers page: the new one on top, flagged; its row opens it
    CB.btns.whispers:GetScript("OnClick")()
    local pg = _G.pfWhisperPage
    ok(pg and pg:IsShown() and pg.rows[1].who == "Quietguy" and pg.rows[1].unread, "Whispers shows the page, the new one on top and flagged")
    _G.arg1 = "LeftButton"
    _G.this = pg.rows[1]
    pg.rows[1]:GetScript("OnClick")()
    ok(not pg:IsShown() and WH.hub:IsShown() and WH.active == "Quietguy", "its row opens the new one inside the chat")
    -- (24 Nov 2026, in game: every line faint) the view's own backdrop never above its text: what is in it sits higher
    local hl = WH.hub:GetFrameLevel() or 0
    local ml = WH.windows.Quietguy.msg:GetFrameLevel() or 0
    ok((WH.hub.page:GetFrameLevel() or 0) > hl and ml > hl and (WH.hub.list:GetFrameLevel() or 0) > hl,
      "the conversation's lines and list sit above its own backdrop (" .. hl .. " / " .. ml .. ")")
    -- (24 Nov 2026, in game: the chat's own lines showed through the conversation) a chat window of the panel goes
    -- invisible while a conversation shows, and comes back after
    local keepCF7 = rawget(_G, "ChatFrame7")
    local cf7 = CreateFrame("Frame", nil, left)
    _G.ChatFrame7 = cf7
    WH.CoverChat(true)
    ok(cf7:GetAlpha() == 0, "the chat under an open conversation is out of sight")
    -- (opening Whispers kept every channel on the bar: the person buttons are in the conversation now)
    CB.Paint()
    local stillCh = 0
    for _, b in ipairs(CB.chanBtns) do if b:IsShown() then stillCh = stillCh + 1 end end
    ok(not (CB.btns.invite and CB.btns.invite:IsShown()) and WH.hub.invite:GetParent() == WH.hub, "invite / target / who sit in the conversation, not on the bar")
    WH.CoverChat(false)
    ok(cf7:GetAlpha() == 1, "and back when you return to chat")
    _G.ChatFrame7 = keepCF7
    -- each channel its own colour (B and R were both orange)
    local seenCol, clash = {}, nil
    for _, k in ipairs(pfUI.chatHistory.KINDS) do
      local id = k.color[1] .. "," .. k.color[2] .. "," .. k.color[3]
      if seenCol[id] then clash = k.short .. " = " .. seenCol[id] end
      seenCol[id] = k.short
    end
    ok(not clash, "every channel has its own colour" .. (clash and (" (" .. clash .. ")") or ""))
    _G.this, _G.arg1 = CB.btns.chat, "LeftButton"
    CB.btns.chat:GetScript("OnClick")()
    ok(not WH.hub:IsShown(), "Chat goes back to your chat")
    -- (27 Nov 2026, Javelin: left-click on chat picks a window, right-click = the game's window menu)
    CB.btns.chat:GetScript("OnClick")()
    ok(not WH.hub:IsShown(), "Chat again stays on your chat (no flip back to the conversation)")
    local ddOpened
    local keepTDD, keepDD = _G.ToggleDropDownMenu, _G.ChatFrame1TabDropDown
    _G.ChatFrame1TabDropDown = CreateFrame("Frame", "ChatFrame1TabDropDown")
    _G.ToggleDropDownMenu = function(lvl, val, dd) ddOpened = dd end
    local keepSel = _G.SELECTED_CHAT_FRAME
    _G.SELECTED_CHAT_FRAME = _G.ChatFrame1
    _G.arg1 = "RightButton"
    CB.btns.chat:GetScript("OnClick")()
    _G.arg1 = "LeftButton"
    ok(ddOpened == _G.ChatFrame1TabDropDown, "right-click on chat opens the game's window menu (filters, channels, colours)")
    _G.ToggleDropDownMenu, _G.ChatFrame1TabDropDown, _G.SELECTED_CHAT_FRAME = keepTDD, keepDD, keepSel
    -- a channel button
    CB.btns["#guild"]:GetScript("OnClick")()
    ok(WH.Showing() == "#guild", "G opens guild history in the chat")
    -- (24 Nov 2026, user: "what is this side bar for in guild chat") no people list on a channel's page
    ok(not WH.hub.list:IsShown(), "a channel's page has no people list")
    -- the day picker: Now, then each day the page has, newest first; a day scrolls back to its divider
    local gc = WH.windows["#guild"]
    ok(gc.days and table.getn(gc.days) >= 1 and gc.count and gc.count > 0, "the guild page knows its days (" .. table.getn(gc.days or {}) .. ")")
    local opts = WH.DaysMenu(WH.hub.days)
    ok(opts and opts[1].key == 0 and table.getn(opts) == table.getn(gc.days) + 1, "Days: Now, then every day")
    if WH.dmenu then WH.dmenu:Hide() end
    local ups, bottom = 0, false
    local keepUp, keepBottom = gc.msg.ScrollUp, gc.msg.ScrollToBottom
    gc.msg.ScrollUp = function() ups = ups + 1 end
    gc.msg.ScrollToBottom = function() bottom = true end
    local first = gc.days[1]
    WH.JumpDay(gc, first)
    ok(bottom and ups == gc.count - first.at, "picking a day scrolls back to its first line (" .. ups .. ")")
    -- Shift + wheel down: the newest line
    bottom = false
    local keepShift = rawget(_G, "IsShiftKeyDown")
    _G.IsShiftKeyDown = function() return true end
    _G.this, _G.arg1 = gc.msg, -1
    gc.msg:GetScript("OnMouseWheel")()
    ok(bottom, "Shift + wheel down jumps to the newest line")
    _G.IsShiftKeyDown = keepShift
    gc.msg.ScrollUp, gc.msg.ScrollToBottom = keepUp, keepBottom
    CB.btns["#guild"]:GetScript("OnClick")()
    ok(not WH.hub:IsShown(), "G again: back to chat")
    -- the chat panel hidden (the panel arrow, Blizzard's chat): the view goes with it
    CB.btns["#guild"]:GetScript("OnClick")()
    left:Hide()
    local hideScript = left:GetScript("OnHide")
    if hideScript then hideScript() end
    ok(not WH.hub:IsShown(), "the chat panel hidden: the view goes too")
    left:Show()
    -- fold the bar
    pfUI_config.chat.barfolded = "1"
    CB.Layout()
    ok(CB.btns.fold:IsShown() and not CB.btns.whispers:IsShown(), "< folds the bar to one small arrow")
    pfUI_config.chat.barfolded = "0"
    -- (10 Dec 2026, dennis) the floating window as an option with the new chat
    do
      local ws = pfUI_config.chat.whisper
      local px, py = ws.x, ws.y
      ws.x, ws.y = "", ""
      ws.place = "float"
      WH.ApplyPlace()
      ok(CB.bar:IsShown() and not WH.embedded, "Floating: the new chat bar stays, the whisper window leaves the chat")
      WH.Add("Floaty", "in", "hello")
      local _, rel, rp = WH.hub:GetPoint(1)
      ok(WH.hub:IsShown() and rel == left and rp == "TOPLEFT" and WH.hub.bar:IsShown(), "a new whisper opens it above the chat, with its own bar")
      ok(WH.hub:GetFrameStrata() == "MEDIUM" and WH.hub.days:GetFrameStrata() == "MEDIUM" and WH.hub._toplevel, "it is under open bags, not mixed with them (27 Dec 2026, Lobo)")
      ok(not WH.covered and not CB.realState.Showing(), "the chat under it is not covered, its title stays")
      WH.Seen(WH.windows.Floaty)
      CB.btns.whispers:GetScript("OnClick")()
      ok(not WH.hub:IsShown(), "the Whispers button shuts it")
      CB.btns.whispers:GetScript("OnClick")()
      ok(WH.hub:IsShown(), "and opens it again")
      CB.ShowChat()
      ok(WH.hub:IsShown(), "picking a chat window leaves it open")
      ws.place = "chat"
      WH.ApplyPlace()
      ok(WH.embedded, "Inside the chat: back in it")
      ok(not WH.hub._toplevel, "...and no window of its own any more")
      WH.Close("Floaty")
      WH.HideView()
      ws.x, ws.y = px, py
    end
    -- (10 Dec 2026, dennis: the conversation's buttons lay on the chat bar) no layout puts them on a row the bar is in
    do
      local lay = pfUI_config.chat.bar.layout
      WH.Add("Rowguy", "in", "hi")
      for _, l in ipairs(CB.LAYOUTS) do
        CB.SetLayout(l.key)
        WH.Open("Rowguy")
        CB.Paint()
        local own = CB.L[l.key].place == "inside"
        local at = CB.R.cv.who.points and CB.R.cv.who.points[1]
        local top = WH.hub.points[1]
        for _, p in ipairs(WH.hub.points) do if p[1] == "TOPLEFT" then top = p end end
        ok(CB.R.cv.who:IsShown() and at[2] == (own and CB.R.cvRow or CB.R.room) and top[5] == (own and -2 - CB.H or -1),
          l.key .. ": the conversation's buttons have " .. (own and "a row under the bar, the conversation below it" or "the top row"))
        WH.HideView()
        CB.Paint()
        ok((WH.drop or 0) == 0 and not CB.R.cv.who:IsShown(), l.key .. ": back to chat, the row goes")
      end
      WH.Close("Rowguy")
      CB.SetLayout(lay or "bar")
    end
    -- (20 Dec 2026, Antimuggles' video) the part "Whisper Window" off, as on every new character: the new chat shows
    -- all the same, whispers come in it; on the old chat the part stays off
    local disWas, modeWas = pfUI_config.disabled["chat-whispers"], pfUI_config.chat.whisper.mode
    pfUI_config.disabled["chat-whispers"], pfUI_config.chat.whisper.mode = "1", "window"
    CB.SetStyle("old")
    ok(not CB.bar:IsShown() and WH.Quiet(), "part off, old chat: no whisper window")
    WH.OnEvent("CHAT_MSG_WHISPER", "hello there", "Quietone")
    ok(not WH.windows["Quietone"], "and a whisper opens nothing")
    CB.SetStyle("new")
    ok(CB.On() and CB.bar:IsShown() and not WH.Quiet(), "part off, a design picked: the new chat is on the screen")
    WH.OnEvent("CHAT_MSG_WHISPER", "hello there", "Quietone")
    ok(WH.windows["Quietone"], "and whispers come in it")
    WH.Close("Quietone")
    pfUI_config.disabled["chat-whispers"], pfUI_config.chat.whisper.mode = disWas, modeWas
    local src = io.open(octo_dir .. "/pfUI.lua", "r")
    local code = src:read("*a")
    src:close()
    ok(string.find(code, 'if m == "chat-whispers" or not', 1, true), "the whisper module is started with its part off")
    -- OLD CHAT: all of it back as it was
    CB.SetStyle("old")
    ok(not CB.bar:IsShown() and not WH.embedded and WH.hub:GetParent() ~= left, "OLD CHAT: the bar goes, the window floats again")
    left.panelTop:Show()
    ok(left.panelTop:IsShown(), "and the tab strip works as before")
    WH.CloseAll()
  end
  pfUI_config.chat.style = styleWas
  pfUI.chat.left = hadLeft
  if not hadChat then pfUI.chat = nil end
end

-- (24 Nov 2026) Old chat / New style in the strip at the top of the Chat pages, beside Chat and Panels
do
  local O = pfUI.octoui and pfUI.octoui.Options
  if O and O.frame and O.SWAPEXTRA and O.SWAPEXTRA["Chat & Panels"] then
    local styleWas = pfUI_config.chat.style
    pfUI.gui:Show()
    local good, err = pcall(function() O:Open("chwindows") end)
    local E = O.swap and O.swap.extra
    ok(good and E and E.def and E.btns[1] and E.btns[1]:IsShown() and E.btns[2]:IsShown()
      and E.btns[2].label:GetText() == "New", "the Chat pages' strip offers Old / New" .. (good and "" or (": " .. tostring(err))))
    -- (28 Nov 2026, user: "the 3 tabs at the top make little sense now i want old and new toggle") only that
    local parts = 0
    for _, part in ipairs(O.swap and O.swap.parts or {}) do if part.octo:IsShown() then parts = parts + 1 end end
    ok(parts == 0, "the Chat strip has no UpsiUI / Blizzard switches left (" .. parts .. " shown)")
    -- the Design tab builds with a tile per design
    local okd, derr = pcall(function() O:Open("chdesign") end)
    ok(okd, "the Design tab opens" .. (okd and "" or (": " .. tostring(derr))))
    -- (28 Nov 2026) Panels: second tab, an Octo page; the old Panel arrow key opens it
    local okp, perr = pcall(function() O:Open("chpanels") end)
    ok(okp and O.current == "o:chpanels", "the Panels tab opens" .. (okp and (" (" .. tostring(O.current) .. ")") or (": " .. tostring(perr))))
    pcall(function() O:Open("chpanel") end)
    ok(O.current == "o:chpanels", "the old Panel arrow link opens Panels")
    local order
    for _, s in ipairs(O.octo or {}) do
      if s[1] == "Chat" then order = (s[2][1] and s[2][1][1] or "") .. "," .. (s[2][2] and s[2][2][1] or "") end
    end
    ok(order == "chdesign,chpanels", "Design then Panels lead the Chat tabs (" .. tostring(order) .. ")")
    if E and E.btns[2] then
      _G.this = E.btns[2]
      E.btns[2]:GetScript("OnClick")()
      ok(pfUI_config.chat.style == "new", "New style in the strip switches the chat")
      _G.this = E.btns[1]
      E.btns[1]:GetScript("OnClick")()
      ok(pfUI_config.chat.style == "old", "and Old chat back")
    end
    pfUI_config.chat.style = styleWas
    if pfUI.chatBar and pfUI.chatBar.Apply then pcall(pfUI.chatBar.Apply) end
    pfUI.gui:Hide()
  end
end

_G.time, _G.date = keep.time, keep.date
pfUI_cache.chathistory, pfUI_cache.octochat = was, was2
