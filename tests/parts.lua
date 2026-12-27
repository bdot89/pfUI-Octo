-- pfUI Octo: /pfperf parts, the quiet HUD and the nameplates' saved calls (24 Dec 2026), run by tests\run.lua.
local ok = octo_ok
local PW, PT = pfUI.perf.win, pfUI.perf.parts
local env, _r = pfUI.env, rawget
local kG, kE, eG, eE = GetTime, _r(env, "GetTime"), EnumerateFrames, _r(env, "EnumerateFrames")
local now, frames = 500, {}
local function Put(n, v) _G[n] = v if _r(env, n) ~= nil then env[n] = v end end
Put("GetTime", function() return now end)
Put("EnumerateFrames", function(f)
  if not f then return frames[1] end
  for i, x in ipairs(frames) do if x == f then return frames[i + 1] end end
end)
local cost = {}
Mock.everyAsUpdate = false -- (the real client keeps the two apart)
local function New(tag, ms)
  local f = CreateFrame("Frame")
  pfUI.perf.tags[f] = tag
  f.fn = function() cost.now = cost.now + ms end
  f:SetScript("OnUpdate", f.fn)
  table.insert(frames, f)
  return f
end
local a, b, j = New("sct-core", 20), New("meters-clog", 5), New("cdm", 0)
local every = function() cost.now = cost.now + 10 end
j.octoEvery = every
local ui = UIParent:IsShown()
local cache = pfUI_cache.perfparts
SlashCmdList.PFPERF("parts")
ok(PT.driver:IsShown(), "the comparison runs")
local offSeen
for _ = 1, 20000 do
  if not PT.driver:IsShown() then break end
  cost.now = 10
  local t0 = now * 1000
  Put("debugprofilestop", function() return t0 + cost.now end)
  for _, f in ipairs(frames) do local s = f:GetScript("OnUpdate") if s then s() end if f.octoEvery then f.octoEvery() end end
  if not a:GetScript("OnUpdate") then offSeen = true end
  now = now + cost.now / 1000
  this = PT.driver
  PT.driver:GetScript("OnUpdate")()
end
this = nil
local text = pfUI_cache.perfparts or ""
ok(not PT.driver:IsShown() and offSeen, "it ends by itself")
ok(string.find(text, "Combat text: 40.0 FPS without, 22.2 with (costs 20.0 ms a frame; rounds 20 to 20)", 1, true), "combat text's 20 ms are found: " .. text)
ok(string.find(text, "DoTs, buffs: 28.6 FPS without", 1, true), "a part on the shared clock too")
ok(a:GetScript("OnUpdate") == a.fn and b:GetScript("OnUpdate") == b.fn and j.octoEvery == every, "every script is back")
ok(string.find(pfUI_cache.perfdetail or "", "20.00 ms a frame, 1.0 calls, worst 20.0 ms: sct-core #1 OnUpdate", 1, true)
  and string.find(pfUI_cache.perfdetail, "10.00 ms a frame, 1.0 calls, worst 10.0 ms: cdm #1 clock", 1, true), "every script is timed at the end: " .. tostring(pfUI_cache.perfdetail))
