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

-- Reset really clears
buffs("Axe Proc"); PW.Scan(2); PW.Reset()
ok(not next(PW.procs) and table.getn(PW.order) == 0 and PW.attack == 0, "Reset clears everything")

print(string.format("procwatch: %d checks, %d failed", checks, fails))
os.exit(fails == 0 and 0 or 1)
