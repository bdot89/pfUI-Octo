if UpsiUI_Skip then return end pfUI:RegisterModule("chat-options", "vanilla:tbc", function ()
  -- pfUI Octo :: the Chat section (phase 1 of docs\chat-spec.md, 23 Oct
  -- 2026). User: "I want to add prat to our addon ... menu feels messy could
  -- we use a preview here also ? with window toggles etc to test whats
  -- what". Every setting of pfUI's Chat page (hidden from the topic list and
  -- Find now) on three pages, each with the same pinned preview: your chat
  -- panels with their tabs and typing box, showing a line of every kind
  -- drawn with your settings. Click a line, a tab, the timestamps or the
  -- typing box for its card; Shift + wheel over the lines = chat font size;
  -- the switches over it turn real windows on and off (lit while on).
  -- Prat is GPL-3: its option list was read for names only, nothing copied.
  local OU = pfUI.octoui
  local W = OU and OU.W
  local O = OU and OU.Options
  if not W or not O or not O.AddPage then return end
  local CH = {}
  pfUI.chatOcto = CH

  local function TX() return C.chat.text end
  local function GL() return C.chat.global end
  local function LF() return C.chat.left end
  local function RT() return C.chat.right end
  local function BB() return C.chat.bubbles end
  local function PL() return C.chat.plus end
  local function Px(v) return v .. " px" end
  local function Reload() if pfUI.gui then pfUI.gui.settingChanged = true end end
  local function Refresh() if pfUI.chat and pfUI.chat.RefreshChat then pcall(pfUI.chat.RefreshChat, pfUI.chat) end end

  -- the panels' size and colours, live
  function CH.Apply()
    local c = pfUI.chat
    if not c then return end
    if c.left then c.left:SetWidth(tonumber(LF().width) or 380) c.left:SetHeight(tonumber(LF().height) or 180) end
    if c.right then c.right:SetWidth(tonumber(RT().width) or 380) c.right:SetHeight(tonumber(RT().height) or 180) end
    for _, p in ipairs({ c.left, c.right }) do
      if p and p.backdrop then
        local bg = GL().custombg == "1" and GL().background or C.appearance.border.background
        local ed = GL().custombg == "1" and GL().border or C.appearance.border.color
        local r, g, b, a = GetStringColor(bg)
        p.backdrop:SetBackdropColor(tonumber(r) or 0, tonumber(g) or 0, tonumber(b) or 0, tonumber(a) or .8)
        r, g, b, a = GetStringColor(ed)
        p.backdrop:SetBackdropBorderColor(tonumber(r) or 0, tonumber(g) or 0, tonumber(b) or 0, tonumber(a) or 1)
      end
    end
    for i = 1, (tonumber(NUM_CHAT_WINDOWS) or 7) do
      local f = _G["ChatFrame" .. i]
      if f and f.SetMaxLines then f:SetMaxLines(tonumber(GL().maxlines) or 128) end
    end
    Refresh()
    if CH.Layout then CH.Layout() end
  end
  local function Up() CH.Apply() end

  local function Chk(p, label, desc, group, key, after) return O.PfChk(p, label, desc, group, key, after or Up) end
  local function Sld(p, label, desc, min, max, step, group, key, fmt, after) return O.PfSld(p, label, desc, min, max, step, group, key, after or Up, fmt) end
  local function Drop(p, label, desc, options, group, key, after)
    return W.Dropdown(p, label, desc, options, function() return group()[key] end, function(v)
      group()[key] = v
      ;(after or Up)()
    end)
  end
  local function Color(p, label, desc, group, key, after)
    return W.Color(p, label, desc, function()
      local r, g, b, a = GetStringColor(group()[key] or "1,1,1,1")
      return tonumber(r) or 1, tonumber(g) or 1, tonumber(b) or 1, tonumber(a) or 1
    end, function(r, g, b, a)
      group()[key] = string.format("%.2f,%.2f,%.2f,%.2f", r, g, b, a or 1)
      ;(after or Up)()
    end, function() return pfUI.ConfigDefault(group(), key) end)
  end
  local function Edit(p, label, desc, group, key, after)
    return W.Edit(p, label, desc, function() return group()[key] end, function(v)
      group()[key] = v or ""
      ;(after or Up)()
    end, 200)
  end

  -- ---------------------------------------------------------------- windows

  -- a chat window by its name (GetChatWindowInfo), shown or not
  local function WindowNamed(name)
    for i = 1, (tonumber(NUM_CHAT_WINDOWS) or 7) do
      local n, _, _, _, _, _, shown = GetChatWindowInfo(i)
      if n == name then return _G["ChatFrame" .. i], i, shown end
    end
  end
  local function Shown(i)
    local f = _G["ChatFrame" .. i]
    local _, _, _, _, _, _, shown = GetChatWindowInfo(i)
    return f and (shown or f.isDocked) and f:IsShown()
  end
  -- a closed window back, docked (FCF_OpenNewWindow does this for a new one)
  local function Open(i)
    local f, tab = _G["ChatFrame" .. i], _G["ChatFrame" .. i .. "Tab"]
    if not f then return end
    f:Show()
    if tab then tab:Show() end
    SetChatWindowShown(i, 1)
    FCF_DockFrame(f)
  end
  local function Close(i)
    local f = _G["ChatFrame" .. i]
    if not f or f == DEFAULT_CHAT_FRAME then return end
    FCF_Close(f)
    SetChatWindowShown(i, nil)
  end

  -- system messages (logins / logouts, rolls, /played, level ups ...)
  -- (27 Nov 2026, mechanism on Discord: "system messages in chat are off and cannot be turned on". OctoWoW's
  -- FloatingChatFrame (patch-4.mpq) lists System Messages as colour swatches only - notClickable, notCheckable -
  -- so a window that lost the SYSTEM group had no way back, and FCF_OpenNewWindow never adds it. A tick box
  -- goes at the top of that menu, and the Chat page has a switch for the main window.)
  function CH.HasSystem(f)
    if not f or not f.messageTypeList then return false end
    for _, m in pairs(f.messageTypeList) do if m == "SYSTEM" then return true end end
    return false
  end
  function CH.SetSystem(f, on)
    if not f then return end
    local has = CH.HasSystem(f)
    if on and not has then ChatFrame_AddMessageGroup(f, "SYSTEM")
    elseif not on and has then ChatFrame_RemoveMessageGroup(f, "SYSTEM") end
  end
  if type(_G.FCF_LoadChatSubTypes) == "function" and _G.UIDropDownMenu_AddButton then
    local origSub = _G.FCF_LoadChatSubTypes
    _G.FCF_LoadChatSubTypes = function(chatGroup)
      if chatGroup == "SYSTEM" and _G.FCF_GetCurrentChatFrame then
        local f = FCF_GetCurrentChatFrame()
        if f then
          local info = _G.UIDropDownMenu_CreateInfo and UIDropDownMenu_CreateInfo() or {}
          info.text = "Show system messages"
          info.checked = CH.HasSystem(f) and 1 or nil
          info.func = function() CH.SetSystem(f, not CH.HasSystem(f)) end
          UIDropDownMenu_AddButton(info, UIDROPDOWNMENU_MENU_LEVEL)
        end
      end
      return origSub(chatGroup)
    end
  end

  CH.WHISPERS = "Whispers"
  CH.TOGGLES = {
    { key = "system", label = "System", tip = "System messages in the main chat: logins and logouts, rolls, /played and other game lines.",
      on = function() return CH.HasSystem(DEFAULT_CHAT_FRAME or ChatFrame1) end,
      set = function(v) CH.SetSystem(DEFAULT_CHAT_FRAME or ChatFrame1, v) end },
    { key = "spam", label = "Loot & Spam window", tip = "The second chat panel, with loot, experience and reputation.",
      on = function() return RT().enable == "1" end,
      set = function(v) if pfUI.chat and pfUI.chat.SetupRightChat then pfUI.chat.SetupRightChat(v) end Refresh() end },
    { key = "whispers", label = "Whispers tab", tip = "Whispers get a tab of their own in the left chat.",
      on = function() local f, _, shown = WindowNamed(CH.WHISPERS) return f and shown and true end,
      set = function(v)
        local f, i = WindowNamed(CH.WHISPERS)
        if v then
          if not f then
            FCF_OpenNewWindow(CH.WHISPERS)
            f, i = WindowNamed(CH.WHISPERS)
          else
            Open(i)
          end
          if f then
            ChatFrame_RemoveAllMessageGroups(f)
            ChatFrame_AddMessageGroup(f, "WHISPER")
          end
        elseif i then
          Close(i)
        end
        Refresh()
      end },
    { key = "combat", label = "Combat log tab", tip = "The game's combat log in its own tab.",
      on = function() return Shown(2) and true end,
      set = function(v) GL().combathide = v and "0" or "1" if v then Open(2) else Close(2) end Refresh() end },
    { key = "time", label = "Timestamps", tip = "The time in front of every line.",
      on = function() return TX().time == "1" end, set = function(v) TX().time = v and "1" or "0" end },
    { key = "class", label = "Class colours", tip = "Names in their class colour.",
      on = function() return TX().classcolor == "1" end, set = function(v) TX().classcolor = v and "1" or "0" end },
    { key = "short", label = "Short channels", tip = "Channels as their number: [2] instead of [2. Trade].",
      on = function() return TX().channelnumonly == "1" end, set = function(v) TX().channelnumonly = v and "1" or "0" end },
  }

  -- ---------------------------------------------------------------- sample lines

  local SAMPLES = {
    { "GUILD", "Thrall", "SHAMAN", "Raid at 8 - bring flasks and pots" },
    { "PARTY", "Jaina", "MAGE", "Water? |cffffffff|Hitem:8079:0:0:0|h[Conjured Crystal Water]|h|r", link = true },
    { "WHISPER", "Valeera", "ROGUE", "Can you open this lockbox?" },
    { "WHISPER_INFORM", "Valeera", "ROGUE", "Sure, on my way" },
    { "RAID", "Garrosh", "WARRIOR", "Pull in 5" },
    { "CHANNEL", "Rexxar", "HUNTER", "LFM Molten Core, need healers", channel = "2. Trade" },
    { "SAY", "Uther", "PALADIN", "Light be with you" },
    { "GUILD", "Anduin", "PRIEST", "Guide: www.example.com/raid", url = "www.example.com/raid" },
    { "YELL", "Gul'dan", "WARLOCK", "Summons at the stone!" },
    { "SAY", "Malfurion", "DRUID", "Anyone seen %s? Need a buff", me = true },
    { "SYSTEM", nil, nil, "Malfurion has come online." },
  }
  local SPAM = {
    { "LOOT", nil, nil, "You receive loot: |cff1eff00|Hitem:2771:0:0:0|h[Tin Ore]|h|rx2.", link = true },
    { "COMBAT_XP_GAIN", nil, nil, "Ogre dies, you gain 245 experience." },
    { "COMBAT_FACTION_CHANGE", nil, nil, "Your Orgrimmar reputation has increased by 25." },
    { "SKILL", nil, nil, "Your skill in Mining has increased to 142." },
  }
  -- which card a line opens
  local CARD = { WHISPER = "Whisper windows", WHISPER_INFORM = "Whisper windows", SYSTEM = "Lines", LOOT = "Loot & Spam window",
    COMBAT_XP_GAIN = "Loot & Spam window", COMBAT_FACTION_CHANGE = "Loot & Spam window", SKILL = "Loot & Spam window" }
  local TAGS = { GUILD = "G", OFFICER = "O", PARTY = "P", RAID = "R", RAID_LEADER = "RL", RAID_WARNING = "RW",
    BATTLEGROUND = "BG", SAY = "S", YELL = "Y" }

  local function Hex(r, g, b) return string.format("|cff%02x%02x%02x", math.floor(r * 255), math.floor(g * 255), math.floor(b * 255)) end
  local function TypeColor(kind)
    local key = kind == "CHANNEL" and "CHANNEL1" or kind
    local t = ChatTypeInfo and ChatTypeInfo[key]
    if t and t.r then return t.r, t.g, t.b end
    return 1, 1, 1
  end
  local function ColorOf(str)
    local r, g, b = GetStringColor(str or "1,1,1,1")
    return tonumber(r) or 1, tonumber(g) or 1, tonumber(b) or 1
  end

  -- a sample line as pfUI would show it: time, message
  function CH.Format(s)
    local kind, who, class, msg = s[1], s[2], s[3], s[4]
    if s.me then msg = string.format(msg, UnitName("player") or "you") end
    local br = TX().bracket or "[]"
    local bl, brr = string.sub(br, 1, 1), string.sub(br, 2, 2)
    local r, g, b = TypeColor(kind)
    local col = Hex(r, g, b)
    if s.url and TX().detecturl == "1" then msg = string.gsub(msg, s.url, "|cffccccff[" .. s.url .. "]|r" .. col) end
    local name = ""
    if who then
      local nc = col
      if TX().classcolor == "1" and class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class] then
        local c = RAID_CLASS_COLORS[class]
        nc = Hex(c.r, c.g, c.b)
      end
      -- (chat-plus.lua: the level next to the name)
      local lv = (PL() and PL().levels == "1") and ("|cff999999:" .. (s.level or 60) .. "|r") or ""
      name = bl .. nc .. who .. "|r" .. lv .. col .. brr
    end
    -- your name and your words highlighted in the message
    local plus = pfUI.chatPlus
    if plus and plus.Highlight and who then msg = plus.Highlight(msg) .. col end
    local text
    if kind == "WHISPER" or kind == "WHISPER_INFORM" then
      if GL().whispermod == "1" then
        local wr, wg, wb = ColorOf(GL().whisper)
        local wc = kind == "WHISPER" and Hex(wr, wg, wb) or col
        text = wc .. "[W] " .. name .. wc .. ": " .. msg
      else
        text = col .. name .. (kind == "WHISPER" and " whispers: " or " -> ") .. msg
      end
    elseif kind == "CHANNEL" then
      local tag = TX().channelnumonly == "1" and string.gsub(s.channel or "", "^(%d+)%..*", "%1") or (s.channel or "")
      -- (your own tag for that channel wins: chat-plus.lua)
      local _, _, cname = string.find(s.channel or "", "^%d+%. (.+)$")
      local own = plus and plus.Tag and plus.Tag(cname)
      if own then tag = own end
      text = col .. bl .. tag .. brr .. " " .. name .. ": " .. msg
    elseif TAGS[kind] then
      text = col .. bl .. TAGS[kind] .. brr .. " " .. name .. ": " .. msg
    else
      text = col .. msg
    end
    local stamp = ""
    if TX().time == "1" then
      local tb = TX().timebracket or "[]"
      local tr, tg, tbb = ColorOf(TX().timecolor)
      stamp = Hex(tr, tg, tbb) .. string.sub(tb, 1, 1) .. date(TX().timeformat or "%H:%M") .. string.sub(tb, 2, 2) .. "|r"
    end
    return stamp, text
  end

  -- the same lines, as the game would send them, into your real chat
  -- (local only: nothing is sent to anyone)
  function CH.TestLines()
    local frame = DEFAULT_CHAT_FRAME or ChatFrame1
    if not frame then return end
    for _, s in ipairs(SAMPLES) do
      local kind, who, msg = s[1], s[2], s[4]
      if s.me then msg = string.format(msg, UnitName("player") or "you") end
      local r, g, b = TypeColor(kind)
      local text
      local link = who and ("|Hplayer:" .. who .. "|h[" .. who .. "]|h") or nil
      if kind == "WHISPER" then text = string.format(CHAT_WHISPER_GET or "%s whispers: ", link) .. msg
      elseif kind == "WHISPER_INFORM" then text = string.format(CHAT_WHISPER_INFORM_GET or "To %s: ", link) .. msg
      elseif kind == "CHANNEL" then text = "[" .. (s.channel or "2") .. "] " .. link .. ": " .. msg
      elseif link and _G["CHAT_" .. kind .. "_GET"] then text = string.format(_G["CHAT_" .. kind .. "_GET"], link) .. msg
      else text = msg end
      frame:AddMessage(text, r, g, b)
    end
    CH.testAt = GetTime()
  end

  -- ---------------------------------------------------------------- preview

  local function Accent()
    if GetAccentColor then return GetAccentColor() end
    return .2, .55, .9
  end
  function CH.Open(card)
    local page = (card == "Timestamps" or card == "Channel names" or card == "Names" or card == "Links"
      or card == "Whispers" or card == "Text" or card == "Highlights" or card == "Sounds" or card == "Filters") and "chmessages"
      or ((card == "Invites" or card == "Scrolling" or card == "Search") and "chinput")
      or ((card == "Whisper windows" or card == "Window look") and "chwhispers")
      or ((card == "Typing box" or card == "Chat bubbles") and "chinput") or "chwindows"
    if pfUI.plates and pfUI.plates.OpenSection then pfUI.plates.OpenSection(page, card) else O:Open(page) end
  end
  CH.previews = {}

  local function Preview(p)
    W.Pin(p, "Preview", "Your chat with a line of every kind, drawn with your settings. Click a line, a tab, the times "
      .. "or the typing box for its settings; hold Shift and scroll the mouse wheel over the lines for bigger or smaller "
      .. "chat text. The switches turn real windows on and off. Click this bar to fold it away.", function(pp)
      -- the switches, lit while on
      local trow = W.Row(pp, 24, 0, 2)
      local tbtns = {}
      local x = 0
      for _, t in ipairs(CH.TOGGLES) do
        local b = W.Button(trow, t.label, 10, 22)
        local w = math.floor((b.label:GetStringWidth() or 60) + 18)
        b:SetWidth(w)
        b:SetPoint("LEFT", trow, "LEFT", x, 0)
        b.t = t
        b:SetScript("OnClick", function()
          local ok = pcall(this.t.set, not this.t.on())
          if CH.Layout then CH.Layout() end
          W.Lit(this, this.t.on() and true or false)
          if not ok then DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r: could not switch " .. this.t.label) end
        end)
        W.Tip(b, t.label, t.tip .. " Click to switch.")
        table.insert(tbtns, b)
        x = x + w + 4
      end

      local box = (W.ZoomBox or W.Box)(pp, 276, nil, 1.2, 840)
      local holder = CreateFrame("Frame", nil, box)
      holder:SetAllPoints(box)
      holder:SetFrameStrata("FULLSCREEN")
      local base = holder:GetFrameLevel()
      local ar, ag, ab = Accent()

      local function Panel(name)
        local f = CreateFrame("Button", nil, holder)
        f:SetFrameLevel(base + 2)
        f:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 })
        f.dock = CreateFrame("Frame", nil, f)
        f.dock:SetPoint("TOPLEFT", f, "TOPLEFT", 2, -2)
        f.dock:SetPoint("TOPRIGHT", f, "TOPRIGHT", -2, -2)
        f.dock:SetHeight(16)
        f.dock:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8" })
        f.tabs, f.lines = {}, {}
        f.name = name
        W.PartClick(f, function() CH.Open(this.name == "spam" and "Loot & Spam window" or "Left window") end)
        f:EnableMouseWheel(true)
        return f
      end
      local left, right = Panel("left"), Panel("spam")
      left:SetPoint("TOPLEFT", box, "TOPLEFT", 8, -8)
      right:SetPoint("TOPRIGHT", box, "TOPRIGHT", -8, -8)

      -- the typing box under the left panel
      local edit = CreateFrame("Button", nil, holder)
      edit:SetFrameLevel(base + 3)
      edit:SetHeight(18)
      edit:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 })
      edit:SetBackdropColor(0, 0, 0, .8)
      edit:SetBackdropBorderColor(.3, .3, .3, 1)
      edit.text = edit:CreateFontString(nil, "OVERLAY", "GameFontWhite")
      edit.text:SetPoint("LEFT", edit, "LEFT", 6, 0)
      edit.text:SetText("|cffffd100Guild:|r Typing here...")
      W.PartClick(edit, function() CH.Open("Typing box") end)
      W.Tip(edit, "Typing box", "Click: its size. Press Enter in game to type.")

      local function Tab(panel, i)
        local t = panel.tabs[i]
        if t then return t end
        t = CreateFrame("Button", nil, panel.dock)
        t:SetHeight(14)
        t.text = t:CreateFontString(nil, "OVERLAY", "GameFontWhite")
        t.text:SetPoint("CENTER", t, "CENTER", 0, 0)
        W.PartClick(t, function() CH.Open("Tabs and dock") end)
        W.Tip(t, "Chat tab", "Click: tabs and the dock.")
        panel.tabs[i] = t
        return t
      end
      local function Line(panel, i)
        local l = panel.lines[i]
        if l then return l end
        l = CreateFrame("Button", nil, panel)
        l:SetFrameLevel(base + 4)
        l.hl = l:CreateTexture(nil, "HIGHLIGHT")
        l.hl:SetAllPoints(l)
        l.hl:SetTexture("Interface\\Buttons\\WHITE8X8")
        l.hl:SetVertexColor(ar, ag, ab, .18)
        l.stamp = CreateFrame("Button", nil, l)
        l.stamp:SetFrameLevel(base + 5)
        l.stamp.text = l.stamp:CreateFontString(nil, "OVERLAY")
        l.stamp.text:SetPoint("LEFT", l.stamp, "LEFT", 0, 0)
        W.PartClick(l.stamp, function() CH.Open("Timestamps") end)
        l.text = l:CreateFontString(nil, "OVERLAY")
        l.text:SetJustifyH("LEFT")
        W.PartClick(l, function() CH.Open(this.card or "Channel names") end)
        l:EnableMouseWheel(true)
        l:SetScript("OnMouseWheel", function()
          if IsShiftKeyDown() then
            local cf = ChatFrame1
            local _, size = cf:GetFont()
            size = math.max(8, math.min(24, math.floor((size or 12) + .5) + (arg1 or 0)))
            if FCF_SetChatWindowFontSize then FCF_SetChatWindowFontSize(cf, size) end
            if CH.Layout then CH.Layout() end
          elseif pfUI.plates and pfUI.plates.PassWheel then
            pfUI.plates.PassWheel(this)
          end
        end)
        l:SetScript("OnEnter", function()
          GameTooltip:SetOwner(this, "ANCHOR_TOP")
          GameTooltip:AddLine(this.card or "Channel names")
          GameTooltip:AddLine("Click: its settings   Right-click: its options here", 1, 1, 1)
          GameTooltip:AddLine("Shift + mouse wheel: chat text size", 1, 1, 1)
          GameTooltip:Show()
        end)
        l:SetScript("OnLeave", function() GameTooltip:Hide() end)
        panel.lines[i] = l
        return l
      end

      local function Fill(panel, list, tabs, w, h, show)
        if not show then panel:Hide() return end
        panel:Show()
        panel:SetWidth(w)
        panel:SetHeight(h)
        -- colours: your own, or pfUI's
        local custom = GL().custombg == "1"
        local r, g, b, a = GetStringColor(custom and GL().background or C.appearance.border.background)
        panel:SetBackdropColor(tonumber(r) or 0, tonumber(g) or 0, tonumber(b) or 0, tonumber(a) or .8)
        r, g, b, a = GetStringColor(custom and GL().border or C.appearance.border.color)
        panel:SetBackdropBorderColor(tonumber(r) or 0, tonumber(g) or 0, tonumber(b) or 0, tonumber(a) or 1)
        if GL().tabdock == "1" then panel.dock:SetBackdropColor(0, 0, 0, .6) else panel.dock:SetBackdropColor(0, 0, 0, 0) end
        local tx = 4
        for i = 1, 4 do
          local t = Tab(panel, i)
          local label = tabs[i]
          if label then
            t.text:SetFont(pfUI.font_default, 10, "OUTLINE")
            t.text:SetText(label)
            if i == 1 then t.text:SetTextColor(ar, ag, ab) else t.text:SetTextColor(.75, .75, .75) end
            t:SetWidth((t.text:GetStringWidth() or 40) + 10)
            t:ClearAllPoints()
            t:SetPoint("LEFT", panel.dock, "LEFT", tx, 0)
            tx = tx + t:GetWidth() + 2
            t:Show()
          else
            t:Hide()
          end
        end
        -- lines in the chat's own font, at its size (a little smaller to fit)
        local font, size = ChatFrame1:GetFont()
        size = tonumber(size) or 12
        local fs = math.max(7, size * .8)
        local flags = ""
        local y = -20
        for i, s in ipairs(list) do
          local l = Line(panel, i)
          local stamp, text = CH.Format(s)
          l.card = CARD[s[1]] or (s.url and "Links") or (s.link and "Links") or "Channel names"
          l.stamp.text:SetFont(font or pfUI.font_default, fs, flags)
          l.stamp.text:SetText(stamp)
          local sw = stamp ~= "" and ((l.stamp.text:GetStringWidth() or 0) + 3) or 0
          l.stamp:SetWidth(math.max(1, sw))
          l.stamp:SetHeight(fs + 2)
          l.stamp:ClearAllPoints()
          l.stamp:SetPoint("LEFT", l, "LEFT", 0, 0)
          if sw > 0 then l.stamp:Show() else l.stamp:Hide() end
          l.text:SetFont(font or pfUI.font_default, fs, flags)
          if TX().outline == "1" then l.text:SetShadowOffset(1, -1) l.text:SetShadowColor(0, 0, 0, 1)
          else l.text:SetShadowOffset(0, 0) end
          l.text:ClearAllPoints()
          l.text:SetPoint("LEFT", l, "LEFT", sw, 0)
          l.text:SetPoint("RIGHT", l, "RIGHT", 0, 0)
          l.text:SetText(text)
          l:ClearAllPoints()
          l:SetPoint("TOPLEFT", panel, "TOPLEFT", 6, y)
          l:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -6, y)
          l:SetHeight(fs + 3)
          y = y - (fs + 3)
          if -y > h - 4 then l:Hide() else l:Show() end
        end
        for i = table.getn(list) + 1, table.getn(panel.lines) do panel.lines[i]:Hide() end
      end

      local function Layout()
        local spam = RT().enable == "1"
        local avail = box:GetWidth() or 640
        if avail <= 0 then avail = 640 end
        local lw, lh = tonumber(LF().width) or 380, tonumber(LF().height) or 180
        local rw, rh = tonumber(RT().width) or 380, tonumber(RT().height) or 180
        local total = lw + (spam and (rw + 20) or 0)
        local k = math.min(1, (avail - 24) / total, 190 / math.max(lh, spam and rh or 0))
        local tabs = { "General" }
        if Shown(2) then table.insert(tabs, "Combat Log") end
        local wf, _, wshown = WindowNamed(CH.WHISPERS)
        if wf and wshown then table.insert(tabs, CH.WHISPERS) end
        Fill(left, SAMPLES, tabs, lw * k, lh * k, true)
        Fill(right, SPAM, { "Loot & Spam" }, rw * k, rh * k, spam)
        edit:ClearAllPoints()
        edit:SetPoint("TOPLEFT", left, "BOTTOMLEFT", 0, -4)
        local iw = tonumber(TX().input_width) or 0
        edit:SetWidth(iw > 0 and iw * k or lw * k)
        edit.text:SetFont(pfUI.font_default, 10, "OUTLINE")
        for _, b in ipairs(tbtns) do W.Lit(b, b.t.on() and true or false) end
      end
      table.insert(CH.previews, { Layout = Layout, holder = holder })
      CH.Layout = function() for _, pv in ipairs(CH.previews) do if pv.holder:IsVisible() then pv.Layout() end end end
      holder:SetScript("OnShow", function() Layout() end)
      holder:SetScript("OnUpdate", function()
        if (this.tick or 0) > GetTime() then return end
        this.tick = GetTime() + 1
        Layout()
      end)
      Layout()

      local band = W.Row(pp, 20, 0, 3)
      local bg = band:CreateTexture(nil, "BACKGROUND")
      bg:SetAllPoints(band)
      bg:SetTexture("Interface\\Buttons\\WHITE8X8")
      bg:SetVertexColor(ar, ag, ab, .22)
      local how = band:CreateFontString(nil, "OVERLAY")
      how:SetFont(W.UIFont(), 11, "OUTLINE")
      how:SetPoint("LEFT", band, "LEFT", 12, 0)
      local kc = string.format("|cff%02x%02x%02x", math.floor(ar * 255), math.floor(ag * 255), math.floor(ab * 255))
      how:SetText(kc .. "Click|r a line, tab, time or the typing box  its settings     " .. kc .. "Shift + wheel|r  chat text size     "
        .. kc .. "Move frames|r  move the panels")
      W.HowTo(pp, band, how:GetText(), nil, 0)
      W.Buttons(pp, {
        { "Show test lines in my chat", CH.TestLines, nil, "A line of every kind in your real chat, so you see the real thing. Only you see them.",
          on = function() return CH.testAt and GetTime() - CH.testAt < 2 end },
      })
    end)
  end

  -- ---------------------------------------------------------------- looks

  CH.LOOKS = {
    { "octo", "Octo", { time = "1", timeformat = "%H:%M", channelnumonly = "1", classcolor = "1", custombg = "1",
      background = ".06,.06,.06,.85", border = "0,0,0,1", tabdock = "1", frameshadow = "1" } },
    { "clean", "Clean", { time = "0", channelnumonly = "1", classcolor = "1", custombg = "1", background = "0,0,0,0.25",
      border = "0,0,0,0", tabdock = "0", frameshadow = "0" } },
    { "classic", "Classic", { time = "0", channelnumonly = "0", classcolor = "0", custombg = "0", tabdock = "0", frameshadow = "1" } },
    { "minimal", "Minimal", { time = "1", timeformat = "%H:%M", channelnumonly = "1", classcolor = "1", custombg = "1",
      background = "0,0,0,0", border = "0,0,0,0", tabdock = "0", frameshadow = "0" } },
  }
  local function Where(k)
    if k == "custombg" or k == "background" or k == "border" or k == "tabdock" or k == "frameshadow" then return GL() end
    return TX()
  end
  function CH.CurrentLook()
    for _, l in ipairs(CH.LOOKS) do
      local same = true
      for k, v in pairs(l[3]) do if Where(k)[k] ~= v then same = false end end
      if same then return l[1] end
    end
  end
  function CH.ApplyLook(key)
    for _, l in ipairs(CH.LOOKS) do
      if l[1] == key then for k, v in pairs(l[3]) do Where(k)[k] = v end end
    end
    -- (the dock background and shadow are made at login)
    Reload()
    CH.Apply()
  end
  local function Looks(p)
    local row = W.Row(p, 24, 0, 6)
    local btns = {}
    local n = table.getn(CH.LOOKS)
    local lw = (row:GetWidth() - (n - 1) * 6) / n
    for i, l in ipairs(CH.LOOKS) do
      local b = W.Button(row, l[2], lw, 22)
      b:SetPoint("LEFT", row, "LEFT", (i - 1) * (lw + 6), 0)
      b.key = l[1]
      b:SetScript("OnClick", function() CH.ApplyLook(this.key) O:Refresh() end)
      W.Tip(b, l[2], "Timestamps, channel names, colours, background and dock in one click.")
      btns[i] = b
    end
    local function Paint()
      local cur = CH.CurrentLook()
      for _, b in ipairs(btns) do W.Pick(b, b.key == cur) end
    end
    row:SetScript("OnUpdate", function()
      if (this.tick or 0) > GetTime() then return end
      this.tick = GetTime() + .5
      Paint()
    end)
    Paint()
    table.insert(p.items, { Refresh = Paint })
  end

  -- ---------------------------------------------------------------- pages

  local TIMEFORMATS = { { key = "%H:%M", label = "13:45" }, { key = "%H:%M:%S", label = "13:45:12" },
    { key = "%I:%M %p", label = "01:45 PM" }, { key = "%I:%M:%S %p", label = "01:45:12 PM" }, { key = "%M:%S", label = "45:12" } }
  local BRACKETS = { { key = "[]", label = "[ ]" }, { key = "()", label = "( )" }, { key = "<>", label = "< >" },
    { key = "{}", label = "{ }" }, { key = "  ", label = "None" } }

  -- (24 Nov 2026, user: "add our new bar selector at the top with the others make the options less overwhelming ... our
  -- preview is far too big ... is it even needed for chat") OLD CHAT / NEW STYLE sits in the strip at the top beside
  -- Chat and Panels (O.SWAPEXTRA); the big preview is gone from the chat pages - "Show test lines in my chat" puts a
  -- line of every kind in your real chat instead - and its switches are a plain card.
  -- (28 Nov 2026, user: "the 3 tabs at the top make little sense now i want old and new toggle ours is the new") The
  -- strip shows only Chat: Old / New (O.SWAPONLY); pfUI Octo / Blizzard for the chat and the panels moved to a card on
  -- Windows. Either choice takes the chat back from Blizzard's if it was there.
  local function Style() return C.chat.style == "new" and "new" or "old" end
  local function BZm() return pfUI.blizz end
  local function IsBlizz(id) local BZ = BZm() return BZ and BZ.IsBlizz and BZ.IsBlizz(id) and true or false end
  local function UseBlizz(id, on)
    local BZ = BZm()
    if BZ and (BZ.Pick or BZ.Set) then (BZ.Pick or BZ.Set)(id, on and "blizz" or "octo") end
    if O.PaintSwap then O:PaintSwap() end
  end
  local function SetStyle(v)
    if IsBlizz("chat") then UseBlizz("chat", false) end
    if pfUI.chatBar and pfUI.chatBar.SetStyle then pfUI.chatBar.SetStyle(v) else C.chat.style = v end
  end
  O.SWAPEXTRA = O.SWAPEXTRA or {}
  O.SWAPONLY = O.SWAPONLY or {}
  O.SWAPONLY["Chat & Panels"] = true
  O.SWAPEXTRA["Chat & Panels"] = { "Chat", {
    { "Old", function() SetStyle("old") end, function() return Style() == "old" and not IsBlizz("chat") end,
      "UpsiUI's chat as it was: tabs over the chat on mouse-over, whispers in their own window." },
    { "New", function() SetStyle("new") end, function() return Style() == "new" and not IsBlizz("chat") end,
      "Ours: a bar across the top of your chat with your chat, Whispers, channel history and old whispers in one panel, "
        .. "in the design you pick on the Design tab." },
  } }

  -- ---------------------------------------------------------------- the Design tab

  -- (28 Nov 2026; Javelin: can the bar be see-through like the window? User: "a full sharp restyle ... HD high prof chat
  -- window", "Create 5 different designs ... customizable with a new menu", then "i wanted full remodels different
  -- styles of layout different text styles and tab styles ... and then within each layout there is the framing
  -- option"). Three steps, top to bottom: 1 Layout (chat-bar.lua CB.LAYOUTS, five tiles), 2 Frame for that layout
  -- (CB.DESIGNS, six tiles drawn in the layout in use), 3 Make it yours (a live preview, the layout's text style, the
  -- frame's colours, opacity, font and icons; each layout keeps its frame, each frame its settings), then fade when
  -- idle. Every tile is a real preview (CB.Preview) on a bright scene; nothing here lies over a preview.
  local function CBm() return pfUI.chatBar end
  local function BarUp() if CBm() and CBm().ApplyLook then CBm().ApplyLook() end end
  local function DGet(k) return CBm() and CBm().Get(k) end
  local function DSet(k, v) if CBm() then CBm().Set(k, v) end BarUp() end
  local function LGet(k) return CBm() and CBm().LGet(k) end
  local function LSet(k, v) if CBm() then CBm().LSet(k, v) end BarUp() end
  local function ColStr(r, g, b) return string.format("%.2f,%.2f,%.2f,1", r or 0, g or 0, b or 0) end

  -- a grid of picture tiles: list = { key, name, desc }, opts(key) = the preview's options, pick(key), current()
  local function Tiles(p, list, opts, pick, current, ph)
    local cb = CBm()
    if not cb or not cb.Preview then return end
    -- (28 Nov 2026, user: "make the previews more compact and easy to see at once") four to a row, the name and an IN
    -- USE tag under each, the description in the tooltip
    local cols, gap = 4, 10
    ph = ph or 88
    local row = W.Row(p, 10, 0, 6)
    local width = row:GetWidth() or 900
    local tw = math.floor((width - (cols - 1) * gap) / cols)
    local th = ph + 4 + 20
    local rows = math.ceil(table.getn(list) / cols)
    row:SetHeight(rows * th + (rows - 1) * gap)
    local tiles = {}
    for ii, dd in ipairs(list) do
      local i, d = ii, dd
      local t = CreateFrame("Button", nil, row)
      t:SetWidth(tw)
      t:SetHeight(th)
      local rr = math.floor((i - 1) / cols)
      t:SetPoint("TOPLEFT", row, "TOPLEFT", (i - 1 - rr * cols) * (tw + gap), -rr * (th + gap))
      t.key = d.key
      -- the frame round the preview (on the tile itself, under the preview: never over it)
      t.edge = {}
      for e = 1, 4 do
        local tx = t:CreateTexture(nil, "BACKGROUND")
        tx:SetTexture("Interface\\Buttons\\WHITE8X8")
        t.edge[e] = tx
      end
      t.edge[1]:SetPoint("TOPLEFT", t, "TOPLEFT", 0, 0) t.edge[1]:SetPoint("TOPRIGHT", t, "TOPRIGHT", 0, 0) t.edge[1]:SetHeight(2)
      t.edge[2]:SetPoint("TOPLEFT", t, "TOPLEFT", 0, 0) t.edge[2]:SetWidth(2) t.edge[2]:SetHeight(ph + 4)
      t.edge[3]:SetPoint("TOPRIGHT", t, "TOPRIGHT", 0, 0) t.edge[3]:SetWidth(2) t.edge[3]:SetHeight(ph + 4)
      t.edge[4]:SetPoint("TOPLEFT", t, "TOPLEFT", 0, -(ph + 2)) t.edge[4]:SetPoint("TOPRIGHT", t, "TOPRIGHT", 0, -(ph + 2))
      t.edge[4]:SetHeight(2)
      local o = opts(d.key)
      -- (12 Dec 2026, user screenshot: side columns, menus and counts stuck out of the tiles - "stuff is breaking the
      -- boxes text and frames all over") the preview is drawn inside a scroll frame, which clips its children on 1.12:
      -- nothing leaves its box. The sample is drawn a little narrower so a side column fits inside too.
      local clip = CreateFrame("ScrollFrame", nil, t)
      clip:SetPoint("TOPLEFT", t, "TOPLEFT", 2, -2)
      clip:SetWidth(tw - 4)
      clip:SetHeight(ph)
      local inner = CreateFrame("Frame", nil, clip)
      inner:SetWidth(tw - 4)
      inner:SetHeight(ph)
      if clip.SetScrollChild then clip:SetScrollChild(inner) end
      inner:EnableMouse(false)
      t.clip = clip
      o.passive, o.nofade, o.small, o.x, o.y = true, true, true, 0, 0
      cb.Preview(inner, tw - 4, ph, o)
      t.name = W.Font(t:CreateFontString(nil, "OVERLAY"), 12, 1, 1, 1)
      t.name:SetPoint("TOPLEFT", t, "TOPLEFT", 3, -(ph + 8))
      t.name:SetText(d.name)
      t.tag = W.Font(t:CreateFontString(nil, "OVERLAY"), 9, 1, 1, 1)
      t.tag:SetPoint("TOPRIGHT", t, "TOPRIGHT", -3, -(ph + 9))
      t.desc = d.desc
      t:SetScript("OnClick", function()
        if Style() ~= "new" or IsBlizz("chat") then SetStyle("new") end
        pick(this.key)
        O:PaintSwap()
        O:Refresh()
      end)
      t:SetScript("OnEnter", function()
        this.hover = true
        GameTooltip:SetOwner(this, "ANCHOR_TOP")
        GameTooltip:SetText(this.name:GetText() or "", 1, 1, 1)
        GameTooltip:AddLine(this.desc, .8, .82, .86, 1)
        GameTooltip:AddLine("Click to use it.", .5, .8, 1)
        GameTooltip:Show()
      end)
      t:SetScript("OnLeave", function() this.hover = nil GameTooltip:Hide() end)
      tiles[i] = t
    end
    local function Paint()
      local cur = current()
      local on = Style() == "new" and not IsBlizz("chat")
      local ar, ag, ab = .2, .55, .9
      if GetAccentColor then ar, ag, ab = GetAccentColor() end
      for _, t in ipairs(tiles) do
        local picked = t.key == cur
        local r, g, b = .24, .25, .28
        if picked then r, g, b = ar, ag, ab elseif t.hover then r, g, b = .5, .52, .56 end
        for _, e in ipairs(t.edge) do e:SetVertexColor(r, g, b, 1) end
        t.name:SetTextColor(picked and 1 or .85, picked and 1 or .86, picked and 1 or .88)
        if picked then
          t.tag:SetText(on and "IN USE" or "PICKED")
          t.tag:SetTextColor(ar, ag, ab)
        else
          t.tag:SetText("")
        end
      end
    end
    row:SetScript("OnUpdate", function()
      if (this.tick or 0) > GetTime() then return end
      this.tick = GetTime() + .15
      Paint()
    end)
    Paint()
    table.insert(p.items, { Refresh = Paint })
  end

  -- (29 Nov 2026, user after Javelin's "all i kinda hope for is for that black background to be transparent": "Make the
  -- top and bottom bars and even the bottom bar on the right all have background colour changes and faders ! easily
  -- found") the three bars round the chat, a colour and an opacity each, in one card at the top of Design and Panels
  local function BarBackgrounds(p)
    local B = function() return C.chat.bar end
    local function Strips() if CBm() and CBm().ApplyStrip then CBm().ApplyStrip() end BarUp() end
    local function ColorOf(s, dr, dg, db)
      if not s or s == "" then return dr, dg, db, 1 end
      local r, g, b = GetStringColor(s)
      return tonumber(r) or dr, tonumber(g) or dg, tonumber(b) or db, 1
    end
    local function Hex(r, g, b) return string.format("%.3f,%.3f,%.3f", r, g, b) end
    W.Card(p, "Bar backgrounds", { tip = "The bar above the chat (its buttons) and the two strips under the chats (Guild / "
      .. "Armor on the left, time / fps on the right): a colour and an opacity each. 0% = see-through; the buttons and "
      .. "words stay. Top bar and left strip: for the frame in use (each frame keeps its own)." })
    W.Color(p, "Top bar colour", nil, function() return ColorOf(DGet("tint"), 0, 0, 0) end,
      function(r, g, b) DSet("tint", Hex(r, g, b)) end)
    W.Slider(p, "Top bar opacity", "0% = only the buttons, over the world.", 0, 1, .05,
      function() return tonumber(DGet("alpha")) or 1 end, function(v) DSet("alpha", tostring(v)) end, O.Pct)
    W.Color(p, "Bottom-left strip colour", "Guild / Armor / Ammo. Untouched: the frame's colour.",
      function() return ColorOf(B().lstriptint, 0, 0, 0) end, function(r, g, b) B().lstriptint = Hex(r, g, b) Strips() end)
    W.Slider(p, "Bottom-left strip opacity", nil, 0, 1, .05,
      function() return tonumber(DGet("stripalpha")) or 1 end, function(v) DSet("stripalpha", tostring(v)) Strips() end, O.Pct)
    W.Color(p, "Bottom-right strip colour", "Time / fps / gold. Untouched: UpsiUI's panel colour.",
      function() return ColorOf(B().rstriptint, 0, 0, 0) end, function(r, g, b) B().rstriptint = Hex(r, g, b) Strips() end)
    W.Slider(p, "Bottom-right strip opacity", nil, 0, 1, .05,
      function() return tonumber(B().rstripalpha) or 1 end, function(v) B().rstripalpha = tostring(v) Strips() end, O.Pct)
    W.Buttons(p, { { "See-through", function()
      DSet("alpha", "0") DSet("stripalpha", "0") B().rstripalpha = "0" Strips() O:Refresh()
    end, 110, "All three bars 0%: only the buttons and words show.", role = "go" },
      { "As before", function()
        DSet("alpha", "1") DSet("stripalpha", "1") B().rstripalpha = "1" B().lstriptint = "" B().rstriptint = ""
        Strips() O:Refresh()
      end, 100, "Full opacity and the usual colours.", role = "danger" } })
  end

  -- (14 Dec 2026, user: "make this chat editing window alot better ... where are my sidebars gone ... The menu is all
  -- over the show it needs to be easy to edit chat choose sidebars and colours etc") one big preview on top, then six
  -- plain steps: Layout, Frame, Sidebar (its own step with one-click picks), Colours (every colour together), Text,
  -- Buttons; alerts and fade last. Nothing twice.
  local SIDEBARS = { rail = true, slim = true, sidebar = true }
  local function BuildDesign(p)
    local cb = CBm()
    W.Heading(p, "Chat design", { about = "Pick a layout, a frame and a sidebar, then the colours and text. The preview "
      .. "at the top shows every change. Picking anything turns the new chat on." })
    W.Live(p, function()
      if IsBlizz("chat") then return "|cffffcc44You are using Blizzard's chat.|r Picking a layout or frame switches to the new chat." end
      if Style() ~= "new" then return "|cffffcc44You are on the old chat.|r Picking a layout or frame switches to the new one." end
      return "In use: |cffffffff" .. (cb and cb.LayoutName() or "") .. "|r layout, |cffffffff"
        .. (cb and cb.Name() or "") .. "|r frame."
    end)
    if cb and cb.Preview then
      -- (22 Dec 2026, user: "Centre stuff ... make previews better") bigger, in the middle of the page
      local row = W.Row(p, 170, 0, 6)
      local pw = math.min(row:GetWidth() or 560, 760)
      cb.Preview(row, pw, 170, { inset = 12, x = math.floor(((row:GetWidth() or pw) - pw) / 2) })
    end
    W.Buttons(p, { mid = true,
      { "Show test lines in my chat", CH.TestLines, 200, "A line of every kind in your real chat. Only you see them." },
      { "Reset this frame", function() if CBm() then CBm().ResetLook() end O:Refresh() end, 150,
        "Its colours, opacity and lettering back to how the frame came. Other frames keep theirs.", role = "danger" },
    })

    W.Card(p, "1   Layout", { tip = "Where the buttons are. Hover a picture for what it is." })
    if cb then
      Tiles(p, cb.LAYOUTS, function(k) return { layout = k } end, function(k) CBm().SetLayout(k) end,
        function() return CBm().LayoutKey() end)
    end

    W.Card(p, "2   Frame", { tip = "How the layout is drawn. Each layout remembers its own frame." })
    if cb then
      Tiles(p, cb.DESIGNS, function(k) return { look = k } end, function(k) CBm().SetLook(k) end,
        function() return CBm().Look() end)
    end

    -- the sidebar: Side rail, Slim rail and Sidebar are the three layouts with a column beside the chat
    local function UseSide(k)
      if Style() ~= "new" or IsBlizz("chat") then SetStyle("new") end
      if CBm() then CBm().SetLayout(k) end
      O:PaintSwap() O:Refresh()
    end
    local function Using(k)
      return function() return Style() == "new" and not IsBlizz("chat") and CBm() and CBm().LayoutKey() == k and true or false end
    end
    W.Card(p, "3   Sidebar", { tip = "A column of buttons beside the chat instead of a bar over it." })
    W.Live(p, function()
      local k = CBm() and CBm().LayoutKey()
      if k and SIDEBARS[k] then return "|cff66ff88Sidebar on:|r " .. (CBm().LayoutName() or "") end
      return "|cffffcc44No sidebar.|r Your layout (" .. (CBm() and CBm().LayoutName() or "") .. ") has its buttons over the chat. Pick one:"
    end)
    W.Buttons(p, {
      { "Sidebar (names)", function() UseSide("sidebar") end, 140, "Every channel by name, with its count.", on = Using("sidebar") },
      { "Side rail (icons)", function() UseSide("rail") end, 140, "A column of icon buttons.", on = Using("rail") },
      { "Slim rail", function() UseSide("slim") end, 110, "A thin column of icons on the chat's edge.", on = Using("slim") },
      { "No sidebar", function() UseSide("bar") end, 110, "Back to the Top bar." },
    })
    W.Dropdown(p, "Side", "Which side of the chat the column stands on.",
      { { key = "right", label = "Right of the chat" }, { key = "left", label = "Left of the chat" } },
      function() return CBm() and CBm().LGet("side", "rail") or "right" end,
      function(v) if CBm() then CBm().LSet("side", v, "rail") end BarUp() end)
    W.Check(p, "Show every button", "Off: as tall as the chat - extra channels scroll with the mouse wheel and # lists them all. On: the column reaches up past the chat so every button shows.",
      function() return C.chat.bar.railgrow ~= "0" end, function(v) C.chat.bar.railgrow = v and "1" or "0" BarUp() end)
    W.Check(p, "Small title", "The name of what you read, small, in the chat's top line.",
      function() return LGet("title") ~= "0" end, function(v) LSet("title", v and "1" or "0") end)

    -- every colour in one place
    W.Card(p, "4   Colours", { tip = "The chat window, the frame's accent and the strip. The bars round the chat: next card." })
    W.Color(p, "Chat background", "The chat windows' background, old chat and new.", function()
      if CBm() then local r, g, b = CBm().ChatBG() return r, g, b, 1 end
      return 0, 0, 0, 1
    end, function(r, g, b) if CBm() then CBm().SetChatBG(r, g, b, nil) end end, function() return "0,0,0,1" end)
    W.Slider(p, "Chat background opacity", "0% = fully see-through; your messages stay.", 0, 1, .05,
      function() if CBm() then local _, _, _, a = CBm().ChatBG() return a end return .8 end,
      function(v) if CBm() then CBm().SetChatBG(nil, nil, nil, v) end end, O.Pct)
    -- (14 Dec 2026, user: "this blue glow we should have option to change this to whichever colour we like ... add
    -- options for highlights") the highlight on the open button: its colour (picking one is enough - no tick first),
    -- its style and its strength, together
    W.Color(p, "Highlight colour", "The glow and mark on the open button, and the frame's gold lines and gems. "
      .. "Untouched: the UI's accent colour.", function()
      if CBm() then return CBm().Accent() end
      return .2, .55, .9, 1
    end, function(r, g, b) DSet("accent", ColStr(r, g, b)) end, function()
      local d = pfUI.ConfigDefault(C.chat.bar, (CBm() and CBm().Look() or "hd") .. "_accent")
      if d and d ~= "" then return d end
    end)
    W.Dropdown(p, "Highlight style", "How the open button is marked. Folder and under tabs keep their tab shape.",
      { { key = "frame", label = "As the frame does" }, { key = "glow", label = "Glow + line" },
        { key = "underline", label = "Line + soft fill" }, { key = "solid", label = "Filled" },
        { key = "pill", label = "Pill" }, { key = "dot", label = "Dot" }, { key = "none", label = "None (only the words)" } },
      function() return C.chat.bar.litmark or "frame" end,
      function(v) C.chat.bar.litmark = v BarUp() end)
    W.Slider(p, "Highlight strength", "How bright the glow and fill are.", .25, 2, .05,
      function() return tonumber(C.chat.bar.litalpha) or 1 end,
      function(v) C.chat.bar.litalpha = tostring(v) BarUp() end, O.Pct)
    W.Buttons(p, { { "UI's colour", function() DSet("accent", "") O:Refresh() end, 110,
      "The highlight back to the UI's accent colour (Layouts & Art > Window skins).", role = "danger" } })
    W.Check(p, "Strip in the frame's colours", "Off: the strip under the chat keeps UpsiUI's panel colours. Its words: Panels tab.",
      function() return DGet("strip") ~= "0" end, function(v) DSet("strip", v and "1" or "0") end)
    BarBackgrounds(p)

    W.Card(p, "5   Text", { tip = "The lettering on the chat's buttons, for this frame." })
    W.Dropdown(p, "Text style", "How the words on the buttons are written, for this layout.", cb and cb.CASES or {},
      function() return LGet("case") or "normal" end, function(v) LSet("case", v) end)
    local fonts = {}
    for _, f in ipairs((cb and cb.FONTS) or {}) do table.insert(fonts, { key = f.key, label = f.label }) end
    W.Dropdown(p, "Font", nil, fonts, function() return DGet("font") or "default" end, function(v) DSet("font", v) end)
    W.Slider(p, "Text size", nil, 9, 16, 1, function() return tonumber(DGet("fontsize")) or 11 end,
      function(v) DSet("fontsize", tostring(v)) end, Px)
    W.Dropdown(p, "Text edge", "Shadow is the sharpest at small sizes; outline is bolder.",
      { { key = "shadow", label = "Shadow" }, { key = "outline", label = "Outline" }, { key = "none", label = "None" } },
      function() return DGet("edge") or "shadow" end, function(v) DSet("edge", v) end)
    W.Dropdown(p, "Icons", "Line icons: sharp, coloured like the words. Game icons: the game's pictures.",
      { { key = "glyph", label = "Line icons" }, { key = "game", label = "Game icons" }, { key = "0", label = "None" } },
      function() local v = DGet("icons") if v == "glyph" or v == "0" then return v end return "game" end,
      function(v) DSet("icons", v) end)
    W.Dropdown(p, "Channel names", "Letters (G O P) or full words (Guild, Officer). Columns and the dock use letters; the Sidebar words.",
      { { key = "letter", label = "Letters (G O P)" }, { key = "word", label = "Full words (Guild, Officer)" } },
      function() return C.chat.bar.chanlabels or "letter" end, function(v) C.chat.bar.chanlabels = v BarUp() end)

    local function BRs() return C.chat.bar end
    W.Card(p, "6   Buttons", { tip = "Which buttons the chat has, in every layout. A channel button keeps its history (Whispers tab)." })
    W.Check(p, "Whispers", "Your conversations, in the chat.", function() return CBm() and CBm().ShowKey("whispers") end,
      function(v) BRs().show_whispers = v and "1" or "0" BarUp() end)
    W.Check(p, "History", "Everyone you whispered with in the kept days.", function() return CBm() and CBm().ShowKey("history") end,
      function(v) BRs().show_history = v and "1" or "0" BarUp() end)
    W.Check(p, "Raid chat", "Opens and shuts our raid chat window (Raid chat tab).",
      function() return CBm() and CBm().ShowKey("raidchat") end,
      function(v) BRs().show_raidchat = v and "1" or "0" BarUp() end)
    W.Check(p, "Adverts", "Groups, trade and guild adverts, sorted (Adverts tab). Off: it does not run at all. With Raid chat on too, they share one button with a menu.",
      function() return pfUI.adverts and pfUI.adverts.On() end,
      function(v) C.chat.adverts.enable = v and "1" or "0" if pfUI.adverts then pfUI.adverts.Apply() end BarUp() end)
    local CHm = pfUI.chatHistory
    for _, kk in ipairs((CHm and CHm.KINDS) or {}) do
      local k = kk
      W.Check(p, k.name, k.name .. " history: read it in the chat and talk there.", function()
        return CHm.On(k.key) and CBm() and CBm().ShowKey(k.key)
      end, function(v)
        BRs()["show_" .. k.key] = v and "1" or "0"
        if v and C.chat.history then
          C.chat.history[k.key] = "1"
          if C.chat.history.enable == "0" then C.chat.history.enable = "1" end
        end
        BarUp()
      end)
    end
    W.Check(p, "Channels in a # menu", "One # button lists the channels - tidier. Off: a button each.",
      function() return CBm() and CBm().LGet("chanmenu") == "1" end, function(v) if CBm() then CBm().LSet("chanmenu", v and "1" or "0") end BarUp() end)
    W.Check(p, "Click the title for a menu", "The title lists your chat windows, Whispers, every channel and the raid chat.",
      function() return C.chat.bar.titlemenu ~= "0" end, function(v) C.chat.bar.titlemenu = v and "1" or "0" BarUp() end)
    W.Check(p, "Same bar on the right chat", "The right chat gets this bar too, as a top row.",
      function() return C.chat.bar.right == "1" end, function(v) C.chat.bar.right = v and "1" or "0" BarUp() if CBm() and CBm().PaintRight then CBm().PaintRight() end end)

    local function BR() return C.chat.bar end
    W.Card(p, "Alerts and glow", { tip = "How a button with something new calls you. The preview has 3 new whispers." })
    local alerts = {
      { key = "pulse", label = "Pulse (a breathing light)" }, { key = "glow", label = "Glow (a soft halo)" },
      { key = "shine", label = "Shine (a light sweeping across)" }, { key = "flash", label = "Flash (blinks)" },
      { key = "none", label = "None (just the count)" } }
    for _, s in ipairs(pfUI.glow and pfUI.glow.STYLES or {}) do table.insert(alerts, { key = "g:" .. s.key, label = "Glow: " .. (s.name or s.key) }) end
    W.Dropdown(p, "New message effect", nil, alerts,
      function() return C.chat.bar.alert or "pulse" end, function(v) C.chat.bar.alert = v BarUp() end)
    W.Color(p, "Effect colour", nil, function()
      local r, g, b = GetStringColor(C.chat.bar.alertcolor or ".3,1,.4,1")
      return tonumber(r) or .3, tonumber(g) or 1, tonumber(b) or .4, 1
    end, function(r, g, b) C.chat.bar.alertcolor = ColStr(r, g, b) BarUp() end, function() return ".3,1,.4,1" end)
    Sld(p, "Effect speed", nil, .5, 3, .25, function() return C.chat.bar end, "alertspeed", function(v) return v .. "x" end, BarUp)
    Chk(p, "Channels too", "Guild, officer, party and the rest call you the same way.",
      function() return C.chat.bar end, "alertchan", BarUp)
    W.Dropdown(p, "Glowing words", nil, {
      { key = "frame", label = "As the frame does (Neon)" }, { key = "off", label = "Never" }, { key = "lit", label = "The open one" },
      { key = "alerts", label = "New messages" }, { key = "both", label = "Both" } },
      function() return C.chat.bar.textglow or "frame" end, function(v) C.chat.bar.textglow = v BarUp() end)

    W.Card(p, "Fade when idle", { tip = "The buttons and the strip fade while you are not using the chat." })
    Chk(p, "Fade when idle", "They come back the moment you point at the chat.", BR, "fade", BarUp)
    Sld(p, "Faded opacity", "0% = gone until you point at the chat.", 0, 1, .05, BR, "fadealpha", O.Pct, BarUp)
    Sld(p, "Fade after", nil, 1, 30, 1, BR, "fadedelay", O.Sec, BarUp)
  end

  -- ---------------------------------------------------------------- the Panels tab

  -- (28 Nov 2026, user: "we should be able to edit the bottom bars text also on the panel tab. I think this could also be
  -- laid out better and it should be priod up the list more") pfUI's Panel page (gui.lua, hidden by O.replaced) as an
  -- Octo page, second tab: the strips' words (C.panel.ot*, chat-bar.lua CB.StripTextStyle) with a live preview, what
  -- each slot shows, sizes, clock, hiding, and the panel arrow (its own tab before; O.ALIAS.chpanel).
  local function PN() return C.panel end
  local function StripUp() if CBm() and CBm().ApplyStrip then CBm().ApplyStrip() end BarUp() end
  local function SlotValues()
    local out = {}
    local vals = pfUI.gui and pfUI.gui.dropdowns and pfUI.gui.dropdowns.panel_values or {}
    for _, s in ipairs(vals) do
      local _, _, k, l = string.find(s, "^([^:]+):(.*)$")
      if k then table.insert(out, { key = k, label = l }) end
    end
    if table.getn(out) == 0 then out = { { key = "none", label = "Disable" } } end
    return out
  end
  local BuildArrowCards
  local function BuildPanels(p)
    local cb = CBm()
    W.Heading(p, "Panels", { about = "The info strips under the chats (guild, durability, friends, fps, clock, gold) and the "
      .. "minimap's: their words, what each slot shows, their size and when they hide. On the new chat the left strip takes "
      .. "the frame's colours (Design tab). The strips' colour and opacity: Design tab, Bar backgrounds." })
    -- (3 Dec 2026, no option twice) Bar backgrounds stays on the Design tab only

    W.Card(p, "Text on the strips", { tip = "Both strips' words. Auto: the new chat's frame lettering (UpsiUI's own on the old chat)." })
    if cb and cb.Preview then
      local row = W.Row(p, 132, 0, 6)
      local pw = math.min(row:GetWidth() or 560, 760)
      cb.Preview(row, pw, 132, { inset = 12, x = math.floor(((row:GetWidth() or pw) - pw) / 2) })
    end
    local fonts = { { key = "auto", label = "Auto (the frame's / UpsiUI's)" } }
    for _, f in ipairs((cb and cb.FONTS) or {}) do table.insert(fonts, { key = f.key, label = f.label }) end
    W.Dropdown(p, "Font", nil, fonts, function() return PN().otfont or "auto" end, function(v) PN().otfont = v StripUp() end)
    W.Slider(p, "Text size", "0 = auto.", 0, 18, 1, function() return tonumber(PN().otsize) or 0 end,
      function(v) PN().otsize = tostring(v) StripUp() end, function(v) return v == 0 and "auto" or (v .. " px") end)
    W.Dropdown(p, "Text edge", nil, { { key = "auto", label = "Auto" }, { key = "shadow", label = "Shadow" },
      { key = "outline", label = "Outline" }, { key = "none", label = "None" } },
      function() return PN().otedge or "auto" end, function(v) PN().otedge = v StripUp() end)
    W.Check(p, "Own text colour", "Off: as UpsiUI colours it. Values UpsiUI colours itself (fps, durability) keep theirs.",
      function() return PN().otcolor ~= nil and PN().otcolor ~= "" end,
      function(v) PN().otcolor = v and "1,1,1,1" or "" StripUp() end)
    W.Color(p, "Text colour", nil, function()
      local r, g, b = GetStringColor((PN().otcolor ~= "" and PN().otcolor) or "1,1,1,1")
      return tonumber(r) or 1, tonumber(g) or 1, tonumber(b) or 1, 1
    end, function(r, g, b) PN().otcolor = ColStr(r, g, b) StripUp() end)
    W.Check(p, "CAPITALS", "The strips' words in capitals.", function() return PN().otcase == "upper" end,
      function(v) PN().otcase = v and "upper" or "normal" StripUp() end)

    -- (28 Nov 2026, user: "make the panel info editable the same with stuff or glows on info")
    W.Card(p, "Labels, values and glow", { tip = "\"Guild: 10\": the label is \"Guild:\", the value \"10\"; in \"100% Armor\" the number is the value. Words UpsiUI colours itself (fps, latency) keep their colours." })
    local function Pick(label, key, def)
      W.Check(p, "Own " .. string.lower(label), nil, function() return (PN()[key] or "") ~= "" end,
        function(v) PN()[key] = v and def or "" StripUp() end)
      W.Color(p, label, nil, function()
        local r, g, b = GetStringColor((PN()[key] ~= "" and PN()[key]) or def)
        return tonumber(r) or 1, tonumber(g) or 1, tonumber(b) or 1, 1
      end, function(r, g, b) PN()[key] = ColStr(r, g, b) StripUp() end)
    end
    Pick("Label colour", "otlabel", ".62,.64,.7,1")
    Pick("Value colour", "otvalue", "1,1,1,1")
    W.Dropdown(p, "Glow on the words", nil, { { key = "0", label = "None" }, { key = "soft", label = "Soft" }, { key = "strong", label = "Strong" } },
      function() return PN().otglow or "0" end, function(v) PN().otglow = v StripUp() end)
    -- (off: the glow takes the frame's accent)
    Pick("Glow colour", "otglowcolor", "1,.82,.3,1")
    W.Check(p, "Dividers between slots", "A thin line between the three things a strip shows.",
      function() return PN().otdivs == "1" end, function(v) PN().otdivs = v and "1" or "0" StripUp() end)

    W.Card(p, "What each slot shows", { tip = "Three slots on each strip. The bar under the map: Minimap > Buttons and text. Takes a reload." })
    local vals = SlotValues()
    local function Slot(label, group, key)
      W.Dropdown(p, label, nil, vals, function() return group()[key] end, function(v) group()[key] = v Reload() end)
    end
    Slot("Left strip: left", function() return C.panel.left end, "left")
    Slot("Left strip: middle", function() return C.panel.left end, "center")
    Slot("Left strip: right", function() return C.panel.left end, "right")
    Slot("Right strip: left", function() return C.panel.right end, "left")
    Slot("Right strip: middle", function() return C.panel.right end, "center")
    Slot("Right strip: right", function() return C.panel.right end, "right")

    W.Card(p, "Size", { tip = "0 = as before (the chat's width, UpsiUI's height). Takes a reload." })
    local function Size(label, group, key, max)
      O.PfSld(p, label, nil, 0, max, 1, group, key, Reload, function(v) return v == 0 and "auto" or (v .. " px") end)
    end
    Size("Left strip width", function() return C.panel.left end, "pwidth", 900)
    Size("Left strip height", function() return C.panel.left end, "pheight", 40)
    Size("Right strip width", function() return C.panel.right end, "pwidth", 900)
    Size("Right strip height", function() return C.panel.right end, "pheight", 40)

    W.Card(p, "Clock and more", { tip = "Takes a reload." })
    O.PfChk(p, "24 hour clock", nil, function() return C.global end, "twentyfour", Reload)
    O.PfChk(p, "Seconds on the clock", nil, PN, "seconds", Reload)
    O.PfChk(p, "Server time", "Off: your computer's time.", function() return C.global end, "servertime", Reload)
    O.PfChk(p, "Colour fps and latency", "Green, yellow, red by how good they are.", PN, "fpscolors", Reload)
    O.PfChk(p, "Bag space: regular bags only", "Quivers, ammo and soul bags not counted.", function() return C.panel.bag end, "ignorespecial", Reload)
    O.PfChk(p, "Use the unit frames' font", "The strips in the unit frames' font instead of the main one (when the text font is Auto).", PN, "use_unitfonts", Reload)


    W.Card(p, "Hide when not used", { tip = "A panel hides until the mouse comes to it. Takes a reload." })
    O.PfChk(p, "Left chat", nil, PN, "hide_leftchat", Reload)
    O.PfChk(p, "Right chat", nil, PN, "hide_rightchat", Reload)
    O.PfChk(p, "Minimap strip", nil, PN, "hide_minimap", Reload)
    O.PfChk(p, "Micro bar", nil, PN, "hide_microbar", Reload)

    BuildArrowCards(p)
  end

  local function BuildWindows(p)
    W.Heading(p, "Chat", { on = O.ModuleSwitch("chat", "Chat"), about = "Your chat panels, their tabs and windows. Old or "
      .. "New chat: the switch at the top; the new chat's looks: the Design tab. \"Show test lines in my chat\" puts a line "
      .. "of every kind in your real chat." })
    W.Card(p, "Windows", { tip = "Which chat windows and tabs you have, and the quickest look settings. \"Show test lines\" "
      .. "fills your real chat with a line of every kind so you see each change." })
    -- (3 Dec 2026, no option twice) timestamps, class colours and short channels: the Messages page
    local ON_MESSAGES = { time = true, class = true, short = true }
    for _, t in ipairs(CH.TOGGLES) do
      local tog = t
      if not ON_MESSAGES[tog.key] then W.Check(p, tog.label, tog.tip, function() return tog.on() end, function(v) pcall(tog.set, v) Up() end) end
    end
    W.Buttons(p, { { "Show test lines in my chat", CH.TestLines, 200, "A line of every kind in your real chat, so you see "
      .. "the real thing. Only you see them." } })
    W.Card(p, "Looks", { tip = "Timestamps, channel names, colours, background and dock in one click. Some parts take a reload." })
    Looks(p)
    -- (3 Dec 2026, no option twice) Blizzard's own chat and panels: the Blizzard UI page
    W.Card(p, "Left window",{ tip = "The main chat panel. Move it with Move frames." })
    Sld(p, "Width", nil, 200, 900, 1, LF, "width", Px)
    Sld(p, "Height", nil, 80, 600, 1, LF, "height", Px)
    -- (28 Nov 2026: picking a colour turns "My own colours" on - before, it did nothing until that was ticked)
    Chk(p, "My own colours", "Off: UpsiUI's panel colours.", GL, "custombg")
    -- (3 Dec 2026, no option twice) the background colour and its opacity: Design tab > Chat window
    Color(p, "Border", nil, GL, "border", function() GL().custombg = "1" Up() if CBm() then CBm().ApplyChatBG() end end)
    Chk(p, "Shadow", "A soft shadow round the panels. Takes a reload.", GL, "frameshadow", Reload)
    W.Card(p, "Loot & Spam window", { tip = "A second panel on the right for loot, experience, reputation and skills." })
    W.Check(p, "Use it", nil, function() return RT().enable == "1" end, function(v)
      if pfUI.chat and pfUI.chat.SetupRightChat then pfUI.chat.SetupRightChat(v) else RT().enable = v and "1" or "0" end
      Up()
    end)
    Sld(p, "Width", nil, 200, 900, 1, RT, "width", Px)
    Sld(p, "Height", nil, 80, 600, 1, RT, "height", Px)
    W.Card(p, "Tabs and dock", { tip = "The tabs over each chat panel." })
    Chk(p, "Dock background", "A dark strip behind the tabs. Takes a reload.", GL, "tabdock", Reload)
    Chk(p, "Tabs on mouse-over only", "Takes a reload.", GL, "tabmouse", Reload)
    Chk(p, "Tabs flash on new messages", nil, GL, "chatflash")
    W.Card(p, "Lines", { tip = "How many lines a window keeps, fading and scrolling." })
    Sld(p, "Lines kept", nil, 128, 1000, 1, GL, "maxlines")
    Chk(p, "Fade old lines", nil, GL, "fadeout")
    Sld(p, "Fade after", nil, 5, 600, 5, GL, "fadetime", function(v) return v .. " s" end)
    Sld(p, "Mouse wheel speed", "Lines a wheel step scrolls.", 1, 10, 1, GL, "scrollspeed")
    Chk(p, "Sticky channels", "Enter keeps the last channel you typed in (whisper, officer, raid warning, channels).", GL, "sticky", Reload)
    Chk(p, "Keep chat history", "Your chat comes back after a reload or relog.", TX, "history", Reload)
    -- (12 Dec 2026, JCriterio) the only idle fade: a whole panel together, back on a message, the mouse or Enter
    local PFD = function() return C.chat.panelfade end
    W.Card(p, "Fade when idle", { tip = "A whole panel - its chat windows, tabs and the bars they are docked on - fades as one "
      .. "when nothing happens. A new message, the mouse over it or pressing Enter brings it back at once. Off by default." })
    Chk(p, "Fade the chat panel", "The left panel: the chat windows, their tabs and the bar under them.", PFD, "left")
    Chk(p, "Fade the right panel", "The right panel and what is docked on it.", PFD, "right")
    Sld(p, "Fade after", nil, 2, 60, 1, PFD, "delay", function(v) return v .. " s" end)
    Sld(p, "Fade to", "0 = gone until something happens.", 0, 90, 5, PFD, "alpha", function(v) return v .. "%" end)
  end

  local function BuildMessages(p)
    W.Heading(p, "Messages", { about = "How every line reads: the time in front, channel tags, names, links and whispers." })
    -- (24 Nov 2026: no big preview on the chat pages - "Show test lines in my chat" on Windows)
    O.CardTabs(p, {
      { "lines", "How lines read", "INV_Scroll_03", { "Timestamps", "Channel names", "Names", "Links", "Text" } },
      { "alerts", "Whispers and alerts", "INV_Misc_Bell_01", { "Whispers", "Highlights", "Sounds" } },
      { "filters", "Filters", "INV_Misc_Spyglass_02", { "Filters" } },
    })
    W.Card(p, "Timestamps")
    Chk(p, "Show the time", nil, TX, "time")
    Drop(p, "Format", nil, TIMEFORMATS, TX, "timeformat")
    Edit(p, "Own format", "Like %H:%M:%S (hours, minutes, seconds; %I = 12-hour, %p = AM / PM).", TX, "timeformat")
    Drop(p, "Brackets", "Takes a reload.", BRACKETS, TX, "timebracket", Reload)
    Color(p, "Colour", "Takes a reload.", TX, "timecolor", Reload)
    W.Card(p, "Channel names")
    Chk(p, "Channel numbers only", "[2] instead of [2. Trade].", TX, "channelnumonly")
    Drop(p, "Brackets", "Round the tags and names. Takes a reload.", BRACKETS, TX, "bracket", Reload)
    Edit(p, "Own tags", "Your own short tag per channel, like: Trade=T, LookingForGroup=LFG, World=W, LocalDefense=LD. "
      .. "A channel listed here shows its tag instead of its number.", PL, "tags")
    W.Card(p, "Names")
    Chk(p, "Class colours", nil, TX, "classcolor")
    Chk(p, "Level next to names", "From everyone the game has shown you (group, target, mouse-over, /who).", PL, "levels")
    Chk(p, "Colour unknown classes", nil, TX, "tintunknown")
    Color(p, "Unknown class colour", nil, TX, "unknowncolor")
    Chk(p, "Look up unknown classes", "Asks /who for names it has not seen. Experimental.", TX, "whosearchunknown")
    Chk(p, "Clickable names", "Names in system messages become links.", TX, "playerlinks", Reload)
    W.Card(p, "Links")
    Chk(p, "Web links", "Addresses become links you can copy.", TX, "detecturl")
    Chk(p, "Item tooltip on mouse-over", "Takes a reload.", TX, "mouseover", Reload)
    W.Card(p, "Whispers", { tip = "Incoming whispers stand out. Whisper windows of their own come in phase 3." })
    Chk(p, "Own whisper look", "[W] tags and their own colour. Takes a reload.", GL, "whispermod", Reload)
    Color(p, "Incoming whisper colour", "Takes a reload.", GL, "whisper", Reload)
    W.Card(p, "Text")
    Chk(p, "Text shadow", "Takes a reload.", TX, "outline", Reload)

    -- chat-plus.lua (Prat's ideas)
    local CT = pfUI.sctB and pfUI.sctB.SCT
    local sounds = { { key = "none", label = "No sound" } }
    for _, s in ipairs(CT and CT.SOUNDS or { { key = "TellMessage", label = "Whisper" }, { key = "RaidWarning", label = "Raid warning" } }) do
      if s.key and s.key ~= "none" then table.insert(sounds, { key = s.key, label = s.label }) end
    end
    local function Sound(p2, label, key)
      W.Dropdown(p2, label, "Picking one plays it.", sounds, function() return PL()[key] or "none" end, function(v)
        PL()[key] = v
        if pfUI.chatPlus then pfUI.chatPlus.Play(v) end
      end)
    end
    W.Card(p, "Highlights", { tip = "Your name and words you pick stand out in chat, with a sound and a popup if you like." })
    Chk(p, "My name", "Your name in other people's messages.", PL, "mention")
    Color(p, "Name colour", nil, PL, "mentioncolor")
    Edit(p, "Words", "Words to highlight, like: Onyxia, summon, guild bank (at least 3 letters each).", PL, "words")
    Color(p, "Word colour", nil, PL, "wordcolor")
    Sound(p, "Sound", "mentionsound")
    Chk(p, "Popup", "The line in big letters at the top of the screen for a few seconds.", PL, "mentionpopup")
    W.Buttons(p, { { "Try the popup", function()
      if pfUI.chatPlus then pfUI.chatPlus.Popup("Malfurion: Anyone seen " .. (UnitName("player") or "you") .. "?") pfUI.chatPlus.Play(PL().mentionsound) end
    end, 120, nil, on = function() return pfChatMention and pfChatMention:IsShown() end } })
    W.Card(p, "Sounds", { tip = "A sound when a message of that kind comes in (not your own)." })
    if pfUI.chatPlus then
      for _, k in ipairs(pfUI.chatPlus.KINDS) do Sound(p, k[2], "sound_" .. k[1]) end
    end
    W.Card(p, "Filters", { tip = "Less spam: lines from players that have a word you hide, or say the same thing again too soon." })
    Edit(p, "Hide lines with", "Words, like: gold, cheap, www (lines from players only).", PL, "hide")
    Sld(p, "Same line again within", "0 = off.", 0, 120, 5, PL, "throttle", function(v) return v == 0 and "off" or (v .. " s") end)
    O.TabFilter(p)
  end

  -- chat-whispers.lua: windows of their own
  local function WS() return C.chat.whisper end
  local function BuildWhispers(p)
    W.Heading(p, "Whispers", { on = O.ModuleSwitch("chat-whispers", "Whisper window"), about = "One whisper window: a tab per person down the left, "
      .. "their conversation and a box to answer in, one bar on top for invite, target, who, fold and close - or a tab in the left chat. "
      .. "A new whisper never takes the tab you are on: its tab lights up and counts. Tab in the answer box jumps to the next unread one." })
    -- (24 Nov 2026: no big preview)
    local WHm = pfUI.whispers
    W.Card(p, "Whisper windows", { tip = "How whispers show up." })
    Drop(p, "Whispers go", nil, { { key = "window", label = "In the whisper window" }, { key = "tab", label = "In a Whispers tab" },
      { key = "off", label = "In the chat only" } }, WS, "mode", function()
      -- the tab follows the choice
      for _, t in ipairs(CH.TOGGLES) do
        if t.key == "whispers" then
          local want = WS().mode == "tab"
          if t.on() ~= want then pcall(t.set, want) end
        end
      end
      if WHm then WHm.ApplyChat() end
      if CH.Layout then CH.Layout() end
    end)
    Drop(p, "The window sits", "Inside the chat: conversations open in the new chat itself. Floating: a window of its own in front of the rest - "
      .. "it opens above the chat, drag its bar to move it and its corner to size it. The old chat always has the floating one.",
      { { key = "chat", label = "Inside the chat" }, { key = "float", label = "Floating, on its own" } }, WS, "place", function()
      if WHm and WHm.ApplyPlace then WHm.ApplyPlace() end
    end)
    W.Check(p, "Also in the chat", "Off: whispers show only in their windows.", function() return WS().alsochat == "1" end,
      function(v) WS().alsochat = v and "1" or "0" if WHm then WHm.ApplyChat() end end)
    Drop(p, "In combat", "What a new whisper does while you fight.", { { key = "pop", label = "Opens at once" },
      { key = "fold", label = "Opens folded" }, { key = "wait", label = "Waits until the fight ends" } }, WS, "combat", function() end)
    local CT = pfUI.sctB and pfUI.sctB.SCT
    local sounds = { { key = "none", label = "No sound" } }
    for _, s in ipairs(CT and CT.SOUNDS or { { key = "TellMessage", label = "Whisper" } }) do
      if s.key and s.key ~= "none" then table.insert(sounds, { key = s.key, label = s.label }) end
    end
    W.Dropdown(p, "Sound", "On a new whisper (the game plays its own too). Picking one plays it.", sounds,
      function() return WS().sound or "none" end, function(v)
        WS().sound = v
        if pfUI.chatPlus then pfUI.chatPlus.Play(v) end
      end)
    W.Buttons(p, {
      { "Open a test window", function() if WHm then WHm.Test() end end, 150,
        "Made-up conversations with Thrall and two bidders: try the tabs, type in it - nothing is sent.",
        on = function() return WHm and WHm.windows[WHm.TEST] and WHm.windows[WHm.TEST]:IsShown() end },
      { "Close all", function() if WHm then WHm.CloseAll() end end, 100, "Every tab and the window (conversations are kept)." },
      { "Put it back above the chat", function() if WHm and WHm.ResetPlace then WHm.ResetPlace() end end, 180, "The floating window, if you lost it or moved it." },
    })
    W.Card(p, "Window look", { tip = "Drag the bar to move the window, its corner to size it." })
    local function Re()
      if not WHm then return end
      local H = WHm.hub
      if H then
        H:SetWidth(tonumber(WS().hubwidth) or 440)
        if not H.folded then H:SetHeight(tonumber(WS().hubheight) or 230) end
        H.list:SetWidth(tonumber(WS().tabwidth) or 120)
      end
      WHm.PaintAll()
      WHm.Layout()
    end
    Sld(p, "Width", nil, 280, 900, 10, WS, "hubwidth", Px, Re)
    Sld(p, "Height", nil, 130, 700, 10, WS, "hubheight", Px, Re)
    Sld(p, "Name tabs width", "The list of people down the left.", 70, 220, 5, WS, "tabwidth", Px, Re)
    Sld(p, "Text size", nil, 8, 20, 1, WS, "fontsize", Px, Re)
    Sld(p, "Lines kept per person", "Shown again when their tab opens.", 0, 200, 10, WS, "history")
    W.Live(p, function()
      return "|cffffd100/whispers|r reopens everyone you talked to   |cffffd100/whispers close|r closes them   "
        .. "|cffffd100/whispers test|r a test window   right-click a tab closes it   shift-click the bar's x closes all"
    end)

    -- (23 Nov 2026) chat history: modules/chat-history.lua keeps it, the whisper window shows it
    local function HS() return C.chat.history end
    local function Lay() if WHm then WHm.Layout() end end
    W.Card(p, "Chat history", { tip = "Whispers, guild, officer, party, raid and battleground chat kept for days, per character. In "
      .. "the whisper window: History at the top of the list opens old whispers, the row of letters at the bottom opens a "
      .. "channel's history (and you can talk there from the box), the small arrow on the dividing line hides the list." })
    Chk(p, "Keep chat history", "Off: nothing new is kept (what is kept stays until it is too old).", HS, "enable")
    Sld(p, "Keep for", "Older lines are dropped at login.", 1, 60, 1, HS, "days", function(v) return v .. (v == 1 and " day" or " days") end)
    Sld(p, "Most lines a channel keeps", "A busy guild's month fits in 4 000. Each person's whispers keep a quarter of this.",
      500, 10000, 500, HS, "max", function(v) return pfUI.honor and pfUI.honor.Fmt and pfUI.honor.Fmt(v) or tostring(v) end)
    Chk(p, "Whispers", nil, HS, "whisper")
    Chk(p, "Guild", nil, HS, "guild", Lay)
    Chk(p, "Officer", nil, HS, "officer", Lay)
    Chk(p, "Party", nil, HS, "party", Lay)
    Chk(p, "Raid and raid warnings", nil, HS, "raid", Lay)
    Chk(p, "Battleground", nil, HS, "bg", Lay)
    Chk(p, "Say and yell", "Busy cities fill this fast.", HS, "say", Lay)
    Chk(p, "Channel row in the window", "The G O P R B S buttons at the bottom of the whisper window's list.", WS, "channels", Lay)
    W.Buttons(p, {
      { "Open guild history", function() if WHm and WHm.OpenChannel then WHm.OpenChannel("guild") end end, 150,
        "The whisper window on your guild's history (/chathistory raid, party ...)." },
      { "Old whispers", function() if WHm and WHm.HistoryMenu then WHm.HistoryMenu(this) end end, 120,
        "Everyone you whispered with in the kept days." },
    })
  end

  -- (31 Oct 2026, user: menus "overwhelming": Tools had three small cards on a
  -- page of its own - they are under Typing now)
  local function ToolCards(p)
    W.Card(p, "Invites")
    Chk(p, "Alt-click a name to invite", nil, PL, "altinvite")
    Chk(p, "Invite on a whispered word", "Someone whispering just that word gets an invite (when you can invite).", PL, "autoinvite")
    Edit(p, "The word", nil, PL, "inviteword")
    W.Card(p, "Scrolling")
    Chk(p, "Shift / Ctrl + wheel jumps", "Shift + wheel: top or bottom. Ctrl + wheel: a page.", PL, "wheeljump")
    W.Card(p, "Search")
    Sld(p, "Lines kept for /find", nil, 50, 1000, 50, PL, "findlines")
    W.Live(p, function()
      return "|cffffd100/find word|r  the last lines with that word, from every window\n"
        .. "|cffffd100/tt message|r  whisper your target (no message: starts one)\n"
        .. "|cffffd100/clear|r  empties the window you are looking at (|cffffd100/clear all|r: every window)\n"
        .. "|cffffd100Copy|r  the small note button on the left chat's tabs copies the chat (UpsiUI's)"
    end, 4)
  end

  local function BuildInput(p)
    W.Heading(p, "Typing and tools", { about = "The box you type in, speech bubbles, invites, scrolling, searching and commands." })
    -- (24 Nov 2026: no big preview)
    W.Card(p, "Typing box")
    Sld(p, "Width", "0 = as wide as the bar it sits on. Takes a reload.", 0, 1000, 1, TX, "input_width", Px, Reload)
    Sld(p, "Height", "0 = 22. Takes a reload.", 0, 40, 1, TX, "input_height", Px, Reload)
    W.Card(p, "Chat bubbles")
    W.Check(p, "Bubbles", "Speech bubbles over players who talk near you.",
      function() return GetCVar("chatBubbles") == "1" end, function(v) SetCVar("chatBubbles", v and "1" or "0") end)
    W.Check(p, "Party bubbles", nil,
      function() return GetCVar("chatBubblesParty") == "1" end, function(v) SetCVar("chatBubblesParty", v and "1" or "0") end)
    Chk(p, "Bubble borders", "Takes a reload.", BB, "borders", Reload)
    Sld(p, "Bubble opacity", "Takes a reload.", 0, 1, .05, BB, "alpha", function(v) return math.floor(v * 100 + .5) .. "%" end, Reload)
    ToolCards(p)
  end

  -- the arrow on the bottom-right bar (25 Oct 2026: off for the user, wanted
  -- by a friend for the Loot & Spam window): on / off and what it shows and
  -- hides. Move frames: right-click that bar opens this page.
  -- (28 Nov 2026: a card on the Panels tab now, no tab of its own; O.ALIAS.chpanel opens Panels)
  BuildArrowCards = function(p)
    W.Card(p, "Panel arrow", { tip = "The small arrow at the right end of the bottom-right strip (time and fps), as UpsiUI always "
      .. "had it: a click opens or shuts the window above it. Loot & Spam: the window opens with Loot & Spam in it, and on "
      .. "shutting Loot & Spam goes back to a tab in the left chat. Meters: the window opens with your meter windows docked "
      .. "in it, side by side. In Move frames, right-click that strip to come here." })
    W.Check(p, "The arrow", "The small arrow at the right end of the bottom-right strip.",
      function() return C.panel.arrow == "1" end, function(v)
        C.panel.arrow = v and "1" or "0"
        if pfUI.panel and pfUI.panel.ArrowApply then pfUI.panel.ArrowApply() end
      end)
    W.Dropdown(p, "The window above the bar holds", nil,
      { { key = "chat", label = "Loot & Spam (as before)" }, { key = "meters", label = "Meter windows, docked" } },
      function() return C.panel.arrowmode or "chat" end,
      function(v) if pfUI.panel and pfUI.panel.ArrowMode then pfUI.panel.ArrowMode(v) else C.panel.arrowmode = v end end)
    -- (which meter windows dock: Meters > Windows, "Where your windows go")
    W.Buttons(p, { { "Open / shut it now", function() if pfUI.panel and pfUI.panel.ArrowToggle then pfUI.panel.ArrowToggle() end end,
      150, "What a click on the arrow does.", role = "go" },
      { "Which meter windows dock  >", function()
        if pfUI.plates and pfUI.plates.OpenSection then pfUI.plates.OpenSection("mtwindows", "Where your windows go") else O:Open("mtwindows") end
      end, 200, "Meters > Windows: tick the meter windows that sit in the panel's window.", role = "open" } })
  end

  -- (replaced first: AddPage rebuilds the topic list)
  O.replaced[T["Chat"]], O.replaced["Chat"] = true, true
  O.replaced[T["Panel"]], O.replaced["Panel"] = true, true
  O:AddPage("Chat", "chdesign", "Design", BuildDesign)
  O:AddPage("Chat", "chpanels", "Panels", BuildPanels)
  O:AddPage("Chat", "chwindows", "Windows", BuildWindows)
  O:AddPage("Chat", "chmessages", "Messages", BuildMessages)
  O:AddPage("Chat", "chwhispers", "Whispers", BuildWhispers)

  -- chat-raid.lua: the raid chat window (20 Nov 2026)
  local function RS() return C.chat.raidchat end
  local function BuildRaid(p)
    local RCm = pfUI.raidchat
    W.Heading(p, "Raid chat", { on = O.ModuleSwitch("chat-raid", "Raid chat"), about = "A combat-ready chat window for raids: raid chat and "
      .. "warnings (calls stand out, the \"+\" answers gather under them), taunts, overaggro, the healers' mana after a fight, the "
      .. "master looter's links and epic loot. Links and names click as in any chat; the box at the bottom talks to the raid." })
    W.Buttons(p, {
      { "Show a test raid", function() if RCm then RCm.Test() end end, 150,
        "A made-up raid in the window: a call with its + answers, a taunt, a resist, an overaggro, loot and healer mana.",
        on = function() return RCm and RCm.test end },
      { "End the test", function() if RCm then RCm.EndTest() end end, 110, "Clears the made-up lines." },
    })
    local function Up() if RCm then RCm.Roster() end end
    W.Card(p, "When it shows", { tip = "It opens by itself when you join a raid." })
    Chk(p, "Open in a raid", "Shows the window when you join a raid.", RS, "auto")
    Chk(p, "Hide when you leave", nil, RS, "autohide")
    Chk(p, "Quiet the other chat in raids", "No General / Trade / LFG / World channels in your chat windows while you are in a raid. "
      .. "Back the moment you leave (or click Q on the window).", RS, "quietch", Up)
    Chk(p, "Also say, yell and emotes", "Quiet those too while in a raid.", RS, "quietsay", Up)
    W.Card(p, "What it shows", { tip = "Only what matters in a fight." })
    Chk(p, "Everyone's raid chat", "Off: only the leader's and assists' calls, raid warnings and the master looter's links.", RS, "raid")
    Chk(p, "Gather the + answers", "\"+\", \"1\", \"ok\"... under a call become one line: + 4 heard: names.", RS, "acks")
    Chk(p, "Taunts", "Who taunted what, and resists, misses, dodges and parries (SuperWoW shows every taunt; without it only the failed ones).", RS, "taunts")
    Chk(p, "Overaggro", "A boss turning to someone who is not tanking it, and tank swaps.", RS, "aggro")
    Chk(p, "Elites too", "Overaggro on raid trash elites as well as bosses.", RS, "elites")
    Chk(p, "Healer mana after a fight", "Priests, druids, shamans and paladins, lowest first, with the average.", RS, "mana")
    Sld(p, "Fights shorter than this say nothing", nil, 0, 120, 5, RS, "manafight", function(v) return v .. " s" end)
    Chk(p, "Loot", "Items the raid receives.", RS, "loot")
    Drop(p, "Loot from", nil, { { key = "2", label = "Uncommon (green)" }, { key = "3", label = "Rare (blue)" },
      { key = "4", label = "Epic (purple)" }, { key = "5", label = "Legendary (orange)" } }, RS, "lootq", function() end)
    W.Card(p, "Window look", { tip = "Drag the bar to move it, the corner to size it." })
    local function Re()
      local F = RCm and RCm.frame
      if not F then return end
      F:SetWidth(tonumber(RS().width) or 400)
      if not F.folded then F:SetHeight(tonumber(RS().height) or 220) end
      RCm.Paint()
    end
    Sld(p, "Width", nil, 240, 900, 10, RS, "width", Px, Re)
    Sld(p, "Height", nil, 110, 700, 10, RS, "height", Px, Re)
    Sld(p, "Text size", nil, 8, 20, 1, RS, "fontsize", Px, Re)
    W.Live(p, function()
      return "|cffffd100/raidchat|r shows / hides it   |cffffd100/raidchat test|r a test raid   |cffffd100/raidchat quiet|r quiet chat on / off"
    end)
  end
  O:AddPage("Chat", "chraid", "Raid chat", BuildRaid)

  -- adverts.lua: group, PvP, trade and guild adverts from chat (22 Dec 2026)
  local function AD() return C.chat.adverts end
  local function BuildAdverts(p)
    local Am = pfUI.adverts
    W.Heading(p, "Adverts", { on = { function() return AD().enable == "1" end, function(v)
        AD().enable = v and "1" or "0"
        if Am then Am.Apply() end
      end, "Adverts on or off, at once. Off: it does not listen and keeps nothing in memory." },
      about = "Groups, PvP, trade and guild adverts from the chat channels you are in, sorted into a window of their own. Your chat "
        .. "stays as it is. Open it with the chat bar's button or /adverts. Reading by OctoScanner (Kropackova)." })
    W.Buttons(p, {
      { "Open the window", function() if Am then Am.Toggle() end end, 150, "Opens or shuts it.", on = function() return Am and Am.Shown() end },
      { "Show test adverts", function() if Am then Am.Test() end end, 150, "Made-up adverts and the popup, to see and place them.",
        on = function() return Am and Am.testing end },
      { "End the test", function() if Am then Am.EndTest() end end, 110, "Clears the made-up adverts." },
    })
    W.Card(p, "Tell me", { tip = "A popup or sound when an advert fits you. Click the popup to whisper; place it with Move frames." })
    Chk(p, "Tell me about adverts", "Needs a role or words below.", AD, "alert", function() end)
    Drop(p, "Groups that need a", nil, { { key = "", label = "Do not look at roles" }, { key = "tank", label = "Tank" },
      { key = "heal", label = "Healer" }, { key = "damage", label = "Damage dealer" } }, AD, "alertrole", function() end)
    Edit(p, "Only with these words", "Like: mc, brd, arcane crystal. Dungeon short names work. With a role: both must fit. Empty: every group that needs the role.", AD, "alertwords")
    Chk(p, "Popup", nil, AD, "alertpopup", function() end)
    Chk(p, "Sound", nil, AD, "alertsound", function() end)
    W.Card(p, "Whisper line", { tip = "What a click writes. {level} {class} = yours, {name} = theirs, {what} = the dungeon or item." })
    Edit(p, "To a group or guild", nil, AD, "whispergroup")
    Edit(p, "To a trader", nil, AD, "whispertrade")
    Chk(p, "Send it at once", "Off: the line waits in your typing box until you press Enter.", AD, "sendnow", function() end)
    W.Card(p, "Window", { tip = "Drag the bar to move it, the corner to size it." })
    local function Re() if Am then Am.Resize() end end
    Sld(p, "Keep adverts for", nil, 5, 60, 5, AD, "keep", function(v) return v .. " min" end, Re)
    Sld(p, "Width", nil, 480, 1000, 10, AD, "width", Px, Re)
    Sld(p, "Height", nil, 170, 700, 10, AD, "height", Px, Re)
    Sld(p, "Text size", nil, 9, 16, 1, AD, "fontsize", Px, Re)
  end
  O:AddPage("Chat", "chadverts", "Adverts", BuildAdverts)
  -- the chat translator (25 Dec 2026, user: "none of this shall put extra load on our addon"): an add-on of its own, read
  -- when it is switched on (chat-plus.lua) or when this page is opened. This is all of it that UpsiUI carries
  O:AddPage("Chat", "chtranslate", "Translator", function(p)
    if pfUI.lang.Load("UpsiUI_Translate") and pfUI.chatTranslate then return pfUI.chatTranslate.Page(p, O, W) end
    W.Heading(p, "Translator", { about = "Translates chat while you play." })
    W.Note(p, "The translator is an extra, so it costs nothing for players who do not use it. To get it, close the game, double-click \"Add languages.bat\" in the folder Interface\\AddOns\\UpsiUI and start the game again.")
  end)
  O:AddPage("Chat", "chinput", "Typing and tools", BuildInput)
  -- (the panel arrow is a card on Panels now; its old key opens that tab)
  O.ALIAS = O.ALIAS or {}
  O.ALIAS.chpanel = "chpanels"
end)
