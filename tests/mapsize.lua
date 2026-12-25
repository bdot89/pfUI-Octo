-- UpsiUI: the world map's size and place (modules/map.lua, 25 Dec 2026, Deathanu), run at the end of tests\worldbuffs.lua
local ok = octo_ok
local M = pfUI.map
ok(M and M.Resize and M.FitScale and M.fullscreen, "the map's size functions are there")
if not (M and M.Resize) then return end
local realMap, realUI, was = WorldMapFrame, UIParent, pfUI_config.appearance.worldmap.fullscreen
local wide, ui = 16 / 10, .7111
-- the screen: 768 high in pixels of scale 1
local F = {}
for _, k in ipairs({ "GetWidth", "GetHeight", "GetCenter", "GetEffectiveScale" }) do F[k] = rawget(UIParent, k) end
UIParent.GetEffectiveScale = function() return ui end
UIParent.GetHeight = function() return 768 / ui end
UIParent.GetWidth = function() return 768 * wide / ui end
UIParent.GetCenter = function() return 768 * wide / ui / 2, 768 / ui / 2 end
local wm = CreateFrame("Frame", "pfTestMap", UIParent)
local s, per, cx, cy = .7, 1, 0, 0  -- cx, cy: the middle on the screen, in pixels of scale 1
wm.GetWidth = function() return 1017 end
wm.GetHeight = function() return 723 end
wm.GetScale = function() return s end
wm.SetScale = function(_, v) s = v end
wm.GetEffectiveScale = function() return s * per end
wm.GetCenter = function() return cx / (s * per), cy / (s * per) end
wm.ClearAllPoints = function() end
wm.SetPoint = function(_, a, r, b, x, y)
  ok(a == "CENTER" and r == UIParent and b == "CENTER", "hangs by its middle")
  cx, cy = 768 * wide / 2 + x * s * per, 384 + y * s * per
end
local function near(a, b) return math.abs(a - b) < .01 end
_G.WorldMapFrame = wm
local env = pfUI.env or pfUI:GetEnvironment()
for _, p in ipairs({ 1, ui }) do
  local name = p == 1 and "no parent (the game's full screen map)" or "in the UI (the game's window)"
  per = p
  s = .5 / p
  pfUI_config.appearance.worldmap.fullscreen = "1"
  M.fullscreen.Apply()
  local w, h = 1017 * s * per, 723 * s * per
  ok(w <= 768 * wide + .01 and h <= 768.01 and (near(w, 768 * wide) or near(h, 768)), name .. ": fills the screen, no bigger (" .. w .. " x " .. h .. ")")
  ok(near(cx, 768 * wide / 2) and near(cy, 384), name .. ": in the middle")
  s, cx, cy = .5 / p, 500, 400
  local x, y = cx, cy
  s = M.Resize(wm, .6 / p)
  ok(near(s, .6 / p) and near(cx, x) and near(cy, y), name .. ": bigger, the middle stays (" .. cx .. ", " .. cy .. ")")
  s = M.Resize(wm, .4 / p)
  ok(near(cx, x) and near(cy, y), name .. ": smaller, the middle stays")
  s, cx, cy = .4 / p, 1000, 600
  s = M.Resize(wm, .8 / p)
  ok(cx + 1017 * s * per / 2 <= 768 * wide + .01 and cy + 723 * s * per / 2 <= 768.01, name .. ": growing in a corner it stays on the screen")
  s = M.Resize(wm, 2 / p)
  ok(1017 * s * per <= 768 * wide + .01 and 723 * s * per <= 768.01 and near(s, M.FitScale(wm)), name .. ": never bigger than the screen")
end
_G.WorldMapFrame = realMap
for _, k in ipairs({ "GetWidth", "GetHeight", "GetCenter", "GetEffectiveScale" }) do UIParent[k] = F[k] end
pfUI_config.appearance.worldmap.fullscreen = was
