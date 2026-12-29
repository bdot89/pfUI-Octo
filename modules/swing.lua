if UpsiUI_Skip then return end pfUI:RegisterModule("swing", "vanilla", function ()
  -- pfUI Octo :: swing timers (24 Oct 2026). User: WeaponSwingTimer "in its
  -- own category ... work the same with the same art / bars / colours".
  -- WeaponSwingTimer is GPL-3 and pfUI MIT (user's choice: built in, written
  -- fresh): its settings, defaults and colours were matched, none of its code
  -- or art used. The looks use the game's own art where it copies Blizzard
  -- (cast bar border, status bar, spark) and pfUI Octo's own (img\bars\swing-*)
  -- for the rest.
  --   your swing   main hand and off hand, blue; Heroic Strike / Cleave /
  --                Maul / Raptor Strike waiting on the next swing colour it
  --   target       your target's swing at you, red
  --   ranged       Auto Shot (hunters) and wand Shoot: the reload, white, then
  --                the half-second aim, red (moving restarts the aim)
  -- Swings: SuperWoW's UNIT_CASTEVENT (MAINHAND / OFFHAND / CAST, exact hand)
  -- when it runs, else the combat log (any line of your own white hits /
  -- misses is a swing; the hand nearest its end takes it). Parries haste the
  -- one who parried (40% of the swing, never under 20% left).
  -- Settings C.swing.<bar>.*, C.swing.look.*; options: Swing Timer.
  local ST = { bars = {}, state = {} }
  pfUI.swing = ST
  local function S(bar) return C.swing[bar] end
  local function L() return C.swing.look end
  -- colour strings read once (17 Nov 2026: the live performance window showed swing making ~480 KB a minute -
  -- GetStringColor splits the setting text into new strings, up to six times a frame)
  local colCache, colCount = {}, 0
  local function Col(str, fb)
    local key = str or fb or "1,1,1,1"
    local c = colCache[key]
    if not c then
      local r, g, b, a = GetStringColor(key)
      c = { tonumber(r) or 1, tonumber(g) or 1, tonumber(b) or 1, tonumber(a) or 1 }
      if colCount > 300 then colCache, colCount = {}, 0 end
      colCache[key] = c
      colCount = colCount + 1
    end
    return c[1], c[2], c[3], c[4]
  end

  -- ---------------------------------------------------------------- looks

  ST.BARS = {
    { key = "classic", label = "Classic", tex = "Interface\\TargetingFrame\\UI-StatusBar" },
    { key = "plain", label = "Plain", tex = "Interface\\Buttons\\WHITE8X8" },
    { key = "minimal", label = "Minimalist", tex = pfUI_DIR .. "img\\bars\\bar-minimal" },
    { key = "cdm", label = "Cooldown Manager", tex = pfUI_DIR .. "img\\bars\\swing-cdm" },
  }
  ST.BORDERS = {
    { key = "classic", label = "Classic cast bar" }, { key = "classicgold", label = "Classic cast bar (gold)" },
    { key = "cdm", label = "Double line, dark" }, { key = "cdmgrey", label = "Double line, silver" },
    { key = "blizzard", label = "Gold with diamonds" }, { key = "gold", label = "Thin gold line" },
    { key = "pixel", label = "Black pixel line" }, { key = "thick", label = "Thick black line" },
    { key = "none", label = "None" },
  }
  -- whole looks in one pick (1 Nov 2026: dennis wanted the bars "more akin to
  -- blizzards frames"; the user: "more styles ... in a tidy drop down with
  -- examples"). bar, border, spark, back opacity; the pieces stay below it.
  local IMG = pfUI_DIR .. "img\\"
  ST.STYLES = {
    { key = "modern", label = "Modern", bar = IMG .. "bars\\bar-smooth", border = "pixel", spark = "1", backalpha = ".6", height = "18", me = ".25,.62,1,1", them = ".95,.32,.28,1",
      sparkstyle = "line", shadow = "5", icon = "1" },
    { key = "slim", label = "Slim, text above", bar = "plain", border = "pixel", spark = "1", backalpha = ".55", height = "6", me = ".35,.85,.65,1", them = "1,.4,.35,1",
      sparkstyle = "line", shadow = "4", namepos = "above", timepos = "above" },
    { key = "bevel", label = "Bevel and gold", bar = IMG .. "bars\\bar-bevel", border = "gold", spark = "1", backalpha = ".65", height = "16", me = ".85,.45,.12,1", them = ".7,.12,.12,1",
      shadow = "5", icon = "1" },
    { key = "textured", label = "Full texture", bar = IMG .. "bars\\bar-diagonal", border = "thick", spark = "0", backalpha = ".9", height = "20", me = ".5,.75,.25,1", them = ".85,.25,.2,1",
      backtex = "1", backcolor = ".2,.2,.22,1", shadow = "4" },
    { key = "blizzard", label = "Blizzard cast bar", bar = "classic", border = "classic", spark = "1", backalpha = ".6", height = "14", me = "1,.7,0,1", them = ".8,.1,.1,1" },
    { key = "blizzgold", label = "Blizzard gold", bar = "classic", border = "classicgold", spark = "1", backalpha = ".6", height = "14", me = "1,.82,0,1", them = ".85,.25,.1,1" },
    { key = "blizzswing", label = "Blizzard swing timer", bar = "classic", border = "blizzard", spark = "1", backalpha = ".5", height = "12", me = ".2,.35,1,1", them = ".8,.1,.1,1" },
    { key = "cdm", label = "Cooldown Manager", bar = "cdm", border = "cdm", spark = "1", backalpha = ".5", height = "12", me = ".25,.55,1,1", them = ".9,.2,.2,1" },
    { key = "pfui", label = "UpsiUI", bar = IMG .. "bar", border = "pixel", spark = "1", backalpha = ".4", height = "16", me = ".2,1,.8,1", them = "1,.3,.3,1" },
    { key = "elvui", label = "ElvUI", bar = IMG .. "bar_elvui", border = "pixel", spark = "0", backalpha = ".35", height = "18", me = ".4,.6,.9,1", them = ".9,.3,.3,1" },
    { key = "tukui", label = "Tukui", bar = IMG .. "bar_tukui", border = "pixel", spark = "0", backalpha = ".35", height = "10", me = ".8,.8,.8,1", them = ".75,.2,.2,1" },
    { key = "smooth", label = "Smooth", bar = IMG .. "bars\\bar-smooth", border = "cdmgrey", spark = "1", backalpha = ".45", height = "14", me = ".3,.6,1,1", them = "1,.4,.4,1" },
    { key = "steel", label = "Steel", bar = IMG .. "bars\\bar-steel", border = "classic", spark = "1", backalpha = ".55", height = "14", me = ".7,.75,.82,1", them = ".7,.3,.3,1" },
    { key = "gradient", label = "Gradient", bar = IMG .. "bar_gradient", border = "pixel", spark = "1", backalpha = ".4", height = "16", me = ".6,.3,1,1", them = "1,.5,.1,1" },
    { key = "striped", label = "Striped", bar = IMG .. "bar_striped", border = "pixel", spark = "0", backalpha = ".4", height = "16", me = "1,.8,.2,1", them = ".9,.2,.2,1" },
    { key = "pill", label = "Pill", bar = IMG .. "bars\\bar-pill", border = "none", spark = "0", backalpha = ".3", height = "8", me = ".2,.9,.5,1", them = "1,.35,.35,1" },
    { key = "minimal", label = "Minimalist", bar = "minimal", border = "none", spark = "0", backalpha = ".25", height = "4", me = "1,1,1,1", them = "1,.3,.3,1" },
    { key = "flat", label = "Flat", bar = "plain", border = "pixel", spark = "0", backalpha = ".3", height = "12", me = ".25,.5,.9,1", them = ".85,.25,.25,1" },
  }
  -- the style the look is now, or nil (changed by hand)
  function ST.CurrentStyle()
    local l = L()
    for _, s in ipairs(ST.STYLES) do
      if l.bar == s.bar and l.border == s.border and l.spark == s.spark and tonumber(l.backalpha) == tonumber(s.backalpha) then
        return s.key
      end
    end
  end
  function ST.ApplyStyle(key)
    for _, s in ipairs(ST.STYLES) do
      if s.key == key then
        local l = L()
        l.bar, l.border, l.spark, l.backalpha = s.bar, s.border, s.spark, s.backalpha
        l.sparkstyle, l.shadow = s.sparkstyle or "soft", s.shadow or "3"
        l.backtex, l.backcolor = s.backtex or "0", s.backcolor or "0,0,0,1"
        l.borderown, l.bordersize = "0", "0"
        -- (height and colours too: a texture alone hardly shows on a thin bar)
        for _, b in ipairs({ "player", "target", "ranged", "cast" }) do
          local o = C.swing[b]
          if o then
            o.height = s.height or o.height
            -- (a bar's own texture or border would hide the style)
            o.tex, o.border = "", ""
            o.icon, o.namepos, o.timepos = s.icon or "0", s.namepos or "left", s.timepos or "right"
          end
        end
        if C.swing.player and s.me then C.swing.player.maincolor, C.swing.player.offcolor = s.me, s.me end
        if C.swing.target and s.them then C.swing.target.maincolor, C.swing.target.offcolor = s.them, s.them end
        if ST.ApplyLayout then ST.ApplyLayout() end
        return true
      end
    end
  end

  function ST.BarTexture(k)
    k = k or L().bar
    for _, b in ipairs(ST.BARS) do if b.key == k then return b.tex end end
    -- (any of pfUI's bar textures can be picked too)
    return (k and k ~= "") and k or ST.BARS[1].tex
  end
  local SPARK = "Interface\\CastingBar\\UI-CastingBar-Spark"
  local CASTBORDER = "Interface\\CastingBar\\UI-CastingBar-Border"
  local ART = pfUI_DIR .. "img\\bars\\"

  -- ---------------------------------------------------------------- drawing
  -- (22 Dec 2026, user: "look at the edges of the bars also the shadowing ... make it all perfect pixel" and "should be
  -- full control") Everything is placed in whole screen pixels: the borders are rings of plain lines (the corner pixel
  -- left out = a round corner), no stretched picture; the shadow is its own soft frame behind; the fill grows pixel by
  -- pixel and nothing is touched while the same pixel is still the right one.
  local WHITE = "Interface\\Buttons\\WHITE8X8"
  -- line = the coloured line's pixels, outer / inner = a black pixel outside / inside it, cut = round corner
  ST.RINGS = {
    cdm = { line = 1, r = .26, g = .27, b = .30, outer = 1, inner = 1, cut = 1 },
    cdmgrey = { line = 1, r = .56, g = .57, b = .60, outer = 1, inner = 1, cut = 1 },
    blizzard = { line = 2, r = .85, g = .7, b = .35, outer = 1, inner = 1, cut = 1, diamonds = true },
    gold = { line = 1, r = .95, g = .76, b = .33, outer = 1, inner = 1, cut = 0 },
    pixel = { line = 1, r = 0, g = 0, b = 0, cut = 0 },
    thick = { line = 2, r = 0, g = 0, b = 0, cut = 1 },
    none = { line = 0 },
  }

  -- a bar's look: its own texture and border when it has them, everything else shared
  local looks = {}
  setmetatable(looks, { __mode = "k" })
  function ST.LookOf(set, src)
    src = src or L()
    local lk = looks[set] or {}
    looks[set] = lk
    local tex = (set.tex and set.tex ~= "") and set.tex or src.bar
    lk.tex = ST.BarTexture(tex)
    lk.border = (set.border and set.border ~= "") and set.border or src.border or "cdm"
    lk.borderown = src.borderown == "1"
    lk.br, lk.bg, lk.bb, lk.ba = Col(src.bordercolor, "0,0,0,1")
    lk.bordersize = tonumber(src.bordersize) or 0
    lk.shadow = tonumber(src.shadow) or 0
    lk.shadowalpha = tonumber(src.shadowalpha) or .6
    lk.kr, lk.kg, lk.kb = Col(src.backcolor, "0,0,0,1")
    lk.backalpha = tonumber(src.backalpha) or .5
    lk.backtex = src.backtex == "1"
    lk.spark = src.spark == "1"
    lk.sparkline = src.sparkstyle == "line"
    lk.sparksize = tonumber(src.sparksize) or 1
    lk.sr, lk.sg, lk.sb, lk.sa = Col(src.sparkcolor, "1,1,1,1")
    lk.flash = src.flash == "1"
    lk.soon = tonumber(src.soon) or 0
    lk.or1, lk.og1, lk.ob1, lk.oa1 = Col(src.sooncolor, "1,.85,.2,1")
    lk.font = (src.font and src.font ~= "") and src.font or nil
    lk.outline = src.outline or "OUTLINE"
    lk.timefmt = src.timefmt or "1"
    lk.gap = tonumber(src.gap) or 4
    lk.icon = set.icon == "1"
    lk.left = set.dir == "left"
    lk.namepos, lk.timepos = set.namepos or "left", set.timepos or "right"
    lk.tr, lk.tg, lk.tb, lk.ta = Col(set.textcolor, "1,1,1,1")
    return lk
  end

  -- one screen pixel in this frame's own units
  local function Pixel(f)
    local s = f.GetEffectiveScale and f:GetEffectiveScale()
    return s and pfUI.api.ScreenPixel(s) or 1
  end
  ST.Pixel = Pixel
  local function Snap(v, px, least)
    return math.max(least or 0, math.floor((v or 0) / px + .5)) * px
  end

  -- a frame of four lines round a bar; the lines are made when a border first has them
  local function Ring(p)
    return { on = p }
  end
  -- dist = how far its outer edge lies outside the bar, size = its thickness (both in pixels)
  local function PutRing(q, p, px, dist, size, cut, r, g, b, a)
    if size <= 0 then for i = 1, 4 do if q[i] then q[i]:Hide() end end return end
    if not q[1] then
      for i = 1, 4 do
        q[i] = q.on:CreateTexture(nil, "OVERLAY")
        q[i]:SetTexture(WHITE)
      end
    end
    local d, s = dist * px, size * px
    local c = cut * px
    local top = cut > 0 and c or s -- (where the upright lines begin)
    for i = 1, 4 do
      q[i]:ClearAllPoints()
      q[i]:SetVertexColor(r, g, b, a or 1)
      q[i]:Show()
    end
    q[1]:SetPoint("TOPLEFT", p, "TOPLEFT", -d + c, d)
    q[1]:SetPoint("TOPRIGHT", p, "TOPRIGHT", d - c, d)
    q[1]:SetHeight(s)
    q[2]:SetPoint("BOTTOMLEFT", p, "BOTTOMLEFT", -d + c, -d)
    q[2]:SetPoint("BOTTOMRIGHT", p, "BOTTOMRIGHT", d - c, -d)
    q[2]:SetHeight(s)
    q[3]:SetPoint("TOPLEFT", p, "TOPLEFT", -d, d - top)
    q[3]:SetPoint("BOTTOMLEFT", p, "BOTTOMLEFT", -d, -d + top)
    q[3]:SetWidth(s)
    q[4]:SetPoint("TOPRIGHT", p, "TOPRIGHT", d, d - top)
    q[4]:SetPoint("BOTTOMRIGHT", p, "BOTTOMRIGHT", d, -d + top)
    q[4]:SetWidth(s)
  end

  -- one bar: shadow, back, fill, marks, spark, flash, border, icon and two texts
  local function Part(parent)
    local p = CreateFrame("Frame", nil, parent)
    p.shadow = CreateFrame("Frame", nil, p)
    p.back = p:CreateTexture(nil, "BACKGROUND")
    p.back:SetAllPoints(p)
    p.fill = p:CreateTexture(nil, "ARTWORK")
    -- marks on the bar: Multi-Shot clip zone, latency, Slam window and its
    -- GCD spark, the paladin's twist and GCD lines
    for _, k in ipairs({ "clip", "lag", "slam", "gcd", "mark1", "mark2" }) do
      p[k] = p:CreateTexture(nil, "OVERLAY")
      p[k]:SetTexture(WHITE)
      p[k]:Hide()
    end
    p.gcd:SetTexture(SPARK)
    p.gcd:SetBlendMode("ADD")
    p.spark = p:CreateTexture(nil, "OVERLAY")
    p.spark:Hide()
    p.flash = p:CreateTexture(nil, "OVERLAY")
    p.flash:SetAllPoints(p)
    p.flash:SetTexture(WHITE)
    p.flash:SetBlendMode("ADD")
    p.flash:Hide()
    p.border = CreateFrame("Frame", nil, p)
    p.border:SetAllPoints(p)
    p.inner, p.line, p.outer = Ring(p.border), Ring(p.border), Ring(p.border)
    -- the game's own cast bar border: its two ends keep their shape, only the middle stretches
    p.art = {}
    for i = 1, 3 do
      p.art[i] = p.border:CreateTexture(nil, "OVERLAY")
      p.art[i]:Hide()
    end
    p.diaL = p.border:CreateTexture(nil, "OVERLAY")
    p.diaR = p.border:CreateTexture(nil, "OVERLAY")
    p.iconback = p:CreateTexture(nil, "BACKGROUND")
    p.iconback:SetTexture(WHITE)
    p.iconback:SetVertexColor(0, 0, 0, 1)
    p.icon = p:CreateTexture(nil, "ARTWORK")
    p.icon:SetTexCoord(.08, .92, .08, .92)
    -- the texts on their own layer, over the border and the marks
    p.text = CreateFrame("Frame", nil, p)
    p.text:SetAllPoints(p)
    p.left = p.text:CreateFontString(nil, "OVERLAY")
    p.right = p.text:CreateFontString(nil, "OVERLAY")
    return p
  end

  -- a mark `secs` long ending `before` seconds before the swing's end (or a line starting there: line = true, or its
  -- width in pixels), on a part `speed` seconds long. atRight: the swing ends at the bar's right end
  local function Mark(p, tex, before, secs, speed, atRight, r, g, b, a, line, pad)
    if not speed or speed <= 0 then tex:Hide() return end
    -- (the same mark as last time, nearly always)
    if tex.m1 == before and tex.m2 == secs and tex.m3 == speed and tex.m4 == atRight and tex.m5 == r and tex.m6 == g
      and tex.m7 == b and tex.m8 == a and tex.m9 == pad and tex.lay == p.lay then
      if tex.gone then tex.gone = nil tex:Show() end
      return
    end
    tex.gone = nil
    tex.m1, tex.m2, tex.m3, tex.m4, tex.m5, tex.m6, tex.m7, tex.m8, tex.m9, tex.lay = before, secs, speed, atRight, r, g, b, a, pad, p.lay
    local px = p.px or 1
    local w = p.w or p:GetWidth() or 1
    local per = w / speed
    local width = line and (line == true and 2 or line) * px or Snap((secs or 0) * per, px, 1)
    local off = Snap(before * per, px)
    -- (a swing faster than the mark's time: nothing to show)
    if off >= w then tex:Hide() return end
    width = math.min(width, w - off)
    tex:ClearAllPoints()
    tex:SetVertexColor(r, g, b, a or 1)
    tex:SetWidth(width)
    local up = Snap(pad or 0, px)
    if atRight then
      tex:SetPoint("TOPRIGHT", p, "TOPRIGHT", -off, up)
      tex:SetPoint("BOTTOMRIGHT", p, "BOTTOMRIGHT", -off, -up)
    else
      tex:SetPoint("TOPLEFT", p, "TOPLEFT", off, up)
      tex:SetPoint("BOTTOMLEFT", p, "BOTTOMLEFT", off, -up)
    end
    tex:Show()
  end
  ST.Mark = Mark
  local function NoMark(tex)
    if not tex.gone then tex.gone = true tex:Hide() end
  end

  -- a bar frame (name) with up to two parts (main / off hand, or reload / aim)
  function ST.NewBar(name, parent)
    local f = CreateFrame("Frame", name, parent or UIParent)
    f:SetFrameStrata("MEDIUM")
    f.main = Part(f)
    -- (its second part is made when two are shown first: ST.Layout)
    return f
  end

  -- a text's place: on the bar (left, center, right), over it (above) or beside it (outside)
  local function Text(fs, p, where, name, px, ext, size)
    fs:ClearAllPoints()
    local side = name and "LEFT" or "RIGHT"
    local way = name and 1 or -1
    fs:SetWidth(0)
    if where == "above" then
      fs:SetPoint("BOTTOM" .. side, p, "TOP" .. side, 0, ext + 2 * px)
    elseif where == "outside" then
      local free = ext + 4 * px
      if name and p.iconw then free = free + p.iconw + 2 * px end
      fs:SetPoint(name and "RIGHT" or "LEFT", p, side, -way * free, 0)
      side = name and "RIGHT" or "LEFT"
    elseif where == "center" then
      side = "CENTER"
      fs:SetPoint("CENTER", p, "CENTER", 0, 0)
    else
      side = where == "right" and "RIGHT" or "LEFT"
      fs:SetPoint(side, p, side, (side == "LEFT" and 1 or -1) * (4 * px + (p.inset or 0)), 0)
      -- (a long mob name ends in "..." before it reaches the time)
      if name then
        fs:SetWidth(Snap(p.w * .72, px, 1))
        if fs.SetNonSpaceWrap then fs:SetNonSpaceWrap(false) end
      end
    end
    fs:SetJustifyH(side)
  end

  -- the look on one part. bare: the thin off hand inside the main hand's bar (no border, shadow, back or icon)
  local function Skin(p, w, h, size, lk, bare)
    local px = Pixel(p)
    w, h = Snap(w, px, 4), Snap(h, px, 2)
    p.px, p.w, p.h, p.lk = px, w, h, lk
    p.lay = (p.lay or 0) + 1
    p.n, p.cr, p.lt, p.tk = nil, nil, nil, nil
    p:SetWidth(w)
    p:SetHeight(h)
    local level = p:GetFrameLevel() or 1
    p.border:SetFrameLevel(level + 1)
    p.text:SetFrameLevel(level + 2)

    -- the empty part and the fill
    p.back:SetTexture(lk.backtex and lk.tex or WHITE)
    p.back:SetVertexColor(lk.kr, lk.kg, lk.kb, bare and 0 or lk.backalpha)
    p.fill:SetTexture(lk.tex)
    p.fill:ClearAllPoints()
    local from, to = lk.left and "RIGHT" or "LEFT", lk.left and "LEFT" or "RIGHT"
    p.fill:SetPoint("TOP" .. from, p, "TOP" .. from, 0, 0)
    p.fill:SetPoint("BOTTOM" .. from, p, "BOTTOM" .. from, 0, 0)

    -- the spark hangs on the fill's end, so it never has to be moved
    p.spark:ClearAllPoints()
    p.spark:SetVertexColor(lk.sr, lk.sg, lk.sb, lk.sa)
    if lk.sparkline then
      p.spark:SetTexture(WHITE)
      p.spark:SetBlendMode("BLEND")
      p.spark:SetWidth(Snap(2 * lk.sparksize, 1, 1) * px)
      p.spark:SetPoint("TOP" .. to, p.fill, "TOP" .. to, 0, 0)
      p.spark:SetPoint("BOTTOM" .. to, p.fill, "BOTTOM" .. to, 0, 0)
    else
      p.spark:SetTexture(SPARK)
      p.spark:SetBlendMode("ADD")
      p.spark:SetWidth(Snap(math.max(8, h * 1.3) * lk.sparksize, px, 2))
      p.spark:SetHeight(Snap(h * 2.2 * lk.sparksize, px, 2))
      p.spark:SetPoint("CENTER", p.fill, to, 0, 0)
    end

    -- border
    for i = 1, 3 do p.art[i]:Hide() end
    p.diaL:Hide()
    p.diaR:Hide()
    local classic = lk.border == "classic" or lk.border == "classicgold"
    local st = ST.RINGS[bare and "none" or lk.border] or ST.RINGS[(bare or classic) and "none" or "cdm"]
    local r, g, b, a = st.r or 0, st.g or 0, st.b or 0, 1
    if lk.borderown then r, g, b, a = lk.br, lk.bg, lk.bb, lk.ba end
    local line = st.line
    if line > 0 and lk.bordersize > 0 then line = lk.bordersize end
    local inner, outer = line > 0 and st.inner or 0, line > 0 and st.outer or 0
    PutRing(p.inner, p, px, inner, inner, 0, 0, 0, 0, 1)
    PutRing(p.line, p, px, inner + line, line, st.cut or 0, r, g, b, a)
    PutRing(p.outer, p, px, inner + line + outer, outer, st.cut or 0, 0, 0, 0, 1)
    local ext = (inner + line + outer) * px
    if classic and not bare then
      -- drawn round a bar of 195 x 13 in 256 x 64; each end is 60 of those, 29.5 of them beside the bar
      local k = h / 13
      local cap, out, ah = Snap(60 * k, px, 1), Snap(30.5 * k, px, 1), Snap(64 * k, px, 1)
      local cut = 60 / 256
      if (cap - out) * 2 > w then
        -- (a very short bar: the ends meet in the middle)
        cap = out + w / 2
        cut = math.min(.5, cap / (256 * k))
      end
      local gold = lk.border == "classicgold"
      for i = 1, 3 do
        local t = p.art[i]
        t:SetTexture(CASTBORDER)
        t:ClearAllPoints()
        t:SetHeight(ah)
        if lk.borderown then t:SetVertexColor(r, g, b, a) elseif gold then t:SetVertexColor(1, .82, .25, 1) else t:SetVertexColor(1, 1, 1, 1) end
        t:Show()
      end
      p.art[1]:SetTexCoord(0, cut, 0, 1)
      p.art[1]:SetWidth(cap)
      p.art[1]:SetPoint("LEFT", p, "LEFT", -out, 0)
      p.art[3]:SetTexCoord(1 - cut, 1, 0, 1)
      p.art[3]:SetWidth(cap)
      p.art[3]:SetPoint("RIGHT", p, "RIGHT", out, 0)
      p.art[2]:SetTexCoord(cut, 1 - cut, 0, 1)
      p.art[2]:SetPoint("LEFT", p.art[1], "RIGHT", 0, 0)
      p.art[2]:SetPoint("RIGHT", p.art[3], "LEFT", 0, 0)
      ext = Snap(5 * k, px, 1)
    end
    p.inset = 0
    if st.diamonds then
      local ds = Snap(h + 8 * px, px, 6)
      for i, d in ipairs({ p.diaL, p.diaR }) do
        d:SetTexture(ART .. "swing-diamond")
        d:SetVertexColor(1, .82, .3, 1)
        d:SetWidth(ds)
        d:SetHeight(ds)
        d:ClearAllPoints()
        d:SetPoint("CENTER", p, i == 1 and "LEFT" or "RIGHT", 0, 0)
        d:Show()
      end
      p.inset = Snap(ds * .45, px)
    end
    p.ext = ext

    -- the shadow: soft, all round, behind everything
    if lk.shadow > 0 and not bare and not classic and p.shadow.SetBackdrop then
      local s = ext + Snap(lk.shadow, px, 1)
      p.shadow:SetFrameLevel(math.max(0, level - 1))
      p.shadow:ClearAllPoints()
      p.shadow:SetPoint("TOPLEFT", p, "TOPLEFT", -s, s)
      p.shadow:SetPoint("BOTTOMRIGHT", p, "BOTTOMRIGHT", s, -s)
      p.shadow:SetBackdrop({ edgeFile = pfUI.media["img:glow2"], edgeSize = Snap(lk.shadow, px, 1) + 3 * px })
      p.shadow:SetBackdropBorderColor(0, 0, 0, lk.shadowalpha)
      p.shadow:Show()
    else
      p.shadow:Hide()
    end

    -- the icon beside the bar, as high as the bar with its border
    if lk.icon and not bare then
      local is = h + 2 * ext - 2 * px
      p.iconw = is + 2 * px
      p.icon:SetWidth(is)
      p.icon:SetHeight(is)
      p.icon:ClearAllPoints()
      p.icon:SetPoint("RIGHT", p, "LEFT", -(ext + 3 * px), 0)
      p.iconback:ClearAllPoints()
      p.iconback:SetPoint("TOPLEFT", p.icon, "TOPLEFT", -px, px)
      p.iconback:SetPoint("BOTTOMRIGHT", p.icon, "BOTTOMRIGHT", px, -px)
      p.icon:Show()
      p.iconback:Show()
    else
      p.iconw = nil
      p.icon:Hide()
      p.iconback:Hide()
    end

    -- texts: letters are whole pixels too (a size between two is blurred)
    local font = lk.font or pfUI.font_unit or pfUI.font_default
    local flags = lk.outline == "none" and "" or lk.outline
    local fsize = Snap(size, px, 6)
    for i, fs in ipairs({ p.left, p.right }) do
      fs:SetFont(font, fsize, flags)
      fs:SetTextColor(lk.tr, lk.tg, lk.tb, lk.ta)
      fs:SetShadowColor(0, 0, 0, 1)
      fs:SetShadowOffset(flags == "" and px or 0, flags == "" and -px or 0)
      Text(fs, p, i == 1 and lk.namepos or lk.timepos, i == 1, px, ext, fsize)
    end
  end
  ST.Skin = Skin

  -- the time as text: 1 = 1.4, 2 = 1.42, of = 1.4 / 2.6
  local timeCache = {}
  local function Digits(n, places)
    local k = n * 10 + places
    local v = timeCache[k]
    if not v then
      v = places == 2 and string.format("%.2f", n / 100) or string.format("%.1f", n / 10)
      if n < 3000 then timeCache[k] = v end
    end
    return v
  end

  -- one part drawn at progress (0..1), with its colour, name and the seconds left (nil = no time) of total
  local function Draw(p, prog, r, g, b, a, name, left, total, fills, t)
    local lk, w, px = p.lk, p.w, p.px
    if not lk then return end
    prog = math.max(0, math.min(1, prog or 0))
    a = a or 1
    local rest = total and total * (1 - prog)
    if lk.soon > 0 and rest and rest > 0 and rest <= lk.soon then r, g, b, a = lk.or1, lk.og1, lk.ob1, lk.oa1 end
    if p.cr ~= r or p.cg ~= g or p.cb ~= b or p.ca ~= a then
      p.cr, p.cg, p.cb, p.ca = r, g, b, a
      p.fill:SetVertexColor(r, g, b, a)
    end
    -- the fill, only when it is a pixel longer or shorter
    local n = math.floor(w * (fills and prog or 1 - prog) / px + .5)
    if n ~= p.n then
      p.n = n
      if n <= 0 then
        p.fill:SetWidth(px)
        p.fill:Hide()
      else
        local part = math.min(1, n * px / w)
        p.fill:SetWidth(n * px)
        if lk.left then p.fill:SetTexCoord(1 - part, 1, 0, 1) else p.fill:SetTexCoord(0, part, 0, 1) end
        p.fill:Show()
      end
    end
    local spark = lk.spark and prog > 0 and prog < 1 and n > 0
    if spark ~= p.sparkOn then
      p.sparkOn = spark
      if spark then p.spark:Show() else p.spark:Hide() end
    end
    -- the hit: a short flash as the bar starts again
    if lk.flash and t then
      if p.prog and p.prog > .5 and prog < p.prog - .4 then p.flashAt = t end
      if p.flashAt then
        local left1 = 1 - (t - p.flashAt) / .22
        if left1 > 0 and left1 <= 1 then
          p.flash:SetAlpha(.65 * left1)
          p.flash:Show()
        else
          p.flashAt = nil
          p.flash:Hide()
        end
      end
    elseif p.flashAt then
      p.flashAt = nil
      p.flash:Hide()
    end
    p.prog = prog
    -- (texts only when they change: setting a text lays it out again)
    name = name or ""
    if p.lt ~= name then p.lt = name p.left:SetText(name) end
    local key = -1
    if left then
      left = math.max(0, left)
      key = math.floor(left * ((lk.timefmt == "2" or lk.timefmt == "of2") and 100 or 10) + .5)
    end
    if p.tk ~= key or (key >= 0 and (lk.timefmt == "of" or lk.timefmt == "of2") and p.tt ~= total) then
      p.tk, p.tt = key, total
      if key < 0 then p.right:SetText("")
      -- (29 Dec 2026, Clank: "you dont have a chance to see your exact attack speed infight")
      elseif lk.timefmt == "of2" and total then p.right:SetText(Digits(key, 2) .. " / " .. string.format("%.2f", total))
      elseif lk.timefmt == "of" and total then p.right:SetText(Digits(key, 1) .. " / " .. string.format("%.1f", total))
      else p.right:SetText(Digits(key, lk.timefmt == "2" and 2 or 1)) end
    end
  end
  ST.Draw = Draw

  -- the bar's corner on a whole pixel, wherever the frame was dragged to
  function ST.Align(f)
    local px = f.main.px or 1
    local x, y = f:GetLeft(), f:GetTop()
    if type(x) ~= "number" or type(y) ~= "number" then return end
    if x == f.alx and y == f.aly and px == f.alp then return end
    f.alx, f.aly, f.alp = x, y, px
    f.main:ClearAllPoints()
    f.main:SetPoint("TOPLEFT", f, "TOPLEFT", math.floor(x / px + .5) * px - x, math.floor(y / px + .5) * px - y)
  end

  -- lay out a bar frame: one part, or two stacked / combined
  function ST.Layout(f, set, two, src)
    local lk = ST.LookOf(set, src)
    local px = Pixel(f)
    local w, h = Snap(tonumber(set.width) or 300, px, 4), Snap(tonumber(set.height) or 12, px, 2)
    local size = tonumber(set.fontsize) or 10
    local combined = set.combined == "1"
    f:SetWidth(w)
    f.scaled = f:GetEffectiveScale()
    Skin(f.main, w, h, size, lk)
    f.main:ClearAllPoints()
    f.main:SetPoint("TOPLEFT", f, "TOPLEFT", 0, 0)
    f.alx = nil
    if two then
      if not f.off then f.off = Part(f) end
      f.off:SetFrameLevel((f.main:GetFrameLevel() or 1) + (combined and 1 or 0))
      local oh = combined and Snap(math.max(3, h / 3), px, 2) or h
      Skin(f.off, w, oh, size, lk, combined)
      f.off:ClearAllPoints()
      if combined then
        f.off:SetPoint("BOTTOMLEFT", f.main, "BOTTOMLEFT", 0, 0)
        f:SetHeight(h)
      else
        local gap = f.main.ext * 2 + Snap(lk.gap, px)
        if lk.namepos == "above" or lk.timepos == "above" then gap = gap + Snap(size + 3, px) end
        f.off:SetPoint("TOPLEFT", f.main, "BOTTOMLEFT", 0, -gap)
        f:SetHeight(h * 2 + gap)
      end
      f.off:Show()
    else
      if f.off then f.off:Hide() end
      f:SetHeight(h)
    end
    ST.Align(f)
  end

  -- ---------------------------------------------------------------- state

  local now = GetTime
  local s = ST.state
  s.mhStart, s.ohStart, s.tgStart, s.rgStart = 0, 0, 0, 0
  s.mhSpeed, s.ohSpeed, s.tgSpeed, s.rgSpeed = 2, 2, 2, 2
  s.lastSwing = 0
  -- a wand (every class but hunters, who cannot use one): no aim, one bar
  local _, myClass = UnitClass("player")
  s.wand = myClass ~= "HUNTER"

  local function Speeds()
    local mh, oh = UnitAttackSpeed("player")
    if mh and mh > 0 then
      -- (a change of speed mid-swing keeps the part already done)
      if s.mhSpeed and s.mhSpeed > 0 and math.abs(mh - s.mhSpeed) > .01 then
        local t = now()
        local done = (t - s.mhStart) / s.mhSpeed
        if done < 1 then s.mhStart = t - done * mh end
      end
      s.mhSpeed = mh
    end
    if oh and oh > 0 then
      if s.ohSpeed and s.ohSpeed > 0 and math.abs(oh - s.ohSpeed) > .01 then
        local t = now()
        local done = (t - s.ohStart) / s.ohSpeed
        if done < 1 then s.ohStart = t - done * oh end
      end
      s.ohSpeed = oh
    end
    s.dual = (oh and oh > 0) and true or false
    if UnitRangedDamage then
      local speed = UnitRangedDamage("player")
      if speed and speed > 0 then s.rgSpeed = speed s.ranged = true else s.ranged = false end
    end
    if UnitExists("target") then
      local tmh = UnitAttackSpeed("target")
      if tmh and tmh > 0 then
        -- (22 Dec 2026: slowed or hastened in the middle of a swing, the part already done stays done)
        if s.tgSpeed and s.tgSpeed > 0 and s.tgStart > 0 and math.abs(tmh - s.tgSpeed) > .01 and s.tgOf == s.tgGUID then
          local t = now()
          local done = (t - s.tgStart) / s.tgSpeed
          if done < 1 then s.tgStart = t - done * tmh end
        end
        s.tgSpeed, s.tgOf = tmh, s.tgGUID
      end
    end
  end
  ST.Speeds = Speeds

  function ST.Swing(hand)
    local t = now()
    if hand == "off" then s.ohStart = t else s.mhStart = t s.queuedNP = nil end
    s.lastSwing = t
    -- (22 Dec 2026, "faster response") the next frame draws it and macros read it at once
    s.dirty = true
    if ST.PublishST then ST.PublishST() end
  end

  -- (20 Nov 2026, Wolfahrt: "the module does not include st variable, that I use on my macros") SP_SwingTimer /
  -- ST_Swingtimer keep the seconds left on your swing in the globals st_timer (main hand) and st_timerOff (off
  -- hand), 0 when no swing is running; macros read them (its Slam macro: if st_timer > UnitAttackSpeed"player" * 0.9).
  -- Ours fills the same two every frame - unless such an add-on is loaded: then they are its own.
  function ST.Left(hand)
    local start, speed = s.mhStart, s.mhSpeed
    if hand == "off" then start, speed = s.ohStart, s.ohSpeed end
    if not (start and speed) or start <= 0 then return 0 end
    local left = start + speed - now()
    return left > 0 and left or 0
  end
  function ST.OtherTimer()
    if type(GetNumAddOns) ~= "function" or not IsAddOnLoaded then return nil end
    for i = 1, GetNumAddOns() do
      local name = GetAddOnInfo(i)
      local n = name and string.lower(name)
      if n and (string.find(n, "^sp_swingtimer") or string.find(n, "^st_swingtimer")) and IsAddOnLoaded(name) then return name end
    end
  end
  local stvars = CreateFrame("Frame")
  stvars:RegisterEvent("PLAYER_LOGIN")
  stvars:SetScript("OnEvent", function()
    -- (every add-on is loaded by now)
    ST.stOther = ST.OtherTimer()
    if ST.stOther then this:SetScript("OnUpdate", nil) end
  end)
  -- (26 Nov 2026, Wolfahrt: "the macro conditionnals relative to swing timer does not work with PFUI Octo only. I still
  -- need to use SP_Swingtimer") the macros built in (SuperCleveRoidMacros' [swingtimer], [mhswing], the Slam / queue
  -- checks, [rangedtimer]) also read SP_SwingTimer's st_timerMax (this swing's length: Flurry and haste change it, so not
  -- UnitAttackSpeed), st_timerOffMax and the ranged pair st_timerRange (seconds left) / st_timerRangeMax. Without them
  -- they found no swing timer at all. All of them now, the same meaning as SP_SwingTimer's.
  function ST.RangedLeft()
    if not (s.rgStart and s.rgSpeed) or s.rgStart <= 0 then return 0 end
    local left = s.rgStart + s.rgSpeed - now()
    return left > 0 and left or 0
  end
  function ST.PublishST()
    if ST.stOther then return end
    _G.st_timer = ST.Left("main")
    _G.st_timerMax = s.mhSpeed or 0
    _G.st_timerOff = s.dual and ST.Left("off") or 0
    _G.st_timerOffMax = s.dual and (s.ohSpeed or 0) or 0
    if s.ranged then
      _G.st_timerRange = ST.RangedLeft()
      _G.st_timerRangeMax = s.rgSpeed or 0
    else
      _G.st_timerRange, _G.st_timerRangeMax = nil, nil
    end
  end
  -- (octo, 22 Nov 2026) 30 times a second, not every frame (and at once when a swing lands): macros read these when a key is pressed
  stvars:SetScript("OnUpdate", function()
    local t = GetTime()
    if (this.at or 0) > t then return end
    this.at = t + 1 / 30
    ST.PublishST()
  end)
  ST.PublishST()
  -- your cast with a cast time is over (13 Nov 2026). C.swing.castswing:
  --   pause   (default) the swing waited while you cast and goes on from where it was: both hands' bars
  --           move later by the time the cast took (how this server treats Slam)
  --   restart the swing starts again when the cast lands (the 1.12 rule); a cast that failed only paused it
  --   client  nothing here: ClassicAPI's PLAYER_SWING decides
  function ST.CastEnd(done)
    local c = s.casting
    if not c then return end
    s.casting = nil
    local t = now()
    s.castEnded = t
    local mode = C.swing.castswing
    if mode == "client" then return end
    local took = math.max(0, math.min(t - c.start, c.dur + .5))
    if mode == "restart" and done then
      s.mhStart, s.ohStart = t, t
    else
      s.mhStart, s.ohStart = (s.mhStart or t) + took, (s.ohStart or t) + took
    end
  end
  -- one of your own swings, seen by SuperWoW while ClassicAPI's PLAYER_SWING gives the exact time left.
  -- The swing starts now; a timer reset that came up to .4 s before it (kept in s.swPend) gives its exact
  -- end, one that comes up to .4 s after finds s.swSeen.
  function ST.SeenSwing(hand)
    local t = now()
    s.swOwn = true
    -- (nothing swings while you cast, and the cast's own hit is not a swing)
    if s.casting or (s.castEnded and t - s.castEnded < .25) then return end
    ST.Swing(hand)
    local p = s.swPend
    if p and p.hand == hand and t - p.t < .4 then
      local speed = hand == "off" and s.ohSpeed or s.mhSpeed
      if speed and speed > 0 and p.left > 0 then
        if hand == "off" then s.ohStart = p.t + p.left - speed else s.mhStart = p.t + p.left - speed end
      end
      s.swPend, s.swSeen = nil, nil
    else
      s.swSeen = { t = t, hand = hand }
    end
  end
  function ST.TargetSwing() s.tgStart = now() s.tgSeen = now() s.dirty = true end
  -- (wand: the Multi-Shot clip zone is for Auto Shot only)
  function ST.Shot(wand)
    s.rgStart = now()
    s.rgSeen = now()
    s.dirty = true
    local was = s.wand
    s.wand = (wand or myClass ~= "HUNTER") and true or false
    if was ~= s.wand and ST.ApplyLayout then ST.ApplyLayout() end
  end

  -- the swing that just happened, from the combat log: the hand nearest its end
  function ST.SwingFromLog()
    if not s.dual then ST.Swing("main") return end
    local t = now()
    local mh = (t - s.mhStart) / s.mhSpeed
    local oh = (t - s.ohStart) / s.ohSpeed
    ST.Swing(oh > mh and "off" or "main")
  end

  -- a parry hastes the one who parried: 40% of the swing off, not under 20% left
  local function Haste(startKey, speedKey)
    local t = now()
    local speed = s[speedKey]
    local left = speed - (t - s[startKey])
    if left <= 0 then return end
    local newLeft = math.max(speed * .2, left - speed * .4)
    s[startKey] = s[startKey] - (left - newLeft)
  end
  ST.Haste = Haste

  -- ---------------------------------------------------------------- queued attacks

  -- next-swing attacks, by their icon on your action bars
  ST.QUEUE = {
    ["Interface\\Icons\\Ability_Rogue_Ambush"] = "queue",       -- Heroic Strike
    ["Interface\\Icons\\Ability_Warrior_Cleave"] = "cleave",    -- Cleave
    ["Interface\\Icons\\Ability_Druid_Maul"] = "maul",          -- Maul
    ["Interface\\Icons\\Ability_MeleeDamage"] = "queue",        -- Raptor Strike
  }
  ST.QUEUE_SPELLS = { [78] = 1, [284] = 1, [285] = 1, [1608] = 1, [11564] = 1, [11565] = 1, [11566] = 1, [11567] = 1,
    [25286] = 1, [845] = 1, [7369] = 1, [11608] = 1, [11609] = 1, [20569] = 1, [6807] = 1, [6808] = 1, [6809] = 1,
    [8972] = 1, [9745] = 1, [9880] = 1, [9881] = 1, [2973] = 1, [14260] = 1, [14261] = 1, [14262] = 1, [14263] = 1,
    [14264] = 1, [14265] = 1, [14266] = 1 }
  local slots = {}
  function ST.ScanSlots()
    slots = {}
    for i = 1, 120 do
      local tex = GetActionTexture(i)
      if tex and ST.QUEUE[tex] then table.insert(slots, { i, ST.QUEUE[tex] }) end
    end
  end
  function ST.Queued()
    for _, sl in ipairs(slots) do
      if IsCurrentAction(sl[1]) then return sl[2] end
    end
    -- (nampower told: also right when the attack is only in a macro)
    local q = s.queuedNP
    if q and now() - q.t < 4 then return q.kind end
  end
  local QCLEAVE = { [845] = 1, [7369] = 1, [11608] = 1, [11609] = 1, [20569] = 1 }
  local QMAUL = { [6807] = 1, [6808] = 1, [6809] = 1, [8972] = 1, [9745] = 1, [9880] = 1, [9881] = 1 }
  function ST.QueueEvent(code, id)
    if code == 0 and ST.QUEUE_SPELLS[id or 0] then
      s.queuedNP = { t = now(), kind = QCLEAVE[id] and "cleave" or QMAUL[id] and "maul" or "queue" }
    elseif code == 1 then
      s.queuedNP = nil
    else
      return
    end
    s.queued = ST.Queued()
    s.dirty = true
  end

  -- ---------------------------------------------------------------- the real bars

  local function Mover(f, bar)
    local set = S(bar)
    f:ClearAllPoints()
    f:SetPoint("CENTER", UIParent, "CENTER", tonumber(set.x) or 0, tonumber(set.y) or 0)
    if UpdateMovable then UpdateMovable(f) end
  end

  ST.bars.player = ST.NewBar("pfSwingPlayer")
  ST.bars.target = ST.NewBar("pfSwingTarget")
  ST.bars.ranged = ST.NewBar("pfSwingRanged")
  ST.bars.cast = ST.NewBar("pfSwingCast")
  Mover(ST.bars.player, "player")
  Mover(ST.bars.target, "target")
  Mover(ST.bars.ranged, "ranged")
  Mover(ST.bars.cast, "cast")

  function ST.ApplyLayout()
    Speeds()
    ST.Layout(ST.bars.player, S("player"), s.dual and S("player").offhand == "1")
    ST.Layout(ST.bars.target, S("target"), false)
    ST.Layout(ST.bars.ranged, S("ranged"), S("ranged").onebar ~= "1" and not s.wand)
    ST.Layout(ST.bars.cast, S("cast"), false)
    ST.Icons()
    s.dirty = true
  end
  -- the icons beside the bars: your weapons, your target's face, the shot
  ST.SHOTICON = { aimed = "Interface\\Icons\\INV_Spear_07", multi = "Interface\\Icons\\Ability_UpgradeMoonGlaive" }
  function ST.Icons(b)
    b = b or ST.bars
    local none = "Interface\\Icons\\INV_Sword_04"
    if S("player").icon == "1" then
      b.player.main.icon:SetTexture(GetInventoryItemTexture("player", 16) or none)
      if b.player.off then b.player.off.icon:SetTexture(GetInventoryItemTexture("player", 17) or none) end
    end
    if S("ranged").icon == "1" then
      local tex = GetInventoryItemTexture("player", 18) or "Interface\\Icons\\INV_Weapon_Bow_02"
      b.ranged.main.icon:SetTexture(tex)
      if b.ranged.off then b.ranged.off.icon:SetTexture(tex) end
    end
    if S("target").icon == "1" then
      if SetPortraitTexture and UnitExists("target") then SetPortraitTexture(b.target.main.icon, "target")
      else b.target.main.icon:SetTexture("Interface\\Icons\\INV_Misc_Head_Dragon_01") end
    end
  end
  ST.UpdateConfig = ST.ApplyLayout

  -- how see-through a bar is: in / out of combat, fading when idle
  local function Alpha(set, idle)
    local a = s.combat and (tonumber(set.alpha) or 1) or (tonumber(set.oocalpha) or .25)
    if set.fadeidle == "1" and idle then a = math.min(a, tonumber(set.oocalpha) or .25) end
    return a
  end

  -- each frame: the three bars from the state (t = the time to draw, so the
  -- preview can run the same code on a made-up clock)
  ST.class = myClass
  local function ClassRGB(r, g, b)
    local c = RAID_CLASS_COLORS and RAID_CLASS_COLORS[myClass or ""]
    if c then return c.r, c.g, c.b end
    return r, g, b
  end
  function ST.Paint(f, bar, t, st)
    st = st or s
    local set = S(bar)
    local fills = set.fill ~= "0"
    if bar == "player" then
      local queued = st.queued
      local mhp = (t - st.mhStart) / st.mhSpeed
      local r, g, b, a = Col(set.maincolor)
      if queued == "cleave" then r, g, b, a = Col(C.swing.warrior.cleavecolor)
      elseif queued == "maul" then r, g, b, a = Col(C.swing.warrior.maulcolor)
      elseif queued then r, g, b, a = Col(C.swing.warrior.queuecolor) end
      if set.colormode == "class" and not queued then r, g, b = ClassRGB(r, g, b) end
      -- (ClassicAPI: your target out of melee reach - the bar dims)
      if st.outMelee and not st.preview then r, g, b = r * .4, g * .4, b * .4 end
      local names, times = set.lefttext == "1", set.righttext == "1"
      Draw(f.main, mhp, r, g, b, a, names and "Main hand", times and st.mhSpeed - (t - st.mhStart) or nil, st.mhSpeed, fills, t)
      -- (where the swing ends: the bar's right end, unless it runs down or the other way)
      local atRight = fills ~= (set.dir == "left")
      -- warrior: the Slam window at the swing's end and the GCD spark before it
      local wa = C.swing.warrior
      if ST.SlamShown(st) then
        if (tonumber(wa.slamdelay) or 0) > 0 then
          local sr, sg, sb, sa = Col(wa.slamcolor)
          Mark(f.main, f.main.slam, 0, tonumber(wa.slamdelay), st.mhSpeed, atRight, sr, sg, sb, sa)
        else
          NoMark(f.main.slam)
        end
        if wa.slamgcd == "1" then
          local gr, gg, gb, ga = Col(wa.gcdcolor)
          Mark(f.main, f.main.gcd, 1.5, nil, st.mhSpeed, atRight, gr, gg, gb, ga, 10, 4)
        else
          NoMark(f.main.gcd)
        end
      else
        NoMark(f.main.slam)
        NoMark(f.main.gcd)
      end
      -- paladin: the seal twist line 0.4 s before the swing, the GCD line 1.5 s before
      local pa = C.swing.paladin
      local pad = tonumber(pa.offset) or 6
      if ST.PaladinShown(st, "twist") then local r1, g1, b1, a1 = Col(pa.twistcolor) Mark(f.main, f.main.mark1, .4, nil, st.mhSpeed, atRight, r1, g1, b1, a1, true, pad)
      else NoMark(f.main.mark1) end
      if ST.PaladinShown(st, "gcd") then local r2, g2, b2, a2 = Col(pa.gcdcolor) Mark(f.main, f.main.mark2, 1.5, nil, st.mhSpeed, atRight, r2, g2, b2, a2, true, pad)
      else NoMark(f.main.mark2) end
      if f.off and f.off:IsShown() then
        local ohp = (t - st.ohStart) / st.ohSpeed
        local or2, og, ob, oa = Col(set.offcolor)
        if set.colormode == "class" then or2, og, ob = ClassRGB(or2, og, ob) end
        local both = set.combined == "1"
        Draw(f.off, ohp, or2, og, ob, oa, names and not both and "Off hand", times and not both and st.ohSpeed - (t - st.ohStart) or nil, st.ohSpeed, fills, t)
      end
      return t - (st.lastSwing or 0) > (st.mhSpeed + 1)
    elseif bar == "target" then
      local p = (t - st.tgStart) / st.tgSpeed
      local r, g, b, a = Col(set.maincolor)
      Draw(f.main, p, r, g, b, a, set.lefttext == "1" and (st.tgName or "Target"), set.righttext == "1" and st.tgSpeed - (t - st.tgStart) or nil, st.tgSpeed, fills, t)
      return t - (st.tgStart or 0) > (st.tgSpeed + 1)
    elseif bar == "ranged" then
      -- ranged: the reload (speed - 0.5) then the aim (0.5)
      local speed = st.rgSpeed
      local elapsed = t - st.rgStart
      local reload = math.max(.01, speed - .5)
      local cr, cg, cb, ca = Col(set.cooldowncolor)
      local ar, ag, ab, aa = Col(set.castcolor)
      if st.outRanged and not st.preview then cr, cg, cb, ar, ag, ab = cr * .4, cg * .4, cb * .4, ar * .4, ag * .4, ab * .4 end
      local text = set.text == "1"
      if st.wand then
        -- a wand: one bar over the whole shot time; full = the next shot is ready
        Draw(f.main, elapsed / speed, cr, cg, cb, ca, text and "Wand", text and speed - elapsed or nil, speed, fills, t)
        NoMark(f.main.clip)
        return elapsed > speed + 1
      elseif set.onebar == "1" then
        local p = elapsed / speed
        local inAim = elapsed >= reload
        Draw(f.main, p, inAim and ar or cr, inAim and ag or cg, inAim and ab or cb, inAim and aa or ca,
          text and (inAim and "Aim" or "Auto Shot"), text and speed - elapsed or nil, speed, fills, t)
      else
        Draw(f.main, elapsed / reload, cr, cg, cb, ca, text and "Reload", text and reload - elapsed or nil, reload, fills, t)
        local aim = st.aimStart and (t - st.aimStart) / .5 or (elapsed >= reload and (elapsed - reload) / .5 or 0)
        if f.off then Draw(f.off, aim, ar, ag, ab, aa, text and "Aim", nil, .5, fills, t) end
      end
      -- Multi-Shot clip zone: starting one in the last half second before
      -- the aim delays the next Auto Shot
      local cs = C.swing.cast
      -- (hunters' Auto Shot only: a wand has no Multi-Shot; the preview shows it always)
      if cs.clip == "1" and (st.preview or (ST.class == "HUNTER" and not st.wand)) then
        local kr, kg, kb, ka = Col(cs.clipcolor)
        if set.onebar == "1" then Mark(f.main, f.main.clip, .5, .5, speed, fills ~= (set.dir == "left"), kr, kg, kb, ka)
        else Mark(f.main, f.main.clip, 0, .5, reload, fills ~= (set.dir == "left"), kr, kg, kb, ka) end
      else
        NoMark(f.main.clip)
      end
      return elapsed > speed + 1
    elseif bar == "cast" then
      -- Aimed / Multi-Shot: the cast filling, with your latency at its end
      local c = st.cast
      if not c then return true end
      local p = (t - c.start) / c.dur
      local r, g, b, a = Col(set.castcolor)
      local text = set.text == "1"
      if set.icon == "1" and f.main.shot ~= c.kind then
        f.main.shot = c.kind
        f.main.icon:SetTexture(ST.SHOTICON[c.kind] or ST.SHOTICON.aimed)
      end
      Draw(f.main, p, r, g, b, a, text and c.name, text and c.dur - (t - c.start) or nil, c.dur, fills, t)
      if set.latency == "1" then
        local lag = ST.Latency()
        local lr, lg, lb, la = Col(set.latencycolor)
        Mark(f.main, f.main.lag, 0, math.min(c.dur, lag), c.dur, fills ~= (set.dir == "left"), lr, lg, lb, la)
      else
        NoMark(f.main.lag)
      end
      return false
    end
  end

  -- your latency in seconds (1.12: GetNetStats' third return)
  function ST.Latency()
    if not GetNetStats then return 0 end
    local _, _, home, world = GetNetStats()
    return ((tonumber(world) or tonumber(home) or 0)) / 1000
  end

  -- the Slam marks: warriors who know Slam, with a two-hander (or always)
  local _, playerClass = UnitClass("player")
  function ST.SlamShown(st)
    local wa = C.swing.warrior
    if wa.slam ~= "1" then return false end
    if st and st.preview then return true end
    if playerClass ~= "WARRIOR" or not s.knowsSlam then return false end
    return (not s.dual) or wa.slamonehand == "1"
  end
  function ST.PaladinShown(st, which)
    local pa = C.swing.paladin
    if (which == "twist" and pa.twist ~= "1") or (which == "gcd" and pa.gcd ~= "1") then return false end
    return (st and st.preview) or playerClass == "PALADIN"
  end
  -- does the spellbook have Slam?
  function ST.ScanSpells()
    s.knowsSlam = false
    for i = 1, 300 do
      local name = GetSpellName(i, BOOKTYPE_SPELL or "spell")
      if not name then break end
      if name == "Slam" then s.knowsSlam = true end
    end
  end

  -- the shots the cast bar shows
  ST.CASTS = { ["Aimed Shot"] = "aimed", ["Multi-Shot"] = "multi" }
  function ST.CastWanted(kind)
    return kind == "test" or (kind and C.swing.cast[kind] == "1")
  end

  -- one bar each frame (was a new function made inside OnUpdate every frame)
  local function Run(bar, show, t, testing)
    local f = ST.bars[bar]
    if not (show or testing) or S(bar).enabled ~= "1" then
      if f.on ~= false then f.on = false f:Hide() end
      return
    end
    if not f.on then f.on = true f:Show() end
    local idle = ST.Paint(f, bar, t)
    -- (a test shows at the in-combat opacity: out of combat some bars are see-through)
    local a = testing and math.max(.5, tonumber(S(bar).alpha) or 1) or Alpha(S(bar), idle)
    if f.al ~= a then f.al = a f:SetAlpha(a) end
  end

  local LCM = pfUI.api.libclient
  local ticker = CreateFrame("Frame")
  ST.ticker = ticker
  ticker:SetScript("OnUpdate", function()
    local t = now()
    -- (slot and map checks 10 times a second, not every frame - user, 31 Oct
    -- 2026: "make the game run smoother"; the bars still draw every frame)
    if (this.slow or 0) <= t then
      this.slow = t + .1
      s.queued = ST.Queued()
      -- (hidden or faded by something else: put right)
      for _, f in pairs(ST.bars) do
        f.on = f:IsShown() and true or false
        f.al = nil
      end
      s.dirty = true
      -- (dragged, or the UI scale changed: back onto whole pixels)
      for _, f in pairs(ST.bars) do
        if f:IsShown() then
          if f.scaled ~= f:GetEffectiveScale() then ST.ApplyLayout() break end
          ST.Align(f)
        end
      end
    end
    local reload = s.rgSpeed - .5
    -- moving restarts a hunter's aim. (22 Dec 2026: ClassicAPI says at once when you move; without it your place on the
    -- map is compared, and only during the aim - it was ten times a second, all the time, for every class)
    s.moving = false
    if not s.wand and s.ranged and t - s.rgStart >= reload - .2 and t - s.rgStart < s.rgSpeed then
      local m = LCM and LCM.Moving and LCM.Moving()
      if m ~= nil then s.moving = m
      elseif (s.mvAt or 0) <= t then
        s.mvAt = t + .05
        local x, y = GetPlayerMapPosition("player")
        s.moving = s.px ~= nil and t - (s.mvLast or 0) < .3 and (x ~= s.px or y ~= s.py)
        s.px, s.py, s.mvLast = x, y, t
      end
    end
    if not s.wand and s.moving and t - s.rgStart >= reload and t - s.rgStart < s.rgSpeed then s.rgStart = t - reload end
    -- layout mode: every bar shows (a made-up fight) so each can be placed
    local unlocked = pfUI.unlock and pfUI.unlock:IsShown()
    if unlocked and not (ST.testUntil and t < ST.testUntil) then
      ST.Test(3600)
      ST.testUnlock = true
    elseif not unlocked and ST.testUnlock then
      ST.testUnlock = nil
      ST.testUntil = 0
    end
    local testing = ST.testUntil and t < ST.testUntil
    -- a test over: the real weapons again (a test gives a two-hander an off hand)
    if s.wasTesting and not testing then
      Speeds()
      ST.ApplyLayout()
      s.tgSeen, s.rgSeen, s.cast = 0, 0, nil
    end
    s.wasTesting = testing
    -- (17 Nov 2026, /pfperf: 7.8 ms a second drawing bars nobody was using) nothing happening - no swing for a
    -- while, no target / ranged / cast bar, out of combat, no test: four redraws a second. A swing (its event
    -- sets lastSwing) makes the very next frame draw again.
    local calm = not testing and not s.cast and t - (s.lastSwing or 0) > (s.mhSpeed or 2) + 1
      and t - (s.tgSeen or 0) > 10 and t - (s.rgSeen or 0) > 10 and not UnitAffectingCombat("player")
    if calm then
      if (this.calmAt or 0) > t then return end
      this.calmAt = t + .25
    else
      this.calmAt = 0
      -- (26 Nov 2026, /pfperf in the raid demo: 10 ms a second at 134 fps) at most 60 redraws a second; anything that
      -- happens (s.dirty: a swing, a shot, a queued attack, your target) draws on the very next frame.
      if (this.drawAt or 0) > t and not s.dirty then return end
      this.drawAt = t + 1 / 60
    end
    -- what the client has to be asked: ten times a second and when something happened, not at every draw
    if s.dirty or calm then
      s.dirty = nil
      s.combat = UnitAffectingCombat("player")
      s.foe = UnitExists("target") and UnitCanAttack("player", "target")
      s.own = not (pfUI.blizz and pfUI.blizz.IsBlizz and pfUI.blizz.IsBlizz("swing"))
    end
    Run("player", s.own, t, testing)
    Run("target", s.foe and (s.tgSeen or 0) > 0 and t - (s.tgSeen or 0) < 10, t, testing)
    Run("ranged", s.ranged and (s.rgSeen or 0) > 0 and t - (s.rgSeen or 0) < 10, t, testing)
    -- the shot being cast (dropped a moment after it should have ended)
    if s.cast and t > s.cast.start + s.cast.dur + .3 then s.cast = nil end
    Run("cast", s.cast and ST.CastWanted(s.cast.kind), t, testing)
  end)

  -- ---------------------------------------------------------------- events

  local function Pattern(str)
    if not str then return end
    str = string.gsub(str, "([%^%$%(%)%%%.%[%]%*%+%-%?])", "%%%1")
    str = string.gsub(str, "%%%%s", "(.+)")
    return "^" .. string.gsub(str, "%%%%d", "%%d+") .. "$"
  end
  local PARRY_ME = Pattern(VSPARRYOTHERSELF)   -- "X attacks. You parry."
  local PARRY_THEM = Pattern(VSPARRYSELFOTHER)  -- "You attack. X parries."

  local _, playerGUID = UnitExists("player")
  local ev = CreateFrame("Frame")
  for _, e in ipairs({ "PLAYER_ENTERING_WORLD", "UNIT_ATTACK_SPEED", "UNIT_INVENTORY_CHANGED", "PLAYER_TARGET_CHANGED",
                       "ACTIONBAR_SLOT_CHANGED", "UNIT_CASTEVENT", "CHAT_MSG_COMBAT_SELF_HITS", "CHAT_MSG_COMBAT_SELF_MISSES",
                       "CHAT_MSG_SPELL_SELF_DAMAGE", "CHAT_MSG_COMBAT_CREATURE_VS_SELF_HITS", "CHAT_MSG_COMBAT_CREATURE_VS_SELF_MISSES",
                       "CHAT_MSG_COMBAT_HOSTILEPLAYER_HITS", "CHAT_MSG_COMBAT_HOSTILEPLAYER_MISSES", "START_AUTOREPEAT_SPELL",
                       "STOP_AUTOREPEAT_SPELL", "SPELLCAST_START", "SPELLCAST_STOP", "SPELLCAST_FAILED",
                       "SPELLCAST_INTERRUPTED", "SPELLCAST_DELAYED", "LEARNED_SPELL_IN_TAB",
                       -- nampower: an attack queued on the next swing, and every white hit with its hand
                       "SPELL_QUEUE_EVENT", "AUTO_ATTACK_SELF", "AUTO_ATTACK_OTHER" }) do
    pcall(ev.RegisterEvent, ev, e)
  end
  -- ClassicAPI (25 Oct 2026, NOT seen in game): PLAYER_SWING = each reset of
  -- one of your attack timers (arg1 = seconds to the next, arg2 = 0 main hand /
  -- 1 off hand / 2 ranged) - exact, so SuperWoW and the log stand aside for your
  -- own swings; PLAYER_SWING_RANGE_UPDATE = your target in or out of reach
  -- (arg1 = kind, arg2 = in reach, arg3 = it could tell): the bar dims
  local LC = pfUI.api.libclient
  ST.classic = LC and LC.SwingEvents and LC.SwingEvents() or nil
  if ST.classic then
    pcall(ev.RegisterEvent, ev, "PLAYER_SWING")
    pcall(ev.RegisterEvent, ev, "PLAYER_SWING_RANGE_UPDATE")
  end
  function ST.Reach()
    if not ST.classic then return end
    for _, kind in ipairs({ 0, 2 }) do
      pcall(C_SwingTimer.EnableRangeCheck, kind, true)
      -- (nil = it cannot tell: no target, no weapon - not "out of reach")
      local ok, inr = pcall(C_SwingTimer.IsTargetWithinSwingRange, kind)
      local out = (ok and inr == false) and true or false
      if kind == 0 then s.outMelee = out else s.outRanged = out end
    end
  end
  function ST.OnEvent(evt, a1, a2, a3, a4)
    if evt == "PLAYER_SWING" then
      local left, kind = tonumber(a1) or 0, tonumber(a2) or 0
      Speeds()
      local t = now()
      if kind == 2 then
        ST.Shot(myClass ~= "HUNTER")
        if s.rgSpeed and s.rgSpeed > 0 then s.rgStart = t + left - s.rgSpeed end
        s.rsw, s.cwr = true, true
      else
        s.sw, s.cw = true, true
        -- (13 Nov 2026, Bread: "the cast bar is resetting the swing timer, and it's been throwing out my slam
        -- input") a spell with a cast time (Slam) makes the client reset its attack timer, and that fires this
        -- event too: not a swing. While you cast, and a moment after, the cast decides (ST.CastEnd), unless
        -- C.swing.castswing = "client" asks for the client's word.
        -- (a cast whose end event never came stops counting half a second after it should have ended)
        if s.casting and t > s.casting.start + s.casting.dur + .5 then ST.CastEnd(true) end
        if C.swing.castswing ~= "client" and (s.casting or (s.castEnded and t - s.castEnded < .25)) then return end
        local hand = kind == 1 and "off" or "main"
        -- (16 Nov 2026, Bread: "still happening ... slam is being read as the main-hand swing") the two
        -- windows above miss a reset that comes before the cast's start event, or late after its end. So:
        --  * once SuperWoW has shown one of your own swings this session, a reset only counts with a swing
        --    seen at the same moment (ST.SeenSwing pairs them, either order); alone it is kept .4 s for one.
        --    A shorter time than the weapon's speed is a parry's haste, not a reset, and always counts.
        --  * without SuperWoW the swing is taken, but what was there is kept .3 s: a cast starting right
        --    after puts it back (SPELLCAST_START).
        if C.swing.castswing ~= "client" then
          local speed0 = hand == "off" and s.ohSpeed or s.mhSpeed
          local full = not (speed0 and speed0 > 0 and left > 0 and left < speed0 * .9)
          if s.swOwn and full then
            local seen = s.swSeen
            if not (seen and seen.hand == hand and t - seen.t < .4) then
              s.swPend = { t = t, left = left, hand = hand }
              return
            end
            s.swSeen = nil
          elseif full then
            s.swUndo = { t = t, mh = s.mhStart, oh = s.ohStart, last = s.lastSwing }
          end
        end
        ST.Swing(hand)
        -- (a parried hit can make it shorter than the weapon's speed)
        local speed = hand == "off" and s.ohSpeed or s.mhSpeed
        if speed and speed > 0 and left > 0 then
          if hand == "off" then s.ohStart = t + left - speed else s.mhStart = t + left - speed end
        end
        s.sw, s.cw = true, true
      end
      return
    end
    if evt == "PLAYER_SWING_RANGE_UPDATE" then
      local out = (a3 and not a2) and true or false
      if tonumber(a1) == 2 then s.outRanged = out elseif tonumber(a1) == 0 then s.outMelee = out end
      return
    end
    if evt == "SPELL_QUEUE_EVENT" then ST.QueueEvent(tonumber(a1), tonumber(a2)) return end
    -- nampower's white hits: the exact hand without SuperWoW or ClassicAPI (they come first when they are there)
    if evt == "AUTO_ATTACK_SELF" then
      if s.sw or s.cw then return end
      s.npw = true
      ST.Swing(bit and bit.band(tonumber(a4) or 0, 4) ~= 0 and "off" or "main")
      return
    end
    if evt == "AUTO_ATTACK_OTHER" then
      if s.tsw or not s.tgGUID or a1 ~= s.tgGUID then return end
      s.tnp = true
      ST.TargetSwing()
      return
    end
    if evt == "PLAYER_ENTERING_WORLD" then
      _, playerGUID = UnitExists("player")
      ST.Reach()
      ST.ScanSlots()
      ST.ScanSpells()
      ST.ApplyLayout()
      return
    end
    if evt == "UNIT_ATTACK_SPEED" or evt == "UNIT_INVENTORY_CHANGED" then
      if a1 == "target" and evt == "UNIT_ATTACK_SPEED" then Speeds() s.dirty = true return end
      if a1 == "player" then
        s.dirty = true
        if evt == "UNIT_INVENTORY_CHANGED" then ST.Icons() end
        local wasDual = s.dual
        Speeds()
        if wasDual ~= s.dual then ST.ApplyLayout() end
      end
      return
    end
    if evt == "PLAYER_TARGET_CHANGED" then
      local _, g = UnitExists("target")
      s.tgGUID = g
      s.tgSeen = 0
      s.tnp = nil
      Speeds()
      ST.Reach()
      s.tgName = UnitName("target")
      s.dirty = true
      if S("target").icon == "1" then ST.Icons() end
      return
    end
    if evt == "ACTIONBAR_SLOT_CHANGED" then ST.ScanSlots() return end
    if evt == "LEARNED_SPELL_IN_TAB" then ST.ScanSpells() return end
    -- your own casts: Aimed Shot and Multi-Shot for the cast bar
    if evt == "SPELLCAST_START" then
      local kind = ST.CASTS[a1 or ""]
      if kind then s.cast = { name = a1, kind = kind, start = now(), dur = math.max(.1, (tonumber(a2) or 0) / 1000) } end
      -- any spell with a cast time holds your melee swing (Slam)
      if (tonumber(a2) or 0) > 0 then
        s.casting = { start = now(), dur = tonumber(a2) / 1000 }
        -- the client's timer reset for this cast came just before this event: it was not a swing
        local u = s.swUndo
        if u and C.swing.castswing ~= "client" and now() - u.t < .3 then
          s.mhStart, s.ohStart, s.lastSwing = u.mh, u.oh, u.last
        end
        s.swUndo, s.swPend = nil, nil
      end
      return
    end
    if evt == "SPELLCAST_DELAYED" then
      if s.cast then s.cast.dur = s.cast.dur + (tonumber(a1) or 0) / 1000 end
      if s.casting then s.casting.dur = s.casting.dur + (tonumber(a1) or 0) / 1000 end
      return
    end
    if evt == "SPELLCAST_STOP" or evt == "SPELLCAST_FAILED" or evt == "SPELLCAST_INTERRUPTED" then
      s.cast = nil
      ST.CastEnd(evt == "SPELLCAST_STOP")
      return
    end
    if evt == "START_AUTOREPEAT_SPELL" then Speeds() s.rgSeen = now() return end
    -- (8 Nov 2026, user: the wand bar "stays up for a long time after you finish shooting"; then: going
    -- away at once was too soon, "it should stay for 5 seconds ... so it lasts a cycle") stopping the
    -- wand / Auto Shot keeps the bar 5 s more (the bar shows while rgSeen is under 10 s old; it was 10 s)
    if evt == "STOP_AUTOREPEAT_SPELL" then s.rgSeen = now() - 5 return end
    -- SuperWoW: the exact hand, your target's swings, shots and next-swing attacks
    if evt == "UNIT_CASTEVENT" then
      local caster, kind, id = a1, a3, a4
      if caster == playerGUID then
        -- (ClassicAPI's PLAYER_SWING tells your own swings exactly: leave them to it)
        if s.cw and (kind == "MAINHAND" or kind == "OFFHAND" or (kind == "CAST" and ST.QUEUE_SPELLS[id])) then
          -- (16 Nov 2026) a swing SuperWoW saw: the proof ClassicAPI's timer reset needs (see PLAYER_SWING)
          if C.swing.castswing ~= "client" then ST.SeenSwing(kind == "OFFHAND" and "off" or "main") end
        elseif s.cwr and kind == "CAST" and (id == 75 or id == 5019) then
        elseif kind == "MAINHAND" then ST.Swing("main") s.sw = true
        elseif kind == "OFFHAND" then ST.Swing("off") s.sw = true
        elseif kind == "CAST" and (id == 75 or id == 5019) then Speeds() ST.Shot(id == 5019) s.rsw = true
        elseif kind == "CAST" and ST.QUEUE_SPELLS[id] then ST.Swing("main") s.sw = true end
      elseif s.tgGUID and caster == s.tgGUID and (kind == "MAINHAND" or kind == "OFFHAND") then
        ST.TargetSwing() s.tsw = true
      end
      return
    end
    -- the combat log (when SuperWoW does not tell)
    local msg = a1 or ""
    if evt == "CHAT_MSG_COMBAT_SELF_HITS" or evt == "CHAT_MSG_COMBAT_SELF_MISSES" then
      if PARRY_THEM and string.find(msg, PARRY_THEM) then
        -- they parried you: their swing comes sooner
        Haste("tgStart", "tgSpeed")
      end
      if not s.sw and not s.npw then ST.SwingFromLog() end
    elseif evt == "CHAT_MSG_SPELL_SELF_DAMAGE" then
      if string.find(msg, "Auto Shot", 1, true) or string.find(msg, "^Your Shoot") then
        -- (not when SuperWoW told already: the log line comes when the shot
        -- lands, later, and restarted the bar part way - seen in game)
        if not s.rsw then Speeds() ST.Shot(string.find(msg, "^Your Shoot") ~= nil) end
      end
      for _, name in ipairs({ "Heroic Strike", "Cleave", "Maul", "Raptor Strike" }) do
        if not s.sw and string.find(msg, "^Your " .. name) then ST.Swing("main") end
      end
    else
      -- something swinging at you: your target's swing (by its name)
      if PARRY_ME and string.find(msg, PARRY_ME) then Haste("mhStart", "mhSpeed") end
      local tname = UnitName("target")
      if tname and not s.tsw and not s.tnp and string.sub(msg, 1, string.len(tname) + 1) == tname .. " " then ST.TargetSwing() end
    end
  end
  ev:SetScript("OnEvent", function() ST.OnEvent(event, arg1, arg2, arg3, arg4) end)

  -- a test: every bar runs a made-up fight for a while
  function ST.Test(secs)
    local t = now()
    ST.testUntil = t + (secs or 20)
    Speeds()
    s.mhStart, s.ohStart, s.tgStart, s.rgStart = t, t - .6, t - .3, t
    s.tgSeen, s.rgSeen, s.ranged = t, t, true
    s.tgName = "Test target"
    if not s.dual and S("player").offhand == "1" then s.dual = true s.ohSpeed = s.ohSpeed or 1.5 end
    ST.ApplyLayout()
  end
  -- (only ticks while a test runs; ST.Test wakes it)
  local test = CreateFrame("Frame")
  ST.testFrame = test
  local TestTick
  TestTick = function()
    if not ST.testUntil or now() > ST.testUntil then test:SetScript("OnUpdate", nil) return end
    local t = now()
    if t - s.mhStart >= s.mhSpeed then s.mhStart = t s.lastSwing = t end
    if s.dual and t - s.ohStart >= s.ohSpeed then s.ohStart = t end
    if t - s.tgStart >= s.tgSpeed then s.tgStart = t s.tgSeen = t end
    if t - s.rgStart >= s.rgSpeed then s.rgStart = t s.rgSeen = t end
    -- an Aimed Shot every few seconds
    if not s.cast or s.cast.kind == "test" and t > s.cast.start + s.cast.dur + 1 then
      s.cast = { name = "Aimed Shot", kind = "test", start = t, dur = 3 }
    end
  end
  local rawTest = ST.Test
  function ST.Test(secs)
    rawTest(secs)
    test:SetScript("OnUpdate", TestTick)
  end
end)