ok(UIParent:IsShown() == ui and not PT.np and not PT.cur, "the interface and the nameplates are back")
local plates = pfUI.plates and pfUI.plates.crowd
local wasn = plates and plates.n
PT.Start()
this = PT.driver
for i = 1, 8 do now = now + 1 if plates then plates.n = i * 10 end PT.driver:GetScript("OnUpdate")() end
ok(not plates or PT.wait, "a crowd still arriving: it waits")
now = now + 6 PT.driver:GetScript("OnUpdate")()
ok(not PT.wait, "nobody new for a while: it starts")
if plates then plates.n = wasn end
now = now + 2 PT.driver:GetScript("OnUpdate")() PT.driver:GetScript("OnUpdate")()
now = now + 7 PT.driver:GetScript("OnUpdate")()
ok(PT.cur == PT.LIST[1] and PT.np, "nameplates go off first")
PT.Stop(true)
ok(not PT.cur and not PT.np and not PT.driver:IsShown(), "stopped in the middle: all back at once")
pfUI_cache.perfparts, pfUI_cache.perfdetail = cache, nil
-- the HUD
PW.SetHUD(true)
ok(PW.Hooked() > 0, "the HUD switched on by hand measures")
PW.SetHUD(false)
ok(PW.Hooked() == 0 and a:GetScript("OnUpdate") == a.fn, "switched off: nothing is measured any more")
for _, f in ipairs(frames) do f:SetScript("OnUpdate", nil) f.octoEvery = nil end
_G.GetTime, _G.EnumerateFrames, _G.debugprofilestop = kG, eG, nil
Mock.everyAsUpdate = nil
env.GetTime, env.EnumerateFrames = kE, eE
-- nameplates: a redraw that changes nothing makes no calls
local plate
for _, f in ipairs(Mock.frames) do if f.nameplate and f.nameplate.original and f.nameplate.name and f.nameplate.octoLaid then plate = f.nameplate end end
ok(plate, "a nameplate to look at")
if plate then
  local NP, n, was = pfUI.nameplates, 0, {}
  local function Count(o, k) local fn = o[k] table.insert(was, { o, k, _r(o, k) }) o[k] = function(x, y, z, w, v, u) n = n + 1 return fn(x, y, z, w, v, u) end end
  table.insert(was, { plate, "IsVisible", _r(plate, "IsVisible") })
  plate.IsVisible = function() return 1 end
  NP:OnDataChanged(plate)
  Count(plate.name, "SetParent") Count(plate.name, "SetText") Count(plate.level, "SetText") Count(plate.level, "SetPoint") Count(plate.guild, "SetPoint")
  NP:OnDataChanged(plate)
  local same = n
  plate.octoLaid = nil
  NP:OnDataChanged(plate)
  for _, w in ipairs(was) do w[1][w[2]] = w[3] end
  ok(same == 0 and n > 0, "nothing changed: nothing is moved or written (" .. same .. ", " .. n .. ")")
end

-- the combat log window: its lines wait until it is looked at
if pfUI.chat and pfUI.chat.HoldCombatLog then
  local f, got = CreateFrame("Frame"), {}
  f.pfCombatLog = true
  f.vis = false
  f.IsVisible = function(self) return self.vis end
  f:SetScript("OnEvent", function() table.insert(got, event .. "=" .. tostring(arg1)) end)
  pfUI.chat.HoldCombatLog(f)
  local function Fire(ev, a) local t, e, x = this, event, arg1 this, event, arg1 = f, ev, a f:GetScript("OnEvent")() this, event, arg1 = t, e, x end
  for i = 1, 1000 do Fire("CHAT_MSG_SPELL_SELF_DAMAGE", i) end
  ok(table.getn(got) == 0, "a hidden combat log writes nothing")
  local size = tonumber(pfUI_config.chat.global.maxlines) or 128
  event, arg1 = "KEEP", "me"
  pfUI.chat.FlushCombatLog(f)
  ok(event == "KEEP" and arg1 == "me", "what an event was about stays as it was")
  event, arg1 = nil, nil
  ok(table.getn(got) == size and got[size] == "CHAT_MSG_SPELL_SELF_DAMAGE=1000" and got[1] == "CHAT_MSG_SPELL_SELF_DAMAGE=" .. (1001 - size), "opened: the newest lines, in order")
  got = {}
  Fire("CHAT_MSG_COMBAT_SELF_HITS", "a") Fire("CHAT_MSG_SYSTEM", "b") Fire("CHAT_MSG_COMBAT_XP_GAIN", "c")
  ok(table.concat(got, " ") == "CHAT_MSG_COMBAT_SELF_HITS=a CHAT_MSG_SYSTEM=b CHAT_MSG_COMBAT_XP_GAIN=c", "other lines keep their place between them")
  -- (27 Dec 2026, Morlitanan: one line in 60 to 100 came through) as the game's ChatFrame_OnEvent does it: strlen(arg4) first,
  -- and the rest as it reads them; written later, when no event is going on
  do
    local G, keep, tell = _G, {}, geterrorhandler
    for i = 2, 11 do keep[i] = G["arg" .. i] G["arg" .. i] = nil end
    local told = 0
    G.geterrorhandler = function() return function() told = told + 1 end end
    got = {}
    pfUI.chat.waiting[f].run = function()
      local channelLength = string.len(arg4)
      if channelLength > 0 or arg7 > 0 or arg10 > 0 or string.len(arg2 .. arg3 .. arg5 .. arg6 .. arg9) > 0 or arg8 ~= 0 then error("not a combat line") end
      table.insert(got, arg1)
    end
    for i = 1, 100 do Fire("CHAT_MSG_SPELL_SELF_DAMAGE", i) end
    pfUI.chat.FlushCombatLog(f)
    ok(table.getn(got) == 100 and told == 0, "the combat log writes every line that waited (" .. table.getn(got) .. " of 100)")
    ok(arg4 == nil and arg7 == nil, "...and leaves nothing behind")
    G.arg2, G.arg7 = "Name", 5
    Fire("CHAT_MSG_SPELL_SELF_DAMAGE", 1)
    pfUI.chat.FlushCombatLog(f)
    ok(table.getn(got) == 101 and G.arg2 == "Name" and G.arg7 == 5, "in the middle of another event: its own words stay")
    local was = pfUI.chat.flushError
    pfUI.chat.flushError = nil
    pfUI.chat.waiting[f].run = function() error("broken") end
    for i = 1, 20 do Fire("CHAT_MSG_SPELL_SELF_DAMAGE", i) end
    pfUI.chat.FlushCombatLog(f)
    ok(told == 1, "a line that cannot be written is said, once (" .. told .. ")")
    pfUI.chat.flushError, G.geterrorhandler = was, tell
    for i = 2, 11 do G["arg" .. i] = keep[i] end
  end
  pfUI.chat.waiting[f] = nil
