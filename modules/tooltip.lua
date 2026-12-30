if UpsiUI_Skip then return end pfUI:RegisterModule("tooltip", "vanilla:tbc", function ()
  local rawborder, default_border = GetBorderSize()

  pfUI.tooltip = CreateFrame('Frame', "pfTooltip", GameTooltip)
  pfUI.tooltip.anchorframe = CreateFrame('Frame', "pfTooltipAnchor", UIParent)
  pfUI.tooltip.anchorframe:SetWidth(128)
  pfUI.tooltip.anchorframe:SetHeight(72)
  pfUI.tooltip.anchorframe:SetPoint("TOP", UIParent, "TOP", 0, -50)
  pfUI.tooltip.anchorframe:Hide()
  -- octo (25 Oct 2026, user: "when resizing the tooltip the tooltip ingame
  -- should get bigger or smaller as well"): the anchor box's size in layout
  -- mode is the size of the game's tooltips
  -- (25 Dec 2026, Morlitanan: "I have to make it 16 so it looks like that previous 12 ... some other tooltips look huge") every
  -- tooltip shares the text size, so other add-ons' own tooltips (AtlasLoot's, LibDBIcon's) take the scale too. They are looked
  -- for only while the scale is not 1; one that sets a scale of its own keeps it.
  local OURS = { GameTooltip = 1, ItemRefTooltip = 1, ShoppingTooltip1 = 1, ShoppingTooltip2 = 1, WorldMapTooltip = 1 }
  local tipscale, others = 1, {} -- other add-ons' tooltip -> the scale it got here
  local function ScaleOther(t)
    local now, had = t:GetScale() or 1, others[t]
    if math.abs(now - (had or 1)) < .001 then
      others[t] = tipscale
      if had or tipscale ~= 1 then t:SetScale(tipscale) end
    end
  end
  local function FindOthers()
    if tipscale == 1 or type(EnumerateFrames) ~= "function" then return end
    local f = EnumerateFrames()
    while f do
      if f.GetObjectType and f:GetObjectType() == "GameTooltip" and not OURS[f:GetName() or ""] and not others[f] then ScaleOther(f) end
      f = EnumerateFrames(f)
    end
  end
  local function TipScale(scale)
    scale = tonumber(scale) or 1
    for _, n in ipairs({ "GameTooltip", "ItemRefTooltip", "ShoppingTooltip1", "ShoppingTooltip2" }) do
      local t = _G[n]
      if t and t.SetScale then t:SetScale(scale) end
    end
    if scale == tipscale then return end
    local first = tipscale == 1
    tipscale = scale
    for t in pairs(others) do ScaleOther(t) end
    if first and pfUI.tooltip.finder and pfUI.tooltip.finder.inworld then FindOthers() end
  end
  pfUI.tooltip.TipScale = TipScale
  pfUI.tooltip.finder = CreateFrame("Frame")
  pfUI.tooltip.finder:RegisterEvent("PLAYER_ENTERING_WORLD")
  pfUI.tooltip.finder:RegisterEvent("ADDON_LOADED")
  pfUI.tooltip.finder:SetScript("OnEvent", function()
    if event == "PLAYER_ENTERING_WORLD" then this.inworld = true end
    if this.inworld then FindOthers() end -- (an add-on loaded on demand brings its own)
  end)
  -- (22 Dec 2026, Morlitanan: the price in a tooltip "much smaller and lesser quality than the other text ... painful to
  -- read") the game writes the coins' numbers in its own small font: they use the tooltip's font object, so they follow
  -- its font and size, changed in the options too
  for _, n in ipairs({ "GameTooltip", "ItemRefTooltip", "ShoppingTooltip1", "ShoppingTooltip2" }) do
    for _, coin in ipairs({ "Gold", "Silver", "Copper" }) do
      local b = _G[n .. "MoneyFrame" .. coin .. "Button"]
      if b and b.SetTextFontObject and GameTooltipText then
        b:SetTextFontObject(GameTooltipText)
        b:SetTextColor(1, 1, 1)
      end
    end
  end
  -- (every way the box is sized - the wheel, a reset, a UI layout - goes through SetScale)
  local setScale = pfUI.tooltip.anchorframe.SetScale
  pfUI.tooltip.anchorframe.SetScale = function(self, scale)
    setScale(self, scale)
    TipScale(scale)
  end
  UpdateMovable(pfUI.tooltip.anchorframe)
  TipScale(pfUI.tooltip.anchorframe:GetScale())
  -- octo (26 Oct 2026): the anchor box is always in layout mode; moving it
  -- means "show tooltips here", so the place becomes Custom (it used to do
  -- nothing unless Custom had been picked on the Tooltip page first)
  pfUI.tooltip.anchorframe.OnMove = function()
    -- (only a move by hand in layout mode: not a reset, not a UI layout switch)
    if not (pfUI.unlock and pfUI.unlock:IsShown() and C.position["pfTooltipAnchor"]) then return end
    if C.tooltip.position ~= "free" then
      C.tooltip.position = "free"
      DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r: " .. T["tooltips now show at the Tooltip Anchor (Tooltip page: Tooltip Anchor)."])
    end
  end

  function pfUI.tooltip:GetAnchorPoint()
    local prefix = "TOP"
    local suffix = "RIGHT"
    local px, py = UIParent:GetCenter()
    local tx, ty = this.anchorframe:GetCenter()
    if (tx < px) then
      suffix = "LEFT"
    end
    if (ty < py) then
      prefix = "BOTTOM"
    end
    return prefix..suffix
  end

  if C.tooltip.position == "cursor" then
    function _G.GameTooltip_SetDefaultAnchor(tooltip, parent)
      tooltip:SetOwner(parent, "ANCHOR_CURSOR")
      if C.tooltip.cursoralign ~= "native" then
        -- create mouse follow frame
        if not tooltip.cursor then
          tooltip.cursor = CreateFrame("Frame", nil, UIParent)
          tooltip.cursor:SetWidth(tonumber(C.tooltip.cursoroffset) * 2)
          tooltip.cursor:SetHeight(tonumber(C.tooltip.cursoroffset) * 2)
          tooltip.cursor:SetScript("OnUpdate", function()
            local scale = UIParent:GetScale()
            local x, y = GetCursorPosition()
            this:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x/scale, y/scale)
            if C.tooltip.cursoralign == "top" then
              tooltip.cursor:SetWidth(tooltip:GetWidth())
            end
          end)
        end

        -- adjust tooltip to mouse frame
        if C.tooltip.cursoralign == "top" then
          tooltip:SetPoint("BOTTOMLEFT", tooltip.cursor, "TOPLEFT", 0, 0)
        elseif C.tooltip.cursoralign == "left" then
          tooltip:SetPoint("BOTTOMRIGHT", tooltip.cursor, "LEFT", 0, 0)
        elseif C.tooltip.cursoralign == "right" then
          tooltip:SetPoint("BOTTOMLEFT", tooltip.cursor, "RIGHT", 0, 0)
        end
      end
    end
  end

  local units = { "mouseover", "player", "pet", "target", "party", "partypet", "raid", "raidpet" }
  function pfUI.tooltip:GetUnit()
    pfUI.tooltip.unit = "none"

    for i, unit in pairs(units) do
      if unit == "party" or unit == "partypet" then
        for i=1,4 do
          if UnitExists(unit .. i) and ( UnitName(unit .. i) == GameTooltipTextLeft1:GetText() or UnitPVPName(unit .. i) == GameTooltipTextLeft1:GetText() ) then
            pfUI.tooltip.unit = unit .. i
            return pfUI.tooltip.unit
          end
        end
      elseif unit == "raid" or unit == "raidpet" then
        for i=1,40 do
          if UnitExists(unit .. i) and ( UnitName(unit .. i) == GameTooltipTextLeft1:GetText() or UnitPVPName(unit .. i) == GameTooltipTextLeft1:GetText() ) then
            pfUI.tooltip.unit = unit .. i
            return pfUI.tooltip.unit
          end
        end
      else
        if UnitExists(unit) and ( UnitName(unit) == GameTooltipTextLeft1:GetText() or UnitPVPName(unit) == GameTooltipTextLeft1:GetText() ) then
          pfUI.tooltip.unit = unit
          return pfUI.tooltip.unit
        end
      end
    end
    return pfUI.tooltip.unit
  end

  pfUI.tooltip.dodge = {
    "pfPanelRight", "pfChatRight"
  }

  if C.appearance.bags.movable == "0" then
    table.insert(pfUI.tooltip.dodge, "pfBag")
  end

  -- (22 Dec 2026) Bagshui's bag window can stand anywhere: step above it only while it covers the tooltip's corner, with
  -- room left above it
  function pfUI.tooltip.BagshuiCorner()
    local f = pfUI.bagshui and pfUI.bagshui.On() and _G.BagshuiBagsFrame
    if not f or not f:IsShown() then return end
    local right, bottom, top = f:GetRight(), f:GetBottom(), f:GetTop()
    if not right or not bottom or not top then return end
    local s, u = f:GetEffectiveScale(), UIParent:GetEffectiveScale()
    local w, h = pfUI.api.ScreenSize()
    right, bottom, top = right * s / u, bottom * s / u, top * s / u
    if w - right < 200 and bottom < 200 and h - top > 150 then return f end
  end

  pfUI.tooltip:SetAllPoints()
  pfUI.tooltip:SetScript("OnShow", function()
      pfUI.tooltip:Update()
      if GameTooltip:GetAnchorType() == "ANCHOR_NONE" then
        GameTooltip:ClearAllPoints()
        if C.tooltip.position == "bottom" then
          if pfUI.panel and pfUI.panel.right:IsShown() then
            GameTooltip:SetPoint("BOTTOMRIGHT", pfUI.panel.right, "TOPRIGHT", 0, default_border*2)
          else
            GameTooltip:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMRIGHT", -5, 5)
          end
        elseif C.tooltip.position == "chat" then
          local anchor = nil

          for _, frame in pairs(pfUI.tooltip.dodge) do
            if _G[frame] and _G[frame]:IsShown() then
              anchor = _G[frame]
            end
          end
          anchor = pfUI.tooltip.BagshuiCorner() or anchor

          if anchor then
            GameTooltip:SetPoint("BOTTOMRIGHT", anchor, "TOPRIGHT", 0, default_border*3)
          else
            GameTooltip:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMRIGHT", -5, 5)
          end
        elseif C.tooltip.position == "free" then
          local point = this:GetAnchorPoint()
          if point then
            GameTooltip:SetPoint(point, this.anchorframe, point, 0, 0)
          end
        end
      end
    end)

  pfUI.tooltipStatusBar = CreateFrame('Frame', nil, GameTooltipStatusBar)
  pfUI.tooltipStatusBar:SetPoint("TOPLEFT", 0, 8)
  pfUI.tooltipStatusBar:SetPoint("TOPRIGHT", 0, 8)
  pfUI.tooltipStatusBar:SetHeight(12)
  pfUI.tooltipStatusBar:RegisterEvent("UPDATE_MOUSEOVER_UNIT")
  pfUI.tooltipStatusBar:SetScript("OnEvent", function()
    this.name = UnitName("mouseover")
    this.level = UnitLevel("mouseover")
  end)

  pfUI.tooltipStatusBar.text = CreateFrame("Frame", nil, pfUI.tooltipStatusBar)
  pfUI.tooltipStatusBar.text:SetFrameLevel(16)
  pfUI.tooltipStatusBar.text:SetAllPoints()

  pfUI.tooltipStatusBar.HP = pfUI.tooltipStatusBar.text:CreateFontString("Status", "OVERLAY", "GameFontNormal")
  pfUI.tooltipStatusBar.HP:SetAllPoints()
  pfUI.tooltipStatusBar.HP:SetNonSpaceWrap(false)
  pfUI.tooltipStatusBar.HP:SetFontObject(GameFontWhite)
  pfUI.tooltipStatusBar.HP:SetFont(C.tooltip.font_tooltip, C.tooltip.font_tooltip_size + 2, "OUTLINE")

  if GameTooltip.SetClampRectInsets then
    GameTooltip:SetClampRectInsets(0, 0, 16, 0)
  else
    GameTooltipStatusBar:SetClampedToScreen(true)
    pfUI.tooltipStatusBar:SetClampedToScreen(true)
  end

  pfUI.api.libclient.Every(pfUI.tooltipStatusBar, .05, function()
    local hp = GameTooltipStatusBar:GetValue()
    local _, hpmax = GameTooltipStatusBar:GetMinMaxValues()
    -- the text again only when the health or the unit changed (it was every frame)
    if hp == this.lasthp and hpmax == this.lastmax and this.name == this.lastname and (this.retext or 0) > GetTime() then return end
    this.lasthp, this.lastmax, this.lastname, this.retext = hp, hpmax, this.name, GetTime() + .5
    local rhp, rhpmax, estimated

    if hpmax > 100 or (round(hpmax/100*hp) ~= hp) then
      rhp, rhpmax = hp, hpmax
    elseif pfUI.libhealth and pfUI.libhealth.enabled then
      rhp, rhpmax, estimated = pfUI.libhealth:GetUnitHealthByName(this.name, this.level, tonumber(hp), tonumber(hpmax))
    elseif MobHealthFrame then
      local index = (this.name or "") .. ":" .. (this.level or "")
      local ppp = MobHealth_PPP(index)
      if ppp and ppp > 0 and not UnitIsUnit("mouseover", "pet") then
        rhp = round(hp * ppp)
        rhpmax = round(100 * ppp)
        estimated = true
      end
    end

    if C.tooltip.alwaysperc == "0" and ( estimated or hpmax > 100 or round(hpmax/100*hp) ~= hp ) then
      pfUI.tooltipStatusBar.HP:SetText(string.format("%s / %s", Abbreviate(rhp), Abbreviate(rhpmax)))
    elseif hpmax > 0 then
      pfUI.tooltipStatusBar.HP:SetText(string.format("%s%%", ceil(hp/hpmax*100)))
    else
      pfUI.tooltipStatusBar.HP:SetText("")
    end
  end)

  GameTooltipStatusBar:SetHeight(8)
  GameTooltipStatusBar:ClearAllPoints()
  GameTooltipStatusBar:SetPoint("BOTTOMLEFT", GameTooltip, "TOPLEFT", 0, default_border)
  GameTooltipStatusBar:SetPoint("BOTTOMRIGHT", GameTooltip, "TOPRIGHT", 0, default_border)
  GameTooltipStatusBar:SetStatusBarTexture(pfUI.media[C.tooltip.statusbar.texture])
  CreateBackdrop(GameTooltipStatusBar, nil, nil, tonumber(C.tooltip.alpha))
  CreateBackdropShadow(GameTooltipStatusBar)

  GameTooltipStatusBar.SetStatusBarColor_orig = GameTooltipStatusBar.SetStatusBarColor
  GameTooltipStatusBar.SetStatusBarColor = function() return end

  -- (25 Dec 2026, 0edon: "a tooltip information that displayed the speed of you/player/npc ... can that be added as an
  -- option?") Speed: 160%, 100% = running on foot (7 yards a second). Moving: how fast right now, followed while the mouse
  -- stays on it; standing still: how fast it runs, in grey. From ClassicAPI (GetUnitSpeed); without it there is no line.
  local SP = CreateFrame("Frame", nil, GameTooltip)
  pfUI.tooltip.speed = SP
  SP:Hide()
  function SP.Read(unit)
    if type(_G.GetUnitSpeed) ~= "function" then return end
    local good, now, run = pcall(_G.GetUnitSpeed, unit)
    now, run = good and tonumber(now), good and tonumber(run)
    if now and now > .01 then return math.floor(now / 7 * 100 + .5), true end
    if run and run > .01 then return math.floor(run / 7 * 100 + .5), false end
  end
  function SP.Text(pct, moving)
    local col = not moving and "999999" or pct > 100 and "66ff66" or pct < 100 and "ffb040" or "ffffff"
    return "|cff8c8c8c" .. T["Speed"] .. ":|r |cff" .. col .. pct .. "%|r"
  end
  function SP.Add(unit)
    SP:Hide()
    if C.tooltip.u_speed ~= "1" then return end
    local pct, moving = SP.Read(unit)
    if not pct then return end
    SP.text = SP.Text(pct, moving)
    GameTooltip:AddLine(SP.text, 1, 1, 1)
    SP.line, SP.unit, SP.name = GameTooltip:NumLines(), unit, UnitName(unit)
    SP.wait = .2
    SP:Show()
  end
  SP:SetScript("OnUpdate", function()
    this.wait = this.wait - (arg1 or 0)
    if this.wait > 0 then return end
    this.wait = .2
    local line = _G["GameTooltipTextLeft" .. (this.line or 0)]
    -- (another tooltip in the same window, or the mouse has left it: the line stays as it is)
    if not line or line:GetText() ~= this.text or not UnitExists(this.unit) or UnitName(this.unit) ~= this.name then this:Hide() return end
    local pct, moving = SP.Read(this.unit)
    if not pct then return end
    local text = SP.Text(pct, moving)
    if text ~= this.text then
      this.text = text
      line:SetText(text)
    end
  end)

  -- (26 Dec 2026, Discord: "a toggle for tooltip off in combat and for it to disappear immediately when not hovering
  -- over anything instead of fading off slowly") C.tooltip.combat: "0" shown as always | "units" players and NPCs hide
  -- in combat | "all" every tooltip does. C.tooltip.instant: no fade. The frame hides, and runs nothing, while both are off.
  local Q = CreateFrame("Frame", nil, GameTooltip)
  pfUI.tooltip.quiet = Q
  function Q.Blocked()
    local how = C.tooltip.combat
    if how ~= "units" and how ~= "all" then return false end
    if not UnitAffectingCombat("player") then return false end
    return how == "all" or pfUI.tooltip:GetUnit() ~= "none"
  end
  -- (never GameTooltip:Hide() inside OnShow: other parts add lines there and call Show again. See-through at once,
  -- hidden on the next frame.)
  local function Clear()
    if Q.zero then Q.zero = nil GameTooltip:SetAlpha(1) end
  end
  Q:SetScript("OnShow", function()
    this.low, this.over = nil, nil
    if Q.Blocked() then
      this.zero = true
      GameTooltip:SetAlpha(0)
    else
      Clear()
    end
  end)
  Q:SetScript("OnHide", function()
    this.low, this.over = nil, nil
    Clear()
  end)
  Q:SetScript("OnUpdate", function()
    if this.zero then GameTooltip:Hide() return end
    if C.tooltip.instant ~= "1" then return end
    -- the game fades what stands in the world by itself: gone at the first step down
    local a = GameTooltip:GetAlpha() or 1
    if this.low and a < this.low - .005 then GameTooltip:Hide() return end
    this.low = a
    -- a unit in the world, and the mouse has left it
    local text = GameTooltipTextLeft1 and GameTooltipTextLeft1:GetText()
    if UnitExists("mouseover") then
      this.over = GameTooltip:IsOwned(UIParent) and text or nil
    elseif this.over then
      local same = this.over == text and GameTooltip:IsOwned(UIParent)
      this.over = nil
      if same then GameTooltip:Hide() end
    end
  end)
  -- the fade the interface asks for (unit frames, minimap)
  local fadeout = GameTooltip.FadeOut
  GameTooltip.FadeOut = function(self, a, b)
    if C.tooltip.instant == "1" then self:Hide() return end
    return fadeout(self, a, b)
  end
  local fight = CreateFrame("Frame")
  fight:SetScript("OnEvent", function()
    if GameTooltip:IsShown() and Q.Blocked() then GameTooltip:Hide() end
  end)
  function Q.Apply()
    local hide = C.tooltip.combat == "units" or C.tooltip.combat == "all"
    fight:UnregisterAllEvents()
    if hide then fight:RegisterEvent("PLAYER_REGEN_DISABLED") end
    if hide or C.tooltip.instant == "1" then Q:Show() else Clear() Q:Hide() end
  end
  Q.Apply()

  function pfUI.tooltip:Update()
      local unit = pfUI.tooltip:GetUnit()
      if unit == "none" then
        -- process item tooltips
        if C.tooltip.itemid == "1" and libtooltip:GetItemID() then
          GameTooltip:AddLine(T["ItemID"] .. ": " .. libtooltip:GetItemID(), .25,.5,1)
          GameTooltip:Show()
        end

        return
      end

      local pvpname = UnitPVPName(unit)
      local name = UnitName(unit)
      local target = UnitName(unit .. "target")
      local _, targetClass = UnitClass(unit .. "target")
      local targetReaction = UnitReaction("player",unit .. "target")
      local _, class = UnitClass(unit)
      local guild, rankstr, rankid = GetGuildInfo(unit)
      local reaction = UnitReaction(unit, "player")
      local pvptitle = gsub(gsub(pvpname or name, name, "", 1), "^%s*(.-)%s*$", "%1")
      local hp = UnitHealth(unit)
      local hpm = UnitHealthMax(unit)
      -- (4 Dec 2026, Tooltip page > Units) each part on its own: C.tooltip.u_*
      local CT = C.tooltip
      GameTooltipStatusBar:SetAlpha(CT.u_hpbar == "0" and 0 or 1)
      if pfUI.tooltipStatusBar.text then pfUI.tooltipStatusBar.text:SetAlpha((CT.u_hpbar == "0" or CT.u_hptext == "0") and 0 or 1) end

      if name then
        local color
        if UnitIsPlayer(unit) and class then
          color = RAID_CLASS_COLORS[class]
          if color and color.r and CT.u_classname ~= "0" then
            GameTooltipTextLeft1:SetText(rgbhex(color.r, color.g, color.b, color.a) .. name)
          elseif CT.u_classname ~= "0" then
            GameTooltipTextLeft1:SetText("|cff999999" .. name)
          end
        elseif reaction then
          color = UnitReactionColor[reaction]
        end
        if color and color.r then
          GameTooltipStatusBar:SetStatusBarColor_orig(color.r, color.g, color.b)
          if CT.u_border ~= "0" then
            GameTooltip:SetBackdropBorderColor(color.r, color.g, color.b)
          else
            local br, bg, bb = GetStringColor(C.appearance.border.color)
            GameTooltip:SetBackdropBorderColor(tonumber(br) or .2, tonumber(bg) or .2, tonumber(bb) or .2)
          end
        end
        if pvptitle ~= name and pvptitle ~= "" and CT.u_pvptitle ~= "0" then
          GameTooltip:AppendText(" |cff666666["..pvptitle.."]|r")
        end
      end

      if CT.u_guild == "0" then guild = nil end
      if CT.u_target == "0" then target = nil end
      local tpre = CT.u_target == "prefix" and "|cff8c8c8cTarget:|r " or ""

      if guild then
        local rank = ""
        local lead = ""
        if C.tooltip.extguild == "1" then
          if rankstr then rank = " |cffaaaaaa(" .. rankstr .. ")"  end
          if rankid and rankid == 0 then lead = "|cffffcc00*|r" end
        end

        GameTooltip:AddLine("<" .. guild .. ">" .. lead .. rank, 0.3, 1, 0.5)
      end

      if target then
        if UnitIsPlayer(unit .. "target") and targetClass then
          local color = RAID_CLASS_COLORS[targetClass]
          GameTooltip:AddLine(tpre .. target, color.r, color.g, color.b)
        elseif targetReaction then
          local color = UnitReactionColor[targetReaction]
          if color then
            GameTooltip:AddLine(tpre .. target, color.r, color.g, color.b)
          else
            GameTooltip:AddLine(tpre .. target, .5, .5, .5)
          end
        end
      end

      SP.Add(unit)

      if hp and hpm then
        if hp >= 1000 then hp = round(hp / 1000, 1) .. "k" end
        if hpm >= 1000 then hpm = round(hpm / 1000, 1) .. "k" end
        pfUI.tooltipStatusBar.HP:SetText(hp .. " / " .. hpm)
      end
      GameTooltip:Show()
    end

  -- Octo: who cast a buff / debuff (and, with "Show Item IDs", its spell id) on
  -- every unit aura tooltip. ClassicAPI only knows casts it saw this session;
  -- without ClassicAPI nothing is added.
  if libclient then
    local function AddCaster(tip, unit, index, harmful)
      if C.tooltip.auracaster ~= "1" or not unit or not index or not libclient.HasClassicAPI() then return end
      local tex
      if harmful then tex = UnitDebuff(unit, index) else tex = UnitBuff(unit, index) end
      local name, _, _, caster, spellId = libclient.Aura(unit, index, harmful, tex)
      if not name then return end
      local added
      local who = caster and UnitExists(caster) and UnitName(caster)
      if who then
        local _, class = UnitClass(caster)
        local col = class and RAID_CLASS_COLORS[class]
        tip:AddLine(T["Cast by"] .. " " .. who, col and col.r or 1, col and col.g or .82, col and col.b or 0)
        added = true
      end
      if C.tooltip.itemid == "1" and spellId then
        tip:AddLine(T["Spell ID"] .. ": " .. spellId, .6, .6, .6)
        added = true
      end
      if added then tip:Show() end
    end

    for _, kind in pairs({ "SetUnitBuff", "SetUnitDebuff" }) do
      local orig = GameTooltip[kind]
      local harmful = kind == "SetUnitDebuff"
      if orig then
        GameTooltip[kind] = function(self, unit, index, a, b)
          local r = orig(self, unit, index, a, b)
          AddCaster(self, unit, index, harmful)
          return r
        end
      end
    end
  end

  -- octo: how many of an item you have, in bags / bank / worn (from the
  -- ClassicAPI pfUI fork's item count). ClassicAPI counts the bank even when it
  -- is shut; without it the bags and worn items are counted, the bank only
  -- while it is open.
  if C.tooltip.itemcount == "1" then
    local function Count(id)
      local bags, bank, worn = 0, 0, 0
      local pattern = "item:" .. id .. ":"
      local function In(bag)
        local n = 0
        for slot = 1, GetContainerNumSlots(bag) do
          local link = GetContainerItemLink(bag, slot)
          if link and string.find(link, pattern, 1, true) then
            local _, c = GetContainerItemInfo(bag, slot)
            n = n + (c or 1)
          end
        end
        return n
      end
      for slot = 1, 19 do
        local link = GetInventoryItemLink("player", slot)
        if link and string.find(link, pattern, 1, true) then worn = worn + 1 end
      end
      local total
      if C_Item and C_Item.GetItemCount then
        local ok, all = pcall(C_Item.GetItemCount, id, true)
        local ok2, carried = pcall(C_Item.GetItemCount, id, false)
        if ok and ok2 and all and carried then
          -- (ClassicAPI's carried count includes the worn ones)
          bags = math.max(0, carried - worn)
          bank = math.max(0, all - carried)
          total = all
        end
      end
      if not total then
        for bag = 0, 4 do bags = bags + In(bag) end
        if BankFrame and BankFrame:IsShown() then
          bank = In(-1)
          for bag = 5, 10 do bank = bank + In(bag) end
        end
        total = bags + bank + worn
      end
      return bags, bank, worn, total
    end

    -- (2 Dec 2026, Discord: "pfUI had this where it would tell you your account's characters that
    -- also have it, and the count on the tooltip") every character's bags + bank, per realm, in
    -- pfUI_cache.altitems[realm][name] = { class, bags = { [id] = n }, bank = { [id] = n } }.
    -- The bank is read while it is open and kept as last seen.
    local realm = GetRealmName() or "?"
    local me
    local function Mine()
      if not me or me == UNKNOWNOBJECT then me = (UnitName("player")) end
      pfUI_cache.altitems = pfUI_cache.altitems or {}
      pfUI_cache.altitems[realm] = pfUI_cache.altitems[realm] or {}
      local db = pfUI_cache.altitems[realm]
      if me and me ~= UNKNOWNOBJECT then
        db[me] = db[me] or { bags = {}, bank = {} }
        local _, class = UnitClass("player")
        db[me].class = class
        return db, db[me]
      end
      return db
    end
    local function ScanBags(list, into)
      for _, bag in ipairs(list) do
        for slot = 1, GetContainerNumSlots(bag) do
          local link = GetContainerItemLink(bag, slot)
          local _, _, id = string.find(link or "", "item:(%d+)")
          if id then
            local _, c = GetContainerItemInfo(bag, slot)
            id = tonumber(id)
            into[id] = (into[id] or 0) + (c or 1)
          end
        end
      end
    end
    local function ScanCarried()
      local _, mine = Mine()
      if not mine then return end
      local t = {}
      ScanBags({ 0, 1, 2, 3, 4 }, t)
      for slot = 1, 19 do
        local _, _, id = string.find(GetInventoryItemLink("player", slot) or "", "item:(%d+)")
        if id then id = tonumber(id) t[id] = (t[id] or 0) + 1 end
      end
      mine.bags = t
    end
    local function ScanBank()
      local _, mine = Mine()
      if not mine then return end
      local t = {}
      ScanBags({ -1, 5, 6, 7, 8, 9, 10 }, t)
      mine.bank = t
    end
    local scanner = CreateFrame("Frame")
    scanner:RegisterEvent("PLAYER_ENTERING_WORLD")
    scanner:RegisterEvent("BAG_UPDATE")
    scanner:RegisterEvent("UNIT_INVENTORY_CHANGED")
    scanner:RegisterEvent("BANKFRAME_OPENED")
    scanner:RegisterEvent("PLAYERBANKSLOTS_CHANGED")
    scanner:SetScript("OnEvent", function()
      if event == "UNIT_INVENTORY_CHANGED" and arg1 ~= "player" then return end
      if event == "BANKFRAME_OPENED" or event == "PLAYERBANKSLOTS_CHANGED" then this.bank = true end
      if event == "BAG_UPDATE" and BankFrame and BankFrame:IsShown() then this.bank = true end
      -- (bags change in bursts: one scan half a second after the last change)
      this.wait = .5
    end)
    pfUI.api.libclient.Every(scanner, .05, function()
      if not this.wait then return end
      this.wait = this.wait - arg1
      if this.wait > 0 then return end
      this.wait = nil
      pcall(ScanCarried)
      if this.bank and BankFrame and BankFrame:IsShown() then pcall(ScanBank) end
      this.bank = nil
    end)

    local function AddAlts(frame, id, spaced, own)
      local db = Mine()
      local rows = {}
      for name, data in pairs(db) do
        if name ~= me and type(data) == "table" then
          local b = data.bags and data.bags[id] or 0
          local k = data.bank and data.bank[id] or 0
          if b + k > 0 then table.insert(rows, { name = name, class = data.class, bags = b, bank = k }) end
        end
      end
      if table.getn(rows) == 0 then return end
      table.sort(rows, function(a, b) return a.name < b.name end)
      local all = 0
      for _, r in ipairs(rows) do all = all + r.bags + r.bank end
      -- (30 Dec 2026, LockStar: "Bank: 20" over "Noctisidus: 15 (Bank)" - whose bank is the first?) with others below,
      -- your own line has your name too, and the last line is everybody together
      if own then
        table.insert(rows, 1, own)
        all = all + own.bags + own.bank + own.worn
      end
      if own or not spaced then frame:AddLine(" ") end
      for _, r in ipairs(rows) do
        local col = r.class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[r.class]
        local cr, cg, cb = .7, .7, .7
        if col then cr, cg, cb = col.r, col.g, col.b end
        local where
        if (r.worn or 0) > 0 then
          local parts = T["Equipped"] .. " " .. r.worn
          if r.bags > 0 then parts = parts .. ", " .. T["Bags"] .. " " .. r.bags end
          if r.bank > 0 then parts = parts .. ", " .. T["Bank"] .. " " .. r.bank end
          where = (r.bags + r.bank + r.worn) .. "  |cff999999(" .. parts .. ")|r"
        elseif r.bags > 0 and r.bank > 0 then
          where = (r.bags + r.bank) .. "  |cff999999(" .. T["Bags"] .. " " .. r.bags .. ", " .. T["Bank"] .. " " .. r.bank .. ")|r"
        elseif r.bank > 0 then
          where = r.bank .. "  |cff999999(" .. T["Bank"] .. ")|r"
        else
          where = r.bags .. "  |cff999999(" .. T["Bags"] .. ")|r"
        end
        frame:AddDoubleLine(r.name .. ":", where, cr, cg, cb, 1, 1, 1)
      end
      if table.getn(rows) > 1 then frame:AddDoubleLine(T["Total"] .. ":", all, .7, .7, .7, 1, 1, 1) end
      return true
    end

    local function AddCount(frame, id)
      if not id then return end
      local bags, bank, worn, total = Count(id)
      local _, mine = Mine()
      -- (without ClassicAPI and the bank shut: your own bank as last seen, as for the others)
      if bank == 0 and mine and mine.bank and mine.bank[id] and not (C_Item and C_Item.GetItemCount) and not (BankFrame and BankFrame:IsShown()) then
        bank = mine.bank[id]
        total = total + bank
      end
      local own = total > 0 and mine and { name = me, class = mine.class, bags = bags, bank = bank, worn = worn } or nil
      local good, others = pcall(AddAlts, frame, id, total > 0, own)
      if total > 0 and not (good and others) then
        frame:AddLine(" ")
        if bags > 0 then frame:AddDoubleLine(T["Bags"] .. ":", bags, .7, .7, .7, 1, 1, 1) end
        if bank > 0 then frame:AddDoubleLine(T["Bank"] .. ":", bank, .7, .7, .7, 1, 1, 1) end
        if worn > 0 then frame:AddDoubleLine(T["Equipped"] .. ":", worn, .7, .7, .7, 1, 1, 1) end
        local kinds = (bags > 0 and 1 or 0) + (bank > 0 and 1 or 0) + (worn > 0 and 1 or 0)
        if kinds > 1 then frame:AddDoubleLine(T["Total"] .. ":", total, .7, .7, .7, 1, 1, 1) end
      end
      frame:Show()
    end

    pfUI.tooltipCount = AddCount
    local counter = CreateFrame("Frame", nil, GameTooltip)
    counter:SetScript("OnShow", function()
      if libtooltip and libtooltip:GetItemLink() then AddCount(GameTooltip, libtooltip:GetItemID()) end
    end)

    local HookSetItemRef = SetItemRef
    _G.SetItemRef = function(link, text, button)
      HookSetItemRef(link, text, button)
      local _, _, id = string.find(link or "", "item:(%d+)")
      if id and not IsShiftKeyDown() and not IsControlKeyDown() and ItemRefTooltip:IsShown() then
        AddCount(ItemRefTooltip, tonumber(id))
      end
    end
  end
end)
