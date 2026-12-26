-- UpsiUI: tooltips hidden in combat / gone at once (modules/tooltip.lua Q), the power bar's fade (modules/powerbar.lua) and
-- the way back to our bags (modules/bags-options.lua). 26 Dec 2026, Discord. Run by tests\tooltip-extras.lua
local ok = octo_ok
local C, Q, tip = pfUI_config, pfUI.tooltip and pfUI.tooltip.quiet, GameTooltip
ok(Q and Q.Apply and Q.Blocked, "quiet tooltips are there")
if not Q then return end
local keep = { fight = UnitAffectingCombat, exists = UnitExists, unit = pfUI.tooltip.GetUnit, line = GameTooltipTextLeft1,
  combat = C.tooltip.combat, instant = C.tooltip.instant }
local names = { "Hide", "GetAlpha", "SetAlpha", "IsOwned", "IsShown" }
for _, n in ipairs(names) do keep[n] = rawget(tip, n) end
local fight, over, alpha, hidden, unit, text, owned = nil, nil, 1, 0, "none", "Wolf", true
_G.UnitAffectingCombat = function() return fight end
_G.UnitExists = function() return over end
pfUI.tooltip.GetUnit = function() return unit end
_G.GameTooltipTextLeft1 = { GetText = function() return text end }
tip.Hide = function() hidden = hidden + 1 end
tip.GetAlpha = function() return alpha end
tip.SetAlpha = function(_, a) alpha = a end
tip.IsOwned = function() return owned end
tip.IsShown = function() return true end
local function Run(what) _G.this = Q Q:GetScript(what)() end
local function Show() hidden = 0 Run("OnShow") Run("OnUpdate") end

C.tooltip.combat, C.tooltip.instant = "0", "0"
Q.Apply()
ok(not Q:IsShown(), "both off: nothing runs")
C.tooltip.combat = "units"
Q.Apply()
ok(Q:IsShown(), "one on: it runs with the tooltip")
unit = "mouseover"
Show()
ok(hidden == 0 and alpha == 1, "out of combat: shown")
fight = 1
Show()
ok(hidden == 1 and alpha == 0, "in combat: a unit is hidden, never seen")
Run("OnHide")
ok(alpha == 1, "and the box is solid again for the next one")
unit = "none"
Show()
ok(hidden == 0 and alpha == 1, "an item still shows")
C.tooltip.combat = "all"
Show()
ok(hidden == 1, "everything: the item hides too")
Run("OnHide")
fight = nil

C.tooltip.combat, C.tooltip.instant = "0", "1"
Q.Apply()
over = 1
Show()
Run("OnUpdate")
ok(hidden == 0, "at once: stays while the mouse is on it")
over = nil
Run("OnUpdate")
ok(hidden == 1, "the mouse leaves: gone")
over = 1
Show()
over, text = nil, "Fireball"
Run("OnUpdate") Run("OnUpdate")
ok(hidden == 0, "another tooltip in the same box stays")
Show()
alpha = .9
Run("OnUpdate")
ok(hidden == 1, "a chest's tooltip starts to fade: gone")
hidden, alpha = 0, 1
tip:FadeOut()
ok(hidden == 1, "a unit frame lets it go: gone")

C.tooltip.combat, C.tooltip.instant = keep.combat, keep.instant
_G.UnitAffectingCombat, _G.UnitExists, pfUI.tooltip.GetUnit, _G.GameTooltipTextLeft1 = keep.fight, keep.exists, keep.unit, keep.line
for _, n in ipairs(names) do rawset(tip, n, keep[n]) end
Q.Apply()

-- the power bar
local PB = pfUI.powerbar
local f, P = PB.frame, C.powerbar
local pk = { enable = P.enable, show = P.show, fade = P.fade, mana = UnitMana, max = UnitManaMax, kind = UnitPowerType, fight = UnitAffectingCombat }
local now, fighting = 60, nil
_G.UnitMana = function() return now end
_G.UnitManaMax = function() return 100 end
_G.UnitPowerType = function() return 3 end
_G.UnitAffectingCombat = function() return fighting end
P.enable, P.show, P.fade = "1", "active", "1"
PB.Apply()
ok(f:IsShown() and not f.left, "energy below full: shown")
now, fighting = 100, 1
PB.Update()
ok(f:IsShown() and not f.left, "full in combat: shown")
fighting = nil
PB.Update()
ok(f:IsShown() and f.left == 1 and f:GetScript("OnUpdate"), "full and out of combat: starts to fade")
_G.this, _G.arg1 = f, .4
f:GetScript("OnUpdate")()
PB.Update()
ok(f.left < .7 and f.left > .5, "another event does not start it again")
now = 40
PB.Update()
ok(f:IsShown() and not f.left and not f:GetScript("OnUpdate"), "energy used: back at once")
now = 100
PB.Update()
_G.this, _G.arg1 = f, 2
f:GetScript("OnUpdate")()
ok(not f:IsShown() and not f:GetScript("OnUpdate"), "faded: hidden, nothing runs")
now = 40 PB.Update() now = 100
P.fade = "0"
PB.Update()
ok(not f:IsShown(), "no fade: gone at once")
_G.UnitMana, _G.UnitManaMax, _G.UnitPowerType, _G.UnitAffectingCombat = pk.mana, pk.max, pk.kind, pk.fight
P.enable, P.show, P.fade = pk.enable, pk.show, pk.fade
PB.Apply()

-- our bags back on, whatever put them away
local O = pfUI.octoui.Options
local bk = { dis = C.disabled.bags, blizz = C.blizz.bags, on = C.bagsocto.enable, mark = pfUI_init and pfUI_init.bagshui, ch = pfUI.gui.settingChanged }
C.disabled.bags, C.blizz.bags, C.bagsocto.enable = "1", "0", "1"
local BO, redrawn = pfUI.bagsOcto, 0
local refresh = BO.Refresh
BO.Refresh = function() redrawn = redrawn + 1 end
pfUI_init = pfUI_init or {}
pfUI_init.bagshui, pfUI.gui.settingChanged = true, nil
ok(not O.BagsAreOn(), "bag module off after Bagshui: the switch says off")
O.BagsOn()
ok(O.BagsAreOn() and C.disabled.bags == "0" and not pfUI_init.bagshui and pfUI.gui.settingChanged, "on brings the module back, with a reload")
C.blizz.bags = "1"
ok(not O.BagsAreOn(), "the game's bags in use: the switch says off")
O.BagsOn()
ok(O.BagsAreOn() and C.blizz.bags == "0" and redrawn == 2, "on brings ours back")
BO.Refresh = refresh
C.disabled.bags, C.blizz.bags, C.bagsocto.enable, pfUI_init.bagshui, pfUI.gui.settingChanged = bk.dis, bk.blizz, bk.on, bk.mark, bk.ch
