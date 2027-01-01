-- Proc check (1 Jan 2027): the internal-cooldown maths on fake buffs. Standalone, run by tests\run.ps1 after run.lua.
-- Proves: a buff still up is not counted twice, a fresh proc is, the shortest gap (~ICD) is kept, PPM from attack time,
-- the list ranks by fires, and nothing grows per proc (no list of every fire) so an hour afk costs the same as a minute.
local fails, checks = 0, 0
local function ok(cond, what) checks = checks + 1 if not cond then fails = fails + 1 print("FAIL " .. what) end end
local function near(a, b) return a and math.abs(a - b) < 0.001 end

local NOW = 0
GetTime = function() return NOW end
UpsiUI_Skip = nil
CreateFrame = function() return { SetScript = function() end } end
SlashCmdList = {}
pfUI = { api = {} }
function pfUI:RegisterModule(name, kind, fn) fn() end
dofile("modules/procwatch.lua")
local PW = pfUI.procwatch
ok(PW ~= nil, "module loaded")

-- a fake set of your current buffs; PW.Scan reads this instead of the game
local cur = { n = 0 }
local function buffs(...) local a = { ... } cur.n = table.getn(a) for i = 1, cur.n do cur[i] = cur[i] or {} cur[i].name = a[i] cur[i].icon = "i" end return cur end
PW.buffsrc = function() return cur end

-- a buff that stays up is ONE proc, not one per look
PW.Reset()
buffs("Axe Proc"); PW.Scan(100); PW.Scan(100.2); PW.Scan(100.4)
ok(PW.procs["Axe Proc"] and PW.procs["Axe Proc"].n == 1, "a held buff counts once, not every scan")

-- it drops, then procs again: a second fire, and the gap is kept
buffs(); PW.Scan(101)
buffs("Axe Proc"); PW.Scan(108)
ok(PW.procs["Axe Proc"].n == 2, "a fresh proc counts again")
ok(near(PW.procs["Axe Proc"].gap, 8), "shortest gap is 8s so far")
-- a closer pair shortens the estimate
buffs(); PW.Scan(109); buffs("Axe Proc"); PW.Scan(114)
ok(near(PW.procs["Axe Proc"].gap, 6), "shortest gap drops to 6s (~ the internal cooldown)")

-- a gap under the swing floor is the same hit twice, not the cooldown: ignored
PW.Reset()
PW.Fire("x", "x", nil, "buff", 200)
PW.Fire("x", "x", nil, "buff", 200.05)
ok(PW.procs["x"].n == 2 and PW.procs["x"].gap == nil, "a sub-0.1s gap is not taken as the cooldown")
PW.Fire("x", "x", nil, "buff", 203)
ok(near(PW.procs["x"].gap, 2.95), "the real gap after it is kept")

-- procs per minute from the seconds spent attacking
PW.Reset()
for i = 1, 4 do PW.Fire("p", "p", nil, "buff", 300 + i) end
PW.attack = 120
local s = PW.Stat("p")
ok(s.n == 4 and near(s.ppm, 2), "PPM = fires / attack-minutes (4 in 2 min = 2.0)")

