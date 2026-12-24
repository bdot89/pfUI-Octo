if UpsiUI_Skip then return end pfUI:RegisterModule("octo-windows", "vanilla:tbc", function ()
  -- pfUI Octo :: a sharp, solid look for the game's windows (4 Dec 2026; user, after players called the see-through
  -- windows "cheap": "the tattered look can go ... highly professional and sharp. With sharp borders and artwork
  -- where needed, all respective to what window it is, i.e. talents give them headers").
  -- Second pass the same day (user on the first one, a swirly slate picture + a 32% header + 2 px corners: "make it
  -- bolder and remove the stupid ... artwork and old looks ... should be highly professional ... HIGH QUALITY ALL
  -- WINDOWS"): no picture art at all any more, only clean flat shapes drawn from WHITE8X8:
  --   * a solid panel with a soft top-to-bottom shade, nothing of the world behind it
  --   * a solid header bar (windows taller than SMALL) with a 1 px accent rule under it and a short shadow below
  --   * a 1 px grey outline round the whole window (corner brackets dropped the same day)
  --   * an emblem for the window (spellbook = open tab, talents = open tree, character = class crest, others an icon
  --     that fits) in a sharp 1 px accent frame, and a header text where the window has one (tab / tree name)
  --   * talents: the tree's own painting, faint, behind the talents
  --   * spellbook: a quiet row behind each spell, the open side tab marked with an accent bar
  -- Every pfUI-skinned window in OW.WINDOWS; small pop-ups get the panel and outline without the header.
  -- C.appearance.octowin "1" | "0" (Settings > Scale, profiles and look > "Sharp window look"), live.
  -- Everything lies on the skin's backdrop frame (under the window's own buttons and texts) except the emblem.

  pfUI:UpdateConfig("appearance", nil, "octowin", "1")
  if pfUI.octonew and pfUI.octonew.Add then
    pfUI.octonew.Add({ id = "octowin", page = "stgeneral", label = "Sharp window look", ver = "1.3.24",
      text = "The game's windows get a solid panel, a header bar with an emblem for each window and sharp accent edges." })
  end

  local FLAT = "Interface\\Buttons\\WHITE8X8"
  local OW = {}
  pfUI.octowin = OW
  OW.HEAD = 30     -- header bar height
  OW.SMALL = 220   -- windows lower than this get no header bar

  -- window -> emblem (an icon path, or a function giving one) and an optional header text function
  local function ClassCrest()
    local _, class = UnitClass("player")
    local c = class and CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[class]
    if c then return (pfUI.media and pfUI.media["img:classicons"]) or pfUI_DIR .. "img\\classicons", c end
    return "Interface\\Icons\\INV_Chest_Plate16"
  end
  local function TalentTab()
    local f = _G.PlayerTalentFrame or _G.TalentFrame
    local tab = f and PanelTemplates_GetSelectedTab and PanelTemplates_GetSelectedTab(f) or 1
    if not GetTalentTabInfo then return end
    local name, icon, points = GetTalentTabInfo(tab)
    return icon, nil, name and (name .. "   |cffaaaaaa" .. (points or 0) .. " points|r")
  end
  local function SpellTab()
    -- the checked side tab first (Anasterian, 5 Dec 2026: the header showed the tab opened before -
    -- "Companions" over paladin spells); selectedSkillLine only as the fallback
    local i
    for n = 1, 8 do
      local tab = _G["SpellBookSkillLineTab" .. n]
      if tab and tab:IsShown() and tab.GetChecked and tab:GetChecked() then i = n break end
    end
    i = i or (SpellBookFrame and SpellBookFrame.selectedSkillLine) or 1
    if not GetSpellTabInfo then return end
    local name, icon = GetSpellTabInfo(i)
    if not icon then return "Interface\\Icons\\INV_Misc_Book_09" end
    return icon, nil, name
  end

  local I = "Interface\\Icons\\"
  OW.WINDOWS = {
    SpellBookFrame = SpellTab,
    TalentFrame = TalentTab, PlayerTalentFrame = TalentTab,
    CharacterFrame = ClassCrest,
    InspectFrame = I .. "INV_Misc_Spyglass_02",
    FriendsFrame = I .. "Spell_Holy_PrayerOfSpirit",
    QuestLogFrame = I .. "INV_Misc_Book_08",
    QuestFrame = I .. "INV_Scroll_03",
    GossipFrame = I .. "INV_Misc_Note_01",
    MerchantFrame = I .. "INV_Misc_Coin_02",
    AuctionFrame = I .. "INV_Misc_Coin_17",
    MailFrame = I .. "INV_Letter_15",
    OpenMailFrame = I .. "INV_Letter_04",
    TradeSkillFrame = I .. "Trade_BlackSmithing",
    CraftFrame = I .. "Trade_Engraving",
    ClassTrainerFrame = I .. "INV_Misc_Book_11",
    TradeFrame = I .. "INV_Misc_Coin_04",
    MacroFrame = I .. "INV_Gizmo_01",
    KeyBindingFrame = I .. "INV_Misc_Key_03",
    DressUpFrame = I .. "INV_Chest_Cloth_17",
    TaxiFrame = I .. "Ability_Mount_Wyvern_01",
    PetStableFrame = I .. "Ability_Hunter_BeastTaming",
    TabardFrame = I .. "INV_Shirt_GuildTabard_01",
    GuildRegistrarFrame = I .. "INV_Misc_Note_02",
    PetitionFrame = I .. "INV_Misc_Note_02",
    HelpFrame = I .. "INV_Misc_QuestionMark",
    ItemTextFrame = I .. "INV_Misc_Book_04",
    BattlefieldFrame = I .. "INV_BannerPVP_01",
    WorldStateScoreFrame = I .. "INV_BannerPVP_02",
    LFTFrame = I .. "Ability_Warrior_BattleShout",
    -- the rest pfUI skins (skins\blizzard)
    ArenaFrame = I .. "INV_BannerPVP_01",
    ArenaRegistrarFrame = I .. "INV_Misc_Note_02",
    AuctionDressUpFrame = I .. "INV_Chest_Cloth_17",
    GuildBankFrame = I .. "INV_Misc_Bag_10_Blue",
    GameMenuFrame = I .. "INV_Misc_Gear_01",
    OptionsFrame = I .. "INV_Misc_Gear_01",
    SoundOptionsFrame = I .. "INV_Misc_Drum_01",
    UIOptionsFrame = I .. "INV_Misc_Gear_01",
    InterfaceOptionsFrame = I .. "INV_Misc_Gear_01",
    TimeManagerFrame = I .. "INV_Misc_PocketWatch_02",
    RaidInfoFrame = I .. "INV_Misc_Head_Dragon_01",
    ItemSocketingFrame = I .. "INV_Misc_Gem_01",
    LFGParentFrame = I .. "Ability_Warrior_BattleShout",
    LFTNewGroupFrame = I .. "Ability_Warrior_BattleShout",
    GuildInfoFrame = I .. "INV_Shirt_GuildTabard_01",
    GuildMemberDetailFrame = I .. "INV_Shirt_GuildTabard_01",
    GuildControlPopupFrame = I .. "INV_Shirt_GuildTabard_01",
    GuildEventLogFrame = I .. "INV_Misc_Book_09",
    ReputationDetailFrame = I .. "INV_Misc_Note_06",
    MacroPopupFrame = I .. "INV_Gizmo_01",
    GMSurveyFrame = I .. "INV_Misc_QuestionMark",
    ColorPickerFrame = I .. "INV_Misc_Gem_Variety_01",
    ReadyCheckFrame = I .. "INV_Misc_Note_01",
  }

  OW.NORULE = { CharacterFrame = true, FriendsFrame = true, InspectFrame = true }

  function OW.On() return C.appearance.octowin ~= "0" end

  -- the options window's palette (modules\octo-widgets.lua W.C), with its values as the fallback
  local TONES = { bg = { .067, .071, .078 }, panel = { .094, .098, .11 }, line = { .23, .24, .27 } }
  function OW.Tones()
    local W = pfUI.octoui and pfUI.octoui.W
    local K = W and W.C
    if K and K.bg and K.panel and K.line then return K end
    return TONES
  end

  local function Accent()
    local r, g, b = 1, .82, 0
    if GetAccentColor then r, g, b = GetAccentColor() end
    return r, g, b
  end

  local function Emblem(spec)
    if type(spec) == "function" then return spec() end
    return spec
  end

  local function Flat(parent, layer)
    local t = parent:CreateTexture(nil, layer)
    t:SetTexture(FLAT)
    return t
  end

  -- one window's art, made once, painted again whenever it opens
  local function Build(frame)
    local bd = frame.backdrop
    local art = { all = {}, accent = {} }
    local _, border = GetBorderSize()
    border = border or 1
    local function Keep(t, accent)
      table.insert(art.all, t)
      if accent then table.insert(art.accent, t) end
      return t
    end

    -- the panel: solid, a soft shade from top to bottom
    art.bg = Keep(Flat(bd, "BACKGROUND"))
    art.bg:SetPoint("TOPLEFT", bd, "TOPLEFT", border, -border)
    art.bg:SetPoint("BOTTOMRIGHT", bd, "BOTTOMRIGHT", -border, border)

    -- talents: the tree's painting, faint, where the game would draw it
    if frame == (_G.PlayerTalentFrame or _G.TalentFrame) then
      art.tree = {}
      local base = frame:GetName() .. "Background"
      for _, part in ipairs({ "TopLeft", "TopRight", "BottomLeft", "BottomRight" }) do
        local src = _G[base .. part]
        if src then
          local t = bd:CreateTexture(nil, "BORDER")
          t:SetAllPoints(src)
          t:SetAlpha(.35)
          t.src = src
          table.insert(art.tree, t)
        end
      end
    end

    -- the header bar, its accent rule and a short shadow under it (tall windows only)
    local h = frame.GetHeight and frame:GetHeight() or 0
    if h == 0 or h >= OW.SMALL then
      art.head = Keep(Flat(bd, "BORDER"))
      art.head:SetPoint("TOPLEFT", bd, "TOPLEFT", border, -border)
      art.head:SetPoint("TOPRIGHT", bd, "TOPRIGHT", -border, -border)
      art.head:SetHeight(OW.HEAD)
      art.rule = Keep(Flat(bd, "ARTWORK"), true)
      art.rule:SetPoint("TOPLEFT", art.head, "BOTTOMLEFT", 0, 0)
      art.rule:SetPoint("TOPRIGHT", art.head, "BOTTOMRIGHT", 0, 0)
      art.rule:SetHeight(1)
      art.shade = Keep(Flat(bd, "BORDER"))
      art.shade:SetPoint("TOPLEFT", art.rule, "BOTTOMLEFT", 0, 0)
      art.shade:SetPoint("TOPRIGHT", art.rule, "BOTTOMRIGHT", 0, 0)
      art.shade:SetHeight(10)

      -- the emblem: the icon in a sharp 1 px accent frame on a black edge
      art.crest = CreateFrame("Frame", nil, frame)
      art.crest:SetFrameLevel(frame:GetFrameLevel() + 3)
      art.crest:SetWidth(22)
      art.crest:SetHeight(22)
      art.crest:SetPoint("LEFT", art.head, "LEFT", 6, 0)
      art.crest:EnableMouse(false)
      table.insert(art.all, art.crest)
      art.edge = Flat(art.crest, "BACKGROUND")
      art.edge:SetAllPoints(art.crest)
      table.insert(art.accent, art.edge)
      art.black = Flat(art.crest, "BORDER")
      art.black:SetPoint("TOPLEFT", art.crest, "TOPLEFT", 1, -1)
      art.black:SetPoint("BOTTOMRIGHT", art.crest, "BOTTOMRIGHT", -1, 1)
      art.black:SetVertexColor(0, 0, 0, 1)
      art.icon = art.crest:CreateTexture(nil, "ARTWORK")
      art.icon:SetPoint("TOPLEFT", art.crest, "TOPLEFT", 2, -2)
      art.icon:SetPoint("BOTTOMRIGHT", art.crest, "BOTTOMRIGHT", -2, 2)

      -- the header text (talent tree, spellbook tab)
      art.label = art.crest:CreateFontString(nil, "OVERLAY")
      art.label:SetFont(pfUI.font_default, (tonumber(C.global.font_size) or 12) + 2, "OUTLINE")
      art.label:SetPoint("LEFT", art.crest, "RIGHT", 8, 0)
      art.label:SetJustifyH("LEFT")
    end

    -- the accent outline round the window
    for _, s in ipairs({ { "TOPLEFT", "TOPRIGHT", true }, { "BOTTOMLEFT", "BOTTOMRIGHT", true },
                         { "TOPLEFT", "BOTTOMLEFT" }, { "TOPRIGHT", "BOTTOMRIGHT" } }) do
      local t = Keep(Flat(bd, "OVERLAY"))
      t:SetPoint(s[1], bd, s[1], 0, 0)
      t:SetPoint(s[2], bd, s[2], 0, 0)
      if s[3] then t:SetHeight(1) else t:SetWidth(1) end
      art.outline = art.outline or {}
      table.insert(art.outline, t)
    end

    -- (no corner brackets: user, 4 Dec 2026, "what are the white corners about" - in a white accent they read as
    -- stray marks; the outline and the header's accent rule carry the edge)

    bd.octowin = art
    return art
  end

  -- (4 Dec 2026, user: "Yes, redesign them") the spellbook laid out again while the look is on: the spell grid starts
  -- right under the header bar (no empty band), every spell is a card (the options window's raised tone, a 1 px grey
  -- edge, an accent strip on the left), Prev / page / Next sit on a footer bar, the window's "Spellbook" title moves
  -- to the header's right in grey (the header's left shows the open tab). Every moved part's own points are saved first
  -- and put back when the look is switched off.
  OW.SPELL = { top = 14, left = 14, colw = 160, gap = 14, cardw = 154, foot = 30 }
  local function SavePoints(r)
    if not r or r.octoHome or not r.GetNumPoints then return end
    local home = {}
    for n = 1, r:GetNumPoints() do
      local p1, rel, p2, x, y = r:GetPoint(n)
      if p1 then table.insert(home, { p1, rel, p2, x or 0, y or 0 }) end
    end
    r.octoHome = home
  end
  local function RestorePoints(r)
    if not r or not r.octoHome or not r.octoMoved then return end
    r:ClearAllPoints()
    for _, h in ipairs(r.octoHome) do r:SetPoint(h[1], h[2], h[3], h[4], h[5]) end
    r.octoMoved = nil
  end
  local function Move(r, p1, rel, p2, x, y)
    if not r then return end
    SavePoints(r)
    r:ClearAllPoints()
    r:SetPoint(p1, rel, p2, x, y)
    r.octoMoved = true
  end

  function OW.SpellLayout(on)
    local f, bd = _G.SpellBookFrame, _G.SpellBookFrame and _G.SpellBookFrame.backdrop
    local art = bd and bd.octowin
    if not art then return end
    local S = OW.SPELL
    local K = OW.Tones()
    -- the footer bar (made once)
    if not art.foot then
      art.foot = Flat(bd, "BORDER")
      art.foot:SetPoint("BOTTOMLEFT", bd, "BOTTOMLEFT", 1, 1)
      art.foot:SetPoint("BOTTOMRIGHT", bd, "BOTTOMRIGHT", -1, 1)
      art.foot:SetHeight(S.foot)
      art.footLine = Flat(bd, "ARTWORK")
      art.footLine:SetPoint("BOTTOMLEFT", art.foot, "TOPLEFT", 0, 0)
      art.footLine:SetPoint("BOTTOMRIGHT", art.foot, "TOPRIGHT", 0, 0)
      art.footLine:SetHeight(1)
    end
    local title, prev, nxt, page = _G.SpellBookTitleText, _G.SpellBookPrevPageButton, _G.SpellBookNextPageButton,
      _G.SpellBookPageText
    local buttons = {}
    for i = 1, 12 do buttons[i] = _G["SpellButton" .. i] end
    if not on then
      art.foot:Hide() art.footLine:Hide()
      for _, r in ipairs({ title, prev, nxt, page }) do RestorePoints(r) end
      for i = 1, 12 do RestorePoints(buttons[i]) end
      if title and title.SetTextColor then title:SetTextColor(1, .82, 0) end
      return
    end
    art.foot:SetVertexColor(K.panel[1], K.panel[2], K.panel[3], 1)
    art.footLine:SetVertexColor(K.line[1], K.line[2], K.line[3], 1)
    art.foot:Show() art.footLine:Show()

    -- the grid: odd buttons the left column, even ones beside them (the game's own pairing; its ids run down columns)
    local top = (art.head and (OW.HEAD + 1) or 0) + S.top
    for i = 1, 12 do
      local b = buttons[i]
      if b then
        if i == 1 then
          Move(b, "TOPLEFT", bd, "TOPLEFT", S.left + 6, -top - 6)
        elseif i - math.floor(i / 2) * 2 == 0 then
          Move(b, "TOPLEFT", buttons[i - 1], "TOPLEFT", S.colw, 0)
        else
          -- (6 Dec 2026) inside the spellbook's picture frame the rows spread to fill it down to the footer
          local SA = pfUI.spellart
          Move(b, "TOPLEFT", buttons[i - 2], "BOTTOMLEFT", 0, -((SA and SA.Gap and SA.Gap()) or S.gap))
        end
      end
    end
    -- the header's right: the window's title, small and grey; the footer: Prev, the page, Next
    if title then
      Move(title, "RIGHT", bd, "TOPRIGHT", -34, -(OW.HEAD / 2) - 1)
      if title.SetTextColor then title:SetTextColor(K.dim and K.dim[1] or .6, K.dim and K.dim[2] or .61, K.dim and K.dim[3] or .65) end
    end
    if page then Move(page, "CENTER", art.foot, "CENTER", 0, 0) end
    if prev then Move(prev, "LEFT", art.foot, "LEFT", 8, 0) end
    if nxt then Move(nxt, "RIGHT", art.foot, "RIGHT", -8, 0) end
  end

  -- spellbook: a card behind each spell and an accent bar on the open side tab
  local function SpellExtras(on, r, g, b)
    OW.SpellLayout(on)
    local K = OW.Tones()
    local S = OW.SPELL
    for i = 1, 12 do
      local btn = _G["SpellButton" .. i]
      if btn then
        if not btn.octorow then
          local row = btn:CreateTexture(nil, "BACKGROUND")
          row:SetTexture(FLAT)
          row:SetPoint("TOPLEFT", btn, "TOPLEFT", -6, 6)
          row:SetPoint("BOTTOMLEFT", btn, "BOTTOMLEFT", -6, -6)
          row:SetWidth(S.cardw)
          local line = btn:CreateTexture(nil, "BACKGROUND")
          line:SetTexture(FLAT)
          line:SetPoint("TOPLEFT", row, "TOPLEFT", 0, 0)
          line:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 0, 0)
          line:SetWidth(2)
          btn.octoedge = {}
          for _, s in ipairs({ { "TOPLEFT", "TOPRIGHT", true }, { "BOTTOMLEFT", "BOTTOMRIGHT", true },
                               { "TOPRIGHT", "BOTTOMRIGHT" } }) do
            local e = btn:CreateTexture(nil, "BACKGROUND")
            e:SetTexture(FLAT)
            e:SetPoint(s[1], row, s[1], 0, 0)
            e:SetPoint(s[2], row, s[2], 0, 0)
            if s[3] then e:SetHeight(1) else e:SetWidth(1) end
            table.insert(btn.octoedge, e)
          end
          btn.octorow, btn.octoline = row, line
        end
        local icon = _G["SpellButton" .. i .. "IconTexture"]
        local has = icon and icon:IsShown() and icon:GetTexture()
        if on and has then
          btn.octorow:SetVertexColor(K.panel[1] + .02, K.panel[2] + .02, K.panel[3] + .025, 1)
          btn.octoline:SetVertexColor(r, g, b, 1)
          btn.octorow:Show() btn.octoline:Show()
          for _, e in ipairs(btn.octoedge) do e:SetVertexColor(K.line[1], K.line[2], K.line[3], .8) e:Show() end
        else
          btn.octorow:Hide() btn.octoline:Hide()
          for _, e in ipairs(btn.octoedge) do e:Hide() end
        end
      end
    end
    for i = 1, 8 do
      local tab = _G["SpellBookSkillLineTab" .. i]
      if tab then
        if not tab.octobar then
          local bar = tab:CreateTexture(nil, "OVERLAY")
          bar:SetTexture(FLAT)
          bar:SetPoint("TOPLEFT", tab, "TOPLEFT", -3, 0)
          bar:SetPoint("BOTTOMLEFT", tab, "BOTTOMLEFT", -3, 0)
          bar:SetWidth(3)
          tab.octobar = bar
          local click = tab:GetScript("OnClick")
          tab:SetScript("OnClick", function(a1, a2, a3)
            if click then click(a1, a2, a3) end
            if OW.On() then OW.Paint(SpellBookFrame) end
          end)
        end
        tab.octobar:SetVertexColor(r, g, b, 1)
        if on and tab:IsShown() and tab.GetChecked and tab:GetChecked() then tab.octobar:Show() else tab.octobar:Hide() end
      end
    end
  end

  local function Show(art, on)
    for _, t in ipairs(art.all) do if on then t:Show() else t:Hide() end end
    for _, t in ipairs(art.tree or {}) do if on then t:Show() else t:Hide() end end
  end

  function OW.Paint(frame)
    local bd = frame and frame.backdrop
    local art = bd and bd.octowin
    if not art then return end
    local on = OW.On()
    Show(art, on)
    local r, g, b = Accent()
    if frame == _G.SpellBookFrame then SpellExtras(on, r, g, b) end
    -- the panel itself: solid with the look, pfUI's see-through one without it
    local br, bg, bb = .05, .05, .05
    if GetStringColor and C.appearance.border.background then
      local cr, cg, cb = GetStringColor(C.appearance.border.background)
      br, bg, bb = tonumber(cr) or br, tonumber(cg) or bg, tonumber(cb) or bb
    end
    bd:SetBackdropColor(br, bg, bb, on and 1 or .75)
    if not on then return end

    -- the options window's own tones (octo-widgets.lua W.C): the page well for the panel, the header tone for the bar,
    -- its border grey for the outline - so every game window reads as part of pfUI Octo
    local K = OW.Tones()
    art.bg:SetVertexColor(K.bg[1], K.bg[2], K.bg[3], 1)
    if art.head then
      art.head:SetVertexColor(1, 1, 1, 1)
      art.head:SetGradient("VERTICAL", K.panel[1], K.panel[2], K.panel[3],
        K.panel[1] + .03, K.panel[2] + .03, K.panel[3] + .035)
      art.shade:SetVertexColor(1, 1, 1, 1)
      art.shade:SetGradientAlpha("VERTICAL", 0, 0, 0, 0, 0, 0, 0, .5)
    end
    for _, t in ipairs(art.accent) do t:SetVertexColor(r, g, b, 1) end
    -- windows whose own text sits on the header's lower edge (character title + level line, the
    -- friends window's Raid tab header): no accent rule through it (Anasterian, 5 Dec 2026)
    if art.rule and OW.NORULE[frame:GetName() or ""] then art.rule:Hide() end
    for _, t in ipairs(art.outline or {}) do t:SetVertexColor(K.line[1], K.line[2], K.line[3], 1) end

    if art.icon then
      local icon, coords, label = Emblem(OW.WINDOWS[frame:GetName()])
      art.icon:SetTexture(icon or "Interface\\Icons\\INV_Misc_QuestionMark")
      if coords then art.icon:SetTexCoord(coords[1], coords[2], coords[3], coords[4])
      else art.icon:SetTexCoord(.08, .92, .08, .92) end
      art.label:SetText(label or "")
      art.label:SetTextColor(1, 1, 1)
    end

    for _, t in ipairs(art.tree or {}) do
      local tex = t.src and t.src:GetTexture()
      if tex then t:SetTexture(tex) t:Show() else t:Hide() end
    end
    -- the talent window's picture frame (talentframe-art.lua) has its own title: no header strip under it
    if pfUI.talentart and pfUI.talentart.Cover then pfUI.talentart.Cover(frame) end
    if pfUI.charart and pfUI.charart.Cover then pfUI.charart.Cover(frame) end
    if pfUI.profart and pfUI.profart.Cover then pfUI.profart.Cover(frame) end
    if pfUI.spellart and pfUI.spellart.Cover then pfUI.spellart.Cover(frame) end
    if pfUI.friendart and pfUI.friendart.Cover then pfUI.friendart.Cover(frame) end
  end

  function OW.Decorate(frame)
    if type(frame) ~= "table" or not frame.GetName or not frame.backdrop then return end
    local name = frame:GetName()
    if not name or OW.WINDOWS[name] == nil then return end
    if not frame.backdrop.octowin then
      Build(frame)
      -- painted again each time it opens (talent tree, spellbook tab and accent may have changed)
      local old = frame:GetScript("OnShow")
      frame:SetScript("OnShow", function(a1, a2, a3)
        if old then old(a1, a2, a3) end
        OW.Paint(frame)
      end)
    end
    OW.Paint(frame)
    return true
  end

  -- everything open or made so far, again (the options switch, an accent change)
  function OW.Refresh()
    for name in pairs(OW.WINDOWS) do
      local f = _G[name]
      if f and f.backdrop and f.backdrop.octowin then OW.Paint(f) end
    end
    -- the worn finish (charframe.lua) gives way to this look and comes back without it
    local CF = pfUI.charframe
    if CF then
      if CF.Paint then CF.Paint() end
      if CF.PaintFrame and CF.OTHERS then
        for _, e in ipairs(CF.OTHERS) do
          local f = _G[e[1]]
          if f and f.pfWorn then CF.PaintFrame(f) end
        end
      end
    end
  end

  -- windows come into being at different times (talents, trade skills, macros... load on demand, and pfUI skins them
  -- when they do): look once a second for skinned windows not dressed yet; nothing is done once all are
  local done = {}
  local watch = CreateFrame("Frame")
  local nextAt = 0
  pfUI.api.libclient.Every(watch, 1, function()
    local now = GetTime()
    if now < nextAt then return end
    nextAt = now + 1
    for name in pairs(OW.WINDOWS) do
      if not done[name] then
        local f = _G[name]
        if f and f.backdrop and OW.Decorate(f) then done[name] = true end
      end
    end
  end)

  -- the open tree / tab / page changes while the window stays open
  local function After(fname)
    local orig = _G[fname]
    if type(orig) ~= "function" then return end
    _G[fname] = function(a1, a2, a3, a4)
      local r1, r2 = orig(a1, a2, a3, a4)
      if OW.On() then
        local f = string.find(fname, "^Spell") and SpellBookFrame or (_G.PlayerTalentFrame or _G.TalentFrame)
        if f and f.backdrop and f.backdrop.octowin then OW.Paint(f) end
      end
      return r1, r2
    end
  end
  After("SpellBookFrame_Update")
  After("SpellButton_UpdateButton")
  local hooked
  local ev = CreateFrame("Frame")
  ev:RegisterEvent("ADDON_LOADED")
  ev:RegisterEvent("PLAYER_ENTERING_WORLD")
  ev:SetScript("OnEvent", function()
    if not hooked and _G.TalentFrame_Update then
      hooked = true
      After("TalentFrame_Update")
      After("PlayerTalentFrame_Update")
    end
  end)
end)
