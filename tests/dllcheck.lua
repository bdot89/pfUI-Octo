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
  local now = { WeirdUtils = { ducielperf = "1.0" }, DucielPerf_GetSetting = fn, C_UnitAuras = {}, CLASSIC_API_VERSION = 12309,
    SUPERWOW_VERSION = "2.2", GetNampowerVersion = function() return 5, 0, 0 end, QueueSpellByName = fn, UnitXP = fn }
  Put(now)
  ok(table.getn(DC.Old()) == 0 and By("ClassicAPI").ver == "1.23.9" and By("ClassicAPI").state == "ok", "everything new: no warning")
  ok(By("UnitXP_SP3").state == "unknown", "UnitXP_SP3 does not tell its version: said so, never a warning")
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
