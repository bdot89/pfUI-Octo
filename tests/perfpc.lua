-- pfUI Octo: Settings > Performance, your PC (modules/perf-pc.lua), run by tests\run.lua
local ok = octo_ok
local PC, PF = pfUI.perfpc, pfUI.perf
ok(PC and PC.Check and PC.SetupAll and PC.GoBack, "perf-pc loaded")
if not PC or not PF then return end

-- a fake game: CVars in a table, graphics changes applied at once
local cv = { gxMultisample = "8", anisotropic = "16", farclip = "777", weatherDensity = "3", particleDensity = "1",
  specular = "1", gxFixLag = "1", gxRefresh = "60", gxVSync = "1", gxWindow = "1", gxCursor = "0" }
local oldCVar, oldGx = PF.CVar, PF.GxChange
PF.CVar = function(n) return cv[n] end
PF.GxChange = function(list, what, after)
  local changed = false
  for _, c in ipairs(list) do if cv[c[1]] ~= nil and cv[c[1]] ~= tostring(c[2]) then cv[c[1]] = tostring(c[2]) changed = true end end
  if after then after(changed) end
  return changed
end
-- perf-pc took PF.CVar as a local when it started: run its checks through a fresh copy is not possible, so test via
-- the pieces that read PF.* at call time
_G.OCTO_PC = { os = "Windows", made = 0, gpu = { { name = "Intel(R) UHD Graphics", maker = "intel", vram = 1024, date = "2020-01-01" } } }
ok(PC.Tier() == "low", "Intel graphics = the low settings")
ok(PC.DriverText({ maker = "nvidia", driver = "32.0.16.1692" }) == "616.92", "NVIDIA's own driver number")
_G.OCTO_PC = { os = "Windows", made = 0, onbattery = true, gpupref = 1,
  gpu = { { name = "NVIDIA GeForce RTX 4060", maker = "nvidia", vram = 8192 }, { name = "Intel(R) UHD", maker = "intel", vram = 128 } } }
ok(PC.Hybrid(), "NVIDIA + Intel = two chips")
local ids = {}
for _, f in ipairs(PC.Check()) do ids[f.id] = f.lvl end
ok(ids.battery == 3 and ids.gpupref == 3, "on battery and the slow chip are red")
ok(ids.cursor == nil, "no hardware cursor tip")
ok(ids.perfboost == nil, "no PerfBoost nag")
_G.OCTO_PC = nil
PF.CVar, PF.GxChange = oldCVar, oldGx

-- before / after / go back, with the record kept in pfUI_cache
pfUI_cache.perfpcundo = { when = "x", rows = { { "zzTestCVar", "1", "2" } } }
ok(PC.Undo() == nil, "a record whose settings are no longer at their new value is dropped")
ok(pfUI_cache.perfpcundo == nil, "and cleared")

-- (5 Dec 2026) the gold DucielPerf tab next to Performance: builds, and opens DucielPerf's window when picked
local O = pfUI.octoui and pfUI.octoui.Options
ok(O and O.BUILD and O.BUILD.stdperf, "DucielPerf tab registered")
if O and O.BUILD and O.BUILD.stdperf then
  local okb, err = pcall(function() O:Page("stdperf") end)
  ok(okb, "DucielPerf tab builds: " .. tostring(err))
  local order = {}
  for _, s in ipairs(O.octo) do if s[1] == "Settings" then for i, pg in ipairs(s[2]) do order[pg[1]] = i end end end
  -- (5 Dec 2026, user: "Make a Raid settings tab at the top ... move all of gold titles to the start performance just after")
  ok(order.straid == 1 and order.stdperf == 2 and order.weirdutils == 3 and order.stperf == 4 and order.stdlls == 5 and order.sttext == 6 and order.stgeneral == 7,
    "Raid Settings!, DucielPerf, WeirdUtils, then Performance, DLLs, Text & fonts, then Scale, profiles and look")
  -- (22 Dec 2026) its window opens from the button only, alone and solid: the options window steps aside, then comes back
  local opened, d = 0, CreateFrame("Frame", "DucielPerfFrame", UIParent)
  d:Hide()
  _G.DucielPerfFrame = d
  _G.SlashCmdList.DPERFTEST = function() opened = opened + 1 d:Show() end
  _G.SLASH_DPERFTEST1 = "/dperf"
  _G.DucielPerf_GetVersion = function() return 0, 9, 67 end
  pfUI.gui:Show()
  pcall(function() O:Select("o:stdperf") end)
  ok(opened == 0, "picking the tab leaves DucielPerf's window shut")
  pfUI.gui.settingChanged = true
  ok(pfUI.perf.OpenDuciel() and opened == 1 and d.pfTidy, "the button opens it with a solid back")
  ok(not pfUI.gui:IsShown(), "the options window steps aside")
  d:Hide()
  ok(pfUI.gui:IsShown() and pfUI.gui.settingChanged, "closing it brings the options back, a waiting reload kept")
  pfUI.gui.settingChanged = nil
  _G.DucielPerfFrame = nil
  _G.SlashCmdList.DPERFTEST, _G.SLASH_DPERFTEST1, _G.DucielPerf_GetVersion = nil, nil, nil
end
