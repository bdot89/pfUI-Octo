-- pfUI Octo: other players' gear for the realm Armory (modules/octoshare-groupgear.lua, 29 Nov 2026), run by tests\run.lua.
-- Every rule of the user's "never locked out of your own chat" gets a check here.
local ok = octo_ok
local OS = pfUI.octoshare
local G = OS and OS.groupgear
ok(G and G.Row and G.Entry and G.Tick, "group gear loaded (pfUI.octoshare.groupgear)")
if not G then return end
ok(not G.On(), "off for everyone since 1.3.3 (memory) until switched on")
G.SetOn(true)

local keep = {}
for _, k in ipairs({ "GetTime", "UnitName", "UnitExists", "UnitIsPlayer", "UnitIsConnected", "GetInventoryItemLink",
  "CheckInteractDistance", "NotifyInspect", "GetNumRaidMembers", "GetNumPartyMembers", "UnitAffectingCombat",
  "InspectFrame", "GetRealmName", "date" }) do keep[k] = rawget(_G, k) end
local realEmit, realMaster, realEnabled, realBusy, realAfk, realSend = OS.EmitBot, OS.Master, OS.Enabled, OS.UserBusy, OS.IsAfk, OS.Send
local clock = 5000
_G.GetTime = function() return clock end
_G.GetRealmName = function() return "Y'Shaarj" end
_G.date = function() return "2026-11-29" end
pfUI_cache = pfUI_cache or {}
pfUI_cache.octogear = { on2 = true }

-- the packing
ok(G.Enc(0, 3) == "000" and G.Enc(63, 2) == "0_" and G.Enc(64, 2) == "10" and G.Dec(G.Enc(16921, 3)) == 16921,
  "64-sign numbers: " .. G.Enc(16921, 3))
ok(G.Enc(5000, 2) == "00", "an enchant too big for 2 signs is sent as none")
ok(not string.find(G.A64, "[|%^~},`%.;:=%+]"), "the alphabet has none of the separators")
local units = {}
local function Gear(base, ench)
  local t = {}
  for _, s in ipairs(G.SLOTS) do t[s] = "|cffa335ee|Hitem:" .. (base + s) .. ":" .. (ench or 0) .. ":0:0|h[X]|h|r" end
  return t
end
_G.GetInventoryItemLink = function(u, s) return units[u] and units[u].gear and units[u].gear[s] end
_G.UnitName = function(u) if u == "player" then return "Me" end return units[u] and units[u].name end
_G.UnitExists = function(u) return u == "player" or units[u] ~= nil end
_G.UnitIsPlayer = function(u) return true end
_G.UnitIsConnected = function() return true end
_G.UnitAffectingCombat = function() return false end
units.raid1 = { name = "Tank", gear = Gear(20000, 1891), near = true }
local row = G.Row("raid1")
ok(row and string.len(row) == 17 * 5, "a full set is 17 slots x 5 signs (" .. tostring(row and string.len(row)) .. ")")
ok(G.Row("nobody") == nil, "no items readable: nothing")
local e = G.Entry("Tank", row, nil)
ok(e == "Tank=" .. row, "first time: the full set")
ok(G.Entry("Tank", row, row) == nil, "unchanged: nothing")
local changed = Gear(20000, 1891)
changed[1] = "|cff1eff00|Hitem:999:0:0:0|h[Hat]|h|r"
units.raid1.gear = changed
local d = G.Entry("Tank", G.Row("raid1"), row)
ok(d == "Tank+0" .. G.Enc(999, 3) .. "00", "one changed slot: a tiny delta (" .. tostring(d) .. ")")
-- (25 Dec 2026) a DMorph look on somebody is not their gear
do
  local look = Gear(20000, 1891)
  look[1] = "|cffa335ee|Hitem:952953:0:0:0|h[Worn Shortsword]|h|r"
  units.raid1.gear = look
  ok(G.Row("raid1", row) == row, "a DMorph look: the slot keeps what was known")
  ok(string.sub(G.Row("raid1"), 1, 5) == "00000" and string.sub(G.Row("raid1"), 6) == string.sub(row, 6), "...or is empty, never the look")
