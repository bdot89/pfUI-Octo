pfUI:RegisterModule("sellvalue", "vanilla:tbc", function ()
  -- The price in item tooltips. (22 Dec 2026, Morlitanan: "I really like and want the coins look ... bring back coins at
  -- all times ... just with UI font", no "big empty spacing"; user: "make them able to edit it also") One drawing for all
  -- of it: bags, links and the game's own row at a merchant (SetTooltipMoney), in the tooltip's own font.
  -- C.tooltip.vendor: show 1 | shift | vendor, style coins | text, label, coinsize, color, showalways (the Buy price too).
  -- The Tooltip page's preview draws with SV.Write as well.
  local SV = {}
  pfUI.sellprice = SV
  local rows = {} -- [tooltip] = { row, ... }
  local function CV() return C.tooltip.vendor end

  local function Line(frame)
    if frame.L then return frame.L[frame:NumLines()] end -- (the options page's sample)
    local name = frame:GetName()
    return name and _G[name .. "TextLeft" .. frame:NumLines()]
  end

  -- one more number with its coin (0 gold, 1 silver, 2 copper), or grey text, at the end of a row
  local function Put(r, text, coin, x)
    r.n = r.n + 1
    local fs, icon = r.texts[r.n], r.coins[r.n]
    if not fs then
      fs = r:CreateFontString(nil, "OVERLAY", "GameTooltipText")
      icon = r:CreateTexture(nil, "OVERLAY")
      icon:SetTexture("Interface\\MoneyFrame\\UI-MoneyIcons")
      r.texts[r.n], r.coins[r.n] = fs, icon
    end
    if GameTooltipText then fs:SetFontObject(GameTooltipText) end
    fs:SetText(text)
    fs:ClearAllPoints()
    fs:SetPoint("LEFT", r, "LEFT", x, 0)
    fs:Show()
    x = x + math.ceil(fs:GetStringWidth() or 0)
    if not coin then
      fs:SetTextColor(.55, .55, .55)
      icon:Hide()
      return x
    end
    local size = tonumber(CV().coinsize) or 13
    local cr, cg, cb = GetStringColor(CV().color)
    fs:SetTextColor(tonumber(cr) or 1, tonumber(cg) or 1, tonumber(cb) or 1)
    icon:SetWidth(size)
    icon:SetHeight(size)
    icon:SetTexCoord(coin * .25, coin * .25 + .25, 0, 1)
    icon:ClearAllPoints()
    icon:SetPoint("LEFT", r, "LEFT", x + 1, 0)
    icon:Show()
    return x + 1 + size
  end

  local function Coins(r, money, x)
    local g, s, c = math.floor(money / 10000), math.floor(mod(money, 10000) / 100), mod(money, 100)
    local start = x
    if g > 0 then x = Put(r, g, 0, x) + 4 end
    if s > 0 then x = Put(r, s, 1, x) + 4 end
    if c > 0 or x == start then x = Put(r, c, 2, x) + 4 end
    return x - 4
  end

  -- (22 Dec 2026, Morlitanan: no price on armor and weapons) transmog add-ons empty the tooltip and write every line
  -- again with their own in between; the text came back, the coins did not. Each price line carries a mark in its
  -- text (a colour code nobody sees), and for two frames after a change the coins look for their line.
  local watch = CreateFrame("Frame")
  watch:Hide()
  SV.watch = watch
  local serial = 0

  function SV.Clear(frame)
    if not rows[frame] then return end
    for _, r in ipairs(rows[frame]) do
      if r.used then r.look = 2 watch:Show() end
      r.used = nil
      r:Hide()
    end
  end

  -- Sell and Buy start their amounts at the same place; the tooltip is at least as wide as its rows
  local function Place(frame)
    local at, need = 0, 0
    for _, o in ipairs(rows[frame]) do if o.used and o.label > at then at = o.label end end
    for _, o in ipairs(rows[frame]) do
      if o.used then
        local x = o.label > 0 and at or 0
        o:ClearAllPoints()
        o:SetPoint("LEFT", o.line, "LEFT", x, 0)
        o:Show()
        if x + o.wide > need then need = x + o.wide end
      end
    end
    frame.pfPriceWidth = need
    if frame.SetMinimumWidth then frame:SetMinimumWidth(need) end
    return need
  end

  local function Find(frame, mark)
    local name = frame:GetName()
    for i = 1, frame:NumLines() or 0 do
      local line = frame.L and frame.L[i] or name and _G[name .. "TextLeft" .. i]
      local text = line and line:GetText()
      if text and string.find(text, mark, 1, true) then return line end
    end
  end

  function SV.Look()
    local more
    for frame, list in pairs(rows) do
      local moved
      for _, r in ipairs(list) do
        if r.look then
          r.look = r.look > 1 and r.look - 1 or nil
          more = more or r.look
          local line = Find(frame, r.mark)
          if line and (not r.used or line ~= r.line) then
            r.used, r.line, moved = true, line, true
          elseif not line and r.used then
            r.used = nil
            r:Hide()
          end
        end
      end
      if moved then
        local need = Place(frame)
        -- (the game widens a tooltip only in Show; not again and again, the other add-on may answer to it)
        if frame:IsShown() and need + 20 > (frame:GetWidth() or 0) and (frame.pfPriceShows or 0) < 3 then
          frame.pfPriceShows = (frame.pfPriceShows or 0) + 1
          frame:Show()
        end
      end
    end
    if not more then watch:Hide() end
  end
  watch:SetScript("OnUpdate", SV.Look)

  -- the line the first price stands on
  function SV.LineOf(frame)
    for _, r in ipairs(rows[frame] or {}) do if r.used then return r.line end end
  end

  function SV.Used(frame)
    for _, r in ipairs(rows[frame] or {}) do if r.used then return true end end
    return false
  end

  -- a price as one more line of a tooltip: label ("Sell" / nil), the whole price, the price of one (or nil)
  function SV.Write(frame, label, money, each)
    money = tonumber(money) or 0
    if CV().style == "text" then
      frame:AddLine((label and (label .. ": ") or "") .. CreateGoldString(money)
        .. (each and ("|cff8c8c8c (|r" .. CreateGoldString(each) .. "|cff8c8c8c " .. T["each"] .. ")|r") or ""), 1, 1, 1)
      return
    end
    serial = mod(serial, 60000) + 1
    local mark = string.format("|cff%06x|r", serial)
    frame:AddLine(mark .. (label and (label .. ":") or " "), 1, 1, 1)
    local line = Line(frame)
    if not line then return end
    if not rows[frame] then rows[frame] = {} end
    local r
    for _, o in ipairs(rows[frame]) do if not o.used and not o.look and not r then r = o end end
    if not r then
      r = CreateFrame("Frame", nil, frame)
      r:SetWidth(1)
      r:SetHeight(13)
      r.n, r.texts, r.coins = 0, {}, {}
      table.insert(rows[frame], r)
    end
    for i = 1, table.getn(r.texts) do r.texts[i]:Hide() r.coins[i]:Hide() end
    r.n, r.used, r.line, r.mark, r.look = 0, true, line, mark, 2
    frame.pfPriceShows = 0
    watch:Show()
    r.label = label and (math.ceil(line:GetStringWidth() or 0) + 5) or 0
    r.wide = Coins(r, money, 0)
    if each then
      r.wide = Put(r, "(", nil, r.wide + 7)
      r.wide = Coins(r, each, r.wide)
      r.wide = Put(r, T["each"] .. ")", nil, r.wide + 4)
    end
    Place(frame)
  end

  -- the game's own price rows (a merchant's prices for your items, repair costs) drawn the same way
  local OURS = {}
  for _, n in ipairs({ "GameTooltip", "ItemRefTooltip" }) do if _G[n] then OURS[_G[n]] = true end end
  local gameMoney, gameClear = _G.SetTooltipMoney, _G.GameTooltip_ClearMoney
  _G.SetTooltipMoney = function(frame, money, a, b, c)
    if not OURS[frame] then
      if gameMoney then return gameMoney(frame, money, a, b, c) end
      return
    end
    local sells = MerchantFrame and MerchantFrame:IsShown() and not (InRepairMode and InRepairMode())
      and frame == GameTooltip and libtooltip:GetItemLink()
    -- (with the Buy price shown too, AddVendorPrices writes both)
    if sells and SV.Both() and pfSellData[libtooltip:GetItemID()] then return end
    SV.Write(frame, sells and CV().label == "1" and T["Sell"] or nil, money)
  end
  _G.GameTooltip_ClearMoney = function()
    if gameClear then gameClear() end
    SV.Clear(_G.this)
  end

  function SV.Both() return CV().showalways == "1" or (IsShiftKeyDown() and true or false) end

  local function AddVendorPrices(frame, id, count)
    if not pfSellData[id] then return end
    local _, _, sell, buy = strfind(pfSellData[id], "(.*),(.*)")
    sell, buy = tonumber(sell) or 0, tonumber(buy) or 0
    if SV.Both() then
      SV.Write(frame, T["Sell"], sell * count, count > 1 and sell or nil)
      SV.Write(frame, T["Buy"], buy * count, count > 1 and buy or nil)
    elseif CV().show == "1" and sell > 0 and not (MerchantFrame and MerchantFrame:IsShown()) then
      SV.Write(frame, CV().label == "1" and T["Sell"] or nil, sell * count)
    end
    frame:Show()
  end

  pfUI.sellvalue = CreateFrame( "Frame" , "pfGameTooltip", GameTooltip )
  pfUI.sellvalue:SetScript("OnShow", function()
    if libtooltip:GetItemLink() then
      local id = libtooltip:GetItemID()
      local count = tonumber(libtooltip:GetItemCount()) or 1
      AddVendorPrices(GameTooltip, id, math.max(count, 1))
    end
  end)

  local HookSetItemRef = SetItemRef
  _G.SetItemRef = function(link, text, button)
    local item, _, id = string.find(link, "item:(%d+):.*")
    HookSetItemRef(link, text, button)
    if not IsAltKeyDown() and not IsShiftKeyDown() and not IsControlKeyDown() and item then
      AddVendorPrices(ItemRefTooltip, tonumber(id), 1)
    end
  end
end)
