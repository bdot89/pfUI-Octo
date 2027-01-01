-- Rare spawn tracker, Phase 1 core (1 Jan 2027): reads a fake pfQuest DB, detects a rare by name off fake nameplates,
-- tracks kills + respawn timers, and alerts once per window. Standalone (its own tiny host), run by tests\run.ps1.
local fails, checks = 0, 0
local function ok(cond, what) checks = checks + 1 if not cond then fails = fails + 1 print("FAIL " .. what) end end
local function near(a, b) return a and math.abs(a - b) < 0.001 end

local NOW = 100
-- a fake pfQuest DB: three rares (one custom high-id), coords with respawn seconds
pfDB = {
  meta = { rares = { [1552] = true, [62188] = true, [8210] = true } },
  units = {
    enUS = { [1552] = "Scale Belly", [62188] = "Friar Montero", [8210] = "Razortalon" },
    data = {
      [1552]  = { coords = { { 10, 20, 40, 3600 } }, rnk = 4 },
      [62188] = { coords = { { 30, 40, 38, 7200 }, { 31, 41, 38, 9000 } }, rnk = 2 },
      [8210]  = { coords = { { 50, 60, 14, 1800 } }, rnk = 4 },
    },
  },
}
GetTime = function() return NOW end
CreateFrame = function() return { RegisterEvent = function() end, SetScript = function() end } end
SlashCmdList = {}
pfUI = { api = {} }
pfUI_config = { rares = { enable = "1" } }
function pfUI:RegisterModule(name, kind, fn) fn() end
dofile("modules/rares.lua")
local R = pfUI.rares
ok(R ~= nil, "module loaded")

-- swap effects for recorders
local sounds, marks, lastflash = 0, 0, nil
R.now = function() return NOW end
R.Flash = function(t) lastflash = t end
R.Sound = function() sounds = sounds + 1 end
R.Mark = function() marks = marks + 1 end
local function resetStore() if _G.pfUI_cache then _G.pfUI_cache.rares = {} end R.lastalert = {} end

-- the list builds from pfQuest: name <-> id, BOTH directions
R.Build()
ok(R.byId[1552] == "Scale Belly" and R.byName["scale belly"] == 1552, "name<->id built from pfDB")
ok(R.byId[62188] == "Friar Montero", "custom high-id rare is in the list")
-- LIGHT: we hold only the NAME, never the coords table
ok(type(R.byId[1552]) == "string", "only the name is kept per rare (no coords held - memory-light)")

-- shortest real respawn among a rare's spawns
ok(R.Respawn(1552) == 3600, "respawn read from coords")
ok(R.Respawn(62188) == 7200, "shortest respawn wins when a rare has several spawns")

-- detection off the nameplates: a rare name fires ONE alert; a random mob is ignored
resetStore()
R.platesrc = function() return { { guid = "0xA1", name = "Scale Belly" }, { guid = "0xB2", name = "Ragged Timber Wolf" } } end
NOW = 100 ; R.Scan()
ok(R.Store()[1552] and R.Store()[1552].seen == 100, "a rare on a nameplate is sighted")
ok(R.Store()[string.lower("Ragged Timber Wolf")] == nil and sounds == 1, "a non-rare plate is ignored; one alert fired")
-- a second look inside the alert window does NOT re-alert
NOW = 120 ; R.Scan()
ok(sounds == 1, "no repeat alert within the window")
-- past the window it alerts again
NOW = 200 ; R.Scan()
ok(sounds == 2, "it alerts again once the window passes")

-- kills, from the combat log
resetStore()
NOW = 300
ok(R.OnDeath("Scale Belly dies.") == 1552, "a rare death is caught")
ok(R.Store()[1552].killed == 300, "kill time stored")
ok(R.OnDeath("You have slain Friar Montero!") == 62188, "'You have slain' form is caught")
ok(R.OnDeath("Ragged Timber Wolf dies.") == nil, "a non-rare death is not tracked")

-- respawn countdown
ok(near(R.DueIn(1552, 300), 3600), "due-in = kill + respawn - now")
ok(near(R.DueIn(1552, 4000), -100), "overdue shows negative")
ok(R.DueIn(8210, 300) == nil, "no kill time = no countdown")
ok(string.find(R.Line(1552, 300), "due in") ~= nil, "Line shows a due time: " .. R.Line(1552, 300))
ok(string.find(R.Line(1552, 4000), "DUE NOW") ~= nil, "Line shows DUE NOW when overdue")

-- find a rare by name (drives /rares show)
ok(R.Find("scale") == 1552, "partial name find")
ok(R.Find("friar montero") == 62188, "exact name find")
ok(R.Find("no such creature") == nil, "no match returns nil")

-- soonest-due picker (the arrow target when farming); both rares killed at 300, Scale Belly respawns first
ok(R.ShowDue() == 1552, "ShowDue picks the soonest-due tracked rare")

-- map + arrow no-op safely when pfQuest is absent (it is, in this host)
ok(R.Pin(1552) == false, "Pin no-ops without pfQuest")
ok(R.Pin(nil) == false, "Pin guards a nil id")
R.Unpin() ; ok(R.pinned == nil, "Unpin clears the pinned id")

