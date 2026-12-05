-- pfUI Octo: GCD bar (modules/gcdbar.lua, gcdbar-options.lua) + where the GCD comes from (cursor.lua CR.ScanGCD),
-- 5 Dec 2026, run by tests\run.lua
local ok = octo_ok
local CR, GB = pfUI.cursor, pfUI.gcdbar
local O = pfUI.octoui and pfUI.octoui.Options
ok(GB and GB.NewLook and GB.Draw and GB.Visible and GB.Apply, "gcdbar.lua loaded")
if not GB or not GB.Draw or not CR or not O then return end
local G = pfUI_config.gcdbar

local env = getfenv and getfenv(GB.Apply) or _G
local saved = {}
local function Stub(name, v)
  if saved[name] == nil then saved[name] = { _G[name], rawget(env, name), true } end
  _G[name] = v
  if env ~= _G then rawset(env, name, v) end
end
local function Unstub()
  for name, s in pairs(saved) do
    _G[name] = s[1]
    if env ~= _G then rawset(env, name, s[2]) end
  end
  saved = {}
end

ok(G.enable == "0" and G.anchor == "castbar" and G.show == "busy", "defaults: off, under the cast bar, only while it runs")

-- the page: second tab under Swing Timer, builds in every direction
ok(O.BUILD and O.BUILD.gcdbar, "GCD bar page registered")
local tab
for _, n in ipairs(O.NAV) do if n[1] == "Swing Timer" then tab = n[2][2] end end
ok(tab == "GCD Bar", "GCD bar is the tab beside the swing bars")
for _, d in ipairs({ "right", "left", "up", "down" }) do
  G.dir = d
  local okb, err = pcall(function() O:Page("gcdbar") end)
  ok(okb, "GCD bar page builds going " .. d .. ": " .. tostring(err))
end
G.dir = "right"

-- where the GCD comes from: nampower, then ClassicAPI, then the spellbook
local now = GetTime()
Stub("GetSpellName", function(i) if i == 3 then return "Frostbolt", "Rank 1" end return "Attack" end)
Stub("GetSpellIdForName", function(n) return n == "Frostbolt" and 116 or 6603 end)
Stub("GetSpellIdCooldown", function(id)
  if id == 116 then return { gcdCategoryId = 133, gcdCategoryStartS = now - .5, gcdCategoryDurationMs = 1500, gcdCategoryRemainingMs = 1000 } end
  return { gcdCategoryId = 0 }
end)
CR.dllProbe, CR.gcdSource = nil, nil
ok(CR.ScanGCD() and CR.gcdSource == "nampower" and CR.gcdDur == 1.5 and math.abs(CR.gcdStart - (now - .5)) < 1e-6, "nampower: exact start and length")
ok(CR.dllProbe == 116, "nampower: a spell with a GCD category is the probe (not Attack)")
Stub("GetSpellIdCooldown", function() return { gcdCategoryId = 133, gcdCategoryRemainingMs = 0 } end)
local cspell = { GetSpellCooldown = function(id)
  if id == 61304 then return { startTime = now - .2, duration = 1, isEnabled = true, isOnGCD = true } end
end }
Stub("C_Spell", cspell)
CR.gcdSource = nil
ok(CR.ScanGCD() and CR.gcdSource == "ClassicAPI" and CR.gcdDur == 1, "ClassicAPI when nampower says no GCD")
cspell.GetSpellCooldown = function() return { startTime = now - 30, duration = 8 } end
Stub("GetSpellIdCooldown", nil)
Stub("GetNumSpellTabs", function() return 1 end)
Stub("GetSpellTabInfo", function() return "General", nil, 0, 2 end)
Stub("GetSpellCooldown", function(i) if i == 2 then return now - .1, 1.5, 1 end return 0, 0, 1 end)
CR.probe, CR.gcdSource = nil, nil
ok(CR.ScanGCD() and CR.gcdSource == "spellbook", "the spellbook when the DLLs have nothing (an 8 s cooldown is no GCD)")
Stub("C_Spell", nil)

-- drawing: fill, drain, directions
local L = GB.NewLook(UIParent)
G.width, G.height, G.fill = "200", "10", "fill"
GB.ApplyLook(L, 1)
GB.Draw(L, .25, 1.1)
ok(math.abs(L.fill:GetWidth() - 50) < .01, "a quarter done = a quarter full")
G.fill = "drain"
GB.Draw(L, .25, 1.1)
ok(math.abs(L.fill:GetWidth() - 150) < .01, "drain: a quarter done = three quarters left")
G.fill, G.dir = "fill", "up"
GB.ApplyLook(L, 1)
ok(L.f:GetWidth() == 10 and L.f:GetHeight() == 200, "up: the bar stands")
GB.Draw(L, .5, .7)
ok(math.abs(L.fill:GetHeight() - 100) < .01, "up: half done = half high")
G.dir = "right"
G.text = "1"
GB.ApplyLook(L, 1)
GB.Draw(L, .5, .75)
ok(L.text:IsShown(), "time left shown")
G.text = "0"

-- when it shows
Stub("UnitAffectingCombat", function() return nil end)
Stub("UnitCastingInfo", function() return nil end)
Stub("UnitChannelInfo", function() return nil end)
GB.tryUntil = nil
G.show = "busy"
ok(GB.Visible(true, now) and not GB.Visible(false, now), "busy: only while the GCD runs")
G.show = "combat"
ok(not GB.Visible(false, now), "combat: not out of combat")
G.show = "always"
ok(GB.Visible(false, now), "always")
G.show, G.hidecast = "busy", "1"
Stub("UnitCastingInfo", function() return "Frostbolt", nil, nil, nil, 1000, 3500 end)
ok(not GB.Visible(true, now), "hide while casting")
G.hidecast = "0"

-- the icon without SuperWoW: the action button pressed
G.enable, G.icon = "1", "1"
GB.superwow = nil
Stub("GetActionTexture", function() return "Interface\\Icons\\Spell_Fire_Fireball02" end)
if _G.UseAction then pcall(_G.UseAction, 7) end
ok(GB.lastIcon == "Interface\\Icons\\Spell_Fire_Fireball02", "the pressed button's icon is kept")
G.enable, G.icon = "0", "0"

-- switching
SlashCmdList.PFGCD("on")
ok(G.enable == "1" and GB.frame:IsShown(), "/pfgcd on")
SlashCmdList.PFGCD("off")
ok(G.enable == "0" and not GB.frame:IsShown(), "/pfgcd off")
ok(CR.gcdUsers.gcdbar and not CR.gcdUsers.gcdbar(), "the bar keeps the GCD scan going only while it is on")

Unstub()
