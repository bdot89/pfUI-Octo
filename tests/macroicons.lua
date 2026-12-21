-- Macros saved with a number for an icon (21 Dec 2026, Big Ouwl), and /startattack on the real swing state.
local ok = octo_ok
local MI = pfUI.macroicons
ok(MI and MI.Fix and MI.Slot, "macro icons loaded")

local NAMES = { "GetMacroInfo", "EditMacro", "C_Macro", "GetMacroIconInfo", "GetNumMacroIcons", "GetActionTexture", "GetActionText", "CleveRoids" }
local keep = {}
for _, k in ipairs(NAMES) do keep[k] = rawget(_G, k) end

-- the client: the icon is a file name, and a number is taken for one
local MACROS, edits
local ICONS = { "Interface\\Icons\\INV_Misc_QuestionMark", "Interface\\Icons\\Ability_Ambush", "Interface\\Icons\\Spell_Fire_Fireball" }
local function Reset()
  edits = 0
  MACROS = {
    [1] = { "Heal", "3", "#showtooltip Chain Heal\n/cast Chain Heal" },
    [2] = { "Ball", "3", "/cast Fireball" },
    [3] = { "Good", "Spell_Nature_HealingTouch", "#showtooltip\n/cast Healing Touch" },
    [20] = { "Lost", "900", "/say hi" },
  }
end
_G.GetNumMacroIcons = function() return table.getn(ICONS) end
_G.GetMacroIconInfo = function(i) return ICONS[i] end
_G.GetMacroInfo = function(i) local m = MACROS[i] if m then return m[1], "Interface\\Icons\\" .. m[2], m[3] end end
_G.EditMacro = function(i, n, icon, body)
  edits = edits + 1
  assert(n == nil and body == nil, "only the icon may change")
  MACROS[i][2] = tostring(icon)
end
_G.C_Macro = nil

ok(MI.Number("Interface\\Icons\\3") == 3 and not MI.Number("Interface\\Icons\\INV_Sword_25") and not MI.Number(nil)
  and not MI.Number("Interface\\Icons\\INV_Sword_25"), "a number for an icon is told from a real one")
Reset()
ok(MI.Fix() == 3 and MACROS[1][2] == "Spell_Fire_Fireball" and MACROS[2][2] == "Spell_Fire_Fireball" and MACROS[20][2] == "INV_Misc_QuestionMark"
  and MACROS[3][2] == "Spell_Nature_HealingTouch", "numbers become the icon they stand for, real icons are left alone")
ok(MI.Fix() == 0 and edits == 3, "and nothing is edited again")
MACROS[1][2] = "3"
ok(MI.Fix() == 1, "saved with a number again: mended again")

-- ClassicAPI shows the spell only over the question mark
Reset()
_G.C_Macro = { SetMacroDisplay = function() end, EditMacro = function(i, n, icon) return _G.EditMacro(i, n, icon) end }
MI.Fix()
ok(MACROS[1][2] == "INV_Misc_QuestionMark" and MACROS[2][2] == "Spell_Fire_Fireball", "ClassicAPI: a #showtooltip macro gets the question mark, so its spell shows")
_G.C_Macro = nil

-- a client that will not take it: tried once, no loop
Reset()
MACROS[2], MACROS[20] = nil, nil
MACROS[1][1] = "Stuck"
local real = _G.EditMacro
_G.EditMacro = function() edits = edits + 1 end
MI.Fix() MI.Fix() MI.Fix()
ok(edits == 1, "a macro that cannot be mended is tried once")
_G.EditMacro = real

-- an own picture called 7
Reset()
MACROS = { [1] = { "Own", "7", "/say 7" } }
table.insert(ICONS, "Interface\\Icons\\7")
ok(MI.Fix() == 0 and MACROS[1][2] == "7", "a real picture file named 7 stays")
table.remove(ICONS)

-- the bars
local TEX, TEXT = "Interface\\Icons\\3", "Heal"
_G.GetActionTexture = function() return TEX end
_G.GetActionText = function() return TEXT end
_G.CleveRoids = { Actions = { [5] = { active = { texture = "Interface\\Icons\\Spell_Nature_HealingWaveGreater" } } } }
ok(MI.Slot(5) == "Interface\\Icons\\Spell_Nature_HealingWaveGreater", "a bar shows the spell SuperCleveRoidMacros chose, never the number")
ok(MI.Slot(6) == "Interface\\Icons\\Spell_Fire_Fireball", "without a choice: the icon of that number, as a whole path")
_G.CleveRoids = nil
TEX = "Interface\\Icons\\900"
ok(MI.Slot(6) == "Interface\\Icons\\INV_Misc_QuestionMark", "nothing known: the question mark")
TEX = nil
ok(MI.Slot(6) == nil, "an empty slot stays empty")
for _, k in ipairs(NAMES) do _G[k] = keep[k] end

-- ------------------------------------------------------------ /startattack: the swing, not our flag
local function read(p) local h = io.open(p, "rb") local s = h:read("*a") h:close() return (string.gsub(s, "\r\n", "\n")) end
local core, console = read("scrm/Core.lua"), read("scrm/Console.lua")
local function cut(src, from, to)
  local a = assert(string.find(src, from, 1, true), from)
  local b = assert(string.find(src, to, a, true), to)
  return string.sub(src, a, b - 1)
