-- pfUI Octo: NEW marks on new options + opt-in defaults (modules/octo-new.lua), run by tests\run.lua
local ok = octo_ok
local N = pfUI.octonew
ok(N and N.LIST and N.Store and N.Pending and pfUI.UpdateConfigOptIn, "octo-new loaded (pfUI.octonew, UpsiUI:UpdateConfigOptIn)")
if not N or not pfUI.UpdateConfigOptIn then return end

-- ---------------------------------------------------------------- opt-in defaults
local fresh, cache = pfUI.freshInstall, pfUI_cache.octonew
pfUI_config.octonewtest = nil
pfUI.freshInstall = nil
pfUI:UpdateConfigOptIn("octonewtest", nil, "feature", "1", "0")
ok(pfUI_config.octonewtest.feature == "0", "a character that already had UpsiUI: a new feature starts off")
pfUI:UpdateConfigOptIn("octonewtest", "sub", "feature", "1", "0")
ok(pfUI_config.octonewtest.sub.feature == "0", "the same inside a subgroup")
pfUI_config.octonewtest.kept = "1"
pfUI:UpdateConfigOptIn("octonewtest", nil, "kept", "0", "0")
ok(pfUI_config.octonewtest.kept == "1", "a value already set is never changed")
pfUI.freshInstall = true
pfUI_config.octonewtest = nil
pfUI:UpdateConfigOptIn("octonewtest", nil, "feature", "1", "0")
ok(pfUI_config.octonewtest.feature == "1", "a new character: on")
pfUI.freshInstall = nil
pfUI_cache.octonew = { seen = {}, shown = {}, autoon = true }
pfUI_config.octonewtest = nil
pfUI:UpdateConfigOptIn("octonewtest", nil, "feature", "1", "0")
ok(pfUI_config.octonewtest.feature == "1", "'New features start on' ticked: on even where UpsiUI was set up")
pfUI_config.octonewtest = nil

-- ---------------------------------------------------------------- the store
pfUI_cache.octonew = nil
pfUI.freshInstall = true
N.Store()
ok(table.getn(N.Pending()) == 0, "a brand-new install starts with every mark seen")
pfUI_cache.octonew = nil
pfUI.freshInstall = nil
N.Store()
ok(table.getn(N.Pending("stgeneral")) >= 1, "an existing install sees the marks (Settings has one)")

-- ---------------------------------------------------------------- the marks in the window
local O = pfUI.octoui and pfUI.octoui.Options
local mark
for _, m in ipairs(N.marked or {}) do if m.item.id == "newmarks" then mark = m end end
if O and O.Page and not mark then O:Page("stgeneral") end
for _, m in ipairs(N.marked or {}) do if m.item.id == "newmarks" then mark = m end end
ok(mark and mark.glow and mark.badge, "the 'Mark new options' setting found and given a glow and a NEW badge")
if mark then
  N.Paint()
  ok(mark.glow:IsShown() and mark.badge:IsShown(), "unseen: glow and NEW shown")
  local nav = O.nav and O.nav["o:stgeneral"]
  if nav then ok(nav.octoNewBadge and nav.octoNewBadge:IsShown(), "its tab says NEW") end
  local grp = O.groupOf and O.groupOf["o:stgeneral"]
  if grp and grp.header then local hm = grp.header.octoNavGlow
    ok(hm and hm.badge:IsShown() and hm.box:IsShown(), "its sidebar section says NEW, with a glow fitted to its name") end
  -- (the page's other new options seen first: the tab's NEW stays while any is left)
  for _, it in ipairs(N.LIST) do if it.page == "stgeneral" and it.id ~= "newmarks" then N.Store().seen[it.id] = true end end
  -- a click on the setting (its switch) marks it seen
  local kids = { mark.region:GetChildren() }
  local clicked = false
  for _, k in ipairs(kids) do
    local f = k.GetScript and k:GetScript("OnMouseDown")
    if f and not clicked then _G.this = k pcall(f) clicked = true end
  end
  ok(clicked, "the setting's parts carry the click hook")
  ok(N.Store().seen.newmarks and not mark.glow:IsShown() and not mark.badge:IsShown(), "clicked: seen, glow and NEW gone")
  if nav then ok(not (nav.octoNewBadge and nav.octoNewBadge:IsShown()), "and the tab's NEW goes too") end
  -- 21 days after it was first shown it goes by itself
  N.Store().seen.newmarks = nil
  N.Store().shown.newmarks = time() - 22 * 86400
  ok(not N.Unseen(mark.item), "a mark first shown 22 days ago has gone")
  N.Store().shown.newmarks = nil
  N.Store().seen.newmarks = nil
  N.Store().off = true
  N.Paint()
  ok(not mark.glow:IsShown(), "'Mark new options' off: no marks")
  N.Store().off = nil
end
-- (30 Dec 2026) Home > "No flashing or moving"
do
  local X, st = pfUI.xmas, pfUI.octoui.Store()
  local wasSkin = st.skin
  st.skin = "error"
  if X.art then X.Anim() end
  N.Paint()
  local shown = mark and mark.glow:IsShown()
  N.SetCalm(true)
  ok(N.Calm() and (not mark or not mark.glow:IsShown() and not mark.badge:IsShown()), "calm: no NEW marks")
  ok(not X.fx or not X.fx:IsShown(), "calm: no flames")
  st.skin = "xmas"
  if X.lights then X.PaintLights() ok(X.lights.period == 0, "calm: the lights are lit and still") end
  ok(table.getn(N.Pending()) > 0, "calm: nothing is marked as seen")
  N.SetCalm(false)
  ok(not N.Calm() and (not mark or (mark.glow:IsShown() and true or false) == (shown and true or false)), "and it all comes back")
  st.skin = "error"
  if X.fx then X.Anim() ok(X.fx:IsShown(), "the flames too") end
  st.skin = wasSkin
  if X.art then X.Anim() X.PaintLights() end
  local found
  O:Page("home")
  for _, e in ipairs(pfUI.octoui.W.index) do if e.label == pfUI.octoui.W.T("No flashing or moving") then found = true end end
  ok(found, "the switch is on the Home page")
end
ok(pcall(SlashCmdList.PFNEW, ""), "/pfnew runs")
ok(pcall(SlashCmdList.PFNEW, "clear") and table.getn(N.Pending()) == 0, "/pfnew clear: every mark seen")

pfUI.freshInstall, pfUI_cache.octonew = fresh, cache
