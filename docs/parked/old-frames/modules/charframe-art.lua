pfUI:RegisterModule("charframe-art", "vanilla:tbc", function ()
  -- pfUI Octo :: the user's picture frame round the character window (6 Dec 2026; user, with "character frame2.png"
  -- after the talent window's frame worked: "Do the same now with character frame"). The same method as
  -- talentframe-art.lua (user: "do it like we did before make our UI frame fit inside it then we can simply make it
  -- bigger when we want"): fixed numbers only, nothing measured in game - the picture at one scale, the window's
  -- backdrop set to exactly its opening, "Character window size" (Art > Frames) scales the whole window.
  -- img\octo\charframe.tga (512 x 1024) is the user's 896 x 1200 picture cropped to 869 x 1064, name + level wiped off
  -- its plate and its four baked tabs cut off; img\octo\chartab.tga is its Skills tab, text wiped, for our own tabs.
  -- Both made by tools\MakeTalentFrameArt.ps1 -Kind character, which prints the numbers in CA.ART.
  --   title plate   your name (with your rank title) and the level line, the window's own hidden
  --   red X         the picture's own close button closes the window
  --   tabs          Character / Pet / Reputation / Skills / PvP in the picture's tab art under the frame
  --   frame         solid: drags the window, takes every click
  -- C.charframe.charart, "1" on every install (user: picture frames are on as standard); switch: Art > Frames.
  local CA = {}
  pfUI.charart = CA
  -- in the picture's own pixels (after the crop): size, the opening (l, t, r, b), the name / level lines' centre, the
  -- red X, where the tabs start
  CA.ART = { w = 869, h = 1064, l = 100, t = 186, r = 749, b = 1036, plateX = 425, nameY = 54, levelY = 88,
    xX = 804, xY = 63, xSize = 30, tabX = 60 }
  local A = CA.ART
  -- the character window's backdrop width (skins\blizzard\character.lua: 384 wide, 10 in on the left, 30 on the right);
  -- the opening is drawn this wide and the backdrop made exactly the opening's size
  CA.BW = 344
  -- the opening's top below the window's top and its height: the title dropdown's old place (under the name and level
  -- lines, now on the plate) to just under the Enchants row (measured on the user's 6 Dec screenshot)
  CA.TOP, CA.BH = 38, 400
  -- what sits at the top of the opening (the title dropdown, the guild line when there is no dropdown)
  CA.TOPLINE = { "PaperDollFrameTitlesDropdown", "TWTitles", "PlayerTitleDropDown", "CharacterGuildText" }
  local PATH = "Interface\\AddOns\\pfUI\\img\\octo\\"

  function CA.On() return C.charframe and C.charframe.charart == "1" end
  function CA.Shown() return CA.art and CA.art:IsShown() and CA.On() end
  local function Frame() return _G.CharacterFrame end

  local function SavePoint(r)
    if not r or r.caHome or not r.GetPoint then return end
    local p, rel, rp, x, y = r:GetPoint()
    if p then r.caHome = { p, rel, rp, x, y } end
  end
  local function RestorePoint(r)
    local h = r and r.caHome
    if not h then return end
    r:ClearAllPoints()
    r:SetPoint(h[1], h[2], h[3], h[4], h[5])
  end
  local function Vis(r, v) if r then if v then r:Show() else r:Hide() end end end

  -- made the first time the window opens with the picture on (pfUI's skin has made its backdrop by then)
  function CA.Build(f)
    local bd = f and f.backdrop
    if not bd or CA.art then return CA.art end
    local art = CreateFrame("Frame", nil, f)
    art:SetFrameLevel(f:GetFrameLevel() + 12)
    local tex = art:CreateTexture(nil, "ARTWORK")
    tex:SetTexture(PATH .. "charframe")
    tex:SetAllPoints(art)
    CA.art = art
    art.bd = bd
    -- (6 Dec 2026, user: "blend the black background in abit with the frame colour so its not a clash make it look
    -- like a ripple blend the blue to black") the frame's slate teal at the opening's edge fading into the black in
    -- soft ripple rings (img\octo\charglow.tga, tools\MakeTalentFrameArt.ps1 -Kind glow): a texture of the backdrop
    -- itself, so every slot, the model and the stats draw over it
    art.glow = bd:CreateTexture(nil, "BORDER")
    art.glow:SetTexture(PATH .. "charglow")
    art.glow:SetAllPoints(bd)

    -- name and level on the plate
    art.name = art:CreateFontString(nil, "OVERLAY")
    art.name:SetJustifyH("CENTER")
    art.level = art:CreateFontString(nil, "OVERLAY")
    art.level:SetJustifyH("CENTER")

    -- solid frame parts over the painted picture: they drag the window (pfUI's own drag scripts)
    local function Drag(script)
      local s = f:GetScript(script)
      if s then
        local old = _G.this
        _G.this = f
        s()
        _G.this = old
      elseif script == "OnDragStart" then f:StartMoving() else f:StopMovingOrSizing() end
    end
    art.parts = {}
    local function Part(x1, y1, x2, y2)
      local p = CreateFrame("Frame", nil, art)
      p:SetFrameLevel(art:GetFrameLevel() - 1)
      p.box = { x1, y1, x2, y2 }
      p:EnableMouse(true)
      p:RegisterForDrag("LeftButton")
      p:SetScript("OnDragStart", function() Drag("OnDragStart") end)
      p:SetScript("OnDragStop", function() Drag("OnDragStop") end)
      p:SetScript("OnHide", function() f:StopMovingOrSizing() end)
      table.insert(art.parts, p)
      return p
    end
    Part(10, 40, 860, A.t)             -- top bar, plate and corners
    Part(150, 0, 700, 40)              -- the plate's raised top
    Part(10, A.t, A.l, A.b)            -- left side
    Part(A.r, A.t, 869, A.b)           -- right side (with its tentacles)
    Part(10, A.b, 860, A.h)            -- bottom bar

    -- the picture's red X closes the window; the skinned close button stays hidden while the picture is on
    local x = CreateFrame("Button", nil, art)
    x:SetFrameLevel(art:GetFrameLevel() + 2)
    local hi = x:CreateTexture(nil, "HIGHLIGHT")
    hi:SetTexture("Interface\\Buttons\\WHITE8X8")
    hi:SetVertexColor(1, .35, .25, .25)
    hi:SetAllPoints(x)
    x:SetScript("OnClick", function() HideUIPanel(f) end)
    x:SetScript("OnEnter", function()
      GameTooltip:SetOwner(this, "ANCHOR_RIGHT")
      GameTooltip:SetText(CLOSE or "Close", 1, 1, 1)
      GameTooltip:Show()
    end)
    x:SetScript("OnLeave", function() GameTooltip:Hide() end)
    art.close = x

    -- the window's tabs in the picture's tab art (on each tab's backdrop, under its text)
    art.tabs = {}
    for i = 1, 5 do
      local tab = _G["CharacterFrameTab" .. i]
      if tab and tab.backdrop then
        local t = tab.backdrop:CreateTexture(nil, "ARTWORK")
        t:SetTexture(PATH .. "chartab")
        t:SetAllPoints(tab.backdrop)
        art.tabs[i] = t
        SavePoint(tab)
        tab.caHeight = tab:GetHeight()
        if HookScript then
          HookScript(tab, "OnShow", function() if CA.Shown() then CA.SizeTab(this) end end)
        end
      end
    end
    SavePoint(_G.CharacterFrameCloseButton)

    -- the name and level lines follow the window's own (they are set on open, level up and title change)
    for _, key in ipairs({ "CharacterNameText", "CharacterLevelText" }) do
      local fs = _G[key]
      if fs and not fs.caHooked then
        fs.caHooked = true
        local orig = fs.SetText
        fs.SetText = function(self, text, a, b, c)
          orig(self, text, a, b, c)
          if CA.art then CA.Texts() end
        end
      end
    end

    -- the picked tab's colours when the tab changes
    local lastTab, lastPvP, lastPage
    art:SetScript("OnUpdate", function()
      local sel = f.selectedTab
      if sel ~= lastTab then
        lastTab = sel
        CA.PaintTabs()
      end
      -- the PvP tab's pages (shown, or honor.lua's page made, since the last look): fitted again
      local hf, af = _G.HonorFrame, _G.ArenaFrame
      local pvp = (hf and hf:IsVisible() and 1 or 0) + (af and af:IsVisible() and 2 or 0)
      local page = _G.pfHonorPage
      if pvp ~= lastPvP or page ~= lastPage then
        lastPvP, lastPage = pvp, page
        CA.PvP(true)
      end
    end)
    return art
  end

  -- the picture at its fixed size, the window's backdrop made exactly its opening
  function CA.Layout()
    local art = CA.art
    local bd = art and art.bd
    if not bd then return false end
    -- (6 Dec 2026, user on the first fit: "Yes i want it stretching to fit") the window's parts run from the title
    -- dropdown (CA.TOP below the window's top) to the Enchants row: the opening is exactly that tall (CA.BH), the
    -- picture squashed to it (about 12 % shorter than drawn), so no black bands above or below
    local sx = CA.BW / (A.r - A.l)
    local sy = CA.BH / (A.b - A.t)
    CA.sx, CA.sy = sx, sy
    local f = Frame()
    bd:ClearAllPoints()
    bd:SetPoint("TOPLEFT", f, "TOPLEFT", 10, -CA.TOP)
    bd:SetWidth(CA.BW)
    bd:SetHeight(CA.BH)
    art:ClearAllPoints()
    art:SetWidth(A.w * sx)
    art:SetHeight(A.h * sy)
    art:SetPoint("TOPLEFT", bd, "TOPLEFT", -A.l * sx, A.t * sy)
    art.name:SetFont(pfUI.font_default, 15, "OUTLINE")
    art.name:ClearAllPoints()
    art.name:SetPoint("CENTER", art, "TOPLEFT", A.plateX * sx, -A.nameY * sy)
    art.level:SetFont(pfUI.font_default, 12, "OUTLINE")
    art.level:ClearAllPoints()
    art.level:SetPoint("CENTER", art, "TOPLEFT", A.plateX * sx, -A.levelY * sy)
    for _, p in ipairs(art.parts) do
      local b = p.box
      p:ClearAllPoints()
      p:SetPoint("TOPLEFT", art, "TOPLEFT", b[1] * sx, -b[2] * sy)
      p:SetWidth((b[3] - b[1]) * sx)
      p:SetHeight((b[4] - b[2]) * sy)
    end
    art.close:ClearAllPoints()
    art.close:SetWidth(A.xSize * sx)
    art.close:SetHeight(A.xSize * sy)
    art.close:SetPoint("CENTER", art, "TOPLEFT", A.xX * sx, -A.xY * sy)
    -- the title dropdown (TWTitles / PlayerTitleDropDown) at the top of the opening: it hung off the hidden name
    -- lines (user: "our title dropdown isn't attached"); the resistances hang under it as before
    -- (6 Dec 2026, user: "the title dropdown is still floating on its own") on this client it is
    -- PaperDollFrameTitlesDropdown (patch-4 PaperDollFrame.xml: TOP under CharacterLevelText, scale 0.9), and the guild
    -- line takes its place with fewer than 2 titles: both under the hidden level line, so both go to the opening's top
    -- (a scaled frame's offsets count in its own scale)
    for _, key in ipairs(CA.TOPLINE) do
      local r = _G[key]
      if r then
        SavePoint(r)
        local k = r.GetScale and r:GetScale() or 1
        if not k or k <= 0 then k = 1 end
        r:ClearAllPoints()
        r:SetPoint("TOP", bd, "TOP", 0, -4 / k)
      end
    end
    return true
  end

  -- the plate's two lines, from the window's own (hidden) ones
  function CA.Texts()
    local art = CA.art
    if not art then return end
    local n, l = _G.CharacterNameText, _G.CharacterLevelText
    art.name:SetText(n and n:GetText() or (UnitName("player")) or "")
    art.name:SetTextColor(.88, .72, .44)
    art.level:SetText(l and l:GetText() or "")
    art.level:SetTextColor(.91, .87, .71)
  end

  function CA.SizeTab(tab)
    local w = (tab.GetTextWidth and tab:GetTextWidth() or 50) + 36
    if w < 78 then w = 78 end
    tab:SetWidth(w)
    tab:SetHeight(28)
  end

  function CA.PaintTabs()
    local f, art = Frame(), CA.art
    if not f or not art then return end
    local on = CA.On()
    local sel = f.selectedTab or (PanelTemplates_GetSelectedTab and PanelTemplates_GetSelectedTab(f)) or 1
    for i = 1, 5 do
      local tab = _G["CharacterFrameTab" .. i]
      local t = art.tabs[i]
      if tab and t then
        Vis(t, on)
        local fs = tab.GetFontString and tab:GetFontString()
        if on then
          CA.SizeTab(tab)
          local v = i == sel and 1 or .72
          t:SetVertexColor(v, v, v, 1)
          if fs then
            if i == sel then fs:SetTextColor(.95, .95, .95) else fs:SetTextColor(.85, .7, .42) end
          end
        else
          if tab.caHeight then tab:SetHeight(tab.caHeight) end
          if tab.GetTextWidth then tab:SetWidth(tab:GetTextWidth() + 20) end
          if fs then fs:SetTextColor(1, .82, 0) end
        end
      end
    end
  end

  -- octo-windows.lua's header strip and crest, its outline, and charframe.lua's rank badge (by the hidden name)
  -- would show under / beside the plate: hidden while the picture is on (octo-windows.lua's Paint calls this)
  function CA.Cover(f)
    if f ~= Frame() or not CA.art or not CA.On() then return end
    local ow = f.backdrop and f.backdrop.octowin
    if ow then
      Vis(ow.head, false) Vis(ow.rule, false) Vis(ow.shade, false) Vis(ow.crest, false)
      for _, t in ipairs(ow.outline or {}) do t:Hide() end
    end
    local worn = pfUI.charframe and pfUI.charframe.worn
    if worn and worn.badge then worn.badge:Hide() end
  end

  -- on every open
  function CA.Paint()
    local f = Frame()
    if not f then return end
    local on = CA.On()
    if on then CA.Build(f) end
    local art = CA.art
    if not art then return end
    if on then
      CA.Layout()
      f:SetScale(tonumber(C.charframe.charscale) or 1)
    elseif CA.scaled then
      -- pfUI's own backdrop again, the window at its normal size
      local bd = f.backdrop
      bd:ClearAllPoints()
      bd:SetPoint("TOPLEFT", f, "TOPLEFT", 10, -10)
      bd:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -30, 72)
      f:SetScale(1)
      for _, key in ipairs(CA.TOPLINE) do RestorePoint(_G[key]) end
    end
    CA.scaled = on
    Vis(art, on)
    Vis(art.glow, on)
    Vis(_G.CharacterNameText, not on)
    Vis(_G.CharacterLevelText, not on)
    Vis(_G.CharacterFrameCloseButton, not on)
    CA.Cover(f)
    CA.PaintTabs()
    -- the first tab under the frame's bottom bar, where the picture had its tabs (the others follow it)
    local tab1 = _G.CharacterFrameTab1
    if tab1 then
      if on then
        tab1:ClearAllPoints()
        tab1:SetPoint("TOPLEFT", f.backdrop, "BOTTOMLEFT", (A.tabX - A.l) * CA.sx, -(A.h - A.b) * CA.sy + 3)
      else
        RestorePoint(tab1)
      end
    end
    if on then CA.Texts() end
    CA.Sides()
    CA.PvP(on)
  end

  -- the panels beside the window (EvenBetterCharacterStats' Enchants list, the Gear sets list) sat on the backdrop's
  -- edge, under the frame's sides now (user: "our gear selector ... is buried now"): beside the frame instead.
  -- CA.Edge(side) gives the frame and the x offset to put them against (gear-sheet.lua asks too).
  -- (frame, its point to anchor to, x, y): just outside the frame's left / right edge, level with the opening's top
  function CA.Edge(side)
    if not CA.Shown() then return nil end
    if side == "left" then return CA.art, "TOPLEFT", 2, -(A.t * CA.sy) end
    return CA.art, "TOPRIGHT", -2, -(A.t * CA.sy)
  end
  -- (6 Dec 2026, user: "could we make the honor and arena tabs fit better please") the PvP tab's two pages in the
  -- opening. From the client's own files (patch-4 HonorFrame.xml, Turtle_ArenaUI\Turtle_ArenaFrame.xml): both pages
  -- fill the window; their Honor / Arena sub-tabs sit at 72, -42 / 71, -40; the Arena page draws the old window's
  -- four background pictures (the round portrait hole top left) and a battleground bar as nameless textures, its
  -- points line (316 x 32) at 24, -74 and three 300 x 94 team boxes from 30, -128, 4 apart; the team roster opens at
  -- the window's right edge. Now: sub-tabs at the opening's top left, honor.lua's page filling the rest, the Arena
  -- page's old pictures hidden, its points under the sub-tabs, the teams centred 8 apart, the roster beside the frame.
  -- Off: all back where the game had them.
  CA.PVP = { tabX = 10, tabY = 6, top = 34, pad = 6, teamTop = 76, teamGap = 8 }
  function CA.PvP(on)
    local f = Frame()
    local bd = f and f.backdrop
    if not bd then return end
    on = on and CA.Shown()
    local P = CA.PVP
    local function Place(r, point, rel, relPoint, x, y)
      if not r then return end
      SavePoint(r)
      r:ClearAllPoints()
      if on then r:SetPoint(point, rel, relPoint, x, y) else RestorePoint(r) end
    end
    Place(_G.HonorFrameTab1, "TOPLEFT", bd, "TOPLEFT", P.tabX, -P.tabY)
    Place(_G.ArenaFrameTab1, "TOPLEFT", bd, "TOPLEFT", P.tabX, -P.tabY)
    -- honor.lua's page (made the first time the Honor page opens): two points, so its own home is both of them
    local page = _G.pfHonorPage
    if page then
      page:ClearAllPoints()
      if on then
        page:SetPoint("TOPLEFT", bd, "TOPLEFT", P.pad, -P.top)
        page:SetPoint("BOTTOMRIGHT", bd, "BOTTOMRIGHT", -P.pad, P.pad)
      else
        page:SetPoint("TOPLEFT", page:GetParent(), "TOPLEFT", 18, -66)
        page:SetPoint("BOTTOMRIGHT", page:GetParent(), "BOTTOMRIGHT", -38, 80)
      end
    end
    local af = _G.ArenaFrame
    if af then
      -- its nameless textures: the old window's background and the battleground bar
      for _, r in ipairs({ af:GetRegions() }) do
        if r.GetObjectType and r:GetObjectType() == "Texture" and not r:GetName() then
          if on then r:Hide() else r:Show() end
        end
      end
      Place(_G.ArenaFramePoints, "TOPLEFT", bd, "TOPLEFT", (CA.BW - 316) / 2, -P.top)
      Place(_G.ArenaFrameTeam1, "TOPLEFT", bd, "TOPLEFT", (CA.BW - 300) / 2, -P.teamTop)
      Place(_G.ArenaFrameTeam2, "TOPLEFT", _G.ArenaFrameTeam1, "BOTTOMLEFT", 0, -P.teamGap)
      Place(_G.ArenaFrameTeam3, "TOPLEFT", _G.ArenaFrameTeam2, "BOTTOMLEFT", 0, -P.teamGap)
      local det = _G.ArenaFrameDetailsFrame
      if det then
        local edge, ep, ex, ey = CA.Edge("right")
        if edge then Place(det, "TOPLEFT", edge, ep, ex, ey) else Place(det) end
      end
    end
  end

  function CA.Sides()
    local ench = _G.BCSEnchantFrame
    local f = Frame()
    if ench and f and CA.art then
      ench:ClearAllPoints()
      if CA.Shown() then
        ench:SetPoint("TOPLEFT", CA.art, "TOPRIGHT", -2, -(A.t * CA.sy))
      else
        ench:SetPoint("TOPLEFT", f.backdrop or f, "TOPRIGHT", 3, 0)
      end
    end
    if pfUI.gear and pfUI.gear.UpdateSheet then pcall(pfUI.gear.UpdateSheet) end
  end

  local f = Frame()
  if f and HookScript then HookScript(f, "OnShow", function() CA.Paint() end) end
end)
