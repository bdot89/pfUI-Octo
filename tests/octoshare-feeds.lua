-- pfUI Octo: OctoShare phase-2 producers (modules/octoshare-feeds.lua, 27 Nov 2026), run by tests\run.lua.
local ok = octo_ok
local OS = pfUI.octoshare
local F = OS and OS.feeds
ok(F and F.CheckQueues and F.CheckResult and F.Ping, "OctoShare feeds loaded (pfUI.octoshare.feeds)")
if not F then return end

pfUI_config.octoshare = pfUI_config.octoshare or {}
local S = pfUI_config.octoshare
local keep = {}
for _, k in ipairs({ "GetBattlefieldStatus", "GetBattlefieldTimeWaited", "GetBattlefieldWinner", "GetRealZoneText",
  "UnitFactionGroup", "GetTime" }) do keep[k] = rawget(_G, k) end
local emitted = {}
local realEmit = OS.Emit
OS.Emit = function(kind, payload) table.insert(emitted, kind .. "^" .. (payload or "")) end
_G.UnitFactionGroup = function() return "Alliance" end
_G.GetRealZoneText = function() return "Alterac Valley" end

-- off: the producers stay silent even if called
S.enable = "0"
emitted = {}
-- OS.Emit is stubbed so it records regardless, but the producers gate on nothing themselves; the real OS.Emit gates on
-- enable. Restore the real one briefly to prove the gate, then re-stub.
OS.Emit = realEmit
OS.q, OS.qn = {}, 0
F.status = {}
_G.GetBattlefieldStatus = function(i) if i == 1 then return "confirm", "Alterac Valley" end return "none" end
_G.GetBattlefieldTimeWaited = function(i) return 92000 end
F.CheckQueues()
ok(OS.qn == 0, "new feeds off: a queue pop sends nothing")
OS.Emit = function(kind, payload) table.insert(emitted, kind .. "^" .. (payload or "")) end
S.enable = "1"

-- BG queue pop: emitted once, on the change into "confirm". (28 Nov 2026) This client reports 0 waited once the queue
-- pops, so the wait is taken from what it said WHILE queued (brought up to the pop), else from our own clock.
local qclock = 5000
local realGetTime = rawget(_G, "GetTime")
_G.GetTime = function() return qclock end
emitted = {}
F.status, F.queuedAt, F.waited, F.waitedAt = {}, {}, {}, {}
local qstate, qwaited = "queued", 90000
_G.GetBattlefieldStatus = function(i) if i == 1 then return qstate, "Alterac Valley" end return "none" end
_G.GetBattlefieldTimeWaited = function(i) return qwaited end
F.CheckQueues()                                          -- queued: the game says 90 s so far
qclock, qstate, qwaited = qclock + 2, "confirm", 0       -- 2 s later it pops; the game now says 0
F.CheckQueues()
F.CheckQueues()
ok(table.getn(emitted) == 1 and emitted[1] == "bgq^Alterac Valley^Alliance^92", "a queue pop emits the wait once, from while queued (" .. tostring(emitted[1]) .. ")")
emitted = {}
F.status, F.queuedAt, F.waited, F.waitedAt = {}, {}, {}, {}
qstate, qwaited = "queued", 0                            -- a client that never reports the wait at all
F.CheckQueues()
qclock, qstate = qclock + 300, "confirm"
F.CheckQueues()
ok(emitted[1] == "bgq^Alterac Valley^Alliance^300", "without the game's figure our own clock times the queue (" .. tostring(emitted[1]) .. ")")
_G.GetTime = realGetTime
_G.GetBattlefieldStatus = function(i) if i == 1 then return "confirm", "Alterac Valley" end return "none" end
-- results while inside a battleground: found by the poll, not only the scoreboard event
_G.GetBattlefieldStatus = function(i) if i == 1 then return "active", "Alterac Valley" end return "none" end
ok(F.InBattleground(), "inside a battleground is seen (status active)")
_G.GetBattlefieldStatus = function(i) if i == 1 then return "confirm", "Alterac Valley" end return "none" end
ok(not F.InBattleground(), "a pending queue pop is not inside")

-- BG result: Alliance winner (1) + Alliance player = a win, once per match
emitted = {}
F.reported = nil
_G.GetBattlefieldWinner = function() return 1 end
F.CheckResult()
F.CheckResult()
ok(table.getn(emitted) == 1 and emitted[1] == "bgr^Alterac Valley^Alliance^1", "a win is reported once (" .. tostring(emitted[1]) .. ")")
emitted = {}
_G.GetBattlefieldWinner = function() return 0 end   -- Horde won
F.reported = nil
F.CheckResult()
ok(emitted[1] == "bgr^Alterac Valley^Alliance^0", "a loss is reported (" .. tostring(emitted[1]) .. ")")

-- population ping
emitted = {}
F.Ping()
ok(emitted[1] == "pop^Alterac Valley^Alliance", "a population ping has the zone and faction (" .. tostring(emitted[1]) .. ")")