-- the plain-words read (fixed lines; the number is in the row's cooldown column)
ok(string.find(PW.Says("p"), "shortest gap"), "Says points at the cooldown once there are enough: " .. PW.Says("p"))
PW.Reset(); PW.Fire("q", "q", nil, "buff", 1); ok(string.find(PW.Says("q"), "need"), "Says asks for more when too few")

-- ranks by fires
PW.Reset()
PW.Fire("rare", "rare", nil, "buff", 1)
for i = 1, 5 do PW.Fire("often", "often", nil, "buff", i) end
local r = PW.Ranked()
ok(r[1] == "often" and r[2] == "rare", "the list puts the most-fired proc first")

-- LIGHT: 1000 fires on one proc grow nothing (no list of every fire)
PW.Reset()
for i = 1, 1000 do PW.Fire("m", "m", nil, "buff", 1000 + i * 0.5) end
ok(PW.procs["m"].n == 1000, "all 1000 counted")
ok(PW.procs["m"][1] == nil and PW.procs["m"][2] == nil, "no per-fire list is kept (flat memory)")
ok(table.getn(PW.order) == 1, "one proc tracked, not a thousand rows")

-- common food/drink buffs are left out of the list
PW.Reset()
buffs("Well Fed", "Food"); PW.Scan(1)
ok(PW.procs["Well Fed"] == nil and PW.procs["Food"] == nil, "food and drink are not counted as procs")

-- HIT PROCS: a damage proc (no buff) read from the combat log. PW.HitProc counts a spell that is NOT in your book.
PW.Reset()
PW.book, PW.bookSize = { ["Mortal Strike"] = true }, 1
PW.HitProc("Mortal Strike", nil, 400)          -- one of your own abilities: never a proc
ok(PW.procs["hit:Mortal Strike"] == nil, "your own ability is not counted as a hit proc")
PW.HitProc("Decapitate", "i", 401)
PW.HitProc("Decapitate", "i", 405)
ok(PW.procs["hit:Decapitate"] and PW.procs["hit:Decapitate"].n == 2, "a foreign spell is counted as a hit proc")
ok(near(PW.procs["hit:Decapitate"].gap, 4), "the shortest gap between hit procs is kept (~ the internal cooldown)")
ok(PW.procs["hit:Decapitate"].kind == "hit", "a hit proc is marked as a hit")
ok(PW.HITIGNORE["Auto Shot"] and PW.HITIGNORE["Throw"], "white / ranged / thrown attacks are ignored")

-- the book is not read yet: an unknown spell does not count, so your abilities don't all look like procs
PW.Reset()
PW.book, PW.bookSize = {}, 0
PW.HitProc("Some Strike", "i", 500)
ok(PW.procs["hit:Some Strike"] == nil, "with no spellbook read, an unknown hit is not counted")

-- a KNOWN proc (by name) always counts, even before the book is read
PW.Reset()
PW.book, PW.bookSize = {}, 0
PW.HitProc("Decapitate", "i", 500, 200, false)
ok(PW.procs["hit:Decapitate"] and PW.procs["hit:Decapitate"].n == 1, "a known proc (Decapitate) counts even before the book is read")

-- the spell-name resolver: our hardcoded PW.KNOWN list first, then the client's GetSpellInfo
PW.KNOWN[99001] = { "Test Proc", "ti" }
local kn, ki = PW.SpellName(99001)
ok(kn == "Test Proc" and ki == "ti", "PW.KNOWN gives a name + icon with no client help")
GetSpellInfo = function(id) if id == 99002 then return "Clientside Proc", 0, "ci" end end
ok(PW.SpellName(99002) == "Clientside Proc", "PW.SpellName reads the client's GetSpellInfo (the call OctoWoW has)")

-- a buff proc and a hit proc of the same name are kept apart (different keys)
PW.Reset()
PW.book, PW.bookSize = {}, 1          -- book read, this name not in it
PW.Fire("Fatal Wound", "Fatal Wound", nil, "buff", 1)
PW.HitProc("Fatal Wound", nil, 1)
ok(PW.procs["Fatal Wound"] and PW.procs["hit:Fatal Wound"], "a buff proc and a hit proc of one name are tracked apart")
ok(table.getn(PW.order) == 2, "they are two rows, not one")

-- a damage proc carries ALL the numbers: total, average, biggest, smallest, crits, last, and the gaps
PW.Reset()
PW.book, PW.bookSize = {}, 1
PW.HitProc("Decapitate", "i", 10, 300, false)
PW.HitProc("Decapitate", "i", 14, 500, true)    -- a crit, and the biggest
PW.HitProc("Decapitate", "i", 20, 100, false)
local d = PW.procs["hit:Decapitate"]
ok(d.n == 3 and d.hits == 3, "three damage hits counted")
local s2 = PW.Stat("hit:Decapitate")
ok(s2.dmg == 900 and near(s2.avg, 300), "total 900 and average 300 damage")
ok(s2.max == 500 and s2.maxcrit == true, "biggest hit is 500 and it was a crit")
ok(s2.min == 100, "smallest hit is 100")
ok(s2.crits == 1 and near(s2.critrate, 1/3), "one crit of three (33%)")
ok(s2.last == 100 and s2.lastcrit == false, "last hit is 100, not a crit")
ok(near(s2.icd, 4), "shortest gap (~ICD) across the hits is 4s")
ok(near(s2.maxgap, 6) and near(s2.avggap, 5), "longest gap 6s, average gap 5s")

-- Detail: a damage proc shows the damage lines, values are numbers/units only (never a word that needs translating)
PW.Reset()
PW.book, PW.bookSize = {}, 1
PW.HitProc("Decapitate", "i", 1, 250, true)
PW.HitProc("Decapitate", "i", 5, 750, false)
PW.attack = 120
local L = {}
for _, row in ipairs(PW.Detail("hit:Decapitate")) do
  L[row.l] = row.v
  ok(string.find(row.v, "[^%d%%%.%-s/() ]") == nil, "a value is numbers/units only: " .. row.v)
end
ok(L["Total damage"] == "1000", "detail total damage = 1000 (got " .. tostring(L["Total damage"]) .. ")")
ok(L["Average hit"] == "500", "detail average hit = 500")
ok(L["Biggest hit"] == "750", "detail biggest hit = 750")
ok(L["Crit rate"] and string.find(L["Crit rate"], "50%%"), "detail crit rate shows a percent (got " .. tostring(L["Crit rate"]) .. ")")
ok(L["In combat"] == "120s", "detail shows in-combat seconds")

-- Detail: a BUFF proc (no damage we can read) leaves the damage lines out but keeps the basics
PW.Reset()
buffs("Crusader"); PW.Scan(1); buffs(); PW.Scan(2); buffs("Crusader"); PW.Scan(8)
PW.attack = 60
ok(PW.Stat("Crusader").hits == 0, "a buff proc records no damage hits")
local BL = {}
for _, row in ipairs(PW.Detail("Crusader")) do BL[row.l] = row.v end
ok(BL["Fires"] and BL["Procs per minute"] and BL["Longest gap"], "buff proc detail has the basics")
ok(BL["Total damage"] == nil and BL["Crit rate"] == nil, "buff proc detail leaves out the damage lines")
ok(BL["Internal cooldown"] == nil, "internal cooldown is the headline now, not a grid row")

-- Verdict: the one plain line the detail leads with (nil = show the number instead)
PW.Reset(); PW.book, PW.bookSize = {}, 1
PW.HitProc("Q", "i", 1); PW.HitProc("Q", "i", 2)
ok(PW.Verdict("hit:Q") == "Keep attacking - need a few more procs.", "too few procs: verdict asks for more")
PW.HitProc("Q", "i", 14)                                  -- three now, gaps 1s then 12s -> shortest 1s (>=1)
ok(PW.Verdict("hit:Q") == nil, "enough procs with a real gap: verdict is nil so the cooldown number shows")
PW.Reset(); PW.book, PW.bookSize = {}, 1
for i = 1, 4 do PW.Fire("hit:R", "R", "i", "hit", 300 + i * 0.3) end  -- sub-1s gaps
ok(PW.Verdict("hit:R") == "Fires almost every hit - little or no cooldown.", "near-constant procs: verdict says little/no cooldown")

-- a buff you CAST (in your spellbook) is not a proc: Battle Shout etc. stay out of the list
PW.Reset(); PW.book, PW.bookSize = { ["Battle Shout"] = true }, 1
buffs("Battle Shout", "Crusader"); PW.Scan(1)
ok(PW.procs["Battle Shout"] == nil, "a buff you cast (in your spellbook) is not counted as a proc")
ok(PW.procs["Crusader"] ~= nil, "a buff you do not cast still counts")

-- Save + Compare: snapshot the run, then line procs up across setups
PW.setups = {}
PW.Reset(); PW.book, PW.bookSize = {}, 1
for i = 1, 6 do PW.HitProc("Decapitate", "i", 100 + i, 400, false) end
PW.attack = 120
PW.Save("With Ring")
ok(table.getn(PW.setups) == 1 and PW.setups[1].name == "With Ring", "Save stores a named setup")
ok(PW.setups[1].procs["hit:Decapitate"] and PW.setups[1].procs["hit:Decapitate"].n == 6, "the setup keeps the proc summary")
PW.Reset(); PW.book, PW.bookSize = {}, 1
for i = 1, 3 do PW.HitProc("Decapitate", "i", 200 + i, 400, false) end
PW.attack = 120
local cmp = PW.Compare("hit:Decapitate")
ok(cmp[1].now and cmp[1].n == 3, "compare row 1 is the live run")
ok(cmp[2].label == "With Ring" and cmp[2].n == 6, "compare row 2 is the saved setup with its fires")
local unnamed = PW.Save()
ok(string.find(unnamed.name, "Setup"), "Save with no name auto-names it (" .. unnamed.name .. ")")
local keys = PW.AllKeys()
ok(keys[1] == "hit:Decapitate", "AllKeys lists procs from the run and the setups")

-- the selection resets with everything
PW.selected = "hit:Decapitate"
PW.Reset()
ok(PW.selected == nil, "Reset clears the selected proc")

-- Reset really clears
buffs("Axe Proc"); PW.Scan(2); PW.Reset()
ok(not next(PW.procs) and table.getn(PW.order) == 0 and PW.attack == 0, "Reset clears everything")

-- SMOKE: actually build and drive the window (list + compare), to catch a bad layout/method call the
-- logic tests above never reach (Build/Refresh only run when the window is open).
min = min or math.min
max = max or math.max
local function widget() local w = {} setmetatable(w, { __index = function() return function() return w end end }) return w end
CreateFrame = function() return widget() end
UIParent = widget()
GameFontHighlightSmall = widget()
CreateBackdrop = nil CreateBackdropShadow = nil
PW.setups = {}
PW.Reset(); PW.book, PW.bookSize = {}, 1
for i = 1, 5 do PW.HitProc("Decapitate", "i", 100 + i, 300 + i, i == 2) end
PW.attack = 90
local ok1, err1 = pcall(function() PW.Open() end)
ok(ok1, "window builds + opens without error: " .. tostring(err1))
local ok2, err2 = pcall(function() PW.selected = "hit:Decapitate" PW.Refresh() end)
ok(ok2, "list view refreshes without error: " .. tostring(err2))
PW.Save("With Ring")
local ok3, err3 = pcall(function() PW.mode = "compare" PW.Refresh() end)
ok(ok3, "compare view refreshes without error: " .. tostring(err3))
local ok4, err4 = pcall(function() PW.mode = "list" PW.Reset() PW.Refresh() end)
ok(ok4, "refresh with no procs (empty) without error: " .. tostring(err4))

print(string.format("procwatch: %d checks, %d failed", checks, fails))
os.exit(fails == 0 and 0 or 1)
