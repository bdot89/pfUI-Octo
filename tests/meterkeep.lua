-- (20 Dec 2026, Lobo: "I came out of MC and had a whole lot of data and i logged off for a bit, and lost it") the
-- meters' fights come back after a relog: saved at PLAYER_LOGOUT, written out and read in as the client does it
local ok = octo_ok
local M = pfUI.meters
local C = pfUI_config.meters
local keep = { o = M.overall, h = M.history, c = M.current, l = M.lastFight, r = M.restored, z = M.lastInstance, now = Mock.now,
               k = C.keeplog, n = C.history, max = M.KEEPMAX, test = M.testOn }
M.testOn = nil

-- (21 Dec 2026, JCriterio's crash) memory guard: none brought back when the game is short of memory, none saved when full
do
  local gi = rawget(_G, "gcinfo")
  rawset(_G, "pfUI_meterDB", { v = 1, at = 1, fights = {} })
  _G.gcinfo = function() return M.MEM_LOAD + 1 end
  M.LoadLog()
  ok(not M.restored and rawget(_G, "pfUI_meterDB") == nil, "short of memory at login: saved fights left out")
  _G.gcinfo = function() return M.MEM_SAVE + 1 end
  M.SaveLog()
  ok(rawget(_G, "pfUI_meterDB") == nil, "short of memory at logout: nothing saved")
  -- (24 Dec 2026, Lobo) leftovers that a clean-up takes away are not "short of memory"
  local cg, kb, cleans = collectgarbage, M.MEM_LOAD + 1, 0
  _G.gcinfo = function() return kb end
  _G.collectgarbage = function() cleans = cleans + 1 kb = 1000 end
  rawset(_G, "pfUI_meterDB", { v = 1, at = 1, fights = {} })
  M.restored = nil
  M.LoadLog()
  ok(M.restored and cleans == 1, "only leftovers over the limit at login: cleaned up, the fights come back")
  M.restored, kb = nil, 1000
  ok(not M.TooFull(M.MEM_LOAD) and cleans == 1, "under the limit: no clean-up")
  kb = M.MEM_SAVE + 1
  ok(not M.TooFull(M.MEM_SAVE) and cleans == 2, "and the same when saving at logout")
  _G.collectgarbage = cg
  _G.gcinfo = function() return 1000 end -- (the test host itself uses more than a game would)
  MEMKEEP_GI = gi
  M.waiting = { v = 1, at = 1, fights = {} }
  local w = M.waiting
  M.SaveLog()
  ok(rawget(_G, "pfUI_meterDB") == w and M.waiting == nil, "logging out before they came back: kept as they were")
  rawset(_G, "pfUI_meterDB", nil)
  ok(M.KEEPMAX <= 50000 and M.LOAD_DELAY > 0, "half as many values kept, brought back after login")
end

-- the client's way: the table as Lua text, loaded again
local function Write(v)
  if type(v) == "table" then
    local out = { "{" }
    for k, x in pairs(v) do table.insert(out, "[" .. (type(k) == "string" and string.format("%q", k) or tostring(k)) .. "]=" .. Write(x) .. ",") end
    table.insert(out, "}")
    return table.concat(out, "\n")
  elseif type(v) == "string" then return string.format("%q", v) end
  return tostring(v)
end
local function Relog(now)
  M.SaveLog()
  local db = rawget(_G, "pfUI_meterDB")
  local f = db and loadstring("return " .. Write(db))
  rawset(_G, "pfUI_meterDB", f and f() or nil)
  M.overall, M.history, M.current, M.lastFight, M.restored, M.lastInstance = { name = "Overall", start = now, last = now, actors = {}, enemies = {}, foes = {}, byspell = {} }, {}, nil, nil, nil, nil
  Mock.now = now
  M.LoadLog()
  return db
end
local function Fight(name, at, boss)
  local a = M.Actor({ actors = {} }, "Lobo", { class = "WARRIOR" })
  a.damage, a.lastact = 5000, at + 59
  a.deathlogs = { { t = at + 50, killer = name, log = { { t = at + 48, kind = "dmg", amount = 900 } } } }
  local line = {}
  for i = 1, 400 do line[i] = { t = i, d = { Lobo = i * 10 }, h = {}, th = { Lobo = i * 12 }, tk = "Lobo" } end
  return { name = name, boss = boss, trash = not boss, start = at, last = at + 60, actors = { Lobo = a },
           enemies = { [name] = 5000 }, foes = {}, byspell = {}, timeline = line, hasthreat = true }
end

C.keeplog, C.history = "1", "10"
Mock.now = 9000
M.overall = Fight("Overall", 1000)
M.overall.timeline, M.overall.dur = nil, 120
M.history = { Fight("Ragnaros", 5000, "Ragnaros"), Fight("Lava Pack", 4000) }
M.current, M.lastFight, M.lastInstance = nil, M.history[1], "Molten Core"
M.history[1].actors.Lobo.heal = 1 / 0
local db = Relog(100)
ok(db and table.getn(M.history) == 2 and M.history[1].name == "Ragnaros" and M.history[1].actors.Lobo.damage == 5000
  and M.overall.actors.Lobo.damage == 5000 and M.Duration(M.overall) == 120, "relog: Overall and both fights are back")
ok(M.Segment("current") == M.history[1] and M.restored, "Current shows the last fight from before")
local s = M.history[1]
ok(table.getn(s.timeline) <= M.KEEPLINE and table.getn(s.timeline) >= 75 and s.timeline[1].th.Lobo == 12 and s.hasthreat,
  "its threat chart too, at most " .. M.KEEPLINE .. " samples (" .. table.getn(s.timeline) .. ")")
local d = s.actors.Lobo.deathlogs[1]
ok(d.t - s.start == 50 and d.log[1].t - s.start == 48 and M.Duration(s) == 60 and s.last < Mock.now,
  "the clocks still read right though the PC's time started again")
ok(s.actors.Lobo.lastact == nil and s.actors.Lobo.heal == 0, "no activity gap over the relog; a broken number is saved as 0")
ok(M.lastInstance == "Molten Core" and rawget(_G, "pfUI_meterDB") == nil, "the same raid does not ask to reset again; nothing held twice")

-- out in the middle of a fight
local run = Fight("Fight", 50)
run.enemies, run.timeline = { Onyxia = 10 }, nil
table.insert(M.history, 1, run)
M.current = run
Relog(200)
ok(M.current == nil and M.history[1].name == "Onyxia" and M.Duration(M.overall) == 180, "logging out in a fight: it is kept, named, and counted once")

-- too much: the chart goes first, then the oldest fights
M.history = { Fight("New", 10), Fight("Old", 5) }
M.history[2].enemies = {}
for i = 1, 400 do M.history[2].enemies["mob" .. i] = i end
M.KEEPMAX = 350
Relog(300)
ok(table.getn(M.history) == 1 and M.history[1].name == "New" and M.history[1].timeline == nil and M.overall.actors.Lobo,
  "over the limit: the newest fight without its chart, the old one left out, Overall kept")
M.KEEPMAX = keep.max

-- off, a bad file, reset
C.keeplog = "0"
ok(Relog(400) == nil and table.getn(M.history) == 0 and not M.restored, "switched off: nothing saved")
C.keeplog = "1"
rawset(_G, "pfUI_meterDB", { v = 1, at = 1, fights = { { name = "x" }, 5 }, overall = { start = "no" } })
M.LoadLog()
ok(table.getn(M.history) == 0 and type(M.overall.actors) == "table", "a damaged file: ignored, no error")
M.restored = true
M.Reset()
M.SaveLog()
ok(not M.restored and rawget(_G, "pfUI_meterDB") == nil, "reset: gone for good")
-- the .toc saves it
local h = io.open("pfUI.toc", "rb")
local toc = h:read("*a")
h:close()
ok(string.find(toc, "SavedVariablesPerCharacter:[^\n]*pfUI_meterDB"), "pfUI.toc saves it per character")

M.overall, M.history, M.current, M.lastFight, M.restored, M.lastInstance = keep.o, keep.h, keep.c, keep.l, keep.r, keep.z
Mock.now, C.keeplog, C.history, M.testOn = keep.now, keep.k, keep.n, keep.test
_G.gcinfo = MEMKEEP_GI
MEMKEEP_GI = nil
