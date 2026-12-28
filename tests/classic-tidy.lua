-- UpsiUI: what else stands on the screen in a Classic layout (25 Dec 2026), run by tests\run.lua: the bags on the
-- gryphon bar and back in ours, add-on buttons in one block at the game's map, the small buttons out of the bar's way
local ok = octo_ok
local C, RL, L, AB, BZ = pfUI_config, pfUI.readylayouts, pfUI.layouts, pfUI.addonbuttons, pfUI.blizz
local bar = pfUI.panel and pfUI.panel.bagbar
ok(bar and bar.Fill and bar.Return and RL.Tidy and AB and AB.AroundMap, "the bag bar, RL.Tidy and AroundMap are there")
if not bar or not RL.Tidy or not AB then return end

-- ---- the bags
local NAMES = { "MainMenuBarBackpackButton", "CharacterBag0Slot", "CharacterBag1Slot", "CharacterBag2Slot", "CharacterBag3Slot", "KeyRingButton" }
local keep = { MainMenuBarArtFrame = _G.MainMenuBarArtFrame }
for _, n in ipairs(NAMES) do keep[n] = _G[n] end
local art = CreateFrame("Frame", nil, UIParent)
_G.MainMenuBarArtFrame = art
for _, n in ipairs(NAMES) do
  _G[n] = CreateFrame("Button", nil, UIParent)
  _G[n .. "NormalTexture"] = _G[n]:CreateTexture()
  _G[n .. "IconTexture"] = _G[n]:CreateTexture()
end
local function All(parent, w, alpha)
  for i, n in ipairs(NAMES) do
    if _G[n]:GetParent() ~= parent or i < 6 and (_G[n]:GetWidth() ~= w or not _G[n]:IsShown()) or _G[n .. "NormalTexture"]:GetAlpha() ~= alpha then return false, n end
  end
  return true
end
bar.Fill()
ok(All(bar, 22, 0), "our bar has them, small and without a ring")
bar.Return()
ok(All(art, 37, 1), "the game's bar has them back, as the game made them")
local p, q = _G.MainMenuBarBackpackButton.point, _G.CharacterBag0Slot.point
ok(p[1] == "BOTTOMRIGHT" and p[2] == art and p[4] == -6 and p[5] == 2 and q[1] == "RIGHT" and q[2] == _G.MainMenuBarBackpackButton and q[4] == -5, "in the game's own places")
bar.Fill()
ok(All(bar, 22, 0), "and ours again after it")
-- (28 Dec 2026, LockStar) columns, main bag only
do
  local cfg = C.panel.bagbar
  local vis = pfUI.panel.vis
  local function At(n) local p = _G[n].point return p[4], p[5] end
  ok(cfg.perrow == "6" and cfg.bags == "all" and bar:GetWidth() == 134 and bar:GetHeight() == 26, "one row of all bags as standard, as it was")
  cfg.perrow = "1"
  vis.Place()
  local x1, y1 = At("MainMenuBarBackpackButton")
  local x2, y2 = At("CharacterBag0Slot")
  local x6, y6 = At("KeyRingButton")
  ok(bar:GetWidth() == 26 and bar:GetHeight() == 146 and x1 == 2 and y1 == 60 and x2 == 2 and y2 == 36 and x6 == 8 and y6 == -60, "one column of six")
  cfg.perrow = "3"
  vis.Place()
  x2, y2 = At("CharacterBag2Slot")
  ok(bar:GetWidth() == 74 and bar:GetHeight() == 50 and x2 == 2 and y2 == -12, "two rows of three")
  cfg.bags = "main"
  vis.Place()
  ok(bar:GetWidth() == 26 and bar:GetHeight() == 26 and _G.MainMenuBarBackpackButton:GetParent() == bar, "the main bag only")
  _G.KeyRingButton:Show()
  ok(not _G.CharacterBag0Slot:IsVisible() and not _G.KeyRingButton:IsVisible(), "...the others stay away, whatever the game shows")
  cfg.bags = "keys"
  vis.Place()
  ok(_G.KeyRingButton:GetParent() == bar and _G.CharacterBag3Slot:GetParent() ~= bar and bar:GetWidth() == 38, "main bag and key ring")
  bar.Return()
  ok(All(art, 37, 1), "the game's bar gets all of them back")
  vis.Place()
  ok(All(art, 37, 1), "...and keeps them when the rows are changed")
  cfg.perrow, cfg.bags = "6", "all"
  bar.Fill()
  ok(All(bar, 22, 0) and bar:GetWidth() == 134 and bar:GetHeight() == 26, "all bags in one row again")
