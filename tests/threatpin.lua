-- The threat window's first row and how little a redraw costs (22 Dec 2026, user: "threat meter needs to be ALOT LESS",
-- "the top person on threat moves about it should be set everyone below should move")
local ok = octo_ok
local M = pfUI.meters
local TH = M and M.threat
if not TH then return end
local C = pfUI_config
local keep = { TH.list, TH.base, TH.at, TH.all, TH.estimated, M.threatOrder, TH.pin, TH.pinNew, C.meters.theads }
local realTime = GetTime
local now = 5000
_G.GetTime = function() return now end
local function List(t)
  local l = {}
  for _, e in ipairs(t) do table.insert(l, { name = e[1], tank = e[4] or false, threat = e[2], perc = e[3], melee = true }) end
  TH.list, TH.base, TH.at, TH.all = l, l, now, nil
end
local function Players(own)
  local out = {}
  for _, r in ipairs(M.Rows("threat", "current", nil, own)) do if not r.pullrow then table.insert(out, r.name) end end
  return table.concat(out, " ")
end
M.threatOrder = {}
C.meters.theads = "1"
TH.pin, TH.pinNew = nil, nil
List({ { "Tank", 1000, 100, true }, { "Mage", 900, 90 }, { "Rogue", 600, 60 } })
local rows = M.Rows("threat", "current")
ok(rows[1].pullrow == "head" and rows[2].name == "Tank" and rows[2].rank == 1, "threat: headings, then the one the mob is on, before every other line")
List({ { "Mage", 1200, 120 }, { "Tank", 1000, 100, true }, { "Rogue", 600, 60 } })
ok(Players() == "Tank Mage Rogue", "threat: more threat than the holder still stands under them")
-- the mob looks at the mage for one spell
List({ { "Mage", 1200, 100, true }, { "Tank", 1000, 83 }, { "Rogue", 600, 50 } })
ok(Players() == "Tank Mage Rogue", "threat: a blink at somebody else does not swap the first row")
now = now + .2
List({ { "Tank", 1000, 100, true }, { "Mage", 1200, 120 }, { "Rogue", 600, 60 } })
ok(Players() == "Tank Mage Rogue" and not TH.pinNew, "threat: back on the tank: nothing moved")
List({ { "Mage", 1200, 100, true }, { "Tank", 1000, 83 }, { "Rogue", 600, 50 } })
Players()
now = now + .6
ok(Players() == "Mage Tank Rogue", "threat: a mob that stays on the mage puts them first after half a second")
-- the holder leaves the list (dead): the new one at once
List({ { "Rogue", 600, 100, true }, { "Tank", 500, 83 } })
ok(Players() == "Rogue Tank", "threat: the old holder gone: the new one at once")
-- the rows of a window are written over; a report's are its own
local win = {}
local a = M.Rows("threat", "current", nil, win)
local first = a[2]
local b = M.Rows("threat", "current", nil, win)
ok(a == b and b[2] == first, "threat: a window's redraw makes no new rows")
ok(M.Rows("threat", "current")[2] ~= first, "threat: a report gets rows of its own")
-- the cost of a redraw with 40 players
local big = {}
for i = 1, 40 do table.insert(big, { "Player" .. string.char(64 + math.mod(i, 26) + 1) .. string.rep("x", i), 4000 - i * 50, 100 - i, i == 1 }) end
List(big)
for i = 1, 3 do M.Rows("threat", "current", 20, win) end
collectgarbage("collect") collectgarbage("stop")
local k0 = collectgarbage("count")
for i = 1, 100 do TH.all = nil M.Rows("threat", "current", 20, win) end
local per = (collectgarbage("count") - k0) / 100
collectgarbage("restart")
ok(per < 6, string.format("threat: a redraw for 40 players makes under 6 KB (%.1f)", per))
_G.GetTime = realTime
TH.list, TH.base, TH.at, TH.all, TH.estimated, M.threatOrder, TH.pin, TH.pinNew, C.meters.theads = keep[1], keep[2], keep[3], keep[4], keep[5], keep[6] or {}, keep[7], keep[8], keep[9]
