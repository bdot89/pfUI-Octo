-- pfUI Octo: the add-on check-up (modules/perf-checkup.lua, 24 Dec 2026), run by tests\run.lua.
local ok = octo_ok
local CU = pfUI.perf and pfUI.perf.checkup
ok(CU and CU.Start and CU.Judge, "the add-on check-up is loaded")
if not (CU and CU.Start) then return end
local PW = pfUI.perf.win
local env = pfUI.env
local list = { "GetTime", "EnumerateFrames", "GetNumAddOns", "GetAddOnInfo", "IsAddOnLoaded", "gcinfo", "debugprofilestop", "debugstack",
  "SendAddonMessage", "DucielPerf_FuncSource", "GetAddOnMemoryUsage", "UpdateAddOnMemoryUsage", "UnitAffectingCombat", "this", "arg1" }
local keepG, keepE = {}, {}
for _, n in ipairs(list) do keepG[n], keepE[n] = rawget(_G, n), rawget(env, n) end
local keepScan, keepHad = PW.Scan, PW.scanned
PW.Scan = function() end
local function Put(n, v) _G[n] = v if keepE[n] ~= nil then env[n] = v end end

local now, ms, frames, src, sent, fight = 100, 0, {}, {}, 0, nil
local function New(name, update, event)
  local f = { name = name, s = { OnUpdate = update, OnEvent = event } }
  function f:GetName() return self.name end
  function f:GetParent() return nil end
  function f:GetScript(k) return self.s[k] end
  function f:SetScript(k, fn) self.s[k] = fn end
  table.insert(frames, f)
  return f
end
Put("GetTime", function() return now end)
Put("debugprofilestop", function() return ms end)
Put("gcinfo", function() return 50000 end)
Put("GetNumAddOns", function() return 3 end)
Put("GetAddOnInfo", function(i) return ({ "pfUI", "HeavyAddon", "QuietOne" })[i] end)
Put("IsAddOnLoaded", function() return 1 end)
Put("UnitAffectingCombat", function() return fight end)
Put("GetAddOnMemoryUsage", function(i) return ({ 20000, 90000, 100 })[i] end)
Put("UpdateAddOnMemoryUsage", function() end)
Put("DucielPerf_FuncSource", function(fn) return src[fn] end)
Put("debugstack", function() return "Interface\\AddOns\\HeavyAddon\\Net.lua:12: in function `Send'" end)
Put("SendAddonMessage", function() sent = sent + 1 end)
Put("EnumerateFrames", function(f)
  if not f then return frames[1] end
  for i, x in ipairs(frames) do if x == f then return frames[i + 1] end end
end)

-- whose is it
local real = _G.SendAddonMessage
local runs, inside = 0, nil
local slow = function() runs = runs + 1 ms = ms + 1 if inside then inside() end end
local look = function() end
local child = function() ms = ms + 4 end
src[slow], src[look], src[child] = "HeavyAddon\\Core.lua:10", "@Interface\\AddOns\\HeavyAddon\\Core.lua:40", "QuietOne\\Core.lua:1"
local a = New(nil, slow)
for _ = 1, 6 do New(nil, look) end
local q = New("QuietOneFrame", nil, child)
local lost = New("SomethingElse", nil, function() end)
CU.Start(60)
ok(CU.Running() and a.s.OnUpdate ~= slow, "the minute has begun, scripts are timed")
ok(CU.FromPath("*ChatFrame.xml:12_OnLoad:0") == nil and CU.FromPath("Interface\\FrameXML\\UIParent.lua:3") == CU.GAME
  and CU.FromPath("Interface/AddOns/QuietOne/x.lua:3") == "QuietOne", "paths tell the add-on")
ok(CU.Owner(q) == "QuietOne" and CU.Owner(lost) == CU.LOST, "a frame's name tells it, or nobody is blamed")
CU.Start(60)
ok(table.getn(CU.by.HeavyAddon.recs) == 7, "a second start does nothing")
-- a script that calls another one: each pays for its own
inside = function() q.s.OnEvent() end
_G.arg1 = .02
local drive = CU.driver:GetScript("OnUpdate")
local ended = CU.Open
CU.Open = function() CU.opened = true end
for i = 1, 3100 do
  if not CU.Running() then break end
  now = now + .02
  for _, f in ipairs(frames) do if f.s.OnUpdate then f.s.OnUpdate() end end
  if i == 10 then for _ = 1, 40 do New("HeavyAddonButton") end end
  if math.mod(i, 50) == 0 then _G.SendAddonMessage("x", "y", "GUILD") end
  drive()
