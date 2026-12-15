-- Ready for nampower 5.0.0 (4 Dec 2026). Its breaking changes, as far as pfUI Octo's code met them:
--   - six event CVars removed: GetCVar / SetCVar on them raise an error (pfUI.lua's NP_CVAR_SHIM makes them harmless)
--   - GetSpellModifiers' percent is a change from 0 (-20) instead of the multiplier (80): scrm API.PercentFactor
--   - IsSpellInRange answers nil instead of -1 for spells it can't check: scrm API.IsSpellInRange
--   - true/false answers are 1/nil (GetCurrentCastingInfo's casting / channeling): OctoRinse's stop-cast check
--   - spellFamilyFlags became spellFamilyFlagsLow / High: scrm's Kidney Shot check
local ok = octo_ok
local DIR = "."
local function read(p)
  local h = io.open(DIR .. "/" .. p, "rb")
  if not h then return nil end
  local s = h:read("*a")
  h:close()
  -- (15 Dec 2026) a file saved with Windows line ends hid the shim's "\nend\n": compare without the \r
  return (string.gsub(s, "\r", ""))
end

-- the CVar shim: the same block sits in pfUI.lua and in WhoDidIt's and OctoRank's ChronicleLoader.lua. Each copy runs
-- here on its own, over a fake client (earlier tests replace the global GetCVar, so the live one can't be used).
local function shimBlock(path)
  local src = read(path) or ""
  local a = string.find(src, "if not NP_CVAR_SHIM and GetCVar and SetCVar then", 1, true)
  local b = a and string.find(src, "\nend\n", a, true)
  if not (a and b) then return nil end
  return string.sub(src, a, b + 4)
end
for _, path in ipairs({ "pfUI.lua", "../WhoDidIt/ChronicleLoader.lua", "../OctoRank/ChronicleLoader.lua" }) do
  local block = shimBlock(path)
  ok(block ~= nil, path .. " has the nampower 5 CVar shim")
  if block then
    local np5, cvars = false, { farclip = "500" }
    local gone = Mock.NP5_GONE
    local env = { pcall = pcall, error = error }
    env.GetCVar = function(n)
      if np5 and gone[n] then error("Couldn't find CVar named '" .. tostring(n) .. "'") end
      return cvars[n]
    end
    env.SetCVar = function(n, v, extra)
      if np5 and gone[n] then error("Couldn't find CVar named '" .. tostring(n) .. "'") end
      cvars[n] = tostring(v)
      env.extra = extra
    end
    local fn = loadstring(block)
    setfenv(fn, env)
    fn()
    ok(env.NP_CVAR_SHIM == true, path .. ": the shim goes in")
    -- nampower 4.x: the six names still work as plain CVars
    env.SetCVar("NP_EnableAutoAttackEvents", "0")
    ok(cvars.NP_EnableAutoAttackEvents == "0" and env.GetCVar("NP_EnableAutoAttackEvents") == "0",
      path .. ": nampower 4 - SetCVar / GetCVar on the event CVars reach the client as before")
    -- nampower 5: the client raises, the shim doesn't
    np5 = true
    local okSet = pcall(env.SetCVar, "NP_EnableAutoAttackEvents", "1")
    local okGet, v = pcall(env.GetCVar, "NP_EnableSpellHealEvents")
    ok(okSet and okGet and v == "1", path .. ": nampower 5 - SetCVar on a removed CVar does nothing, GetCVar answers \"1\" (got "
      .. tostring(okSet) .. ", " .. tostring(okGet) .. ", " .. tostring(v) .. ")")
    env.SetCVar("farclip", "444", "x")
    ok(env.GetCVar("farclip") == "444" and env.extra == "x", path .. ": every other CVar still works, extra arguments passed on")
    local okOther = pcall(env.GetCVar, "NoSuchCVar")
    ok(okOther, path .. ": other names go to the client unchanged")
    -- what Chronicle's ChronicleLog:Enable does, under nampower 5
    local okChron = pcall(function()
      env.SetCVar("NP_EnableAutoAttackEvents", 1) env.SetCVar("NP_EnableSpellHealEvents", 1)
      env.SetCVar("NP_EnableSpellEnergizeEvents", 1) env.SetCVar("NP_EnableAuraCastEvents", 1)
      env.SetCVar("NP_EnableSpellGoEvents", 1) env.SetCVar("NP_EnableSpellStartEvents", 1)
    end)
    ok(okChron, path .. ": nampower 5 - the raid logger's six SetCVar lines no longer fail")
    -- a second copy steps aside
    local before = env.GetCVar
    local fn2 = loadstring(block)
    setfenv(fn2, env)
    fn2()
    ok(env.GetCVar == before, path .. ": a second copy doesn't wrap the shim again")
  end
end

-- scrm's percent modifier: run the real function against both versions
do
  local src = read("scrm/NampowerAPI.lua") or ""
  local a = string.find(src, "function API.PercentFactor", 1, true)
  local b = a and string.find(src, "\nend\n", a, true)
  ok(a and b, "scrm has API.PercentFactor")
  if a and b then
    local major = 4
    local API = { GetVersion = function() return major, 6, 1 end }
    local fn = loadstring("local API = ...\n" .. string.sub(src, a, b + 4))
    fn(API)
    ok(API.PercentFactor(80) == 0.8 and API.PercentFactor(110) == 1.1, "nampower 4: 80 means 80%, 110 means 110%")
    major = 5
    ok(math.abs(API.PercentFactor(-20) - 0.8) < 1e-9 and math.abs(API.PercentFactor(10) - 1.1) < 1e-9,
      "nampower 5: -20 means 80%, 10 means 110%")
    major = 9999
    ok(math.abs(API.PercentFactor(-20) - 0.8) < 1e-9, "a nampower dev build (9999) counts as 5+")
    ok(API.PercentFactor(0) == 1 and API.PercentFactor(nil) == 1, "no modifier: factor 1")
  end
  local util = read("scrm/Utility.lua") or ""
  ok(string.find(util, "modified * (percent / 100)", 1, true) == nil and string.find(src, "modified * (percent / 100)", 1, true) == nil,
    "no duration maths left that reads nampower 5's -20 as a multiplier")
  ok(string.find(src, "if nativeResult == nil then nativeResult = -1 end", 1, true) ~= nil,
    "scrm IsSpellInRange: nampower 5's nil counts like 4.x's -1 (self / ground spells stay in range)")
  ok(string.find(util, "\"spellFamilyFlagsLow\"", 1, true) ~= nil and string.find(util, "pcall(GetSpellRecField, spellID, \"spellFamilyFlags\")", 1, true) ~= nil,
    "scrm Kidney Shot: reads spellFamilyFlagsLow, the old field only as a guarded fallback")
end

-- no code of ours compares nampower's casting flags with 0
do
  local rinse = read("modules/rinse.lua") or ""
  ok(string.find(rinse, "c == 0 and ch == 0", 1, true) == nil, "OctoRinse: 'not casting' works with nampower 5's nil")
end

-- (4 Dec 2026, user: "MAKE PEOPLE KNOW ... POPUP IN GAME") an older nampower gets the update pop-up; 5+ and none don't
do
  local keep = rawget(_G, "GetNampowerVersion")
  _G.GetNampowerVersion = function() return 4, 6, 1 end
  ok(pfUIOctoNampowerOld() == "4.6.1", "nampower 4.6.1: the update pop-up shows")
  _G.GetNampowerVersion = function() return "4.6.1" end
  ok(pfUIOctoNampowerOld() == "4.6.1", "an old build's version string is read too")
  _G.GetNampowerVersion = function() return 5, 0, 0 end
  ok(pfUIOctoNampowerOld() == nil, "nampower 5.0.0: no pop-up")
  _G.GetNampowerVersion = nil
  ok(pfUIOctoNampowerOld() == nil, "no nampower: no pop-up")
  _G.GetNampowerVersion = keep
end