end
units.raid1.gear = Gear(30000, 0)
ok(string.sub(G.Entry("Tank", G.Row("raid1"), row), 1, 5) == "Tank=", "many changed slots: the full set again")
units.raid1.gear = Gear(20000, 1891)

-- three players fit one message, under the room
G.q = { "Aaa=" .. row, "Bbb=" .. row, "Ccc=" .. row, "Ddd=" .. row }
local m = G.TakeMessage()
ok(m and string.len(m) <= G.ROOM, "a message stays under the room (" .. string.len(m) .. ")")
local n = 0
for _ in string.gfind(m, "=") do n = n + 1 end
ok(n == 2 and table.getn(G.q) == 2, "two full sets per message (the room), the rest wait")
G.q = { "A+0" .. "00000", "B+1" .. "00000", "C+2" .. "00000", "D+3" .. "00000" }
m = G.TakeMessage()
ok(table.getn(G.q) == 1 and m == "A+000000;B+100000;C+200000", "at most 3 players per message")

-- once a day each, and the group is told so nobody else sends them
local told = {}
OS.Send = function(prefix, msg, chan) table.insert(told, prefix .. "|" .. msg .. "|" .. chan) end
_G.GetNumRaidMembers = function() return 1 end
_G.GetNumPartyMembers = function() return 0 end
G.q = {}
ok(G.Note("raid1", "Tank") and table.getn(G.q) == 1 and told[1] == "pfOG|got^Tank|RAID", "noted: queued, and the raid is told (" .. tostring(told[1]) .. ")")
ok(G.DoneToday("Tank"), "done for today")
G.Heard("pfOG", "got^Healer", "Someoneelse")
ok(G.Claimed("Healer") and G.DoneToday("Healer"), "another UpsiUI user took Healer: we skip them today")
G.Heard("pfOG", "got^Bob", "Me")
ok(not G.Claimed("Bob"), "our own claim is not counted twice")
ok(not G.Note("player", "Me"), "never your own (that goes with 1.3.1's own-gear report)")

-- the queue is capped: the oldest go
G.q = {}
for i = 1, 60 do table.insert(G.q, "x" .. i) end
G.DB().rows = {}
units.raid1.name = "Capper"
G.Note("raid1", "Capper")
ok(table.getn(G.q) == G.QMAX * G.PER and G.q[1] == "x" .. (61 - G.QMAX * G.PER + 1), "the queue keeps " .. G.QMAX .. " messages' worth, oldest dropped")

-- THE SLOW LANE: every hold
local sent = {}
OS.EmitBot = function(kind, payload) table.insert(sent, kind .. "^" .. payload) end
OS.Master = function() return "Errorgchat" end
OS.Enabled = function() return true end
OS.UserBusy = function() return false end
OS.IsAfk = function() return false end
OS.qn, OS.userChatAt, OS.combatUntil, OS.silentUntil = 0, -100, 0, 0
G.stopped, G.sentAt, G.settleUntil = false, {}, 0
G.q = { "A=x", "B=x", "C=x", "D=x", "E=x", "F=x", "G=x", "H=x", "I=x", "J=x", "K=x", "L=x", "M=x", "N=x", "O=x", "P=x" }
G.PER_SAVE = G.PER
G.PER = 1
ok(G.Tick(clock) and sent[1] == "gr^A=x", "a gear message goes when nothing holds it")
ok(not G.Tick(clock + 5), "not within " .. G.GAP .. " s of the last one")
clock = clock + G.GAP
ok(G.Tick(clock), "after " .. G.GAP .. " s: the next")
clock = clock + G.GAP G.Tick(clock)
clock = clock + G.GAP - 1 G.sentAt = { clock - 45, clock - 30, clock - 15, clock - 15 }
ok(not G.Tick(clock + 1), "at most " .. G.PERMIN .. " a minute")
G.sentAt = {}
clock = clock + 100
G.settleUntil = clock + 30
ok(not G.Tick(clock), "held in the first " .. G.SETTLE .. " s after login / a loading screen")
G.settleUntil = 0
_G.UnitAffectingCombat = function() return true end
ok(not G.Tick(clock), "held in combat")
_G.UnitAffectingCombat = function() return false end
OS.IsAfk = function() return true end
ok(not G.Tick(clock), "held while AFK")
OS.IsAfk = function() return false end
OS.userChatAt = clock - 12
ok(not G.Tick(clock), "held within " .. G.TALKHOLD .. " s of you saying anything (more than the governor's 10)")
OS.userChatAt = -100
OS.UserBusy = function() return true end
ok(not G.Tick(clock), "held while a chat box is open")
OS.UserBusy = function() return false end
OS.qn = 3
ok(not G.Tick(clock), "held while the governor has its own messages waiting")
OS.qn = 0
ok(G.Tick(clock), "and goes once nothing holds it")
clock = clock + G.GAP
ok(not G.System("You are in a dungeon.") and not G.stopped, "an ordinary system line changes nothing")
ok(G.System("You are sending messages too quickly.") and G.stopped and table.getn(G.q) == 0, "a throttle line: gear stops for the session, its queue dropped")
ok(not G.Tick(clock + 999), "and nothing more goes")
G.stopped = false
G.PER = G.PER_SAVE

