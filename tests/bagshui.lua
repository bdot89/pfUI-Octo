-- pfUI Octo: Bagshui next to pfUI (22 Dec 2026, Big Ouwl): modules\addoncompat.lua, octo-blizzard.lua, tooltip.lua.
-- Bagshui itself is not here: a stand-in with its names (Bagshui.prototypes, BagshuiBagsFrame) and its way of hooking.
local octo_ok = octo_ok
local function ok(cond, what) octo_ok(cond, "bagshui: " .. what) end

local C = pfUI_config
local AC, BG, BZ = pfUI.addoncompat, pfUI.bagshui, pfUI.blizz
ok(AC and BG and BZ, "parts found")
ok(not BG.On(), "no Bagshui: nothing changes")

-- the questions
local realNum, realInfo, realAsk, realDis = GetNumAddOns, GetAddOnInfo, pfUI.env.CreateQuestionDialog, DisableAddOn
local keepDis, keepBlizz = C.disabled.bags, C.blizz.bags
pfUI_init = pfUI_init or {}
local keepAddons, keepMark = pfUI_init.addons, pfUI_init.bagshui
pfUI_init.addons = {}
local on, asked, off, answer = 1, {}, {}, "yes"
_G.GetNumAddOns = function() return 2 end
_G.GetAddOnInfo = function(i)
  if i == 1 then return "pfUI", "pfUI", "", 1, 1 end
  if i == 2 then return "Bagshui", "Bagshui", "", on, 1 end
end
_G.DisableAddOn = function(id) off[id] = true end
pfUI.env.CreateQuestionDialog = function(text, yes, no, _, after)
  table.insert(asked, { text, yes[1], no[1] })
  if string.find(text, "reload", 1, true) then return end
  if answer == "yes" then yes[2]() else no[2]() end
  if after then after() end
end
C.disabled.bags, C.blizz.bags = "0", "0"

ok(AC.Check() and asked[1] and asked[1][2] == "Bagshui" and asked[1][3] == "UpsiUI", "it asks which bags to use")
ok(C.disabled.bags == "1" and not off[2] and pfUI_init.bagshui, "Bagshui picked: UpsiUI's bags off, Bagshui stays on")
ok(asked[2] and string.find(asked[2][1], "reload", 1, true), "and a reload is offered")
asked = {}
ok(not AC.Check() and not asked[1], "settled: not asked again")

on = nil
ok(AC.Check() and asked[1] and string.find(asked[1][1], "bags back", 1, true), "Bagshui gone: UpsiUI's bags are offered back")
ok(C.disabled.bags == "0" and not pfUI_init.bagshui, "Yes: they are on again")
asked = {}
ok(not AC.Check() and not asked[1], "and that is it")

C.disabled.bags = "1"
ok(not AC.Check() and not asked[1] and C.disabled.bags == "1", "bags switched off by hand without Bagshui: left alone")

on, answer, C.disabled.bags = 1, "no", "0"
AC.Check()
ok(off[2] and C.disabled.bags == "0", "UpsiUI picked: Bagshui off, UpsiUI's bags stay")
asked, C.blizz.bags = {}, "1"
ok(not AC.Check() and not asked[1], "UpsiUI's bags put away already (Blizzard's): no question")

_G.GetNumAddOns, _G.GetAddOnInfo, pfUI.env.CreateQuestionDialog, _G.DisableAddOn = realNum, realInfo, realAsk, realDis
C.disabled.bags, C.blizz.bags = keepDis, keepBlizz
pfUI_init.addons, pfUI_init.bagshui = keepAddons, keepMark

-- its hooks on the bag functions
local names, before = { "OpenAllBags", "ToggleBackpack", "ToggleBag" }, {}
local theirs = {}
for _, n in ipairs(names) do
  before[n] = _G[n]
  theirs[n] = function() end
  _G[n] = theirs[n]
end
rawset(_G, "Bagshui", { prototypes = {} })
ok(BG.On(), "Bagshui seen")
local wasBlizz = BZ.IsBlizz("bags")
BZ.Set("bags", "blizz")
ok(_G.ToggleBackpack == theirs.ToggleBackpack and _G.ToggleBag == theirs.ToggleBag and _G.OpenAllBags == theirs.OpenAllBags,
  "Bags on Blizzard: Bagshui still opens")
BZ.Set("bags", "octo")
ok(_G.ToggleBackpack == theirs.ToggleBackpack, "and back: Bagshui still opens")
BZ.Set("bags", wasBlizz and "blizz" or "octo")

-- tooltips step above its window
local at = { right = 1000, bottom = 40, top = 400, scale = 1, shown = true }
local w, h = 1365, 768
local sizeW, sizeH = rawget(UIParent, "GetWidth"), rawget(UIParent, "GetHeight")
rawset(UIParent, "GetWidth", function() return w end)
rawset(UIParent, "GetHeight", function() return h end)
at.right = w - 30
rawset(_G, "BagshuiBagsFrame", {
  IsShown = function() return at.shown end,
  GetRight = function() return at.right end, GetBottom = function() return at.bottom end, GetTop = function() return at.top end,
  GetEffectiveScale = function() return at.scale * UIParent:GetEffectiveScale() end,
})
local T = pfUI.tooltip
ok(T.BagshuiCorner() == BagshuiBagsFrame, "window in the corner: tooltips above it")
at.right = w / 2
ok(not T.BagshuiCorner(), "window in the middle: tooltips stay where they were")
at.right, at.top = w - 30, h - 20
ok(not T.BagshuiCorner(), "no room above it: they stay")
at.top, at.shown = 400, false
ok(not T.BagshuiCorner(), "window shut: they stay")
rawset(_G, "BagshuiBagsFrame", nil)
rawset(_G, "Bagshui", nil)
ok(not T.BagshuiCorner(), "without Bagshui: they stay")
rawset(UIParent, "GetWidth", sizeW)
rawset(UIParent, "GetHeight", sizeH)
for _, n in ipairs(names) do _G[n] = before[n] end
