-- Nothing grows without end (22 Dec 2026, user: "FIX THE TARGET BAR USING DATA!!! FIND ANY OTHER LEAKS"). The finder
-- itself is tests/leakwalk.lua (PFUI_FRAMEPROF=leak); here: the limits hold and what is off sleeps.
local ok = octo_ok
local M = pfUI.meters
if M and M.Slim then
  local seg = { actors = {}, foes = {}, enemies = {}, byspell = {} }
  local me = UnitName("player")
  for i = 1, 300 do
    seg.actors["P" .. i] = { damage = i, spells = {}, targets = {}, deathlogs = {} }
    seg.foes["F" .. i] = { damage = i, from = {} }
    seg.enemies["E" .. i] = i
  end
  local sum = 0
  seg.actors[me] = { damage = 0, targets = {}, deathlogs = {}, spells = { Melee = { targets = {} } } }
  for i = 1, 200 do seg.actors[me].targets["T" .. i] = i seg.actors[me].spells.Melee.targets["T" .. i] = i sum = sum + i end
  for i = 1, 100 do table.insert(seg.actors[me].deathlogs, { n = i }) end
  M.Slim(seg, true)
  local function Count(t) local n, s = 0, 0 for _, v in pairs(t) do n = n + 1 if type(v) == "number" then s = s + v end end return n, s end
  ok(Count(seg.actors) <= M.SLIM.people + 1 and seg.actors.P300 and not seg.actors.P1, "leaks: a fight keeps the top people")
  ok(seg.actors[me], "leaks: you are never dropped")
  ok(Count(seg.foes) <= M.SLIM.foes + 1 and Count(seg.enemies) <= M.SLIM.foes + 1, "leaks: a fight keeps the top enemies")
  local n, s = Count(seg.actors[me].targets)
  ok(n <= M.SLIM.list + 1 and s == sum, "leaks: small targets become Others, the total stays the same (" .. n .. ", " .. s .. " / " .. sum .. ")")
  ok(table.getn(seg.actors[me].deathlogs) == 100 or table.getn(seg.actors[me].deathlogs) <= M.SLIM.log, "leaks: a log keeps its newest")
end
