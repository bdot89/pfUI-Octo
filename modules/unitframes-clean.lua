if UpsiUI_Skip then return end pfUI:RegisterModule("unitframes-clean", "vanilla:tbc", function ()
  -- pfUI Octo :: clean unit frame looks (user, 10 Dec 2026: "HIGH QUALITY normal frames no special colours just clean
  -- frames we can choose look at evlui ellesmere every addon out there ... with an optional player portrait").
  -- Ideas only, measured from ElvUI's defaults (1 px lines, inset power), Shadowed Unit Frames (one dark plate),
  -- EllesmereUI (text strip, round corners, shadow) and Umbra (hairline power, portrait column). No code or art of theirs.
  -- C.unitframes[unit].o_clean = "" (pfUI's own) or a key of CL.STYLES. A look never touches the frame's size, place or
  -- texts: after pfUI's UpdateConfig it lays the bars and the portrait out inside the frame it was given and draws the
  -- plates. Taking it off leaves everything as it was.
  local UO = pfUI.ufExtras
  if not pfUI.uf or not UO then return end
  local CL = {}
  pfUI.ufClean = CL

  local IMG = pfUI_DIR .. "img\\"
  local WHITE = "Interface\\Buttons\\WHITE8X8"
  local ROUND, SHADOW, CORNER = IMG .. "bars\\clean-round", IMG .. "bars\\clean-shadow", IMG .. "bars\\clean-corner"

  -- line = outline width, gap = between the bars, pad = the plate's rim, pgap = beside the portrait,
  -- power(height set, frame height) = the power bar's height here
  local function Own(ph) return ph end
  CL.STYLES = {
    { key = "", label = "Standard", look = "UpsiUI's own frame: the bars at the sizes you set, one thin line round each.",
      bar = IMG .. "bar_elvui" },
    { key = "split", label = "Split", look = "Two separate bars with a thin black line round each and a little air between them.",
      bar = IMG .. "bar_elvui", line = 1, gap = 4, pgap = 4, power = Own },
    { key = "slim", label = "Slim power", look = "One big health bar. Power is a thin line along the bottom.",
      bar = IMG .. "plates\\bar-soft", line = 1, gap = 1, pgap = 1,
      power = function(ph, h) return math.max(2, math.min(4, math.floor(h * .08 + .5))) end },
    { key = "inset", label = "Inset power", look = "The power bar lies inside the bottom of the health bar.",
      bar = IMG .. "bar_elvui", line = 1, gap = 0, pgap = 1, inset = 5,
      power = function(ph, h) return math.max(3, math.min(8, math.floor(h * .15 + .5))) end },
    { key = "strip", label = "Name strip", look = "Name and health stand in a dark strip above the bars, so nothing is written over the health bar.",
      bar = IMG .. "plates\\bar-soft", line = 1, gap = 1, pgap = 1, strip = true, power = function(ph) return math.min(ph, 8) end },
    { key = "bold", label = "Bold line", look = "One piece with a stronger black line.",
      bar = IMG .. "plates\\bar-flat", line = 2, gap = 2, pgap = 2, power = Own },
    { key = "card", label = "Card", look = "Both bars on one dark plate with a soft shadow.",
      bar = IMG .. "bars\\bar-smooth", line = 0, gap = 3, pad = 4, pgap = 3, plate = "card", power = Own },
    { key = "round", label = "Rounded", look = "The same plate with round corners, the bars rounded too.",
      bar = IMG .. "bars\\bar-smooth", line = 0, gap = 3, pad = 4, pgap = 3, plate = "round", power = Own },
    { key = "float", label = "Floating", look = "No lines at all: plain bars on a soft shadow.",
      bar = IMG .. "plates\\bar-flat", line = 0, gap = 3, pgap = 4, shadow = true, power = Own },
  }
  local BY = {}
  for _, s in ipairs(CL.STYLES) do BY[s.key] = s end
  CL.BY = BY
  function CL.Style(key) return BY[key or ""] end

  CL.PLATE = { .09, .094, .104 }    -- the dark plate
  CL.EMPTY = { .055, .058, .066 }   -- behind a bar
  CL.STRIP = { .115, .12, .132 }    -- the name strip

  -- ---------------------------------------------------------------- drawing

  -- the pieces are textures on the frames themselves, made once: f.octoC[name]
  local function Piece(f, owner, name, layer)
    f.octoC = f.octoC or {}
    local t = f.octoC[name]
    if not t then
      t = owner:CreateTexture(nil, layer)
      t:SetTexture(WHITE)
      f.octoC[name] = t
    end
    t:Show()
    return t
  end
  -- a flat box round region r, `out` bigger on every side
  local function Flat(f, owner, name, layer, r, out, c, a)
    local t = Piece(f, owner, name, layer)
    t:ClearAllPoints()
    t:SetPoint("TOPLEFT", r, "TOPLEFT", -out, out)
    t:SetPoint("BOTTOMRIGHT", r, "BOTTOMRIGHT", out, -out)
    t:SetVertexColor(c[1], c[2], c[3], a or 1)
    return t
  end
  -- the same cut in nine, so the corners keep their shape: c = the corner's size on screen
  local K = .375
  local function Nine(f, owner, name, layer, tex, r, l0, t0, r0, b0, c, col, a)
    local u = { 0, K, 1 - K, 1 }
    for i = 1, 9 do
      local cx, cy = math.mod(i - 1, 3) + 1, math.floor((i - 1) / 3) + 1
      local t = Piece(f, owner, name .. i, layer)
      t:SetTexture(tex)
      t:SetTexCoord(u[cx], u[cx + 1], u[cy], u[cy + 1])
      t:SetVertexColor(col[1], col[2], col[3], a or 1)
      t:ClearAllPoints()
      local x1 = (cx == 1 and -l0) or (cx == 2 and c - l0) or r0 - c
      local x2 = (cx == 1 and c - l0) or (cx == 2 and r0 - c) or r0
      local y1 = (cy == 1 and t0) or (cy == 2 and t0 - c) or c - b0
      local y2 = (cy == 1 and t0 - c) or (cy == 2 and c - b0) or -b0
      t:SetPoint("TOPLEFT", r, (cy == 3 and "BOTTOM" or "TOP") .. (cx == 3 and "RIGHT" or "LEFT"), x1, y1)
      t:SetPoint("BOTTOMRIGHT", r, (cy == 1 and "TOP" or "BOTTOM") .. (cx == 1 and "LEFT" or "RIGHT"), x2, y2)
    end
  end
  -- plate-coloured corners laid over a square, which make it look round
  local function Corners(f, name, r, size, c)
    for i, at in ipairs({ "TOPLEFT", "TOPRIGHT", "BOTTOMLEFT", "BOTTOMRIGHT" }) do
      local t = Piece(f, f.octoCover, name .. i, "OVERLAY")
      t:SetTexture(CORNER)
      local right, low = i == 2 or i == 4, i > 2
      t:SetTexCoord(right and 1 or 0, right and 0 or 1, low and 1 or 0, low and 0 or 1)
      t:SetWidth(size) t:SetHeight(size)
      t:ClearAllPoints()
      t:SetPoint(at, r, at, 0, 0)
      t:SetVertexColor(c[1], c[2], c[3], 1)
    end
  end

  -- pfUI's own dark boxes round the bars and the portrait, away while a look draws its own (W.Underlay, which draws
  -- them in the options preview, asks octoNoBack too)
  local function Boxes(f, on)
    for _, h in ipairs({ f.hp, f.power, f.portrait }) do
      h.octoNoBack = not on or nil
      if h.backdrop then if on then h.backdrop:Show() else h.backdrop:Hide() end end
    end
  end

  -- which frame lies over which: the covers over the bars, an inset power bar over the health bar
  function CL.Levels(f)
    if not f.octoC then return end
    local hb = f.hp.bar:GetFrameLevel() or 2
    if f.octoCover then f.octoCover:SetFrameLevel(hb + 2) end
    -- (10 Dec 2026, user's screenshot: "3d model not working" - a black square) pfUI puts the 3D model on level 1, UNDER
    -- the portrait frame's own pictures: the plate has a frame of its own, one level under the model
    local back, pt = f.octoPtBack, f.portrait
    if back then
      local model = pt.model
      local lvl = model and model.GetFrameLevel and model:GetFrameLevel() or pt:GetFrameLevel() or 1
      if lvl < 1 then
        lvl = 1
        if model and model.SetFrameLevel then model:SetFrameLevel(1) end
      end
      local strata = pt.GetFrameStrata and pt:GetFrameStrata()
      if strata then back:SetFrameStrata(strata) end
      back:SetFrameLevel(lvl - 1)
    end
    if f.octoInset then
      f.power:SetFrameLevel(hb + 3)
      f.power.bar:SetFrameLevel(hb + 4)
    elseif f.octoWasInset then
      f.octoWasInset = nil
      f.power:SetFrameLevel(f.hp:GetFrameLevel() or 1)
      f.power.bar:SetFrameLevel(hb)
    end
  end

  local TEXTS = { hp = { { "hpLeftText", "hpleft" }, { "hpRightText", "hpright" }, { "hpCenterText", "hpcenter" } },
    power = { { "powerLeftText", "powerleft" }, { "powerRightText", "powerright" }, { "powerCenterText", "powercenter" } } }
  CL.TEXTS = TEXTS
  -- pfUI's text places (with the frame's own nudges), in a box of the frame instead of on a bar
  local function TextBox(f, kind, l, t, r, b, inner)
    local c = f.config
    for _, d in ipairs(TEXTS[kind]) do
      local fs = f[d[1]]
      if fs then
        local x, y = tonumber(c["txt" .. d[2] .. "offx"]) or 0, tonumber(c["txt" .. d[2] .. "offy"]) or 0
        fs:ClearAllPoints()
        if string.find(d[2], "center") then
          fs:SetPoint("TOPLEFT", f, "TOPLEFT", l + x, y - t)
          fs:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", x - r, b + y)
        else
          fs:SetPoint("TOPLEFT", f, "TOPLEFT", l + inner + 2 * x, y - t)
          fs:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -r - inner - 2 * x, b + y)
        end
      end
    end
  end
  local function ShowTexts(f, kind, on)
    for _, d in ipairs(TEXTS[kind]) do if f[d[1]] then f[d[1]]:SetAlpha(on and 1 or 0) end end
  end

  -- the frame's height, as pfUI's UpdateFrameSize works it out
  local function FrameHeight(c)
    local _, border = GetBorderSize("unitframes")
    local h, ph = tonumber(c.height) or 30, tonumber(c.pheight) or 0
    local sp = (tonumber(c.pspace) or 0) * GetPerfectPixel()
    if sp < 0 and -sp > ph then return h end
    return h + sp + ph + 2 * border
  end

  -- ---------------------------------------------------------------- the layout

  function CL.Off(f)
    if not f.octoCleanOn then return end
    f.octoCleanOn = nil
    for _, t in pairs(f.octoC) do t:Hide() end
    f.octoWasInset, f.octoInset = f.octoInset or f.octoWasInset, nil
    Boxes(f, true)
    if f.config.portrait ~= "left" and f.config.portrait ~= "right" and f.portrait.backdrop then f.portrait.backdrop:Hide() end
    ShowTexts(f, "power", true)
    CL.Levels(f)
  end

  -- may this frame wear a look? (not with the Blizzard ring, nor in the Tukui layout, which moves the same parts)
  function CL.Can(f)
    local c = f.config
    if c.o_bz == "1" or (tonumber(c.height) or 0) <= 0 then return false end
    if C.unitframes.layout == "tukui" and (f.label == "player" or f.label == "target") and not f.octoPreview then return false end
    return true
  end

  -- f: a pfUI unit frame after its UpdateConfig, or a sample made of the same parts (CL.Sample)
  function CL.Lay(f)
    local c = f and f.config
    if not c or not f.hp or not f.power or not f.portrait then return end
    local s = BY[c.o_clean or ""]
    if not s or not s.power or not CL.Can(f) then CL.Off(f) return end
    f.octoC = f.octoC or {}
    for _, t in pairs(f.octoC) do t:Hide() end
    f.octoCleanOn = true
    f.octoCover = f.octoCover or CreateFrame("Frame", nil, f)
    f.octoCover:SetAllPoints(f)
    Boxes(f, false)

    local px = GetPerfectPixel()
    local H = FrameHeight(c)
    local W = tonumber(c.width) or 100
    local small = H < 26
    local line, gap = s.line * px, s.gap * px
    local pad = (s.pad or 0) * px
    if small then pad = math.min(pad, 2 * px) gap = math.min(gap, 2 * px) end
    local ph = tonumber(c.pheight) or 0
    local power = ph > 0 and H >= 8
    if power then ph = math.max(1, math.min(s.power(ph, H), math.floor(H * .5))) else ph = 0 end

    -- the portrait: a square at the side, as tall as the frame
    local side = (c.portrait == "left" or c.portrait == "right") and c.portrait
    local left, right, pw = 0, 0, 0
    if side then
      local own = tonumber(c.portraitwidth) or -1
      local _, border = GetBorderSize("unitframes")
      -- (the room pfUI gave it: the frame is that much wider)
      pw = own > 0 and own or H
      W = W + pw + (tonumber(c.pspace) or 0) * px + 2 * border
      local g = pw + s.pgap * px
      if side == "left" then left = g else right = g end
      local pt = f.portrait
      pt:ClearAllPoints()
      pt:SetPoint(side == "left" and "TOPLEFT" or "TOPRIGHT", f, side == "left" and "TOPLEFT" or "TOPRIGHT", 0, 0)
      pt:SetWidth(pw)
      pt:SetHeight(H)
      for _, r in ipairs({ pt.tex, pt.model }) do
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", pt, "TOPLEFT", pad, -pad)
        r:SetPoint("BOTTOMRIGHT", pt, "BOTTOMRIGHT", -pad, pad)
      end
    end

    -- the name strip (a low frame has no room for one)
    local fsize = tonumber(c.customfont == "1" and c.customfont_size or C.global.font_unit_size) or 12
    local strip = 0
    if s.strip and H >= 34 then strip = math.max(12, math.min(fsize + 4, math.floor(H * .42))) end

    -- the bars
    local top = pad + (strip > 0 and strip + gap or 0)
    local low = pad + ((power and not s.inset) and ph + gap or 0)
    f.hp:ClearAllPoints()
    f.hp:SetPoint("TOPLEFT", f, "TOPLEFT", left + pad, -top)
    f.hp:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -right - pad, low)
    local ins = s.inset and math.min(s.inset * px, H * .18) or 0
    if power then
      f.power:ClearAllPoints()
      f.power:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", left + pad + ins, pad + ins)
      f.power:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -right - pad - ins, pad + ins)
      f.power:SetHeight(ph)
    end
    f.octoWasInset = f.octoWasInset or (f.octoInset and not (s.inset and power)) or nil
    f.octoInset = s.inset and power or nil
    f.octoBarW = math.max(1, W - left - right - 2 * pad)
    f.octoPowW = math.max(1, f.octoBarW - 2 * ins)

    -- the plates: the bars' own on the bars, the big one on the frame, the portrait's on the portrait (it lies in a
    -- layer under the frame)
    local black = { 0, 0, 0 }
    for _, d in ipairs({ { f.hp, "hp", true }, { f.power, "pw", power } }) do
      if d[3] then
        if line > 0 then Flat(f, d[1], d[2] .. "line", "BACKGROUND", d[1], line, black) end
        Flat(f, d[1], d[2] .. "fill", "BORDER", d[1], 0, CL.EMPTY)
        if s.shadow and not (small and d[2] == "pw") then
          Nine(f, f, d[2] .. "sh", "BACKGROUND", SHADOW, d[1], 4 * px, 4 * px, 4 * px, 4 * px, math.min(7 * px, (d[2] == "pw" and ph or H) / 2 + 4 * px), black, .85)
        end
      end
    end
    if strip > 0 then
      local t = Flat(f, f, "strip", "ARTWORK", f, 0, CL.STRIP)
      t:ClearAllPoints()
      t:SetPoint("TOPLEFT", f, "TOPLEFT", left, 0)
      t:SetPoint("BOTTOMRIGHT", f, "TOPRIGHT", -right, -strip)
      Flat(f, f, "stripline", "BACKGROUND", t, line, black)
    end
    local function Plate(owner, r, name, l, rr)
      if s.plate == "round" then
        local rad = math.min(7 * px, H / 3)
        Nine(f, owner, name .. "ln", "BACKGROUND", ROUND, r, px - l, px, px - rr, px, rad + px, black, 1)
        Nine(f, owner, name .. "pl", "BORDER", ROUND, r, -l, 0, -rr, 0, rad, CL.PLATE, 1)
      elseif s.plate then
        Nine(f, owner, name .. "sh", "BACKGROUND", SHADOW, r, 5 * px - l, 5 * px, 5 * px - rr, 5 * px, math.min(9 * px, H / 2), black, .85)
        local t = Flat(f, owner, name .. "pl", "BORDER", r, 0, CL.PLATE)
        t:ClearAllPoints()
        t:SetPoint("TOPLEFT", r, "TOPLEFT", l, 0)
        t:SetPoint("BOTTOMRIGHT", r, "BOTTOMRIGHT", -rr, 0)
      end
    end
    Plate(f, f, "", left, right)
    if side then
      local pt = f.portrait
      local back = f.octoPtBack
      if not back then
        back = CreateFrame("Frame", nil, pt)
        back:SetAllPoints(pt)
        f.octoPtBack = back
      end
      if s.plate then
        Plate(back, pt, "pt", 0, 0)
      else
        if line > 0 then Flat(f, back, "ptline", "BACKGROUND", pt, line, black) end
        if s.shadow then Nine(f, back, "ptsh", "BACKGROUND", SHADOW, pt, 4 * px, 4 * px, 4 * px, 4 * px, 7 * px, black, .85) end
      end
      local t = Flat(f, back, "ptfill", "ARTWORK", pt, -pad, CL.EMPTY)
      t:SetVertexColor(CL.EMPTY[1], CL.EMPTY[2], CL.EMPTY[3], 1)
    end
    if s.plate == "round" then
      local cs = small and 2 * px or 3 * px
      Corners(f, "hpc", f.hp, cs, CL.PLATE)
      if power then Corners(f, "pwc", f.power, math.min(cs, ph / 2), CL.PLATE) end
      if side then Corners(f, "ptc", f.portrait.tex, cs, CL.PLATE) end
    end

    -- the texts: in the strip, or on the health bar clear of a power bar too thin to write on
    local any = false
    for _, d in ipairs(TEXTS.power) do
      local v = c["txt" .. d[2]]
      if v and v ~= "none" and v ~= "" then any = true end
    end
    local thin = power and ph < fsize - 2
    local foot = low + (f.octoInset and ins + ph or 0)
    local above = thin and any and (H - top - foot) >= (strip > 0 and fsize or 2 * fsize)
    if power then
      ShowTexts(f, "power", not thin or above)
      if above then TextBox(f, "power", left + pad, H - foot - fsize, right + pad, foot, 3 * px)
      elseif not thin then TextBox(f, "power", left + pad + ins, H - pad - ins - ph, right + pad + ins, pad + ins, 3 * px) end
    end
    if strip > 0 then TextBox(f, "hp", left, 0, right, H - strip, 3 * px)
    else TextBox(f, "hp", left + pad, top, right + pad, foot + (above and fsize or 0), 3 * px) end
    CL.Levels(f)
  end

  local Configure = UO.Configure
  UO.Configure = function(f)
    Configure(f)
    CL.Lay(f)
  end
  for _, f in ipairs(pfUI.uf.frames or {}) do CL.Lay(f) end

  -- ---------------------------------------------------------------- choosing
  -- every choice takes a list of frames ("player", "target"...), remembers what they were and changes their settings;
  -- `after(unit)` (the options page) puts them on the screen

  -- what paints over a clean frame, and its value when off
  CL.ART = { o_border = "", o_hpframe = "none", o_pwframe = "none", o_hpfill = "none", o_pwfill = "none", o_skin = "pfui",
    o_grad = "none", o_bz = "0" }
  local COLOURS = { "custom", "customcolor", "customfullhp", "customfade", "custombg", "custombgcolor", "custompbg",
    "custompbgcolor", "manacolor", "ragecolor", "energycolor", "focuscolor" }
  CL.undo = {}

  local function Unit(u) return C.unitframes[u] end
  local function Remember(units)
    local step = { units = {}, always2d = C.unitframes.always2dportrait }
    for u in pairs(CL.ALL) do
      local s = {}
      for k, v in pairs(Unit(u) or {}) do if type(v) ~= "table" then s[k] = v end end
      step.units[u] = s
    end
    table.insert(CL.undo, step)
    if table.getn(CL.undo) > 8 then table.remove(CL.undo, 1) end
  end
  CL.ALL = { player = true, target = true, ttarget = true, tttarget = true, pet = true, ptarget = true, focus = true,
    focustarget = true, group = true, grouptarget = true, grouppet = true, raid = true }
  local function Do(units, fn, after)
    Remember(units)
    for _, u in ipairs(units) do if Unit(u) then fn(Unit(u), u) end end
    for _, u in ipairs(units) do if after then after(u) end end
  end
  function CL.Undo(after)
    local step = table.remove(CL.undo)
    if not step then return end
    C.unitframes.always2dportrait = step.always2d
    for u, s in pairs(step.units) do
      local c, hit = Unit(u), nil
      for k, v in pairs(c) do if type(v) ~= "table" and s[k] == nil then c[k] = nil hit = true end end
      for k, v in pairs(s) do if c[k] ~= v then c[k] = v hit = true end end
      if hit and after then after(u) end
    end
    return true
  end

  -- a standard setting: pfUI Octo's profile, else the default
  function CL.Standard(u, key)
    local prof = pfUI_profiles and pfUI_profiles["Octo"]
    local p = prof and prof.unitframes and prof.unitframes[u]
    if p and p[key] ~= nil then return p[key] end
    local d = pfUI.configDefaults and pfUI.configDefaults.unitframes
    return d and d.s and d.s[u] and d.s[u][key]
  end
  local function NoArt(c, u)
    for k, v in pairs(CL.ART) do c[k] = v end
    if c.o_elite == "dragon" then c.o_elite = CL.Standard(u, "o_elite") or "none" end
  end
  function CL.Pick(units, key, after)
    local s = BY[key]
    if not s then return end
    Do(units, function(c, u)
      NoArt(c, u)
      c.o_clean = key
      c.bartexture, c.pbartexture = s.bar, s.bar
    end, after)
  end
  -- only the painted art off, everything else (a look too) stays
  function CL.ClearArt(units, after) Do(units, NoArt, after) end
  -- everything as on a new install, but not whether it shows, the raid grid or click casting (keep(key) says so)
  function CL.Reset(units, keep, after)
    Do(units, function(c, u)
      local d = pfUI.configDefaults and pfUI.configDefaults.unitframes
      for k in pairs(d and d.s and d.s[u] or {}) do
        local v = CL.Standard(u, k)
        if v ~= nil and type(c[k]) ~= "table" and not (keep and keep(k)) then c[k] = v end
      end
    end, after)
  end

  -- where: "off" | "out" (player left, the others right) | "left" | "right" | "bar"
  function CL.Portrait(units, where, after)
    Do(units, function(c, u)
      local w = where
      if w == "out" then w = (u == "player" or u == "group" or u == "pet") and "left" or "right" end
      c.portrait = w
      c.portraitwidth, c.portraitheight = "-1", "-1"
    end, after)
  end
  function CL.SwapSide(units, after)
    Do(units, function(c)
      if c.portrait == "left" then c.portrait = "right" elseif c.portrait == "right" then c.portrait = "left" end
    end, after)
  end
  function CL.PortraitOf(u)
    local c = Unit(u)
    return c and c.portrait or "off"
  end
  -- kind: "3d" | "2d" | "class"
  function CL.Picture(units, kind, after)
    Do(units, function(c)
      -- ("Always flat pictures" was on for every frame: it becomes each frame's own choice)
      if C.unitframes.always2dportrait == "1" and kind == "3d" then
        C.unitframes.always2dportrait = "0"
        for u in pairs(CL.ALL) do if Unit(u) then Unit(u).o_port2d = "1" end end
      end
      c.o_classport = kind == "class" and "1" or "0"
      c.o_port2d = kind == "2d" and "1" or "0"
    end, after)
  end
  function CL.PictureOf(u)
    local c = Unit(u)
    if not c then return end
    if c.o_classport == "1" then return "class" end
    return (c.o_port2d == "1" or C.unitframes.always2dportrait == "1") and "2d" or "3d"
  end

  CL.COLOURS = {
    { key = "class", label = "Class colour", custom = "0", empty = ".055,.058,.066,1",
      tip = "Players in their class colour, creatures green, yellow or red by how they feel about you." },
    { key = "green", label = "Green", custom = "1", fill = ".25,.62,.3,1", empty = ".055,.058,.066,1",
      tip = "The same calm green for everyone." },
    { key = "dark", label = "Dark", custom = "1", fill = ".19,.2,.22,1", empty = ".42,.12,.12,1",
      tip = "A dark bar; the health that is missing shows in a quiet red." },
  }
  function CL.Colour(units, key, after)
    local s
    for _, e in ipairs(CL.COLOURS) do if e.key == key then s = e end end
    if not s then return end
    Do(units, function(c)
      -- (from now on this frame's own colours: the power colours it had stay)
      if c.defcolor ~= "0" then
        for _, k in ipairs(COLOURS) do if C.unitframes[k] ~= nil then c[k] = C.unitframes[k] end end
        c.defcolor = "0"
      end
      c.custom, c.customfullhp, c.customfade = s.custom, "0", "0"
      if s.fill then c.customcolor = s.fill end
      c.custombg, c.custombgcolor = "1", s.empty
      c.custompbg, c.custompbgcolor = "1", ".055,.058,.066,1"
    end, after)
  end
  function CL.ColourOf(u)
    local c = Unit(u)
    if not c then return end
    if c.defcolor ~= "0" then c = C.unitframes end
    for _, e in ipairs(CL.COLOURS) do
      if c.custom == e.custom and (not e.fill or c.customcolor == e.fill) and c.custombgcolor == e.empty then return e.key end
    end
  end
end)
