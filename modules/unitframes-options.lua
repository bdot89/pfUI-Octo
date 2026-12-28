if UpsiUI_Skip then return end pfUI:RegisterModule("unitframes-options", "vanilla:tbc", function ()
  -- pfUI Octo :: the Unit Frames section (user, 22 Oct 2026: "this menu needs
  -- updating also and making smaller into managable order ... a nice clean
  -- preview box for all our unit frames ... tabs that you select which unit
  -- frame you want ... all parts of the unit frame must be clickable in the
  -- preview box taking you to their specific menus").
  -- Three pages instead of pfUI's fourteen: General (what all frames share),
  -- Frames (a tab per frame, a pinned preview of it, one card per part) and
  -- Click casting. Every setting of pfUI's Unit Frames category is here (that
  -- category is hidden) except the custom indicator list.
  -- The preview is pfUI's real unit frame (pfUI.uf:CreateUnitFrame) built on
  -- the chosen frame's settings, showing your own character (or your target /
  -- pet when you have one), in a layer of its own above the window. Sample
  -- buffs, debuffs, marks and glows are put on it so every part can be clicked.
  local OU = pfUI.octoui
  local W = OU and OU.W
  local O = OU and OU.Options
  if not W or not O or not O.AddPage or not pfUI.uf then return end
  local BUILD = {}
  local PfChk, PfSld = O.PfChk, O.PfSld

  local UF = { cur = "player" }
  pfUI.ufOcto = UF

  -- key (C.unitframes), tab label, pfUI.uf frame, frames in the preview,
  -- the unit it shows when it exists (else your own character)
  UF.UNITS = {
    { "player", "Player", "player", 1 },
    { "target", "Target", "target", 1, "target" },
    { "ttarget", "Target of target", "targettarget", 1, "targettarget" },
    { "tttarget", "Target's target's target", "targettargettarget", 1, "targettargettarget" },
    { "pet", "Pet", "pet", 1, "pet" },
    { "ptarget", "Pet target", "pettarget", 1, "pettarget" },
    { "focus", "Focus", "focus", 1, "target" },
    { "focustarget", "Focus target", "focustarget", 1, "targettarget" },
    { "group", "Party", "group", 1 },
    { "grouptarget", "Party targets", "group", 1 },
    { "grouppet", "Party pets", "group", 1, "pet" },
    { "raid", "Raid", "raid", 1 },
  }
  local BY = {}
  for _, u in ipairs(UF.UNITS) do BY[u[1]] = u end
  UF.BY = BY

  local function G() return C.unitframes end
  local function U() return C.unitframes[UF.cur] end
  local function Px(v) return v .. " px" end
  local function Pct(v) return math.floor(v * 100 + .5) .. "%" end
  local function Sec(v) return v .. " s" end
  -- a text size slider: 0 = not set (the size it would have anyway)
  function UF.SizeText(v) if (tonumber(v) or 0) <= 0 then return "Same" end return v .. " px" end
  local function Reload() if pfUI.gui then pfUI.gui.settingChanged = true end end

  -- octo (5 Nov 2026, Barbeque: Blizzard's unit frame broke after a class colour change in these
  -- options): a pfUI frame redone while the Blizzard frames are on is put away again and Blizzard's
  -- own frames are set up once more
  -- (9 Nov 2026, user: "clicking anything here resets the position of the unitframe in
  -- classic mode": the set-up puts Blizzard's frames back on their load-time points, so
  -- the places saved in layout mode go back on after it - BZ.Movers -> UpdateMovable)
  local function KeepBlizz()
    local BZ = pfUI.blizz
    if not (BZ and BZ.IsBlizz and BZ.IsBlizz("unitframes") and BZ.S and BZ.S.unitframes) then return end
    pcall(BZ.S.unitframes.blizz)
    if BZ.Movers then pcall(BZ.Movers, "unitframes", true) end
  end
  -- after a change: the real frame, then the preview
  function UF.Apply(key)
    local u = BY[key or UF.cur]
    local real = u and pfUI.uf[u[3]]
    if real and real.UpdateConfig then real:UpdateConfig() end
    if UF.mini then UF.mini.Reconfigure(key or UF.cur) end
    KeepBlizz()
    -- (a change to the frame being edited: the frames ticked under "Change together" too)
    if not key and UF.Mirror then UF.Mirror() end
  end
  -- (3 Dec 2026, user: "make sure ... runs SMOOTH") a setting row changed: the real frame and the preview are built
  -- again once, a moment later - a slider being dragged built them on every step. UF.Apply stays at once.
  local soon = CreateFrame("Frame")
  soon:Hide()
  soon:SetScript("OnUpdate", function()
    if (this.at or 0) > GetTime() then return end
    this:Hide()
    UF.Apply()
  end)
  function UF.ApplySoon()
    if soon:IsShown() then return end
    soon.at = GetTime() + .05
    soon:Show()
  end
  local function Up() UF.ApplySoon() end
  function UF.ApplyAll()
    for _, u in ipairs(UF.UNITS) do
      local real = pfUI.uf[u[3]]
      if real and real.UpdateConfig then real:UpdateConfig() end
    end
    if UF.mini then UF.mini.Reconfigure() end
    KeepBlizz()
  end

  local function Chk(p, label, desc, group, key, after) return PfChk(p, label, desc, group, key, after or Up) end
  local function Sld(p, label, desc, min, max, step, group, key, fmt, after) return PfSld(p, label, desc, min, max, step, group, key, after or Up, fmt) end
  -- (24 Nov 2026, EllesmereUI-like rows) lesser settings behind a "..." on the row just made
  local function More(p, title, build, tip) if W.More then return W.More(p, title, build, tip) end build(p) end
  local function Drop(p, label, desc, options, group, key, after)
    return W.Dropdown(p, label, desc, options, function() return group()[key] end, function(v)
      group()[key] = v
      ;(after or Up)()
    end)
  end
  local function Color(p, label, desc, group, key, after)
    return W.Color(p, label, desc, function()
      local r, g, b, a = GetStringColor(group()[key] or "1,1,1,1")
      return tonumber(r) or 1, tonumber(g) or 1, tonumber(b) or 1, tonumber(a) or 1
    end, function(r, g, b, a)
      group()[key] = string.format("%.2f,%.2f,%.2f,%.2f", r, g, b, a or 1)
      ;(after or Up)()
    end, function() return pfUI.ConfigDefault(group(), key) end)
  end
  -- pfUI's "key:label" dropdown lists (textures and fonts show as pictures)
  local function DD(name, kind)
    local out = {}
    local list = pfUI.gui and pfUI.gui.dropdowns and pfUI.gui.dropdowns[name]
    if type(list) == "function" then list = list() end
    for _, e in ipairs(list or {}) do
      local _, _, k, l = string.find(e, "^(.-):(.*)$")
      if k then
        local o = { key = k, label = l }
        if kind == "texture" then o.texture = k elseif kind == "font" then o.font = k end
        table.insert(out, o)
      end
    end
    return out
  end

  -- ---------------------------------------------------------------- preview

  -- what a click on each part opens (card titles on Frames)
  UF.GO = {
    frame = "Frame", hp = "Health bar", power = "Power bar", portrait = "Portrait",
    buffs = "Buffs", debuffs = "Debuffs",
    icons = "Icons", glow = "Glow and indicators", class = "Class and status", border = "Border and background",
    blizz = "Blizzard look", stance = "Stance and form", elite = "Painted art", paintborder = "Painted art",
  }
  -- each of the six texts opens the Texts card on its own tab (user, 23 Oct
  -- 2026: "Both called health text when clicked take to same menu")
  UF.TEXTS = { { "hpleft", "Health left" }, { "hpcenter", "Health middle" }, { "hpright", "Health right" },
    { "powerleft", "Power left" }, { "powercenter", "Power middle" }, { "powerright", "Power right" } }
  UF.text = "hpleft"
  UF.GHOST = .3
  UF.HOTLABEL = {
    class = "Class icon, badge or status", border = "Border and background", castbar = "Cast bar (opens Cast bars)",
    frame = "The frame", hp = "Health bar", power = "Power bar", portrait = "Portrait",
    hptext = "Health text", powertext = "Power text", buffs = "Buffs", debuffs = "Debuffs",
    icons = "Icon", glow = "Glow and indicators", blizz = "Blizzard portrait", stance = "Stance icon",
    elite = "Elite badge: crest, word or dragons", paintborder = "Painted frame border",
  }
  for _, t in ipairs(UF.TEXTS) do
    UF.GO[t[1]] = "Texts"
    UF.HOTLABEL[t[1]] = t[2] .. " text"
  end
  -- Shift + wheel: these sizes go up / down a pixel
  UF.SIZE = {
    hp = { "height", 4, 80 }, power = { "pheight", 0, 40 }, buffs = { "buffsize", 8, 40 },
    debuffs = { "debuffsize", 8, 40 }, icons = { "raidiconsize", 8, 160 }, -- (6 Dec 2026) raid marks to 160
  }
  -- a text's own font size (8 Nov 2026); 4th field = the size it has now
  -- when not set, so the first notch goes from there
  local function FontBase(cfg)
    if cfg.customfont == "1" then return tonumber(cfg.customfont_size) or 12 end
    return tonumber(C.global.font_unit_size) or 12
  end
  for _, t in ipairs(UF.TEXTS) do
    local pos = t[1]
    UF.SIZE[pos] = { "txt" .. pos .. "size", 6, 30, function(cfg) return pfUI.uf.TextSize(cfg, pos, FontBase(cfg)) end }
  end

  -- ---------------------------------------------------------------- sections
  -- (user, 25 Oct 2026: "there is no raid layout options easily accessible
  -- this menu is a bit of a mess can we tidy it up and scale the menu better
  -- so more is seen"). The Frames page had 19 cards in one long list under
  -- a preview that took half the window. Now a row of section tabs under the
  -- preview (purple: pick one) shows only that section's cards, opened:
  -- { key, tab label, picture, card titles in order }.
  local ICON = "Interface\\Icons\\"
  -- (19 Nov 2026, the ElvUI / EllesmereUI pilot; user: "the settings are generally quite messy ... look at how
  -- ellesmere and elv do their option lists"). Both name a frame's settings after the PARTS of the frame, the same
  -- list for every frame, in the order they sit on it (EllesmereUI: Display, Health bar, Power bar, Text, Portrait,
  -- Cast bar, Buffs and debuffs, Extras; ElvUI: General, Health, Power, Name, Portrait, Buffs, Debuffs, ...), and
  -- keep what every frame shares apart from one frame's own. Ours mixed both: "All frames: ..." cards sat in five
  -- of eight tabs and "Look" / "Blizzard" held parts of everything. Now the tabs are the frame's parts; the last one
  -- (shared = true, at the right end) holds every setting that is the same for all frames.
  -- (10 Dec 2026, user: "all the options and art for them should be in ONE PLACE AND EASY TO USE") the Looks page and
  -- Art > Unit frames are sections of this page now (cards: unitframes-looks.lua, art-manager.lua), and nothing is on
  -- it twice: size, icons on / off and buffs sit beside the preview, the rest on its one card below.
  UF.SECTIONS = {
    { "looks", "Looks", "INV_Misc_Gem_Diamond_01", { "Pick a look", "Portrait", "Health bar colour", "Blizzard look" }, open = 3 },
    { "art", "Painted art", "INV_Misc_Gem_Ruby_01", { "Painted art" } },
    { "bars", "Bars", "Spell_Holy_Heal02", { "Health bar", "Power bar", "Colours", "Heals and fading bar" } },
    { "text", "Text", "INV_Misc_Note_01", { "Texts", "Text colours and font" } },
    { "auras", "Buffs & debuffs", "Spell_Holy_WordFortitude", { "Buffs", "Debuffs", "Buff and dispel markers", "Dispel markers" } },
    { "icons", "Icons", "INV_Banner_01", { "Icons", "Class and status", "Stance and form" } },
    { "frame", "Fade & glow", "INV_Misc_Head_Human_01", { "Frame", "Border and background", "Glow and indicators", "Try it on the preview" } },
    { "raid", "Raid layout", "Spell_Holy_PrayerOfHealing", { "Raid layout", "Group labels", "Raid pets" } },
    { "all", "All frames", "INV_Misc_Gear_01", { "All frames: basics", "All frames: text", "All frames: colours",
      "All frames: class extras", "All frames: party and raid", "Enemy buffs" }, shared = true },
  }
  UF.sec = "looks"
  UF.SECTION_OF = {}
  for _, s in ipairs(UF.SECTIONS) do
    for _, title in ipairs(s[4]) do UF.SECTION_OF[title] = s[1] end
  end

  -- every card with a game picture (the UI rule: a picture on each card)
  UF.CARDICON = {
    ["Frame"] = "INV_Misc_Head_Human_01", ["Health bar"] = "Spell_Holy_Heal02", ["Painted art"] = "INV_Misc_Gem_Ruby_01", ["Pick a look"] = "INV_Misc_Gem_Diamond_01", ["Health bar colour"] = "INV_Misc_Gem_Emerald_02", ["Power bar"] = "INV_Potion_51",
    ["Portrait"] = "INV_Misc_Head_Dragon_01", ["All frames: text"] = "INV_Letter_15", ["Texts"] = "INV_Misc_Note_01",
    ["Text colours and font"] = "INV_Fabric_Silk_02", ["Buffs"] = "Spell_Holy_WordFortitude", ["Enemy buffs"] = "Spell_Holy_PowerWordShield",
    ["Debuffs"] = "Spell_Shadow_ShadowWordPain", ["Buff and dispel markers"] = "Spell_Holy_DispelMagic",
    ["Icons"] = "INV_Banner_01", ["Class and status"] = "INV_Misc_Bone_HumanSkull_01",
    ["Stance and form"] = "Ability_Warrior_DefensiveStance", ["Blizzard look"] = "INV_Misc_Head_Dragon_01",
    ["Glow and indicators"] = "Spell_Nature_WispSplode", ["Border and background"] = "INV_Misc_StoneTablet_05",
    ["Colours"] = "INV_Misc_Gem_Variety_01", ["All frames: colours"] = "INV_Misc_Gem_Ruby_02",
    ["Raid layout"] = "Spell_Holy_PrayerOfHealing", ["Raid pets"] = "Ability_Hunter_BeastCall", ["All frames: party and raid"] = "Spell_Nature_Rejuvenation",
    ["All frames: basics"] = "INV_Misc_Gear_01", ["All frames: class extras"] = "Ability_Druid_CatForm",
    -- (3 Dec 2026) cards split out of long ones
    ["Heals and fading bar"] = "Spell_Holy_FlashHeal",
    ["Dispel markers"] = "Spell_Holy_DispelMagic", ["Group labels"] = "INV_Misc_Note_02",
  }
  local function Card(p, title, o)
    o = o or {}
    if not o.icon and UF.CARDICON[title] then o.icon = ICON .. UF.CARDICON[title] end
    return W.Card(p, title, o)
  end

  -- only the cards of the section picked, one under the other (W.Card chains
  -- every card under the one before: hidden ones are skipped here)
  function UF.Filter(p)
    p = p or O.pages.ufframes
    if not p or not p.cards or not p.ufFirst then return end
    -- Find a setting: its card's section tab first
    p.onReveal = p.onReveal or function(e)
      local s = e.card and UF.SECTION_OF[e.card.title]
      if s then UF.more = true end
      if s and s ~= UF.sec then UF.SetSection(s, true) elseif s then UF.Filter() end
    end
    -- (12 Dec 2026, overhaul: "basics there in front of you") Simple: the preview and its two side columns are the
    -- page; the tab row and its cards wait behind one "More settings" button (UF.more, for this session)
    local row = UF.secTabs and UF.secTabs[1] and UF.secTabs[1]:GetParent()
    if row and not UF.moreBtn then
      local b = W.Button(row:GetParent(), "More settings", 180, 24)
      b:SetPoint("TOP", row, "TOP", 0, -2)
      b:SetScript("OnClick", function()
        UF.more = true
        UF.Filter()
      end)
      b:SetScript("OnEnter", function()
        GameTooltip:SetOwner(this, "ANCHOR_TOP")
        GameTooltip:AddLine("More settings")
        GameTooltip:AddLine("Looks, bars, text, buffs, icons, glow and the raid layout. The basics are beside the preview.", 1, 1, 1, 1)
        GameTooltip:Show()
      end)
      b:SetScript("OnLeave", function() GameTooltip:Hide() end)
      UF.moreBtn = b
    end
    local compact = W.IsSimple() and not UF.more
    if row then if compact then row:Hide() else row:Show() end end
    if UF.moreBtn then if compact then UF.moreBtn:Show() else UF.moreBtn:Hide() end end
    if compact then
      for _, c in ipairs(p.cards) do c.card:Hide() end
      p.relayout = UF.Filter
      p.sectionOf = UF.SECTION_OF
      p.last = p.ufFirst
      return
    end
    -- (in the section's own order, not the order the cards were built in)
    local byTitle = {}
    for _, c in ipairs(p.cards) do
      byTitle[c.title] = c
      if UF.SECTION_OF[c.title] ~= UF.sec or W.SimpleHidden(c) then c.card:Hide() end
    end
    -- (12 Dec 2026) Simple mode: this page lays its own cards out, so Simple asks it to again
    p.relayout = UF.Filter
    p.sectionOf = UF.SECTION_OF
    local prev, gap = p.ufFirst, 13
    for _, title in ipairs(UF.SectionCards(UF.sec)) do
      local c = byTitle[title]
      if c and not W.SimpleHidden(c) then
        c.card:ClearAllPoints()
        c.card:SetPoint("TOPLEFT", prev, "BOTTOMLEFT", 0, -gap)
        c.card:Show()
        prev, gap = c.card, 9
      end
    end
    p.last = prev
  end
  function UF.SectionCards(key)
    for _, s in ipairs(UF.SECTIONS) do if s[1] == key then return s[4] end end
    return {}
  end

  -- a section's cards, opened, from the top of the page
  function UF.SetSection(key, keepFolds)
    UF.sec = key
    UF.previewFill = nil
    local p = O.pages.ufframes
    if p then
      UF.Filter(p)
      local sb = getglobal((p.frame:GetName() or "") .. "ScrollBar")
      if sb then sb:SetValue(0) elseif p.frame.SetVerticalScroll then p.frame:SetVerticalScroll(0) end
    end
    -- (the raid layout is the raid frames': their preview)
    if key == "raid" and UF.cur ~= "raid" then
      UF.cur = "raid"
      if UF.mini then UF.mini.FitView() end
    end
    if O.Refresh then O:Refresh() end
  end

  -- ---------------------------------------------------------------- copy
  -- (user, 25 Oct 2026: "Everyframe that can match something like unit frame
  -- should have an option ... match the size, layout, style, art of another.
  -- Player and Target bars for example you can easily copy ALL the settings")
  -- A frame's settings in the parts the sections show: a key goes to the
  -- first part with a pattern it matches (keys of no part: Everything only).
  UF.COPYPARTS = {
    { "all", "Everything" },
    { "size", "Size and bars", { "^width$", "^height$", "^pheight$", "^pwidth$", "^pspace$", "^panchor$", "^poff",
      "^portrait", "bartexture$", "^invert", "^vertical", "^o_fade", "^overheal", "^healcolor$",
      "^o_hpframe$", "^o_pwframe$", "^o_hpfill$", "^o_pwfill$", "^o_clean$", "^o_port2d$" } },
    { "text", "Text", { "^txt", "^o_tc", "^healthcolor$", "^powercolor$", "^levelcolor$", "^classcolor$", "^customfont" } },
    { "auras", "Buffs and debuffs", { "^buff", "^debuff", "^o_buff[xy]$", "^o_bufflist$", "^o_buffwhite$", "^o_buffblack$", "^o_debuff[xy]$", "^cooldown_", "^selfdebuff$",
      "^o_purge$", "^o_flashexpire$", "^indicator", "^show_", "^all_" } },
    { "icons", "Icons and status", { "icon", "^showPVP$", "^happiness", "^o_happy", "^o_class", "^o_elite", "^o_crest$", "^o_dragon", "^o_status$",
      "^glow", "^square", "^hitindicator" } },
    { "look", "Look and colours", { "^o_border$", "^o_borderflip$", "^o_skin", "^o_grad", "^o_flash$", "^o_selhl$", "^o_hover", "^o_debuffhl$", "^o_curable$", "^defcolor$",
      "^custom", "color$", "^alpha_", "^faderange$" } },
  }
  -- never copied: where and whether it shows, the raid grid, click casting
  UF.NOCOPY = { visible = true, raidlayout = true, raidpadding = true, raidfill = true, raidgrouplabel = true,
    grouplabelxoff = true, grouplabelyoff = true, o_growx = true, o_growy = true }
  function UF.PartOf(key)
    if UF.NOCOPY[key] or string.find(key, "^clickcast") then return nil end
    for _, part in ipairs(UF.COPYPARTS) do
      for _, pat in ipairs(part[3] or {}) do
        if string.find(key, pat) then return part[1] end
      end
    end
    return "other"
  end
  -- copies part ("all" or a COPYPARTS key) of frame from's settings to frame
  -- to's; the values it had are kept for UF.Undo. Returns how many changed.
  -- (skip: a key pattern left out - layout mode's Match copies the bars, not the portrait)
  function UF.Copy(from, to, part, skip)
    local src, dst = C.unitframes[from], C.unitframes[to]
    if not src or not dst or from == to then return 0 end
    local was, n = {}, 0
    for k, v in pairs(src) do
      local pk = UF.PartOf(k)
      if pk and (part == "all" or pk == part) and not (skip and string.find(k, skip)) and type(v) ~= "table" and dst[k] ~= v then
        was[k] = dst[k] == nil and false or dst[k]
        dst[k] = v
        n = n + 1
      end
    end
    UF.lastCopy = { to = to, was = was, from = from, part = part }
    UF.Apply(to)
    if to == UF.cur and UF.TakeSnap then UF.TakeSnap() end
    return n
  end
  function UF.Undo()
    local lc = UF.lastCopy
    if not lc then return end
    local dst = C.unitframes[lc.to]
    for k, v in pairs(lc.was) do
      if v == false then dst[k] = nil else dst[k] = v end
    end
    UF.lastCopy = nil
    UF.Apply(lc.to)
    if lc.to == UF.cur and UF.TakeSnap then UF.TakeSnap() end
  end

  -- "Copy from...": first the frame to copy from, then what
  local function Label(key) return BY[key] and BY[key][2] or key end
  function UF.CopyMenu(anchor)
    W.CloseMenus()
    local to = UF.cur
    local opts = {}
    if UF.lastCopy then
      table.insert(opts, { key = "!undo", label = "Undo: " .. Label(UF.lastCopy.to) .. " as before the copy", icon = ICON .. "Spell_Nature_TimeStop" })
    end
    table.insert(opts, { label = "Copy into " .. Label(to) .. " from:", group = true })
    for _, u in ipairs(UF.UNITS) do
      if u[1] ~= to then table.insert(opts, { key = u[1], label = u[2] }) end
    end
    local m = W.Menu(anchor, opts, 210, function(from)
      if from == "!undo" then
        local lc = UF.lastCopy
        UF.Undo()
        DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r: " .. Label(lc.to) .. " is as it was before the copy.")
        if O.Refresh then O:Refresh() end
        return
      end
      local parts = { { label = "Copy from " .. Label(from) .. ":", group = true } }
      for _, part in ipairs(UF.COPYPARTS) do table.insert(parts, { key = part[1], label = part[2] }) end
      local m2 = W.Menu(anchor, parts, 210, function(part)
        local n = UF.Copy(from, to, part)
        local pl
        for _, cp in ipairs(UF.COPYPARTS) do if cp[1] == part then pl = cp[2] end end
        DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r: " .. Label(to) .. " now has " .. Label(from) .. "'s "
          .. string.lower(pl or part) .. " (" .. n .. " settings). Copy from... > Undo puts it back.")
        if O.Refresh then O:Refresh() end
      end)
      m2:Show()
      UF.copyMenu = m2
    end)
    m:Show()
    UF.copyMenu = m
    return m
  end

  -- "Reset...": the art off, or everything standard; one frame or all of them (unitframes-clean.lua does it)
  function UF.AfterLook(u)
    UF.Apply(u)
    if u == UF.cur and UF.TakeSnap then UF.TakeSnap() end
  end
  function UF.KeepOnReset(key) return UF.PartOf(key) == nil end
  function UF.ResetMenu(anchor)
    local CL = pfUI.ufClean
    if not CL then return end
    W.CloseMenus()
    local all = {}
    for _, u in ipairs(UF.UNITS) do table.insert(all, u[1]) end
    local name = Label(UF.cur)
    local opts = {}
    if table.getn(CL.undo) > 0 then
      table.insert(opts, { key = "undo", label = "Undo the last change", icon = ICON .. "Spell_Nature_TimeStop" })
    end
    table.insert(opts, { label = name, group = true })
    table.insert(opts, { key = "art", label = "Take the painted art off" })
    table.insert(opts, { key = "std", label = "Everything back to standard" })
    table.insert(opts, { label = "All frames", group = true })
    table.insert(opts, { key = "artall", label = "Take the painted art off" })
    table.insert(opts, { key = "stdall", label = "Everything back to standard" })
    local m = W.Menu(anchor, opts, 230, function(k)
      local what
      if k == "undo" then CL.Undo(UF.AfterLook) what = "The last change is undone."
      elseif k == "art" then CL.ClearArt({ UF.cur }, UF.AfterLook) what = name .. ": painted art off."
      elseif k == "std" then CL.Reset({ UF.cur }, UF.KeepOnReset, UF.AfterLook) what = name .. " is a standard frame again."
      elseif k == "artall" then CL.ClearArt(all, UF.AfterLook) what = "Painted art off on every frame."
      elseif k == "stdall" then CL.Reset(all, UF.KeepOnReset, UF.AfterLook) what = "Every frame is standard again." end
      if what then DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r: " .. what .. (k ~= "undo" and " Reset... > Undo puts it back." or "")) end
      if O.Refresh then O:Refresh() end
    end)
    m:Show()
    UF.resetMenu = m
    return m
  end

  -- the tabs, in the pinned strip under the preview
  -- "Copy from..." beside the frame picker (it acts on the frame picked there)
  function UF.CopyButton(row)
    local copy = W.Button(row, "Copy from...", 88, 22)
    copy:SetPoint("RIGHT", row, "RIGHT", 0, 0)
    if W.Tint then W.Tint(copy, "save") end
    W.Tip(copy, "Copy from another frame", "Give this frame the settings of another one: everything, or only its size and "
      .. "bars, text, buffs, icons or look. Position and whether it shows stay its own. The last copy can be undone here.")
    copy:SetScript("OnClick", function() UF.CopyMenu(this) end)
    UF.copyButton = copy
    return copy
  end

  -- (22 Dec 2026) the same section buttons as every other page (O.CardTabs), in one row; All frames, which every
  -- frame shares, gold at the right end. (19 Nov - 22 Dec: one framed bar of small words.)
  function UF.SectionTabs(p)
    local H = 26
    local row = W.Row(p, H, 0, 8)
    local K = W.C
    local tabs = {}
    local function Paint(b)
      W.Pick(b, b.key == UF.sec)
      if b.key == UF.sec then return end
      if b.hover then b.text:SetTextColor(1, 1, 1)
      elseif b.shared then b.text:SetTextColor(.92, .76, .34)
      else b.text:SetTextColor(K.text[1], K.text[2], K.text[3]) end
    end
    local function Lay()
      local n = table.getn(tabs)
      local inner = W.PW - (n - 1) * 4
      -- the names must fit one row: a size smaller (and tighter) when they would not
      local size, pad, total = 13, 16, 0
      for pass = 1, 4 do
        total = 0
        for _, b in ipairs(tabs) do
          b.text:SetFont(W.UIFont(), size)
          b.tabW = math.floor((b.text:GetStringWidth() or 50) + pad)
          total = total + b.tabW
        end
        if total <= inner or size <= 10 then break end
        size, pad = size - 1, 12
      end
      -- what is left over is shared out evenly; the last one takes the rest, so the row ends at the page's edge
      local per = math.max(0, math.floor((inner - total) / n))
      local x = 0
      for i, b in ipairs(tabs) do
        local w = b.tabW + per
        if i == n then w = math.max(b.tabW, W.PW - x) end
        b:SetWidth(w)
        b:ClearAllPoints()
        b:SetPoint("TOPLEFT", row, "TOPLEFT", x, 0)
        x = x + w + 4
        Paint(b)
      end
    end
    for i, s in ipairs(UF.SECTIONS) do
      local b = W.Button(row, s[2], 60, H)
      b.key = s[1]
      b.shared = s.shared
      b.text = b.label
      b.text:SetText(s[2])
      local tip = {}
      for _, t in ipairs(s[4]) do table.insert(tip, t) end
      b:SetScript("OnEnter", function()
        this.hover = true
        Paint(this)
        GameTooltip:SetOwner(this, "ANCHOR_TOP")
        GameTooltip:AddLine(this.text:GetText())
        if this.shared then
          GameTooltip:AddLine("Settings every frame shares.", .9, .75, .35, 1)
        else
          GameTooltip:AddLine("This frame's own: " .. (BY[UF.cur] and BY[UF.cur][2] or UF.cur) .. ".", .7, .7, .7, 1)
        end
        GameTooltip:AddLine("Shows: " .. table.concat(tip, ", ") .. ".", 1, 1, 1, 1)
        GameTooltip:Show()
      end)
      b:SetScript("OnLeave", function() this.hover = nil Paint(this) GameTooltip:Hide() end)
      b:SetScript("OnClick", function() UF.SetSection(this.key) end)
      tabs[i] = b
    end
    UF.secTabs = tabs
    Lay()
    table.insert(p.items, { Refresh = Lay })
    return row
  end

  -- ---------------------------------------------------------------- change together
  -- (19 Nov 2026, from EllesmereUI's group editing: ideas only) frames ticked here take every change made to the
  -- frame being edited, as it is made - set Player, Target and Focus up in one go. Only the keys Copy from... would
  -- copy (never whether it shows, its place, the raid grid or click casting). For this session only, so it never
  -- keeps changing frames after you have forgotten it.
  UF.linked = {}
  UF.TOGETHER = { "player", "target", "focus", "ttarget", "pet", "group", "raid", "all" }
  -- the frames a whole-look click changes: the one picked, and the ones lit under "Also change"
  function UF.Picked()
    local out = { UF.cur }
    for _, u in ipairs(UF.UNITS) do if u[1] ~= UF.cur and UF.linked[u[1]] then table.insert(out, u[1]) end end
    return out
  end
  function UF.AllLinked()
    for _, u in ipairs(UF.UNITS) do if u[1] ~= UF.cur and not UF.linked[u[1]] then return false end end
    return true
  end
  local function TakeSnap()
    local s = {}
    for k, v in pairs(U() or {}) do if type(v) ~= "table" then s[k] = v end end
    UF.snap, UF.snapKey = s, UF.cur
  end
  UF.TakeSnap = TakeSnap
  -- after a change to UF.cur: what changed goes to the linked frames too; returns the frames changed
  function UF.Mirror()
    if UF.snapKey ~= UF.cur or not UF.snap then TakeSnap() return {} end
    local src, hit = U(), {}
    for k, v in pairs(src) do
      if type(v) ~= "table" and UF.snap[k] ~= v and UF.PartOf(k) then
        for to in pairs(UF.linked) do
          local dst = C.unitframes[to]
          if to ~= UF.cur and dst and dst[k] ~= v then dst[k] = v hit[to] = true end
        end
      end
    end
    TakeSnap()
    local out = {}
    for to in pairs(hit) do UF.Apply(to) table.insert(out, to) end
    return out
  end
  -- (3 Dec 2026) a block beside the preview: a small capitals label, then the frames as framed chips that wrap
  -- onto a second line inside `width`. Returns the block (its height set).
  -- (3 Dec 2026, user: "The buttons look aweful and un alligned") inline: the label and the chips on one line, every
  -- chip the height of the Copy from... button beside it, so the row lines up
  function UF.TogetherBlock(p, parent, width, inline)
    local K = W.C
    local blk = CreateFrame("Frame", nil, parent)
    blk:SetWidth(width)
    local lab = W.Font(blk:CreateFontString(nil, "OVERLAY"), 10, K.label[1], K.label[2], K.label[3])
    lab:SetJustifyH("LEFT")
    lab:SetText("ALSO CHANGE")
    local note = W.Font(blk:CreateFontString(nil, "OVERLAY"), 11, K.dim[1], K.dim[2], K.dim[3])
    note:SetJustifyH("LEFT")
    local x0, y0 = 0, -16
    if inline then
      lab:SetPoint("LEFT", blk, "LEFT", 0, 0)
      x0, y0 = math.max(86, math.floor((lab:GetStringWidth() or 100) + 10)), 0
      note:SetPoint("LEFT", blk, "LEFT", x0, 0)
    else
      lab:SetPoint("TOPLEFT", blk, "TOPLEFT", 0, 0)
      lab:SetWidth(width)
      note:SetPoint("TOPLEFT", blk, "TOPLEFT", 0, -16)
      note:SetWidth(width)
    end
    note:SetText("Every setting on this tab is the same for all frames.")
    note:Hide()
    local chips = {}
    local function Paint(b)
      local me = b.key == UF.cur
      local on = me or UF.linked[b.key] or (b.key == "all" and UF.AllLinked())
      if me then
        b:SetBackdropColor(K.accent[1], K.accent[2], K.accent[3], .45)
        b:SetBackdropBorderColor(K.accent[1], K.accent[2], K.accent[3], 1)
        b.text:SetTextColor(1, 1, 1)
      elseif on then
        b:SetBackdropColor(K.accent[1], K.accent[2], K.accent[3], .2)
        b:SetBackdropBorderColor(K.accent[1], K.accent[2], K.accent[3], .8)
        b.text:SetTextColor(.92, .95, 1)
      else
        b:SetBackdropColor(K.field[1], K.field[2], K.field[3], 1)
        b:SetBackdropBorderColor(K.cardLine[1], K.cardLine[2], K.cardLine[3], 1)
        if b.hover then b.text:SetTextColor(.92, .92, .95) else b.text:SetTextColor(.62, .64, .7) end
      end
    end
    local x, y, CH = x0, y0, inline and 22 or 20
    -- (4 Dec 2026, user: "this bar should be better look neater all square") inline: every chip the same width,
    -- the row filled edge to edge
    local even = inline and math.floor((width - x0 - (table.getn(UF.TOGETHER) - 1) * 4) / table.getn(UF.TOGETHER)) or nil
    for _, key in ipairs(UF.TOGETHER) do
      local b = CreateFrame("Button", nil, blk)
      b.key = key
      W.Flat(b, K.field, 1, K.cardLine)
      b.text = W.Font(b:CreateFontString(nil, "OVERLAY"), 11, 1, 1, 1)
      b.text:SetPoint("CENTER", b, "CENTER", 0, 0)
      -- (10 Dec 2026, user's screenshot: the Raid chip ran under the ?) short names, so all seven fit
      b.text:SetText(key == "all" and "All" or inline and key == "ttarget" and "ToT" or BY[key] and BY[key][2] or key)
      local w = math.floor((b.text:GetStringWidth() or 40) + 18)
      if even and w > even then w = math.max(even, w - 12) end
      if even and even >= w - 6 then w = even end
      if not inline and x > 0 and x + w > width then x, y = 0, y - CH - 4 end
      b:SetWidth(w) b:SetHeight(CH)
      if inline then b:SetPoint("LEFT", blk, "LEFT", x, 0) else b:SetPoint("TOPLEFT", blk, "TOPLEFT", x, y) end
      x = x + w + 4
      b:SetScript("OnClick", function()
        if this.key == UF.cur then return end
        if this.key == "all" then
          local on = not UF.AllLinked()
          for _, u in ipairs(UF.UNITS) do UF.linked[u[1]] = on or nil end
        else
          UF.linked[this.key] = (not UF.linked[this.key]) or nil
        end
        TakeSnap()
        for _, c in ipairs(chips) do Paint(c) end
      end)
      b:SetScript("OnEnter", function()
        GameTooltip:SetOwner(this, "ANCHOR_TOP")
        local name = BY[this.key] and BY[this.key][2] or "Every frame"
        if this.key == UF.cur then
          GameTooltip:AddLine(name .. ": the frame you are editing")
        else
          GameTooltip:AddLine(name)
          GameTooltip:AddLine((UF.linked[this.key] or this.key == "all" and UF.AllLinked()) and "Lit: takes every change you make here. Click to stop."
            or (this.key == "all" and "Click: every frame takes every change you make to " or "Click: this frame takes every change you make to ") .. (BY[UF.cur] and BY[UF.cur][2] or UF.cur)
            .. " from now on (until you log out). Not its place or whether it shows.", 1, 1, 1, 1)
        end
        GameTooltip:Show()
        this.hover = true
        Paint(this)
      end)
      b:SetScript("OnLeave", function() GameTooltip:Hide() this.hover = nil Paint(this) end)
      table.insert(chips, b)
    end
    blk:SetHeight(inline and CH or (-y + CH))
    UF.togetherChips = chips
    table.insert(p.items, { Refresh = function()
      -- (nothing to share on the All frames tab: every setting there is everyone's already)
      local shared = UF.sec == "all"
      for _, c in ipairs(chips) do if shared then c:Hide() else c:Show() Paint(c) end end
      if shared then note:Show() lab:SetText("ALL FRAMES") else note:Hide() lab:SetText("ALSO CHANGE") end
      if UF.snapKey ~= UF.cur then TakeSnap() end
    end })
    return blk
  end

  -- (6 Dec 2026, user: "when you click on the power bar it should take you to the current setup it is skipping the art
  -- work style") a bar wearing painted art opens the Bar art card, the rest their own card
  function UF.HasBarArt(what)
    local c = U()
    if not c then return false end
    if what == "hp" then return (c.o_hpframe or "none") ~= "none" or (c.o_hpfill or "none") ~= "none" end
    if what == "power" then return (c.o_pwframe or "none") ~= "none" or (c.o_pwfill or "none") ~= "none" end
    return false
  end
  function UF.Open(what)
    local title = UF.GO[what] or "Frame"
    local AM = pfUI.artManager
    if UF.HasBarArt(what) then title = "Painted art" end
    if title == "Painted art" and AM then
      -- the gallery opens on what was clicked
      local c, k = U(), what == "power" and "pw" or "hp"
      if what == "elite" then AM.tab = c.o_elite == "dragon" and "dragon" or "crest"
      elseif what == "paintborder" then AM.tab = "border"
      else AM.tab = (c["o_" .. k .. "fill"] or "none") ~= "none" and k .. "fill" or k .. "frame" end
    end
    if title == "Texts" then
      UF.text = what
      if O.Refresh then O:Refresh() end
    end
    if pfUI.plates and pfUI.plates.OpenSection then
      pfUI.plates.OpenSection("ufframes", title)
    else
      O:Open("ufframes")
    end
  end

  -- sample auras so the buff and debuff rows can be seen and clicked
  local BUFFS = { "Spell_Holy_WordFortitude", "Spell_Nature_Regeneration", "Spell_Holy_MagicalSentry", "Spell_Holy_SealOfWisdom",
    "Spell_Nature_LightningShield", "Spell_Holy_PowerWordShield" }
  local DEBUFFS = { "Spell_Shadow_ShadowWordPain", "Spell_Nature_Slow", "Spell_Fire_Immolation", "Spell_Shadow_CurseOfTounges" }

  -- the preview's frames draw in their own layer (pfUI puts unit frames on
  -- MEDIUM and parts on BACKGROUND, under the options window)
  -- (3 Dec 2026, user: "cant move the icons and text anymore in there") and none of its parts take the mouse: pfUI's
  -- buff buttons and bar frames caught the clicks meant for the drag spots (UF.Mini's Hot) over them
  -- (6 Dec 2026, user with the dark player preview: "look at the buffs and bars can we put them on top so they are
  -- clear") moving pfUI's frames to FULLSCREEN left their levels as they were, and the dark backdrop frames (pfUI's
  -- CreateBackdrop children) came out above the bars and the buff icons. Every frame now gets its level from its place
  -- in the tree: a backdrop just under its owner, bars and icons over the owner's own fill.
  local function Restrata(f, lvl, owner)
    if f.SetFrameStrata then f:SetFrameStrata("FULLSCREEN") end
    -- (6 Dec 2026, user: preview "still the same" dark) the "Healthbar Embedded" portrait is a 3D model over the health
    -- bar at 10% alpha; a model ignores its parent's alpha in the preview's layer and drew as a dark sheet over the bar.
    -- In the preview that model stays hidden while the portrait is embedded (side portraits still show).
    local pt = f.portrait
    if pt and pt.model and f.config and not pt.octoPreviewHide then
      pt.octoPreviewHide = true
      local owner2 = f
      local function Embedded() return owner2.config and owner2.config.portrait == "bar" end
      -- pfUI's refresh calls model:Show() itself (api\unitframes.lua portrait part): the model's own Show says no
      local mshow = pt.model.Show
      pt.model.Show = function(self) if Embedded() then self:Hide() return end mshow(self) end
      local show = pt.Show
      pt.Show = function(self)
        show(self)
        if not Embedded() then mshow(self.model) end
      end
      if Embedded() then pt.model:Hide() end
    end
    if f.EnableMouse and not f.octoHotSpot then f:EnableMouse(false) end
    if f.EnableMouseWheel and not f.octoHotSpot then f:EnableMouseWheel(false) end
    if not lvl then
      local par = f.GetParent and f:GetParent()
      lvl = ((par and par.GetFrameLevel and par:GetFrameLevel()) or 1) + 1
    end
    if f.SetFrameLevel and not f.octoHotSpot then f:SetFrameLevel(lvl) end
    -- (6 Dec 2026, user: "NOTHING HAS CHANGED ... we already have on other pages") the nameplate previews' fix (8 Nov,
    -- P.Raise): pfUI's dark backdrop frame goes see-through and is drawn as textures on the parent instead, under the
    -- bar / icon whatever the client does with frame levels. Bars, buffs, debuffs and the frame itself.
    local OW = pfUI.octoui and pfUI.octoui.W
    if f.backdrop and OW and OW.Underlay then OW.Underlay(f) end
    for _, kid in ipairs({ f:GetChildren() }) do
      if kid == f.backdrop then
        Restrata(kid, math.max(1, lvl - 1), f)
      elseif kid == f.backdrop_shadow or (owner and kid == owner.backdrop_shadow) then
        -- (the shadow hangs off the backdrop: under it)
        Restrata(kid, math.max(1, lvl - 1))
      else
        local bump = (kid.GetObjectType and (kid:GetObjectType() == "StatusBar" or kid:GetObjectType() == "Button")) and 3 or 2
        Restrata(kid, lvl + bump)
      end
    end
  end
  -- a preview frame does nothing on its own: no clicks, tooltips or updates
  local function Tame(f)
    f:SetScript("OnClick", nil)
    f:SetScript("OnEnter", nil)
    f:SetScript("OnLeave", nil)
    f:SetScript("OnUpdate", nil)
    f:EnableMouse(false)
    Restrata(f)
    if pfUI.ufClean then pfUI.ufClean.Levels(f) end
  end
  UF.Tame = Tame

  function UF.Mini(box)
    local M = { sets = {} }
    UF.mini = M
    -- (3 Dec 2026, user: frames drawn outside the box, "Shouldnt be able to drag it out the preview box") the
    -- preview draws inside a clip the size of the box: nothing of it shows outside. No fill on the clip or the
    -- canvas (bright previews: the dark fill is the box's own backdrop, in the window's layer).
    local clip = CreateFrame("ScrollFrame", nil, box)
    clip:SetAllPoints(box)
    clip:SetFrameStrata("FULLSCREEN")
    local canvas = CreateFrame("Frame", nil, clip)
    canvas:SetWidth(box:GetWidth() or 256)
    canvas:SetHeight(box:GetHeight() or 256)
    clip:SetScrollChild(canvas)
    local holder = CreateFrame("Frame", nil, canvas)
    holder:SetAllPoints(box)
    holder:SetFrameStrata("FULLSCREEN")
    holder:SetFrameLevel(1)
    local stage = CreateFrame("Frame", nil, holder)
    stage:SetWidth(10)
    stage:SetHeight(10)
    stage:SetPoint("CENTER", box, "CENTER", 0, 0)
    M.stage, M.zoom, M.dx, M.dy = stage, 1.4, 0, 0
    stage:SetScale(M.zoom)
    local cap = holder:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    cap:SetPoint("TOPLEFT", box, "TOPLEFT", 8, -6)
    cap:SetTextColor(.6, .6, .6)
    M.cap = cap

    -- ------------------------------------------------ the view
    -- (user, 22 Oct 2026: "could we have mouse controls ... zoom and drag
    -- ... an alt scroll"): Alt + wheel zooms, dragging empty space (or a
    -- part that has no place of its own) moves the view, a double-click
    -- fits it again. While zoomed in, frames that do not fit wholly in the
    -- box are hidden, so nothing shows outside it.
    M.manual = nil
    -- (3 Dec 2026) the view can not be moved off the box: the middle of the frames stays inside its inner part
    local function Clamp()
      local z = M.zoom or 1
      local hw, hh = (box:GetWidth() or 256) * .38 / z, (box:GetHeight() or 256) * .38 / z
      M.dx = math.max(-hw, math.min(hw, M.dx))
      M.dy = math.max(-hh, math.min(hh, M.dy))
    end
    M.Clamp = Clamp
    -- (22 Dec 2026, "pixel perfect") fitted by itself the picture is drawn at a quarter step of the real frame's size
    -- (1x, 1.25x, 1.5x ...), so borders and gaps stay even; the wheel still zooms freely
    local function Whole(z)
      z = math.max(.35, math.min(2, z))
      local k = (holder:GetEffectiveScale() or 1) / ((UIParent and UIParent:GetEffectiveScale()) or 1)
      if k <= 0 or z * k < .5 then return z end
      return math.floor(z * k * 4 + .001) / 4 / k
    end
    local function Zoom(step)
      local z1 = M.zoom
      local z2 = math.max(.5, math.min(3, z1 * (step > 0 and 1.15 or 1 / 1.15)))
      M.manual = true
      M.dx, M.dy = M.dx * z1 / z2, M.dy * z1 / z2
      M.zoom = z2
      Clamp()
      stage:SetScale(z2)
      stage:ClearAllPoints()
      stage:SetPoint("CENTER", box, "CENTER", M.dx, M.dy)
    end
    M.Zoom = Zoom
    function M.FitView()
      M.manual = nil
      if M.sets[UF.cur] then for _, f in ipairs(M.sets[UF.cur].frames) do f.octoOut = nil end end
    end
    -- start moving the view from the cursor (the frame running it gets an OnUpdate)
    local function PanStart(fr)
      local cx, cy = GetCursorPosition()
      fr.pan = { cx, cy, M.dx, M.dy }
    end
    local function PanMove(fr)
      local p = fr.pan
      if not p then return end
      local cx, cy = GetCursorPosition()
      local k = stage:GetEffectiveScale() or 1
      local dx, dy = (cx - p[1]) / k, (cy - p[2]) / k
      if not fr.moved and math.abs(dx) + math.abs(dy) < 3 / k then return end
      fr.moved = true
      M.manual = true
      M.dx, M.dy = p[3] + dx, p[4] + dy
      Clamp()
      stage:ClearAllPoints()
      stage:SetPoint("CENTER", box, "CENTER", M.dx, M.dy)
    end
    -- (25 Oct 2026, user: "if you scroll outside of anything you can edit
    -- it will zoom" - the plain wheel zooms now, Alt is not needed)
    local function Wheel(fr)
      Zoom(arg1 or 0)
    end
    M.Wheel = Wheel

    -- empty space of the box: moves the view, double-click fits it
    local pan = CreateFrame("Button", nil, holder)
    pan:SetAllPoints(box)
    pan:SetFrameLevel(2)
    pan:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    pan:SetScript("OnClick", function()
      if arg1 ~= "RightButton" or this.moved then return end
      W.ByClick(function() UF.Open("frame") end, { name = (BY[UF.cur] and BY[UF.cur][2] or UF.cur) .. " frame", extra = UF.Quick("frame") })
    end)
    pan:SetScript("OnMouseDown", function()
      this.moved = nil
      PanStart(this)
      this:SetScript("OnUpdate", function() PanMove(this) end)
    end)
    pan:SetScript("OnMouseUp", function()
      this.pan = nil
      this:SetScript("OnUpdate", nil)
    end)
    pan:SetScript("OnDoubleClick", function() M.FitView() end)
    pan:EnableMouseWheel(true)
    pan:SetScript("OnMouseWheel", function() Wheel(this) end)
    M.pan = pan

    -- "Fit" in the box's corner
    local fitb = CreateFrame("Button", nil, holder)
    fitb:SetFrameLevel(120) -- (above the drag spots: set + 60 + up to 30)
    fitb:SetWidth(54)
    fitb:SetHeight(16)
    fitb:SetPoint("TOPRIGHT", box, "TOPRIGHT", -6, -4)
    fitb.text = fitb:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    fitb.text:SetAllPoints(fitb)
    fitb:SetScript("OnClick", function() M.FitView() end)
    fitb:SetScript("OnEnter", function() this.text:SetTextColor(1, 1, 1) end)
    fitb:SetScript("OnLeave", function() this.text:SetTextColor(.6, .6, .6) end)
    fitb.text:SetTextColor(.6, .6, .6)
    M.fitb = fitb

    -- ------------------------------------------------ parts you can move
    -- drag = { x key, y key, x factor, y factor, put-back x, put-back y }:
    -- a pixel on screen is that many units of the setting (pfUI moves the
    -- left / right texts two pixels per unit, and the right one inwards)
    local pp = GetPerfectPixel and GetPerfectPixel() or 1
    UF.DRAG = {
      raidIcon = { "raidiconoffx", "raidiconoffy", 1, 1, "0", "20" },
      pvpIcon = { "pvpiconoffx", "pvpiconoffy", 1, 1, "0", "0" },
      power = { "poffx", "poffy", 1, 1 / pp, "0", "0" },
      hpLeftText = { "txthpleftoffx", "txthpleftoffy", .5, 1, "0", "0" },
      hpCenterText = { "txthpcenteroffx", "txthpcenteroffy", 1, 1, "0", "0" },
      hpRightText = { "txthprightoffx", "txthprightoffy", -.5, 1, "0", "0" },
      powerLeftText = { "txtpowerleftoffx", "txtpowerleftoffy", .5, 1, "0", "0" },
      powerCenterText = { "txtpowercenteroffx", "txtpowercenteroffy", 1, 1, "0", "0" },
      powerRightText = { "txtpowerrightoffx", "txtpowerrightoffy", -.5, 1, "0", "0" },
      -- (buffs / debuffs: the corner is picked on their card; dragging moves the row
      -- freely - user, 23 Oct 2026: "i cant move the buffs")
      buffs = { "o_buffx", "o_buffy", 1, 1, "0", "0" },
      debuffs = { "o_debuffx", "o_debuffy", 1, 1, "0", "0" },
    }

    -- Parts that only come in set places (buffs in a corner, the portrait
    -- left / right / on the bar, the class icon, the elite badge) are dragged
    -- too: where the mouse is over the frame picks the place.
    -- (user, 22 Oct 2026: drag and right-click put-back on buffs and portrait)
    -- pick(rx, ry): rx / ry = the mouse across / up the frame, 0 - 1
    local function Corner(rx, ry) return (ry >= .5 and "TOP" or "BOTTOM") .. (rx < .5 and "LEFT" or "RIGHT") end
    -- each frame's own first settings (api/config.lua), for right-click
    local DEFAULTS = {
      group = { buffs = "BOTTOMLEFT", debuffs = "BOTTOMLEFT", portrait = "off" },
      raid = { buffs = "off", debuffs = "off", portrait = "off" },
      grouptarget = { portrait = "off" }, grouppet = { portrait = "off" },
    }
    local function Default(key)
      local d = DEFAULTS[UF.cur]
      if d and d[key] then return d[key] end
      if key == "o_classicon" then return "none" end
      if key == "o_elitepos" then return "TOPRIGHT" end
      if key == "portrait" then return "bar" end
      return "TOPLEFT"
    end
    UF.PLACES = {
      buffs = { key = "buffs", pick = Corner },
      debuffs = { key = "debuffs", pick = Corner },
      portrait = { key = "portrait", pick = function(rx) return (rx < .25 and "left") or (rx > .75 and "right") or "bar" end },
      class = { key = "o_classicon", pick = function(rx, ry)
        if ry >= .5 then return rx < .5 and "TOPLEFT" or "TOPRIGHT" end
        return rx < .5 and "LEFT" or "RIGHT"
      end },
      elite = { key = "o_elitepos", pick = function(rx) return rx < .5 and "TOPLEFT" or "TOPRIGHT" end },
    }
    UF.Default = Default

    -- where the mouse is over frame f: 0 - 1 across and up
    local function Over(f)
      local k = f:GetEffectiveScale() or 1
      local l, b, w, h = f:GetLeft(), f:GetBottom(), f:GetWidth(), f:GetHeight()
      if not (l and b and w and h) or w <= 0 or h <= 0 then return .5, .5 end
      local cx, cy = GetCursorPosition()
      return (cx - l * k) / (w * k), (cy - b * k) / (h * k)
    end
    UF.Over = Over

    local function DragStart(h)
      local cfg = U()
      local d = h.drag
      local cx, cy = GetCursorPosition()
      h.down = { cx, cy, tonumber(cfg[d[1]]) or 0, tonumber(cfg[d[2]]) or 0 }
      h.moved = nil
      -- snap lines (user, 31 Oct 2026: "put my mana bar over health bar they
      -- will snap together"): the part's own edges / middle at the start, and
      -- every other part of the same frame, in that frame's units
      local k = (h.f and h.f:GetEffectiveScale()) or 1
      local function Lines(r)
        local s = (r:GetEffectiveScale() or 1) / k
        local l, rt, t, b = r:GetLeft(), r:GetRight(), r:GetTop(), r:GetBottom()
        if not (l and rt and t and b) then return end
        return { l * s, (l + rt) / 2 * s, rt * s }, { b * s, (b + t) / 2 * s, t * s }
      end
      h.snapX, h.snapY = Lines(h)
      h.toX, h.toY = {}, {}
      local set = h:GetParent()
      for _, o in ipairs(set and set.hots or {}) do
        if o ~= h and o.f == h.f and o:IsShown() then
          local xs, ys = Lines(o)
          if xs then
            for i = 1, 3 do table.insert(h.toX, xs[i]) table.insert(h.toY, ys[i]) end
          end
        end
      end
    end
    -- the move pulled onto the nearest line within 6 px (Alt = free)
    local function Snap(h, dx, dy)
      if IsAltKeyDown() or not h.snapX then return dx, dy end
      local function Pull(own, to, d)
        local best
        for i = 1, 3 do
          for _, v in ipairs(to) do
            local gap = v - (own[i] + d)
            if math.abs(gap) <= 6 and (not best or math.abs(gap) < math.abs(best)) then best = gap end
          end
        end
        return d + (best or 0)
      end
      return Pull(h.snapX, h.toX, dx), Pull(h.snapY, h.toY, dy)
    end
    local function DragMove(h)
      local s = h.down
      if not s then return end
      local cx, cy = GetCursorPosition()
      local k = (h.f and h.f:GetEffectiveScale()) or stage:GetEffectiveScale() or 1
      local dx, dy = (cx - s[1]) / k, (cy - s[2]) / k
      if not h.moved and math.abs(dx) + math.abs(dy) < 3 then return end
      -- (3 Dec 2026) a part goes no further than the box: outside it the drag waits for the mouse to come back
      do
        local bk = box:GetEffectiveScale() or 1
        local bl, br, bt, bb = box:GetLeft(), box:GetRight(), box:GetTop(), box:GetBottom()
        if bl and br and bt and bb and br > bl and bt > bb then
          local mx, my = cx / bk, cy / bk
          if mx < bl or mx > br or my < bb or my > bt then return end
        end
      end
      h.moved = true
      M.dragging = true
      -- a part with set places: the place under the mouse
      if h.drag.pick then
        local cfg = U()
        local rx, ry = Over(h.f)
        local v = h.drag.pick(rx, ry)
        if cfg[h.drag.key] ~= v then
          cfg[h.drag.key] = v
          M.Reconfigure(UF.cur)
        end
        return
      end
      local d, cfg = h.drag, U()
      dx, dy = Snap(h, dx, dy)
      local nx = tostring(math.floor(s[3] + dx * d[3] + .5))
      local ny = tostring(math.floor(s[4] + dy * d[4] + .5))
      if cfg[d[1]] == nx and cfg[d[2]] == ny then return end
      cfg[d[1]], cfg[d[2]] = nx, ny
      -- (the preview follows the mouse; the real frame on letting go)
      if (h.next or 0) < GetTime() then
        h.next = GetTime() + .04
        M.Reconfigure(UF.cur)
      end
    end
    local function DragStop(h)
      h.down = nil
      M.dragging = nil
      if h.moved then Up() end
    end

    -- a clickable spot over a part
    local function Hot(set, region, what, level, f, drag)
      local h = CreateFrame("Button", nil, set)
      h.octoHotSpot = true
      -- (3 Dec 2026) well above every part pfUI builds, so the spot always gets the mouse
      h:SetFrameLevel((set:GetFrameLevel() or 1) + 60 + (level or 30))
      if region then h:SetAllPoints(region) end
      h.region, h.what, h.f, h.drag = region, what, f, drag
      h.hl = h:CreateTexture(nil, "OVERLAY")
      h.hl:SetAllPoints(h)
      h.hl:SetTexture("Interface\\Buttons\\WHITE8X8")
      local ar, ag, ab = .2, .55, .9
      if GetAccentColor then ar, ag, ab = GetAccentColor() end
      -- (4 Dec 2026, user: buffs "when i click they go dark") the hover mark ADDS light, never a tint over the part,
      -- and goes whenever the mouse is not on it (a click rebuilds the page, so OnLeave did not always come)
      h.hl:SetBlendMode("ADD")
      h.hl:SetVertexColor(ar, ag, ab, .22)
      h.hl:Hide()
      h:SetScript("OnHide", function() this.hl:Hide() end)
      h:SetScript("OnEnter", function()
        this.hl:Show()
        GameTooltip:SetOwner(this, "ANCHOR_TOP")
        GameTooltip:AddLine(UF.HOTLABEL[this.what] or this.what)
        if this.region and this.region.octoGhost then
          GameTooltip:AddLine("Switched off: click to pick it", .4, 1, .4)
        end
        if UF.HasBarArt(this.what) then GameTooltip:AddLine("Click: its painted art (outline and fill)", 1, 1, 1)
        else GameTooltip:AddLine("Click: its settings", 1, 1, 1) end
        if this.drag then
          GameTooltip:AddLine("Drag: move it", 1, 1, 1)
        else
          GameTooltip:AddLine("Drag: move the view", .7, .7, .7)
        end
        GameTooltip:AddLine("Right-click: all its options", 1, 1, 1)
        if UF.SIZE[this.what] then GameTooltip:AddLine("Shift + mouse wheel: bigger / smaller", 1, 1, 1) end
        GameTooltip:AddLine("Alt + mouse wheel: zoom", .7, .7, .7)
        GameTooltip:Show()
      end)
      h:SetScript("OnLeave", function() this.hl:Hide() GameTooltip:Hide() end)
      h:RegisterForClicks("LeftButtonUp", "RightButtonUp")
      h:SetScript("OnMouseDown", function()
        if arg1 == "RightButton" then return end
        this.moved = nil
        if this.drag then DragStart(this) else PanStart(this) end
        this:SetScript("OnUpdate", function()
          if this.drag then DragMove(this) else PanMove(this) end
        end)
      end)
      h:SetScript("OnMouseUp", function()
        this:SetScript("OnUpdate", nil)
        this.pan = nil
        if this.drag then DragStop(this) end
      end)
      h:SetScript("OnClick", function()
        -- a drag is not a click
        local moved = this.moved
        this.moved = nil
        if moved and arg1 ~= "RightButton" then return end
        local what, d, onclick = this.what, this.drag, this.onclick
        W.ByClick(function() if onclick then onclick() else UF.Open(what) end end, {
          name = (BY[UF.cur] and BY[UF.cur][2] or UF.cur) .. ": " .. string.lower(UF.HOTLABEL[what] or what),
          extra = arg1 == "RightButton" and not onclick and UF.Quick(what) or nil,
          back = d and function()
            local cfg = U()
            if d.pick then cfg[d.key] = Default(d.key) else cfg[d[1]], cfg[d[2]] = d[5], d[6] end
            Up()
          end or nil })
      end)
      h:EnableMouseWheel(true)
      h:SetScript("OnMouseWheel", function()
        local s = UF.SIZE[this.what]
        if IsShiftKeyDown() and s then
          local cfg = U()
          local now = tonumber(cfg[s[1]]) or 0
          if s[4] and now <= 0 then now = s[4](cfg) end
          local v = now + (arg1 or 0)
          cfg[s[1]] = tostring(math.max(s[2], math.min(s[3], v)))
          Up()
        else
          Wheel(this)
        end
      end)
      table.insert(set.hots, h)
      return h
    end
    M.Hot = Hot

    -- a text's spot: as wide as its words, where they sit on the bar
    local function TextSpot(h, fs, just)
      local text = fs:GetText()
      local w = fs:GetStringWidth() or 0
      if not fs:IsVisible() or not text or text == "" or w <= 0 then h:Hide() return end
      local _, size = fs:GetFont()
      h:ClearAllPoints()
      h:SetWidth(w + 4)
      h:SetHeight((tonumber(size) or 10) + 4)
      if just == "LEFT" then h:SetPoint("LEFT", fs, "LEFT", -2, 0)
      elseif just == "RIGHT" then h:SetPoint("RIGHT", fs, "RIGHT", 2, 0)
      else h:SetPoint("CENTER", fs, "CENTER", 0, 0) end
      h:Show()
    end

    -- the data a frame shows: the real unit when it exists, else you
    local function DataUnit(key)
      local u = BY[key]
      if u and u[5] and UnitExists(u[5]) then return u[5] end
      return "player"
    end

    -- sample buffs, debuffs, icons and glow on top of what pfUI shows
    local function Samples(f, cfg)
      local function Row(list, icons, limit)
        if not list then return end
        local n = math.min(table.getn(icons), tonumber(limit) or 0)
        for i = 1, n do
          local b = list[i]
          if b and not b:IsShown() then
            b.texture:SetTexture("Interface\\Icons\\" .. icons[i])
            if b.stacks then b.stacks:SetText("") end
            b:Show()
          end
        end
      end
      Row(f.buffs, BUFFS, math.min(tonumber(cfg.bufflimit) or 0, tonumber(cfg.buffperrow) or 8))
      Row(f.debuffs, DEBUFFS, math.min(tonumber(cfg.debufflimit) or 0, tonumber(cfg.debuffperrow) or 8))
      -- (19 Nov 2026, user: "stuff in the preview but blanked out so we can choose there to get into the options")
      -- a part that is switched off shows faded; its spot says so and a click opens the setting that switches it on
      local function Ghost(region, on)
        if not region then return end
        region.octoGhost = (not on) or nil
        region:SetAlpha(on and 1 or UF.GHOST)
        region:Show()
      end
      if f.raidIcon then
        if SetRaidTargetIconTexture then SetRaidTargetIconTexture(f.raidIcon.texture, 8) end
        Ghost(f.raidIcon, cfg.raidicon == "1")
      end
      -- the extras (unitframes-octo.lua): an elite badge to look at, faded when off (octoGhostElite)
      local X = pfUI.ufExtras
      if X and f.octoElite then
        f.octoForceElite = "elite"
        f.octoGhostElite = true
        X.Update(f)
      end
      -- (unitframes-blizz.lua) the Blizzard ring / dragon and a stance to look at
      local BZ = pfUI.ufBlizz
      if BZ then
        f.octoForceStance = cfg.o_stance == "1" and "Interface\\Icons\\Ability_Warrior_DefensiveStance" or nil
        if f.bz and f.bz.on then BZ.Update(f) end
        BZ.StanceUpdate(f)
      end
      -- (4 Dec 2026, user: "look how dark the preview is ... should never happen") a 3D model inside the preview's
      -- clip (a ScrollFrame) draws as a black block, and "Healthbar Embedded" laid it over the whole bar: the preview
      -- shows the flat picture instead, at the real frame's place and strength
      if f.portrait and f.portrait.model and f.portrait.tex then
        f.portrait.model:Hide()
        if cfg.portrait and cfg.portrait ~= "off" then
          f.portrait.tex:Show()
          if SetPortraitTexture then SetPortraitTexture(f.portrait.tex, "player") end
        end
      end
      Ghost(f.leaderIcon, cfg.leadericon == "1")
      Ghost(f.lootIcon, cfg.looticon == "1")
      Ghost(f.pvpIcon, cfg.showPVP == "1")
      if f.happinessIcon and UF.cur == "pet" and cfg.happinessicon and cfg.happinessicon ~= "0" then f.happinessIcon:Show() end
      if f.glow then
        if cfg.glowaggro == "1" then
          f.glow:SetBackdropBorderColor(1, .2, 0)
          f.glow:Show()
        elseif cfg.glowcombat == "1" then
          f.glow:SetBackdropBorderColor(1, 1, .2)
          f.glow:Show()
        else
          f.glow:Hide()
        end
      end
      if f.combat then
        if cfg.squareaggro == "1" then
          f.combat.tex:SetTexture(1, .2, 0)
          f.combat:Show()
        elseif cfg.squarecombat == "1" then
          f.combat.tex:SetTexture(1, 1, .2)
          f.combat:Show()
        else
          f.combat:Hide()
        end
      end
    end

    -- one unit's frames in the preview (made the first time its tab opens)
    local function Set(key)
      if M.sets[key] then return M.sets[key] end
      local u = BY[key]
      local set = CreateFrame("Frame", nil, stage)
      set:SetAllPoints(stage)
      set.hots, set.frames, set.texts = {}, {}, {}
      for i = 1, u[4] do
        local f = pfUI.uf:CreateUnitFrame("OctoPrev" .. key, tostring(i), C.unitframes[key])
        f:SetParent(set)
        f.label, f.id = DataUnit(key), ""
        f.octoPreview = true
        Tame(f)
        table.insert(set.frames, f)
        local D = UF.DRAG
        Hot(set, f, "frame", 20, f)
        Hot(set, f.hp, "hp", 22, f)
        Hot(set, f.power, "power", 22, f, D.power)
        Hot(set, f.portrait, "portrait", 23, f, UF.PLACES.portrait)
        for _, list in ipairs({ { f.buffs, "buffs" }, { f.debuffs, "debuffs" } }) do
          for _, b in pairs(list[1] or {}) do b.octoHot = Hot(set, b, list[2], 26, f, UF.DRAG[list[2]]) end
        end
        Hot(set, f.raidIcon, "icons", 28, f, D.raidIcon)
        Hot(set, f.pvpIcon, "icons", 28, f, D.pvpIcon)
        for _, ic in ipairs({ f.leaderIcon, f.lootIcon, f.happinessIcon, f.restIcon }) do Hot(set, ic, "icons", 28, f) end
        Hot(set, f.combat, "glow", 28, f)
        Hot(set, f.octoClass, "class", 29, f, UF.PLACES.class)
        Hot(set, f.octoElite, "elite", 29, f, UF.PLACES.elite)
        Hot(set, f.octoEliteText, "elite", 29, f, UF.PLACES.elite)
        local UO = pfUI.ufExtras
        if UO and f.octoClass then UO.MakeDragon(f) UO.MakeBorder(f) end
        if pfUI.ufBlizz and f.hp then pfUI.ufBlizz.MakeStance(f) end
        Hot(set, f.octoDragonTop, "elite", 29, f, UF.PLACES.elite)
        Hot(set, f.octoDragonBottom, "elite", 29, f, UF.PLACES.elite)
        Hot(set, f.octoDragonSide, "elite", 29, f, UF.PLACES.elite)
        for _, t in ipairs(f.octoBorderPart or {}) do Hot(set, t, "paintborder", 19, f) end
        for _, r in ipairs({ f.octoStatus, f.octoStatusText }) do Hot(set, r, "class", 29, f) end
        if f.octoSkin then f.octoSkin.octoHot = Hot(set, f.octoSkin, "border", 19, f) end
        -- (9 Nov 2026) the Blizzard ring and the stance icon (unitframes-blizz.lua)
        if f.bz then f.bz.octoHot = Hot(set, f.bz, "blizz", 24, f) end
        if f.octoStance then f.octoStance.octoHot = Hot(set, f.octoStance, "stance", 29, f) end
        for _, t in ipairs({ { f.hpLeftText, "hpleft", "LEFT", "hpLeftText" }, { f.hpCenterText, "hpcenter", "CENTER", "hpCenterText" },
            { f.hpRightText, "hpright", "RIGHT", "hpRightText" }, { f.powerLeftText, "powerleft", "LEFT", "powerLeftText" },
            { f.powerCenterText, "powercenter", "CENTER", "powerCenterText" }, { f.powerRightText, "powerright", "RIGHT", "powerRightText" } }) do
          local h = Hot(set, nil, t[2], 30, f, D[t[4]])
          table.insert(set.texts, { h, t[1], t[3] })
        end
      end
      -- the cast bar under the player, target and focus frames: a click
      -- opens the Cast bars page on its tab
      if (key == "player" or key == "target" or key == "focus") and C.castbar and C.castbar[key] then
        local f = set.frames[1]
        local cb = CreateFrame("StatusBar", nil, set)
        cb:SetMinMaxValues(0, 100)
        cb:SetValue(60)
        CreateBackdrop(cb) if W.Underlay then W.Underlay(cb) end
        cb.text = cb:CreateFontString(nil, "OVERLAY")
        cb.text:SetPoint("LEFT", cb, "LEFT", 3, 0)
        cb.key = key
        set.castbar = cb
        local h = Hot(set, cb, "castbar", 24, f)
        h.onclick = function() O:Open("ufcastbar", key) end
        f.octoPrevCast = cb
      end
      M.sets[key] = set
      return set
    end
    M.Set = Set

    -- the sample cast bar: pfUI's look and the Cast bars page's size
    local function CastSample(set, key)
      local cb = set.castbar
      if not cb then return end
      local s = C.castbar[key]
      if s.hide_pfui == "1" then cb:Hide() return end
      local f = set.frames[1]
      local w = tonumber(s.width) or -1
      if w <= 0 then w = f:GetWidth() or 200 end
      local h = tonumber(s.height) or -1
      if h <= 0 then h = (tonumber(C.global.font_size) or 12) * 1.5 end
      cb:SetWidth(w)
      cb:SetHeight(h)
      cb:ClearAllPoints()
      cb:SetPoint("TOPLEFT", f, "BOTTOMLEFT", 0, -6)
      cb:SetStatusBarTexture(pfUI.media[C.appearance.castbar.texture])
      local r, g, b, a = GetStringColor(C.appearance.castbar.castbarcolor or ".7,.7,.9,.8")
      cb:SetStatusBarColor(tonumber(r) or 1, tonumber(g) or 1, tonumber(b) or 1, tonumber(a) or 1)
      cb.text:SetFont(pfUI.font_default or STANDARD_TEXT_FONT, tonumber(C.global.font_size) or 12, "OUTLINE")
      cb.text:SetText(s.showname == "1" and "Frostbolt" or "")
      cb:Show()
    end

    -- where the frames of a set sit on the stage (party in a column, raid
    -- in a grid as its settings say)
    local function Place(set, key)
      local cfg = C.unitframes[key]
      local n = table.getn(set.frames)
      local fw, fh = set.frames[1]:GetWidth() or 100, set.frames[1]:GetHeight() or 30
      local cols, gap = 1, 12 + (tonumber(cfg.buffsize) or 0)
      local down, left = true, false
      if key == "raid" then
        -- (25 Oct 2026) as many columns as the raid layout has, growing the
        -- way the real raid frames grow (raid.lua)
        local _, _, x = string.find(cfg.raidlayout or "", "(%d+)x")
        cols, gap = math.max(1, math.min(tonumber(x) or 5, n)), tonumber(cfg.raidpadding) or 3
        down, left = cfg.o_growy == "DOWN", cfg.o_growx == "LEFT"
      end
      local rows = math.ceil(n / cols)
      for i, f in ipairs(set.frames) do
        local c, r = math.mod(i - 1, cols), math.floor((i - 1) / cols)
        if not down then r = rows - 1 - r end
        if left then c = cols - 1 - c end
        f:ClearAllPoints()
        f:SetPoint("TOPLEFT", stage, "TOPLEFT", c * (fw + gap), -r * (fh + gap))
      end
      stage:SetWidth(math.max(10, cols * fw + (cols - 1) * gap))
      stage:SetHeight(math.max(10, rows * fh + (rows - 1) * gap))
    end

    -- a frame's settings changed: pfUI builds its parts again
    function M.Reconfigure(key)
      for k, set in pairs(M.sets) do
        if not key or k == key then
          for _, f in ipairs(set.frames) do
            f.config = C.unitframes[k]
            f:UpdateConfig()
            f.label, f.id = DataUnit(k), ""
            Tame(f)
            -- (buffs made by this update need their spots)
            for _, list in ipairs({ { f.buffs, "buffs" }, { f.debuffs, "debuffs" } }) do
              for _, b in pairs(list[1] or {}) do
                if not b.octoHot then b.octoHot = Hot(set, b, list[2], 26, f, UF.DRAG[list[2]]) end
              end
            end
            if f.octoSkin and not f.octoSkin.octoHot then f.octoSkin.octoHot = Hot(set, f.octoSkin, "border", 19, f) end
            if f.bz and not f.bz.octoHot then f.bz.octoHot = Hot(set, f.bz, "blizz", 24, f) end
            if f.octoStance and not f.octoStance.octoHot then f.octoStance.octoHot = Hot(set, f.octoStance, "stance", 29, f) end
          end
        end
      end
      M.Refresh()
    end

    -- the frames of the chosen tab, filled and fitted into the box
    function M.Refresh()
      local key = UF.cur
      for k, set in pairs(M.sets) do if k ~= key then set:Hide() end end
      local set = Set(key)
      set:Show()
      for _, h in ipairs(set.hots or {}) do
        if h.hl and not (MouseIsOver and h:IsVisible() and MouseIsOver(h)) then h.hl:Hide() end
      end
      local cfg = C.unitframes[key]
      for _, f in ipairs(set.frames) do
        f.label, f.id = DataUnit(key), ""
        f:Show()
        -- (a unit that went away mid-update must not break the page)
        pcall(pfUI.uf.RefreshUnit, pfUI.uf, f, "all")
        -- part health and power, so the bar texture, the empty part's colour
        -- and shade show; health drops every few seconds (fading bar, flash)
        -- (in the bar's own scale, as pfUI just set it: changing the scale
        -- made the bars jump on every refresh; pfUI slides them to the value)
        local hp = math.mod(math.floor(GetTime() / 3), 2) == 0 and .85 or .45
        -- (Painted art: "Fill in the preview" holds both bars where you put them)
        local held = UF.previewFill
        for _, part in ipairs({ { f.hp, held or hp }, { f.power, held or .6 } }) do
          local bar = part[1] and part[1].bar
          if bar and bar.SetValue then
            local lo, hi = bar.min or 0, bar.max
            if not hi or hi <= lo then
              hi = 100
              bar:SetMinMaxValues(0, 100)
              lo = 0
            end
            bar:SetValue(lo + (hi - lo) * part[2])
          end
        end
        Samples(f, cfg)
      end
      Place(set, key)
      CastSample(set, key)
      -- (22 Dec 2026, user: "make this preview squared") fitted from the first picture on, not after the parts are
      -- measured: the frame, its auras and its cast bar in the middle of the box
      if not M.manual and M.guessed ~= key then
        M.guessed = key
        local w = (stage:GetWidth() or 100) + 20
        local h = (stage:GetHeight() or 30) + 2 * (tonumber(cfg.buffsize) or 0) + (set.castbar and 24 or 0) + 10
        M.zoom = Whole(math.min((box:GetWidth() or 256) / w, (box:GetHeight() or 256) / h))
        M.dx, M.dy = 0, 0
        stage:SetScale(M.zoom)
        stage:ClearAllPoints()
        stage:SetPoint("CENTER", box, "CENTER", 0, 0)
      end
      local u = BY[key]
      local who = DataUnit(key) == "player" and "your character" or ("your " .. DataUnit(key))
      local off = cfg.visible == "0" and "  |cffff8080(this frame is off: Frame card)|r" or ""
      cap:SetText(u[2] .. ": showing " .. who .. off)
    end

    -- texts move with their words; the frames grow or shrink to fill the box
    local function Fit()
      local set = M.sets[UF.cur]
      if not set then return end
      -- a spot is there only while its part is (a portrait drawn on the bar
      -- leaves the bar's clicks to the bar)
      local onbar = C.unitframes[UF.cur].portrait == "bar"
      for _, h in ipairs(set.hots) do
        if h.region then
          local want = h.region:IsVisible() and not (h.what == "portrait" and onbar)
          if want and not h:IsShown() then h:Show() elseif not want and h:IsShown() then h:Hide() end
        end
      end
      for _, t in ipairs(set.texts) do TextSpot(t[1], t[2], t[3]) end
      local bk = box:GetEffectiveScale() or 1
      local bl, bt = box:GetLeft(), box:GetTop()
      if not (bl and bt) then return end
      local BW, BH = (box:GetWidth() or 600) * bk, (box:GetHeight() or 150) * bk
      -- each frame's extent, from its parts' spots
      local ext = {}
      local l, r, t, b
      for _, h in ipairs(set.hots) do
        -- (spots hidden because their frame left the box still count, or a
        -- frame once out never came back - user, 31 Oct 2026)
        if (h:IsShown() or h.octoHidden) and (not h.region or h.region:IsVisible() or h.octoHidden) and h:GetLeft() then
          local k = h:GetEffectiveScale() or 1
          local hl, hr, ht, hb = h:GetLeft() * k, h:GetRight() * k, h:GetTop() * k, h:GetBottom() * k
          l, r = math.min(l or hl, hl), math.max(r or hr, hr)
          t, b = math.max(t or ht, ht), math.min(b or hb, hb)
          local e = h.f and (ext[h.f] or {})
          if e then
            e[1], e[2] = math.min(e[1] or hl, hl), math.max(e[2] or hr, hr)
            e[3], e[4] = math.max(e[3] or ht, ht), math.min(e[4] or hb, hb)
            ext[h.f] = e
          end
        end
      end
      if not l then return end
      fitb.text:SetText(M.manual and "Fit view" or "")
      -- zoomed or moved by hand: the view stays; only a frame wholly outside
      -- the box hides (one hidden when partly out made zooming in blank it)
      if M.manual then
        local L, R, T, B = bl * bk + 2, bl * bk + BW - 2, bt * bk - 2, bt * bk - BH + 2
        for _, f in ipairs(set.frames) do
          local e = ext[f]
          local out = e and (e[2] < L or e[1] > R or e[4] > T or e[3] < B) or (not e and f.octoOut)
          out = out and true or nil
          -- (3 Dec 2026, user: "changed this to 3 and everything blanked out") a frame out of the box is no longer
          -- made see-through - the clip cuts what is outside; only its spots stop taking the mouse
          if out ~= f.octoOut then
            f.octoOut = out
            for _, h in ipairs(set.hots) do
              if h.f == f then h.octoHidden = out end
            end
          end
        end
        for _, h in ipairs(set.hots) do
          if h.octoHidden and h:IsShown() then h:Hide() end
        end
        return
      end
      for _, f in ipairs(set.frames) do
        if f.octoOut then
          f.octoOut = nil
          f:SetAlpha(1)
          if f.octoPrevCast then f.octoPrevCast:SetAlpha(1) end
          for _, h in ipairs(set.hots) do if h.f == f then h.octoHidden = nil end end
        end
      end
      -- (while a part is dragged the view holds still)
      if M.dragging then return end
      local availW, availH = BW - 40 * bk, BH - 34 * bk
      local needW, needH = math.max(1, r - l), math.max(1, t - b)
      local zoom = M.zoom * math.min(availW / needW, availH / needH)
      -- (a name one letter wider must not flip it a step down and back up)
      local whole = Whole(zoom)
      if whole < M.zoom and zoom >= M.zoom * .97 then whole = M.zoom end
      zoom = whole
      -- the middle of everything on the middle of the box (a little low: the
      -- caption is at the top)
      local cx, cy = (l + r) / 2, (t + b) / 2
      local bx, by = bl * bk + BW / 2, bt * bk - BH / 2 - 6 * bk
      local sk = stage:GetEffectiveScale() or 1
      local dx, dy = M.dx + (bx - cx) / sk, M.dy + (by - cy) / sk
      if math.abs(zoom - M.zoom) > .01 or math.abs(dx - M.dx) > .5 or math.abs(dy - M.dy) > .5 then
        -- (offsets count in the stage's own scale: keep the place across zooms)
        dx, dy = dx * M.zoom / zoom, dy * M.zoom / zoom
        M.zoom, M.dx, M.dy = zoom, dx, dy
        stage:SetScale(zoom)
        stage:ClearAllPoints()
        stage:SetPoint("CENTER", box, "CENTER", dx, dy)
      end
    end
    M.Fit = Fit

    -- the sample cast fills smoothly: a 2.5 s cast, then a short pause
    function M.CastTick(now)
      local set = M.sets[UF.cur]
      local cb = set and set.castbar
      if not cb or not cb:IsShown() then return end
      local t = math.mod(now, 3)
      cb:SetValue(math.min(100, t / 2.5 * 100))
      cb:SetAlpha(t < 2.5 and 1 or math.max(0, 1 - (t - 2.5) / .5))
    end

    holder:SetScript("OnUpdate", function()
      -- (3 Dec 2026, Rag's performance report) a preview: 30 updates a second is smooth enough
      if (this.fps or 0) > GetTime() then return end
      this.fps = GetTime() + .033
      local now = GetTime()
      M.CastTick(now)
      if (this.fit or 0) < now then
        this.fit = now + .1
        Fit()
      end
      if (this.tick or 0) < now then
        this.tick = now + .5
        M.Refresh()
      end
    end)
    M.Refresh()
    return M
  end

  -- ---------------------------------------------------------------- the preview's side columns
  -- (3 Dec 2026, user: "When i change unit frame none of the options change with it ... make this amazing like we
  -- just have the other" - the nameplate page) the picked frame in a square in the middle; its own main settings
  -- in a column each side, headed with its name. Each frame's columns are built the first time it is picked.
  local UFSIDE_W, UFMID_W, UFGAP, UFH = 320, 528, 6, 236 -- (the middle: what the page leaves, below)
  local SHORT = { tttarget = "ToT's target" }
  local function FrameName(k) return SHORT[k] or (BY[k] and BY[k][2]) or k end
  local function UFLeft(p, key)
    W.SideHead(p, (BY[key] and BY[key][2] or key) .. " - size")
    Chk(p, "Show this frame", nil, U, "visible")
    Sld(p, "Width", "The width of the whole frame.", 20, 400, 1, U, "width", Px)
    Sld(p, "Health height", "The health bar's height.", 2, 100, 1, U, "height", Px)
    Sld(p, "Power height", "The power bar's height; 0 or less hides it.", -1, 40, 1, U, "pheight", Px)
    -- (14 Dec 2026, user: "where is this 3d portrait option that is over my health bar should be easiser to find")
    -- the portrait beside the preview, not only on the Looks tab: where it goes and what it shows
    local CL = pfUI.ufClean
    if CL and CL.Portrait and CL.PortraitOf then
      W.SideHead(p, "Portrait")
      local function Go(fn) fn(UF.Picked()) if pfUI.ufLooks and pfUI.ufLooks.Paint then pfUI.ufLooks.Paint() end end
      W.Dropdown(p, "Where", "None, beside the bars, or faint inside the health bar.",
        { { key = "off", label = "No portrait" }, { key = "out", label = "Beside the bars" }, { key = "bar", label = "On the health bar" } },
        function()
          local s = CL.PortraitOf(UF.cur)
          if s == "left" or s == "right" then return "out" end
          return s or "off"
        end,
        function(v) Go(function(units) CL.Portrait(units, v, UF.AfterLook) end) end)
      if CL.Picture and CL.PictureOf then
        W.Dropdown(p, "Shows", "The moving 3D model, a flat photo of the face, or the class icon.",
          { { key = "3d", label = "3D model" }, { key = "2d", label = "Photo" }, { key = "class", label = "Class icon" } },
          function() return CL.PictureOf(UF.cur) or "3d" end,
          function(v) Go(function(units) CL.Picture(units, v, UF.AfterLook) end) end)
      end
    end
    W.SideHead(p, "Icons")
    Chk(p, "Raid mark", nil, U, "raidicon")
    Chk(p, "PvP flag", nil, U, "showPVP")
    Chk(p, "Leader", nil, U, "leadericon")
    Chk(p, "Loot master", nil, U, "looticon")
  end
  local function UFRight(p, key)
    W.SideHead(p, "Buffs")
    Drop(p, "Where", "The corner they start from; drag them in the preview to move them.", DD("uf_buff_position"), U, "buffs")
    Sld(p, "How many", nil, 0, 32, 1, U, "bufflimit")
    Sld(p, "Per row", nil, 1, 32, 1, U, "buffperrow")
    Sld(p, "Size", nil, 6, 50, 1, U, "buffsize", Px)
    W.SideHead(p, "Debuffs")
    Drop(p, "Where", "The corner they start from; drag them in the preview to move them.", DD("uf_buff_position"), U, "debuffs")
    Sld(p, "How many", nil, 0, 32, 1, U, "debufflimit")
    Sld(p, "Per row", nil, 1, 32, 1, U, "debuffperrow")
    Sld(p, "Size", nil, 6, 50, 1, U, "debuffsize", Px)
    if key == "player" or key == "target" or key == "focus" then
      W.SideHead(p, "Cast bar")
      W.Buttons(p, { { "Cast bar settings", function() O:Open("ufcastbar", key) end, 150,
        "The Cast bars page, on this frame's cast bar." } })
    end
  end

  -- the settings beside the preview that belong to a part: they head its right-click menu
  UF.QUICK = { frame = { " - size", "Icons" }, hp = { " - size" }, power = { " - size" }, portrait = { "Portrait" },
    buffs = { "Buffs" }, debuffs = { "Debuffs" }, icons = { "Icons" } }
  UF.QUICKONLY = { hp = "Health height", power = "Power height" }
  function UF.Quick(what)
    local heads, only = UF.QUICK[what], UF.QUICKONLY[what]
    if not heads then return nil end
    local key, out = UF.cur, {}
    for _, build in ipairs({ UFLeft, UFRight }) do
      local fn, take = build, false
      for _, c in ipairs(W.Ctls(function(q) fn(q, key) end)) do
        if c.kind == "head" then
          take = false
          for _, h in ipairs(heads) do if string.sub(c.label, -string.len(h)) == h then take = true end end
        elseif take and (not only or c.label == only) then table.insert(out, c) end
      end
    end
    return out
  end

  local function Preview(p)
    W.Pin(p, "Preview", "The chosen frame, built by UpsiUI from its settings. Pick a frame with the tabs. Click any part of it "
      .. "for its settings; drag a text, the raid mark, the PvP flag, the power bar, the buffs, the portrait, the class icon or "
      .. "the elite badge to move it (right-click: all its options, or put it back); "
      .. "hold Shift and scroll over a bar, the buffs or a mark to resize it. Scroll the mouse wheel to zoom, drag empty "
      .. "space to move the view, double-click to fit it again. Click this bar to fold it away.", function(p)
      -- (3 Dec 2026, user with a screenshot: "the preview doesn't need to be this big ... compact, options can go
      -- around it"). One block: the preview in a framed box on the left, beside it the frame drop-down, Copy
      -- from..., Change together and the mouse help. Then the section tabs. It was five full-width rows stacked
      -- (drop-down, 136 px preview, tabs, chips, help band) and left only a few settings showing under them.
      -- (3 Dec 2026, user: "make this amazing like we just have the other") as the nameplate page: the frames as
      -- two even rows of tabs, then the frame's options | the square preview | more options, then Copy from... and
      -- Change together on one aligned line, then the section tabs.
      local K = W.C
      local cols = {}
      local function Pick(k)
        UF.cur = k
        for _, col in ipairs(cols) do col.Show(k) end
        if UF.mini then
          UF.mini.FitView()
          UF.mini.Refresh()
        end
        O:Refresh()
      end
      UF.Pick = Pick
      -- (22 Dec 2026, the wide window) every frame on one line
      local units = {}
      local bw = math.floor((W.PW - (table.getn(UF.UNITS) - 1) * 6) / table.getn(UF.UNITS))
      for _, u in ipairs(UF.UNITS) do
        local key = u[1]
        table.insert(units, { FrameName(key), function() Pick(key) end, math.min(122, bw),
          "Edit the " .. u[2] .. " frame: size, icons and buffs beside the preview, everything else in the tabs under it.",
          on = function() return UF.cur == key end })
      end
      W.Buttons(p, units)
      UFMID_W = W.PW - 2 * UFSIDE_W - 2 * UFGAP
      local mid = W.Row(p, UFH, 0, 6)
      cols[1] = W.SideColumn(p, mid, 0, UFSIDE_W, UFH, UFLeft)
      local box = CreateFrame("Frame", nil, mid)
      box:SetPoint("TOPLEFT", mid, "TOPLEFT", UFSIDE_W + UFGAP, 0)
      box:SetWidth(UFMID_W)
      box:SetHeight(UFH)
      -- (the box's own backdrop, in the window's layer: the preview's FULLSCREEN frames draw over it, bright)
      W.Flat(box, K.field, .6, K.cardLine)
      cols[2] = W.SideColumn(p, mid, UFSIDE_W + UFMID_W + 2 * UFGAP, UFSIDE_W, UFH, UFRight)
      for _, col in ipairs(cols) do col.Show(UF.cur) end
      UF.sideCols = cols
      -- what the mouse does (22 Dec 2026: the same bar as every page; it was a tiny grey line in the box)
      W.HowTo(p, W.Row(p, 26, 0, 6), "Right-click: all its options     Click: a part's settings     Drag: move     Shift + wheel: size")
      -- Copy from... | Change together chips | ?  - one line, one height
      -- (4 Dec 2026, user: "this bar should be better look neater all square") one framed strip, everything inside
      -- it the same height, square corners, even chips
      local tools = W.Row(p, 32, 0, 8)
      local strip = CreateFrame("Frame", nil, tools)
      strip:SetAllPoints(tools)
      W.Flat(strip, K.field, .55, K.cardLine)
      local copy = UF.CopyButton(tools)
      copy:ClearAllPoints()
      copy:SetPoint("LEFT", tools, "LEFT", 5, 0)
      if copy.SetFrameLevel then copy:SetFrameLevel(strip:GetFrameLevel() + 2) end
      local q = CreateFrame("Button", nil, tools)
      q:SetWidth(22) q:SetHeight(22)
      q:SetPoint("RIGHT", tools, "RIGHT", -5, 0)
      q:SetFrameLevel(strip:GetFrameLevel() + 2)
      W.Flat(q, K.field, 1, K.cardLine)
      local qt = W.Font(q:CreateFontString(nil, "OVERLAY"), 12, K.accent[1], K.accent[2], K.accent[3])
      qt:SetPoint("CENTER", q, "CENTER", 0, 0)
      qt:SetText("?")
      -- (10 Dec 2026, user: "add a reset back to standard frame option")
      local reset = W.Button(tools, "Reset...", 62, 22)
      reset:SetPoint("LEFT", copy, "RIGHT", 4, 0)
      reset:SetFrameLevel(strip:GetFrameLevel() + 2)
      W.Tip(reset, "Back to a standard frame", "Take all painted art off this frame, or put everything on it back to standard. Both can be undone here.")
      reset:SetScript("OnClick", function() UF.ResetMenu(this) end)
      UF.resetButton = reset
      local together = UF.TogetherBlock(p, tools, W.PW - 88 - 66 - 22 - 24 - 10, true)
      together:SetPoint("LEFT", reset, "RIGHT", 12, 0)
      together:SetFrameLevel(strip:GetFrameLevel() + 2)
      local HELP = {
        { "Click", "a part: its settings" }, { "Faded parts", "switched off: click to pick" },
        { "Drag", "a part: move it (inside the box)" }, { "Right-click", "a part: all its options, or put it back" },
        { "Shift + wheel", "a part: its size" }, { "Wheel", "zoom in / out" }, { "Drag", "empty space: move the view" },
        { "Double-click", "fit the view again" }, { "Move frames", "move them on the screen" },
      }
      q:SetScript("OnEnter", function()
        GameTooltip:SetOwner(this, "ANCHOR_TOP")
        GameTooltip:SetText("Mouse controls", 1, .82, 0)
        for _, a in ipairs(HELP) do GameTooltip:AddDoubleLine(a[1], a[2], K.accent[1], K.accent[2], K.accent[3], 1, 1, 1) end
        GameTooltip:Show()
      end)
      q:SetScript("OnLeave", function() GameTooltip:Hide() end)
      local mini = UF.Mini(box)
      table.insert(p.items, { Refresh = function()
        -- (a frame picked some other way - the raid section, a link - brings its columns)
        for _, col in ipairs(cols) do if col.key ~= UF.cur then col.Show(UF.cur) end end
        mini.Refresh()
      end })
      UF.SectionTabs(p)
    end)
  end

  -- what only happens in a fight, played on the preview (was a row under
  -- it; now a card of the Look section, 25 Oct 2026)
  local function TestCard(p)
    local X = pfUI.ufExtras
    local mini = UF.mini
    if X and mini then
      W.Card(p, "Try it on the preview", { icon = ICON .. "Spell_Nature_Lightning",
        tip = "What only happens in a fight, played on the preview for a few seconds." })
      local trow = W.Row(p, 24, 0, 3)
      local TESTS = {
        { "Hit flash", "A red flash round the frame when it takes a hit (Border and background: Combat flash).",
          function(f) X.Flash(f, false) end },
        { "Heal flash", "A green flash when it is healed.", function(f) X.Flash(f, true) end },
        { "Debuff colour", "The frame in a debuff's colour for 3 seconds (Border and background: Debuff highlight).",
          function(f)
            f.octoForceDebuff = GetTime() + 3
            local mode = f.config.o_debuffhl
            X.ShowDebuff(f, "Magic", (mode and mode ~= "none") and mode or "both")
          end },
        { "Dead", "How a dead unit shows for 3 seconds (Class and status).", function(f) f.octoForceStatus = { nil, "Dead", GetTime() + 3 } X.Update(f) end },
        { "Offline", "How an offline unit shows for 3 seconds.", function(f) f.octoForceStatus = { "uf-offline", nil, GetTime() + 3 } X.Update(f) end },
      }
      local x = 0
      for _, tt in ipairs(TESTS) do
        local bt = W.Button(trow, "Test: " .. tt[1], 124, 22)
        bt:SetPoint("LEFT", trow, "LEFT", x, 0)
        bt.run = tt[3]
        bt:SetScript("OnClick", function()
          this.litUntil = GetTime() + 3
          local set = mini.sets[UF.cur]
          for _, f in ipairs(set and set.frames or {}) do this.run(f) end
        end)
        W.Tip(bt, "Test: " .. tt[1], tt[2])
        x = x + 128
      end
      -- (each test is lit while it shows)
      trow:SetScript("OnUpdate", function()
        if (this.tick or 0) > GetTime() then return end
        this.tick = GetTime() + .2
        for _, b in ipairs({ this:GetChildren() }) do
          if b.run then W.Lit(b, GetTime() < (b.litUntil or 0)) end
        end
      end)
    end
  end

  -- ---------------------------------------------------------------- general

  -- What every frame shares, on the Frames page with the preview (user, 22
  -- Oct 2026: "these general options would be better placed under the
  -- preview box ... being able to test the font would be helpful"). The
  -- font changes the frames at once: pfUI keeps it in pfUI.font_unit.
  local function GL() return C.global end
  local function FontNow()
    pfUI.font_unit = pfUI.media[C.global.font_unit] or pfUI.font_unit
    UF.ApplyAll()
  end
  UF.FontNow = FontNow

  -- (user, 29 Oct 2026: "an option to SHOW ENEMY BUFFS clear somewhere ... all ENEMY NPC AND PLAYERS
  -- buffs") the same two settings as on Nameplates > Auras, together
  function UF.EnemyBuffsCard(p)
    -- (3 Dec 2026, no option twice) where the target's buffs sit: the target's Buffs card; on nameplates: Nameplates > Auras
    Card(p, "Enemy buffs", { tip = "Buffs on enemies - NPCs and players - on your target's frame. Where they sit: the target's "
      .. "Buffs card. On nameplates: Nameplates > Auras." })
    Chk(p, "Show every enemy buff (NPCs and players)", "On: buffs the game hides on enemy players are found too (UpsiUI's enemy buff "
      .. "detection), so your target's frame shows all of them. Changes after a reload.", G, "buffdetect", Reload)
  end

  local function SharedTop(p)
    Card(p, "All frames: text", { tip = "The font of every unit frame; try it on the preview above. A frame can use its own on Text colours and font." })
    Drop(p, "Font", nil, DD("fonts", "font"), GL, "font_unit", FontNow)
    Sld(p, "Size", nil, 6, 24, 1, GL, "font_unit_size", Px, UF.ApplyAll)
    Drop(p, "Outline", nil, DD("fontstyle"), GL, "font_unit_style", UF.ApplyAll)
    Chk(p, "Short numbers", "12.3k instead of 12345.", G, "abbrevnum", UF.ApplyAll)
    Chk(p, "Short names", "Long names are cut.", G, "abbrevname", UF.ApplyAll)
    Drop(p, "Health bar speed", "How fast bars slide to a new value.", DD("uf_animationspeed"), G, "animation_speed", UF.ApplyAll)
    UF.EnemyBuffsCard(p)
  end

  local function SharedBottom(p)
    Card(p, "All frames: basics")
    W.Check(p, "Use UpsiUI's unit frames", "Off = the game's own frames (after a reload).", function() return G().disable ~= "1" end, function(v)
      G().disable = v and "0" or "1"
      Reload()
    end)
    Drop(p, "Layout", "Needs a reload.", DD("uf_layout"), G, "layout", Reload)
    Chk(p, "Target sounds", "A sound as you pick an enemy, a friend or nothing.", G, "o_targetsound", function() end)
    -- (portraits of every frame: were a card of their own)
    Sld(p, "Portrait on the bar: opacity", "For portraits drawn on the health bar.", 0, 1, .05, G, "portraitalpha", Pct, UF.ApplyAll)
    Chk(p, "Always flat pictures", "2D pictures instead of 3D models.", G, "always2dportrait", UF.ApplyAll)
    Chk(p, "Flat picture when no model", nil, G, "portraittexture", UF.ApplyAll)
    Card(p, "All frames: colours", { tip = "For every frame, unless a frame has its own (its Colours card)." })
    Chk(p, "Soft (pastel) colours", nil, G, "pastel", UF.ApplyAll)
    Drop(p, "Health bar colour", nil, DD("uf_color"), G, "custom", UF.ApplyAll)
    Color(p, "Own health colour", nil, G, "customcolor", UF.ApplyAll)
    Chk(p, "Fade to the own colour", "Low health moves towards it.", G, "customfade", UF.ApplyAll)
    Chk(p, "Own colour at full health", nil, G, "customfullhp", UF.ApplyAll)
    Chk(p, "Own health background", nil, G, "custombg", UF.ApplyAll)
    Color(p, "Health background", nil, G, "custombgcolor", UF.ApplyAll)
    Chk(p, "Own power background", nil, G, "custompbg", UF.ApplyAll)
    Color(p, "Power background", nil, G, "custompbgcolor", UF.ApplyAll)
    Color(p, "Mana", nil, G, "manacolor", UF.ApplyAll)
    Color(p, "Rage", nil, G, "ragecolor", UF.ApplyAll)
    Color(p, "Energy", nil, G, "energycolor", UF.ApplyAll)
    Color(p, "Focus", nil, G, "focuscolor", UF.ApplyAll)
    Card(p, "All frames: class extras")
    Sld(p, "Combo point width", nil, 2, 30, 1, G, "combowidth", Px, Reload)
    Sld(p, "Combo point height", nil, 2, 30, 1, G, "comboheight", Px, Reload)
    Chk(p, "Energy ticks", "A spark on your power bar for the next energy tick.", function() return C.unitframes.player end, "energy", Reload)
    Chk(p, "Mana ticks", "The same for mana after the five-second rule.", function() return C.unitframes.player end, "manatick", Reload)
    Chk(p, "Show resting", nil, function() return C.unitframes.player end, "showRest", Reload)
    Chk(p, "Druid mana bar", "Your mana while in a form (SuperWoW).", G, "druidmanabar", Reload)
    Sld(p, "Druid mana bar height", nil, 1, 10, 1, G, "druidmanaheight", Px, Reload)
    Chk(p, "Druid mana text", nil, G, "druidmanatext", Reload)
    Card(p, "All frames: party and raid")
    -- (1 Nov 2026) a thin bar along the bottom of each member's frame while they cast
    W.Check(p, "Cast bars on party and raid frames", "Gold while a member casts, green while they channel - "
      .. "see who is casting what at a glance (exact with ClassicAPI or SuperWoW).",
      function() return C.unitframes.raid.o_cast == "1" end,
      function(v) C.unitframes.raid.o_cast = v and "1" or "0" C.unitframes.group.o_cast = v and "1" or "0" end)
    Chk(p, "Range check", "Fades members more than 40 yards away.", G, "rangecheck", Reload)
    Drop(p, "Range check every", nil, DD("uf_rangecheckinterval"), G, "rangechecki", Reload)
    -- (ClassicAPI UnitInLineOfSight, 25 Oct 2026)
    if _G.UnitInLineOfSight then
      Chk(p, "Out of sight fades too", "Members behind a wall or a hill fade like ones out of range: you cannot heal them.", G, "losfade")
    end
    Chk(p, "Raid frames for the party", nil, G, "raidforgroup", UF.ApplyAll)
    -- (14 Dec 2026) every pet of the party or raid in one box, drawn like the raid frames
    W.Check(p, "Raid pets frame", "Every pet in your party or raid in one box, looking exactly like your raid frames "
      .. "(their size and look). Move it in Move Frames (\"Raid Pets\").",
      function() return C.unitframes.raidpets == "1" end,
      function(v)
        if pfUI.uf.raidpets and pfUI.uf.raidpets.Switch then pfUI.uf.raidpets.Switch(v)
        else C.unitframes.raidpets = v and "1" or "0" end
      end)
    Chk(p, "Yourself in the raid frames", nil, G, "selfinraid", UF.ApplyAll)
    Chk(p, "Yourself in the party frames", nil, G, "selfingroup", Reload)
    -- (27 Dec 2026, Morlitanan: no setting for it anywhere) their places, moved together (group.lua Gap)
    W.Slider(p, "Gap between party frames", "Moves the party frames closer together or further apart; the first one stays where it is. "
      .. "(With raid frames for the party, use the gap on Raid layout.)", 0, 80, 1,
      function() local g = pfUI.uf.group return g and g.Gap and math.max(0, math.min(80, g:Gap())) or 0 end,
      function(v) if pfUI.uf.group and pfUI.uf.group.Gap then pfUI.uf.group:Gap(v) end end, Px)
    Chk(p, "Hide party frames in a raid", nil, function() return C.unitframes.group end, "hide_in_raid", UF.ApplyAll)
    Drop(p, "Raid frames at most", nil, DD("maxraid"), G, "maxraid", Reload)
  end

  -- ---------------------------------------------------------------- frames

  BUILD.ufframes = function(p)
    W.Heading(p, "Unit frames", { on = { function() return C.unitframes.disable ~= "1" end, function(v) C.unitframes.disable = v and "0" or "1" pfUI.gui.settingChanged = true end, "UpsiUI's unit frames on or off (takes a reload)." }, about = "Everything about your unit frames, on this page.\n\n1. Pick a frame with the buttons at the top.\n2. Size, icons and buffs sit beside the preview.\n3. Everything else is in the tabs under it: Looks and Painted art for how it looks, then bars, text, buffs, icons.\n\n"
      .. "Click a part of the preview to jump to its settings. Frames lit under \"Also change\" take your changes too. Reset... puts a frame back to standard." })
    Preview(p)
    -- (the cards start under the heading; UF.Filter chains the shown ones)
    p.ufFirst = p.last
    -- a card in another section (a click on the preview, layout mode's
    -- right-click): that section first
    local P = pfUI.plates
    if P and P.OpenSection and not UF.wrapped then
      UF.wrapped = true
      local OpenSection = P.OpenSection
      P.OpenSection = function(key, title)
        if W.rightMenu then return OpenSection(key, title) end
        local sec = key == "ufframes" and UF.SECTION_OF[title]
        if sec then UF.more = true end
        if sec and sec ~= UF.sec then UF.SetSection(sec, true) elseif sec then UF.Filter() end
        return OpenSection(key, title)
      end
    end
    SharedTop(p)

    -- looks, portrait and the quick bar colours (unitframes-looks.lua)
    if pfUI.ufLooks and pfUI.ufLooks.Cards then pfUI.ufLooks.Cards(p) end

    Card(p, "Frame", { tip = "Its tooltip and how see-through it is." })
    Chk(p, "Tooltip on mouse-over", nil, U, "showtooltip")
    Sld(p, "Opacity", nil, .1, 1, .05, U, "alpha_visible", Pct)
    Chk(p, "Fade out of range", nil, U, "faderange")
    Sld(p, "Out of range opacity", nil, 0, 1, .05, U, "alpha_outrange", Pct)
    Sld(p, "Offline opacity", nil, 0, 1, .05, U, "alpha_offline", Pct)
    -- (13 Dec 2026, JCriterio) the player frame alone, apart from Quality of Life > Frame Fade
    local PL = function() return C.unitframes.player end
    Chk(p, "Fade out of combat (player)", "Your own frame fades out of combat and comes back the moment a fight "
      .. "starts or you point at it. Its own switch: Frame Fade (Quality of Life) is the one for the whole screen.",
      PL, "o_oocfade", function() end)
    Sld(p, "Out of combat opacity (player)", nil, 0, 1, .05, PL, "o_oocalpha", Pct, function() end)
    Chk(p, "Show with a target or when hurt (player)", "Out of combat it stays while you have a target or your "
      .. "health or mana is not full.", PL, "o_oockeep", function() end)

    Card(p, "Health bar", { tip = "Width and height: beside the preview." })
    Drop(p, "Texture", nil, DD("uf_bartexture", "texture"), U, "bartexture")
    Chk(p, "Fill the other way", "The bar shows health missing.", U, "invert_healthbar")
    Chk(p, "Upright bar", "Fills from the bottom up.", U, "verticalbar")
    Card(p, "Heals and fading bar", { tip = "Heals on their way, and the health just lost fading away." })
    Color(p, "Incoming heals", nil, U, "healcolor")
    Drop(p, "Incoming heals past full", nil, DD("uf_overheal"), U, "overhealperc")
    Chk(p, "Incoming heals as a number", "Shows the heals on their way as \"+1.2k\" at the end of the health bar.", U, "o_healtext")
    Sld(p, "Heal number size", nil, 6, 20, 1, U, "o_healtextsize")
    Chk(p, "Fading bar", "The health just lost stays a moment and fades away.", U, "o_fade")
    Sld(p, "Fade time", nil, .1, 3, .1, U, "o_fadetime", Sec)
    Color(p, "Fading part", nil, U, "o_fadecolor")

    -- the six texts: one tab each (a click on a text in the preview picks it)
    Card(p, "Texts", { tip = "Three texts on the health bar and three on the power bar. Pick one with the tabs, "
      .. "or click it in the preview." })
    local trow, tbtns = W.Row(p, 24, 0, 4), {}
    for i, t in ipairs(UF.TEXTS) do
      local b = W.Button(trow, t[2], 150, 22)
      b:SetPoint("LEFT", trow, "LEFT", (i - 1) * 156, 0)
      b.key = t[1]
      b:SetScript("OnClick", function() UF.text = this.key O:Refresh() end)
      tbtns[i] = b
    end
    local function PaintTabs() for _, b in ipairs(tbtns) do W.Pick(b, b.key == UF.text) end end
    PaintTabs()
    table.insert(p.items, { Refresh = PaintTabs })
    local function TK(suffix) return "txt" .. UF.text .. (suffix or "") end
    local function TNAME() for _, t in ipairs(UF.TEXTS) do if t[1] == UF.text then return t[2] end end return UF.text end
    W.Live(p, function() return "Editing: |cffffffff" .. TNAME() .. " text|r" end)
    W.Dropdown(p, "Shows", "What this text says.", DD("uf_texts"), function() return U()[TK()] end,
      function(v) U()[TK()] = v Up() end)
    W.Dropdown(p, "Colour", "Its own colours: as the tick boxes below say (health, power, class...).",
      { { key = "", label = "Its own colours" }, { key = "class", label = "Class colour" }, { key = "custom", label = "One colour" } },
      function() return U()["o_tc_" .. UF.text] or "" end, function(v) U()["o_tc_" .. UF.text] = v Up() end)
    W.Color(p, "Pick a colour", "Picking one switches Colour to One colour.", function()
      local r, g, b, a = GetStringColor(U()["o_tcc_" .. UF.text] or "1,1,1,1")
      return tonumber(r) or 1, tonumber(g) or 1, tonumber(b) or 1, tonumber(a) or 1
    end, function(r, g, b, a)
      U()["o_tcc_" .. UF.text] = string.format("%.2f,%.2f,%.2f,%.2f", r, g, b, a or 1)
      U()["o_tc_" .. UF.text] = "custom"
      Up()
      O:Refresh()
    end)
    -- (8 Nov 2026, Bread: health and power text could not have their own sizes)
    W.Slider(p, "Size", "This text's own font size. 0 = the same as the rest of its bar (Text colours and font).",
      0, 30, 1, function() return tonumber(U()[TK("size")]) or 0 end,
      function(v) U()[TK("size")] = tostring(v) Up() end, UF.SizeText)
    -- (24 Nov 2026) the nudges behind the size's "..."
    More(p, "Text: where it sits", function(q)
      W.Slider(q, "Across", "Or drag it in the preview.", -50, 50, 1, function() return tonumber(U()[TK("offx")]) or 0 end,
        function(v) U()[TK("offx")] = tostring(v) Up() end, Px)
      W.Slider(q, "Up / down", nil, -50, 50, 1, function() return tonumber(U()[TK("offy")]) or 0 end,
        function(v) U()[TK("offy")] = tostring(v) Up() end, Px)
    end, "Move this text (or drag it in the preview).")
    W.Buttons(p, { { "Put it back", function()
      U()[TK("offx")], U()[TK("offy")], U()["o_tc_" .. UF.text], U()[TK("size")] = "0", "0", "", "0"
      Up()
      O:Refresh()
    end, 110, "Its place, size and own colours again." } })

    Card(p, "Text colours and font", { tip = "What \"its own colours\" means for this frame, its font, and the text size on each bar." })
    Chk(p, "Health in its colour", nil, U, "healthcolor")
    Chk(p, "Power in its colour", nil, U, "powercolor")
    Chk(p, "Level in its colour", nil, U, "levelcolor")
    Chk(p, "Name in class colour", nil, U, "classcolor")
    Chk(p, "Own font for this frame", "Its font, size and outline are behind the \"...\".", U, "customfont")
    More(p, "This frame's own font", function(q)
      Drop(q, "Font", nil, DD("fonts", "font"), U, "customfont_name")
      Sld(q, "Font size", nil, 6, 30, 1, U, "customfont_size", Px)
      Drop(q, "Outline", nil, DD("fontstyle"), U, "customfont_style")
    end, "The font, size and outline used when \"Own font for this frame\" is on.")
    -- each bar's texts their own size (a text can still have its own on Texts)
    W.Slider(p, "Health text size", "The three texts on the health bar. 0 = the frame's font size.", 0, 30, 1,
      function() return tonumber(U().txthpsize) or 0 end, function(v) U().txthpsize = tostring(v) Up() end, UF.SizeText)
    W.Slider(p, "Power text size", "The three texts on the power bar. 0 = the frame's font size.", 0, 30, 1,
      function() return tonumber(U().txtpowersize) or 0 end, function(v) U().txtpowersize = tostring(v) Up() end, UF.SizeText)

    Card(p, "Power bar", { tip = "Its height: beside the preview. A clean look places the power bar itself: its width and place "
      .. "here count on the Standard look." })
    Sld(p, "Width", "-1 = as wide as the health bar.", -1, 400, 1, U, "pwidth", Px)
    Drop(p, "Under the health bar at", nil, DD("uf_powerbar_position"), U, "panchor")
    More(p, "Power bar: where it sits", function(q)
      Sld(q, "Across", nil, -100, 100, 1, U, "poffx", Px)
      Sld(q, "Up / down", nil, -50, 50, 1, U, "poffy", Px)
      Sld(q, "Gap to the health bar", "Below 0 the bars overlap.", -10, 20, 1, U, "pspace", Px)
    end, "Move the power bar, and the gap between it and the health bar.")
    Drop(p, "Texture", nil, DD("uf_bartexture", "texture"), U, "pbartexture")

    -- the painted pictures: borders, outlines, fills, crests and dragons in one gallery (art-manager.lua)
    if pfUI.artManager and pfUI.artManager.Card then pfUI.artManager.Card(p) end

    Card(p, "Buffs", { tip = "Where they sit, how many and how big: beside the preview." })
    Sld(p, "Move across", "From their corner; or drag them in the preview.", -200, 200, 1, U, "o_buffx", Px)
    Sld(p, "Move up / down", "From their corner; or drag them in the preview.", -200, 200, 1, U, "o_buffy", Px)
    Chk(p, "Time left as text", "Also on debuffs.", U, "cooldown_text")
    Chk(p, "Time left as a sweep", "Also on debuffs.", U, "cooldown_anim")
    Chk(p, "Sweep the other way", "The dark part grows as the time runs out (with ClassicAPI).", U, "cooldown_reverse")
    Chk(p, "Flash in the last 30 seconds (player)", "Your own buffs pulse before they run out.",
      function() return C.unitframes.player end, "o_flashexpire", function() UF.Apply("player") end)
    -- (5 Dec 2026, Simpson: threat percent like EllesmereUI's) the target frame only: its threat list is the target's
    Chk(p, "Threat % on the health bar (target)", "Your threat on your target, at the left of the target frame's health bar: "
      .. "red at 100% (you have it), orange from 80%. Uses the threat meter's numbers, so only in a fight. Target frame only.",
      function() return C.unitframes.target end, "o_threatpct")
    Chk(p, "Frame enemy buffs you can purge", "Magic buffs on enemies get a blue frame. Needs ClassicAPI (the plain game does not say a buff's type); with it others' buffs also show their time left.", U, "o_purge")

    -- (3 Dec 2026, DaddyT) the buff filter, in the Buffs card (a section holds at most four cards)
    Drop(p, "Buff filter", "Show only the buffs you care about, or hide the ones you don't. Any part of a name "
      .. "matches: \"Fortitude\" catches Power Word: Fortitude and Prayer of Fortitude.", { { key = "none", label = "Show every buff" }, { key = "white", label = "Only the white list" },
      { key = "black", label = "All but the black list" } }, U, "o_bufflist")
    W.Edit(p, "White list", "Buff names, split by commas or #. Example: Fortitude, Spirit, Shadow Protection",
      function() return U().o_buffwhite or "" end, function(v) U().o_buffwhite = v Up() end, 420)
    W.Edit(p, "Black list", "Buff names, split by commas or #.",
      function() return U().o_buffblack or "" end, function(v) U().o_buffblack = v Up() end, 420)

    Card(p, "Debuffs", { tip = "Where they sit, how many and how big: beside the preview." })
    Sld(p, "Move across", "From their corner; or drag them in the preview.", -200, 200, 1, U, "o_debuffx", Px)
    Sld(p, "Move up / down", "From their corner; or drag them in the preview.", -200, 200, 1, U, "o_debuffy", Px)
    Chk(p, "Only your own", "Not on your own frame. Experimental.", U, "selfdebuff")

    Card(p, "Icons", { tip = "Place and size of the raid mark, PvP flag and (pet) happiness. Switch them on or off beside the preview." })
    Drop(p, "Raid mark at", nil, DD("positions"), U, "raidiconalign")
    Sld(p, "Raid mark size", nil, 8, 160, 1, U, "raidiconsize", Px)
    Sld(p, "Raid mark: across", nil, -100, 100, 1, U, "raidiconoffx", Px)
    Sld(p, "Raid mark: up / down", nil, -100, 100, 1, U, "raidiconoffy", Px)
    Drop(p, "PvP flag at", nil, DD("positions"), U, "pvpiconalign")
    Sld(p, "PvP flag size", nil, 8, 64, 1, U, "pvpiconsize", Px)
    Sld(p, "PvP flag: across", nil, -100, 100, 1, U, "pvpiconoffx", Px)
    Sld(p, "PvP flag: up / down", nil, -100, 100, 1, U, "pvpiconoffy", Px)
    Drop(p, "Pet happiness (pet frame)", nil, DD("uf_happiness"), function() return C.unitframes.pet end, "happinessicon", function() UF.Apply("pet") end)
    Sld(p, "Pet happiness size", nil, 6, 32, 1, function() return C.unitframes.pet end, "happinesssize", Px, function() UF.Apply("pet") end)
    Chk(p, "Pet happiness only when unhappy", nil, function() return C.unitframes.pet end, "o_happysad", function() UF.Apply("pet") end)
    Chk(p, "Unhappy pet flashes", nil, function() return C.unitframes.pet end, "o_happyflash", function() UF.Apply("pet") end)

    local X = pfUI.ufExtras
    local function L(src)
      local out = {}
      for _, s in ipairs(src or {}) do table.insert(out, { key = s.key, label = s.label, texture = s.tex and (X.ART .. s.tex) or nil }) end
      return out
    end
    Card(p, "Border and background", { tip = "A border round the whole frame, a shade behind the bars, and flashes and highlights on it." })
    Drop(p, "Border", nil, L(X and X.SKINS), U, "o_skin")
    Drop(p, "Shade behind the bars", nil, L(X and X.GRADIENTS), U, "o_grad")
    Color(p, "Shade from", nil, U, "o_gradstart")
    Color(p, "Shade to", nil, U, "o_gradend")
    Chk(p, "Combat flash", "Red round the frame on a hit, green on a heal.", U, "o_flash")
    Chk(p, "Highlight your target", "A line round this frame while its unit is your target (party, raid, pet).", U, "o_selhl")
    -- (3 Dec 2026, DaddyT) a highlight while the mouse is on the frame
    Drop(p, "Mouseover highlight", "Shows while the mouse is over this frame.", { { key = "none", label = "Off" },
      { key = "line", label = "Line" }, { key = "thick", label = "Thick line" }, { key = "wash", label = "Colour wash" },
      { key = "both", label = "Line and wash" } }, U, "o_hover")
    Color(p, "Mouseover highlight colour", nil, U, "o_hovercolor")
    Drop(p, "Debuff highlight", "The frame in the colour of its debuff (magic blue, curse purple, poison green, disease brown).",
      L(X and X.HIGHLIGHTS), U, "o_debuffhl")
    Chk(p, "Only what you can cure", nil, U, "o_curable")

    Card(p, "Class and status", { tip = "A small class icon, and AFK, offline and dead marks." })
    Drop(p, "Class icon", "Players only.", L(X and X.CLASSICON), U, "o_classicon")
    Sld(p, "Class icon size", nil, 8, 40, 1, U, "o_classsize", Px)
    Chk(p, "AFK, offline and dead marks", nil, U, "o_status")

    local BZ = pfUI.ufBlizz
    -- (9 Nov 2026, Bread: "use the Blizzard unit frame but have the same customisation as pfUI")
    Card(p, "Blizzard look", { tip = "UpsiUI's frames with the game's round portrait in the game's own ring - the gold "
      .. "dragon on elites and bosses, silver on rares - and the level in the small ring. Everything else on this page "
      .. "still works." })
    Chk(p, "Blizzard portrait and ring", nil, U, "o_bz", function()
      -- the ring sits on a portrait at the side: give it one on the game's side
      local c = U()
      if c.o_bz == "1" and c.portrait ~= "left" and c.portrait ~= "right" then
        c.portrait = UF.cur == "player" and "left" or "right"
      end
      Up()
    end)
    Chk(p, "Level in the small ring", nil, U, "o_bzlevel")
    Sld(p, "Portrait size", nil, 32, 128, 1, U, "o_bzsize", Px)
    W.Buttons(p, { { "Make this frame look like Blizzard's", function()
      if BZ then BZ.MakeBlizzard(UF.cur) end
      Up()
      O:Refresh()
    end, 250, "Turns the Blizzard portrait on, puts the portrait on the game's side and uses the game's bar picture "
      .. "and a silver line. Change any of it afterwards." } })

    -- (9 Nov 2026, Bread on Discord: the stance icon at the end of the health bar)
    Card(p, "Stance and form", { tip = "The unit's stance, form or aura at the end of its health bar: warrior stances, "
      .. "druid forms, stealth, shadowform, ghost wolf, a paladin's aura. Yours come from your stance bar or buffs; "
      .. "other players' from their buffs, and a warrior's stance from SuperWoW when they change it near you. "
      .. "Shows on UpsiUI's frames and on Blizzard's own." })
    Chk(p, "Show the stance icon", nil, U, "o_stance")
    Drop(p, "Icon at", nil, BZ and BZ.STANCEPOS or {}, U, "o_stancepos")
    Sld(p, "Icon size", "0 = as tall as the health bar.", 0, 64, 1, U, "o_stancesize", Px)

    Card(p, "Glow and indicators", { tip = "A glow round the frame and a small square for aggro and combat; combat text on the frame." })
    Chk(p, "Glow with aggro", nil, U, "glowaggro")
    Chk(p, "Glow in combat", nil, U, "glowcombat")
    Chk(p, "Square with aggro", nil, U, "squareaggro")
    Chk(p, "Square in combat", nil, U, "squarecombat")
    Drop(p, "Square at", nil, DD("positions"), U, "squarepos")
    Sld(p, "Square size", nil, 2, 30, 1, U, "squaresize", Px)
    Chk(p, "Combat text on the frame", "Hits and heals on the portrait or bar.", U, "hitindicator")
    Drop(p, "Combat text font", nil, DD("fonts", "font"), U, "hitindicatorfont")
    Sld(p, "Combat text size", nil, 8, 40, 1, U, "hitindicatorsize", Px)

    Card(p, "Buff and dispel markers", { tip = "Small markers for your buffs, HoTs and procs, and for debuffs you can dispel. Best on party and raid frames." })
    Chk(p, "Buff markers", nil, U, "buff_indicator")
    Chk(p, "Your buffs", nil, U, "show_buffs")
    Chk(p, "HoTs", nil, U, "show_hots")
    Chk(p, "HoTs of every class", nil, U, "all_hots")
    Chk(p, "Procs", nil, U, "show_procs")
    Chk(p, "Procs of every class", nil, U, "all_procs")
    Chk(p, "Totems", nil, U, "show_totems")
    Chk(p, "Time left", nil, U, "indicator_time")
    Chk(p, "Stacks", nil, U, "indicator_stacks")
    Sld(p, "Marker size", nil, 4, 30, 1, U, "indicator_size", Px)
    Drop(p, "Marker spacing", nil, DD("spacing"), U, "indicator_spacing")
    Drop(p, "Markers at", nil, DD("positions"), U, "indicator_pos")
    Card(p, "Dispel markers")
    Drop(p, "Dispel markers", nil, DD("uf_debuff_indicator"), U, "debuff_indicator")
    Chk(p, "Only what you can dispel", nil, U, "debuff_ind_class")
    Drop(p, "Dispel marker at", nil, DD("positions"), U, "debuff_ind_pos")
    Drop(p, "Dispel marker size", nil, DD("uf_debuff_indicator_size"), U, "debuff_ind_size")

    Card(p, "Colours", { tip = "This frame's own colours (or the All frames tab's)." })
    Chk(p, "Use the All frames colours", "On: this frame takes the colours set on the All frames tab.", U, "defcolor")
    Drop(p, "Health bar colour", nil, DD("uf_color"), U, "custom")
    Color(p, "Own health colour", nil, U, "customcolor")
    Chk(p, "Fade to the own colour", nil, U, "customfade")
    Chk(p, "Own colour at full health", nil, U, "customfullhp")
    Chk(p, "Own health background", nil, U, "custombg")
    Color(p, "Health background", nil, U, "custombgcolor")
    Chk(p, "Own power background", nil, U, "custompbg")
    Color(p, "Power background", nil, U, "custompbgcolor")
    Color(p, "Mana", nil, U, "manacolor")
    Color(p, "Rage", nil, U, "ragecolor")
    Color(p, "Energy", nil, U, "energycolor")
    Color(p, "Focus", nil, U, "focuscolor")

    -- the raid frames' grid (user, 25 Oct 2026: "no raid layout options
    -- easily accessible"): its own section and card, opened by layout mode's
    -- right-click on the raid box. Every change lays the real grid out again.
    local function R() return C.unitframes.raid end
    local function UR() UF.Apply("raid") end
    Card(p, "Raid layout", { tip = "How the raid frames are laid out: columns and rows, which way they grow and the gap. "
      .. "The size of each frame: beside the preview. Layout mode (Move frames) moves the whole raid as one box; its mouse wheel sizes the "
      .. "frames a pixel at a time and keeps the grid." })
    W.Live(p, function()
      local cfg = R()
      local _, _, x, y = string.find(cfg.raidlayout or "", "(%d+)x(%d+)")
      local cl = _G.pfRaidCluster
      local size = cl and cl:GetWidth() and (math.floor(cl:GetWidth() * cl:GetScale() + .5) .. " x "
        .. math.floor(cl:GetHeight() * cl:GetScale() + .5) .. " px") or "?"
      return "|cffffffff" .. (x or "?") .. " columns x " .. (y or "?") .. " rows|r of " .. (cfg.width or "?") .. " x "
        .. (cfg.height or "?") .. " px frames - the whole raid " .. size
    end)
    Drop(p, "Columns x rows", "Columns across, rows up or down. 5 x 8 = the eight groups as rows of five.", DD("uf_raidlayout"), R, "raidlayout", UR)
    Drop(p, "Fill", "Which way the grid fills: a row at a time, or a column at a time.", DD("orientation"), R, "raidfill", UR)
    W.Dropdown(p, "Rows grow", "Where the first row is: at the bottom, the next ones above it (UpsiUI's way), or at the top.",
      { { key = "UP", label = "Up (first row at the bottom)" }, { key = "DOWN", label = "Down (first row at the top)" } },
      function() return R().o_growy or "UP" end, function(v) R().o_growy = v UR() end)
    W.Dropdown(p, "Columns grow", "Where the first column is.",
      { { key = "RIGHT", label = "Right (first column on the left)" }, { key = "LEFT", label = "Left (first column on the right)" } },
      function() return R().o_growx or "RIGHT" end, function(v) R().o_growx = v UR() end)
    Sld(p, "Gap between frames", nil, 0, 20, 1, R, "raidpadding", Px, UR)
    Card(p, "Group labels")
    Chk(p, "Group labels", nil, R, "raidgrouplabel", UR)
    Sld(p, "Labels: across", nil, -50, 50, 1, R, "grouplabelxoff", Px, UR)
    Sld(p, "Labels: up / down", nil, -50, 50, 1, R, "grouplabelyoff", Px, UR)
    -- (17 Dec 2026, Iso) the Raid pets box's own grid; layout mode's right-click on it opens this card
    local function RPL() if pfUI.uf.raidpets and pfUI.uf.raidpets.Fill then pfUI.uf.raidpets:Fill() end end
    local function U0() return C.unitframes end
    Card(p, "Raid pets", { tip = "The Raid pets box (switch it on under All frames: party and raid). Its frames look like "
      .. "the raid frames; here is how they are laid out." })
    W.Dropdown(p, "Layout", "Like the raid frames (their columns and growth), or the pets' own choices below.",
      { { key = "raid", label = "Like the raid frames" }, { key = "own", label = "Its own layout" } },
      function() return C.unitframes.rp_layout or "raid" end, function(v) C.unitframes.rp_layout = v RPL() end)
    W.Dropdown(p, "Grow", "Pets side by side in rows (horizontal), or one under another in columns (vertical).",
      { { key = "horizontal", label = "Horizontal (rows)" }, { key = "vertical", label = "Vertical (columns)" } },
      function() return C.unitframes.rp_fill or "horizontal" end, function(v) C.unitframes.rp_fill = v RPL() end)
    Sld(p, "Pets per row / column", nil, 1, 40, 1, U0, "rp_count", nil, RPL)
    W.Dropdown(p, "Rows grow", nil,
      { { key = "DOWN", label = "Down (first row at the top)" }, { key = "UP", label = "Up (first row at the bottom)" } },
      function() return C.unitframes.rp_growy or "DOWN" end, function(v) C.unitframes.rp_growy = v RPL() end)
    W.Dropdown(p, "Columns grow", nil,
      { { key = "RIGHT", label = "Right (first column on the left)" }, { key = "LEFT", label = "Left (first column on the right)" } },
      function() return C.unitframes.rp_growx or "RIGHT" end, function(v) C.unitframes.rp_growx = v RPL() end)
    W.Buttons(p, { { "Move the raid frames", function()
      if _G.SlashCmdList and _G.SlashCmdList.PFMOVEUI then _G.SlashCmdList.PFMOVEUI("") end
    end, 170, "Layout mode: drag the raid box; the mouse wheel over it sizes the frames (Shift: 5 px a notch)." } })

    -- what all frames share, after this frame's own cards
    SharedBottom(p)
    TestCard(p)

    -- only the picked section shows (also after every refresh)
    UF.Filter(p)
    table.insert(p.items, { Refresh = function() UF.Filter(p) end })
  end

  -- ---------------------------------------------------------------- click casting

  -- (25 Dec 2026, user: "we should have access to every spell and rank on our toon so we dont have to type the name and
  -- rank each time") the page is one table: a row per key, a column per mouse button. A click on a box opens the picker:
  -- every spell of the spell book with a button per rank. What is stored has not changed: "Flash Heal" (always the
  -- highest rank), "Flash Heal(Rank 4)", "target", "menu" or a /macro line in C.unitframes.clickcast<button><key>.
  local CC = { cells = {}, rows = {}, tabs = {} }
  pfUI.clickPicker = CC
  CC.BUTTONS = { { "", "Left button", "Left click" }, { "2", "Right button", "Right click" }, { "3", "Middle button", "Middle click" },
    { "4", "Button 4", "Button 4" }, { "5", "Button 5", "Button 5" } }
  CC.KEYS = { { "", "No key" }, { "_shift", "Shift" }, { "_alt", "Alt" }, { "_ctrl", "Ctrl" } }
  local UNKNOWN = "Interface\\Icons\\INV_Misc_QuestionMark"

  -- the spell book: { { name, icon, spells = { { name, tex, index, ranks = { { index, "Rank 1", 1 }, ... } } } } }, and
  -- every spell under its name in small letters. Read again when the book changes.
  function CC.Book()
    if CC.book then return CC.book, CC.byName end
    local out, by = {}, {}
    local kind = BOOKTYPE_SPELL or "spell"
    local tabs = GetNumSpellTabs and GetNumSpellTabs() or 0
    for t = 1, tabs do
      local tname, ttex, offset, num = GetSpellTabInfo(t)
      local list = {}
      for i = (offset or 0) + 1, (offset or 0) + (num or 0) do
        local n, r = GetSpellName(i, kind)
        if n and n ~= "" and not (IsPassiveSpell and IsPassiveSpell(i, kind)) then
          if r == "" then r = nil end
          local s = by[string.lower(n)]
          if not s then
            s = { name = n, tex = GetSpellTexture(i, kind), ranks = {} }
            by[string.lower(n)] = s
            table.insert(list, s)
          end
          local _, _, no = string.find(r or "", "(%d+)")
          s.index = i
          if no then table.insert(s.ranks, { i, r, tonumber(no) }) end
        end
      end
      if table.getn(list) > 0 then table.insert(out, { tname or "?", ttex, spells = list }) end
    end
    CC.book, CC.byName = out, by
    return out, by
  end

  -- what a stored text does: kind ("none", "target", "menu", "macro", "spell", "unknown"), spell, rank entry
  function CC.Read(text)
    text = text or ""
    if text == "" then return "none" end
    if string.find(text, "^/") then return "macro" end
    if string.find(text, "^target") then return "target" end
    if string.find(text, "^menu") then return "menu" end
    local _, by = CC.Book()
    local low = string.lower(text)
    if by[low] then return "spell", by[low] end
    local _, _, name, rank = string.find(low, "^(.-)%s*%(([^()]*)%)$")
    local s = name and by[name]
    if s then
      if rank == "" then return "spell", s end
      for _, r in ipairs(s.ranks) do if string.lower(r[2]) == rank then return "spell", s, r end end
    end
    return "unknown"
  end

  -- icon, first line, second line, good (nil = something is wrong with it)
  function CC.Describe(text, button)
    local kind, s, r = CC.Read(text)
    if kind == "none" then
      return nil, button == "2" and "Opens the menu" or "Targets them", "nothing set", true
    elseif kind == "target" then return "Interface\\Icons\\Ability_Hunter_SniperShot", "Target them", nil, true
    elseif kind == "menu" then return "Interface\\Icons\\INV_Misc_Note_01", "Open the menu", nil, true
    elseif kind == "macro" then return "Interface\\Icons\\INV_Misc_Note_05", "Your own macro", text, true
    elseif kind == "spell" then
      local n = table.getn(s.ranks)
      return s.tex, s.name, r and r[2] or (n > 0 and "Highest rank" or nil), true
    end
    return UNKNOWN, text, "Not in your spell book", nil
  end

  function CC.Get(key) return C.unitframes["clickcast" .. key] or "" end
  -- the frames take a new click at once
  function CC.Apply()
    for _, f in ipairs(pfUI.uf.frames or {}) do if f.EnableClickCast and f.config then f:EnableClickCast() end end
  end
  function CC.AnyFrame()
    for _, u in ipairs(UF.UNITS) do if C.unitframes[u[1]] and C.unitframes[u[1]].clickcast == "1" then return true end end
  end
  -- (27 Dec 2026, user: seven spells on the clicks, "click casting is not working ... at all": every frame was off, and only
  -- a line in small letters said so) the frames of the people you help
  CC.FRIENDS = { "player", "target", "ttarget", "focus", "pet", "group", "grouppet", "raid" }
  function CC.FramesOn()
    for _, k in ipairs(CC.FRIENDS) do if C.unitframes[k] then C.unitframes[k].clickcast = "1" end end
    CC.Apply()
  end
  function CC.Set(key, text)
    C.unitframes["clickcast" .. key] = text or ""
    -- a spell picked while no frame listens: they do from now on. (One switched off again stays off while another is on.)
    if (text or "") ~= "" and text ~= "target" and text ~= "menu" and not CC.AnyFrame() then CC.FramesOn() end
    CC.Apply()
    if CC.win then CC.win:Hide() end
    W.Changed()
  end
  function CC.Title(bt, mod) return (mod[1] ~= "" and (mod[2] .. " + ") or "") .. bt[3] end

  -- ---------------------------------------------------------------- the picker

  local ROWS, ROWH, PW, CHIPS = 11, 28, 700, 352
  local function SpellTip(owner, index, line)
    GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
    GameTooltip:SetSpell(index, BOOKTYPE_SPELL or "spell")
    GameTooltip:AddLine(W.T(line), W.C.accent[1], W.C.accent[2], W.C.accent[3], 1)
    GameTooltip:Show()
  end
  local HIGH = "Always your highest rank, also after you train a new one."

  local function Chip(row)
    local b = W.Button(row, "", 24, 20)
    b:SetScript("OnClick", function() CC.Set(CC.key, this.text) end)
    b:SetScript("OnEnter", function() SpellTip(this, this.index, this.say) end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return b
  end

  local function PickerRow(win, i)
    local r = CreateFrame("Button", nil, win)
    r:SetHeight(ROWH - 2)
    r:SetPoint("TOPLEFT", win, "TOPLEFT", 12, -(134 + (i - 1) * ROWH))
    r:SetPoint("RIGHT", win, "RIGHT", -30, 0)
    local bg = W.Fill(r, W.C.head, .35, "BACKGROUND")
    bg:SetAllPoints(r)
    W.Hover(r, .06)
    r.icon = r:CreateTexture(nil, "ARTWORK")
    r.icon:SetWidth(22)
    r.icon:SetHeight(22)
    r.icon:SetPoint("LEFT", r, "LEFT", 2, 0)
    r.icon:SetTexCoord(.08, .92, .08, .92)
    r.name = W.Font(r:CreateFontString(nil, "OVERLAY"), 12, W.C.text[1], W.C.text[2], W.C.text[3])
    r.name:SetPoint("LEFT", r.icon, "RIGHT", 8, 0)
    r.name:SetWidth(PW - 42 - 32 - 74 - CHIPS - 8)
    r.name:SetHeight(14)
    r.name:SetJustifyH("LEFT")
    r.high = Chip(r)
    r.high:SetWidth(66)
    r.high:SetPoint("RIGHT", r, "RIGHT", -(CHIPS + 4), 0)
    r.chips = {}
    r:SetScript("OnClick", function() CC.Set(CC.key, this.spell.name) end)
    r:SetScript("OnEnter", function() SpellTip(this, this.spell.index, table.getn(this.spell.ranks) > 0 and HIGH or "Click to use it.") end)
    r:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return r
  end

  -- (the ranks not in use stay easy to read)
  local function Lit(b, on)
    W.Pick(b, on)
    if not on then b.label:SetTextColor(W.C.text[1], W.C.text[2], W.C.text[3]) end
  end

  -- one spell on a line: "Highest", then a button per rank
  local function PaintRow(r, s, cur, curRank)
    r.spell = s
    r.icon:SetTexture(s.tex)
    r.name:SetText(s.name)
    local n = table.getn(s.ranks)
    r.high:SetText(n > 0 and "Highest" or "Use")
    r.high.text, r.high.index, r.high.say = s.name, s.index, n > 0 and HIGH or "Click to use it."
    Lit(r.high, cur == s and not curRank)
    -- (a spell with very many ranks gets smaller buttons: all of them always fit)
    local w = n > 0 and math.min(26, math.floor((CHIPS + 2) / n) - 2) or 26
    for i = 1, math.max(n, table.getn(r.chips)) do
      local c = r.chips[i]
      if i <= n then
        if not c then c = Chip(r) r.chips[i] = c end
        local k = s.ranks[i]
        c:SetWidth(w)
        c:ClearAllPoints()
        c:SetPoint("LEFT", r, "RIGHT", -CHIPS + (i - 1) * (w + 2), 0)
        c:SetText(tostring(k[3]))
        c.text, c.index, c.say = s.name .. "(" .. k[2] .. ")", k[1], "Always this rank: " .. k[2]
        Lit(c, cur == s and curRank == k)
        c:Show()
      else
        c:Hide()
      end
    end
    r:Show()
  end

  -- what the list holds: the open tab (nil = all of them), and the words typed
  function CC.Fill()
    local win = CC.win
    local find = string.lower(win.search:GetText() or "")
    local list = {}
    local book = CC.Book()
    local n = table.getn(book)
    for i = 1, n do
      -- (your class's spells first; the General tab, the book's first, last)
      local t = i < n and i + 1 or 1
      if not CC.tab or CC.tab == t then
        for _, s in ipairs(book[t].spells) do
          if find == "" or string.find(string.lower(s.name), find, 1, true) then table.insert(list, s) end
        end
      end
    end
    CC.list = list
    CC.Paint()
  end
  function CC.Paint()
    local win = CC.win
    local list, n = CC.list or {}, table.getn(CC.list or {})
    CC.top = math.max(0, math.min(math.max(0, n - ROWS), CC.top or 0))
    local _, cur, rank = CC.Read(CC.Get(CC.key))
    for i = 1, ROWS do
      local s = list[CC.top + i]
      if s then
        CC.rows[i] = CC.rows[i] or PickerRow(win, i)
        PaintRow(CC.rows[i], s, cur, rank)
      elseif CC.rows[i] then CC.rows[i]:Hide() end
    end
    win.bar.setting = true
    win.bar:SetMinMaxValues(0, math.max(0, n - ROWS))
    win.bar:SetValue(CC.top)
    win.bar.setting = nil
    if n > ROWS then win.bar:Show() else win.bar:Hide() end
    if n == 0 then win.none:Show() else win.none:Hide() end
    if (win.search:GetText() or "") == "" then win.hint:Show() else win.hint:Hide() end
  end

  -- All, then a button per page of the spell book
  local function PaintTabs()
    local win, book = CC.win, CC.Book()
    local n = table.getn(book)
    if CC.tab and not book[CC.tab] then CC.tab = nil end
    local w = math.floor((PW - 24 - n * 4) / (n + 1))
    for i = 1, math.max(n + 1, table.getn(CC.tabs)) do
      local b = CC.tabs[i]
      if i <= n + 1 then
        if not b then
          b = W.Button(win, "", 80, 22)
          b:SetScript("OnClick", function() CC.tab, CC.top = this.tab, 0 PaintTabs() CC.Fill() end)
          CC.tabs[i] = b
        end
        local t = i > 1 and (i <= n and i or 1) or nil
        b.tab = t
        b:SetWidth(i <= n and w or PW - 24 - n * (w + 4)) -- (the last one ends where the window's edge line is)
        b:ClearAllPoints()
        b:SetPoint("TOPLEFT", win, "TOPLEFT", 12 + (i - 1) * (w + 4), -104)
        b:SetText(t and book[t][1] or "All spells")
        Lit(b, CC.tab == t)
        b:Show()
      else
        b:Hide()
      end
    end
  end
  CC.PaintTabs = PaintTabs

  local function Picker()
    if CC.win then return CC.win end
    local win = CreateFrame("Frame", "pfClickPicker", UIParent)
    win:SetToplevel(true)
    CC.win = win
    win:SetFrameStrata("FULLSCREEN_DIALOG")
    win:SetWidth(PW)
    win:SetHeight(134 + ROWS * ROWH + 48)
    win:SetClampedToScreen(true)
    win:EnableMouse(true)
    win:EnableMouseWheel(true)
    W.Flat(win, W.C.panel, 1, W.C.lineHi)
    win:Hide()
    table.insert(W.menus, win)
    win.title = W.Font(win:CreateFontString(nil, "OVERLAY"), 15, W.C.title[1], W.C.title[2], W.C.title[3])
    win.title:SetPoint("TOPLEFT", win, "TOPLEFT", 12, -12)
    local x = W.Button(win, "x", 22, 22)
    x:SetPoint("TOPRIGHT", win, "TOPRIGHT", -12, -8)
    x:SetScript("OnClick", function() win:Hide() end)

    win.search = W.EditBox(win, 240, "pfClickPickerSearch")
    win.search:SetHeight(24)
    win.search:SetPoint("TOPRIGHT", x, "TOPLEFT", -8, 1)
    win.hint = W.Font(win.search:CreateFontString(nil, "OVERLAY"), 11, W.C.dim[1], W.C.dim[2], W.C.dim[3])
    win.hint:SetPoint("LEFT", win.search, "LEFT", 7, 0)
    win.hint:SetText("Find a spell...")
    win.search:SetScript("OnTextChanged", function() if CC.key then CC.top = 0 CC.Fill() end end)
    win.search:SetScript("OnEscapePressed", function() win:Hide() end)
    -- Enter takes the first spell found
    win.search:SetScript("OnEnterPressed", function()
      if (this:GetText() or "") ~= "" and CC.list and CC.list[1] then CC.Set(CC.key, CC.list[1].name) end
    end)

    -- the clicks that are no spell
    local w = math.floor((PW - 24 - 2 * 4) / 3)
    win.plain = {}
    for i, d in ipairs({ { "target", "Target them", "The click makes them your target." },
        { "menu", "Open the menu", "The click opens their right-click menu." },
        { "", "Nothing set", "Empties this click. An empty right click opens the menu, any other targets them." } }) do
      local b = W.Button(win, d[2], i < 3 and w or PW - 24 - 2 * (w + 4), 26)
      b:SetPoint("TOPLEFT", win, "TOPLEFT", 12 + (i - 1) * (w + 4), -42)
      b.text = d[1]
      b:SetScript("OnClick", function() CC.Set(CC.key, this.text) end)
      W.Tip(b, d[2], d[3])
      win.plain[i] = b
    end
    win.head = W.Font(win:CreateFontString(nil, "OVERLAY"), 11, W.C.dim[1], W.C.dim[2], W.C.dim[3])
    win.head:SetPoint("TOPLEFT", win, "TOPLEFT", 12, -82)
    win.head:SetText("Or a spell from your spell book. Highest = always your best rank, a number = always that rank.")

    win.none = W.Font(win:CreateFontString(nil, "OVERLAY"), 12, W.C.dim[1], W.C.dim[2], W.C.dim[3])
    win.none:SetPoint("TOP", win, "TOP", 0, -170)
    win.none:SetText("No spell with that name in your spell book.")

    local bar = CreateFrame("Slider", nil, win)
    win.bar = bar
    bar:SetOrientation("VERTICAL")
    bar:SetWidth(10)
    bar:SetPoint("TOPRIGHT", win, "TOPRIGHT", -12, -134)
    bar:SetHeight(ROWS * ROWH - 2)
    W.Fill(bar, W.C.field, 1, "BACKGROUND"):SetAllPoints(bar)
    local th = bar:CreateTexture(nil, "OVERLAY")
    th:SetTexture("Interface\\ChatFrame\\ChatFrameBackground")
    th:SetVertexColor(W.C.accent[1], W.C.accent[2], W.C.accent[3], .9)
    th:SetWidth(10)
    th:SetHeight(36)
    bar:SetThumbTexture(th)
    bar:SetValueStep(1)
    bar:SetMinMaxValues(0, 0)
    bar:SetValue(0)
    bar:SetScript("OnValueChanged", function()
      if this.setting then return end
      local v = math.floor((this:GetValue() or 0) + .5)
      if v ~= CC.top then CC.top = v CC.Paint() end
    end)
    win:SetScript("OnMouseWheel", function() CC.top = (CC.top or 0) - (arg1 or 0) * 3 CC.Paint() end)

    -- your own text, as before: a name this character has not learned, or a macro
    local lab = W.Font(win:CreateFontString(nil, "OVERLAY"), 11, W.C.dim[1], W.C.dim[2], W.C.dim[3])
    lab:SetPoint("BOTTOMLEFT", win, "BOTTOMLEFT", 12, 18)
    lab:SetText("Or type a spell or a /macro line:")
    local save = W.Button(win, "Save", 66, 24)
    save:SetPoint("BOTTOMRIGHT", win, "BOTTOMRIGHT", -12, 11)
    win.own = W.EditBox(win, 100, "pfClickPickerOwn")
    win.own:SetHeight(24)
    win.own:SetPoint("BOTTOMRIGHT", save, "BOTTOMLEFT", -6, 0)
    win.own:SetPoint("LEFT", win, "LEFT", 230, 0)
    local function Save() CC.Set(CC.key, (string.gsub(win.own:GetText() or "", "^%s*(.-)%s*$", "%1"))) end
    save:SetScript("OnClick", Save)
    win.own:SetScript("OnEnterPressed", Save)
    win.own:SetScript("OnEscapePressed", function() win:Hide() end)
    W.Tip(win.own, "Your own text", "A spell name, with or without its rank: Flash Heal(Rank 4). Or a macro line that starts with /. Press Enter to save.")
    win:SetScript("OnHide", function()
      win.search:ClearFocus()
      win.own:ClearFocus()
      GameTooltip:Hide()
      CC.key = nil
      this:Hide()
    end)
    return win
  end

  function CC.Open(cell)
    local win = Picker()
    if win:IsShown() and CC.key == cell.key then win:Hide() return end
    win:Hide()
    CC.book, CC.top = nil, 0
    CC.key = nil -- (emptying the search box is no search)
    win.search:SetText("")
    CC.key = cell.key
    win.anchor = cell
    win.title:SetText(cell.title)
    local text = CC.Get(cell.key)
    local kind, s = CC.Read(text)
    win.own:SetText((kind == "macro" or kind == "unknown") and text or "")
    for _, b in ipairs(win.plain) do Lit(b, (b.text == "" and kind == "none") or (b.text ~= "" and kind == b.text)) end
    -- as big as the options window, under the box that was clicked
    local ui, own = UIParent:GetEffectiveScale() or 1, cell:GetEffectiveScale() or 1
    if ui > 0 and own > 0 then win:SetScale(math.max(.4, math.min(2, own / ui))) end
    win:ClearAllPoints()
    win:SetPoint("TOPLEFT", cell, "BOTTOMLEFT", 0, -4)
    PaintTabs()
    CC.Fill()
    -- the spell in use is on screen
    for i, e in ipairs(CC.list) do if e == s and i > ROWS then CC.top = i - math.floor(ROWS / 2) CC.Paint() end end
    win:Show()
    win.search:SetFocus()
  end

  -- ---------------------------------------------------------------- the table

  local function Cell(box, key, title, button)
    local b = CreateFrame("Button", nil, box)
    b.key, b.title, b.button = key, title, button
    W.Flat(b, W.C.btn, 1, W.C.line)
    W.Hover(b, .07)
    b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetWidth(30)
    b.icon:SetHeight(30)
    b.icon:SetPoint("LEFT", b, "LEFT", 6, 0)
    b.icon:SetTexCoord(.08, .92, .08, .92)
    b.name = W.Font(b:CreateFontString(nil, "OVERLAY"), 12, W.C.text[1], W.C.text[2], W.C.text[3])
    b.name:SetHeight(14)
    b.name:SetJustifyH("LEFT")
    b.sub = W.Font(b:CreateFontString(nil, "OVERLAY"), 10, W.C.dim[1], W.C.dim[2], W.C.dim[3])
    b.sub:SetHeight(12)
    b.sub:SetJustifyH("LEFT")
    b:SetScript("OnClick", function()
      if arg1 == "RightButton" then CC.Set(this.key, "") else CC.Open(this) end
    end)
    b:SetScript("OnEnter", function()
      local text = CC.Get(this.key)
      local kind, s, r = CC.Read(text)
      GameTooltip:SetOwner(this, "ANCHOR_RIGHT")
      if kind == "spell" then
        GameTooltip:SetSpell(r and r[1] or s.index, BOOKTYPE_SPELL or "spell")
      else
        GameTooltip:AddLine(W.T(this.title), W.C.title[1], W.C.title[2], W.C.title[3])
        if kind == "macro" then GameTooltip:AddLine(text, 1, 1, 1, 1)
        elseif kind == "unknown" then
          GameTooltip:AddLine(W.T("This character does not know this spell, so the click casts nothing."), 1, 1, 1, 1)
        end
      end
      GameTooltip:AddLine(W.T("Click: pick a spell and rank. Right-click: empty it."), W.C.accent[1], W.C.accent[2], W.C.accent[3], 1)
      GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return b
  end

  local function PaintCell(b)
    local icon, name, sub, good = CC.Describe(CC.Get(b.key), b.button)
    local x = icon and 44 or 10
    if icon then b.icon:SetTexture(icon) b.icon:Show() else b.icon:Hide() end
    b.name:ClearAllPoints()
    b.name:SetPoint("LEFT", b, "LEFT", x, sub and 7 or 0)
    b.name:SetWidth(b.room - x - 6)
    b.name:SetText(name)
    b.sub:ClearAllPoints()
    b.sub:SetPoint("LEFT", b, "LEFT", x, -8)
    b.sub:SetWidth(b.room - x - 6)
    b.sub:SetText(sub or "")
    local t, d = icon and W.C.text or W.C.dim, W.C.dim
    b.name:SetTextColor(t[1], t[2], t[3])
    if good then b.sub:SetTextColor(d[1], d[2], d[3]) else b.sub:SetTextColor(1, .45, .35) end
  end
  function CC.PaintCells() for _, b in ipairs(CC.cells) do PaintCell(b) end end

  BUILD.ufclick = function(p)
    W.Heading(p, "Click casting", { about = "Cast by clicking a unit frame: pick a spell and its rank for each mouse button and key. "
      .. "The picker lists every spell your character knows; a macro line works too." })
    W.Card(p, "Your clicks", { tip = "A row for each key you hold, a column for each mouse button. Click a box to pick a spell and rank from "
      .. "your spell book, right-click it to empty it. A change works at once." })
    local LAB, GAP, HEAD, CH = 74, 6, 24, 42
    local box = W.Box(p, HEAD + table.getn(CC.KEYS) * (CH + GAP) + 8)
    CC.box, CC.cells = box, {}
    local cw = math.floor((W.CW - LAB - 10 - table.getn(CC.BUTTONS) * GAP) / table.getn(CC.BUTTONS))
    for i, bt in ipairs(CC.BUTTONS) do
      local h = W.Font(box:CreateFontString(nil, "OVERLAY"), 12, W.C.title[1], W.C.title[2], W.C.title[3])
      h:SetPoint("BOTTOMLEFT", box, "TOPLEFT", LAB + 10 + (i - 1) * (cw + GAP), -(HEAD - 4))
      h:SetText(bt[2])
    end
    for j, mod in ipairs(CC.KEYS) do
      local y = HEAD + (j - 1) * (CH + GAP)
      local h = W.Font(box:CreateFontString(nil, "OVERLAY"), 12, W.C.title[1], W.C.title[2], W.C.title[3])
      h:SetPoint("LEFT", box, "TOPLEFT", 12, -(y + CH / 2))
      h:SetText(mod[2])
      for i, bt in ipairs(CC.BUTTONS) do
        local title = CC.Title(bt, mod)
        local b = Cell(box, bt[1] .. mod[1], title, bt[1])
        b:SetWidth(cw)
        b:SetHeight(CH)
        b.room = cw
        b:SetPoint("TOPLEFT", box, "TOPLEFT", LAB + 10 + (i - 1) * (cw + GAP), -y)
        table.insert(CC.cells, b)
        table.insert(W.index, { page = p, card = p.cur, label = W.T(title), desc = W.T("The spell and rank this click casts."), region = b, button = b })
      end
    end
    table.insert(p.items, { Refresh = CC.PaintCells })
    -- the spell book changed (a new rank, a talent)
    box:SetScript("OnShow", function() CC.book = nil this:RegisterEvent("SPELLS_CHANGED") CC.PaintCells() end)
    box:SetScript("OnHide", function() this:UnregisterEvent("SPELLS_CHANGED") if CC.win then CC.win:Hide() end end)
    box:RegisterEvent("SPELLS_CHANGED")
    box:SetScript("OnEvent", function() CC.book = nil CC.PaintCells() end)
    W.Live(p, function()
      return CC.AnyFrame() and "|cff999999Click a box to pick a spell and rank. Right-click empties it.|r"
        or "|cffff7359Click casting is off: no frame uses these clicks. Press the button below to switch it on.|r"
    end)
    W.Buttons(p, { { "Switch on for my frames", CC.FramesOn, 200,
      "Click casting works on your own frame, your target and its target, focus, pet, party, party pets and raid. Single frames: the boxes below." } })

    W.Card(p, "Frames with click casting")
    for _, u in ipairs(UF.UNITS) do
      local key = u[1]
      PfChk(p, u[2], nil, function() return C.unitframes[key] end, "clickcast", function() UF.Apply(key) CC.Apply() end)
    end
    -- (24 Nov 2026, Khijazi: "if you set up the click casting, it no longer targets them") a spell on a left click
    -- can target the player as well
    W.Card(p, "Targeting")
    PfChk(p, "Left-click spells also target", "A spell (or macro) on any left click - plain, Shift, Alt or Ctrl - also makes that "
      .. "player your target, so you can click-heal and still have them targeted. Off: the spell goes on them and your "
      .. "target stays as it was. Plain left click with nothing set (\"target\") always targets.",
      function() return C.unitframes end, "clickcasttarget")
  end

  -- layout mode's right-click on a frame opens Frames on its tab
  O.tabs = O.tabs or {}
  O.tabs.ufframes = function(key)
    if BY[key] then
      UF.cur = key
      if key == "raid" then UF.sec = "raid" end
      if UF.mini then UF.mini.Refresh() end
    end
  end

  O.replaced[T["Unit Frames"]], O.replaced["Unit Frames"] = true, true
  O:AddPage("Unit Frames", "ufframes", "Frames", BUILD.ufframes)
  O:AddPage("Unit Frames", "ufclick", "Click casting", BUILD.ufclick)
end)
