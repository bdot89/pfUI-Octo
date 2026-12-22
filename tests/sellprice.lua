-- pfUI Octo: the sell price in a tooltip that is redrawn all the time (22 Dec 2026, Morlitanan: coins missing on gear, then
-- flashing), modules\sellvalue.lua. The tooltip here behaves like the game's: a bag button writes it again five times a
-- second (SetOwner empties and hides it, SetBagItem fills and shows it), and an older Tmog reads all lines, empties it with
-- SetText and writes them again with "Not collected" as the second. Every drawn frame must have the coins on their line.
-- Run by tests\run.lua.
local ok = octo_ok
local SV, V = pfUI.sellprice, pfUI_config.tooltip.vendor
local tip, lt = _G.GameTooltip, pfUI.api.libtooltip
ok(SV and SV.rows and SV.Hook and SV.Look, "sell price: hooks there")
if not (SV and SV.rows) then return end

local keep, keepV = {}, {}
local NAMES = { "AddLine", "SetText", "NumLines", "Show", "Hide", "IsShown", "SetOwner", "SetBagItem", "SetMinimumWidth", "GetWidth" }
for _, k in ipairs(NAMES) do keep[k] = rawget(tip, k) end
for _, k in ipairs({ "show", "style", "label", "showalways" }) do keepV[k] = V[k] end
local l1, l2, l3, data, merch = lt.GetItemLink, lt.GetItemID, lt.GetItemCount, pfSellData[999901], MerchantFrame:IsShown()
local gettime = _G.GetTime
MerchantFrame:Hide()
V.show, V.style, V.label, V.showalways = "1", "coins", "0", "0"
pfSellData[999901] = "751,3759"
lt.GetItemLink = function() return "x" end
lt.GetItemID = function() return 999901 end
lt.GetItemCount = function() return 1 end

local T_SELL, T_BUY = pfUI.env.T["Sell"], pfUI.env.T["Buy"]
-- the game's tooltip
local n, shown, money = 0, false, nil
for i = 1, 30 do
  if not rawget(_G, "GameTooltipTextLeft" .. i) then _G["GameTooltipTextLeft" .. i] = tip:CreateFontString("GameTooltipTextLeft" .. i) end
end
local function Left(i) return _G["GameTooltipTextLeft" .. i] end
local function Cleared()
  n = 0
  local was = _G.this
  _G.this = tip
  GameTooltip_ClearMoney()
  _G.this = was
end
tip.NumLines = function() return n end
tip.IsShown = function() return shown end
tip.GetWidth = function() return 300 end
tip.SetMinimumWidth = function() end
tip.AddLine = function(_, t) n = n + 1 Left(n):SetText(t) end
tip.SetText = function(_, t) Cleared() n = 1 Left(1):SetText(t) shown = true end
tip.Show = function() if not shown then shown = true pfUI.sellvalue:GetScript("OnShow")() end end
tip.Hide = function() shown = false end
tip.SetOwner = function() Cleared() shown = false end
local item = { "Long-barreled Musket", "Gun", "14 - 27 Damage", "Requires Level 28" }
local function Game(self)
  Cleared()
  for i = 1, table.getn(item) do tip:AddLine(item[i]) end
  if money then SetTooltipMoney(tip, money) end
  tip:Show()
  return 1, 2
end
-- an older Tmog: everything out and in again, one line of its own in between, one behind
local function Tmog(theirs)
  return function(self, bag, slot)
    local a, b = theirs(self, bag, slot)
    local copy = {}
    for i = 1, tip:NumLines() do copy[i] = Left(i):GetText() end
    tip:SetText(copy[1])
    tip:AddLine("Not collected")
    for i = 2, table.getn(copy) do tip:AddLine(copy[i]) end
    tip:AddLine("Non-unique appearance")
    tip:Show()
    return a, b
  end
end

-- what is on the screen now: how many price rows, and are they on their own line
local function Seen()
  local count, right = 0, true
  for _, r in ipairs(SV.rows[tip] or {}) do
    if r:IsShown() then
      count = count + 1
      local at
      for i = 1, n do if string.find(Left(i):GetText() or "", r.mark, 1, true) then at = Left(i) end end
      if r.at ~= at or not at then right = false end
    end
  end
  return count, right
end

-- hover an item for some frames; the button writes the tooltip again every 12th frame, before or after our own look
-- (the game does not say which comes first)
local now, moves = 5000, 0
_G.GetTime = function() return now end
local function Hover(frames, early)
  local bad, worst = 0, ""
  local function Draw() tip:SetOwner() tip:SetBagItem(0, 1) end
  Draw()
  if SV.watch:IsShown() then SV.Look() end
  for f = 1, frames do
    now = now + .016
    if early and math.mod(f, 12) == 0 then Draw() end
    if SV.watch:IsShown() then SV.Look() end
    if not early and math.mod(f, 12) == 0 then Draw() end
    local count, right = Seen()
    if count ~= 1 or not right then bad = bad + 1 worst = "frame " .. f .. ": " .. count .. " rows" .. (right and "" or ", wrong line") end
  end
  return bad, worst
