-- UpsiUI: old chat lines that came back at every login (modules/chat.lua, 25 Dec 2026, Morlitanan), run by tests\parts.lua
local ok = octo_ok
if not (pfUI.chat and pfUI.chat.DropStale) then ok(true, "no chat module here") return end
local id = 6
local f = _G["ChatFrame" .. id]
local realm, me = GetRealmName(), UnitName("player")
local db = pfUI_cache.chathistory[realm][me]
local was, wasLog, wasHook, wasEvent, wasClock = db[id], f.pfCombatLog, f.HookAddMessage, event, Mock.clock
local shown = 0
local Add, wasID = pfUI.chat.AddLine, f.GetID
f.GetID = function() return id end
f.HookAddMessage = function() shown = shown + 1 end
db[id] = {}
for i = 1, 29 do db[id][i] = "13 September " .. i end
f.pfCombatLog = true
event = "CHAT_MSG_SPELL_SELF_DAMAGE"
Add(f, "Your Fireball hits.", 1, 1, 0)
event = "CHAT_MSG_COMBAT_SELF_HITS"
Add(f, "You hit.", 1, 1, 0)
ok(db[id][1] == "13 September 1" and shown == 2, "combat lines: shown, never saved")
event = "CHAT_MSG_CHANNEL"
Add(f, "LFM tonight", 1, .8, .8)
ok(string.find(db[id][1], "LFM tonight", 1, true) and shown == 3, "world chat in the same window is saved")
event = "CHAT_MSG_LOOT"
for i = 1, 40 do Add(f, "loot " .. i, 0, 1, 0) end
local old
for _, l in ipairs(db[id]) do if string.find(l, "September", 1, true) then old = true end end
ok(not old and table.getn(db[id]) == 29 and string.find(db[id][1], "loot 40", 1, true), "the old lines make room, 29 are kept, newest first")
Mock.clock = 30 * 86400
db[id].at = Mock.clock - 86400
pfUI.chat.DropStale(id)
ok(table.getn(db[id]) == 29, "saved yesterday: stays")
db[id].at = Mock.clock - 8 * 86400
pfUI.chat.DropStale(id)
ok(table.getn(db[id]) == 0, "nothing new for a week: gone")
db[id] = { "13 September 1", "13 September 2" }
pfUI.chat.DropStale(id)
ok(table.getn(db[id]) == 0, "from before the fix (no date): gone")
db[id], f.pfCombatLog, f.HookAddMessage, event, Mock.clock, f.GetID = was, wasLog, wasHook, wasEvent, wasClock, wasID
