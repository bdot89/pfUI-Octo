-- pfUI Octo: shared screens (modules/screens-share.lua), run by tests\run.lua. OCTO_DESK=<command> plays the bot with the
-- real ScreenDesk (needs Java); else a small stand-in here does.
local ok = octo_ok
local who
local SC, RL, L, S = pfUI.screens, pfUI.readylayouts, pfUI.layouts, pfUI.share
ok(SC and SC.Build and SC.Read and SC.Use and pfUI.octoui.Options.BUILD.sharedscreens, "shared screens loaded, with a page")
if not (SC and SC.Read) then return end
local C, OS = pfUI_config, pfUI.octoshare
local function Copy(t) return L.Copy(t) end
local s = L.Store()
local keep = { cfg = L.CfgCopy(), pos = Copy(C.position), lay = Copy(C.layouts), chat = C.chat, realm = GetRealmName, time = GetTime, reload = RL.Reload, shoot = RL.Shoot,
  screen = RL.Screen }
-- (the other tests' tables stay as they are: this one plays with copies)
local orig = {}
for k, v in pairs(C) do if type(v) == "table" then orig[k] = v end end
for k, v in pairs(orig) do if k ~= "layouts" then C[k] = Copy(v) end end
local reloads, now = 0, GetTime()
RL.Reload = function() reloads = reloads + 1 end
RL.Screen = function() return 1920, 1080, .7 end
RL.Shoot = function() return "1920x1080;player,300,600,400,640,0,0;target,600,600,700,640,0,0;cdm,400,650,600,690,8,1" end
_G.GetRealmName = function() return "N'Zoth" end
pfUI.env.GetRealmName = _G.GetRealmName
local bot = OS.RealmBot()
ok(bot == "Pfuiocto", "the realm's bot is known (" .. tostring(bot) .. ")")

-- what goes out
C.unitframes.player.width = "287"
C.position.pfPlayer = { anchor = "TOPLEFT", xpos = 500, ypos = -600, parent = "UIParent" }
C.position.pfTarget = { anchor = "TOPLEFT", xpos = 800, ypos = -600, parent = "UIParent", scale = 1.1 }
C.cdm.bars = { pfUI.cdm.NewBar("My secret name") }
C.cdm.bars[1].size = "41"
C.cdm.bars[1].spells = { { name = "Mortal Strike", kind = "spell" }, { name = "Bloodrage", kind = "spell" }, { name = "My macro", kind = "macro" } }
C.chat = C.chat or {}
C.chat.octo_secret = "whisper"
local text, why = SC.Build("Upsi's <b>|cffscreen")
ok(text, "a screen packs: " .. tostring(why))
local r = SC.Read(text)
ok(r and r.title == "Upsi's bcffscreen", "its name is plain letters (" .. tostring(r and r.title) .. ")")
local all = table.concat(r.lines, "\n")
ok(string.find(all, "unitframes>player>width=287", 1, true) and string.find(all, "Mortal Strike", 1, true), "sizes and cooldown spells go out")
ok(not string.find(all, "secret", 1, true) and not string.find(all, "macro", 1, true) and not string.find(all, "chat", 1, true),
  "no chat, no macros, no names of yours")
ok(string.len(text) < 8000 and not string.find(text, "[%^}|%s]") or string.find(text, "^Upsi's bcffscreen~"), "small enough: " .. string.len(text) .. " letters")

-- what comes in: a screen that means harm
local function Fake(lines, class) table.insert(lines, ".") return SC.Read("Bad one~" .. (class or "WARRIOR") .. ".1.m~1920x1080;player,1,1,2,2,0,0~1.7;80;SN;cm~" .. string.gsub(S.enc(S.compress(table.concat(lines, "\n"))), "%s", "")) end
local bad = Fake({ "@1097>768", "unitframes>player>width=99999999", "unitframes>player>height=nan", "unitframes>player>nothere=1", "chat>global>x=1", "layouts>current=X",
  "unitframes>player=1", "disabled>bags=1", "unitframes>player>width>deeper=5", "appearance>border>color=print('x')", "!pfPlayer>TOPLEFT>1e9>5>", "!UIParent>TOPLEFT>1>1>",
  "!pfTarget>TOPLEFT>-50>-9999>", "!pfChatLeft>EVIL>1>1>", "+1>size=999999>fit=abc", "*1>Fire\\ball", "*77>Frostbolt", "global>font_default=Interface\\AddOns\\Evil\\x.ttf", "=", ">", "!" })
ok(bad, "it is read")
local cfg, pos, def = L.CfgCopy(), {}, S.defaults()
local before = Copy(cfg)
SC.Write(bad, cfg, pos, def, "MAGE")
ok(L.Same(cfg.unitframes, def.unitframes) and L.Same(cfg.appearance, def.appearance), "none of its bad settings got in")
local rest = true
for k, v in pairs(before) do
  local mine = false
  for _, p in ipairs(SC.PARTS) do if p == k then mine = true end end
  if not mine and not L.Same(v, cfg[k]) then rest = false print("   " .. k) end
end
ok(rest, "nothing outside its parts was touched")
ok(not pos.UIParent and not pos.pfPlayer and not pos.pfTarget and not pos.pfChatLeft, "and no bad places")
for _, v in ipairs({ "Interface\\AddOns\\Other\\a", pfUI_DIR .. "..\\x", "C:/x", "a|b", string.rep("x", 200) }) do ok(not SC.Fits(pfUI_DIR .. "img\\bar", v), "refused: " .. string.sub(v, 1, 30)) end
ok(SC.Fits(pfUI_DIR .. "img\\bar", pfUI_DIR .. "img\\bar_tukui") and SC.Fits("1,1,1,1", ".2,.3,.4,1") and not SC.Fits("1,1,1,1", "red"), "UpsiUI's own pictures and colours are fine")
for _, v in ipairs({ "", "x", "a~b~c~d", "Bad~WARRIOR.1.m~1920x1080;player,1,1,2,2,0,0~1.7;80;SN;cm~AAAA", string.rep("A", 20000) }) do ok(not SC.Read(v), "junk is no screen") end
-- a tiny text that unpacks to megabytes
local bomb = S.compress(string.rep("a", 400000))
ok(not SC.Read("Bomb~MAGE.1.r~1920x1080;player,1,1,2,2,0,0~1.7;80;SN;cm~" .. string.gsub(S.enc(bomb), "%s", "")) and not S.decompress(bomb, 60000) and string.len(S.decompress(bomb)) == 400000, "nor is one that blows up when unpacked")

-- other screens: sides stay at the sides, the middle in the middle, the foot at the foot
local x, y = SC.Move("TOPLEFT", 10, -20, 1365, 768, 1820, 768)
ok(x == 10 and y == -20, "top left stays")
x = SC.Move("TOPLEFT", 1300, -20, 1365, 768, 1820, 768)
ok(x == 1755, "the right edge goes with the edge (" .. x .. ")")
x, y = SC.Move("TOPLEFT", 582, -700, 1365, 768, 1820, 1024)
ok(x == 809.5 and y == -956, "the middle stays the middle, the foot the foot (" .. x .. ", " .. y .. ")")
x, y = SC.Move("BOTTOM", 0, 100, 1365, 768, 1820, 1024)
ok(x == 0 and y == 100, "other anchors too")

local rate, me, guild = GetFramerate, UnitName, IsInGuild
_G.IsInGuild = function() return 1 end
pfUI.env.IsInGuild = _G.IsInGuild
_G.GetFramerate = function() return 60 end
pfUI.env.GetFramerate = _G.GetFramerate
_G.UnitName = function(u) if u == "player" then return who or "Alice" end return me(u) end
pfUI.env.UnitName = _G.UnitName
-- ---------------------------------------------------------------- between two players, over the wire
local wire = {}            -- { who, record } on its way to the bot
local realSend = _G.SendAddonMessage
who = "Alice"
_G.SendAddonMessage = function(prefix, msg, chan)
  if prefix ~= OS.TW .. "<" .. bot .. ">" then return end
  assert(chan == "GUILD" and string.len(prefix) + string.len(msg) + 1 <= 254 and not string.find(msg, "|"), "too long or a bad letter: " .. msg)
  if string.sub(msg, 1, 4) == "~O2~" then for rec in string.gfind(string.sub(msg, 5), "[^}]+") do table.insert(wire, { who, rec }) end
  elseif string.sub(msg, 1, 4) == "~OS~" then table.insert(wire, { who, string.sub(msg, 5) }) end
end
pfUI.env.SendAddonMessage = _G.SendAddonMessage
local stand = { items = {}, ups = {} }
local desk = os.getenv("OCTO_DESK")
local function Answers(batch)
  for _, b in ipairs(batch) do b[2] = string.gsub(b[2], "^pfOS~", "") end
  local out = {}
  if desk then
    local fh = io.open(os.getenv("OCTO_DESK_DIR") .. "/in.txt", "wb")
    for _, b in ipairs(batch) do fh:write(b[1] .. "\t" .. b[2] .. "\n") end
    fh:close()
    os.remove(os.getenv("OCTO_DESK_DIR") .. "/out.txt")
    local go = io.open(os.getenv("OCTO_DESK_DIR") .. "/go.txt", "wb") go:write("1") go:close()
    -- (the bot side runs beside this one: tests/ScreenDesk notes in screens-share.lua)
    local t = os.clock()
    while os.clock() - t < 10 do
      local g = io.open(os.getenv("OCTO_DESK_DIR") .. "/go.txt", "rb")
      if not g then break end
      g:close()
    end
    for line in io.lines(os.getenv("OCTO_DESK_DIR") .. "/out.txt") do
      local _, _, to, body = string.find(line, "^([^\t]+)\t([^\r]*)")
      if to then table.insert(out, { to, body }) end
    end
    return out
  end
  local function Re(to, b) table.insert(out, { to, "~SC~" .. b }) end
  for _, b in ipairs(batch) do
    local from, rec = b[1], b[2]
    local _, _, key, i, n, piece = string.find(rec, "^scr^put^(%l+)^(%d+)^(%d+)^(.*)$")
    local _, _, what, arg = string.find(rec, "^scr^(%l+)^([^%^]*)")
    if key then
      local u = stand.ups[key] or {}
      stand.ups[key] = u
      u[tonumber(i)] = piece
      local full = true
      for k = 1, tonumber(n) do if not u[k] then full = false end end
      if full then
        table.insert(stand.items, { id = "0000000" .. table.getn(stand.items) + 1, text = table.concat(u), by = from })
        Re(from, "ok^" .. key .. "^" .. stand.items[table.getn(stand.items)].id)
      end
    elseif what == "idx" then
      local rows = {}
      for _, it in ipairs(stand.items) do
        local _, _, title, kind = string.find(it.text, "^([^~]+)~([^~]+)~")
        table.insert(rows, it.id .. "." .. title .. "." .. it.by .. "." .. kind .. "." .. math.floor(time() / 86400) .. "." .. (it.uses or 0) .. ".1." .. (it.stars or 0) .. "." .. (it.stars and 1 or 0) .. "." .. ((stand.pro or {})[it.by] or ""))
      end
      Re(from, "i^" .. (5 + (stand.n or 0)) .. "^1^1^1^" .. table.concat(rows, "}"))
    elseif what == "pic" or what == "get" then
      for _, it in ipairs(stand.items) do
        if it.id == arg then
          local t = what == "pic" and (SC.Read(it.text).pic .. "~" .. SC.Read(it.text).info) or it.text
          local m = math.ceil(string.len(t) / 170)
          for k = 1, m do Re(from, (what == "pic" and "p" or "g") .. "^" .. arg .. "^" .. k .. "^" .. m .. "^" .. string.sub(t, (k - 1) * 170 + 1, k * 170)) end
        end
      end
    elseif what == "pro" then
      local _, _, name, about = string.find(rec, "^scr^pro^%l+^([^~]+)~(.*)$")
      stand.pro, stand.words, stand.n = stand.pro or {}, stand.words or {}, (stand.n or 0) + 1
      stand.pro[from], stand.words[from] = name, about
      Re(from, "pro^ok")
    elseif what == "who" then
      for _, it in ipairs(stand.items) do if it.id == arg then Re(from, "w^" .. arg .. "^" .. (stand.words[it.by] or "")) end end
    elseif what == "star" then
      local _, _, n = string.find(rec, "%^(%d)$")
      for _, it in ipairs(stand.items) do
        if it.id == arg then
          if it.by == from then Re(from, "star^" .. arg .. "^no^own") else it.stars = n * 10 Re(from, "star^" .. arg .. "^" .. it.stars .. "^1") end
        end
      end
    elseif what == "del" then
      for k = table.getn(stand.items), 1, -1 do if stand.items[k].id == arg and stand.items[k].by == from then table.remove(stand.items, k) Re(from, "del^" .. arg) end end
    end
  end
  return out
end
local lose, beat, away
-- (only the clocks this needs: the paced line and libclient's)
local clocks = {}
for _, f in ipairs(Mock.frames) do
  local fn = f.scripts.OnUpdate
  local src = fn and debug.getinfo(fn, "S").source or ""
  if string.find(src, "octoshare") or string.find(src, "libclient") then table.insert(clocks, f) end
end
ok(table.getn(clocks) >= 1, "clocks found: " .. table.getn(clocks))
local function Tick(secs)
  Mock.now, Mock.clock = Mock.now + secs, Mock.clock + secs
  for _, f in ipairs(clocks) do if f:IsVisible() and f.scripts.OnUpdate then Mock.Run(f, "OnUpdate", secs) end end
  local fn = SC.clock.scripts.OnUpdate
  if fn then Mock.Run(SC.clock, "OnUpdate", secs) end
end
local function Beat(secs)
  for _ = 1, secs * 5 do
    Tick(.1) Tick(.1)
    now = GetTime()
    if wire[1] then
      -- (a whole answer at once every 4 seconds, as many as came)
      beat = (beat or 0) + 1
      if math.mod(beat, 20) == 0 and not away then
        local batch = wire
        wire = {}
        if lose then table.remove(batch, 2) lose = nil end
        for _, a in ipairs(Answers(batch)) do
          if a[1] == who then
            _G.event, _G.arg1, _G.arg2, _G.arg3, _G.arg4 = "CHAT_MSG_ADDON", OS.TW, "\t" .. a[2], "GUILD", bot
            SC.ev:GetScript("OnEvent")()
          end
        end
      end
    end
  end
end
ok(type(Mock.Tick) == "function", "the test clock ticks")
local oldq, oldn, oldlevel, combat, silent = OS.q, OS.qn, OS.LevelOk, OS.combatUntil, OS.silentUntil
OS.q, OS.qn, OS.combatUntil, OS.silentUntil, OS.masterDownUntil, OS.twOff = {}, 0, 0, 0, 0, false
local oldbusy = OS.UserBusy
OS.UserBusy = function() return false end
SC.up, SC.down, SC.wait = nil, nil, nil
local t0 = now
local good, no = SC.Upload("Alice's arms")
ok(good, "Alice shares: " .. tostring(no))
local n = SC.up and SC.up.n or 0
ok(SC.win and SC.win:IsShown() and string.find(SC.win.title:GetText() or "", "Sharing Alice's arms", 1, true), "a window says what is happening")
local most, lastLeft = 0, 9999
for _ = 1, 8 do
  Beat(1)
  most = math.max(most, SC.Waiting())
  local _, _, a, b, c = string.find(SC.win.count:GetText() or "", "^(%d+) of (%d+) messages, (%d+) left$")
  ok(a and a + c == n and b + 0 == n and c + 0 <= lastLeft, "messages count down: " .. tostring(SC.win.count:GetText()) .. ", " .. tostring(SC.win.time:GetText()))
  lastLeft = tonumber(c) or 0
end
ok(most <= 2, "the line stays free for everything else (" .. most .. " waiting)")
SC.win:Hide()
Beat(1)
ok(SC.up and not SC.win:IsShown(), "hidden, it goes on")
SC.ShareMine()
ok(SC.win:IsShown(), "and the button brings it back")
while SC.up and now < t0 + 180 do Beat(1) end
ok(not SC.up and not SC.bad and string.find(SC.status or "", "is shared", 1, true), "it arrives: " .. tostring(SC.status) .. " (" .. n .. " pieces, " .. math.floor(now - t0) .. " s)")
who = "Bob"
local open = false
SC.Open = function() return open end
open = true
local function Look() SC.Ask() Beat(8) SC.want = { sort = "new", find = "" } SC.Filter() end
pfUI_cache.screens = nil
SC.Drop()
Look()
ok(SC.list[1] and SC.list[1].title == "Alice's arms" and SC.list[1].author == "Alice" and not SC.list[1].mine, "Bob sees it: " .. tostring(SC.list[1] and SC.list[1].title) .. ", " .. tostring(SC.status))
local it = SC.list[1] or { id = "00000000" }
SC.Run() Beat(12)
ok(SC.Picture(it.id) and table.getn(RL.Shot(SC.Picture(it.id)).boxes) == 3, "with its picture")
do
  local _, info = SC.Picture(it.id)
  local l = table.concat(SC.InfoLines(info, 1920, 1080), " / ")
  ok(string.find(l, "Parts", 1, true) and string.find(l, "CoolDownManager", 1, true) and string.find(l, "DLLs", 1, true) and string.find(l, " MB", 1, true)
    and string.find(l, "the same as yours", 1, true), "hover: screen, parts, DLLs, memory: " .. l)
  l = table.concat(SC.InfoLines("1.7.18;84;SNCU;cms", 2560, 1440), " / ")
  ok(string.find(l, "fitted to your 1920 x 1080", 1, true), "another screen size is said")
end
ok(string.find(SC.win.title:GetText() or "", "is shared", 1, true), "Alice's window says it is shared")
SC.win:Hide()
-- Bob uses it
for k, v in pairs(keep.cfg) do if type(v) == "table" then C[k] = Copy(v) end end
C.position = Copy(keep.pos)
C.unitframes.player.width = "111"
C.unitframes.clickcast_shift, C.unitframes.player.clickcast = "Flash Heal(Rank 7)", "1"
local home = s.current
C.disabled = C.disabled or {}
C.disabled.swing = "1"
L.SaveCurrent()
SC.Get(it.id, SC.Use, it.title)
ok(string.find(SC.win.title:GetText() or "", "Getting Alice's arms", 1, true) and string.find(SC.win.info:GetText() or "", "save your own", 1, true), "Bob's window: what comes, and that his own is saved first")
Beat(16)
ok(not SC.win:IsShown(), "it goes when it is here")
ok(RL.ask:IsShown() and s.current == home and C.unitframes.player.width == "111", "Bob is asked to save his own first (" .. tostring(SC.status) .. ")")
Mock.Run(RL.ask.go, "OnClick")
ok(s.current == "Alice's arms" and C.unitframes.player.width == "287" and reloads == 1, "then it is on, one reload (" .. tostring(s.current) .. ")")
ok(C.unitframes.clickcast_shift == "Flash Heal(Rank 7)" and C.unitframes.player.clickcast == "1", "Bob keeps his own click casting")
C.unitframes.clickcast_shift, C.unitframes.player.clickcast = "", "0"
ok(C.position.pfTarget and C.position.pfTarget.scale == 1.1 and L.Has(home), "places and sizes too, Bob's own is kept")
local _, class = UnitClass("player")
ok(C.cdm.bars[1].size == "41" and C.cdm.bars[1].spells[1].name == "Mortal Strike" and C.cdm.bars[1].spells[2].name == "Bloodrage" and not C.cdm.bars[1].spells[3], "and the cooldown row")
-- after the loading screen: what is on, where his own is
do
  _G.event = "PLAYER_ENTERING_WORLD"
  local this0 = _G.this
  _G.this = SC.ev
  SC.ev:GetScript("OnEvent")()
  _G.this = this0
  ok(SC.win:IsShown() and string.find(SC.win.title:GetText() or "", "is on", 1, true) and string.find(SC.win.info:GetText() or "", home, 1, true), "after the reload it says where his own is")
  ok(SC.win.no.label:GetText() == "Back to mine" and not pfUI_cache.screenon, "with a button back, and only once")
  SC.win:Hide()
end
ok(C.disabled.swing == "0", "a part it was made with goes on")
L.Go(home)
ok(C.disabled.swing == "1", "and is off again on his own screen")
ok(C.unitframes.player.width == "111", "Bob's own is back in one click")
-- stars, and the creator's page
do
  open = true
  SC.Drop() SC.want = { sort = "stars", find = "" } SC.Filter()
  OS.Send(OS.PREFIX, "scr^star^" .. it.id .. "^4", "WHISPER", bot) SC.wait = SC.wait or GetTime() + 5 Beat(8)
  ok(SC.byid[it.id] and SC.byid[it.id].stars == 40 and SC.byid[it.id].votes == 1, "Bob gives four stars (" .. tostring(SC.status) .. ")")
  who = "Alice"
  SC.Drop() SC.Filter()
  OS.Send(OS.PREFIX, "scr^star^" .. it.id .. "^5", "WHISPER", bot) Beat(8)
  ok(SC.bad and SC.byid[it.id].stars == 40, "Alice cannot rate her own (" .. tostring(SC.status) .. ")")
  ok(not SC.SaveCreator("x", "") and not SC.SaveCreator("bad|name", ""), "a creator name has rules")
  ok(SC.SaveCreator("Upsi Designs", "Clean screens for raiders, all classes! www.x.y"), "Alice makes a creator page")
  Beat(8)
  ok(pfUI_cache.creator.sent and string.find(SC.status or "", "saved", 1, true), "the bot has it (" .. tostring(SC.status) .. ")")
  who = "Bob"
  SC.Drop() pfUI_cache.screens = nil Look()
  local row = SC.byid[it.id]
  ok(row and row.by == "Upsi Designs" and row.author == "Alice" and row.stars == 40, "Bob sees the creator's name and the stars (" .. tostring(row and row.by) .. ")")
  SC.want.by = row and row.by SC.Filter()
  ok(SC.hits[1] and SC.hits[1].id == it.id, "all by one creator")
  OS.Send(OS.PREFIX, "scr^who^" .. it.id, "WHISPER", bot) Beat(8)
  ok(SC.about and string.find(SC.about.text, "Clean screens for raiders", 1, true) and not string.find(SC.about.text, ".", 1, true), "and the words about them, no web addresses")
  ok(SC.Level("Upsi Designs") == 1 and SC.Level("Nobody") == 1, "one vote is level 1")
  row.stars, row.votes = 45, 12
  SC.levels = {}
  local n, have, need = SC.Level("Upsi Designs")
  ok(n == 4 and have == 54 and need == 100, "54 stars are level 4, the next at 100 (" .. n .. ", " .. have .. ", " .. tostring(need) .. ")")
  SC.want = { sort = "new", find = "" }
end
-- made for another class: rows without your spells
do
  C.cdm.bars[1].size = "41"
  local t = SC.Build("For a mage", 2, "MAGE")
  local rd = t and SC.Read(t)
  ok(rd and rd.class == "MAGE" and string.find(t, "~MAGE.2.r~", 1, true) and not string.find(table.concat(rd.lines, "\n"), "Mortal Strike", 1, true), "a screen for a mage, without your warrior's spells")
  local cfg2, pos2 = L.CfgCopy(), {}
  cfg2.cdm.bars = { { name = "Mine", size = "30", spells = { { name = "Frostbolt", kind = "spell" } } } }
  if rd then SC.Write(rd, cfg2, pos2, S.defaults(), "MAGE") end
  ok(cfg2.cdm.bars[1].spells[1].name == "Frostbolt" and cfg2.cdm.bars[1].name == "Mine" and cfg2.cdm.bars[1].size == "41", "the mage keeps the own spells, in the new look")
end
-- Bob may not remove it, Alice may
local function Del() for _ = 1, 1 do OS.Send(OS.PREFIX, "scr^del^" .. it.id, "WHISPER", bot) end Beat(6) end
Del() Look()
ok(SC.list[1], "Bob cannot remove Alice's")
who = "Alice"
SC.Drop()
Look()
SC.want.mine = true
SC.Filter()
ok(SC.list[1] and SC.list[1].mine, "Alice finds it under Shared by me")
Del() Look()
ok(not SC.list[1], "and removes it")
-- the bot is kicked in the middle, then the player reloads too: nothing is lost
C.unitframes.player.width = "287"
SC.Upload("Kicked")
Beat(5)
wire, away = {}, true
Beat(100)
ok(SC.up and not SC.bad and string.find(SC.status or "", "goes on by itself", 1, true), "the bot is away: it waits (" .. tostring(SC.status) .. ")")
wire, away = {}, nil
if desk then
  t0 = now
  while SC.up and now < t0 + 200 do Beat(1) end
  ok(not SC.bad and string.find(SC.status or "", "is shared", 1, true) and not pfUI_cache.screenup, "it is back: the rest goes (" .. tostring(SC.status) .. ")")
end
SC.up, SC.status = nil, nil
OS.q, OS.qn = {}, 0
SC.Upload("Reloaded")
Beat(3)
SC.up, OS.q, OS.qn, wire = nil, {}, 0, {}
ok(pfUI_cache.screenup and SC.Resume() and SC.up.title == "Reloaded", "a reload in the middle: it goes on at login")
t0 = now
-- (its own list may be asked for in the very next moment, and says so in the same place)
local said
while SC.up and now < t0 + 200 do
  Beat(1)
  if string.find(SC.status or "", "is shared", 1, true) or string.find(SC.status or "", "^Getting the list") then said = true end
end
ok(not SC.up and not pfUI_cache.screenup and not SC.bad and said, "and arrives (" .. tostring(SC.status) .. ")")
if desk then
  -- a lost piece is asked for again
  C.unitframes.player.width = "287"
  lose = true
  SC.Upload("Second one")
  local t1 = now
  while SC.up and now < t1 + 180 do Beat(1) end
  ok(not SC.bad and string.find(SC.status or "", "is shared", 1, true), "a lost piece is sent again: " .. tostring(SC.status))
end
-- 600 screens: every filter here and at once, nothing asked
do
  SC.Drop()
  local c = SC.Cache()
  local rows, day = {}, math.floor(time() / 86400)
  local CL = SC.CLASSES
  for i = 1, 600 do
    table.insert(rows, string.format("%08x.Screen %d.Player%s.%s.%d.%s.%d.%d.1.%d.%d.", i, i, string.char(97 + math.mod(i, 7)), CL[math.mod(i, 9) + 1], math.mod(i, 3) + 1,
      string.sub("thmr", math.mod(i, 4) + 1, math.mod(i, 4) + 1), day - math.mod(i, 50), math.mod(i * 7, 90), math.mod(i, 40) + 10, math.mod(i, 5)))
  end
  c.rows = table.concat(rows, "}")
  local q = OS.qn
  local function N(w) w.sort = w.sort or "new" w.find = w.find or "" SC.want = w SC.Filter() return table.getn(SC.hits) end
  open = false
  ok(N({}) == 600 and SC.pages == 75 and table.getn(SC.list) == 8, "600 screens read, 8 shown")
  ok(N({ class = "MAGE" }) > 60 and N({ class = "MAGE" }) < 70 and SC.hits[1].class == "MAGE", "by class")
  ok(N({ class = "MAGE", spec = 2 }) + N({ class = "MAGE", spec = 1 }) + N({ class = "MAGE", spec = 3 }) == N({ class = "MAGE" }), "by spec")
  ok(N({ role = "h" }) == 150 and SC.hits[1].role == "h", "by role")
  ok(N({ days = 7 }) == 96 and SC.hits[1].day == day, "by date, newest first")
  ok(N({ sort = "stars" }) == 600 and SC.hits[1].stars > 45 and SC.hits[1].votes >= 3, "best stars first, one lonely vote does not win")
  ok(N({ sort = "used" }) == 600 and SC.hits[1].uses == 89, "most used first")
  ok(N({ find = "playerc" }) > 80 and SC.hits[1].author == "Playerc" and N({ find = "SCREEN 599" }) == 1, "by player and by name")
  ok(OS.qn == q, "and the bot was asked nothing")
  local kb = string.len(c.rows) / 1024
  ok(kb < 40, "600 screens keep " .. math.floor(kb) .. " KB")
  if os.clock then
    local t = os.clock()
    for _ = 1, 20 do N({ class = "MAGE" }) end
    print("   one filter over 600 screens: " .. math.floor((os.clock() - t) / 20 * 1000000) .. " us")
    t = os.clock()
    for _ = 1, 20 do SC.Drop() SC.Load() end
    print("   the list read from its text: " .. math.floor((os.clock() - t) / 20 * 1000000) .. " us")
  end
  SC.Drop()
  ok(not SC.all and not SC.hits, "page closed: its tables are gone")
  pfUI_cache.screens, pfUI_cache.creator = nil, nil
  SC.want = { sort = "new", find = "" }
end
-- the code
local r2 = SC.FromCode("```" .. SC.Code(text) .. "```\n")
ok(r2 and table.getn(r2.lines) == table.getn(r.lines), "the same screen as a code, quotes and line ends round it too")
ok(not SC.FromCode("hello") and not SC.FromCode(string.sub(SC.Code(text), 1, 900)), "half a code is refused")
-- (22 Dec 2026, seen in game) rankings go out as chat every 4 seconds and OctoOps sends commands: that held every message
-- of ours for ever. Only what you type yourself may, and not for long while you wait for something
do
  OS.UserBusy = oldbusy
  local boxes = {}
  for i = 0, 7 do
    local b = _G[i == 0 and "ChatFrameEditBox" or "ChatFrame" .. i .. "EditBox"]
    if b and b:IsVisible() then b:Hide() table.insert(boxes, b) end
  end
  local function Asked(secs, chat)
    OS.q, OS.qn, OS.quickUntil, OS.userChatAt = {}, 0, 0, 0
    SC.ev:Show() SC.wait, SC.asked = nil, nil
    for i = 1, 40 do OS.Send("pfLB", "Q" .. i, "GUILD") end
    wire = {}
    away = true
    SC.Ask()
    for i = 1, secs * 10 do
      Tick(.1)
      now = GetTime()
      if chat then chat(i) end
      for _, w in ipairs(wire) do if string.find(w[2], "scr^idx", 1, true) then return i / 10 end end
    end
  end
  ok(_G.ChatEdit_SendText and OS.enterWrapped, "typed lines are told from sent ones")
  local t = Asked(20, function(i) if math.mod(i, 3) == 0 then _G.SendChatMessage("R^x", "CHANNEL") end end)
  ok(t and t <= 3, "the list is asked for at once while other addons fill the chat (" .. tostring(t) .. " s)")
  _G.ChatEdit_SendText({ said = "hello" })
  ok(OS.userChatAt > 0 and GetTime() - OS.userChatAt < .2 and not OS.typed, "what you type counts")
  OS.quickUntil = 0
  ok(OS.UserBusy() and OS.Why() == "It waits while you type in chat.", "and holds what goes out by itself (" .. tostring(OS.Why()) .. ")")
  t = Asked(20, function(i) if i == 1 then _G.ChatEdit_SendText({ said = "hello" }) end end)
  ok(t and t <= 5, "but only for a moment while you wait (" .. tostring(t) .. " s)")
  -- a server break: the page says so
  OS.q, OS.qn, SC.wait = {}, 0, nil
  SC.Cache().rows = ""
  OS.silentUntil = GetTime() + 30
  SC.Ask()
  SC.Step()
  ok(string.find(SC.status or "", "^Getting the list%.%.%. The server wants a short break"), "the page says why it waits: " .. tostring(SC.status))
  local n = 0
  for _ = 1, 200 do Tick(.1) end
  for _, it in ipairs(OS.q) do if string.find(it[2], "scr^idx", 1, true) then n = n + 1 end end
  ok(n == 1, "and asks once, not again and again (" .. n .. ")")
  OS.silentUntil, OS.q, OS.qn, SC.wait, away, wire = 0, {}, 0, nil, nil, {}
  for _, b in ipairs(boxes) do b:Show() end
  OS.UserBusy = function() return false end
end
-- nothing runs when nothing is on its way
SC.Open = function() return false end
Beat(20)
ok(not (SC.clock.octoJob and pfUI.api.libclient.jobs and SC.clock.octoJob.secs and SC.up), "and it rests again")
RL.ask:Hide()
_G.SendAddonMessage = realSend pfUI.env.SendAddonMessage = nil
_G.GetRealmName = keep.realm pfUI.env.GetRealmName = nil
OS.q, OS.qn, OS.UserBusy, OS.combatUntil, OS.silentUntil, OS.quickUntil = oldq, oldn, oldbusy, combat, silent, 0
RL.Reload, RL.Shoot, RL.Screen = keep.reload, keep.shoot, keep.screen
for k in pairs(C.layouts) do C.layouts[k] = nil end
for k, v in pairs(keep.lay) do C.layouts[k] = v end
L.synced = nil
L.Store()
C.position = keep.pos
L.ApplyCfg(keep.cfg)
for k in pairs(C) do if type(C[k]) == "table" and not orig[k] then C[k] = nil end end
for k, v in pairs(orig) do C[k] = v end
SC.Drop()
SC.status, SC.asked = nil, nil
_G.GetFramerate, _G.UnitName, _G.IsInGuild = rate, me, guild
pfUI.env.IsInGuild = nil
pfUI.env.GetFramerate, pfUI.env.UnitName = nil, nil
