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
-- (24 Dec 2026, user: "number one should be ontop of 2 but NEVER MOVE", "put the dots at top but make it neater") the
-- window itself: nobody's place changes when an info line comes or goes, and number 1 stays while the list scrolls
do
  local w = M.ThreatWindow()
  local S = M.S(w)
  local was = { S.height, C.meters.tfit, S.grow, w.offset, C.meters.threatpull, C.meters.tdotrow, C.meters.tnextpull }
  local pend = TH.demoPending
  C.meters.threatpull, C.meters.tdotrow, C.meters.tnextpull = "1", "1", "1"
  C.meters.tfit = "0"
  local many = { { "Tank", 5000, 100, true } }
  for i = 1, 20 do table.insert(many, { "P" .. string.char(64 + i), 4000 - i * 100, 80 - i * 2 }) end
  local function Place()
    M.LookAgain()
    w.Refresh(w)
    local y, order, info = {}, {}, {}
    for i, b in ipairs(w.bars) do
      if b:IsShown() and b.row then
        local p = b.points[1]
        if not b.row.pullrow then y[b.row.name] = p[1] .. p[5] table.insert(order, b.row.name)
        elseif b.row.pullrow == "head" then y.head = p[1] .. p[5]
        else table.insert(info, b.row.pullrow) y["line" .. table.getn(info)] = p[1] .. p[5] end
      end
    end
    return y, order, table.concat(info, " ")
  end
  for _, grow in ipairs({ "down", "up" }) do
    S.grow = grow
    for h = 150, 190, 13 do
      w:SetHeight(h) S.height = tostring(h)
      TH.demoPending = function() return 0, {} end
      List(many)
      local y0, o0, i0 = Place()
      table.insert(many, { UnitName("player"), 100, 2 })
      TH.demoPending = function(name) if name == "PC" then return 300, { { 2, 300 } } end return 0, {} end
      List(many)
      local y1, o1, i1 = Place()
      table.remove(many)
      ok(i0 == "none none" and i1 == "pull dots", "threat window: the panel's two lines keep their place (" .. i0 .. " / " .. i1 .. ")")
      ok(o1[1] == "Tank" and o1[2] == "PA" and o0[2] == "PA", "threat window " .. h .. " px: number 2 right under number 1")
      local moved
      for name, at in pairs(y1) do if y0[name] ~= at then moved = name end end
      ok(not moved, "threat window " .. h .. " px, " .. grow .. ": nobody moves when a line comes or goes (" .. tostring(moved) .. ")")
    end
  end
  S.grow = "down"
  w.offset = 0
  local y0 = Place()
  w.offset = 2
  local y1, o1 = Place()
  ok(o1[1] == "Tank" and y1.Tank == y0.Tank and o1[2] == "PC", "threat window: number 1 stays while the rest scrolls (" .. tostring(o1[2]) .. ")")
  w.offset = 0
  C.meters.threatpull, C.meters.tdotrow, C.meters.tnextpull = "0", "0", "0"
  local _, _, i2 = Place()
  ok(i2 == "", "threat window: every line off: no panel")
  TH.demoPending = pend
  S.height, C.meters.tfit, S.grow, w.offset, C.meters.threatpull, C.meters.tdotrow, C.meters.tnextpull =
    was[1], was[2], was[3], was[4] or 0, was[5], was[6], was[7]
end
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
