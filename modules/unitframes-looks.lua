if UpsiUI_Skip then return end pfUI:RegisterModule("unitframes-looks", "vanilla:tbc", function ()
  -- pfUI Octo :: the Looks cards of the Unit Frames page (user, 10 Dec 2026: "add a reset back to standard frame option
  -- ... HIGH QUALITY normal frames ... with an optional player portrait available. Make sure this window is very simple",
  -- then: "all the options and art for them should be in ONE PLACE"). Pick a look, Portrait, Health bar colour. They
  -- change the frame picked at the top of the page and the ones lit under "Also change"; Reset... there undoes it.
  -- The looks: unitframes-clean.lua; the tiles are drawn by the same code as the frames.
  local OU = pfUI.octoui
  local W = OU and OU.W
  local O = OU and OU.Options
  local CL, UF = pfUI.ufClean, pfUI.ufOcto
  if not W or not O or not O.AddPage or not CL or not UF then return end

  local LK = {}
  pfUI.ufLooks = LK
  local function Say(text) DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r: " .. text) end
  local function Go(fn)
    fn(UF.Picked())
    if LK.Paint then LK.Paint() end
  end

  -- ---------------------------------------------------------------- the tiles

  local TEXTKEYS = { "hpleft", "hpcenter", "hpright", "powerleft", "powercenter", "powerright" }
  -- a little unit frame: the parts CL.Lay needs, nothing else
  local function Sample(parent)
    local f = CreateFrame("Frame", nil, parent)
    f.config = {}
    for _, n in ipairs({ "hp", "power" }) do
      local h = CreateFrame("Frame", nil, f)
      h:SetFrameLevel(f:GetFrameLevel() + 1)
      h.bar = CreateFrame("Frame", nil, h)
      h.bar:SetAllPoints(h)
      h.bar:SetFrameLevel(f:GetFrameLevel() + 2)
      h.bar.fill = h.bar:CreateTexture(nil, "ARTWORK")
      h.bar.fill:SetPoint("TOPLEFT", h.bar, "TOPLEFT", 0, 0)
      h.bar.fill:SetPoint("BOTTOMLEFT", h.bar, "BOTTOMLEFT", 0, 0)
      h.bar.empty = h.bar:CreateTexture(nil, "BORDER")
      h.bar.empty:SetAllPoints(h.bar)
      h.bar.empty:SetTexture("Interface\\Buttons\\WHITE8X8")
      f[n] = h
    end
    f.portrait = CreateFrame("Frame", nil, f)
    f.portrait:SetFrameLevel(f:GetFrameLevel() + 1)
    f.portrait.tex = f.portrait:CreateTexture(nil, "OVERLAY")
    f.portrait.model = f.portrait:CreateTexture(nil, "BACKGROUND") -- (no 3D in a tile: the same face, flat)
    f.portrait.model:Hide()
    local texts = CreateFrame("Frame", nil, f)
    texts:SetAllPoints(f)
    texts:SetFrameLevel(f:GetFrameLevel() + 9)
    for _, kind in ipairs({ "hp", "power" }) do
      for _, d in ipairs(CL.TEXTS[kind]) do
        local fs = texts:CreateFontString(nil, "OVERLAY")
        fs:SetFont(pfUI.font_unit or STANDARD_TEXT_FONT, 12, "OUTLINE")
        fs:SetJustifyH(string.find(d[2], "left") and "LEFT" or string.find(d[2], "right") and "RIGHT" or "CENTER")
        f[d[1]] = fs
      end
    end
    return f
  end
  LK.Sample = Sample

  -- the sample in a look, with the portrait and colours the picked frame has
  local TW, TH = 168, 46
  function LK.Draw(f, key)
    local u = UF.cur
    local c = C.unitframes[u] or {}
    local s = CL.Style(key)
    local side = CL.PortraitOf(u)
    local _, border = GetBorderSize("unitframes")
    local px = GetPerfectPixel()
    local g = f.config
    g.o_clean, g.portrait, g.portraitwidth, g.portraitheight = key, side, "-1", "-1"
    g.pheight, g.pspace = 10, 0
    g.height = TH - 10 - 2 * border
    for _, t in ipairs(TEXTKEYS) do g["txt" .. t] = "none" end
    g.txthpleft, g.txthpright = "name", "health"
    local face = (side == "left" or side == "right") and TH or 0
    g.width = TW + 46 - (face > 0 and face + 2 * border or 0)
    f:SetWidth(TW + 46)
    f:SetHeight(TH)

    if key == "" then
      -- pfUI's own: two outlined bars, the portrait in its own box
      CL.Off(f)

      local x = face > 0 and face + 2 * border or 0
      local l, r = side == "left" and x or 0, side == "right" and x or 0
      f.hp:ClearAllPoints()
      f.hp:SetPoint("TOPLEFT", f, "TOPLEFT", l, 0)
      f.hp:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -r, 10 + 2 * border)
      f.power:ClearAllPoints()
      f.power:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", l, 0)
      f.power:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -r, 0)
      f.power:SetHeight(10)
      f.portrait:ClearAllPoints()
      f.portrait:SetWidth(TH) f.portrait:SetHeight(TH)
      f.portrait:SetPoint(side == "right" and "TOPRIGHT" or "TOPLEFT", f, side == "right" and "TOPRIGHT" or "TOPLEFT", 0, 0)
      f.portrait.tex:ClearAllPoints()
      f.portrait.tex:SetAllPoints(f.portrait)
      for _, h in ipairs({ f.hp, f.power, f.portrait }) do
        if not h.octoLine then
          h.octoLine = h:CreateTexture(nil, "BACKGROUND")
          h.octoLine:SetTexture("Interface\\Buttons\\WHITE8X8")
          h.octoLine:SetVertexColor(0, 0, 0, 1)
          h.octoLine:SetPoint("TOPLEFT", h, "TOPLEFT", -border, border)
          h.octoLine:SetPoint("BOTTOMRIGHT", h, "BOTTOMRIGHT", border, -border)
        end
      end
      f.octoBarW, f.octoPowW = f:GetWidth() - l - r, f:GetWidth() - l - r
      f.hpLeftText:ClearAllPoints() f.hpRightText:ClearAllPoints()
      f.hpLeftText:SetPoint("LEFT", f.hp, "LEFT", 4, 0)
      f.hpRightText:SetPoint("RIGHT", f.hp, "RIGHT", -4, 0)
    else
      CL.Lay(f)
    end

    -- colours: as set on that frame
    local own = c.defcolor == "0" and c or C.unitframes
    local r, gr, b = .25, .62, .3
    if own.custom == "1" then
      r, gr, b = GetStringColor(own.customcolor or ".25,.62,.3,1")
      r, gr, b = tonumber(r) or .25, tonumber(gr) or .62, tonumber(b) or .3
    elseif own.custom ~= "2" then
      local _, class = UnitClass("player")
      local cc = RAID_CLASS_COLORS and RAID_CLASS_COLORS[class or ""]
      if cc then r, gr, b = cc.r, cc.g, cc.b end
    end
    local er, eg, eb = CL.EMPTY[1], CL.EMPTY[2], CL.EMPTY[3]
    if own.custombg == "1" then
      er, eg, eb = GetStringColor(own.custombgcolor or "0,0,0,1")
      er, eg, eb = tonumber(er) or 0, tonumber(eg) or 0, tonumber(eb) or 0
    end
    for _, d in ipairs({ { f.hp.bar, f.octoBarW, .82, r, gr, b, er, eg, eb },
                         { f.power.bar, f.octoPowW, .64, .3, .5, .95, CL.EMPTY[1], CL.EMPTY[2], CL.EMPTY[3] } }) do
      d[1].fill:SetTexture(s.bar)
      d[1].fill:SetWidth(math.max(1, (d[2] or 100) * d[3]))
      d[1].fill:SetVertexColor(d[4], d[5], d[6], 1)
      d[1].empty:SetVertexColor(d[7], d[8], d[9], 1)
    end
    f.hpLeftText:SetText((UnitName("player")))
    f.hpRightText:SetText("3.4k")

    if side == "left" or side == "right" then
      f.portrait:Show()
      local _, class = UnitClass("player")
      local co = CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[class or ""]
      if CL.PictureOf(u) == "class" and co then
        f.portrait.tex:SetTexture(pfUI.media["img:classicons"])
        f.portrait.tex:SetTexCoord(co[1], co[2], co[3], co[4])
      else
        SetPortraitTexture(f.portrait.tex, "player")
        f.portrait.tex:SetTexCoord(.1, .9, .1, .9)
      end
    else
      f.portrait:Hide()
    end
  end

  -- ---------------------------------------------------------------- the cards

  function LK.Cards(p)
    local K = W.C
    W.Card(p, "Pick a look", { icon = "Interface\\Icons\\INV_Misc_Gem_Diamond_01", tip = "Click a picture: the frame wears it at once. "
      .. "Your size, place, texts and buffs stay; painted art comes off." })
    local CH, per = 80, 5
    local CW = math.floor((W.CW - (per - 1) * 8) / per)
    local n = table.getn(CL.STYLES)
    local rows = math.ceil(n / per)
    local box = W.Row(p, rows * (CH + 6) - 6, 0, 6)
    local tiles = {}
    for i, s in ipairs(CL.STYLES) do
      local b = CreateFrame("Button", nil, box)
      b:SetWidth(CW) b:SetHeight(CH)
      b:SetPoint("TOPLEFT", box, "TOPLEFT", math.mod(i - 1, per) * (CW + 8), -math.floor((i - 1) / per) * (CH + 6))
      -- (a lighter ground than the page, like the game world behind a frame: the thin lines and shadows show)
      W.Flat(b, { .2, .225, .25 }, 1, K.cardLine)
      W.Hover(b, .05)
      b.key = s.key
      b.label = W.Font(b:CreateFontString(nil, "OVERLAY"), 12, 1, 1, 1)
      b.label:SetPoint("BOTTOM", b, "BOTTOM", 0, 6)
      b.label:SetText(s.label)
      W.Tip(b, s.label, s.look)
      b:SetScript("OnClick", function()
        local key = this.key
        Go(function(units) CL.Pick(units, key, UF.AfterLook) end)
        O:Refresh()
      end)
      tiles[i] = b
    end
    LK.tiles = tiles
    W.Buttons(p, {
      { "Same look on every frame", function()
        local key = C.unitframes[UF.cur].o_clean or ""
        local all = {}
        for _, u in ipairs(UF.UNITS) do table.insert(all, u[1]) end
        CL.Pick(all, key, UF.AfterLook)
        Say("Every frame has the look \"" .. CL.Style(key).label .. "\". Undo takes it back.")
      end, 190, "Every unit frame gets this frame's look. Their sizes, texts and portraits stay." },
      { "Undo", function()
        if CL.Undo(UF.AfterLook) then Say("The last change is undone.") else Say("Nothing to undo.") end
      end, 80, "Takes back the last look, portrait, colour or reset; click again for the one before (the last 8)." },
    })

    W.Card(p, "Portrait", { icon = "Interface\\Icons\\INV_Misc_Head_Dragon_01", tip = "None, beside the bars or on the health bar; "
      .. "a 3D model, a photo or the class icon." })
    local function Where(label, key, w, tip, on)
      return { label, function() Go(function(units) CL.Portrait(units, key, UF.AfterLook) end) end, w, tip, on = on }
    end
    local function Side() return CL.PortraitOf(UF.cur) end
    W.Buttons(p, {
      Where("No portrait", "off", 100, "Only the bars.", function() return Side() == "off" end),
      Where("Beside the bars", "out", 120, "On the outer side: left of you, your pet and your party, right of your target and focus.",
        function() return Side() == "left" or Side() == "right" end),
      Where("On the health bar", "bar", 130, "Faint, inside the health bar.", function() return Side() == "bar" end),
      { "Swap side", function() Go(function(units) CL.SwapSide(units, UF.AfterLook) end) end, 90,
        "Moves the portrait to the other side of the bars." },
    })
    local function Pic(label, key, w, tip)
      return { label, function() Go(function(units) CL.Picture(units, key, UF.AfterLook) end) end, w, tip,
        on = function() return CL.PictureOf(UF.cur) == key end }
    end
    W.Buttons(p, {
      Pic("3D model", "3d", 100, "The moving model."),
      Pic("Photo", "2d", 120, "A flat picture of the face."),
      Pic("Class icon", "class", 130, "Players show their class icon; creatures keep their face."),
    })
    local function Own() return C.unitframes[UF.cur] end
    local function Px(v) return v < 0 and "Auto" or v .. " px" end
    O.PfSld(p, "Portrait width", "Auto = as tall as the frame.", -1, 200, 1, Own, "portraitwidth", UF.ApplySoon, Px)
    O.PfSld(p, "Portrait height", "Auto = as tall as the frame.", -1, 200, 1, Own, "portraitheight", UF.ApplySoon, Px)

    W.Card(p, "Health bar colour", { icon = "Interface\\Icons\\INV_Misc_Gem_Emerald_02", tip = "Three ready-made ones. Any other colour: Bars > Colours." })
    local cols = {}
    for _, e in ipairs(CL.COLOURS) do
      local key = e.key
      table.insert(cols, { e.label, function() Go(function(units) CL.Colour(units, key, UF.AfterLook) end) end, 110, e.tip,
        on = function() return CL.ColourOf(UF.cur) == key end })
    end
    table.insert(cols, { "More colours...", function() pfUI.plates.OpenSection("ufframes", "Colours") end, 120, "Bars > Colours: any colour for health, power and the empty part." })
    W.Buttons(p, cols)

    function LK.Paint()
      if UF.sec ~= "looks" then return end
      local c = C.unitframes[UF.cur]
      local cur = c and c.o_clean or ""
      -- (a frame with painted art on it wears none of these)
      for k, off in pairs(CL.ART) do
        local v = c and c[k]
        if v and v ~= off then cur = nil end
      end
      for _, b in ipairs(tiles) do
        if not b.sample then
          b.sample = LK.Sample(b)
          b.sample:SetPoint("TOP", b, "TOP", 0, -9)
        end
        LK.Draw(b.sample, b.key)
        local on = b.key == cur
        local l = on and K.accent or K.cardLine
        b:SetBackdropBorderColor(l[1], l[2], l[3], 1)
        b.label:SetText(CL.Style(b.key).label .. (on and "  |cff55dd77(in use)|r" or ""))
      end
    end
    table.insert(p.items, { Refresh = LK.Paint })
  end

  -- the page it was for a day: links to it open the Unit Frames page
  O.ALIAS = O.ALIAS or {}
  O.ALIAS.uflooks = "ufframes"
end)
