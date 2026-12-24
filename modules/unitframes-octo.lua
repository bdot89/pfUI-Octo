if UpsiUI_Skip then return end pfUI:RegisterModule("unitframes-octo", "vanilla:tbc", function ()
  -- pfUI Octo unit frame extras (user, 22 Oct 2026: "look at this TPerl and
  -- use what it has in our addon, anything we miss must have the options and
  -- artwork"). TPerl is GPL-3 and pfUI is MIT: nothing of TPerl's code or art
  -- is used, only its list of features, rebuilt here on pfUI's own frames:
  --   border skins and a gradient behind the bars
  --   fading bars (the health just lost fades away)
  --   combat flash (red on a hit, green on a heal)
  --   debuff highlight (border / background in the debuff's colour, only
  --     what you can cure) and a highlight on the frame of your target
  --   class icon, class picture as portrait, elite / rare badge
  --   status: AFK, offline, dead / ghost / feigning
  --   player buffs flash in their last 30 seconds; pet happiness only when
  --     unhappy, flashing
  --   target sounds; more bar textures in every texture menu
  -- Settings: C.unitframes[unit].o_* and C.unitframes.o_targetsound.
  -- Options: Unit Frames > Frames (unitframes-options.lua).
  if not pfUI.uf then return end
  local UO = {}
  pfUI.ufExtras = UO

  local WHITE = "Interface\\Buttons\\WHITE8X8"
  local ART = pfUI_DIR .. "img\\bars\\"
  UO.ART = ART

  local function Col(s, fallback)
    local r, g, b, a = GetStringColor(s or fallback or "1,1,1,1")
    return tonumber(r) or 1, tonumber(g) or 1, tonumber(b) or 1, tonumber(a) or 1
  end

  local function Unit(f)
    if not f or not f.label or f.label == "" then return end
    return f.label .. (f.id or "")
  end

  -- a frame over another with four edge lines and a fill
  local function Layer(parent, level, out)
    local l = CreateFrame("Frame", nil, parent)
    out = out or 0
    l:SetPoint("TOPLEFT", parent, "TOPLEFT", -out, out)
    l:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", out, -out)
    l:SetFrameLevel((parent:GetFrameLevel() or 1) + (level or 1))
    l.fill = l:CreateTexture(nil, "OVERLAY")
    l.fill:SetAllPoints(l)
    l.fill:SetTexture(WHITE)
    l.fill:Hide()
    l.edges = {}
    for i = 1, 4 do
      l.edges[i] = l:CreateTexture(nil, "OVERLAY")
      l.edges[i]:SetTexture(WHITE)
    end
    return l
  end
  local function Edges(l, px, r, g, b, a)
    local e = l.edges
    e[1]:ClearAllPoints() e[1]:SetPoint("TOPLEFT", l, "TOPLEFT") e[1]:SetPoint("TOPRIGHT", l, "TOPRIGHT") e[1]:SetHeight(px)
    e[2]:ClearAllPoints() e[2]:SetPoint("BOTTOMLEFT", l, "BOTTOMLEFT") e[2]:SetPoint("BOTTOMRIGHT", l, "BOTTOMRIGHT") e[2]:SetHeight(px)
    e[3]:ClearAllPoints() e[3]:SetPoint("TOPLEFT", l, "TOPLEFT") e[3]:SetPoint("BOTTOMLEFT", l, "BOTTOMLEFT") e[3]:SetWidth(px)
    e[4]:ClearAllPoints() e[4]:SetPoint("TOPRIGHT", l, "TOPRIGHT") e[4]:SetPoint("BOTTOMRIGHT", l, "BOTTOMRIGHT") e[4]:SetWidth(px)
    for i = 1, 4 do e[i]:SetVertexColor(r, g, b, a or 1) e[i]:Show() end
  end
  UO.Layer, UO.Edges = Layer, Edges

  -- ---------------------------------------------------------------- lists

  UO.SKINS = {
    { key = "pfui", label = "UpsiUI's" },
    { key = "thin", label = "Thin black", edge = WHITE, size = 1, off = 1, color = { 0, 0, 0, 1 } },
    { key = "shadow", label = "Soft shadow", edge = "img:glow2", size = 6, off = 4, color = { 0, 0, 0, .9 } },
    { key = "thick", label = "Thick black", edge = WHITE, size = 2, off = 2, color = { 0, 0, 0, 1 } },
    { key = "gold", label = "Gold line", edge = WHITE, size = 1, off = 1, color = { .85, .68, .3, 1 } },
    { key = "silver", label = "Silver line", edge = WHITE, size = 1, off = 1, color = { .75, .78, .82, 1 } },
    { key = "accent", label = "Accent line", edge = WHITE, size = 1, off = 1, color = { 1, 1, 1, 1 }, accent = true },
    { key = "neon", label = "Neon glow (accent)", edge = "img:glow", size = 6, off = 5, color = { 1, 1, 1, .8 }, accent = true },
    { key = "class", label = "Class colour line", edge = WHITE, size = 1, off = 1, color = { 1, 1, 1, 1 }, class = true },
  }
  local SKINBY = {}
  for _, s in ipairs(UO.SKINS) do SKINBY[s.key] = s end

  UO.GRADIENTS = {
    { key = "none", label = "None" },
    { key = "VERTICAL", label = "Top to bottom" },
    { key = "HORIZONTAL", label = "Left to right" },
  }
  UO.HIGHLIGHTS = {
    { key = "none", label = "Off" },
    { key = "border", label = "Border" },
    { key = "background", label = "Background" },
    { key = "both", label = "Border and background" },
  }
  UO.CLASSICON = {
    { key = "none", label = "Off" },
    { key = "TOPLEFT", label = "Top left" },
    { key = "TOPRIGHT", label = "Top right" },
    { key = "LEFT", label = "Left" },
    { key = "RIGHT", label = "Right" },
  }
  UO.ELITE = {
    { key = "none", label = "Off" },
    { key = "graphic", label = "Crest", tex = "uf-elite" },
    { key = "text", label = "Word (Elite, Rare, Boss)" },
    -- (19 Nov 2026, user: "add these to our addon all the icons all the logos where they should be") Shagu's
    -- pfUI-eliteoverlay: dragons wrapped round the frame's side (art by GaMu-ChAn); "Badge at" picks the side
    { key = "dragon", label = "Dragons (Elite Overlay)" },
  }
  UO.DRAGON = pfUI_DIR .. "img\\eliteoverlay\\"
  UO.CORNERS = {
    { key = "TOPRIGHT", label = "Top right" },
    { key = "TOPLEFT", label = "Top left" },
  }
  -- what each class can cure
  UO.CURES = {
    PRIEST = { Magic = true, Disease = true }, PALADIN = { Magic = true, Poison = true, Disease = true },
    DRUID = { Curse = true, Poison = true }, SHAMAN = { Poison = true, Disease = true }, MAGE = { Curse = true },
  }
  local _, myclass = UnitClass("player")

  -- more bar textures for every texture menu (pfUI's list of them)
  UO.BARS = {
    { "img:plates\\bar-flat", "Octo Flat" }, { "img:plates\\bar-soft", "Octo Soft" }, { "img:plates\\bar-gloss", "Octo Gloss" },
    { "img:plates\\bar-glass", "Octo Glass" }, { "img:plates\\bar-split", "Octo Split" },
    { "img:bars\\bar-smooth", "Octo Smooth" }, { "img:bars\\bar-bevel", "Octo Bevel" }, { "img:bars\\bar-steel", "Octo Steel" },
    { "img:bars\\bar-cloud", "Octo Cloud" }, { "img:bars\\bar-diagonal", "Octo Diagonal" }, { "img:bars\\bar-pill", "Octo Pill" },
    { "img:bars\\bar-minimal", "Octo Minimal" },
  }
  local list = pfUI.gui and pfUI.gui.dropdowns and pfUI.gui.dropdowns.uf_bartexture
  if type(list) == "table" then
    local have = {}
    for _, e in ipairs(list) do have[e] = true end
    for _, b in ipairs(UO.BARS) do
      local path = string.gsub(b[1], "^img:", pfUI_DIR .. "img\\")
      local e = path .. ":" .. b[2]
      if not have[e] then table.insert(list, e) end
    end
  end

  -- ---------------------------------------------------------------- build

  function UO.MakeDragon(f)
    if f.octoDragon then return end
    f.octoDragon = CreateFrame("Frame", nil, f)
    f.octoDragon:SetAllPoints(f)
    f.octoDragon:SetFrameLevel((f:GetFrameLevel() or 0) + 8)
    f.octoDragonTop = f.octoDragon:CreateTexture(nil, "OVERLAY")
    f.octoDragonBottom = f.octoDragon:CreateTexture(nil, "OVERLAY")
    f.octoDragonSide = f.octoDragon:CreateTexture(nil, "OVERLAY")
    f.octoDragon:Hide()
  end
  function UO.MakeBorder(f)
    if f.octoBorder then return end
    f.octoBorder = CreateFrame("Frame", nil, f)
    f.octoBorder:SetAllPoints(f)
    f.octoBorder:SetFrameLevel((f:GetFrameLevel() or 0) + 7)
    f.octoBorderPart = {}
    for i = 1, 5 do f.octoBorderPart[i] = f.octoBorder:CreateTexture(nil, "ARTWORK") end
    f.octoBorder:Hide()
  end

  -- after pfUI's UpdateConfig: make and place the extras
  function UO.Configure(f)
    local c = f and f.config
    if not c or not f.hp then return end

    -- border skin round the whole frame
    local sk = SKINBY[c.o_skin or "pfui"]
    f.octoSkin = f.octoSkin or CreateFrame("Frame", nil, f)
    if sk and sk.edge then
      local s = f.octoSkin
      s:ClearAllPoints()
      s:SetPoint("TOPLEFT", f, "TOPLEFT", -sk.off - 1, sk.off + 1)
      s:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", sk.off + 1, -sk.off - 1)
      s:SetBackdrop({ edgeFile = pfUI.media[sk.edge] or sk.edge, edgeSize = sk.size, insets = { left = 0, right = 0, top = 0, bottom = 0 } })
      local r, g, b, a = sk.color[1], sk.color[2], sk.color[3], sk.color[4]
      if sk.accent and GetAccentColor then r, g, b = GetAccentColor() end
      if sk.class then
        local cc = RAID_CLASS_COLORS[myclass or ""]
        if cc then r, g, b = cc.r, cc.g, cc.b end
      end
      s:SetBackdropBorderColor(r, g, b, a)
      s:Show()
    else
      f.octoSkin:Hide()
    end

    -- gradient behind both bars' fill
    for _, bar in ipairs({ f.hp.bar, f.power and f.power.bar }) do
      if bar then
        if c.o_grad and c.o_grad ~= "none" then
          bar.octoGrad = bar.octoGrad or bar:CreateTexture(nil, "BORDER")
          bar.octoGrad:SetAllPoints(bar)
          bar.octoGrad:SetTexture(WHITE)
          local r1, g1, b1, a1 = Col(c.o_gradstart, ".1,.1,.1,.8")
          local r2, g2, b2, a2 = Col(c.o_gradend, ".3,.3,.3,.8")
          bar.octoGrad:SetGradientAlpha(c.o_grad, r1, g1, b1, a1, r2, g2, b2, a2)
          bar.octoGrad:Show()
        elseif bar.octoGrad then
          bar.octoGrad:Hide()
        end
      end
    end

    -- fading bar: the health just lost, behind the fill
    if c.o_fade == "1" then
      f.octoGhost = f.octoGhost or f.hp.bar:CreateTexture(nil, "BORDER")
      f.octoGhost:SetTexture(pfUI.media[c.bartexture] or WHITE)
      local r, g, b, a = Col(c.o_fadecolor, "1,.9,.6,.7")
      f.octoGhost:SetVertexColor(r, g, b, a)
      f.octoGhost:ClearAllPoints()
      if c.verticalbar == "1" then
        f.octoGhost:SetPoint("BOTTOMLEFT", f.hp.bar, "BOTTOMLEFT")
        f.octoGhost:SetPoint("BOTTOMRIGHT", f.hp.bar, "BOTTOMRIGHT")
      else
        f.octoGhost:SetPoint("TOPLEFT", f.hp.bar, "TOPLEFT")
        f.octoGhost:SetPoint("BOTTOMLEFT", f.hp.bar, "BOTTOMLEFT")
      end
      f.octoGhost:Hide()
      f.octoGhostFrac = nil
    elseif f.octoGhost then
      f.octoGhost:Hide()
    end

    -- combat flash, target highlight and debuff highlight: edges round the frame
    f.octoFlash = f.octoFlash or Layer(f, 18, 1)
    f.octoFlash:Hide()
    f.octoSel = f.octoSel or Layer(f, 17, 2)
    f.octoSel:Hide()
    f.octoHover = f.octoHover or Layer(f, 19, 1)
    f.octoHover:Hide()
    f.octoDebuff = f.octoDebuff or Layer(f, 17, 1)
    f.octoDebuff:Hide()
    f.octoDebuffBg = f.octoDebuffBg or f.hp.bar:CreateTexture(nil, "OVERLAY")
    f.octoDebuffBg:SetAllPoints(f.hp.bar)
    f.octoDebuffBg:SetTexture(WHITE)
    f.octoDebuffBg:Hide()

    -- class icon, elite badge and status marks sit with pfUI's texts
    local top = f.texts or f
    f.octoClass = f.octoClass or top:CreateTexture(nil, "OVERLAY")
    local size = tonumber(c.o_classsize) or 14
    f.octoClass:SetWidth(size)
    f.octoClass:SetHeight(size)
    f.octoClass:ClearAllPoints()
    local pos = c.o_classicon or "none"
    if pos == "TOPLEFT" then f.octoClass:SetPoint("CENTER", f, "TOPLEFT", 2, -2)
    elseif pos == "TOPRIGHT" then f.octoClass:SetPoint("CENTER", f, "TOPRIGHT", -2, -2)
    elseif pos == "LEFT" then f.octoClass:SetPoint("RIGHT", f, "LEFT", -3, 0)
    elseif pos == "RIGHT" then f.octoClass:SetPoint("LEFT", f, "RIGHT", 3, 0) end
    f.octoClass:Hide()

    f.octoElite = f.octoElite or top:CreateTexture(nil, "OVERLAY")
    f.octoElite:SetTexture(ART .. "uf-elite")
    f.octoElite:SetWidth(36)
    f.octoElite:SetHeight(18)
    f.octoElite:ClearAllPoints()
    local corner = c.o_elitepos or "TOPRIGHT"
    f.octoElite:SetPoint("CENTER", f, corner, corner == "TOPLEFT" and 6 or -6, 2)
    f.octoElite:Hide()
    f.octoEliteText = f.octoEliteText or top:CreateFontString(nil, "OVERLAY")
    f.octoEliteText:SetFont(pfUI.font_unit or STANDARD_TEXT_FONT, 10, "OUTLINE")
    f.octoEliteText:ClearAllPoints()
    f.octoEliteText:SetPoint(corner == "TOPLEFT" and "BOTTOMLEFT" or "BOTTOMRIGHT", f, corner, 0, 2)
    f.octoEliteText:Hide()

    -- Elite Overlay dragons: a top and a bottom piece on the frame's side, above the bars
    -- (24 Dec 2026: ten pieces on every raid frame that hardly anybody shows) made when first picked: UO.MakeDragon
    if f.octoDragon then
      f.octoDragon:SetFrameLevel((f:GetFrameLevel() or 0) + 8)
      f.octoDragon:Hide()
    end

    -- (6 Dec 2026) painted frame border round the whole frame, 5 slices (UO.Border)
    if f.octoBorder then
      f.octoBorder:SetFrameLevel((f:GetFrameLevel() or 0) + 7)
      f.octoBorder:Hide()
    end

    f.octoStatus = f.octoStatus or top:CreateTexture(nil, "OVERLAY")
    f.octoStatus:SetWidth(18)
    f.octoStatus:SetHeight(18)
    f.octoStatus:ClearAllPoints()
    f.octoStatus:SetPoint("CENTER", f.hp, "CENTER", 0, 0)
    f.octoStatus:Hide()
    f.octoStatusText = f.octoStatusText or top:CreateFontString(nil, "OVERLAY")
    f.octoStatusText:SetFont(pfUI.font_unit or STANDARD_TEXT_FONT, 12, "OUTLINE")
    f.octoStatusText:ClearAllPoints()
    f.octoStatusText:SetPoint("CENTER", f.hp, "CENTER", 0, 0)
    f.octoStatusText:Hide()

    UO.Update(f)
  end

  -- ---------------------------------------------------------------- update

  -- the debuff to show: the first one you can cure, else (when allowed) any
  local function DebuffType(unit, curable)
    local cures = UO.CURES[myclass or ""] or {}
    local any
    for i = 1, 16 do
      local tex, _, kind = UnitDebuff(unit, i)
      if not tex then break end
      if kind and kind ~= "" then
        if cures[kind] then return kind end
        any = any or kind
      end
    end
    if not curable then return any end
  end
  UO.DebuffType = DebuffType

  local function ShowDebuff(f, kind, mode)
    local col = kind and DebuffTypeColor and DebuffTypeColor[kind]
    if not col or mode == "none" then
      f.octoDebuff:Hide()
      f.octoDebuffBg:Hide()
      return
    end
    if mode == "border" or mode == "both" then
      Edges(f.octoDebuff, 2, col.r, col.g, col.b, 1)
      f.octoDebuff:Show()
    else
      f.octoDebuff:Hide()
    end
    if mode == "background" or mode == "both" then
      f.octoDebuffBg:SetVertexColor(col.r, col.g, col.b, .3)
      f.octoDebuffBg:Show()
    else
      f.octoDebuffBg:Hide()
    end
  end
  UO.ShowDebuff = ShowDebuff

  -- Elite Overlay's dragons (Shagu, pfUI-eliteoverlay): sizes and places as in that addon. Gold for elite /
  -- rare elite / boss (boss tinted red, elite darker gold), grey for rare.
  UO.DRAGONCOL = {
    worldboss = { "GOLD", .85, .15, .15 },
    rareelite = { "GOLD", 1, 1, 1 },
    elite = { "GOLD", .75, .6, 0 },
    rare = { "GRAY", .8, .8, .8 },
  }
  -- (19 Nov 2026, user: "where are all the dragons i can only select one") every dragon there is: the Elite Overlay
  -- pair plus the client's own dragon pictures (the same ones the bar end art offers, gryphons.lua) sitting beside
  -- the frame. Those are drawn facing right as stored: a frame's left side shows them as they are, the right side
  -- mirrored. rare = the picture for rare units (else the same one tinted grey).
  -- (6 Dec 2026, user's painted sheet) the painted dragons replace the game's ones: each wraps the frame's side flush,
  -- its spine on the frame's edge and the head-to-tail gap exactly the frame's height (tools\MakeDragonArt.ps1
  -- measures them). Colours per kind: gold elite, silver rare, ice rare elite, red boss.
  UO.DRAGONDIR = pfUI_DIR .. "img\\dragons\\"
  UO.DRAGONTIER = { elite = "elite", rare = "rare", rareelite = "rareelite", worldboss = "boss" }
  -- every colour a painted dragon comes in (o_dragoncol; the picture is <key>-<colour>). The first four are painted,
  -- the rest made from the silver one by tools\MakeDragonColours.ps1 (6 Dec 2026, user: "green and purple also
  -- you can add more colours")
  UO.DRAGONCOLOURS = { { "elite", "Gold" }, { "rare", "Silver" }, { "rareelite", "Ice" }, { "boss", "Red" },
    { "green", "Green" }, { "purple", "Purple" }, { "blue", "Blue" }, { "fire", "Fire" }, { "shadow", "Shadow" },
    { "bronze", "Bronze" }, { "rose", "Rose" }, { "jade", "Jade" } }
  UO.DRAGONS = { { key = "overlay", label = "Elite Overlay", by = "Shagu's pfUI-eliteoverlay, art by GaMu-ChAn" } }
  for _, d in ipairs(pfUI.artDragons or {}) do
    table.insert(UO.DRAGONS, { key = d[1], label = d[2], by = "Painted: " .. d[3], tex = UO.DRAGONDIR .. d[1],
      r = d[4], b = d[5], s = d[6], ot = d[7], ob = d[8], group = d[9] or "Dragons" })
  end
  function UO.DragonStyle(key)
    for _, d in ipairs(UO.DRAGONS) do if d.key == key then return d end end
    -- old picks (the game's dragons, gone) become the first painted one
    return UO.DRAGONS[2] or UO.DRAGONS[1]
  end
  function UO.DragonTex(s, kind) return s.tex .. "-" .. (UO.DRAGONTIER[kind] or "elite") end
  -- a painted dragon flush on frame f's side
  local function SideDragon(f, kind, side, s, scale)
    local t = f.octoDragonSide
    local fh = math.max(8, f:GetHeight() or 30)
    local h = fh / math.max(.1, s.ob - s.ot) * scale
    local w = h * s.r / s.b
    local col = f.config and f.config.o_dragoncol
    t:SetTexture((col and col ~= "") and (s.tex .. "-" .. col) or UO.DragonTex(s, kind))
    if side == "LEFT" then t:SetTexCoord(s.r, 0, 0, s.b) else t:SetTexCoord(0, s.r, 0, s.b) end
    t:SetWidth(w)
    t:SetHeight(h)
    t:ClearAllPoints()
    -- the gap's top at the frame's top (centred when scaled), the spine's inner edge on the frame's edge
    local oy = s.ot * h - (h * (s.ob - s.ot) - fh) / 2
    if side == "LEFT" then
      t:SetPoint("TOPRIGHT", f, "TOPLEFT", s.s * w, oy)
    else
      t:SetPoint("TOPLEFT", f, "TOPRIGHT", -s.s * w, oy)
    end
    t:SetVertexColor(1, 1, 1)
    t:Show()
  end
  function UO.Dragon(f, kind, side, style, scale)
    if f.octoClass and UO.DRAGONCOL[kind] then UO.MakeDragon(f) end
    local d, top, bot = f.octoDragon, f.octoDragonTop, f.octoDragonBottom
    local col = UO.DRAGONCOL[kind]
    if not d or not col then if d then d:Hide() end return end
    scale = tonumber(scale) or 1
    local s = UO.DragonStyle(style)
    if s.tex then
      top:Hide()
      bot:Hide()
      SideDragon(f, kind, side, s, scale)
      d:Show()
      return
    end
    f.octoDragonSide:Hide()
    top:Show()
    bot:Show()
    local size = (f:GetWidth() or 0) / 1.5 * scale
    if size < 8 then size = 8 end
    local dir = side == "LEFT" and -1 or 1
    top:ClearAllPoints()
    top:SetWidth(size)
    top:SetHeight(size)
    top:SetPoint("TOP" .. side, f, "TOP" .. side, dir * size / 5, size / 7)
    bot:ClearAllPoints()
    bot:SetWidth(size)
    bot:SetHeight(size)
    bot:SetPoint("BOTTOM" .. side, f, "BOTTOM" .. side, dir * size / 5.2, -size / 2.98)
    top:SetTexture(UO.DRAGON .. "TOP_" .. col[1] .. "_" .. side)
    bot:SetTexture(UO.DRAGON .. "BOTTOM_" .. col[1] .. "_" .. side)
    top:SetVertexColor(col[2], col[3], col[4], 1)
    bot:SetVertexColor(col[2], col[3], col[4], 1)
    d:Show()
  end

  -- (6 Dec 2026, user's painted sheets) frame borders: the opening fits the frame exactly; the art is as tall as it
  -- needs to be for that, and wider frames are made by stretching two thin plain columns (s1, s2), so corners and
  -- the centre ornament keep their shape. A frame narrower than the art squeezes it a little instead.
  UO.BORDERDIR = pfUI_DIR .. "img\\borders\\"
  UO.BORDERS = {}
  for _, d in ipairs(pfUI.artBorders or {}) do
    table.insert(UO.BORDERS, { key = d[1], label = d[2], by = d[3], tex = UO.BORDERDIR .. d[1], r = d[4], b = d[5],
      aspect = d[6], il = d[7], ir = d[8], it = d[9], ib = d[10], s1 = d[11], s2 = d[12], group = d[13] })
  end
  function UO.BorderStyle(key)
    if not key or key == "" then return nil end
    for _, d in ipairs(UO.BORDERS) do if d.key == key then return d end end
  end
  -- the 5 slices' widths for an art of height h on a frame fw wide: { x, width, u0, u1 } each, x from the frame's left
  function UO.BorderSlices(s, fw, fh)
    local h = fh / math.max(.05, s.ib - s.it)
    local wn = h * s.aspect
    local open = (s.ir - s.il) * wn
    local sx, extra = 1, fw - open
    if extra < 0 then sx, extra = fw / open, 0 end
    local onepx = 1 / 512
    local x = -s.il * wn * sx
    local out = {}
    local function Add(w, u0, u1)
      table.insert(out, { x, w, u0 * s.r, u1 * s.r })
      x = x + w
    end
    Add(s.s1 * wn * sx, 0, s.s1)
    Add(extra / 2, s.s1, s.s1 + onepx)
    Add((s.s2 - s.s1) * wn * sx, s.s1, s.s2)
    Add(extra / 2, s.s2, s.s2 + onepx)
    Add((1 - s.s2) * wn * sx, s.s2, 1)
    return out, h
  end
  -- (6 Dec 2026, user: "a flip option so the frame can be on the left or right mirroring the other side ... saves to
  -- each frame individually") the art mirrored left to right: the opening, the stretch columns and the picture all swap
  -- sides (c.o_borderflip per frame)
  function UO.MirrorStyle(s)
    return { tex = s.tex, r = 1, b = s.b, aspect = s.aspect, it = s.it, ib = s.ib,
      il = 1 - s.ir, ir = 1 - s.il, s1 = 1 - s.s2, s2 = 1 - s.s1 }
  end
  function UO.Border(f, key, flip)
    if not f or not f.octoClass then return end
    local b = f.octoBorder
    local s = UO.BorderStyle(key)
    if not s then if b then b:Hide() end return end
    if not b then UO.MakeBorder(f) b = f.octoBorder end
    local fw, fh = f:GetWidth() or 0, f:GetHeight() or 0
    if fw < 4 or fh < 4 then b:Hide() return end
    local slices, h = UO.BorderSlices(flip and UO.MirrorStyle(s) or s, fw, fh)
    local top = s.it * h
    for i, sl in ipairs(slices) do
      local t = f.octoBorderPart[i]
      if sl[2] < .01 then
        t:Hide()
      else
        t:SetTexture(s.tex)
        -- mirrored: u in the flipped picture is 1 - u in the real one, drawn right to left
        if flip then t:SetTexCoord((1 - sl[3]) * s.r, (1 - sl[4]) * s.r, 0, s.b)
        else t:SetTexCoord(sl[3], sl[4], 0, s.b) end
        t:ClearAllPoints()
        t:SetPoint("TOPLEFT", f, "TOPLEFT", sl[1], top)
        t:SetWidth(sl[2])
        t:SetHeight(h)
        t:Show()
      end
    end
    b:Show()
  end

  -- after pfUI refreshes a frame: what the unit is now
  -- the frame of the unit you target (22 Dec 2026: on a new target only this is looked at, not all of UO.Update for
  -- every raid frame)
  function UO.Selected(f, c, unit, exists)
    if c.o_selhl == "1" and exists and f.label ~= "target" and UnitIsUnit(unit, "target") then
      local r, g, b = 1, 1, 1
      if GetAccentColor then r, g, b = GetAccentColor() end
      Edges(f.octoSel, 1, r, g, b, 1)
      f.octoSel:Show()
    else
      f.octoSel:Hide()
    end
  end

  function UO.Update(f)
    local c = f and f.config
    if not c or not f.octoClass then return end
    local unit = Unit(f)
    local exists = unit and UnitExists(unit)
    local player = exists and UnitIsPlayer(unit)
    local _, class
    if player then _, class = UnitClass(unit) end
    local coords = class and CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[class]

    -- class icon
    if coords and (c.o_classicon or "none") ~= "none" then
      f.octoClass:SetTexture(pfUI.media["img:classicons"])
      f.octoClass:SetTexCoord(coords[1], coords[2], coords[3], coords[4])
      f.octoClass:Show()
    else
      f.octoClass:Hide()
    end

    -- the class picture in place of the portrait (players only)
    if c.o_classport == "1" and coords and f.portrait and f.portrait:IsShown() then
      if f.portrait.model then f.portrait.model:Hide() end
      f.portrait.tex:SetTexture(pfUI.media["img:classicons"])
      f.portrait.tex:SetTexCoord(coords[1], coords[2], coords[3], coords[4])
      f.portrait.tex:Show()
      f.octoClassPort = true
    elseif f.octoClassPort then
      f.octoClassPort = nil
      f.portrait.tex:SetTexCoord(.1, .9, .1, .9)
      if f.portrait.model then f.portrait.model:Show() end
      pfUI.uf:RefreshUnit(f, "portrait")
    end

    UO.Border(f, c.o_border, c.o_borderflip == "1")

    -- elite / rare / boss badge
    local kind = exists and UnitClassification and UnitClassification(unit) or "normal"
    if f.octoForceElite then kind = f.octoForceElite end
    f.octoKind = kind
    local mode = c.o_elite or "none"
    -- (19 Nov 2026) the options preview shows a switched-off badge as a faded crest to click (octoGhostElite)
    local ghost = mode == "none" and f.octoGhostElite
    if ghost then mode = "graphic" end
    f.octoElite.octoGhost = ghost or nil
    f.octoElite:SetAlpha(ghost and .3 or 1)
    -- (the Blizzard look's dragon shows it already: unitframes-blizz.lua)
    local special = not (f.bz and f.bz.on) and (kind == "elite" or kind == "rareelite" or kind == "rare" or kind == "worldboss")
    if special and mode == "dragon" then
      UO.Dragon(f, kind, c.o_elitepos == "TOPLEFT" and "LEFT" or "RIGHT", c.o_dragon, c.o_dragonsize)
    elseif f.octoDragon then
      f.octoDragon:Hide()
    end
    if special and mode == "dragon" then
      f.octoElite:Hide()
      f.octoEliteText:Hide()
    elseif special and mode == "graphic" then
      local rare = kind == "rare" or kind == "rareelite"
      -- (5 Nov 2026, Art page: a drawn crest in its own gold / silver / red, bigger)
      local crest, cw, ch
      -- (19 Nov 2026) a frame may pick its own crest (o_crest); "" = the Art page's
      local own = c.o_crest ~= "" and c.o_crest or nil
      if pfUI.art then crest, cw, ch = pfUI.art.Crest(own, kind) end
      if crest then
        f.octoElite:SetTexture(crest)
        f.octoElite:SetVertexColor(1, 1, 1)
        -- (16 Nov 2026) the game-icons crests are square; the Art page's size slider scales either
        -- (6 Dec 2026, user: size per frame) times this frame's own badge size
        local k = (tonumber(C.art and C.art.elitesize) or 1) * (tonumber(c.o_dragonsize) or 1)
        f.octoElite:SetWidth((cw or 46) * k)
        f.octoElite:SetHeight((ch or 23) * k)
      else
        f.octoElite:SetTexture(ART .. (rare and "uf-rare" or "uf-elite"))
        local k = tonumber(c.o_dragonsize) or 1
        f.octoElite:SetWidth(36 * k)
        f.octoElite:SetHeight(18 * k)
        if kind == "worldboss" then f.octoElite:SetVertexColor(1, .35, .3)
        elseif rare then f.octoElite:SetVertexColor(.8, .85, .95)
        else f.octoElite:SetVertexColor(1, .82, .3) end
      end
      f.octoElite:Show()
      f.octoEliteText:Hide()
    elseif special and mode == "text" then
      local word = (kind == "worldboss" and "Boss") or (kind == "rareelite" and "Rare elite") or (kind == "rare" and "Rare") or "Elite"
      f.octoEliteText:SetText(word)
      if kind == "rare" or kind == "rareelite" then f.octoEliteText:SetTextColor(.8, .85, .95)
      elseif kind == "worldboss" then f.octoEliteText:SetTextColor(1, .35, .3)
      else f.octoEliteText:SetTextColor(1, .82, .3) end
      f.octoEliteText:Show()
      f.octoElite:Hide()
    else
      f.octoElite:Hide()
      f.octoEliteText:Hide()
    end

    -- status: offline, AFK, dead / ghost / feigning
    local mark, word
    if c.o_status == "1" and exists then
      if not UnitIsConnected(unit) then
        mark = "uf-offline"
      elseif UnitIsFeignDeath and UnitIsFeignDeath(unit) then
        word = "Feigning"
      elseif UnitIsGhost(unit) then
        word = "Ghost"
      elseif UnitIsDead(unit) then
        -- (a res on its way shows its icon there instead, api/unitframes.lua)
        local lp = pfUI.api and pfUI.api.libpredict
        if not (lp and lp.UnitHasIncomingResurrection and lp:UnitHasIncomingResurrection(unit)) then word = "Dead" end
      elseif player and UnitIsAFK and UnitIsAFK(unit) then
        mark = "uf-afk"
      elseif player and UnitIsDND and UnitIsDND(unit) then
        -- (ClassicAPI 15 Nov 2026 added UnitIsDND; without it this is never reached)
        word = "DND"
      end
    end
    -- (the options' Test buttons show a state for a few seconds)
    local fs = f.octoForceStatus
    if fs and GetTime() < (fs[3] or 0) then mark, word = fs[1], fs[2] else f.octoForceStatus = nil end
    if mark then
      f.octoStatus:SetTexture(ART .. mark)
      f.octoStatus:Show()
    else
      f.octoStatus:Hide()
    end
    if word then
      f.octoStatusText:SetText(word)
      f.octoStatusText:Show()
    else
      f.octoStatusText:Hide()
    end

    UO.Selected(f, c, unit, exists)

    -- debuffs in their colour
    if f.octoForceDebuff and GetTime() >= f.octoForceDebuff then f.octoForceDebuff = nil end
    if not f.octoForceDebuff then
      local hl = c.o_debuffhl or "none"
      if hl ~= "none" and exists and UnitIsFriend(unit, "player") then
        ShowDebuff(f, DebuffType(unit, c.o_curable == "1"), hl)
      else
        ShowDebuff(f, nil, "none")
      end
    end

    -- pet happiness: only when unhappy
    if f.happinessIcon and f.label == "pet" and C.unitframes.pet.o_happysad == "1" and GetPetHappiness and GetPetHappiness() == 3 then
      f.happinessIcon:Hide()
    end
  end

  -- ---------------------------------------------------------------- ClassicAPI auras

  -- 1.12 gives no timer on other units' buffs and no dispel type on buffs;
  -- ClassicAPI (libclient.Aura) does when the client saw the cast. Without it
  -- the buffs stay as pfUI draws them.
  function UO.Auras(f)
    if not libclient or not libclient.HasClassicAPI() or pfUI.client > 11200 then return end
    if not f or not f.buffs or not f.config or f.label == "player" then return end
    local unit = Unit(f)
    if not unit or not UnitExists(unit) then return end
    local purge = f.config.o_purge == "1" and UnitCanAttack("player", unit)
    for i, b in ipairs(f.buffs) do
      if b:IsShown() then
        -- (a filtered row packs its buttons: b.id is the buff's real slot)
        local tex = UnitBuff(unit, b.id or i)
        local name, duration, left, _, _, dtype = libclient.Aura(unit, b.id or i, nil, tex)
        if b.cd then
          if duration and left then
            CooldownFrame_SetTimer(b.cd, GetTime() + left - duration, duration, 1)
          elseif b.octoTimer then
            CooldownFrame_SetTimer(b.cd, 0, 0, 0)
          end
          b.octoTimer = (duration and left) and true or nil
        end
        if b.backdrop then
          local col = purge and dtype == "Magic" and DebuffTypeColor and DebuffTypeColor.Magic
          if col then
            b.backdrop:SetBackdropBorderColor(col.r, col.g, col.b, 1)
            b.octoPurge = true
          elseif b.octoPurge then
            b.backdrop:SetBackdropBorderColor(GetStringColor(C.appearance.border.color))
            b.octoPurge = nil
          end
        end
      end
    end
  end

  -- ---------------------------------------------------------------- mouseover highlight
  -- (3 Dec 2026, DaddyT: "a mouseover highlight on any of the frames ... pick a colour") o_hover = none | line |
  -- thick | wash | both, o_hovercolor. Called from pfUI.uf.OnEnter / OnLeave (api/unitframes.lua).
  function UO.Hover(f, on)
    local l = f and f.octoHover
    local c = f and f.config
    if not l or not c then return end
    local mode = c.o_hover or "none"
    if not on or mode == "none" then l:Hide() return end
    local r, g, b, a = GetStringColor(c.o_hovercolor or "1,1,1,1")
    r, g, b, a = tonumber(r) or 1, tonumber(g) or 1, tonumber(b) or 1, tonumber(a) or 1
    if mode == "wash" then
      for i = 1, 4 do l.edges[i]:Hide() end
    else
      Edges(l, mode == "thick" and 2 or 1, r, g, b, a)
    end
    if mode == "wash" or mode == "both" then
      l.fill:SetVertexColor(r, g, b, a * .2)
      l.fill:Show()
    else
      l.fill:Hide()
    end
    l:Show()
  end

  -- ---------------------------------------------------------------- combat flash

  function UO.Flash(f, heal)
    local c = f and f.config
    if not c or not f.octoFlash then return end
    if heal then Edges(f.octoFlash, 2, .2, 1, .3, 1) else Edges(f.octoFlash, 2, 1, .15, .1, 1) end
    f.octoFlash.start = GetTime()
    f.octoFlash:SetAlpha(1)
    f.octoFlash:Show()
    if UO.watch then UO.watch.next, UO.watch.fullAt = 0, 0 end
  end

  local flashers = {}
  local ev = CreateFrame("Frame")
  ev:RegisterEvent("UNIT_COMBAT")
  ev:RegisterEvent("PLAYER_TARGET_CHANGED")
  ev:SetScript("OnEvent", function()
    if event == "UNIT_COMBAT" then
      local heal = arg2 == "HEAL"
      if not heal and (arg2 ~= "WOUND" or (tonumber(arg4) or 0) <= 0) then return end
      -- (24 Dec 2026, 100 adds: 1,400 hits a second, each walked every unit frame) only those that flash, looked up
      -- twice a second
      local now = GetTime()
      if now >= (this.listAt or 0) then
        this.listAt = now + .5
        local n = 0
        for _, f in ipairs(pfUI.uf.frames) do
          local c = f.config
          if c and c.o_flash == "1" then n = n + 1 flashers[n] = f end
        end
        for i = n + 1, table.getn(flashers) do flashers[i] = nil end
      end
      for _, f in ipairs(flashers) do
        if Unit(f) == arg1 and f:IsVisible() then UO.Flash(f, heal) end
      end
    elseif event == "PLAYER_TARGET_CHANGED" then
      for _, f in ipairs(pfUI.uf.frames) do
        local c = f.config
        if c and c.o_selhl == "1" and f.octoSel and f:IsVisible() then
          local unit = Unit(f)
          UO.Selected(f, c, unit, unit and UnitExists(unit))
        end
      end
      if C.unitframes.o_targetsound == "1" then
        if not UnitExists("target") then
          PlaySound("INTERFACESOUND_LOSTTARGETUNIT")
        elseif UnitIsEnemy("target", "player") then
          PlaySound("igCreatureAggroSelect")
        elseif UnitIsFriend("target", "player") then
          PlaySound("igCharacterNPCSelect")
        else
          PlaySound("igCreatureNeutralSelect")
        end
      end
    end
  end)

  -- ---------------------------------------------------------------- every frame

  -- fading bars, flash fade-out, expiring buffs, unhappy pet
  local watch = CreateFrame("Frame")
  UO.watch = watch
  -- (17 Nov 2026, the live performance window: 11 ms a second walking every frame every frame. Every frame only
  -- while something moves - a flash, a fading bar, a pulsing buff or pet mark; else ten times a second. A flash
  -- (UO.Flash) wakes it at once.)
  pfUI.api.libclient.Every(watch, .03, function()
    local now = GetTime()
    if (this.next or 0) > now then return end
    local dt = now - (this.last or now)
    this.last = now
    local busy = false
    local pulse = .45 + .55 * math.abs(math.sin(now * 4))
    -- (22 Dec 2026) in a raid fight some bar is always moving: every frame was walked 30 times a second for it. In
    -- between the ten full looks a second only the frames that move now (moving) are done.
    local all = now >= (this.fullAt or 0)
    local moving, movingN = this.moving, 0
    if all or not moving then
      all = true
      this.fullAt = now + .1
      moving = {}
      this.moving = moving
    end
    for i, f in ipairs(all and pfUI.uf.frames or moving) do
      local c = f.config
      local was = busy
      busy = false
      if c and f:IsVisible() then
        -- combat flash fades over half a second
        local fl = f.octoFlash
        if fl and fl.start then
          local k = (now - fl.start) / .5
          if k >= 1 then fl.start = nil fl:Hide() else fl:SetAlpha(1 - k) busy = true end
        end
        -- fading bar
        local gh = f.octoGhost
        if gh and c.o_fade == "1" then
          -- (the bar's own value: what it is heading to)
          local bar = f.hp.bar
          local frac = 0
          if bar.max and bar.max > 0 and bar.val then
            frac = (bar.val - (bar.min or 0)) / (bar.max - (bar.min or 0))
          else
            local unit = Unit(f)
            local max = unit and UnitHealthMax(unit) or 0
            frac = max > 0 and UnitHealth(unit) / max or 0
            if c.invert_healthbar == "1" then frac = 1 - frac end
          end
          local g = f.octoGhostFrac or frac
          if frac >= g then
            g = frac
          else
            -- the lost part shrinks to nothing over the fade time
            local t = math.max(.1, tonumber(c.o_fadetime) or .6)
            g = math.max(frac, g - dt / t * math.max(.05, g - frac + .05))
          end
          g = math.min(1, g)
          f.octoGhostFrac = g
          if g - frac > .002 then
            local vertical = c.verticalbar == "1"
            local size = vertical and (f.hp.bar:GetHeight() or 0) or (f.hp.bar:GetWidth() or 0)
            if vertical then gh:SetHeight(math.max(.1, size * g)) else gh:SetWidth(math.max(.1, size * g)) end
            if not gh:IsShown() then gh:Show() end
            busy = true
          elseif gh:IsShown() then
            gh:Hide()
          end
        end
        -- player buffs in their last 30 seconds
        if f == pfUI.uf.player and c.o_flashexpire == "1" and f.buffs and GetPlayerBuff then
          for _, b in pairs(f.buffs) do
            if b:IsShown() and b.id then
              local left = GetPlayerBuffTimeLeft(GetPlayerBuff(PLAYER_BUFF_START_ID + b.id, "HELPFUL")) or 0
              local flash = left > 0 and left < 30
              if flash then busy = true end
              b:SetAlpha(flash and pulse or 1)
            end
          end
        end
        -- an unhappy pet's mark flashes
        if f.label == "pet" and f.happinessIcon and f.happinessIcon:IsShown() and C.unitframes.pet.o_happyflash == "1" then
          local h = GetPetHappiness and GetPetHappiness()
          if h and h < 3 then busy = true end
          f.happinessIcon:SetAlpha((h and h < 3) and pulse or 1)
        end
      end
      if all then
        if busy then movingN = movingN + 1 moving[movingN] = f end
      end
      busy = busy or was
    end
    -- (moving: 30 times a second is smooth for a fade or a pulse; still: 10)
    this.next = busy and now + 1 / 30 or now + .1
  end)

  -- ---------------------------------------------------------------- bar art
  -- (6 Dec 2026; user, with three pictures: "the first is health bar outline the second is power bar outline the 3rd is
  -- the bars / textures that will fill and empty ... can we make this happen ?") painted outlines round the health and
  -- power bars and painted fills inside them, per frame (Unit Frames > the frame's page > Bar art). Made by
  -- tools\MakeTalentFrameArt.ps1 -Kind bars from the user's pictures:
  --   img\bars\frame-hp-<style>.tga / frame-pw-<style>.tga  an outline cropped to its picture; UO.BARFRAMES holds that
  --     picture's size and its opening (l, t, r, b) in the source pixels. The opening is laid exactly on the bar, the
  --     outline scaled by the bar's height. It is drawn in 5 slices - the two ends and the middle ornament keep their
  --     shape, the plain runs between them stretch - so it fits any bar length.
  --   img\bars\fill-<n>.tga  a bar's inner channel. The filled part shows the picture's left part at its own size, the
  --     empty part the rest of it, darkened (ui-widgets.lua DisplayValue crops; bar.octoEmpty): it fills and empties
  --     like a gauge instead of squashing. The picture keeps its own colours (health colouring is not laid over it).
  UO.BARSTYLES = {
    { key = "none", label = "Off" },
    { key = "gold", label = "Gold" }, { key = "steel", label = "Steel" },
    { key = "frost", label = "Frost" }, { key = "lava", label = "Lava" },
  }
  UO.BARFRAMES = {
    hp = {
      gold = { w = 1334, h = 133, l = 33, t = 19, r = 1301, b = 113 },
      steel = { w = 1322, h = 153, l = 33, t = 32, r = 1289, b = 121 },
      frost = { w = 1340, h = 190, l = 44, t = 50, r = 1295, b = 126 },
      lava = { w = 1356, h = 174, l = 47, t = 44, r = 1309, b = 129 },
    },
    pw = {
      gold = { w = 1320, h = 169, l = 33, t = 38, r = 1287, b = 132 },
      steel = { w = 1298, h = 141, l = 24, t = 24, r = 1274, b = 117 },
      frost = { w = 1310, h = 159, l = 31, t = 33, r = 1279, b = 126 },
      lava = { w = 1302, h = 147, l = 25, t = 27, r = 1277, b = 121 },
      -- (6 Dec 2026, user's second set: "they are for the power bars to go in") tools\MakeTalentFrameArt.ps1 -Kind bars2
      vine = { w = 1344, h = 188, l = 82, t = 57, r = 1265, b = 135, tex = "frame-x-vine" },
      void = { w = 1354, h = 186, l = 70, t = 53, r = 1285, b = 130, tex = "frame-x-void" },
      copper = { w = 1350, h = 184, l = 68, t = 54, r = 1283, b = 132, tex = "frame-x-copper" },
      holy = { w = 1350, h = 193, l = 61, t = 58, r = 1288, b = 136, tex = "frame-x-holy" },
      arcane = { w = 650, h = 101, l = 33, t = 31, r = 619, b = 75, tex = "frame-x-arcane" },
      wildwood = { w = 651, h = 93, l = 95, t = 26, r = 552, b = 68, tex = "frame-x-wildwood" },
      fel = { w = 636, h = 92, l = 25, t = 25, r = 613, b = 70, tex = "frame-x-fel" },
      shadow = { w = 640, h = 95, l = 46, t = 30, r = 609, b = 75, tex = "frame-x-shadow" },
      temple = { w = 663, h = 95, l = 51, t = 34, r = 612, b = 73, tex = "frame-x-temple" },
      clockwork = { w = 661, h = 96, l = 55, t = 23, r = 612, b = 73, tex = "frame-x-clockwork" },
      crimson = { w = 652, h = 98, l = 32, t = 24, r = 620, b = 72, tex = "frame-x-crimson" },
      circuit = { w = 650, h = 89, l = 30, t = 19, r = 621, b = 64, tex = "frame-x-circuit" },
      -- (6 Dec 2026, user: "more health frames", "last lot for now do what you can with them") toolsMakeTalentFrameArt.ps1
      -- -Kind bars3 (top power frames.png) and -Kind bars4 (frames more.png: solid plates cut to their rim; mid / cx = the
      -- centre ornament kept whole over the bar, capl / capr = end pieces kept, see UO.LayBarFrame)
      wildroot = { w = 651, h = 98, l = 37, t = 28, r = 613, b = 72, tex = "frame-x-wildroot" },
      felspike = { w = 649, h = 146, l = 31, t = 70, r = 619, b = 102, tex = "frame-x-felspike" },
      voideye = { w = 644, h = 104, l = 33, t = 32, r = 609, b = 81, tex = "frame-x-voideye" },
      gearworks = { w = 663, h = 98, l = 42, t = 32, r = 622, b = 69, tex = "frame-x-gearworks" },
      runeforge = { w = 651, h = 93, l = 44, t = 21, r = 606, b = 65, tex = "frame-x-runeforge" },
      greenvine = { w = 627, h = 126, l = 10, t = 22, r = 614, b = 104, mid = 151, cx = 304, tex = "frame-x-greenvine" },
      stainedcopper = { w = 628, h = 107, l = 11, t = 12, r = 615, b = 94, mid = 171, cx = 305, capl = 101, capr = 103, tex = "frame-x-stainedcopper" },
      bronzespike = { w = 651, h = 139, l = 46, t = 45, r = 598, b = 100, mid = 111, cx = 314, tex = "frame-x-bronzespike" },
      orrery = { w = 621, h = 124, l = 13, t = 20, r = 607, b = 102, mid = 141, cx = 304, tex = "frame-x-orrery" },
      amethystgear = { w = 627, h = 120, l = 19, t = 30, r = 609, b = 96, mid = 211, cx = 316, tex = "frame-x-amethystgear" },
      arcpipes = { w = 639, h = 128, l = 20, t = 21, r = 625, b = 107, mid = 261, cx = 312, tex = "frame-x-arcpipes" },
      bloodheart = { w = 642, h = 166, l = 23, t = 49, r = 613, b = 114, mid = 161, cx = 321, tex = "frame-x-bloodheart" },
      sundisc = { w = 641, h = 144, l = 14, t = 32, r = 630, b = 110, mid = 151, cx = 320, tex = "frame-x-sundisc" },
    },
  }
  -- the power bar's outline list: the four shared styles, then the power-only set
  UO.PWSTYLES = {
    { key = "none", label = "Off" },
    { key = "gold", label = "Gold" }, { key = "steel", label = "Steel" },
    { key = "frost", label = "Frost" }, { key = "lava", label = "Lava" },
    { key = "vine", label = "Vines" }, { key = "void", label = "Void crystals" },
    { key = "copper", label = "Copper gears" }, { key = "holy", label = "Holy wings" },
    { key = "arcane", label = "Arcane silver" }, { key = "wildwood", label = "Wildwood" },
    { key = "fel", label = "Fel thorns" }, { key = "shadow", label = "Shadow crystals" },
    { key = "temple", label = "Sun temple" }, { key = "clockwork", label = "Clockwork" },
    { key = "crimson", label = "Crimson" }, { key = "circuit", label = "Circuit" },
    { key = "wildroot", label = "Rootbound" }, { key = "felspike", label = "Fel spikes" },
    { key = "voideye", label = "Void eye" }, { key = "gearworks", label = "Gearworks" },
    { key = "runeforge", label = "Runeforge" }, { key = "greenvine", label = "Emerald vines" },
    { key = "stainedcopper", label = "Stained copper" }, { key = "bronzespike", label = "Bronze thorns" },
    { key = "orrery", label = "Orrery" }, { key = "amethystgear", label = "Amethyst gears" },
    { key = "arcpipes", label = "Arc pipes" }, { key = "bloodheart", label = "Blood heart" },
    { key = "sundisc", label = "Sun disc" },
  }
  -- (6 Dec 2026, user: "we only have 4 options for our top frame to change would like more options than this") every
  -- outline on both bars: each bar gets the other bar's cut of gold / steel / frost / lava as "II", and the health bar
  -- the twelve power-set outlines too - 20 a bar. The opening is measured per picture, so any of them fits any bar.
  local SHARED = { { "gold", "Gold" }, { "steel", "Steel" }, { "frost", "Frost" }, { "lava", "Lava" } }
  for _, d in ipairs(SHARED) do
    local hp, pw = UO.BARFRAMES.hp[d[1]], UO.BARFRAMES.pw[d[1]]
    UO.BARFRAMES.hp[d[1] .. "2"] = { w = pw.w, h = pw.h, l = pw.l, t = pw.t, r = pw.r, b = pw.b, tex = "frame-pw-" .. d[1] }
    UO.BARFRAMES.pw[d[1] .. "2"] = { w = hp.w, h = hp.h, l = hp.l, t = hp.t, r = hp.r, b = hp.b, tex = "frame-hp-" .. d[1] }
    table.insert(UO.BARSTYLES, { key = d[1] .. "2", label = d[2] .. " II" })
  end
  for i = 6, table.getn(UO.PWSTYLES) do
    local e = UO.PWSTYLES[i]
    UO.BARFRAMES.hp[e.key] = UO.BARFRAMES.pw[e.key]
    table.insert(UO.BARSTYLES, { key = e.key, label = e.label })
  end
  for i, d in ipairs(SHARED) do
    table.insert(UO.PWSTYLES, 5 + i, { key = d[1] .. "2", label = d[2] .. " II" })
  end
  for _, e in ipairs(UO.PWSTYLES) do
    local m = UO.BARFRAMES.pw[e.key]
    if m then e.tex = m.tex or ("frame-pw-" .. e.key) end
  end
  UO.BARFILLS = {
    { key = "none", label = "Off (the bar texture)" },
    { key = "1", label = "Gold runes" }, { key = "2", label = "Gold runes II" },
    { key = "3", label = "Crimson runes" }, { key = "4", label = "Crimson runes II" },
    { key = "5", label = "Steel gears" }, { key = "6", label = "Steel gears II" },
    { key = "7", label = "Violet gears" }, { key = "8", label = "Violet gears II" },
    { key = "9", label = "Frost runes" }, { key = "10", label = "Frost runes II" },
    { key = "11", label = "Deep frost" }, { key = "12", label = "Deep frost II" },
    { key = "13", label = "Lava" }, { key = "14", label = "Lava II" },
    { key = "15", label = "Blood runes" }, { key = "16", label = "Blood runes II" },
    { key = "17", label = "Nature glow" }, { key = "18", label = "Nature dark" },
    { key = "19", label = "Void storm" }, { key = "20", label = "Void dark" },
    { key = "21", label = "Clockwork spark" }, { key = "22", label = "Clockwork dark" },
    { key = "23", label = "Holy light" }, { key = "24", label = "Holy dark" },
    { key = "25", label = "Arcane runes" }, { key = "26", label = "Wildwood" },
    { key = "27", label = "Fel lightning" }, { key = "28", label = "Void eye" },
    { key = "29", label = "Sun temple" }, { key = "30", label = "Clockwork core" },
    { key = "31", label = "Crimson script" }, { key = "32", label = "Circuit" },
  }
  for _, e in ipairs(UO.BARFILLS) do if e.key ~= "none" then e.tex = "fill-" .. e.key end end
  -- (6 Dec 2026, user: "left is with power right is without (drained)") fills 25-32 come from full / drained pairs: their
  -- empty part is the drained picture - the bar's own panel where it has one (drain-<n>.tga), else nothing (dark) -
  -- not a darkened copy of the fill
  UO.DRAINED = { ["25"] = "", ["26"] = "", ["27"] = "", ["28"] = "", ["29"] = "drain-29", ["30"] = "", ["31"] = "drain-31", ["32"] = "" }
  for _, e in ipairs(UO.BARSTYLES) do
    local m = UO.BARFRAMES.hp[e.key]
    if m then e.tex = m.tex or ("frame-hp-" .. e.key) end
  end
  -- (ends: the bit past the opening + 1.2 x the opening's height; the middle ornament: 1.6 x it)
  UO.BARCAP, UO.BARMID = 1.2, 1.6
  local function Coord(t, a, b, w) t:SetTexCoord(a / w, b / w, 0, 1) end

  -- the outline's slices for the bar's current size (on every size change)
  function UO.LayBarFrame(o)
    local m, bar = o.m, o.bar
    if not m or not bar then return end
    local bh = bar:GetHeight() or 0
    local bw = bar:GetWidth() or 0
    if bh <= 0 or bw <= 0 then return end
    local k = bh / (m.b - m.t)
    o:ClearAllPoints()
    o:SetPoint("TOPLEFT", bar, "TOPLEFT", -m.l * k, (m.t) * k)
    o:SetPoint("BOTTOMRIGHT", bar, "BOTTOMRIGHT", (m.w - m.r) * k, -(m.h - m.b) * k)
    local oh = m.b - m.t
    local capL, capR, mid = m.capl or (m.l + UO.BARCAP * oh), m.capr or ((m.w - m.r) + UO.BARCAP * oh), m.mid or (UO.BARMID * oh)
    -- a short bar: the middle ornament goes first, then the ends shrink to fit
    local total = bw + (m.l + m.w - m.r) * k
    local room = total - (capL + capR) * k
    if room < mid * k then mid = math.max(0, room / k) end
    local cs = 1
    if room < 0 then cs = total / ((capL + capR) * k) end
    local s = o.s
    s[1]:SetWidth(capL * k * cs)
    Coord(s[1], 0, capL, m.w)
    s[5]:SetWidth(capR * k * cs)
    Coord(s[5], m.w - capR, m.w, m.w)
    local cx = m.cx or m.w / 2
    local c0, c1 = cx - mid / 2, cx + mid / 2
    s[3]:SetWidth(math.max(.01, mid * k))
    Coord(s[3], c0, c1, m.w)
    o.midu0, o.midu1 = c0 / m.w, c1 / m.w  -- (the centre ornament, for art-anim.lua's gem glow)
    Coord(s[2], capL, c0, m.w)
    Coord(s[4], c1, m.w - capR, m.w)
  end

  function UO.BarArt(f)
    local c = f and f.config
    if not c or not f.hp then return end
    for _, part in ipairs({ { holder = f.hp, kind = "hp", frame = c.o_hpframe, fill = c.o_hpfill },
                            { holder = f.power, kind = "pw", frame = c.o_pwframe, fill = c.o_pwfill } }) do
      local holder = part.holder
      local sb = holder and holder.bar
      if sb then
        -- the fill
        local fill = part.fill and part.fill ~= "none" and (ART .. "fill-" .. part.fill)
        if fill then
          if not sb.octoEmpty then
            sb.octoEmpty = sb:CreateTexture(nil, "BORDER")
            sb.octoEmpty:SetAllPoints(sb.bg)
            sb.octoSetColor = sb.SetStatusBarColor
            -- the picture keeps its colours: pfUI's health / power colouring only sets the alpha
            sb.SetStatusBarColor = function(self, r, g, b, a)
              if self.octoCrop then self.bar:SetVertexColor(1, 1, 1, a or 1)
              else self.octoSetColor(self, r, g, b, a) end
            end
          end
          sb.bar:SetTexture(fill)
          sb.bar:SetVertexColor(1, 1, 1, 1)
          local drained = UO.DRAINED[part.fill]
          if drained == "" then
            sb.octoEmpty:Hide()
          else
            sb.octoEmpty:SetTexture(drained and (ART .. drained) or fill)
            if drained then sb.octoEmpty:SetVertexColor(1, 1, 1, 1) else sb.octoEmpty:SetVertexColor(.28, .28, .3, 1) end
            sb.octoEmpty:Show()
          end
          sb.octoCrop = true
        elseif sb.octoCrop then
          -- back to the bar texture pfUI's UpdateConfig has just set (whole picture again)
          sb.octoCrop = nil
          sb.bar:SetTexCoord(0, 1, 0, 1)
          if sb.octoEmpty then sb.octoEmpty:Hide() end
        end
        sb.lastQ_ = nil
        if sb.DisplayValue then pcall(sb.DisplayValue, sb, sb.val_ or sb.val or 0) end

        -- the outline (horizontal bars only)
        local m = part.frame and UO.BARFRAMES[part.kind][part.frame]
        if c.verticalbar == "1" then m = nil end
        if m and holder:IsShown() then
          local o = holder.octoBarFrame
          if not o then
            o = CreateFrame("Frame", nil, holder)
            o.bar = holder
            o.s = {}
            for i = 1, 5 do o.s[i] = o:CreateTexture(nil, "OVERLAY") end
            o.s[1]:SetPoint("TOPLEFT", o, "TOPLEFT") o.s[1]:SetPoint("BOTTOMLEFT", o, "BOTTOMLEFT")
            o.s[5]:SetPoint("TOPRIGHT", o, "TOPRIGHT") o.s[5]:SetPoint("BOTTOMRIGHT", o, "BOTTOMRIGHT")
            o.s[3]:SetPoint("TOP", o, "TOP") o.s[3]:SetPoint("BOTTOM", o, "BOTTOM")
            o.s[2]:SetPoint("TOPLEFT", o.s[1], "TOPRIGHT") o.s[2]:SetPoint("BOTTOMRIGHT", o.s[3], "BOTTOMLEFT")
            o.s[4]:SetPoint("TOPLEFT", o.s[3], "TOPRIGHT") o.s[4]:SetPoint("BOTTOMRIGHT", o.s[5], "BOTTOMLEFT")
            local function Resize() if o:IsShown() then UO.LayBarFrame(o) end end
            if HookScript then HookScript(holder, "OnSizeChanged", Resize) else holder:SetScript("OnSizeChanged", Resize) end
            holder.octoBarFrame = o
          end
          o:SetFrameLevel((sb:GetFrameLevel() or 1) + 3)
          o.m = m
          local tex = ART .. (m.tex or ("frame-" .. part.kind .. "-" .. part.frame))
          for i = 1, 5 do o.s[i]:SetTexture(tex) end
          o:Show()
          UO.LayBarFrame(o)
        elseif holder.octoBarFrame then
          holder.octoBarFrame:Hide()
        end
      end
    end
  end

  -- ---------------------------------------------------------------- hook pfUI

  local UpdateConfig = pfUI.uf.UpdateConfig
  local function OctoUpdateConfig(self)
    UpdateConfig(self)
    UO.Configure(self)
    UO.BarArt(self)
  end
  pfUI.uf.UpdateConfig = OctoUpdateConfig
  -- (frames made before this module carry pfUI's own function)
  for _, f in ipairs(pfUI.uf.frames) do
    f.UpdateConfig = OctoUpdateConfig
    UO.Configure(f)
    UO.BarArt(f)
  end

  -- each text's own colour (user, 23 Oct 2026: "EVERYTHING that can change
  -- colour can and has a clear and simple selector"): o_tc_<pos> = "" (the
  -- text's own colour codes), "class" or "custom" (o_tcc_<pos>)
  local GetStatusValue = pfUI.uf.GetStatusValue
  pfUI.uf.GetStatusValue = function(self, unit, pos)
    local text = GetStatusValue(self, unit, pos)
    local cfg = unit and unit.config
    local mode = cfg and pos and cfg["o_tc_" .. pos]
    if not text or text == "" or not mode or mode == "" then return text end
    local r, g, b
    if mode == "class" then
      local _, class = UnitClass((unit.label or "") .. (unit.id or ""))
      local cc = class and RAID_CLASS_COLORS[class]
      if not cc then return text end
      r, g, b = cc.r, cc.g, cc.b
    else
      local cr, cg, cb = GetStringColor(cfg["o_tcc_" .. pos] or "1,1,1,1")
      r, g, b = tonumber(cr) or 1, tonumber(cg) or 1, tonumber(cb) or 1
    end
    text = gsub(gsub(text, "|c%x%x%x%x%x%x%x%x", ""), "|r", "")
    return string.format("|cff%02x%02x%02x", math.floor(r * 255), math.floor(g * 255), math.floor(b * 255)) .. text .. "|r"
  end
  UO.TEXTS = { "hpleft", "hpcenter", "hpright", "powerleft", "powercenter", "powerright" }

  local RefreshUnit = pfUI.uf.RefreshUnit
  pfUI.uf.RefreshUnit = function(self, unit, component)
    RefreshUnit(self, unit, component)
    if unit and unit.octoClass and component ~= "aura" then UO.Update(unit) end
    if unit and (not component or component == "all" or component == "aura") then UO.Auras(unit) end
  end

  -- ---------------------------------------------------------------- cast bars on group frames
  -- (1 Nov 2026, user: "make sure cast bars show on raid frames of our members").
  -- A thin bar along the bottom of each raid / party frame (C.unitframes[raid|group].o_cast):
  -- gold while casting, green while channelling, from UnitCastingInfo / UnitChannelInfo
  -- (libcast: ClassicAPI's or SuperWoW's exact casts when present, else the combat log).
  -- One driver for all frames, 15 times a second - nothing runs while nobody casts.
  local CASTCOL, CHANCOL = { 1, .78, .2 }, { .3, .9, .4 }
  local function CastBar(f)
    if f.octoCast then return f.octoCast end
    local holder = f.hp or f
    local b = CreateFrame("StatusBar", nil, f)
    b:SetFrameLevel((f:GetFrameLevel() or 1) + 6)
    b:SetPoint("BOTTOMLEFT", holder, "BOTTOMLEFT", 1, 1)
    b:SetPoint("BOTTOMRIGHT", holder, "BOTTOMRIGHT", -1, 1)
    b:SetHeight(3)
    b:SetStatusBarTexture(pfUI.media["img:bar"])
    b:SetMinMaxValues(0, 1)
    b.bg = b:CreateTexture(nil, "BACKGROUND")
    b.bg:SetAllPoints(b)
    b.bg:SetTexture(0, 0, 0, .6)
    b:Hide()
    f.octoCast = b
    return b
  end
  UO.CastBar = CastBar
  local groupLabel = {}
  local function CastOn(f)
    local c = f.config
    local label = f.label
    if not c or c.o_cast ~= "1" or not label then return false end
    local g = groupLabel[label]
    if g == nil then
      g = (string.find(label, "^raid") or string.find(label, "^party")) and true or false
      groupLabel[label] = g
    end
    return g
  end
  function UO.CastTick(f)
    if not CastOn(f) or not f:IsVisible() then
      if f.octoCast then f.octoCast:Hide() end
      return
    end
    local unit = f.label .. (f.id or "")
    local channel
    local name, _, _, _, startMs, endMs = UnitCastingInfo(unit)
    if not name then
      name, _, _, _, startMs, endMs = UnitChannelInfo(unit)
      channel = name and true
    end
    local b = f.octoCast
    if not name or not startMs or not endMs or endMs <= startMs then
      if b then b:Hide() end
      return
    end
    b = b or CastBar(f)
    local now = GetTime() * 1000
    local v = (now - startMs) / (endMs - startMs)
    if v < 0 then v = 0 elseif v > 1 then v = 1 end
    if channel then v = 1 - v end
    local col = channel and CHANCOL or CASTCOL
    b:SetStatusBarColor(col[1], col[2], col[3], 1)
    b:SetValue(v)
    b:Show()
  end
  local castDriver = CreateFrame("Frame")
  UO.castDriver = castDriver
  pfUI.api.libclient.Every(castDriver, .05, function()
    if (this.t or 0) > GetTime() then return end
    this.t = GetTime() + 1 / 15
    -- (17 Nov 2026, /pfperf) only raid / party frames carry these bars: alone, one last pass hides any still up,
    -- then nothing until you are in a group
    local grouped = (GetNumRaidMembers and GetNumRaidMembers() or 0) > 0 or (GetNumPartyMembers and GetNumPartyMembers() or 0) > 0
    if not grouped then
      if this.solo then return end
      this.solo = true
    else
      this.solo = nil
    end
    local anyUp
    -- (22 Dec 2026) a frame with no bar up is asked "casting?" every third pass (5 times a second), a few per pass
    this.turn = math.mod((this.turn or 0) + 1, 3)
    for i, f in ipairs(pfUI.uf.frames or {}) do
      -- (a bar still up is ticked to hide it; otherwise only frames that can be seen)
      if f.label and ((f.octoCast and f.octoCast:IsShown())
        or ((UO.castEvents or math.mod(i, 3) == this.turn) and CastOn(f) and f:IsVisible())) then
        pcall(UO.CastTick, f)
        if f.octoCast and f.octoCast:IsShown() then anyUp = true end
      end
    end
    -- (ClassicAPI) once a group member's cast event has come, nobody casting = one look a second; an event wakes it
    if not anyUp and UO.castEvents then this.t = GetTime() + 1 end
  end)
  if libclient and libclient.On then
    for _, e in ipairs({ "UNIT_SPELLCAST_START", "UNIT_SPELLCAST_CHANNEL_START", "UNIT_SPELLCAST_STOP",
        "UNIT_SPELLCAST_CHANNEL_STOP", "UNIT_SPELLCAST_INTERRUPTED", "UNIT_SPELLCAST_FAILED", "UNIT_SPELLCAST_DELAYED" }) do
      libclient.On(e, function(_, unit)
        if type(unit) ~= "string" or not (string.find(unit, "^party%d") or string.find(unit, "^raid%d")) then return end
        UO.castEvents = true
        castDriver.t = 0
      end)
    end
  end

  -- (5 Dec 2026, Simpson with EllesmereUI on Forever: "this is how i would like to have the threat percent") your threat on
  -- your target as a percent at the left of the target frame's health bar, from the server's threat list (meters' threat,
  -- pfUI.meters.threat: entries name / perc, fresh for 2 s). Red at 100 % (you have it), orange from 80 %, white below.
  -- Only in a fight; nothing when the list does not have you. C.unitframes.target.o_threatpct.
  local tp = CreateFrame("Frame")
  tp.t = 0
  UO.threatText = nil
  pfUI.api.libclient.Every(tp, .2, function()
    tp.t = tp.t - arg1
    if tp.t > 0 then return end
    tp.t = .2
    local f = _G.pfTarget
    if not (f and f.hp and f.hp.bar and f.config) then return end
    if not f.octoThreat then
      local fs = f.hp.bar:CreateFontString(nil, "OVERLAY")
      fs:SetFont(pfUI.font_unit or pfUI.font_default, math.max(9, (tonumber(C.global.font_unit_size) or 12)), "OUTLINE")
      fs:SetPoint("LEFT", f.hp.bar, "LEFT", 4, 0)
      fs:SetJustifyH("LEFT")
      f.octoThreat = fs
      UO.threatText = fs
    end
    local fs = f.octoThreat
    if f.config.o_threatpct ~= "1" or not UnitExists("target") or not UnitAffectingCombat("player") then fs:Hide() return end
    local TH = pfUI.meters and pfUI.meters.threat
    local list = TH and TH.list
    -- (the numbers are for the friend's enemy then, not for the frame's unit)
    if not list or TH.unit or GetTime() - (TH.at or 0) > 2 then fs:Hide() return end
    local me, perc = UnitName("player")
    for _, e in ipairs(list) do if e.name == me then perc = e.perc end end
    if not perc then fs:Hide() return end
    perc = math.floor(perc + .5)
    if perc >= 100 then fs:SetTextColor(1, .15, .15) elseif perc >= 80 then fs:SetTextColor(1, .6, .1) else fs:SetTextColor(1, 1, 1) end
    fs:SetText(perc .. "%")
    fs:Show()
  end)
end)
