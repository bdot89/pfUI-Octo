-- pfUI Octo: cursor ring + crosshair (modules/cursor.lua, cursor-options.lua, 5 Dec 2026), run by tests\run.lua
local ok = octo_ok
local CR, CH = pfUI.cursor, pfUI.crosshair
local O = pfUI.octoui and pfUI.octoui.Options
ok(CR and CR.NewRing and CR.RingFill and CR.ScanGCD and CR.Cast, "cursor.lua loaded")
ok(CH and CH.Range and CH.Visible and CH.ApplyLook, "crosshair loaded")
if not CR or not CR.NewRing or not CH or not CH.Range or not O then return end
local G, X = pfUI_config.cursor, pfUI_config.crosshair

-- globals the module reads go through pfUI's environment: stub both
local env = getfenv and getfenv(CR.Cast) or _G
local saved = {}
local function Stub(name, v)
  if saved[name] == nil then saved[name] = { _G[name], rawget(env, name) } end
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

-- defaults: both off (they draw on the whole screen)
ok(G.enable == "0" and X.enable == "0", "ring and crosshair start off")
ok(G.show == "always" and X.show == "either" and X.shape == "crossdot", "default modes")

-- the page: Quality of Life's second tab, builds
ok(O.BUILD and O.BUILD.qolcursor, "Cursor page registered")
local okb, err = pcall(function() O:Page("qolcursor") end)
ok(okb, "Cursor page builds: " .. tostring(err))
local inQol
for _, n in ipairs(O.NAV) do
  if n[1] == "Quality of Life" then inQol = n[2][2] end
end
ok(inQol == "Cursor", "Cursor is the second tab under Quality of Life (" .. tostring(inQol) .. ")")

-- the turned texture never reads past the texture's edge, and 0 degrees is upright
local tc = {}
local fake = { SetTexCoord = function(_, a, b, c, d, e, f, g, h) tc = { a, b, c, d, e, f, g, h } end }
local inside = true
for deg = 0, 360, 7 do
  CR.Turn(fake, deg)
  for i = 1, 8 do if tc[i] < -1e-6 or tc[i] > 1 + 1e-6 then inside = false end end
end
ok(inside, "turned pieces stay inside the texture at every angle")
CR.Turn(fake, 0)
ok(math.abs(tc[1] - tc[3]) < 1e-6 and tc[2] < tc[4] and tc[1] < tc[5], "0 degrees: upright (left edge left, top on top)")
CR.Turn(fake, 90)
-- turned a quarter clockwise, the screen's top-left corner shows the texture's bottom-left
ok(tc[1] < .5 and tc[2] > .5, "90 degrees turns clockwise")

-- the ring fills piece by piece
local R = CR.NewRing(UIParent)
CR.RingSize(R, 30, 2)
local function Shown()
  local n = 0
  for i = 1, table.getn(R.segs) do if R.segs[i]:IsShown() then n = n + 1 end end
  return n
end
CR.RingFill(R, .5, true)
ok(Shown() == 37, "half full = 36 pieces + the one being filled (" .. Shown() .. ")")
CR.RingFill(R, 1, true)
ok(Shown() == 72 and not R.spark:IsShown(), "full = all 72, no spark")
CR.RingFill(R, nil)
ok(Shown() == 0, "empty = none")
CR.RingSize(R, 60, 3)
ok(math.abs(R.f:GetWidth() * 44 * math.sqrt(2) / 128 - 60) < .01, "frame sized so the ring's edge is at the radius")

-- your cast: libcast's milliseconds into seconds, channels marked
Stub("UnitCastingInfo", function() return "Frostbolt", nil, nil, nil, 1000, 3500 end)
Stub("UnitChannelInfo", function() return nil end)
local s, e, chan = CR.Cast()
ok(s == 1 and e == 3.5 and chan == false, "a cast in seconds")
Stub("UnitCastingInfo", function() return nil end)
Stub("UnitChannelInfo", function() return "Arcane Missiles", nil, nil, nil, 2000, 7000 end)
s, e, chan = CR.Cast()
ok(s == 2 and chan == true, "a channel")
Stub("UnitChannelInfo", function() return nil end)
ok(CR.Cast() == nil, "no cast")

