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
  for _, f in ipairs(frames) do local s = f:GetScript("OnUpdate") if s then s() end if f.octoEvery then f.octoEvery() end end
  if not a:GetScript("OnUpdate") then offSeen = true end
  now = now + cost.now / 1000
  this = PT.driver
  PT.driver:GetScript("OnUpdate")()
end
this = nil
local text = pfUI_cache.perfparts or ""
ok(not PT.driver:IsShown() and offSeen, "it ends by itself")
ok(string.find(text, "Combat text: 40.0 FPS without, 22.2 with (costs 20.0 ms a frame)", 1, true), "combat text's 20 ms are found: " .. text)
ok(string.find(text, "DoTs, buffs: 28.6 FPS without", 1, true), "a part on the shared clock too")
ok(a:GetScript("OnUpdate") == a.fn and b:GetScript("OnUpdate") == b.fn and j.octoEvery == every, "every script is back")
ok(UIParent:IsShown() == ui and not PT.np and not PT.cur, "the interface and the nameplates are back")
PT.Start()
now = now + 2 this = PT.driver PT.driver:GetScript("OnUpdate")() PT.driver:GetScript("OnUpdate")()
now = now + 7 PT.driver:GetScript("OnUpdate")()
ok(PT.cur == PT.LIST[1] and PT.np, "nameplates go off first")
PT.Stop(true)
ok(not PT.cur and not PT.np and not PT.driver:IsShown(), "stopped in the middle: all back at once")
pfUI_cache.perfparts = cache
-- the HUD
PW.SetHUD(true)
ok(PW.Hooked() > 0, "the HUD switched on by hand measures")
PW.SetHUD(false)
ok(PW.Hooked() == 0 and a:GetScript("OnUpdate") == a.fn, "switched off: nothing is measured any more")
for _, f in ipairs(frames) do f:SetScript("OnUpdate", nil) f.octoEvery = nil end
_G.GetTime, _G.EnumerateFrames = kG, eG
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
