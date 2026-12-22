-- pfUI Octo: typing in "Find a setting" builds every page hidden; nothing of those pages may stay on screen
-- (5 Dec 2026, Andayko on Discord: "this happens every time when i type something in find a setting bar" - previews,
-- layout boxes and buttons of many pages drawn over the window). Run last by tests\run.lua.
-- The mock works out visibility from the parents every time, the 1.12 client does not: a frame moved into a hidden
-- page stays drawn, and previews kept above the page are hidden by the page's OnHide, which a page that was never
-- shown never fires. So the check here: a page with such a preview, built by the search, must have put it away.
local ok = octo_ok
local O = pfUI.octoui and pfUI.octoui.Options
if not (O and pfUI.gui) then return end

local before = {}
for _, f in ipairs(Mock.frames) do before[f] = true end

-- a page whose preview lives on UIParent and follows the page's OnShow / OnHide (as the unit frame, nameplate,
-- tooltip and layout previews do)
local preview
O.BUILD.zzsearchleak = function(p)
  preview = CreateFrame("Frame", nil, UIParent)
  preview:Show()
  p.frame:SetScript("OnShow", function() preview:Show() end)
  p.frame:SetScript("OnHide", function() preview:Hide() end)
end

pfUI.gui:Show()
O:Open()
O.allBuilt = nil
for _, p in pairs(O.pages) do p.frame:Hide() end
O.pages = {}
-- (22 Dec 2026: a search builds no page any more; without the shipped list it still builds them all)
O.FreeSearch()
local shipped = pfUI.octoSearchIndex
pfUI.octoSearchIndex = nil
O:Search("font")

ok(preview and not preview:IsShown(), "Find a setting: a preview kept above its page is put away when the search builds the page")
local shown = {}
for key, p in pairs(O.pages) do if p.frame:IsShown() then table.insert(shown, key) end end
ok(table.getn(shown) == 0, "Find a setting: only the results page is shown (" .. table.concat(shown, ", ") .. ")")

-- the real culprit: each page's preview strip (W.Pin) lives on the shared page panel and is hidden by its page's
-- watcher OnHide; pages the search built never fired it, so every page's strip stayed on the panel
local pins = 0
for _, f in ipairs(Mock.frames) do if f.octoPinned and f:IsVisible() then pins = pins + 1 end end
ok(pins == 0, "Find a setting: no page's preview strip stays on the page panel (" .. pins .. " shown)")

-- nothing new from those pages left visible (parentless helper frames - timers - aside)
local function Under(f, root)
  local w = f
  while w do
    if w == root then return true end
    w = w._parent
  end
end
local sp = O.searchPage and O.searchPage.frame
local leaks = {}
for _, f in ipairs(Mock.frames) do
  if not before[f] and f._parent and f ~= preview and f:IsVisible() and not (sp and Under(f, sp)) then
    for key, p in pairs(O.pages) do if Under(f, p.frame) then table.insert(leaks, key) end end
  end
end
ok(table.getn(leaks) == 0, "Find a setting: no frame of the pages it builds stays on screen (" .. table.concat(leaks, ", ") .. ")")

O:Search("")
O.BUILD.zzsearchleak = nil
O.FreeSearch()
pfUI.octoSearchIndex = shipped
if O.pages.zzsearchleak then O.pages.zzsearchleak.frame:Hide() O.pages.zzsearchleak = nil end
pfUI.gui:Hide()