end
for _, n in ipairs(NAMES) do _G[n], _G[n .. "NormalTexture"], _G[n .. "IconTexture"] = keep[n], nil, nil end
_G.MainMenuBarArtFrame = keep.MainMenuBarArtFrame

-- ---- the micro menu in rows
do
  local mb, cfg = pfUI.panel.microbutton, C.panel.micro
  ok(mb and mb.Place and cfg.perrow == "8" and not mb.placed, "the micro menu: one row as standard")
  if mb and mb.Place and not mb.flat then
    local bs = {}
    for _, n in ipairs(pfUI.env.MICRO_BUTTONS) do if _G[n] and _G[n]:GetParent() == mb then _G[n]:Show() table.insert(bs, _G[n]) end end
    local n = table.getn(bs)
    ok(n >= 7, "the game's menu buttons are in it (" .. n .. ")")
    cfg.perrow = "1"
    mb.Place()
    ok(mb:GetWidth() == 19 and mb:GetHeight() == 23 * n and bs[2].point[2] == bs[1] and bs[2].point[5] == -38 and bs[1].point[5] == 10 + (n - 1) * 19, "one column")
    bs[3]:Hide()
    mb.Place()
    ok(mb:GetHeight() == 23 * (n - 1) and bs[4].point[2] == bs[2], "no hole for a button the game hides")
    bs[3]:Show()
    cfg.perrow = "4"
    mb.Place()
    ok(mb:GetWidth() == 73 and mb:GetHeight() == 23 * math.ceil(n / 4) and bs[5].point[2] == bs[1] and bs[4].point[3] == "TOPRIGHT", "two rows")
    cfg.perrow = "8"
    mb.Place()
    ok(mb:GetWidth() == 145 and mb:GetHeight() == 23 and bs[1].point[5] == 10 and bs[n].point[2] == bs[n - 1] and not mb.placed, "one row again, as it was")
  end
end

-- ---- add-on buttons at the game's map: one round button that opens a neat block (the mock has no real places: these say
-- their own)
local cache = pfUI_cache.abuttons
local kadd, kdel, kblizz, kround, kbuttons, kshown = cache.add, cache.del, C.blizz.minimap, AB.round, AB.buttons, AB:IsShown()
local ksize, krow, kgap = C.abuttons.size, C.abuttons.rowsize, C.abuttons.spacing
C.abuttons.size, C.abuttons.rowsize, C.abuttons.spacing = "0", "6", "2"
local kcenter, kchild = rawget(Minimap, "GetCenter"), rawget(Minimap, "GetChildren")
Minimap.GetChildren = function() end
local made = {}
cache.add, cache.del, AB.buttons = {}, {}, {}
for i = 1, 17 do
  local n = "OctoTestMapButton" .. (i < 10 and "0" or "") .. i
  local b = CreateFrame("Button", n, Minimap)
  b:SetWidth(31) b:SetHeight(i == 5 and 40 or 31)
  made[i] = b
  table.insert(cache.add, n)
