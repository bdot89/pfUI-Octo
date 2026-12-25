-- UpsiUI: what else stands on the screen in a Classic layout (25 Dec 2026), run by tests\run.lua: the bags on the
-- gryphon bar and back in ours, add-on buttons evenly round the game's map, the small buttons out of the bar's way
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
for _, n in ipairs(NAMES) do _G[n], _G[n .. "NormalTexture"], _G[n .. "IconTexture"] = keep[n], nil, nil end
_G.MainMenuBarArtFrame = keep.MainMenuBarArtFrame

-- ---- add-on buttons round the game's map (the mock has no real places: these say their own)
local cache = pfUI_cache.abuttons
local kadd, kblizz, kround, kbuttons = cache.add, C.blizz.minimap, AB.round, AB.buttons
local kcenter, kchild = rawget(Minimap, "GetCenter"), rawget(Minimap, "GetChildren")
Minimap.GetChildren = function() end
local made = {}
cache.add, AB.buttons = {}, {}
for i = 1, 14 do
  local n = "OctoTestMapButton" .. (i < 10 and "0" or "") .. i
  local b = CreateFrame("Button", n, Minimap)
  b:SetWidth(31) b:SetHeight(31)
  made[i] = b
  table.insert(cache.add, n)
end
local function Places(cx, cy)
  Minimap.GetCenter = function() return cx, cy end
  for _, b in ipairs(made) do b.point = nil end
  AB:AroundMap(true)
  local W, H = pfUI.api.ScreenSize()
  local near, off, none = 0, 0, 0
  for i, a in ipairs(made) do
    if not a.point then none = none + 1 else
      local x, y = a.point[4], a.point[5]
      if a.point[2] ~= Minimap then off = off + 1 end
      if cx + x < 14 or cy + y < 14 or cx + x > W - 14 or cy + y > H - 14 then off = off + 1 end
      for j = 1, i - 1 do
        local o = made[j].point
        if (o[4] - x) * (o[4] - x) + (o[5] - y) * (o[5] - y) < 24 * 24 then near = near + 1 end
      end
    end
  end
  return near, off, none
end
C.blizz.minimap = "0"
for _, b in ipairs(made) do b.point = nil end
AB:AroundMap(true)
ok(not made[1].point, "with our own map they are left to our button bar")
C.blizz.minimap = "1"
local uw, uh = UIParent:GetWidth(), UIParent:GetHeight()
UIParent:SetWidth(1920) UIParent:SetHeight(1080)
local W, H = pfUI.api.ScreenSize()
for _, c in ipairs({ { W - 87, H - 92, "top right" }, { 105, H - 92, "top left" }, { 105, 100, "bottom left" }, { W - 87, 100, "bottom right" }, { W / 2, 200, "in the middle" } }) do
  local near, off, none = Places(c[1], c[2])
  ok(near == 0 and off == 0 and none == 0, "14 buttons round a map " .. c[3] .. ": none on another, none off the screen (" .. near .. " " .. off .. " " .. none .. ")")
end
made[3].point = { "CENTER", Minimap, "CENTER", 1, 2 }
AB:AroundMap()
ok(made[3].point[4] == 1, "one you dragged stays where you put it")
table.remove(cache.add)
AB:AroundMap()
ok(made[3].point[4] ~= 1, "one more or less: all of them in order again")
UIParent:SetWidth(uw) UIParent:SetHeight(uh)
cache.add, C.blizz.minimap, AB.round, AB.buttons = kadd, kblizz, kround, kbuttons
Minimap.GetCenter, Minimap.GetChildren = kcenter, kchild
for _, b in ipairs(made) do b:Hide() b:SetParent(UIParent) end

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
