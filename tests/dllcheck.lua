-- pfUI Octo: the out-of-date DLL warning (modules/dll-check.lua), run by tests\run.lua
local ok = octo_ok
local DC = pfUI.dllcheck
ok(DC and DC.Scan and DC.Alert, "dll-check loaded")
if DC then
  ok(DC.Compare("0.9.67", "1.0") == -1 and DC.Compare("1.0", "1.0.0") == 0 and DC.Compare("1.23.10", "1.23.9") == 1, "versions compared by number")
  -- what we warn about = what our installer puts in
  local f = io.open(octo_dir .. "/tools/install_dlls.ps1")
  local ps = f:read("*a")
  f:close()
  for name, v in pairs(DC.NEWEST) do
    local _, _, tag = string.find(ps, 'Name = "' .. name .. '".-Tag = "v?([^"]+)"')
    ok(tag and (tag == "Release" or tag == v), name .. ": the installer's version is the one we call newest (" .. tostring(tag) .. " / " .. v .. ")")
  end
  local names = { "WeirdUtils", "DucielPerf_GetSetting", "C_UnitAuras", "CLASSIC_API_VERSION", "SUPERWOW_VERSION",
    "GetNampowerVersion", "QueueSpellByName", "UnitXP" }
  local keep = {}
  for _, n in ipairs(names) do keep[n] = rawget(_G, n) end
  local function Put(t) for _, n in ipairs(names) do rawset(_G, n, t[n]) end end
  local function By(name) for _, r in ipairs(DC.Scan()) do if r.name == name then return r end end end
  local fn = function() end
  local now = { WeirdUtils = { ducielperf = "1.0.1" }, DucielPerf_GetSetting = fn, C_UnitAuras = {}, CLASSIC_API_VERSION = 12405,
    SUPERWOW_VERSION = "2.2", GetNampowerVersion = function() return 5, 0, 1 end, QueueSpellByName = fn,
    UnitXP = function(a, b) if a == "version" then return b == "tag" and "v94" or 1796850000 end end }
  Put(now)
  ok(table.getn(DC.Old()) == 0 and By("ClassicAPI").ver == "1.24.5" and By("ClassicAPI").state == "ok", "everything new: no warning")
  ok(By("UnitXP_SP3").state == "ok" and By("UnitXP_SP3").ver == "94", "UnitXP_SP3 v94: up to date")
  do -- v90 tells only its build time; the game's own UnitXP gives experience; a home-made build says "dev"
    local ux = now.UnitXP
    now.UnitXP = function(a, b) if b == "coffTimeDateStamp" then return 1786780000 end end
    Put(now)
    ok(By("UnitXP_SP3").state == "old", "UnitXP_SP3 from before it told its version: old")
    now.UnitXP = function() return 4200 end
    Put(now)
    ok(By("UnitXP_SP3").state == "none", "the game's own UnitXP is not the DLL")
    now.UnitXP = function(a, b) return b == "tag" and "dev" or 1796850000 end
    Put(now)
    ok(By("UnitXP_SP3").state == "unknown", "a home-made build: never a warning")
    now.UnitXP = ux
    Put(now)
  end
  do -- Settings > UnitXP reads and writes the DLL's CVars
    local UX, O = pfUI.unitxp, pfUI.octoui.Options
    local cv = { UXP_FPSCap = "0", UXP_WeatherNoRain = "0", UXP_CombatText = "0" }
    local get, set, box = rawget(_G, "GetCVar"), rawget(_G, "SetCVar"), rawget(_G, "xpsp3_editBox_FPScap")
    _G.GetCVar = function(n) if string.find(n, "^UXP_") then error("Couldn't find CVar named '" .. n .. "'") end return get(n) end
    ok(not UX.Ready(), "no UXP_ CVars (v90): the page says how to update")
    O:Rebuild("stunitxp") O:Page("stunitxp")
    _G.GetCVar = function(n) if string.find(n, "^UXP_") then return cv[n] end return get(n) end
    _G.SetCVar = function(n, v) if string.find(n, "^UXP_") then cv[n] = v else return set(n, v) end end
    local told = 0
    _G.xpsp3_editBox_FPScap = { GetScript = function() return function() told = told + 1 end end }
    ok(UX.Ready() and UX.Set("FPSCap", 141) and cv.UXP_FPSCap == "141" and told == 0, "a setting is written to its CVar")
    ok(UX.Set("CombatText", "1") and told == 1, "the three its add-on keeps to itself: told to read them again")
    ok(not UX.Set("NotThere", "1"), "an unknown setting is left alone")
    local built, err = pcall(function() O:Rebuild("stunitxp") O:Page("stunitxp") O:Rebuild("stperf") O:Page("stperf") end)
    ok(built, "the UnitXP and Performance pages build with v93: " .. tostring(err))
    if Mock and Mock.Shot then
      O:Select("o:stunitxp")
      local page = O:Page("stunitxp")
      for _ = 1, 3 do if page and page.body then Mock.Run(page.body, "OnUpdate", .05) end end
      Mock.Shot("unitxp-page", pfUI.gui)
    end
    _G.GetCVar, _G.SetCVar = get, set
    rawset(_G, "xpsp3_editBox_FPScap", box)
    O:Rebuild("stunitxp") O:Rebuild("stperf")
  end
  do -- /fixtext: nudge the scale, put it back, restart the graphics
    local PP = pfUI.pixelperfect
    local rg, gt, n, t = rawget(_G, "RestartGx"), rawget(_G, "GetTime"), 0, 1000
    _G.RestartGx = function() n = n + 1 end
    local s = UIParent:GetScale()
    ok(PP.FixText() and math.abs(UIParent:GetScale() - s * .97) < .001, "fix missing letters: every text is measured anew")
    ok(not PP.FixText(), "a second press while it runs does nothing")
    for i = 1, 3 do
      _G.GetTime = function() return gt() + i end
      if PP.fix:IsShown() then local was = _G.this _G.this = PP.fix PP.fix:GetScript("OnUpdate")() _G.this = was end
    end
    _G.GetTime = gt
    ok(math.abs(UIParent:GetScale() - s) < .0001 and n == 1 and not PP.fix:IsShown(), "the scale is back and the graphics restart once")
    rawset(_G, "RestartGx", rg)
  end
  _G.pfUI_cache = _G.pfUI_cache or {}
  _G.pfUI_cache.dllalert = nil
  ok(not DC.Alert(), "and no box")
  now.WeirdUtils = { ducielperf = "0.9.67" }
  now.GetNampowerVersion = function() return 4, 1, 2 end
  Put(now)
  local old = DC.Old()
  ok(table.getn(old) == 2 and old[1].name == "DucielPerf" and old[1].ver == "0.9.67", "old DucielPerf and nampower found")
  ok(DC.Alert() and DC.toast:IsShown(), "the box shows")
  DC.toast:Hide()
  ok(not DC.Alert(), "the same ones: once a day")
  local O = pfUI.octoui.Options
  -- (the pages are built through W.Card: count the red card)
  local W = pfUI.octoui.W
  local card, reds = W.Card, 0
  W.Card = function(p, t, a, b, c) if t == "Your DLLs are out of date" then reds = reds + 1 end return card(p, t, a, b, c) end
  O:Rebuild("home") O:Page("home")
  local home = reds
  O:Rebuild("stdlls") O:Page("stdlls")
  ok(home > 0 and reds > home, "a red card on Home (" .. home .. ") and on Settings > DLLs (" .. (reds - home) .. ")")
  if Mock and Mock.Shot then O:Select("o:stdlls") Mock.Shot("dll-page", pfUI.gui) end
  do
    local was = rawget(_G, "OCTO_PC")
    rawset(_G, "OCTO_PC", { os = "Mac", gpu = {} })
    ok(string.find(DC.HowTo(), "Terminal", 1, true) and not string.find(DC.HowTo(), ".bat", 1, true), "on a Mac: the steps for a Mac")
    local built, err = pcall(function() O:Rebuild("stperf") O:Page("stperf") end)
    ok(built, "the Performance page builds on a Mac: " .. tostring(err))
    rawset(_G, "OCTO_PC", was)
    O:Rebuild("stperf")
    ok(string.find(DC.HowTo(), "Mac or Linux", 1, true), "not known: Mac and Linux named too")
  end
  now.WeirdUtils, now.GetNampowerVersion = nil, nil
  Put(now)
  ok(By("DucielPerf").state == "unknown" and By("nampower").state == "old", "DucielPerf without a version: not called old; nampower from before it had one: old")
  _G.pfUI_config.perf.dllalert = "0"
  _G.pfUI_cache.dllalert = nil
  ok(not DC.Alert(), "switched off: no box")
  _G.pfUI_config.perf.dllalert = "1"
  Put({})
  reds = 0
  O:Rebuild("home") O:Page("home")
  ok(table.getn(DC.Old()) == 0 and reds == 0 and By("SuperWoW").state == "none", "no DLLs at all: nothing to warn about")
  W.Card = card
  Put(keep)
  _G.pfUI_cache.dllalert = nil
  O:Rebuild("home")
  O:Rebuild("stdlls")
end