end

for _, how in ipairs({ "plain", "tmog before us", "tmog after us" }) do
  tip.SetBagItem = Game
  if how == "tmog before us" then tip.SetBagItem = Tmog(tip.SetBagItem) end
  SV.Hook(tip, { "SetBagItem" })
  if how == "tmog after us" then tip.SetBagItem = Tmog(tip.SetBagItem) end
  for _, at in ipairs({ "bags", "vendor" }) do
    if at == "vendor" then MerchantFrame:Show() money = 751 else MerchantFrame:Hide() money = nil end
    for _, early in ipairs({ true, false }) do
      local bad, worst = Hover(120, early)
      ok(bad == 0, "coins stand still: " .. how .. ", " .. at .. (early and ", redrawn first" or ", redrawn last") .. " (" .. bad .. " of 120 frames bad; " .. worst .. ")")
    end
  end
  money = nil
  MerchantFrame:Hide()
  local a, b = tip:SetBagItem(0, 1)
  ok(a == 1 and b == 2, "the game's own answers come through: " .. how)
  -- nothing is drawn again while the same item stays: that is what flashed
  Hover(12, false)
  local r
  for _, o in ipairs(SV.rows[tip]) do if o:IsShown() then r = o end end
  local touched, sp, hd, sh = 0, r.SetPoint, r.Hide, r.Show
  r.SetPoint = function(a1, a2, a3, a4, a5, a6) touched = touched + 1 return sp(a1, a2, a3, a4, a5, a6) end
  r.Hide = function(s) touched = touched + 1 return hd(s) end
  for f = 1, 60 do
    now = now + .016
    if SV.watch:IsShown() then SV.Look() end
    if math.mod(f, 12) == 0 then tip:SetOwner() tip:SetBagItem(0, 1) end
  end
  r.SetPoint, r.Hide = sp, hd
  ok(touched == 0, "the same item written again: its coins are not touched (" .. touched .. ", " .. how .. ")")
  ok(table.getn(SV.rows[tip]) <= 4, "and no pile of rows (" .. table.getn(SV.rows[tip]) .. ")")
end

-- another tooltip: no coins stay behind
tip:SetOwner()
tip:SetText("A wolf")
for _ = 1, 3 do if SV.watch:IsShown() then SV.Look() end end
ok(Seen() == 0 and not SV.watch:IsShown(), "another tooltip: no coins left, nothing keeps looking")
-- (22 Dec 2026, Lo5t1ncyb3r, Deathanu) the clock runs on while a tooltip is filled, and add-ons write their lines before or
-- behind: each price once, always on the same line, as coins and as letters
do
  local tick = 0
  _G.GetTime = function() tick = tick + .001 return now + tick end
  V.showalways = "1"
  for _, style in ipairs({ "coins", "text" }) do
    V.style = style
    tip.SetBagItem = Game
    SV.Hook(tip, { "SetBagItem" })
    local inner = tip.SetBagItem
    tip.SetBagItem = function(self, a, b) local r = inner(self, a, b) tip:AddLine("Pathfinder") tip:Hide() tip:Show() return r end
    tip:SetOwner()
    tip:SetBagItem(0, 1)
    local prices, at = 0, 0
    for i = 1, n do
      local s = Left(i):GetText() or ""
      if string.find(s, T_SELL .. ":", 1, true) or string.find(s, T_BUY .. ":", 1, true) then prices = prices + 1 at = i end
    end
    ok(prices == 2 and at == table.getn(item) + 2, "Sell and Buy once each while the clock runs, " .. style .. " (" .. prices .. " lines, last on " .. at .. ")")
    for _ = 1, 3 do if SV.watch:IsShown() then SV.Look() end end
  end
  V.style, V.showalways = "coins", "0"
  _G.GetTime = function() return now end
end
-- an error in another add-on's part does not switch prices off for good
tip.SetBagItem = function() error("theirs") end
SV.Hook(tip, { "SetBagItem" })
pcall(tip.SetBagItem, tip, 0, 1)
now = now + 1
if SV.watch:IsShown() then SV.Look() end
tip.SetBagItem = Game
tip:SetOwner()
tip:SetBagItem(0, 1)
ok(Seen() == 1, "an error of another add-on: the next tooltip has its price")

tip:SetOwner()
for _ = 1, 3 do SV.Look() end
for _, k in ipairs(NAMES) do rawset(tip, k, keep[k]) end
for k, v in pairs(keepV) do V[k] = v end
lt.GetItemLink, lt.GetItemID, lt.GetItemCount = l1, l2, l3
pfSellData[999901] = data
_G.GetTime = gettime
if merch then MerchantFrame:Show() else MerchantFrame:Hide() end