OS.Emit = realEmit

-- (29 Nov 2026, 1.2.97) the nameplate / target / party scan is gone: the bots' /who covers everyone
for _, k in ipairs({ "SUPERWOW_VERSION", "GetNampowerVersion", "C_UnitAuras" }) do keep[k] = rawget(_G, k) end
ok(F.Sight == nil and F.ScanPlates == nil and F.FlushSightings == nil and F.sg == nil,
  "no player scanning is left in the feeds")
local clock = 1000
_G.GetTime = function() return clock end
local sent = {}
local realBot = OS.EmitBot
OS.EmitBot = function(kind, payload) table.insert(sent, kind .. "^" .. payload) end

-- emp's ping: only the realm's own bot, only on the guild channel, at most once a minute
local realRealm = OS.RealmBot
OS.RealmBot = function() return "Errorgchat" end
F.hbAt, F.pingDue = 0, nil
F.Pinged("pfOS", "ping^1", "GUILD", "Someone")
ok(F.pingDue == nil, "a ping from anyone but the realm bot is ignored")
F.Pinged("pfOS", "ping^1", "WHISPER", "Errorgchat")
ok(F.pingDue == nil, "a ping outside the guild channel is ignored")
F.Pinged("pfOS", "ping^1", "GUILD", "Errorgchat")
ok(F.pingDue and F.pingDue >= clock + 2 and F.pingDue <= clock + 20, "the realm bot's ping is answered after 2-20 s")
F.pingDue, F.hbAt = nil, clock - 30
F.Pinged("pfOS", "ping^2", "GUILD", "Errorgchat")
ok(F.pingDue == nil, "no answer within a minute of the last heartbeat")
OS.RealmBot = realRealm

-- the DLL letters in the heartbeat
_G.SUPERWOW_VERSION, _G.GetNampowerVersion, _G.C_UnitAuras = "1.5", function() end, nil
local d = F.Dlls()
ok(string.find(d, "S", 1, true) and string.find(d, "N", 1, true) and not string.find(d, "C", 1, true), "DLL letters (" .. d .. ")")
sent = {}
F.Heartbeat("Orgrimmar")
ok(sent[1] and string.find(sent[1], "^hb%^Orgrimmar%^") and string.find(sent[1], "%^S", 1) ~= nil, "the heartbeat ends with the DLL letters (" .. tostring(sent[1]) .. ")")

-- (29 Nov 2026) your own gear for the Armory: 19 slots, split into parts that fit, only when it changed
local realLink, realTime = rawget(_G, "GetInventoryItemLink"), rawget(_G, "time")
local worn = {}
for s = 1, 19 do if s ~= 4 then worn[s] = "|cffa335ee|Hitem:" .. (20000 + s) .. ":" .. (s == 5 and 1891 or 0) .. ":" .. (s == 11 and -12 or 0) .. ":0|h[X]|h|r" end end
_G.GetInventoryItemLink = function(u, s) return u == "player" and worn[s] or nil end
_G.time = function() return 1795900000 end
local list = F.GearText()
ok(table.getn(list) == 18 and list[1] == "1:20001:0:0" and list[5] == "6:20006:0:0", "gear: one entry per worn slot, the empty shirt left out")
local chest
for _, e in ipairs(list) do if string.sub(e, 1, 2) == "5:" then chest = e end end
ok(chest == "5:20005:1891:0", "gear: the enchant is kept (" .. tostring(chest) .. ")")
sent, F.gearSent = {}, nil
F.SendGear()
local fits = true
for _, l in ipairs(sent) do if string.len(l) > 190 then fits = false end end
ok(table.getn(sent) == 2 and string.find(sent[1], "^gear%^1795900000%^1%^2%^1:20001:0:0,") and string.find(sent[2], "^gear%^1795900000%^2%^2%^") and fits,
  "gear: a full set goes as 2 parts that fit the bot's whisper (" .. table.getn(sent) .. ")")
ok(string.find(table.concat(sent, ","), "11:20011:0:-12", 1, true) ~= nil, "gear: a random suffix (negative) is kept")
sent = {}
F.SendGear()
ok(table.getn(sent) == 0, "gear: the same set is not sent again")
worn[1] = "|cff1eff00|Hitem:999:0:0:0|h[New hat]|h|r"
F.SendGear()
ok(table.getn(sent) == 2 and string.find(sent[1], "1:999:0:0", 1, true), "gear: a changed set is sent")
F.gearDue = nil
F.GearChanged("target")
ok(F.gearDue == nil, "gear: someone else's inventory change is ignored")
F.GearChanged("player")
ok(F.gearDue == clock + F.GEAR_WAIT, "gear: your own change sends after " .. F.GEAR_WAIT .. " s")
F.gearDue = nil
_G.GetInventoryItemLink, _G.time = realLink, realTime
OS.EmitBot = realBot

S.enable = "1"
OS.q, OS.qn = {}, 0
for k, v in pairs(keep) do _G[k] = v end
