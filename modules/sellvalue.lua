if UpsiUI_Skip then return end pfUI:RegisterModule("sellvalue", "vanilla:tbc", function ()
  -- The price in item tooltips. (22 Dec 2026, Morlitanan: "I really like and want the coins look ... bring back coins at
  -- all times ... just with UI font", no "big empty spacing"; user: "make them able to edit it also") One drawing for all
  -- of it: bags, links and the game's own row at a merchant (SetTooltipMoney), in the tooltip's own font.
  -- C.tooltip.vendor: show 1 | shift | vendor, style coins | text, label, coinsize, color, showalways (the Buy price too).
  -- The Tooltip page's preview draws with SV.Write as well.
  local SV = {}
  pfUI.sellprice = SV
  local rows = {} -- [tooltip] = { row, ... }
  SV.rows = rows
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

  -- (22 Dec 2026, Morlitanan: coins missing on gear, then flashing) A bag button writes its tooltip again five times a
  -- second, and older versions of Tmog empty it and write every line again with their own in between. So: a row is not
  -- hidden when its tooltip is emptied, only marked stale; the same price written again takes the same row and touches
  -- nothing; and each price line carries its row's mark (a colour code nobody sees), by which the row finds its line
  -- when someone moved it. Only a row whose line is really gone by the next frame is hidden.
  -- row: used = has its line now | stale = still drawn, waiting for it; line = its line, at / atx = where it is drawn
  local watch = CreateFrame("Frame")
  watch:Hide()
  SV.watch = watch
  local made = 0

  local function Drop(r)
    r.used, r.stale, r.look, r.at = nil, nil, nil, nil
    r:Hide()
  end

  function SV.Clear(frame)
    for _, r in ipairs(rows[frame] or {}) do
      if r.used then
        r.used, r.stale, r.look = nil, true, 2
        watch:Show()
      end
    end
  end

  -- Sell and Buy start their amounts at the same place; the tooltip is at least as wide as its rows. still = leave rows
  -- that are drawn already where they are (their line may move once more before the next frame)
  local function Place(frame, still)
    local at, need = 0, 0
    for _, o in ipairs(rows[frame]) do if o.used and o.label > at then at = o.label end end
    for _, o in ipairs(rows[frame]) do
      if o.used then
        local x = o.label > 0 and at or 0
        if (o.at ~= o.line or o.atx ~= x) and not (still and o.at) then
          o:ClearAllPoints()
          o:SetPoint("LEFT", o.line, "LEFT", x, 0)
          o.at, o.atx = o.line, x
        end
        if not o:IsShown() then o:Show() end
        if x + o.wide > need then need = x + o.wide end
      end
    end
    frame.pfPriceWidth = need
    if frame.SetMinimumWidth then frame:SetMinimumWidth(need) end
    return need
  end

  local function Find(frame, mark, whole)
    local name = frame:GetName()
    for i = 1, frame:NumLines() or 0 do
      local line = frame.L and frame.L[i] or name and _G[name .. "TextLeft" .. i]
      local text = line and line:GetText()
      if text and (text == mark or not whole and string.find(text, mark, 1, true)) then return line end
    end
  end

  function SV.Look()
    SV.deep = 0 -- (a new frame: no call of the last one runs any more, SV.Hook)
    local more
    for frame, list in pairs(rows) do
      local changed, back
      for _, r in ipairs(list) do
        if r.look then
          r.look = r.look > 1 and r.look - 1 or nil
          local line = Find(frame, r.mark)
          if line then
            if r.stale then back = true end
            r.used, r.stale, r.line, changed = true, nil, line, true
          else
            Drop(r)
          end
          more = more or r.look
        end
      end
      if changed then
        local need = Place(frame)
        -- (the game widens a tooltip only in Show; not again and again, the other add-on may answer to it)
        if back and frame:IsShown() and need + 20 > (frame:GetWidth() or 0) and (frame.pfPriceShows or 0) < 3 then
          frame.pfPriceShows = (frame.pfPriceShows or 0) + 1
          frame:Show()
        end
      end
    end
    if not more then watch:Hide() end
  end
  watch:SetScript("OnUpdate", SV.Look)

  function SV.Used(frame)
    for _, r in ipairs(rows[frame] or {}) do if r.used then return true end end
    return false
  end

  -- the line the first price stands on
  function SV.LineOf(frame)
    for _, r in ipairs(rows[frame] or {}) do if r.used then return r.line end end
  end

  local function Text(label, money, each)
    return (label and (label .. ": ") or "") .. CreateGoldString(money)
      .. (each and ("|cff8c8c8c (|r" .. CreateGoldString(each) .. "|cff8c8c8c " .. T["each"] .. ")|r") or "")
  end
  local function Key(label, money, each)
    local font, size = "", ""
    if GameTooltipText and GameTooltipText.GetFont then font, size = GameTooltipText:GetFont() end
    return (label or "") .. ":" .. money .. ":" .. (each or "") .. ":" .. (CV().coinsize or "") .. ":" .. (CV().color or "")
      .. ":" .. tostring(font) .. ":" .. tostring(size)
  end

  -- a price as one more line of a tooltip: label ("Sell" / nil), the whole price, the price of one (or nil)
  function SV.Write(frame, label, money, each)
    money = tonumber(money) or 0
    if CV().style == "text" then
      frame:AddLine(Text(label, money, each), 1, 1, 1)
      return
    end
    if not rows[frame] then rows[frame] = {} end
    local key = Key(label, money, each)
    -- the row that shows this very price already, else a free one, else one that waits
    local same, free, waits
    for _, o in ipairs(rows[frame]) do
      if not o.used then
        if o.stale and o.key == key then same = same or o
        elseif not o.stale then free = free or o
        else waits = waits or o end
      end
    end
    local r = same or free or waits
    if not r then
      r = CreateFrame("Frame", nil, frame)
      r:Hide()
      r:SetWidth(1)
      r:SetHeight(13)
      r.n, r.texts, r.coins = 0, {}, {}
      made = made + 1
      r.mark = string.format("|cff%06x|r", made)
      table.insert(rows[frame], r)
    end
    frame:AddLine(r.mark .. (label and (label .. ":") or " "), 1, 1, 1)
    local line = Line(frame)
    if not line then return end
    if not same then
      for i = 1, table.getn(r.texts) do r.texts[i]:Hide() r.coins[i]:Hide() end
      r.n, r.at, r.key = 0, nil, key
      r.label = label and (math.ceil(line:GetStringWidth() or 0) + 5) or 0
      r.wide = Coins(r, money, 0)
      if each then
        r.wide = Put(r, "(", nil, r.wide + 7)
        r.wide = Coins(r, each, r.wide)
        r.wide = Put(r, T["each"] .. ")", nil, r.wide + 4)
      end
    end
    r.used, r.stale, r.line, r.look = true, nil, line, 2
    frame.pfPriceShows = 0
    watch:Show()
    Place(frame, not frame.L)
  end

  -- (22 Dec 2026, Lo5t1ncyb3r: "double coin lines", Deathanu: "some lines kept jumping") a price that stands in the
  -- tooltip already is not written again, whoever asks
  function SV.Has(frame, label, money, each)
    money = tonumber(money) or 0
    if CV().style == "text" then return Find(frame, Text(label, money, each), true) and true or false end
    local key = Key(label, money, each)
    for _, r in ipairs(rows[frame] or {}) do
      if r.key == key and (r.used or r.stale) then
        local line = Find(frame, r.mark)
        if line then
          r.used, r.stale, r.line, r.look = true, nil, line, 2
          watch:Show()
          return true
        end
      end
    end
    return false
  end
  function SV.Once(frame, label, money, each)
    if not SV.Has(frame, label, money, each) then SV.Write(frame, label, money, each) end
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
    if sells and SV.Inside() then SV.later = money return end -- (written once the other add-ons are done, SV.Hook)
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
      SV.Once(frame, T["Sell"], sell * count, count > 1 and sell or nil)
      SV.Once(frame, T["Buy"], buy * count, count > 1 and buy or nil)
    elseif CV().show == "1" and sell > 0 and not (MerchantFrame and MerchantFrame:IsShown()) then
      SV.Once(frame, CV().label == "1" and T["Sell"] or nil, sell * count)
    end
    frame:Show()
  end

  local function Item()
    if not libtooltip:GetItemLink() then return end
    AddVendorPrices(GameTooltip, libtooltip:GetItemID(), math.max(tonumber(libtooltip:GetItemCount()) or 1, 1))
  end

  pfUI.sellvalue = CreateFrame( "Frame" , "pfGameTooltip", GameTooltip )
  pfUI.sellvalue:SetScript("OnShow", function()
    if not SV.Inside() then Item() end
  end)

  -- The price is written last: after the game and every add-on that hangs on SetBagItem and the like (Tmog hooks them when
  -- you enter the world, so this waits a moment longer). SV.deep = how many of these calls are running; the next
  -- frame starts at 0 again (an error of another add-on must not switch prices off). Never by GetTime: 1.12 reads the clock
  -- at every call, so a tooltip that takes a millisecond to fill was "over" halfway, and its price was written twice.
  SV.deep = 0
  function SV.Inside() return SV.deep > 0 end
  function SV.Hook(frame, methods)
    for _, m in ipairs(methods) do
      local theirs, method = frame[m], m
      if type(theirs) == "function" then
        frame[method] = function(self, a1, a2, a3, a4)
          if self ~= frame then return theirs(self, a1, a2, a3, a4) end
          if SV.deep == 0 then SV.later = nil end
          SV.deep = SV.deep + 1
          watch:Show()
          local r1, r2, r3, r4, r5, r6 = theirs(self, a1, a2, a3, a4)
          SV.deep = math.max(SV.deep - 1, 0)
          if SV.deep == 0 and frame:IsShown() then
            local money = SV.later
            SV.later = nil
            if money then
              SV.Once(frame, method ~= "SetMerchantItem" and CV().label == "1" and T["Sell"] or nil, money)
              frame:Show()
            else
              Item()
            end
          end
          return r1, r2, r3, r4, r5, r6
        end
      end
    end
  end
  local start = CreateFrame("Frame")
  start:Hide()
  start:RegisterEvent("PLAYER_ENTERING_WORLD")
  start:SetScript("OnEvent", function()
    this:UnregisterAllEvents()
    this.wait = 3
    this:Show()
  end)
  start:SetScript("OnUpdate", function()
    this.wait = (this.wait or 0) - 1
    if this.wait > 0 then return end
    this:Hide()
    this:SetScript("OnUpdate", nil)
    SV.Hook(GameTooltip, { "SetBagItem", "SetInventoryItem", "SetHyperlink", "SetLootItem", "SetLootRollItem", "SetMerchantItem",
      "SetQuestItem", "SetQuestLogItem", "SetInboxItem", "SetCraftItem", "SetCraftSpell", "SetTradeSkillItem", "SetAuctionItem",
      "SetAuctionSellItem", "SetTradePlayerItem", "SetTradeTargetItem" })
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
