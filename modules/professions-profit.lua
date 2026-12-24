if UpsiUI_Skip then return end pfUI:RegisterModule("professions-profit", "vanilla", function ()
  -- pfUI Octo :: what a craft costs against what it sells for (25 Nov 2026, Wolfahrt on Discord: "the total price of comp
  -- VS the selling price of the crafted item (and raw gold difference). Even better: to also classify crafts by this added
  -- raw gold difference"). Prices from pfUI's auction house (AH.Value: the usual buyout each, from every search and scan
  -- you or your guild made), else the vendor's price (pfSellData "sell,buy": reagents a vendor sells cost its buy price;
  -- a crafted item nobody has seen on the auction house is worth its vendor sell price). In the profession windows:
  --   the picked recipe   "Cost 1g 20s   Sells 2g 50s   Profit +1g 30s" under its "Requires" line
  --   every recipe row    the profit (green / red) at the row's right end, so the best crafts stand out
  -- Enchants make no item: cost only. Nothing known = left out, never a guess. C.charframe.profit ("1").
  local PO = pfUI.professionsOcto
  if not PO then return end
  local PP = {}
  pfUI.professionsProfit = PP
  local function On() return C.charframe.prof ~= "0" and C.charframe.profit ~= "0" end
  local function AH() return pfUI.auction end

  -- the two windows' calls
  local T, Cr = PO.KINDS.TradeSkill, PO.KINDS.Craft
  T.itemLink = function(i) return GetTradeSkillItemLink and GetTradeSkillItemLink(i) end
  T.numReagents = function(i) return GetTradeSkillNumReagents and GetTradeSkillNumReagents(i) or 0 end
  T.reagent = function(i, r)
    local _, _, count = GetTradeSkillReagentInfo(i, r)
    return GetTradeSkillReagentItemLink and GetTradeSkillReagentItemLink(i, r), count
  end
  T.made = function(i)
    if not GetTradeSkillNumMade then return 1 end
    local lo, hi = GetTradeSkillNumMade(i)
    lo, hi = tonumber(lo) or 1, tonumber(hi) or tonumber(lo) or 1
    return (lo + hi) / 2
  end
  T.selected = function() return GetTradeSkillSelectionIndex and GetTradeSkillSelectionIndex() end
  T.headLines = { "TradeSkillSkillName", "TradeSkillRequirementLabel", "TradeSkillRequirementText", "TradeSkillSkillCooldown",
    "TradeSkillDescription" }
  T.reagentLabel = "TradeSkillReagentLabel"
  Cr.itemLink = function(i) return GetCraftItemLink and GetCraftItemLink(i) end
  Cr.numReagents = function(i) return GetCraftNumReagents and GetCraftNumReagents(i) or 0 end
  Cr.reagent = function(i, r)
    local _, _, count = GetCraftReagentInfo(i, r)
    return GetCraftReagentItemLink and GetCraftReagentItemLink(i, r), count
  end
  Cr.made = function() return 1 end
  Cr.selected = function() return GetCraftSelectionIndex and GetCraftSelectionIndex() end
  Cr.headLines = { "CraftName", "CraftRequirementsLabel", "CraftRequirements", "CraftCost", "CraftDescription" }
  Cr.reagentLabel = "CraftReagentLabel"

  -- one item's price each: the auction house's usual price, else the vendor's (buy for a reagent, sell for a product)
  function PP.Price(link, buying)
    local ah = AH()
    if not ah or not ah.ItemKey then return nil end
    local key = ah.ItemKey(link)
    if not key then return nil end
    local v = ah.Value and ah.Value(key)
    if v and v > 0 then return v, "ah" end
    local _, _, id = string.find(key, "^(%d+)")
    local data = rawget(_G, "pfSellData")
    local line = id and type(data) == "table" and data[tonumber(id)]
    if type(line) == "string" then
      local _, _, sell, buy = string.find(line, "^(%-?%d+),?(%-?%d*)")
      sell, buy = tonumber(sell), tonumber(buy)
      -- (only for reagents a vendor really sells: every item has a buy price in the table)
      local db = rawget(_G, "pfDB")
      local d = type(db) == "table" and db.items and db.items.data and db.items.data[tonumber(id)]
      local sold = not (type(db) == "table" and db.items and db.items.data) or (type(d) == "table" and d.V)
      if buying and sold and buy and buy > 0 then return buy, "vendor" end
      if not buying and sell and sell > 0 then return sell, "vendor" end
    end
    return nil
  end

  -- { cost, value, profit, missing (reagents without a price), enchant (makes no item) } for recipe line i
  function PP.Craft(k, i)
    if not k.numReagents then return nil end
    local cost, missing = 0, 0
    for r = 1, k.numReagents(i) do
      local link, count = k.reagent(i, r)
      local each = link and PP.Price(link, true)
      if each then cost = cost + each * (tonumber(count) or 1) else missing = missing + 1 end
    end
    local out = { cost = cost, missing = missing }
    local link = k.itemLink(i)
    if not link or not string.find(link, "item:%d+") then
      out.enchant = true
      return out
    end
    local each, from = PP.Price(link, false)
    if each then
      out.value = each * k.made(i)
      out.from = from
      if missing == 0 then out.profit = out.value - cost end
    end
    return out
  end

  -- "1g 20s" short; signed when asked
  function PP.Short(c, signed)
    c = math.floor((tonumber(c) or 0) + .5)
    local sign = ""
    if signed then sign = c < 0 and "-" or "+" end
    c = math.abs(c)
    local g, s, cu = math.floor(c / 10000), math.floor(math.mod(c, 10000) / 100), math.mod(c, 100)
    local t
    if g > 0 then t = g .. "g" .. (s > 0 and (" " .. s .. "s") or "")
    elseif s > 0 then t = s .. "s" .. (cu > 0 and (" " .. cu .. "c") or "")
    else t = cu .. "c" end
    return sign .. t
  end

  -- the picked recipe's line
  -- (4 Dec 2026, user with Enchanting: "the cost is under neath ... make sure no overlaps are happening anywhere") it hung
  -- under one fixed line (Craft has no "CraftRequirementsLabel", so under the name) and sat on "Requires: <tool>". Now it
  -- goes under the LOWEST shown line of the recipe's head (name, requires, cost, description), and the reagents label -
  -- with the reagents hanging from it - moves down under it when it would touch, back to its own place when hidden.
  function PP.Blocked(k)
    local reagent = k.reagentLabel and _G[k.reagentLabel]
    if reagent and reagent.octoHome then
      reagent:ClearAllPoints()
      local h = reagent.octoHome
      reagent:SetPoint(h[1], h[2], h[3], h[4], h[5])
      reagent.octoMoved = nil
    end
  end
  function PP.Detail(k)
    local f = _G[k.frame]
    if not f or not f.octoProf then return end
    local name = _G[k.headLines[1]]
    if not name then return end
    if not f.octoProfit then
      local fs = (name:GetParent() or f):CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
      fs:SetJustifyH("LEFT")
      f.octoProfit = fs
    end
    local fs = f.octoProfit
    local i = k.selected()
    if not On() or not i or i < 1 or (k.info and k.info(i) == "header") then fs:Hide() PP.Blocked(k) return end
    local c = PP.Craft(k, i)
    if not c then fs:Hide() PP.Blocked(k) return end

    -- the lowest shown line of the head
    -- (a long "Requires: Blacksmith Hammer, Arclight Spanner, Anvil" wraps past its box's height: the box's bottom is not
    -- the text's - count the wrapped lines from the text's width as well, and take the lower)
    local function Bottom(r)
      local b, top = r:GetBottom(), r:GetTop()
      local w, sw = r.GetWidth and r:GetWidth(), r.GetStringWidth and r:GetStringWidth()
      if top and w and sw and w > 1 then
        local _, size = r:GetFont()
        local lines = math.ceil(sw / w)
        local est = top - lines * ((tonumber(size) or 12) + 2)
        if not b or est < b then b = est end
      end
      return b
    end
    local low, lowB = name, Bottom(name)
    for n = 2, table.getn(k.headLines) do
      local r = _G[k.headLines[n]]
      local t = r and r.IsShown and r:IsShown() and r.GetText and r:GetText()
      local b = t and string.find(t, "%S") and Bottom(r)
      if b and lowB and b < lowB then low, lowB = r, b end
    end
    local nameB = name:GetBottom()
    fs:ClearAllPoints()
    if lowB and nameB then
      fs:SetPoint("TOPLEFT", name, "BOTTOMLEFT", 0, (lowB - nameB) - 4)
    else
      fs:SetPoint("TOPLEFT", low, "BOTTOMLEFT", 0, -4)
    end
    local parts = {}
    table.insert(parts, "|cffaaaaaaCost|r " .. (c.missing > 0 and ("|cff888888?|r") or PP.Short(c.cost)))
    if c.value then table.insert(parts, "|cffaaaaaaSells|r " .. PP.Short(c.value) .. (c.from == "vendor" and " |cff888888(vendor)|r" or "")) end
    if c.profit then
      table.insert(parts, "|cffaaaaaaProfit|r " .. (c.profit >= 0 and "|cff55ff55" or "|cffff5a4a") .. PP.Short(c.profit, true) .. "|r")
    end
    fs:SetText(table.concat(parts, "    "))
    fs:Show()

    -- the reagents label (and the reagents under it) moves down when it would touch the line
    -- (5 Dec 2026, Lobo: "this square area moves around every 15s or so, it just like jumps up ... and then goes back".
    -- It was put home and then measured with GetTop - but a frame moved this very call still reports where it WAS until
    -- the next redraw, so every other window refresh read the moved spot, saw no overlap and left it home: up, down, up.
    -- Now where home is gets worked out from its anchor frame, which we never move, and it is only moved on a change.)
    local reagent = k.reagentLabel and _G[k.reagentLabel]
    if reagent and reagent.GetPoint then
      if not reagent.octoHome then
        local p1, rel, p2, x, y = reagent:GetPoint(1)
        if p1 then reagent.octoHome = { p1, rel, p2, x or 0, y or 0 } end
      end
      local top = PP.HomeTop(reagent)
      local fsB = lowB and (lowB - 4 - (fs:GetHeight() or 12))
      local move = top and fsB and top > fsB - 4 and true or false
      if move and not reagent.octoMoved then
        reagent:ClearAllPoints()
        reagent:SetPoint("TOPLEFT", fs, "BOTTOMLEFT", 0, -10)
        reagent.octoMoved = true
      elseif not move and reagent.octoMoved then
        PP.Blocked(k)
      end
    end
  end

  -- the reagents label's top at its own (home) place, from the frame it hangs on - never from its own rect, which is stale
  -- for a frame right after it moved. Nil when that cannot be told (then it stays where it is).
  function PP.HomeTop(reagent)
    local h = reagent.octoHome
    if not h then return nil end
    local p1, rel, p2, y = h[1], h[2], h[3], h[5]
    if type(rel) == "string" then rel = _G[rel] end
    if not rel or not rel.GetTop then return nil end
    local relY
    if string.find(p2, "TOP") then relY = rel:GetTop()
    elseif string.find(p2, "BOTTOM") then relY = rel:GetBottom()
    else
      local t, b = rel:GetTop(), rel:GetBottom()
      relY = t and b and (t + b) / 2
    end
    if not relY then return nil end
    local hgt = reagent:GetHeight() or 0
    local at = relY + (y or 0)
    if string.find(p1, "TOP") then return at end
    if string.find(p1, "BOTTOM") then return at + hgt end
    return at + hgt / 2
  end

  -- every shown recipe row: its profit at the right end
  function PP.Rows(k)
    for idx = 1, (_G[k.displayed] or 0) do
      local b = _G[k.row .. idx]
      if b then
        if not b.octoProfit then
          b.octoProfit = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
          b.octoProfit:SetPoint("RIGHT", b, "RIGHT", -4, 0)
          b.octoProfit:SetJustifyH("RIGHT")
        end
        local id = b:GetID()
        local show
        if On() and b:IsShown() and id and id > 0 and k.info and k.info(id) ~= "header" then
          local c = PP.Craft(k, id)
          if c and c.profit then
            b.octoProfit:SetText((c.profit >= 0 and "|cff55ff55" or "|cffff5a4a") .. PP.Short(c.profit, true) .. "|r")
            show = true
          end
        end
        if show then b.octoProfit:Show() else b.octoProfit:Hide() end
      end
    end
  end

  for _, kk in pairs(PO.KINDS) do
    local k = kk
    local function Hook()
      local f = _G[k.frame]
      if not f or f.octoProfitHook then return end
      f.octoProfitHook = true
      if hooksecurefunc and _G[k.update] then
        hooksecurefunc(k.update, (PO.Later or PO.Guard)("craft profit " .. k.frame, function() PP.Rows(k) PP.Detail(k) end))
      end
    end
    if HookAddonOrVariable then HookAddonOrVariable(k.addon, Hook) else Hook() end
  end
end)
