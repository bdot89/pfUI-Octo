-- UpsiUI: two action bars snap together like rows of one bar (modules/unlock.lua BarJoin, 25 Dec 2026, LockStar: "they
-- are the same size but there is still this tiny gap between them"), run at the end of tests\movers.lua
local ok = octo_ok
local U, AB = pfUI.unlock, pfUI.barsOcto
local movables, selection, index, snap = pfUI.movables, U.selection, AB.BarIndex, pfUI_config.unlock.snap
pfUI_config.unlock.snap = "1"
local W, H = 500, 45
local function Box(name, l, b, w, h, scale)
  local f = CreateFrame("Frame", name, UIParent)
  local s = scale or 1
  f.GetLeft = function() return l / s end
  f.GetRight = function() return (l + w) / s end
  f.GetBottom = function() return b / s end
  f.GetTop = function() return (b + h) / s end
  f.GetEffectiveScale = function() return s end
  f:Show()
  return f
end
local which = {}
AB.BarIndex = function(f) return which[f] end
local function Snap(l, b, scale, two)
  local main, top = Box("pfTestMain", 300, 400, W, H, scale), Box("pfTestTop", l, b, W, H, scale)
  which = { [main] = 1, [top] = two ~= "none" and 6 or nil }
  pfUI.movables = { pfTestMain = main, pfTestTop = top }
  U.selection = { top }
  local dx, dy = U.GetSnap(top)
  return l + (dx or 0), b + (dy or 0)
end
local _, bd = pfUI.api.GetBorderSize()
local sp = math.min(pfUI.api.Px(pfUI_config.bars.bar1.spacing, "pfTestMain"), pfUI.api.Px(pfUI_config.bars.bar6.spacing, "pfTestTop"))
local function near(a, b) return math.abs(a - b) < .001 end
-- the padding round the buttons is one spacing: lying one spacing into each other = the gap inside a bar
for _, off in ipairs({ -6, -2, 0, 3, 8 }) do
  local x, y = Snap(303, 400 + H - sp + off)
  ok(near(x, 300) and near(y, 400 + H - sp), "above: lined up and joined from " .. off .. " (" .. x .. ", " .. y .. ")")
  x, y = Snap(297, 400 - H + sp + off)
  ok(near(x, 300) and near(y, 400 - H + sp), "below, from " .. off .. " (" .. x .. ", " .. y .. ")")
  x, y = Snap(300 + W - sp + off, 404)
  ok(near(x, 300 + W - sp) and near(y, 400), "beside, from " .. off .. " (" .. x .. ", " .. y .. ")")
end
local x, y = Snap(302, 400 + H + 3, .8)
ok(near(x, 300) and math.abs(y - (400 + H - sp * .8)) < .5, "smaller bars join too (" .. y .. ")")
-- anything else: outer edge on outer edge, as before
x, y = Snap(303, 400 + H + 2 * bd + 1, 1, "none")
ok(near(x, 300) and y > 400 + H + bd and y < 400 + H + 3 * bd, "a box that is no bar sits flush as ever (" .. x .. ", " .. y .. ", border " .. bd .. ")")
Mock.alt = true
ok(U.GetSnap(U.selection[1]) == nil, "Alt: free")
Mock.alt = nil
pfUI.movables, U.selection, AB.BarIndex, pfUI_config.unlock.snap = movables, selection, index, snap