-- the global cooldown from the spellbook, the finding spell asked first next time
local cds = { [1] = { 0, 0 }, [2] = { 50, 8 }, [3] = { 100, 1.5 } }
local asked = 0
Stub("GetNumSpellTabs", function() return 1 end)
Stub("GetSpellTabInfo", function() return "General", nil, 0, 3 end)
Stub("GetSpellCooldown", function(i) asked = asked + 1 local c = cds[i] or { 0, 0 } return c[1], c[2], 1 end)
CR.probe = nil
ok(CR.ScanGCD() and CR.gcdStart == 100 and CR.gcdDur == 1.5 and CR.probe == 3, "GCD found (an 8 s cooldown is not one)")
asked = 0
CR.ScanGCD()
ok(asked == 1, "next time only the spell that showed it is asked")
ok(math.abs(CR.GCD(100.75) - .5) < 1e-6 and CR.GCD(102) == nil, "GCD progress, then gone")

-- crosshair range: the Attack button first, then the distance, then the game's own checks
Stub("UnitExists", function() return 1 end)
Stub("UnitIsDeadOrGhost", function() return nil end)
Stub("UnitCanAttack", function() return 1 end)
Stub("HasAction", function(i) return i == 13 end)
Stub("IsAttackAction", function(i) return i == 13 end)
local inr = 1
Stub("IsActionInRange", function() return inr end)
local LC = pfUI.api.libclient
local oldDist = LC and LC.Distance
local dist = 20
if LC then LC.Distance = function() return dist end end
CH.attack = nil
ok(CH.Range() == "melee", "Attack button in range = melee")
inr = 0
ok(CH.Range() == "ranged", "out of melee, 20 yd = spell range")
dist = 50
ok(CH.Range() == "out", "50 yd = too far")
inr, dist = nil, 4
ok(CH.Range() == "melee", "no answer from the button: 4 yd counts as melee")
CH.attack = nil
Stub("HasAction", function() return nil end)
dist = 7
ok(CH.Range() == "ranged", "no Attack button: 7 yd is past the 5 yd melee range")
Stub("UnitCanAttack", function() return nil end)
ok(CH.Range() == "none", "a friend = no range colour")
if LC then LC.Distance = oldDist end

-- when the crosshair shows
Stub("UnitCanAttack", function() return 1 end)
Stub("UnitAffectingCombat", function() return nil end)
CH.tryUntil = nil
X.show = "combat"
ok(not CH.Visible(), "combat only: hidden out of combat")
X.show = "target"
ok(CH.Visible(), "enemy targeted: shown")
X.show = "either"
Stub("UnitExists", function() return nil end)
ok(not CH.Visible(), "no target, no fight: hidden")
X.show = "always"
ok(CH.Visible(), "always")
X.show = "either"

-- every shape builds
local L = CH.NewLook(UIParent)
local shapesOk = true
for _, sh in ipairs(CH.SHAPES) do
  X.shape = sh
  if not pcall(CH.ApplyLook, L, 1) then shapesOk = false end
end
X.shape = "crossdot"
ok(shapesOk, "every crosshair shape builds")

-- slash commands switch them
SlashCmdList.PFCURSOR("on")
ok(G.enable == "1" and CR.frame:IsShown(), "/pfcursor on")
SlashCmdList.PFCURSOR("off")
ok(G.enable == "0" and not CR.frame:IsShown(), "/pfcursor off")
SlashCmdList.PFCROSSHAIR("toggle")
ok(X.enable == "1", "/pfcrosshair toggle")
SlashCmdList.PFCROSSHAIR("off")
ok(X.enable == "0", "/pfcrosshair off")

Unstub()
