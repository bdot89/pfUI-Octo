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
-- (29 Dec 2026, "chat starting halfway through") messages with nothing to read take no line
do
  db[id] = {}
  local n, last = 0, nil
  f.HookAddMessage = function(_, t) n = n + 1 last = t end
  local before = pfUI.chat.blank or 0
  for _, t in ipairs({ "", " ", "\n", "|cffff0000|r", "|cffffffff \n |r" }) do Add(f, t, 1, 1, 1) end
  ok(n == 0 and pfUI.chat.blank == before + 5 and table.getn(db[id]) == 0, "empty messages: no line, not saved, counted")
  ok(pfUI.chat.Readable("Welcome\n\n\n") == "Welcome" and pfUI.chat.Readable("|cffff0000Hi\n\n|r") == "|cffff0000Hi|r", "empty lines at the end of a message go")
  ok(pfUI.chat.Readable("One\nTwo") == "One\nTwo" and pfUI.chat.Readable("  two spaces") == "  two spaces", "the rest of a message stays as it is")
  f.pfCombatLog = true
  Add(f, "", 1, 1, 1)
  Add(f, "You hit.", 1, 1, 1)
  ok(n == 1 and last == "You hit.", "the combat log too")
  f.pfCombatLog = nil
  f.HookAddMessage = function() shown = shown + 1 end
end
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