end
-- the game: AttackTarget() is a toggle; the swing goes on over a change to another live enemy
local W = { swing = false, target = "wolf", dead = {}, attack = nil, now = 100, scans = 0 }
local CR = { CurrentSpell = { autoAttack = false }, Localized = { Attack = "Attack" }, actionSlots = {}, Hooks = {}, Frame = {}, FixEmptyTarget = function() end,
  IsUnitDead = function() return W.dead[W.target] end, ClearResistState = function() end, Sequences = {},
  ClearAction = function() end, IndexActionSlot = function() end, QueueActionUpdate = function() end }
local env = { CleveRoids = CR, CleveRoidMacros = { realtime = 0 }, GetTime = function() return W.now end,
  UnitExists = function() return W.target ~= nil end, UnitCanAttack = function() return W.target ~= nil and W.target ~= "friend" end,
  TargetNearestEnemy = function() W.target = "near" end, AttackTarget = function() W.swing = not W.swing end,
  IsAttackAction = function(i) W.scans = W.scans + 1 return i == W.attack end,
  IsCurrentAction = function(i) return i == W.attack and W.swing and 1 or nil end }
env.CR = CR
CR.Hooks.IsCurrentAction = env.IsCurrentAction
setmetatable(env, { __index = _G })
local function load(src) local f = assert(loadstring(src)) setfenv(f, env) return f() end
load(cut(core, "function CleveRoids.GetProxyActionSlot(slot)", "-- Resolves nested macro"))
load(cut(core, "-- pfUI Octo: the real swing state from the bars", "function CleveRoids.DeferStopAttack()"))
local Conditional = load(cut(core, "local function _startAttackAction()", "-- Attempts to conditionally start") .. "\nreturn _startAttackAction")
local Slash = load(cut(console, "local StartAttack = function(msg)", "local StopAttack = function(msg)") .. "\nreturn StartAttack")
load(cut(core, "function CleveRoids.Frame:PLAYER_TARGET_CHANGED()", "    -- Clear resist state when target changes") .. "\nend")
load(cut(core, "function CleveRoids.Frame:ACTIONBAR_SLOT_CHANGED()", "    CleveRoids.ClearAction(arg1)") .. "\nend")
local function Target(who) W.target = who CR.Frame:PLAYER_TARGET_CHANGED() end

for name, Start in pairs({ ["/startattack"] = Slash, ["[cond] startattack"] = Conditional }) do
  for _, slot in ipairs({ 7, 113 }) do
    W.attack, W.swing, W.target, W.dead = slot, false, "wolf", {}
    CR.CurrentSpell.autoAttack, CR.CurrentSpell.autoAttackLock = false, false
    CR.Frame:ACTIONBAR_SLOT_CHANGED()
    Start("")
    ok(W.swing, name .. " starts the swing (Attack on slot " .. slot .. ", no button named Attack)")
    Target("bear")
    Start("")
    ok(W.swing, name .. " after a change to another enemy keeps swinging")
    CR.CurrentSpell.autoAttack = false -- stale false
    CR.CurrentSpell.autoAttackLock = false
    Start("")
    ok(W.swing and CR.CurrentSpell.autoAttack, name .. " with the flag wrongly off keeps swinging and puts it right")
    W.swing = false                    -- the target died, no PLAYER_LEAVE_COMBAT: stale true
    CR.CurrentSpell.autoAttackLock = false
    Start("")
    ok(W.swing, name .. " with the flag wrongly on starts the swing")
  end
  -- a macro only NAMED Attack is not asked
  W.attack, W.swing, CR.actionSlots = 40, true, { Attack = 3 }
  CR.Frame:ACTIONBAR_SLOT_CHANGED()
  CR.CurrentSpell.autoAttackLock = false
  Start("")
  ok(W.swing, name .. ": a macro named Attack does not hide the real slot")
  -- no Attack on any bar: the flag, which now outlives a change of enemy
  W.attack, W.swing, CR.actionSlots, CR.CurrentSpell.autoAttack = nil, false, {}, false
  CR.Frame:ACTIONBAR_SLOT_CHANGED()
  CR.CurrentSpell.autoAttackLock = false
  Start("")
  Target("boar")
  Start("")
  ok(W.swing, name .. " with no Attack on the bars: a change of enemy keeps swinging")
end
W.scans = 0
for i = 1, 50 do CR.RealAutoAttacking() end
ok(W.scans <= 121, "no Attack on the bars: the slots are not searched again and again (" .. W.scans .. ")")
W.now, W.attack = W.now + 3, 9
ok(CR.RealAutoAttacking() ~= nil, "and an Attack that turns up later is found")
W.target, CR.CurrentSpell.autoAttack = nil, true
CR.Frame:PLAYER_TARGET_CHANGED()
ok(CR.CurrentSpell.autoAttack == false, "no target: the flag is cleared")
CR.CurrentSpell.autoAttack = true
W.dead = { corpse = true }
Target("corpse")
ok(CR.CurrentSpell.autoAttack == false, "a dead target: the flag is cleared")
