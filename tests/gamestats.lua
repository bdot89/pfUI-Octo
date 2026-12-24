-- pfUI Octo: the look of OctoWoW's own Stats tab (skins/blizzard/character.lua), run by charpage-stats.lua.
-- The frames are made by hand with the names of the client's FrameXML\OctoStatistics\OctoStatistics.xml (patch-5, Dec 2026).
-- OCTOSTATS_DIR=<folder with OctoStatisticsData.lua and OctoStatistics.lua out of patch-5> runs the game's real code on
-- them; with PFUI_SHOT set too it writes a picture.
local ok = octo_ok
local real = os.getenv("OCTOSTATS_DIR")
local f = io.open("skins/blizzard/character.lua", "r")
local src = f:read("*a") f:close()
local from = string.find(src, '  if rawget(_G, "OctoStatisticsFrame")', 1, true)
local to = string.find(src, "  -- octo (31 Oct 2026, user: \"give it a new look", 1, true)
ok(from and to, "the skin's Stats part is found")
if not from or not to then return end
local skin = loadstring("local border = 3\n" .. string.sub(src, from, to - 1))
setfenv(skin, pfUI:GetEnvironment())

local keep = {}
local function Put(k, v) keep[k] = { rawget(_G, k) } rawset(_G, k, v) end
local function Tex(p, name, layer) local t = p:CreateTexture(name, layer) if name then Put(name, t) end return t end
local function Str(p, name, w, just, x)
  local s = p:CreateFontString(name, "ARTWORK")
  s:SetFont(pfUI.font_default, 11) s:SetWidth(w) s:SetHeight(16) s:SetJustifyH(just)
  s:SetPoint(just, p, just, x, 0)
  s.GetStringWidth = function(o) return string.len(o:GetText() or "") * 6 end
  Put(name, s)
  return s
end
local cf = CreateFrame("Frame", "CharacterFrame", UIParent)
cf:SetWidth(384) cf:SetHeight(512) cf:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 0, 0)
cf.numTabs = 5
Put("CharacterFrame", cf)
Put("CHARACTERFRAME_SUBFRAMES", { "PaperDollFrame" })
Put("NORMAL_FONT_COLOR", { r = 1, g = .82, b = 0 })
Put("HIGHLIGHT_FONT_COLOR", { r = 1, g = 1, b = 1 })
Put("PetTab_Update", function() end)
Put("PanelTemplates_TabResize", function() end)
Put("PanelTemplates_SetNumTabs", function(o, n) o.numTabs = n end)
Put("PanelTemplates_UpdateTabs", function() end)
Put("FauxScrollFrame_Update", function() end)
Put("FauxScrollFrame_GetOffset", function() return 0 end)
Put("FauxScrollFrame_SetOffset", function() end)
Put("PlaySound", function() end)

local frame = CreateFrame("Frame", "OctoStatisticsFrame", cf)
frame:SetAllPoints(cf)
Put("OctoStatisticsFrame", frame)
local art = Tex(frame, nil, "BACKGROUND") art:SetTexture("Interface\\PaperDollInfoFrame\\UI-Character-General-TopLeft")
frame.GetRegions = function() return art end
local div = Tex(frame, "OctoStatisticsDivider", "ARTWORK")
div:SetPoint("TOPLEFT", frame, "TOPLEFT", 135, -76) div:SetWidth(1) div:SetHeight(352)
Str(frame, "OctoStatisticsNoData", 100, "CENTER", 0):Hide()
for _, s in ipairs({ { "OctoStatisticsCategoryScroll", 20 }, { "OctoStatisticsRowScroll", 138 } }) do
  local sc = CreateFrame("ScrollFrame", s[1], frame)
  Put(s[1], sc)
  local bar = CreateFrame("Slider", s[1] .. "ScrollBar", sc)
  bar.GetThumbTexture = function(o) o.thumbtex = o.thumbtex or o:CreateTexture() return o.thumbtex end
  Put(s[1] .. "ScrollBar", bar)
  for _, d in ipairs({ "Up", "Down" }) do
    Put(s[1] .. "ScrollBarScroll" .. d .. "Button", CreateFrame("Button", s[1] .. "ScrollBarScroll" .. d .. "Button", bar))
  end
  sc:Hide()