-- the group scan: range, combat, one at a time, never with your Inspect window open
local inspected = {}
_G.NotifyInspect = function(u) table.insert(inspected, u) end
_G.CheckInteractDistance = function(u) return units[u] and units[u].near end
G.DB().rows, G.DB().claims, G.pending, G.tried = {}, {}, nil, {}
units = { raid1 = { name = "Far", gear = Gear(1, 0), near = false }, raid2 = { name = "Near", gear = Gear(1, 0), near = true } }
_G.GetNumRaidMembers = function() return 2 end
G.inspectAt = -100
_G.InspectFrame = { IsShown = function() return true end, unit = "target" }
G.ScanGroup(clock)
ok(table.getn(inspected) == 0, "never inspects while your own Inspect window is open")
_G.InspectFrame = { IsShown = function() return false end }
_G.UnitAffectingCombat = function() return true end
G.ScanGroup(clock)
ok(table.getn(inspected) == 0, "never in combat")
_G.UnitAffectingCombat = function() return false end
G.ScanGroup(clock)
ok(inspected[1] == "raid2" and G.pending and G.pending.name == "Near", "only someone in inspect range (raid2), one at a time")
G.ScanGroup(clock + 1)
ok(table.getn(inspected) == 1, "waits for the items before anything else")
G.q = {}
G.ScanGroup(clock + G.INSPECT_WAIT)
ok(table.getn(G.q) == 1 and string.find(G.q[1], "^Near="), "the items are read and queued")
G.ScanGroup(clock + G.INSPECT_WAIT + 1)
ok(table.getn(inspected) == 1, "at least " .. G.INSPECT_GAP .. " s between inspects")
units.raid1.near = true
G.ScanGroup(clock + G.INSPECT_GAP + 1)
ok(inspected[2] == "raid1", "the next member after the gap")
G.pending = nil
G.inspectAt = -100
inspected = {}
G.ScanGroup(clock + 100)
ok(inspected[1] == "raid1", "Near is done for today: only Far is left")

-- piggyback: the Inspect window you opened
G.DB().rows = {}
G.q, G.piggy = {}, nil
units.target = { name = "Stranger", gear = Gear(500, 0) }
_G.InspectFrame = { IsShown = function() return true end, unit = "target" }
G.Piggyback(clock)
ok(table.getn(G.q) == 0, "piggyback: waits for the items to load")
G.Piggyback(clock + G.INSPECT_WAIT)
ok(table.getn(G.q) == 1 and string.find(G.q[1], "^Stranger="), "piggyback: the player you inspected is noted")
G.Piggyback(clock + G.INSPECT_WAIT + 5)
ok(table.getn(G.q) == 1, "piggyback: once per window")

-- the switch
G.SetOn(false)
ok(not G.On() and table.getn(G.q) == 0 and not G.Note("target", "Stranger"), "switched off: nothing noted, the queue dropped")
G.SetOn(true)

-- put everything back
OS.EmitBot, OS.Master, OS.Enabled, OS.UserBusy, OS.IsAfk, OS.Send = realEmit, realMaster, realEnabled, realBusy, realAfk, realSend
OS.qn, OS.q = 0, {}
G.q, G.pending, G.piggy, G.stopped = {}, nil, nil, false
pfUI_cache.octogear = { on2 = true }
for k, v in pairs(keep) do _G[k] = v end
