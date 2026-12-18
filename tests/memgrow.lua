-- (18 Dec 2026, JCriterio: "chugging memory") what the meters keep of a long fight stays small
local ok = octo_ok
local M = pfUI.meters
local was = Mock.now
local log = pfUI_config.meters.threatlog
pfUI_config.meters.threatlog = "0"
local seg = { start = GetTime(), actors = { Hitter = { damage = 0, heal = 0 }, Healer = { damage = 0, heal = 0 } } }
for i = 1, 3000 do
  Mock.now = Mock.now + 1
  seg.actors.Hitter.damage, seg.actors.Healer.heal = i * 100, i * 50
  M.Sample(seg)
end
local line = seg.timeline
local n = table.getn(line)
ok(n <= 600 and n >= 300, "50 minutes of samples: at most 600 kept (" .. n .. ")")
ok(math.abs(line[1].t - 1) < .01 and math.abs(line[n].t - 3000) < .01 and (seg.step or 0) >= 2, "...from the start to the end (" .. line[1].t .. " - " .. line[n].t .. ", step " .. tostring(seg.step) .. ")")
ok(line[n].h.Hitter == nil and line[n].d.Hitter == 300000, "nobody is kept with a zero")
local c = M.Curve(seg, "Hitter")
ok(table.getn(c) == n and math.abs(c[n] - 100) < 1 and math.abs(c[20] - 100) < 1, "the chart still reads 100 a second")
ok(M.Curve(seg, "Healer")[n] == 0, "...and 0 for who did none")
pfUI_config.meters.threatlog, Mock.now = log, was
