-- UpsiUI: every tooltip is the same size (25 Dec 2026, Morlitanan), run by tests\run.lua
local ok, TT, E = octo_ok, pfUI.tooltip, pfUI.text
local frames, walks = {}, 0
local env = pfUI.env or getfenv(TT.TipScale)
local kG, kE = rawget(_G, "EnumerateFrames"), rawget(env, "EnumerateFrames")
local function Enum(f)
  if not f then walks = walks + 1 return frames[1] end
  for i = 1, table.getn(frames) do if frames[i] == f then return frames[i + 1] end end
end
_G.EnumerateFrames = Enum
if kE then rawset(env, "EnumerateFrames", Enum) end
local function New(kind, name, scale)
  local f = { s = scale or 1, sets = 0 }
  function f:GetObjectType() return kind end
  function f:GetName() return name end
  function f:GetScale() return self.s end
  function f:SetScale(s) self.s = s self.sets = self.sets + 1 end
  table.insert(frames, f)
  return f
end
local atlas, icon, own, box, map = New("GameTooltip", "AtlasLootTooltip"), New("GameTooltip", "LibDBIconTooltip"),
  New("GameTooltip", "OwnSizeTooltip", .6), New("Frame", "SomeWindow"), New("GameTooltip", "WorldMapTooltip")
local finder = TT.finder
local kt, ke, kw = _G.this, _G.event, finder.inworld
local function Event(e)
  _G.this, _G.event = finder, e
  finder:GetScript("OnEvent")()
  _G.this, _G.event = kt, ke
end
local before = TT.anchorframe:GetScale() or 1
finder.inworld = nil
TT.TipScale(1)
walks = 0
Event("ADDON_LOADED") Event("PLAYER_ENTERING_WORLD") Event("ADDON_LOADED")
ok(walks == 0 and atlas.sets == 0, "normal size: nothing is looked for, no tooltip is touched")
finder.inworld = nil
TT.TipScale(.75)
ok(walks == 0, "while logging in: not yet")
Event("PLAYER_ENTERING_WORLD")
ok(walks == 1 and atlas.s == .75 and icon.s == .75, "anchor at 75%: other add-ons' tooltips are 75% too")
ok(GameTooltip:GetScale() == .75, "and the game's own")
ok(own.s == .6 and box.sets == 0 and map.sets == 0, "a tooltip with a size of its own, other frames and the map's are left alone")
TT.TipScale(1.2)
ok(atlas.s == 1.2 and icon.s == 1.2 and walks == 1, "sized again: they follow, without looking for them again")
local late = New("GameTooltip", "LateTooltip")
Event("ADDON_LOADED")
ok(late.s == 1.2, "an add-on loaded later: its tooltip too")
atlas.s = .9
TT.TipScale(1)
ok(atlas.s == .9 and icon.s == 1 and late.s == 1, "back to normal; one its own add-on sized since keeps that")
atlas.s = 1
TT.TipScale(before)
finder.inworld = kw
_G.EnumerateFrames = kG
if kE then rawset(env, "EnumerateFrames", kE) end

-- the text engine: a tooltip's lines follow the font object, never tagged themselves
local tip = CreateFrame("GameTooltip", "GameTooltipSizeTest", UIParent)
local line = tip:CreateFontString("GameTooltipSizeTestLine")
line:SetFont("Fonts\\ARIALN.TTF", 12)
tip.GetNumRegions, tip.GetRegions = function() return 1 end, function() return line end
E.Look(tip)
ok(E.Where(tip) == "tooltip" and not E.mine[line], "Text & fonts: a tooltip's size is not added twice")