end
local rawNew = CreateFrame
Put("CreateFrame", function(kind, name, parent, tpl)
  local w = rawNew(kind, name, parent, tpl)
  if name then Put(name, w) end
  if tpl == "OctoStatisticsCategoryTemplate" then
    w:SetWidth(112) w:SetHeight(16)
    Tex(w, name .. "Icon", "ARTWORK"):Hide()
    Str(w, name .. "Label", 93, "LEFT", 17)
    local hl = w:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints(w) hl:Hide()
    w.GetHighlightTexture = function() return hl end
    w.LockHighlight = function() hl:Show() end
    w.UnlockHighlight = function() hl:Hide() end
  elseif tpl == "OctoStatisticsRowTemplate" then
    w:SetWidth(180) w:SetHeight(16)
    local st = Tex(w, name .. "Stripe", "BACKGROUND") st:SetTexture(1, 1, 1, .06) st:SetAllPoints(w)
    Str(w, name .. "Name", 120, "LEFT", 4)
    Str(w, name .. "Value", 50, "RIGHT", -4)
    Str(w, name .. "Head", 176, "LEFT", 2) Str(w, name .. "Sub", 172, "LEFT", 4)
    Tex(w, name .. "Hilite", "OVERLAY"):Hide()
  elseif tpl == "CharacterFrameTabButtonTemplate" then
    Put(name .. "HighlightTexture", w:CreateTexture())
    w.GetTextWidth = function(s) return string.len(s:GetText() or "") * 7 end
  end
  return w
end)
local tabs = {}
for i, t in ipairs({ "Character", "Pet", "Reputation", "Skills", "PvP" }) do
  tabs[i] = CreateFrame("Button", "CharacterFrameTab" .. i, cf)
  tabs[i]:SetText(t) tabs[i]:Show()
end

local fought = 0
Put("OCTOSTATISTICS_TAB", "Stats") Put("OCTOSTATISTICS_SUMMARY", "Summary")
if real then
  dofile(real .. "/OctoStatisticsData.lua")
  dofile(real .. "/OctoStatistics.lua")
  OctoStatistics.EnsureReceiver = function() end
  OctoStatistics.RequestStats = function() end
  OctoStatistics.selected = OctoStatistics.selected or -2
  OctoStatistics.OnLoad(frame)
else
  local OS = { selected = 1, open = 2 }
  Put("OctoStatistics", OS)
  for i = 1, 3 do
    local b = CreateFrame("Button", "OctoStatisticsCategory" .. i, frame, "OctoStatisticsCategoryTemplate")
    CreateFrame("Frame", "OctoStatisticsRow" .. i, frame, "OctoStatisticsRowTemplate")
  end
  OS.UpdateCategories = function()
    for i = 1, 3 do
      local b, icon = _G["OctoStatisticsCategory" .. i], _G["OctoStatisticsCategory" .. i .. "Icon"]
      b.catId, b.hasKids = i, i > 1
      if i > 1 then icon:Show() else icon:Hide() end
    end
  end
  OS.FitCheck = function() fought = fought + 1 end
  OS.tab = CreateFrame("Button", "CharacterFrameTab6", cf, "CharacterFrameTabButtonTemplate")
  OS.tab:SetText("Stats") OS.tab:Show()
  OS.fitter = CreateFrame("Frame", nil, cf)
  OS.fitter:SetScript("OnUpdate", OS.FitCheck)
  cf.numTabs = 6