-- on/off
R.Toggle("off") ; ok(R.On() == false, "toggle off")
R.Toggle("on")  ; ok(R.On() == true, "toggle on")

-- every option drives behaviour -------------------------------------------------
-- sound switch off: alert still flashes, but no sound
resetStore() ; sounds = 0
pfUI_config.rares.sound = "0"
R.platesrc = function() return { { guid = "0xC3", name = "Scale Belly" } } end
NOW = 500 ; R.Scan()
ok(sounds == 0 and R.Store()[1552] ~= nil, "sound switch off: sighted, no sound")
pfUI_config.rares.sound = "1"

-- 'only rares' drops a rare-elite (Friar Montero is pfQuest rank 2)
resetStore()
pfUI_config.rares.elites = "0"
R.platesrc = function() return { { guid = "0xD4", name = "Friar Montero" } } end
NOW = 600 ; R.Scan()
ok(R.Store()[62188] == nil, "'only rares' drops the rare-elite")
pfUI_config.rares.elites = "1"

-- 'only this zone' keeps the rare whose spawn is in your zone, drops the rest
resetStore()
pfUI_config.rares.zoneonly = "1"
R.CurZone = function() return 14 end  -- Razortalon's zone; Scale Belly is zone 40
R.platesrc = function() return { { guid = "0xE5", name = "Razortalon" }, { guid = "0xF6", name = "Scale Belly" } } end
NOW = 700 ; R.Scan()
ok(R.Store()[8210] ~= nil and R.Store()[1552] == nil, "'only this zone' keeps the zone rare only")
pfUI_config.rares.zoneonly = "0"
R.CurZone = function() return nil end

-- kill-tracking switch off
resetStore()
pfUI_config.rares.killtrack = "0"
ok(R.OnDeath("Scale Belly dies.") == nil and R.Store()[1552] == nil, "kill-track off: nothing tracked")
pfUI_config.rares.killtrack = "1"

-- auto-pin on sight runs cleanly (pfQuest absent, so Pin no-ops)
resetStore()
pfUI_config.rares.autopin = "1"
R.platesrc = function() return { { guid = "0x07", name = "Scale Belly" } } end
NOW = 800 ; R.Scan()
ok(R.Store()[1552] ~= nil, "auto-pin path runs without error")
pfUI_config.rares.autopin = "0"

-- realm-wide live timers (Phase 2, over the bots) ---------------------------------
-- a fake OctoShare: Data sharing on, a realm bot present; capture what we emit
local emits, botemits = {}, {}
pfUI.octoshare = {
  Enabled  = function() return true end,
  RealmBot = function() return "RealmBot" end,
  Emit     = function(sub, body) table.insert(emits, sub .. "^" .. body) end,
  EmitBot  = function(topic, body) table.insert(botemits, topic .. "^" .. body) end,
  TW       = "TW_CHAT_MSG_WHISPER",
}
pfUI_config.rares.share = "1"
R.CurZone = function() return 40 end

-- a sighting and a kill are shared as pfOS "rs" feeds
resetStore() ; R.lastreport = {} ; R.realm = {}
NOW = 1000 ; R.Report(1552, "s")
ok(emits[1] and string.find(emits[1], "^rs^40^1552^"), "a sighting is shared as an rs feed: " .. tostring(emits[1]))
R.Report(1552, "s")
ok(table.getn(emits) == 1, "the same report is throttled, not spammed")
R.Report(1552, "k")
ok(emits[2] and string.find(emits[2], "rs^40^1552^%d+^%d+^k$"), "a kill is shared too: " .. tostring(emits[2]))
-- sharing off: nothing leaves the client
R.lastreport = {} ; pfUI_config.rares.share = "0"
local n0 = table.getn(emits) ; R.Report(8210, "s")
ok(table.getn(emits) == n0, "sharing off: nothing is shared")
pfUI_config.rares.share = "1"

-- asking the realm bot for a zone's timers, once per zone per minute
botemits = {} ; R.askedZone, R.askedAt = nil, nil
NOW = 2000 ; R.AskRealm(40)
ok(botemits[1] == "rare^get^40", "we ask the realm bot for the zone's timers")
R.AskRealm(40) ; ok(table.getn(botemits) == 1, "the ask is throttled per zone")

-- the bot's reply fills the realm timers; a reply from anyone else is ignored
R.realm = {}
R.Receive("~LK~rare^40^1552:600:600", "RealmBot")
ok(R.realm[1552] and R.realm[1552].k == 600, "a reply from the realm bot fills the realm timer")
R.Receive("~LK~rare^40^1552:0:0", "Impostor")
ok(R.realm[1552].k == 600, "a reply from anyone but the realm bot is ignored")
-- Scale Belly respawns in 3600s, killed 600s ago when the bot replied -> ~3000s left
ok(near(R.RealmDueIn(1552, 2000), 3000), "realm due-in counts forward from the shared kill time")
ok(string.find(R.Line(1552, 2000), "realm: due in") ~= nil, "the list shows the realm due-time: " .. R.Line(1552, 2000))
pfUI.octoshare = nil

print(string.format("rares: %d checks, %d failed", checks, fails))
os.exit(fails == 0 and 0 or 1)
