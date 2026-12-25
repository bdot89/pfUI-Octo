-- UpsiUI: the coffee button in the options window's header (modules/coffee.lua), run by tests\run.lua: its place in every
-- skin, the big mouse-over panel, the box with the link, copying with and without ClassicAPI, silence until clicked.
local ok = octo_ok
local CO, O, X = pfUI.coffee, pfUI.octoui and pfUI.octoui.Options, pfUI.xmas
ok(CO and CO.LINK == "https://buymeacoffee.com/bdot89", "the coffee link is the user's page")
if not CO or not O then return end
local f = io.open(octo_dir .. "/img/octo/coffee.tga", "rb")
local head = f and f:read(18)
if f then f:close() end
ok(head and string.byte(head, 13) == 64 and string.byte(head, 15) == 64 and string.byte(head, 17) == 32, "coffee.tga is 64 x 64, 32 bit")
pfUI.gui:Show()
local b = CO.button
ok(b and b:IsShown() and b:GetWidth() == 22 and CO.beside == X.cog, "coffee button left of the cog")
if not b then return end

local store = pfUI.octoui.Store()
local was, bad = store.skin, ""
for key, def in pairs(X.SKINS) do
  store.skin = key
  pfUI.octoui.W.ApplyLive()
  local p = b.points and b.points[1] or b.point
  local want = X.Def().cog and -24 or -8
  if not (p and p[2] == X.cog and p[1] == "RIGHT" and p[3] == "LEFT" and p[4] == want) then bad = bad .. " " .. tostring(key) end
end
store.skin = was
pfUI.octoui.W.ApplyLive()
ok(bad == "", "coffee button clear of the cog in every skin" .. bad)

ok(not CO.box or not CO.box:IsShown(), "no coffee box by itself")
Mock.Run(b, "OnEnter")
local all = ""
for _, fs in ipairs(CO.hover.lines) do all = all .. fs:GetText() .. "/" end
ok(CO.hover:IsShown() and all == "Support our projects!/Support your future!/Highly active!/Fast response to requests!/Even faster bug fixing!/"
  .. "About " .. CO.HOURS .. " hours of work since " .. CO.SINCE .. "/Active and replying all day/Look at our page for future projects!/UpsiUI is free and stays free./Click if you would like to support it./", "mouse over shows the big panel")
Mock.Run(b, "OnLeave")
ok(not CO.hover:IsShown(), "the panel goes with the mouse")
Mock.Run(b, "OnEnter")
Mock.Run(b, "OnClick")
ok(CO.box:IsShown() and not CO.hover:IsShown() and CO.box.link:GetText() == CO.LINK, "a click swaps it for the box with the link")
Mock.Run(b, "OnEnter")
ok(not CO.hover:IsShown(), "no panel over the open box")
CO.box.link:SetText("typed over")
Mock.Run(CO.box.link, "OnTextChanged")
ok(CO.box.link:GetText() == CO.LINK, "the link cannot be typed over")

local lc = pfUI.api.libclient
local copy, got, plain = lc.Copy
lc.Copy = function(t, p) got, plain = t, p return true end
Mock.Run(CO.box.copy, "OnClick")
ok(got == CO.LINK and plain == true and string.find(CO.box.said:GetText(), "Copied", 1, true), "Copy link puts it on the clipboard and says so")
lc.Copy = function() end
Mock.Run(CO.box.copy, "OnClick")
ok(string.find(CO.box.said:GetText(), "Ctrl+C", 1, true), "without ClassicAPI: marked, press Ctrl+C")
lc.Copy = copy
ok(CO.box.link:GetWidth() >= 300, "the link's box is wide enough for the whole address")

-- when the maker is around, in the player's own clock
local rawdate = _G.date
local function At(utc, mine, month) _G.date = function(f) return f == "%H:%M" and mine or f == "!%H:%M" and utc or f == "!%m" and month or "?" end return CO.Active() end
local bad2 = ""
for _, c in ipairs({
  { "19:30", "19:30", "12", "Active and replying all day, most of all 20:00 - 00:00", false }, { "20:00", "20:00", "12", "Active and replying all day, most of all 20:00 - 00:00", true },
  { "23:59", "00:59", "12", "Active and replying all day, most of all 21:00 - 01:00", true }, { "00:00", "01:00", "12", "Active and replying all day, most of all 21:00 - 01:00", false },
  { "21:00", "16:00", "01", "Active and replying all day, most of all 15:00 - 19:00", true }, { "19:30", "21:30", "07", "Active and replying all day, most of all 21:00 - 01:00", true },
  { "10:00", "15:30", "11", "Active and replying all day, most of all 01:30 - 05:30", false },
}) do
  local text, on = At(c[1], c[2], c[3])
  if text ~= c[4] or (on and true or false) ~= c[5] then bad2 = bad2 .. " | " .. c[1] .. "/" .. c[2] .. " " .. tostring(text) end
end
_G.date = rawdate
ok(bad2 == "", "active hours in the player's own clock, winter and summer" .. bad2)
Mock.Run(CO.box.link, "OnEscapePressed")
ok(not CO.box:IsShown(), "Escape closes the box")
Mock.Run(b, "OnClick")
Mock.Run(b, "OnClick")
ok(not CO.box:IsShown(), "a second click closes it")
pfUI.gui:Hide()
