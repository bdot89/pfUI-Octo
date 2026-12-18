-- pfUI Octo: enchant requests (modules/enchantwork.lua), run by tests\run.lua. 18 Dec 2026, Bread on Discord.
local ok = octo_ok
local E = pfUI.enchantwork
ok(E and E.Parse and E.Hear, "enchant requests loaded (pfUI.enchantwork)")
if not E then return end
local cfg = pfUI_config.enchwork
ok(cfg and cfg.enable == "0", "off as it comes")

local was = pfUI_cache.profknown
local me = (UnitName("player") or "?") .. "-" .. (GetRealmName and GetRealmName() or "?")
local known = {}
for _, n in ipairs({ "Weapon - Crusader", "Weapon - Agility", "2H Weapon - Agility", "Weapon - Spell Power", "Boots - Agility",
  "Boots - Greater Agility", "Boots - Minor Speed", "Chest - Greater Stats", "Gloves - Agility", "Gloves - Fire Power", "Bracer - Superior Strength",
  "Cloak - Resistance", "Cloak - Greater Fire Resistance", "Bracer - Healing Power", "Weapon - Fiery Weapon" }) do known["Enchant " .. n] = 1 end
pfUI_cache.profknown = { [me] = { Enchanting = known } }
ok(table.getn(E.Recipes()) > 150, "every enchant is read (" .. table.getn(E.Recipes()) .. ")")

-- line -> what you can do ("general" = names none, "no" = not a request, "-x" = asked for, not known)
for _, c in ipairs({
  { "LF enchanter", "general" },
  { "LF ench in IF pst, have mats", "general" },
  { "any enchanters on?", "general" },
  { "Enchanter in Orgrimmar?", "general" },
  { "looking for an enchanter with crusader", "Weapon - Crusader" },
  { "WTB Crusader, have mats + tip", "Weapon - Crusader" },
  { "LF enchanter 15 agi weapon", "Weapon - Agility" },
  { "LF enchanter 25 agi 2h", "2H Weapon - Agility" },
  { "lf enchanter crusader on 2h weapon", "Weapon - Crusader" },
  { "LF Enchanter agi boots", "Boots - Greater Agility" },
  { "LF enchanter for greater agility to boots", "Boots - Greater Agility" },
  { "LF enchanter +30 spell dmg to weapon", "Weapon - Spell Power" },
  { "need enchanter 30sp wep", "Weapon - Spell Power" },
  { "LF ench fire damage gloves", "Gloves - Fire Power" },
  { "LF enchanter greater stats chest, agi gloves and superior str bracers", "Chest - Greater Stats, Gloves - Agility, Bracer - Superior Strength" },
  { "LF enchanter fire res cloak", "Cloak - Greater Fire Resistance" },
  { "LF run speed boots enchant", "Boots - Minor Speed" },
  { "LF enchanter healing bracers", "Bracer - Healing Power" },
  { "WTB |cffffffff|Henchant:20034|h[Enchant Weapon - Crusader]|h|r", "Weapon - Crusader" },
  { "LF enchanter for |cffa335ee|Hitem:1:0:0:0|h[Blade of Agility]|h|r", "general" },
  { "LF enchanter lifesteal weapon", "-Weapon - Lifestealing" },
  { "LF enchanter stealth cloak", "-Cloak - Stealth" },
  { "Enchanter LFW, crusader, spell power, your mats", "no" },
  { "WTS enchants, all the good ones, pst", "no" },
  { "300 enchanter lf work in SW", "no" },
  { "I can enchant crusader, anyone need?", "no" },
  { "LFM Scholo need healer and dps", "no" },
  { "LF2M enchanter or any dps for Strat", "no" },
  { "WTB |cffffffff|Hitem:16252:0:0:0|h[Formula: Enchant Weapon - Crusader]|h|r", "no" },
  { "LF help with Scarlet Crusader quest", "no" },
  { "WTB enchant mats, large brilliant shards", "no" },
  { "WTB enchanted leather", "no" },
  { "LF tank for life", "no" },
  { "WTB agility weapon lvl 40", "no" },
  { "LF alchemist, have mats", "no" },
  { "where do I learn enchanting", "no" },
}) do
  local r = E.Parse(c[1])
  local got = "no"
  if r then got = r.general and "general" or table.getn(r.can) > 0 and E.Names(r.can, 9) or ("-" .. E.Names(r.cannot, 9)) end
  ok(got == c[2], "\"" .. c[1] .. "\" = " .. c[2] .. (got ~= c[2] and (" (got " .. got .. ")") or ""))
end

-- the box: one line a player, what you cannot do stays out, the whisper is typed and not sent
local sent, typed = 0, nil
local kSend, kOpen, kTime, kFight = rawget(_G, "SendChatMessage"), rawget(_G, "ChatFrame_OpenChat"), rawget(_G, "GetTime"), rawget(_G, "UnitAffectingCombat")
local now = 9000
_G.SendChatMessage = function() sent = sent + 1 end
_G.ChatFrame_OpenChat = function(s) typed = s end
_G.GetTime = function() return now end
_G.UnitAffectingCombat = function() return nil end
cfg.enable = "1"
E.Apply()
E.Hear("LF enchanter crusader", "Anna")
E.Hear("LF enchanter crusader", "Anna")
E.Hear("LF enchanter lifesteal weapon", "Otto")
ok(table.getn(E.list) == 1 and E.frame and E.frame:IsShown() and E.frame.rows[1].e.who == "Anna", "one row a player; an enchant you do not know is not shown")
E.Whisper(E.list[1])
ok(typed and string.find(typed, "^/w Anna ") and string.find(typed, "Weapon - Crusader", 1, true) and sent == 0, "Whisper types it and sends nothing (" .. tostring(typed) .. ")")
E.Dismiss(E.list[1])
E.Hear("LF enchanter crusader", "Anna")
ok(table.getn(E.list) == 0 and not E.frame:IsShown(), "x: gone, and quiet for a while")
cfg.general = "0"
E.Hear("LF enchanter", "Ben")
ok(table.getn(E.list) == 0, "requests that name nothing can be left out")
cfg.general = "1"
E.Hear("LF enchanter", "Ben")
_G.UnitAffectingCombat = function() return 1 end
E.Draw()
ok(not E.frame:IsShown() and table.getn(E.list) == 1, "hidden in a fight, kept")
_G.UnitAffectingCombat = function() return nil end
E.Draw()
ok(E.frame:IsShown(), "back after it")
now = now + 3600
E.Draw()
ok(table.getn(E.list) == 0, "old requests go")
E.Sample()
ok(table.getn(E.list) == 1, "Show a sample")
cfg.enable = "0"
E.list, E.quiet, E.heard = {}, {}, {}
E.Apply()
ok(not E.frame:IsShown(), "off: nothing on the screen")
_G.SendChatMessage, _G.ChatFrame_OpenChat, _G.GetTime, _G.UnitAffectingCombat = kSend, kOpen, kTime, kFight
pfUI_cache.profknown = was
