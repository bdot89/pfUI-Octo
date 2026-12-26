if UpsiUI_Skip then return end pfUI:RegisterModule("tooltip-options", "vanilla:tbc", function ()
  -- pfUI Octo :: the Tooltip page (4 Dec 2026; dennis on Discord: "is there a way to turn off the additional
  -- information inside the tooltip? ... They make the tooltip very wide ... certain tooltip elements go over the
  -- frame", user: "make tooltip alot neater all in box give FULL options in our UI for what they want to show or
  -- dont want to show also edit how each bit looks give full control of tooltip"). One page instead of pfUI's
  -- Tooltip page and the QoL page's tooltip cards: a pinned preview (a mob and an item, drawn by tooltip-extras.lua's
  -- own writers with sample numbers), one-click looks, then tabs: what shows on units, mobs, items and nodes; how
  -- each value reads; colours, font and box; where the tooltip goes.
  local OU = pfUI.octoui
  local W = OU and OU.W
  local O = OU and OU.Options
  if not W or not O or not O.AddPage then return end
  local TO = {}
  pfUI.tooltipOcto = TO
  local TX = pfUI.tipExtras

  local function CT() return C.tooltip end
  local function Sub(name) return function() return C.tooltip[name] end end
  local function Draw() if TO.Draw then pcall(TO.Draw) end end
  local function Reload()
    TO.reload = true
    if pfUI.gui then pfUI.gui.settingChanged = true end
    Draw()
  end

  -- font and transparency straight onto the game's tooltips (pfUI.lua and the skin set them at login)
  local function ApplyFont()
    local c = CT()
    local font = pfUI.media and pfUI.media[c.font_tooltip] or c.font_tooltip
    local size = tonumber(c.font_tooltip_size) or 12
    if GameTooltipText then GameTooltipText:SetFont(font, size) end
    if GameTooltipTextSmall then GameTooltipTextSmall:SetFont(font, size) end
    if GameTooltipHeaderText then GameTooltipHeaderText:SetFont(font, size + 1) end
    if pfUI.tooltipStatusBar and pfUI.tooltipStatusBar.HP then pfUI.tooltipStatusBar.HP:SetFont(font, size + 2, "OUTLINE") end
    Draw()
  end
  local function ApplyAlpha()
    local a = tonumber(CT().alpha) or .8
    local br, bg, bb = GetStringColor(C.appearance.border.background)
    for _, t in pairs({ GameTooltip, ItemRefTooltip, ShoppingTooltip1, ShoppingTooltip2, TO.mob, TO.item }) do
      if t and t.backdrop then t.backdrop:SetBackdropColor(tonumber(br) or 0, tonumber(bg) or 0, tonumber(bb) or 0, a) end
    end
    Draw()
  end

  local function Chk(p, label, desc, group, key, after) return O.PfChk(p, label, desc, group, key, after or Draw) end
  local function Sld(p, label, desc, min, max, step, group, key, after, fmt)
    return O.PfSld(p, label, desc, min, max, step, group, key, after or Draw, fmt)
  end
  local function Drop(p, label, desc, options, group, key, after)
    return W.Dropdown(p, label, desc, options, function() return group()[key] end, function(v) group()[key] = v; (after or Draw)() end)
  end
  local function Color(p, label, desc, key, group)
    local CT = group or CT
    return W.Color(p, label, desc, function()
      local r, g, b, a = GetStringColor(CT()[key] or "1,1,1,1")
      return tonumber(r) or 1, tonumber(g) or 1, tonumber(b) or 1, tonumber(a) or 1
    end, function(r, g, b, a)
      CT()[key] = string.format("%.2f,%.2f,%.2f,%.2f", r, g, b, a or 1)
      Draw()
    end, function() return pfUI.ConfigDefault and pfUI.ConfigDefault(CT(), key) end)
  end
  -- pfUI's "key:label" lists
  local function DD(name)
    local out = {}
    local list = pfUI.gui and pfUI.gui.dropdowns and pfUI.gui.dropdowns[name]
    if type(list) == "function" then list = list() end
    for _, e in ipairs(list or {}) do
      local _, _, k, l = string.find(e, "^(.-):(.*)$")
      if k then table.insert(out, { key = k, label = l }) end
    end
    return out
  end

  local SHOWN = { { key = "1", label = "Always" }, { key = "shift", label = "While Shift is held" }, { key = "0", label = "Never" } }
  local DE = { { key = "auto", label = "Always for enchanters, Shift for others" }, { key = "1", label = "Always" },
               { key = "shift", label = "While Shift is held" }, { key = "0", label = "Never" } }
  local PROF = { { key = "1", label = "Only if I have the profession" }, { key = "all", label = "Always" },
                 { key = "shift", label = "While Shift is held" }, { key = "0", label = "Never" } }
  local HITS = { { key = "full", label = "Full: 20-27  every 2.0s  12 dps" }, { key = "short", label = "Short: 20-27  12 dps" },
                 { key = "range", label = "Hit only: 20-27" }, { key = "dps", label = "Damage per second: 12 dps" } }
  local ARMOR = { { key = "full", label = "Full: 625  stops 23% of physical" }, { key = "short", label = "Short: 625  -23%" },
                  { key = "raw", label = "Armor only: 625" }, { key = "pct", label = "Share only: -23% physical" } }
  local RESIST = { { key = "both", label = "Both: Fire 75 (20%)" }, { key = "raw", label = "Resistance: Fire 75" },
                   { key = "pct", label = "Spell share: Fire 20%" } }
  local SKIN = { { key = "full", label = "Full: 40  you 123" }, { key = "short", label = "Short: 40 (coloured)" } }
  local TARGET = { { key = "1", label = "Its name" }, { key = "prefix", label = "Target: its name" }, { key = "0", label = "Never" } }

  -- ---------------------------------------------------------------- one-click looks
  -- Plain: only what the game and pfQuest put there (quest progress stays); Neat: everything, short values;
  -- Everything: everything, full sentences
  local EXTRAS = { "x_sources", "x_mobstats", "x_mobhits", "x_mobarmor", "x_mobresist" }
  local LOOKS = {
    plain = function(c)
      for _, k in ipairs(EXTRAS) do c[k] = "0" end
      c.x_ilvl, c.x_disenchant, c.x_gather, c.x_skin = "0", "0", "0", "0"
      c.u_speed = "0"
    end,
    neat = function(c)
      for _, k in ipairs(EXTRAS) do c[k] = "1" end
      c.x_ilvl, c.x_disenchant, c.x_gather, c.x_skin = "1", "auto", "1", "1"
      c.x_hitsform, c.x_armorform, c.x_skinform, c.x_resistform, c.x_srcrows = "short", "short", "short", "pct", "3"
    end,
    full = function(c)
      for _, k in ipairs(EXTRAS) do c[k] = "1" end
      c.x_ilvl, c.x_disenchant, c.x_gather, c.x_skin = "1", "1", "1", "all"
      c.x_hitsform, c.x_armorform, c.x_skinform, c.x_resistform, c.x_srcrows = "full", "full", "full", "both", "5"
    end,
  }
  function TO.Look(name)
    if LOOKS[name] then LOOKS[name](CT()) end
    if O.Refresh then O:Refresh() end
    Draw()
  end
  function TO.LookIs(name)
    local c = CT()
    if name == "plain" then
      for _, k in ipairs(EXTRAS) do if c[k] ~= "0" then return false end end
      return c.x_ilvl == "0" and c.x_disenchant == "0" and c.x_gather == "0" and c.x_skin == "0"
    end
    local f = name == "neat" and "short" or "full"
    return c.x_mobstats ~= "0" and c.x_hitsform == f and c.x_armorform == f and c.x_skinform == f
  end

  -- ---------------------------------------------------------------- preview
  -- the samples (a level 14 beast hitting a level 14 player, a green belt from a few mobs and a vendor)
  local MOB = { plevel = 14, mlevel = 14, lo = 20, hi = 27, speed = 2, maxhp = 290, armor = 625,
                res = { [2] = 0, [3] = 0, [4] = 0, [5] = 25, [6] = 0, [1] = 0 } }
  local SRC = { ndrops = 4, objects = {}, vendors = { { "Kurdram Stonehammer", 0, 0 } },
                drops = { { "Zhevra Runner", 14.2, 0 }, { "Savannah Huntress", 3.1, 0 }, { "Plainstrider", 1.4, 0 },
                          { "Sunscale Lashtail", .6, 0 } } }
  local DESAMPLE = { skill = 25, rows = { { id = 10940, count = { 2, 3 }, chance = 75 }, { id = 10939, count = { 1, 2 }, chance = 20 },
                                         { id = 10978, count = { 1, 1 }, chance = 5 } } }

  -- (4 Dec 2026, user: the first preview was "dark like there is something over it ... falls behind the buttons")
  -- The samples were real GameTooltips: dim text and a size the game picked. Now our own sample box: a frame with
  -- the same AddLine / AddDoubleLine the writers use, full-bright font strings in the tooltip font, laid out and
  -- measured here (left text, 16 px gap, right text, 10 px padding like the game's), so it is sharp and its size known.
  local PAD, GAP = 10, 16
  local function NewTip(parent)
    local t = CreateFrame("Frame", nil, parent)
    t:SetFrameStrata("FULLSCREEN")
    t:SetFrameLevel(parent:GetFrameLevel() + 3)
    t:EnableMouse(false)
    if CreateBackdrop then CreateBackdrop(t, nil, nil, tonumber(CT().alpha) or .8) end
    t.L, t.R, t.n = {}, {}, 0
    function t:Line()
      self.n = self.n + 1
      local i = self.n
      if not self.L[i] then
        self.L[i] = self:CreateFontString(nil, "OVERLAY")
        self.R[i] = self:CreateFontString(nil, "OVERLAY")
        self.L[i]:SetJustifyH("LEFT")
        self.R[i]:SetJustifyH("RIGHT")
      end
      local font = pfUI.media and pfUI.media[CT().font_tooltip] or CT().font_tooltip
      local size = (tonumber(CT().font_tooltip_size) or 12) + (i == 1 and 1 or 0)
      self.L[i]:SetFont(font, size)
      self.R[i]:SetFont(font, size)
      self.L[i]:SetShadowOffset(1, -1)
      self.R[i]:SetShadowOffset(1, -1)
      self.L[i]:Show()
      self.R[i]:Show()
      return self.L[i], self.R[i]
    end
    function t:ClearLines()
      for i = 1, table.getn(self.L) do self.L[i]:Hide() self.R[i]:Hide() end
      self.n = 0
    end
    function t:AddLine(text, r, g, b)
      local l, rt = self:Line()
      l:SetText(text or " ")
      l:SetTextColor(r or 1, g or .82, b or 0, 1)
      rt:SetText("")
    end
    function t:AddDoubleLine(lt, rt, lr, lg, lb, rr, rg, rb)
      local l, r = self:Line()
      l:SetText(lt or " ")
      l:SetTextColor(lr or 1, lg or .82, lb or 0, 1)
      r:SetText(rt or "")
      r:SetTextColor(rr or 1, rg or .82, rb or 0, 1)
    end
    function t:NumLines() return self.n end
    function t:GetName() return nil end
    -- stack the lines and size the box round them
    function t:Layout()
      local size = tonumber(CT().font_tooltip_size) or 12
      local w, y = 0, -PAD
      for i = 1, self.n do
        local l, r = self.L[i], self.R[i]
        local lw, rw = l:GetStringWidth() or 0, r:GetStringWidth() or 0
        local lw2 = lw + ((r:GetText() or "") ~= "" and (GAP + rw) or 0)
        if lw2 > w then w = lw2 end
        l:ClearAllPoints()
        l:SetPoint("TOPLEFT", self, "TOPLEFT", PAD, y)
        r:ClearAllPoints()
        r:SetPoint("TOPRIGHT", self, "TOPRIGHT", -PAD, y)
        y = y - (size + (i == 1 and 1 or 0)) - 3
      end
      self:SetWidth(math.ceil(w + PAD * 2))
      self:SetHeight(math.ceil(-y + PAD - 3))
    end
    return t
  end

  local function Preview(p)
    W.Pin(p, "Preview", "A mob and an item as your tooltips show them now, with sample numbers. Every change below "
      .. "shows here at once. Click this bar to fold it away.", function(pp)
      local BOXH = 300
      local box = W.Box(pp, BOXH)
      -- (4 Dec 2026, user, twice: "DARK STILL") A tall strip is moved into the page's scroll frame (W.Pin, 1.3.24),
      -- and in the 1.12 client what draws inside a scroll frame comes out dimmed. So the samples are not children of
      -- the box: they hang on the page panel (outside the scroll frame), pinned over the box, and show only while the
      -- box is wholly in view (scrolled away or another page: hidden).
      local sf = p.frame
      local panel = sf and sf.GetParent and sf:GetParent() or box
      local holder = CreateFrame("Frame", nil, panel)
      holder:SetAllPoints(box)
      holder:SetFrameStrata("FULLSCREEN")
      TO.holder = holder
      -- both samples sit on one stage that is scaled to fit inside the box (never under the buttons)
      local stage = CreateFrame("Frame", nil, holder)
      stage:SetFrameStrata("FULLSCREEN")
      stage:SetWidth(10)
      stage:SetHeight(10)
      local mob = NewTip(stage)
      local item = NewTip(stage)
      TO.mob, TO.item = mob, item
      -- (22 Dec 2026) right-click a sample: its settings; the price has its own
      local function Hot(tip, title, up)
        local b = CreateFrame("Button", nil, tip)
        b:SetFrameLevel(tip:GetFrameLevel() + up)
        b:SetAllPoints(tip)
        W.PartClick(b, function() if not W.TakeRight("tttips", title) then W.PartMenu("tttips", title) end end)
        W.Tip(b, W.T(title), W.T("Click: its settings."))
        return b
      end
      Hot(mob, "Enemy mobs", 2)
      Hot(item, "Items", 2)
      TO.priceHot = Hot(item, "Sell price", 4)
      -- the health bar above the mob (tooltip.lua's look)
      local bar = CreateFrame("StatusBar", nil, stage)
      bar:SetFrameStrata("FULLSCREEN")
      bar:SetFrameLevel(stage:GetFrameLevel() + 3)
      bar:SetHeight(8)
      bar:SetMinMaxValues(0, 1)
      bar:SetValue(1)
      if CreateBackdrop then CreateBackdrop(bar, nil, nil, tonumber(CT().alpha) or .8) end
      bar.text = bar:CreateFontString(nil, "OVERLAY")
      bar.text:SetPoint("CENTER", bar, "CENTER", 0, 4)
      TO.bar = bar

      function TO.Draw()
        if not (TX and TX.WriteMob) then return end
        local c = CT()
        TX.Style()
        TX.preview = true
        -- the mob
        mob:ClearLines()
        mob:AddLine("Zhevra Runner", 1, .82, 0)
        mob:AddLine("Level 14 Beast", 1, 1, 1)
        if c.u_target ~= "0" then
          local cc = RAID_CLASS_COLORS and RAID_CLASS_COLORS["HUNTER"] or { r = .67, g = .83, b = .45 }
          mob:AddLine((c.u_target == "prefix" and "|cff8c8c8cTarget:|r " or "") .. (UnitName("player") or "You"), cc.r, cc.g, cc.b)
        end
        if c.u_speed == "1" and pfUI.tooltip and pfUI.tooltip.speed then mob:AddLine(pfUI.tooltip.speed.Text(36, true), 1, 1, 1) end
        TX.WriteMob(mob, MOB)
        if c.x_skin ~= "0" then TX.SkillLine(mob, "Skinning", 40, 123) end
        mob:AddLine("Zhevra Hooves: 3/4", 1, 1, 1)
        mob:Layout()
        if mob.backdrop then
          if c.u_border ~= "0" then
            mob.backdrop:SetBackdropBorderColor(1, .82, 0, 1)
          else
            local er, eg, eb = GetStringColor(C.appearance.border.color)
            mob.backdrop:SetBackdropBorderColor(tonumber(er) or .2, tonumber(eg) or .2, tonumber(eb) or .2, 1)
          end
        end
        -- its bar
        bar:ClearAllPoints()
        bar:SetPoint("BOTTOMLEFT", mob, "TOPLEFT", 0, 2)
        bar:SetPoint("BOTTOMRIGHT", mob, "TOPRIGHT", 0, 2)
        bar:SetStatusBarTexture(pfUI.media and pfUI.media[c.statusbar.texture] or "Interface\\TargetingFrame\\UI-StatusBar")
        bar:SetStatusBarColor(1, .82, 0)
        local font = pfUI.media and pfUI.media[c.font_tooltip] or c.font_tooltip
        bar.text:SetFont(font, (tonumber(c.font_tooltip_size) or 12) + 2, "OUTLINE")
        bar.text:SetText(c.alwaysperc == "1" and "100%" or "356 / 356")
        if c.u_hpbar == "0" then bar:Hide() else bar:Show() end
        if c.u_hptext == "0" then bar.text:Hide() else bar.text:Show() end

        -- the item
        item:ClearLines()
        if c.x_ilvl ~= "0" then
          item:AddDoubleLine("Sentinel Belt", "|cffd8b45aItem Level 22|r", .12, 1, 0, 1, 1, 1)
        else
          item:AddLine("Sentinel Belt", .12, 1, 0)
        end
        item:AddLine("Binds when equipped", 1, 1, 1)
        item:AddDoubleLine("Waist", "Leather", 1, 1, 1, 1, 1, 1)
        item:AddLine("41 Armor", 1, 1, 1)
        item:AddLine("+4 Agility", 1, 1, 1)
        if c.itemid == "1" then item:AddLine("ItemID: 7444", .25, .5, 1) end
        if c.x_gap ~= "0" and (TX.Want("x_sources") or c.x_disenchant ~= "0") then item:AddLine(" ") end
        if TX.Want("x_sources") then TX.WriteSources(item, SRC) end
        if c.x_disenchant ~= "0" then TX.WriteDisenchant(item, DESAMPLE, 30) end
        local sp, vc = pfUI.sellprice, c.vendor
        if sp then
          sp.Clear(item)
          item.pfPriceWidth = 0
          local before = item:NumLines()
          if vc.showalways == "1" then
            sp.Write(item, T["Sell"], 1284)
            sp.Write(item, T["Buy"], 6420)
          elseif vc.show == "1" or vc.show == "vendor" then
            sp.Write(item, vc.label == "1" and T["Sell"] or nil, 1284)
          end
          local first, last = item.L[before + 1], item.L[item:NumLines()]
          TO.priceHot:ClearAllPoints()
          TO.priceHot:SetPoint("TOPLEFT", first, "TOPLEFT", -4, 2)
          TO.priceHot:SetPoint("BOTTOM", last, "BOTTOM", 0, -2)
          TO.priceHot:SetPoint("RIGHT", item, "RIGHT", -4, 0)
        end
        item:Layout()
        if (item.pfPriceWidth or 0) + PAD * 2 > (item:GetWidth() or 0) then item:SetWidth(item.pfPriceWidth + PAD * 2) end
        if item.backdrop then
          local er, eg, eb = GetStringColor(C.appearance.border.color)
          item.backdrop:SetBackdropBorderColor(tonumber(er) or .2, tonumber(eg) or .2, tonumber(eb) or .2, 1)
        end
        TX.preview = nil

        -- the layout: the mob (with its bar above) and the item side by side, tops level, on the stage; the
        -- stage is centred in the box and scaled down until it fits inside it with a margin
        local SPACE, BARH = 28, (c.u_hpbar == "0") and 0 or 16
        local mw, mh = mob:GetWidth() or 0, mob:GetHeight() or 0
        local iw, ih = item:GetWidth() or 0, item:GetHeight() or 0
        local sw, sh = mw + SPACE + iw, math.max(mh + BARH, ih)
        stage:SetWidth(sw)
        stage:SetHeight(sh)
        mob:ClearAllPoints()
        mob:SetPoint("TOPLEFT", stage, "TOPLEFT", 0, -BARH)
        item:ClearAllPoints()
        item:SetPoint("TOPLEFT", stage, "TOPLEFT", mw + SPACE, 0)
        local bw, bh = (box:GetWidth() or 760) - 40, BOXH - 30
        local s = math.min(1.4, bw / math.max(1, sw), bh / math.max(1, sh))
        stage:SetScale(s)
        stage:ClearAllPoints()
        stage:SetPoint("CENTER", holder, "CENTER", 0, 0)
      end
      Draw()
      if p.items then table.insert(p.items, { Refresh = Draw }) end
      stage:SetScript("OnShow", Draw)
      -- shown only while the box is on screen and wholly inside the page panel
      local function InView()
        if not box:IsVisible() then return false end
        local pt, pb, bt, bb = panel:GetTop(), panel:GetBottom(), box:GetTop(), box:GetBottom()
        if not (pt and pb and bt and bb) then return false end
        return bt <= pt + 2 and bb >= pb - 2
      end
      TO.InView = InView
      holder:SetScript("OnUpdate", function()
        local v = InView()
        if v and not stage:IsShown() then stage:Show() elseif not v and stage:IsShown() then stage:Hide() end
      end)
      stage:Hide()

      W.Buttons(pp, {
        { "Plain", function() TO.Look("plain") end, nil, "Only what the game and UpsiQuest put there: name, level, quest "
          .. "progress. Every extra below is switched off.", on = function() return TO.LookIs("plain") end },
        { "Neat", function() TO.Look("neat") end, nil, "Everything on, each value as short as it can be.",
          on = function() return TO.LookIs("neat") end },
        { "Everything", function() TO.Look("full") end, nil, "Everything on, each value in full.",
          on = function() return TO.LookIs("full") end },
        { "Reload for font / place", function() ReloadUI() end, nil, "The tooltip's place and status bar are set when you "
          .. "log in: changes to them show after a reload.", on = function() return TO.reload end },
      })
    end)
  end

  -- ---------------------------------------------------------------- page

  local CARD = { units = "Players and NPCs", mobs = "Enemy mobs", items = "Items", price = "Sell price", nodes = "Herbs, ore and skinning",
                 values = "How values read", colours = "Colours", box = "Font and box", place = "Where it shows",
                 when = "When it shows" }

  local function Quiet()
    if pfUI.tooltip and pfUI.tooltip.quiet then pfUI.tooltip.quiet.Apply() end
  end
  local function Build(p)
    W.Heading(p, "Tooltip", { about = "What every tooltip shows and how it looks. Pick a look with one click (Plain, "
      .. "Neat, Everything) or set each part yourself: show it always, only while Shift is held, or never. The box "
      .. "always grows to hold its lines." })
    Preview(p)
    O.CardTabs(p, {
      { "show", "What shows", "INV_Letter_15", { CARD.units, CARD.mobs, CARD.items, CARD.price, CARD.nodes } },
      { "look", "How it looks", "INV_Misc_Gem_Pearl_04", { CARD.values, CARD.colours, CARD.box } },
      { "place", "Where it shows", "INV_Misc_Map_01", { CARD.when, CARD.place } },
    })

    -- what shows
    W.Card(p, CARD.units, { tip = "The lines UpsiUI adds to a player's or NPC's tooltip." })
    Chk(p, "Health bar", "The bar above the tooltip.", CT, "u_hpbar")
    Chk(p, "Health numbers", "356 / 356 on the bar.", CT, "u_hptext")
    Chk(p, "Health always in %", "100% instead of the numbers.", CT, "alwaysperc")
    Chk(p, "Names in class colour", "Players' names in their class colour.", CT, "u_classname")
    Chk(p, "Border in their colour", "The tooltip's edge in the class / reaction colour. Off: the normal border.", CT, "u_border")
    Chk(p, "PvP rank title", "[Sergeant] after a player's name.", CT, "u_pvptitle")
    Chk(p, "Guild", "<Guild> under the name.", CT, "u_guild")
    Chk(p, "Guild rank", "The guild rank beside the guild, a star on the guild master.", CT, "extguild")
    Drop(p, "Their target", "Who they are targeting, under the name.", TARGET, CT, "u_target")
    Chk(p, "Movement speed", "How fast you, a player or an NPC moves: 100% is running on foot. Grey while standing still (ClassicAPI).", CT, "u_speed")
    Chk(p, "Who cast a buff", "\"Cast by\" on buff and debuff tooltips (ClassicAPI).", CT, "auracaster")

    W.Card(p, CARD.mobs, { tip = "An enemy's numbers (MobStats' formulas; MobStats' own lines are hidden while these are on)." })
    Drop(p, "Mob stats (all three)", "Never = none of the three below.", SHOWN, CT, "x_mobstats")
    Drop(p, "  Hits", "Its melee hit, how often and its damage per second, coloured by how hard it hits you.", SHOWN, CT, "x_mobhits")
    Drop(p, "  Armor", "Its armor and how much of your physical damage that takes off.", SHOWN, CT, "x_mobarmor")
    Drop(p, "  Resists", "How much of your spells each school's resistance takes. More than three schools: three a line.",
      SHOWN, CT, "x_mobresist")

    W.Card(p, CARD.items, { tip = "Item tooltips." })
    Drop(p, "Item level", "An item's level beside its name (ClassicAPI).", SHOWN, CT, "x_ilvl")
    Drop(p, "Where it drops", "Who drops the item and how often, where it is found, who sells it (UpsiQuest's "
      .. "database). Hold Shift for more of them.", SHOWN, CT, "x_sources")
    Drop(p, "Drops listed", "How many creatures \"Drops from\" names before \"N more - hold Shift\".",
      { { key = "1", label = "1" }, { key = "2", label = "2" }, { key = "3", label = "3" }, { key = "5", label = "5" }, { key = "8", label = "8" } },
      CT, "x_srcrows")
    Drop(p, "Disenchants into", "What the item turns into, the Enchanting it needs and what that is worth at the "
      .. "auction house.", DE, CT, "x_disenchant")
    Chk(p, "Item IDs", "The item's number in its tooltip (and the spell's on auras).", CT, "itemid")
    Chk(p, "How many you have", "Bags, bank and worn counts (and your other characters'). Takes a reload.", CT, "itemcount", Reload)
    Chk(p, "Always compare items", "The item you wear shows next to every item tooltip.", Sub("compare"), "showalways")
    Chk(p, "Compare base stats", "The comparison lists the base stats too.", Sub("compare"), "basestats")
    Chk(p, "Quest of a quest item", "Quest items name their quest.", Sub("questitem"), "showquest")
    Chk(p, "Quest item count", "How many a quest wants.", Sub("questitem"), "showcount")

    -- (22 Dec 2026, user: "make them able to edit it also")
    W.Card(p, CARD.price, { tip = "What a vendor gives you for an item, on its tooltip. The same look in your bags, on links and at the vendor." })
    Drop(p, "Sell price", "Where it shows. At a vendor the game always shows it.", { { key = "1", label = "Everywhere" },
      { key = "vendor", label = "Only at a vendor (or with Shift)" } }, Sub("vendor"), "show")
    Drop(p, "Price style", "Coins, or letters: 12s 84c.", { { key = "coins", label = "Coins" }, { key = "text", label = "Letters (12s 84c)" } },
      Sub("vendor"), "style")
    Chk(p, "\"Sell:\" in front", "The word before the price.", Sub("vendor"), "label")
    Chk(p, "Buy price too", "Sell and Buy, with the price of one for a stack. Off: hold Shift to see them.", Sub("vendor"), "showalways")
    Sld(p, "Coin size", nil, 8, 18, 1, Sub("vendor"), "coinsize", nil, O.Px)
    Color(p, "Number colour", "The numbers before the coins. Their font and size are the tooltip's (Font and box).", "color", Sub("vendor"))

    W.Card(p, CARD.nodes, { tip = "Gathering and skinning: the skill it needs against yours (red can't, orange / "
      .. "yellow / green how often it teaches you) and what it gives." })
    Drop(p, "Herbs and ore", "On a herb or ore node.", PROF, CT, "x_gather")
    Drop(p, "Skinning", "On a creature you can skin; what it gives once it is dead (or with Shift).", PROF, CT, "x_skin")

    -- how it looks
    W.Card(p, CARD.values, { tip = "How long each value is. Short keeps the tooltip narrow." })
    Drop(p, "Hits shown as", nil, HITS, CT, "x_hitsform")
    Drop(p, "Armor shown as", nil, ARMOR, CT, "x_armorform")
    Drop(p, "Resists shown as", nil, RESIST, CT, "x_resistform")
    Drop(p, "Skill shown as", "Herbs, ore and skinning.", SKIN, CT, "x_skinform")
    Chk(p, "Chances in colour", "Drop chances: likely green, fair white, rare grey. Off: all in the value colour.", CT, "x_chance")
    Chk(p, "Gap above the extras", "A blank line between the item's own lines and UpsiUI's.", CT, "x_gap")

    W.Card(p, CARD.colours, { tip = "The colours of UpsiUI's extra lines." })
    Color(p, "Labels", "Hits, Armor, Drops from, Skinning...", "x_labelcolor")
    Color(p, "Values", "The numbers on the right.", "x_valuecolor")
    Color(p, "Names", "Creatures, vendors and items in the lists.", "x_namecolor")
    Color(p, "Notes", "The grey words after a value (every 2.0s, you 123, zones).", "x_notecolor")
    W.Buttons(p, {
      { "Default colours", function()
        local c = CT()
        c.x_labelcolor, c.x_valuecolor, c.x_namecolor, c.x_notecolor = ".55,.75,1,1", "1,1,1,1", "1,1,1,1", ".55,.55,.55,1"
        if O.Refresh then O:Refresh() end
        Draw()
      end, nil, "Soft blue labels, white values and names, grey notes." },
      { "Gold labels", function()
        CT().x_labelcolor = "1,.82,0,1"
        if O.Refresh then O:Refresh() end
        Draw()
      end, nil, "Labels in the game's gold." },
    })

    W.Card(p, CARD.box, { tip = "The text and the box itself." })
    Chk(p, "Keep every line inside the box", "The box grows so no line runs past its edge (other add-ons' lines too).", CT, "x_fit")
    Drop(p, "Font", nil, DD("fonts"), CT, "font_tooltip", ApplyFont)
    Sld(p, "Text size", nil, 8, 20, 1, CT, "font_tooltip_size", ApplyFont, O.Px)
    Sld(p, "Background", "How solid the tooltip's background is.", 0, 1, .05, CT, "alpha", ApplyAlpha,
      function(v) return math.floor(v * 100 + .5) .. "%" end)
    Drop(p, "Health bar texture", "Takes a reload.", DD("uf_bartexture"), Sub("statusbar"), "texture", Reload)

    -- when and where it shows
    W.Card(p, CARD.when, { tip = "Hidden in combat, and how it goes away." })
    Drop(p, "In combat", "Hide tooltips while you fight.", { { key = "0", label = "Show them" },
      { key = "units", label = "Hide players and NPCs" }, { key = "all", label = "Hide every tooltip" } }, CT, "combat", Quiet)
    Chk(p, "Disappear at once", "The tooltip is gone as soon as the mouse leaves. Off: it fades out slowly, as the game does.", CT, "instant", Quiet)

    W.Card(p, CARD.place, { tip = "Where tooltips without a place of their own show. Takes a reload." })
    Drop(p, "Tooltip anchor", "Bottom right, above the right chat (dodges it), at the mouse, or your own spot.",
      DD("tooltip_position"), CT, "position", Reload)
    Drop(p, "At the mouse: side", nil, DD("tooltip_align"), CT, "cursoralign", Reload)
    Sld(p, "At the mouse: distance", nil, 0, 100, 1, CT, "cursoroffset", Reload, O.Px)
    W.Buttons(p, {
      { "Move the anchor", function()
        CT().position = "free"
        if O.frame and O.frame.Hide then O.frame:Hide() end
        if pfUI.unlock then pfUI.unlock:Show() end
      end, nil, "Sets the place to your own spot and opens layout mode: drag the Tooltip Anchor box, then click Done." },
    })
    O.TabFilter(p)
  end

  if pfUI.octonew and pfUI.octonew.Add then
    local A = pfUI.octonew.Add
    A({ id = "tipcombat", page = "tttips", card = CARD.when, label = "In combat", ver = "2.0.9",
        text = "Tooltip: hide it in combat (Where it shows)." })
    A({ id = "tipinstant", page = "tttips", card = CARD.when, label = "Disappear at once", ver = "2.0.9",
        text = "Tooltip: gone as soon as the mouse leaves, no slow fade (Where it shows)." })
    A({ id = "tipspeed", page = "tttips", card = CARD.units, label = "Movement speed", ver = "2.0.5",
        text = "Tooltip: how fast you, a player or an NPC moves (What shows > Units)." })
    A({ id = "tippage", page = "tttips", ver = "1.3.26",
        text = "Tooltip page: a live preview, Plain / Neat / Everything looks, every part on or off, its colours and form." })
    A({ id = "tipprice", page = "tttips", card = CARD.price, label = "Price style", ver = "1.7.11",
        text = "Tooltip: the sell price is coins everywhere again, in your own font, and you can change how it looks." })
    A({ id = "tipfit", page = "tttips", label = "Keep every line inside the box", ver = "1.3.26",
        text = "The tooltip grows so no line runs past its edge." })
    A({ id = "tiphits", page = "tttips", label = "Hits shown as", ver = "1.3.26", text = "Mob hits in full, short, hit only or dps only." })
    A({ id = "tiparmor", page = "tttips", label = "Armor shown as", ver = "1.3.26", text = "Mob armor in full, short, armor or share only." })
    A({ id = "tipcolours", page = "tttips", card = CARD.colours, label = CARD.colours, ver = "1.3.26",
        text = "Your own colours for the tooltip's labels, values, names and notes." })
    A({ id = "tipunits", page = "tttips", label = CARD.units, ver = "1.3.26",
        text = "Health bar, class colours, border, PvP title, guild and target: each on or off." })
  end

  O.replaced[T["Tooltip"]], O.replaced["Tooltip"] = true, true
  O:AddPage("Tooltip", "tttips", "Tooltip", Build)
end)
