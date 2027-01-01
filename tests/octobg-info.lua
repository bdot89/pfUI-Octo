-- UpsiUI: the OctoBG page for players without OctoBG (modules/octobg-info.lua), run by tests\run.lua.
local ok = octo_ok
local R = pfUI.octobgInfo
local O, W = pfUI.octoui.Options, pfUI.octoui.W
ok(R and not rawget(_G, "OctoBG"), "the OctoBG page is there, OctoBG is not")
if not R then return end
local function Said(p)
  local out = {}
  local function Walk(f)
    for _, k in ipairs(f._kids or {}) do
      if type(k.text) == "string" then table.insert(out, k.text) end
      Walk(k)
    end
  end
  Walk(p.body)
  return table.concat(out, "\n")
end
local wasInfo, wasSlash, wasReload, wasOn, wasOff = GetAddOnInfo, SlashCmdList.OCTOBG, ReloadUI, EnableAddOn, DisableAddOn
local function Show()
  O.pages[R.PAGE] = nil
  O:Open(R.PAGE)
  return rawget(O.pages, R.PAGE)
end
pfUI.gui:Show()
-- not installed: what it does, three ways with a link each, no dead ends
ok(R.State() == "none" and O.TAGS.OctoBG() == "not installed" and O.TAGS.BigWigs, "not installed, and said so in the sidebar")
local p = Show()
ok(p and O.current == "o:" .. R.PAGE, "a click on OctoBG opens it")
local all = Said(p)
for _, d in ipairs(R.FEATURES) do
  ok(string.find(all, W.T(d[2]), 1, true) and string.find(all, W.T(d[3]), 1, true), "shows " .. d[2])
end
ok(table.getn(R.links) == 3, "three links")
for i, url in ipairs({ R.INSTALLER, R.GIT, R.ZIP }) do
  local l = R.links[i]
  ok(l.box:GetText() == url, "link " .. i .. " is " .. url)
  l.box:SetText("x")
  Mock.Run(l.box, "OnTextChanged")
  ok(l.box:GetText() == url, "and can't be typed over")
  Mock.Run(l.copy, "OnClick")
  ok((l.said:GetText() or "") ~= "", "Copy says what it did")
end
local touched
EnableAddOn = function(n) touched = n end
DisableAddOn = EnableAddOn
O.POWERCUSTOM.OctoBG[2](true)
ok(not touched and not O.POWERCUSTOM.OctoBG[1](), "the power sign does nothing without it")
-- installed, not ticked
GetAddOnInfo = function(n) if n == "OctoBG" then return n, n, "", nil, 1 end return wasInfo(n) end
ok(R.State() == "off" and O.TAGS.OctoBG() == nil, "switched off is not missing")
p = Show()
ok(string.find(Said(p), W.T("It is installed, but not ticked in your add-on list."), 1, true) and table.getn(R.links) == 0, "switched off: a switch, no install help")
local changed = pfUI.gui.settingChanged
O.POWERCUSTOM.OctoBG[2](true)
ok(touched == "OctoBG" and pfUI.gui.settingChanged, "the power sign ticks it, with a reload offered")
pfUI.gui.settingChanged = changed
-- running, from before it had pages here
OctoBG = {}
ok(R.State() == "old" and O.TAGS.OctoBG() == "new version", "an old OctoBG is told to update")
p = Show()
ok(string.find(Said(p), W.T("It works, but a newer version puts all its settings into this section, with ready setups."), 1, true) and table.getn(R.links) == 3, "old: how to update")
OctoBG.UpsiPage = {}
ok(R.State() == "on" and O.TAGS.OctoBG() == nil, "a new one needs nothing from here")
OctoBG = nil
GetAddOnInfo, EnableAddOn, DisableAddOn = wasInfo, wasOn, wasOff
Show()
-- OctoBG's own section takes its place (tried for real in OctoBG\tests\withupsi.ps1)
local nav, octo, build = {}, {}, O.BUILD[R.PAGE]
for i, e in ipairs(O.NAV) do nav[i] = e end
for i, e in ipairs(O.octo) do octo[i] = e end
local at, grp
for _, g in ipairs(O.NAVGROUPS) do for i, n in ipairs(g[2]) do if n == "OctoBG" then at, grp = i, g[2] end end end
ok(at, "OctoBG stands in the sidebar under Combat")
R.Remove()
local left
for _, e in ipairs(O.NAV) do if e[1] == "OctoBG" then left = true end end
for _, e in ipairs(O.octo) do if e[1] == "OctoBG" then left = true end end
ok(not left and not O.BUILD[R.PAGE], "Remove takes all of it out")
for i, e in ipairs(nav) do O.NAV[i] = e end
for i, e in ipairs(octo) do O.octo[i] = e end
table.insert(grp, at, "OctoBG")
O.BUILD[R.PAGE], R.gone = build, nil
O:NavDirty()
pfUI.gui:Hide()