end
local OS = OctoStatistics
for i = 1, 6 do
  local t = _G["CharacterFrameTab" .. i]
  t.GetTextWidth = function(s) return string.len(s:GetText()) * 7 end
end
local kids = {}
local make = CreateFrame
rawset(_G, "CreateFrame", function(k, n, p, t) local w = make(k, n, p, t) if p == cf then table.insert(kids, w) end return w end)
local good, err = pcall(skin)
rawset(_G, "CreateFrame", make)
ok(good, "the game's Stats tab is skinned" .. (good and "" or (": " .. tostring(err))))
if good then
  ok(not art:GetTexture(), "its old window art is gone")
  ok(OS.tab.backdrop and not OS.fitter:GetScript("OnUpdate"), "its tab is UpsiUI's, and the game no longer sizes the tab row")
  OS.FitCheck()
  ok(fought == 0, "the game's own tab fit does nothing any more")
  local fine, e = pcall(OS.UpdateCategories)
  ok(fine, "the category list paints" .. (fine and "" or (": " .. tostring(e))))
  local signs, bars, icons = 0, 0, 0
  for i = 1, 40 do
    local b = rawget(_G, "OctoStatisticsCategory" .. i)
    if not b then break end
    if b.octoSign:IsShown() then signs = signs + 1 end
    if b.octoBar:IsShown() then bars = bars + 1 end
    if _G["OctoStatisticsCategory" .. i .. "Icon"]:IsShown() then icons = icons + 1 end
  end
  ok(signs > 0 and bars == 1 and icons == 0, "+/- boxes instead of the old signs, one chosen category (" .. signs .. ", " .. bars .. ", " .. icons .. ")")
  Mock.Run(kids[table.getn(kids)], "OnUpdate", .1)
  local sum = 5 * 7
  for i = 1, 6 do sum = sum + _G["CharacterFrameTab" .. i]:GetWidth() end
  -- (22 Dec 2026, Deathanu) another add-on's seventh tab hangs on this one: hanging this one on it is an error in the game
  local t7 = CreateFrame("Button", "CharacterFrameTab7", cf)
  t7:SetText("More") t7:Show()
  t7.GetTextWidth = function() return 28 end
  local on
  local set = OS.tab.SetPoint
  OS.tab.SetPoint = function(s, a, to, b, x, y) on = to return set(s, a, to, b, x, y) end
  cf.numTabs = 7
  kids[table.getn(kids)]:Show()
  Mock.Run(kids[table.getn(kids)], "OnUpdate", .1)
  cf.numTabs = 6
  OS.tab.SetPoint = set
  ok(on == _G.CharacterFrameTab5, "a seventh tab: the Stats tab stays behind the fifth")
  t7:Hide()
  rawset(_G, "CharacterFrameTab7", nil)
  ok(sum <= 344, "six tabs stay inside the window (" .. sum .. ")")
  if real then
    OS.answered = true
    local g, e2 = pcall(OS.Update)
    ok(g, "the game's real page paints with the skin on" .. (g and "" or (": " .. tostring(e2))))
    if Mock.Shot and os.getenv("PFUI_SHOT") then
      local bg = cf:CreateTexture(nil, "BACKGROUND")
      bg:SetTexture(.07, .08, .09, 1)
      bg:SetPoint("TOPLEFT", cf, "TOPLEFT", 10, -10) bg:SetWidth(344) bg:SetHeight(430)
      for i = 1, 6 do
        local t = _G["CharacterFrameTab" .. i]
        if i < 6 then pfUI.api.SkinTab(t) end
        t:ClearAllPoints()
        if i == 1 then t:SetPoint("TOPLEFT", cf, "TOPLEFT", 11, -444) else t:SetPoint("LEFT", _G["CharacterFrameTab" .. (i - 1)], "RIGHT", 7, 0) end
      end
      frame:Show()
      Mock.Shot("gamestats", cf)
    end
  end
end
for k, v in pairs(keep) do rawset(_G, k, v[1]) end