end
table.insert(cache.add, "MinimapZoomIn") -- (one of the game's own: never in the block)
local kzoom = _G.MinimapZoomIn
_G.MinimapZoomIn = kzoom or CreateFrame("Button", "MinimapZoomIn", UIParent)
local function Center(cx, cy) Minimap.GetCenter = function() return cx, cy end end
C.blizz.minimap = "1"
local uw, uh = UIParent:GetWidth(), UIParent:GetHeight()
UIParent:SetWidth(1920) UIParent:SetHeight(1080)
local W, H = pfUI.api.ScreenSize()
AB:Hide()
for _, c in ipairs({ { W - 87, H - 92, "top right" }, { 105, H - 92, "top left" }, { 105, 100, "bottom left" }, { W - 87, 100, "bottom right" }, { W / 2, 200, "in the middle" } }) do
  Center(c[1], c[2])
  AB:OnGameMap()
  local d = AB.drawer
  ok(d and d:IsShown() and not AB:IsShown() and d.point[2] == Minimap, "map " .. c[3] .. ": one round button, the block shut")
  local dx, dy = c[1] + d.point[4], c[2] + d.point[5]
  ok(dx > 16 and dy > 16 and dx < W - 16 and dy < H - 16, "the round button is on the screen")
  Mock.Run(d, "OnClick")
  ok(AB:IsShown() and table.getn(AB.buttons) == 17, "a click opens it, with all 17 and none of the game's own (" .. table.getn(AB.buttons) .. ")")
  local x, y, w, h = c[1] + AB.point[4], c[2] + AB.point[5], AB:GetWidth(), AB:GetHeight()
  ok(x - w / 2 >= 8 and y - h / 2 >= 8 and x + w / 2 <= W - 8 and y + h / 2 <= H - 8, "the block is on the screen")
  ok(math.abs(x - c[1]) >= 95 + w / 2 or math.abs(y - c[2]) >= 95 + h / 2, "and beside the map, not over it")
  local even, inside = true, true
  for i, b in ipairs(made) do
    local s = b:GetScale()
    local bx, by = b.point[4] * s, b.point[5] * s
    local col, row = math.mod(i - 1, 6), math.floor((i - 1) / 6)
    if b:GetParent() ~= AB or math.abs(bx - (17 + col * 32)) > .1 or math.abs(by + 17 + row * 32) > .1 then even = false end
    if bx > w - 15 or -by > h - 15 then inside = false end
  end
  ok(even and inside, "every button on the same grid, inside the block")
  Mock.Run(d, "OnClick")
  ok(not AB:IsShown(), "and a click shuts it")
end
-- a button made right on the game's map cluster: it goes alone, the map stays where it is
do
  local kcluster = _G.MinimapCluster
  local cl = kcluster or CreateFrame("Frame", "MinimapCluster", UIParent)
  _G.MinimapCluster = cl
  local parent, point = cl:GetParent(), cl.point
  local b = CreateFrame("Button", "OctoTestClusterButton", cl)
  b:SetWidth(31) b:SetHeight(31)
  table.insert(cache.add, "OctoTestClusterButton")
  AB:Show()
  AB:ProcessButtons()
  ok(b:GetParent() == AB and cl:GetParent() == parent and cl.point == point, "a button on the map's own frame goes in alone, the map stays")
  AB:Hide()
  AB:SetPlace("OctoTestClusterButton", "map")
  ok(b.point[2] == Minimap and cl:GetParent() == parent and cl.point == point, "and on the edge too")
  AB:SetPlace("OctoTestClusterButton", "hide")
  cache.hide.OctoTestClusterButton = nil
  for i = table.getn(cache.del), 1, -1 do if cache.del[i] == "OctoTestClusterButton" then table.remove(cache.del, i) end end
  b:Hide()
  _G.OctoTestClusterButton, _G.MinimapCluster = nil, kcluster
end
-- one you set to "On map" stands on the edge by itself
AB:SetPlace("OctoTestMapButton03", "map")
ok(made[3]:GetParent() == Minimap and made[3].point[2] == Minimap and made[3]:GetScale() == 1 and table.getn(AB.buttons) == 16, "one you want on the map stands on its edge, as big as it was")
local function Gap(a, b)
  local x, y = a.point[4] - b.point[4], a.point[5] - b.point[5]
  return math.sqrt(x * x + y * y)
end
ok(Gap(made[3], AB.drawer) >= 24, "beside the round button")
made[3].point = { "CENTER", Minimap, "CENTER", 1, 2 }
AB:ProcessButtons()
ok(made[3].point[4] == 1, "dragged by you: it stays there")
Center(400, 400)
AB:ProcessButtons()
ok(made[3].point[4] ~= 1, "the map moved: placed anew")
AB:SetPlace("OctoTestMapButton03", "panel")
ok(made[3]:GetParent() == AB or table.getn(AB.buttons) == 17, "and back into the block")
-- only a few: nothing to open
AB:Hide()
for i = 17, 4, -1 do
  made[i]:Hide()
  _G[made[i]:GetName()] = nil
end
cache.add = { "OctoTestMapButton01", "OctoTestMapButton02", "OctoTestMapButton03" }
AB.buttons = {}
AB:ProcessButtons()
ok(not AB.drawer:IsShown() and made[1]:GetParent() == Minimap and made[2]:GetParent() == Minimap and Gap(made[1], made[2]) >= 24 and Gap(made[2], made[3]) >= 24, "three of them stand on the edge, no round button")
-- our own map again
C.blizz.minimap = "0"
AB:ProcessButtons()
ok(not AB.drawer:IsShown() and not AB.gameback:IsShown(), "with our own map: no round button, our own frame")
AB:RestoreAll()
UIParent:SetWidth(uw) UIParent:SetHeight(uh)
_G.MinimapZoomIn = kzoom
cache.add, cache.del, C.blizz.minimap, AB.round, AB.buttons = kadd, kdel, kblizz, kround, kbuttons
C.abuttons.size, C.abuttons.rowsize, C.abuttons.spacing = ksize, krow, kgap
Minimap.GetCenter, Minimap.GetChildren = kcenter, kchild
for _, b in ipairs(made) do b:Hide() b:SetParent(UIParent) end
if kshown then AB:Show() end

-- ---- the small buttons
local kbars, kdock, kfixed = C.blizz.actionbars, C.position.pfLayoutDock, L.FIXED
local kmain = _G.MainMenuBar
local function At(n, l, b, r, t, own)
  local f = CreateFrame("Button", n, UIParent)
  f:SetWidth(r - l) f:SetHeight(t - b)
  f.GetLeft, f.GetBottom, f.GetRight, f.GetTop = function() return l end, function() return b end, function() return r end, function() return t end
  if own then f:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", l, b) end
  return f
end
At("MainMenuBar", 300, 0, 1300, 53)
local others = {}
for _, n in ipairs({ "MainMenuBarLeftEndCap", "MainMenuBarRightEndCap", "MultiBarBottomLeft", "MultiBarBottomRight", "MultiBarRight", "MultiBarLeft", "PlayerFrame", "TargetFrame", "MinimapCluster", "CastingBarFrame" }) do
  others[n] = _G[n]
  _G[n] = nil
end
local one, two, far = At("pfTestSmallA", 400, 40, 436, 76, true), At("pfTestSmallB", 500, 60, 530, 90, true), At("pfTestSmallC", 40, 300, 76, 336, true)
L.FIXED = { "pfTestSmallA", "pfTestSmallB", "pfTestSmallC" }
for _, f in ipairs({ one, two, far }) do pfUI.api.UpdateMovable(f) end
C.blizz.actionbars, C.position.pfLayoutDock = "1", { anchor = "TOPLEFT", parent = "UIParent", xpos = 1000, ypos = -900 }
RL.Tidy()
ok(one.octoDocked and two.octoDocked and not far.octoDocked, "the two on the bar move, the third stays")
ok(one.point[4] == 1110 and two.point[4] == 1110 - 36 - 4 and one.point[5] == -900 and two.point[5] == -900, "side by side, level, the same gap")
ok(not C.position.pfTestSmallA and not C.position.pfTestSmallB, "your own places for them are not touched")
C.position.pfLayoutDock = nil
RL.Tidy()
ok(not one.octoDocked and not two.octoDocked and one.point[4] == 400 and two.point[4] == 500, "another layout: back where you had them")
_G.MainMenuBar = kmain
for n, f in pairs(others) do _G[n] = f end
C.blizz.actionbars, C.position.pfLayoutDock, L.FIXED = kbars, kdock, kfixed
for _, f in ipairs({ one, two, far }) do
  if pfUI.api.RemoveMovable then pfUI.api.RemoveMovable(f) end
  f:Hide()
end
