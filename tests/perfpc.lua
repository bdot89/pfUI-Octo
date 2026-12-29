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

-- (29 Dec 2026, Lobo) a view distance above 777 crashes the game: warned about, put right with one click
do
  local get, set, show, cache = GetCVar, SetCVar, rawget(_G, "StaticPopup_Show"), pfUI_cache
  local far, shown = "3000", 0
  _G.GetCVar = function(n) if n == "farclip" then return far end return get(n) end
  _G.SetCVar = function(n, v) if n == "farclip" then far = v return end return set(n, v) end
  _G.StaticPopup_Show = function(w) if w == "UPSIUI_FARCLIP" then shown = shown + 1 end end
  _G.StaticPopupDialogs = rawget(_G, "StaticPopupDialogs") or {}
  _G.pfUI_cache = {}
  local function Listed() for _, f in ipairs(PC.Check()) do if f.id == "farclip" then return f end end end
  ok(PC.WarnFar() and shown == 1 and Listed() and Listed().lvl == 3, "3000: the window comes, and it is red on the page")
  local inlist
  for _, f in ipairs(PC.Problems()) do if f.id == "farclip" then inlist = true end end
  ok(not inlist, "and not a second time as something slow")
  local d = StaticPopupDialogs["UPSIUI_FARCLIP"]
  ok(d and string.find(d.text, "3000", 1, true), "it says how far it is")
  d.OnCancel(nil, "override")
  ok(PC.WarnFar() and shown == 2, "closed by another window: asked again")
  d.OnCancel(nil, "clicked")
  ok(not PC.WarnFar() and shown == 2, "Leave it: not asked again")
  far = "5000"
  ok(PC.WarnFar() and shown == 3, "another distance: asked again")
  d.OnAccept()
  ok(far == "777" and not PC.TooFar() and not Listed() and not PC.WarnFar(), "one click: 777, all quiet")
  -- in a raid, with the shorter view distance on: the player's own one waits in the cache
  far, _G.pfUI_cache = "350", { perfsaved = { farclip = "3000" } }
  ok(PC.TooFar() == 3000 and PC.FixFar() and far == "350" and pfUI_cache.perfsaved.farclip == "777", "in a raid: the kept one is put right, the short one stays")
  local gx, went = PF.GxChange, nil
  PF.GxChange = function(list) went = list return true end
  far, _G.pfUI_cache = "777", { perfpcundo = { when = "x", rows = { { "farclip", "3000", "777" } } } }
  PC.GoBack()
  ok(went and went[1][2] == "777", "Go back to before never goes back above 777")
  PF.GxChange = gx
  _G.GetCVar, _G.SetCVar, _G.StaticPopup_Show, _G.pfUI_cache = get, set, show, cache
end
