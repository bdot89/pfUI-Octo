-- (17 Dec 2026, Iso) the Raid pets box's own grid; "raid" keeps the raid frames' layout
local ok = octo_ok
local C = pfUI_config
local RP = pfUI.uf and pfUI.uf.raidpets
ok(RP and RP.Grid, "raidpets: Grid exists")
if RP and RP.Grid then
  local u = C.unitframes
  local keep = { u.rp_layout, u.rp_fill, u.rp_count, u.rp_growx, u.rp_growy }
  ok(u.rp_layout == "raid", "raidpets: default layout follows the raid frames")
  u.rp_layout, u.rp_fill, u.rp_count, u.rp_growx, u.rp_growy = "own", "vertical", "4", "LEFT", "UP"
  local per, vertical, down, left = RP.Grid()
  ok(per == 4 and vertical and not down and left, "raidpets: own grid read")
  u.rp_count = "99"
  ok((RP.Grid()) == 40, "raidpets: per line capped at 40")
  u.rp_layout, u.rp_fill, u.rp_count, u.rp_growx, u.rp_growy = keep[1], keep[2], keep[3], keep[4], keep[5]
  local _, v2 = RP.Grid()
  ok(not v2, "raidpets: raid layout fills by rows")
end