else ok(true, "no chat module here") end

-- (24 Dec 2026) the mouse over somebody new wakes that plate, not all of them; the meter's chat lines stop with the combat log
do
  local crowd = pfUI.plates and pfUI.plates.crowd
  local counter
  for _, f in ipairs(Mock.frames) do
    local fn = f.scripts and f.scripts.OnEvent
    if fn and f.scripts.OnUpdate and f.events and f.events.UPDATE_MOUSEOVER_UNIT and f.events.UNIT_CASTEVENT and f.events.PLAYER_TARGET_CHANGED then counter = f end
  end
  ok(crowd and counter, "the crowd's own frame is there")
  if crowd and counter then
    local sw, ue, ev = pfUI.plates.SuperWoW, UnitExists, event
    local eu = _r(env, "UnitExists")
    pfUI.plates.SuperWoW = function() return true end
    Put("UnitExists", function(u) if u == "mouseover" then return 1, "0xA" end end)
    local p, q = { calmAt = 9 }, { calmAt = 9 }
    crowd.guids["0xA"], crowd.guids["0xB"], crowd.sleep, crowd.wake = p, q, true, 0
    this, event = counter, "UPDATE_MOUSEOVER_UNIT"
    counter.scripts.OnEvent()
    ok(p.calmAt == 0 and q.calmAt == 9 and crowd.sleep, "the mouse over a mob wakes its plate only")
    event = "PLAYER_TARGET_CHANGED"
    counter.scripts.OnEvent()
    ok(not crowd.sleep, "a new target still wakes them all")
    crowd.guids["0xA"], crowd.guids["0xB"], crowd.wake = nil, nil, 0
    pfUI.plates.SuperWoW = sw
    this, event = nil, ev
    _G.UnitExists, env.UnitExists = ue, eu
  end
  local M = pfUI.meters
  local f = _G.pfMetersParser
  if M and M.TextLines and f and f.events then
    M.TextLines(false)
    local off = f.events.CHAT_MSG_SPELL_SELF_DAMAGE
    M.TextLines(true)
    ok(not off and f.events.CHAT_MSG_SPELL_SELF_DAMAGE, "the meter's chat lines go off and on")
  else ok(false, "the meter's parser is there") end
end

dofile("tests/chatstale.lua")