end
CU.Open = ended
local r = CU.result
ok(r and not CU.Running() and CU.opened, "done after a minute, and shown")
ok(a.s.OnUpdate == slow and q.s.OnEvent == child and _G.SendAddonMessage == real, "every script and call is put back")
ok(runs > 2900 and sent > 50, "all of them ran on meanwhile")
if r then
  local h, o
  for _, e in ipairs(r.list) do if e.who == "HeavyAddon" then h = e elseif e.who == "QuietOne" then o = e end end
  ok(r.list[1] == o and r.list[2] == h and h.level == 1 and o.level == 2, "20% of the time is red, 5% with a lot of memory is only yellow")
  ok(h and math.abs(h.ms - 50) < 2 and o and math.abs(o.ms - 200) < 8, "each pays for its own time (" .. tostring(h and h.ms) .. ", " .. tostring(o and o.ms) .. ")")
  ok(h and h.every == 7 and h.idle == 6, "7 scripts on every frame, 6 only look at the time")
  ok(h and math.floor(h.made + .5) == 40 and h.sent > 50 and h.held > 80, "new buttons, messages and memory are counted")
  ok(math.abs(r.fps - 50) < 1 and r.save > 25 and r.save < 35, "what 20 runs a second would save: " .. string.format("%.1f", r.save))
  local long, said = 0, table.concat({ CU.Text() })
  for _, l in ipairs(CU.Lines()) do long = math.max(long, string.len(l[1])) end
  ok(long <= 100, "every line fits (" .. long .. ")")
  ok(string.find(said, "MB of memory. That alone costs no FPS", 1, true) and not string.find(said, "scripts on every single frame", 1, true) and string.find(said, "weren't fighting", 1, true),
    "said in plain words")
  ok(math.abs(r.gain - r.fps / 3) < 1 and string.find(said, "too much. Without any add-on", 1, true) and string.find(said, "What is good, what is bad?", 1, true),
    "says what it means, and a guide under it (" .. string.format("%.1f", r.gain) .. ")")
  ok(table.getn(r.slow) == 0, "even frames: no stutter")
  CU.Build():Show()
  CU.Paint()
  ok(CU.window.rows[1]:IsShown() and not CU.window.intro:IsShown(), "the window lists it")
  if Mock and Mock.Shot and os.getenv("PFUI_SHOT") then
    CU.window:ClearAllPoints()
    CU.window:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 40, -40)
    Mock.Shot("checkup", CU.window)
  end
  CU.Copy()
  ok(PW.copybox and PW.copybox:IsShown(), "copied as text")
  PW.copybox:Hide()
end
-- DucielPerf's bundling: on by its own switch only
do
  local PF, set = pfUI.perf, {}
  local g, s = rawget(_G, "DucielPerf_GetSetting"), rawget(_G, "DucielPerf_SetSetting")
  _G.DucielPerf_GetSetting = function(k) return set[k] or 0 end
  _G.DucielPerf_SetSetting = function(k, v) set[k] = v end
  for _, x in ipairs(PF.DUCIEL) do PF.SetDucielGroup(x, true) end
  ok(PF.DucielGroup(PF.DUCIELTRY) == "off", "'All on' leaves bundling alone")
  PF.SetDucielGroup(PF.DUCIELTRY, true)
  ok(PF.DucielGroup(PF.DUCIELTRY) == "on" and set.rostercoalesce == 1 and set.coalesce_bags == 1, "its switch sets all five")
  _G.DucielPerf_GetSetting, _G.DucielPerf_SetSetting = g, s
end
-- a stutter is waited for, and the one who was busy is named
do
  inside = nil
  local open = CU.Open
  CU.Open = function() end
  local kb = 50000
  Put("gcinfo", function() return kb end)
  CU.Start(nil, true)
  ok(CU.catch and CU.till - now > 500, "Catch a stutter: up to ten minutes")
  local heavy
  local function Frame(len, work)
    now = now + len
    _G.arg1 = len
    heavy = work
    for _, f in ipairs(frames) do if f.s.OnUpdate then f.s.OnUpdate() end end
    if heavy then q.s.OnEvent() end
    drive()
  end
  for _ = 1, 100 do Frame(.02) end
  inside = function() ms = ms + 80 inside = nil end
  Frame(.1)
  ok(CU.slow[1] and CU.slow[1].who == "HeavyAddon" and CU.slow[1].busy > 70, "a slow frame names who was busy")
  for _ = 1, 50 do Frame(.02) end
  Frame(.09)
  ok(CU.slow[2] and not CU.slow[2].who and not CU.slow[2].clean, "nobody busy: the game itself")
  for _ = 1, 50 do Frame(.02) end
  kb = 20000
  inside = function() ms = ms + 80 inside = nil end
  Frame(.1)
  ok(CU.slow[3] and CU.slow[3].clean and not CU.slow[3].who, "a memory clean-up is not blamed on the script it ran in")
  ok(not CU.Running() and CU.result and CU.result.catch, "three caught: done")
  local text = CU.Text()
  ok(string.find(text, "Stutter 1, 100 ms: HeavyAddon was busy", 1, true) and string.find(text, "Stutter 2, 90 ms: no add-on", 1, true)
    and string.find(text, "Stutter 3, 100 ms: a memory clean-up", 1, true) and string.find(text, "Busy in 1 stutter,", 1, true), "and said")
  local long = 0
  for _, l in ipairs(CU.Lines()) do long = math.max(long, string.len(l[1])) end
  ok(long <= 105, "every line fits (" .. long .. ")")
  CU.Open = open
end
-- stopped early: nothing kept, everything back; a script changed meanwhile stays as it was set
CU.Start(60)
local other = function() end
a.s.OnUpdate = other
CU.Stop(true)
ok(a.s.OnUpdate == other and not CU.result and not CU.Running() and _G.SendAddonMessage == real, "stopped: put back, somebody's new script kept")
CU.window:Hide()
PW.Scan, PW.scanned, PW.snap = keepScan, keepHad, nil
for _, n in ipairs(list) do _G[n] = keepG[n] if keepE[n] ~= nil then env[n] = keepE[n] end end
