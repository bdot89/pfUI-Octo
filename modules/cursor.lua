if UpsiUI_Skip then return end pfUI:RegisterModule("cursor", "vanilla:tbc", function ()
  -- pfUI Octo :: cursor ring + player crosshair (5 Dec 2026; Deathanu on Discord: "Is it possible for features like cursor
  -- ring and player crosshair?", user: "look how other cursor rings work in addons copy how they both work into ours").
  -- Own code; the features follow what the popular ones do (Ultimate Mouse Cursor, Cursor Options, CursorCooldown,
  -- Cursor Move Stop, Dynamic Crosshair, DART Crosshairs, Character Position Crosshair):
  --   ring: a ring that follows the mouse (class or own colour), a centre dot, the cast / channel filling the ring
  --   (channels drain), the global cooldown as an inner ring, the GCD hidden while a cast runs, a flash when a cast
  --   finishes, the ring growing when you shake the mouse (find it), hidden while you turn the camera.
  --   crosshair: a mark over your character (cross, dot, circle), coloured by your target's range (melee / spell range
  --   / too far), shown always, in combat, with a target or both. The 1.12 client cannot say where your character is on
  --   the screen, so the mark sits at the screen's middle with sliders to line it up (the camera keeps you there).
  -- Drawing: img\cursor\ringN.tga (white ring, 3 thicknesses) and segN.tga (one 5 degree piece at the top, turned with
  -- the 8-value SetTexCoord into 72 places) - 1.12 has no masks or rotation, so progress is pieces switched on in turn.
  -- Settings: C.cursor, C.crosshair; page modules\cursor-options.lua (Quality of Life > Cursor).
  pfUI.cursor = pfUI.cursor or {}
  pfUI.crosshair = pfUI.crosshair or {}
  local CR, CH = pfUI.cursor, pfUI.crosshair
  local LC = pfUI.api and pfUI.api.libclient
  local IMG = pfUI_DIR .. "img\\cursor\\"
  local SEGS = 72
  -- the ring's outer edge in the texture (44 px of 128) as a share of the frame, shown through a turned square that
  -- stays inside the texture (see Turn)
  local K = 44 * math.sqrt(2) / 128
  local H = .5 / math.sqrt(2)

  local function G() return C.cursor end
  local function X() return C.crosshair end
  local function Num(v, d) return tonumber(v) or d end
  local function Col(str, dr, dg, db, da)
    local r, g, b, a = pfUI.api.GetStringColor(str or "")
    return tonumber(r) or dr or 1, tonumber(g) or dg or 1, tonumber(b) or db or 1, tonumber(a) or da or 1
  end
  CR.Col = Col

  -- a texture turned by deg (clockwise) around its middle; only the middle square of the texture is shown, so every
  -- corner stays between 0 and 1 (the client repeats a texture past its edge)
  local function Turn(tex, deg)
    local a = math.rad(deg)
    local c, s = math.cos(a), math.sin(a)
    local function P(x, y)
      local qx, qy = x * c - y * s, x * s + y * c
      return .5 + qx * H, .5 - qy * H
    end
    local ulx, uly = P(-1, 1)
    local llx, lly = P(-1, -1)
    local urx, ury = P(1, 1)
    local lrx, lry = P(1, -1)
    tex:SetTexCoord(ulx, uly, llx, lly, urx, ury, lrx, lry)
  end
  CR.Turn = Turn

  -- ---------------------------------------------------------------- one ring (a base ring + 72 pieces + a spark)
  function CR.NewRing(parent)
    local R = { segs = {}, n = -1 }
    R.f = CreateFrame("Frame", nil, parent)
    R.f:SetPoint("CENTER", parent, "CENTER", 0, 0)
    R.base = R.f:CreateTexture(nil, "BACKGROUND")
    R.base:SetAllPoints(R.f)
    Turn(R.base, 0)
    R.spark = R.f:CreateTexture(nil, "OVERLAY")
    R.spark:SetTexture(IMG .. "dot")
    R.spark:SetBlendMode("ADD")
    R.spark:Hide()
    return R
  end

  -- radius (screen units, outer edge), thickness 1-3
  function CR.RingSize(R, radius, thick)
    thick = math.max(1, math.min(3, math.floor(Num(thick, 2))))
    local size = radius / K
    R.f:SetWidth(size) R.f:SetHeight(size)
    R.radius = radius
    if R.thick ~= thick then
      R.thick = thick
      R.base:SetTexture(IMG .. "ring" .. thick)
      for _, t in ipairs(R.segs) do t:SetTexture(IMG .. "seg" .. thick) end
    end
    -- the ring's middle line, for the spark
    local w = ({ 4.5, 7.5, 12 })[thick] / 44 * radius
    R.mid = radius - w / 2
    R.spark:SetWidth(w * 2.2) R.spark:SetHeight(w * 2.2)
  end

  function CR.RingColor(R, r, g, b, a)
    R.col = R.col or {}
    R.col[1], R.col[2], R.col[3], R.col[4] = r, g, b, a
    for _, t in ipairs(R.segs) do t:SetVertexColor(r, g, b, a) end
    R.spark:SetVertexColor(r, g, b, a)
  end

  -- (24 Dec 2026) the 72 pieces are made when the ring first fills, not at every login for a ring that is never seen
  local function Pieces(R)
    local c = R.col
    for i = 1, SEGS do
      local t = R.f:CreateTexture(nil, "ARTWORK")
      t:SetAllPoints(R.f)
      Turn(t, (i - .5) * 360 / SEGS)
      if R.thick then t:SetTexture(IMG .. "seg" .. R.thick) end
      if c then t:SetVertexColor(c[1], c[2], c[3], c[4]) end
      t:Hide()
      R.segs[i] = t
    end
  end

  -- frac 0-1 filled clockwise from the top; nil = empty
  function CR.RingFill(R, frac, spark)
    if not frac or frac <= 0 then
      if R.n ~= 0 then
        for _, t in ipairs(R.segs) do t:Hide() end
        R.n = 0
      end
      R.spark:Hide()
      return
    end
    if frac > 1 then frac = 1 end
    if not R.segs[1] then Pieces(R) end
    local exact = frac * SEGS
    local n = math.floor(exact)
    if n ~= R.n then
      for i = 1, SEGS do
        if i <= n + 1 then R.segs[i]:SetAlpha(1) R.segs[i]:Show() else R.segs[i]:Hide() end
      end
      R.n = n
    end
    if n < SEGS then R.segs[n + 1]:SetAlpha(exact - n) end
    if spark and frac < 1 then
      local a = math.rad(frac * 360)
      R.spark:ClearAllPoints()
      R.spark:SetPoint("CENTER", R.f, "CENTER", math.sin(a) * R.mid, math.cos(a) * R.mid)
      R.spark:Show()
    else
      R.spark:Hide()
    end
  end

  -- ---------------------------------------------------------------- the whole cursor look (the real one + previews)
  function CR.NewLook(parent)
    local L = {}
    L.f = CreateFrame("Frame", nil, parent)
    L.f:SetWidth(1) L.f:SetHeight(1)
    L.outer = CR.NewRing(L.f)
    L.inner = CR.NewRing(L.f)
    L.flash = L.f:CreateTexture(nil, "OVERLAY")
    L.flash:SetPoint("CENTER", L.f, "CENTER", 0, 0)
    L.flash:SetBlendMode("ADD")
    Turn(L.flash, 0)
    L.flash:Hide()
    L.dot = L.f:CreateTexture(nil, "OVERLAY")
    L.dot:SetTexture(IMG .. "dot")
    L.dot:SetPoint("CENTER", L.f, "CENTER", 0, 0)
    return L
  end

  function CR.RingRGB()
    if G().colormode == "class" then
      local _, class = UnitClass("player")
      local cc = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
      if cc then
        local _, _, _, a = Col(G().color)
        return cc.r, cc.g, cc.b, a
      end
    end
    return Col(G().color)
  end

  -- sizes and colours from the settings; scale = preview zoom
  function CR.ApplyLook(L, scale)
    scale = scale or 1
    local radius = Num(G().size, 26) * scale
    local thick = Num(G().thick, 2)
    CR.RingSize(L.outer, radius, thick)
    CR.RingSize(L.inner, radius * .68, thick)
    local r, g, b, a = CR.RingRGB()
    L.ringR, L.ringG, L.ringB, L.ringA = r, g, b, a
    L.outer.base:SetVertexColor(r, g, b, a)
    L.inner.base:SetVertexColor(r, g, b, a * .35)
    L.inner.base:Hide()
    CR.RingColor(L.outer, Col(G().castcolor))
    CR.RingColor(L.inner, Col(G().gcdcolor))
    local ds = Num(G().dotsize, 4) * scale
    L.dot:SetWidth(ds) L.dot:SetHeight(ds)
    L.dot:SetVertexColor(r, g, b, math.min(1, a + .2))
    if G().dot == "1" then L.dot:Show() else L.dot:Hide() end
    L.flash:SetTexture(IMG .. "ring" .. math.max(1, math.min(3, math.floor(thick))))
    L.flash:SetVertexColor(Col(G().castcolor))
    L.radius, L.scale = radius, scale
  end

  -- cast: 0-1 or nil; gcd: 0-1 or nil; base: show the plain ring; grow: size multiplier (shake)
  function CR.DrawLook(L, cast, gcd, base, grow)
    grow = grow or 1
    if grow ~= (L.grow or 1) then
      L.grow = grow
      CR.RingSize(L.outer, L.radius * grow, Num(G().thick, 2))
      CR.RingSize(L.inner, L.radius * .68 * grow, Num(G().thick, 2))
    end
    if base then L.outer.base:Show() else L.outer.base:Hide() end
    if G().cast == "1" and cast then CR.RingFill(L.outer, cast, true) else CR.RingFill(L.outer, nil) end
    if G().gcd == "1" and gcd then
      L.inner.base:Show()
      CR.RingFill(L.inner, gcd, true)
    else
      L.inner.base:Hide()
      CR.RingFill(L.inner, nil)
    end
  end

  -- the finish flash: grows and fades over .35 s
  function CR.FlashLook(L, t)
    if not t or t >= .35 then L.flash:Hide() return end
    local k = t / .35
    local size = L.outer.f:GetWidth() * (1 + .45 * k)
    L.flash:SetWidth(size) L.flash:SetHeight(size)
    L.flash:SetAlpha(1 - k)
    L.flash:Show()
  end

  -- ---------------------------------------------------------------- what the player is doing
  -- your cast: start, finish (seconds), channel
  function CR.Cast()
    if LC and LC.Cast then
      local name, _, s, e, chan = LC.Cast("player")
      if name and s and e and e > s then return s / 1000, e / 1000, chan and true or false end
    end
    if UnitCastingInfo then
      local name, _, _, _, s, e = UnitCastingInfo("player")
      if name and s and e and e > s then return s / 1000, e / 1000, false end
    end
    if UnitChannelInfo then
      local name, _, _, _, s, e = UnitChannelInfo("player")
      if name and s and e and e > s then return s / 1000, e / 1000, true end
    end
  end

  -- the global cooldown: any spell in the book whose whole cooldown is GCD-long (1-1.6 s); the spell that showed it
  -- last time is asked first
  CR.gcdStart, CR.gcdDur = 0, 0
  local function GcdOf(i)
    local ok, s, d = pcall(GetSpellCooldown, i, BOOKTYPE_SPELL or "spell")
    if ok and s and s > 0 and d and d > .5 and d <= 1.6 then return s, d end
  end
  -- (5 Dec 2026, user: "let it use any dlls it needs ... or classic api") the DLLs know the GCD itself:
  --   nampower GetSpellIdCooldown(id) -> gcdCategoryStartS / gcdCategoryDurationMs (any spell on the GCD will do),
  --   ClassicAPI C_Spell.GetSpellCooldown(id) -> { startTime, duration, isOnGCD } (61304 = the GCD's own spell on
  --   later clients, then our spell). The spellbook scan stays the fallback. CR.gcdSource says which answered.
  local function NpId(i)
    if not _G.GetSpellIdForName then return end
    local name = GetSpellName(i, BOOKTYPE_SPELL or "spell")
    if not name then return end
    local ok, id = pcall(_G.GetSpellIdForName, name)
    if ok and type(id) == "number" and id > 0 then return id end
  end
  -- a spell that shares the GCD, found once from the spellbook (nampower says which spells have a GCD category)
  function CR.DllProbe()
    if CR.dllProbe ~= nil then return CR.dllProbe end
    CR.dllProbe = false
    if not _G.GetSpellIdCooldown then return false end
    for i = 1, 40 do
      local id = NpId(i)
      if id then
        local ok, cd = pcall(_G.GetSpellIdCooldown, id)
        if ok and type(cd) == "table" and (tonumber(cd.gcdCategoryId) or 0) > 0 then CR.dllProbe = id break end
      end
    end
    return CR.dllProbe
  end
  local function Sane(s, d, now)
    return s and d and d > .3 and d <= 2 and s <= now + .05 and s > now - 5
  end
  function CR.FromDLL()
    local now = GetTime()
    if _G.GetSpellIdCooldown then
      local id = CR.DllProbe()
      if id then
        local ok, cd = pcall(_G.GetSpellIdCooldown, id)
        if ok and type(cd) == "table" and (tonumber(cd.gcdCategoryRemainingMs) or 0) > 0 then
          local s, d = tonumber(cd.gcdCategoryStartS), (tonumber(cd.gcdCategoryDurationMs) or 0) / 1000
          if Sane(s, d, now) then return s, d, "nampower" end
        end
      end
    end
    if C_Spell and C_Spell.GetSpellCooldown then
      local ids = { 61304 }
      if CR.probe then
        local name = GetSpellName(CR.probe, BOOKTYPE_SPELL or "spell")
        if name then table.insert(ids, name) end
      end
      for k = 1, table.getn(ids) do
        local ok, info = pcall(C_Spell.GetSpellCooldown, ids[k])
        if ok and type(info) == "table" and (k == 1 or info.isOnGCD) then
          local s, d = tonumber(info.startTime), tonumber(info.duration)
          if Sane(s, d, now) and s + d > now then return s, d, "ClassicAPI" end
        end
      end
    end
  end
  function CR.ScanGCD()
    local ds, dd, src = CR.FromDLL()
    if ds then CR.gcdStart, CR.gcdDur, CR.gcdSource = ds, dd, src return true end
    if CR.probe then
      local s, d = GcdOf(CR.probe)
      if s then CR.gcdStart, CR.gcdDur, CR.gcdSource = s, d, "spellbook" return true end
    end
    local n = 0
    for t = 1, (GetNumSpellTabs and GetNumSpellTabs() or 0) do
      local _, _, off, num = GetSpellTabInfo(t)
      n = math.max(n, (off or 0) + (num or 0))
    end
    for i = 1, math.min(n, 250) do
      local s, d = GcdOf(i)
      if s then CR.probe, CR.gcdStart, CR.gcdDur, CR.gcdSource = i, s, d, "spellbook" return true end
    end
  end
  -- anything that shows the GCD (the ring, the GCD bar in modules\gcdbar.lua) keeps the scan going
  CR.gcdUsers = CR.gcdUsers or {}
  function CR.NeedGCD()
    if G().enable == "1" and G().gcd == "1" then return true end
    for _, f in pairs(CR.gcdUsers) do if f() then return true end end
    return false
  end
  function CR.GCD(now)
    local e = CR.gcdStart + CR.gcdDur
    if CR.gcdDur > 0 and now < e then return (now - CR.gcdStart) / CR.gcdDur end
  end

  -- ---------------------------------------------------------------- the real ring
  local ring = CreateFrame("Frame", "pfCursorRing", UIParent)
  ring:SetFrameStrata("TOOLTIP")
  ring:SetWidth(1) ring:SetHeight(1)
  ring:EnableMouse(false)
  ring:Hide()
  CR.frame = ring
  CR.look = CR.NewLook(ring)
  CR.look.f:SetPoint("CENTER", ring, "CENTER", 0, 0)
  CR.shake, CR.growUntil, CR.flashAt = 0, 0, nil

  function CR.Visible(now, busy)
    if (CR.tryUntil or 0) > now then return true end
    if now < CR.growUntil then return true end
    local m = G().show
    if m == "busy" then return busy end
    if m == "combat" then return busy or (UnitAffectingCombat and UnitAffectingCombat("player")) and true or false end
    return true
  end

  ring:SetScript("OnUpdate", function()
    local now = GetTime()
    local x, y = GetCursorPosition()
    local es = UIParent:GetEffectiveScale()
    x, y = x / es, y / es
    -- shake to find: distance moved, fading over about a quarter second
    if G().shake == "1" and this.lx then
      local dt = math.max(.001, now - (this.lt or now))
      local d = math.sqrt((x - this.lx) ^ 2 + (y - this.ly) ^ 2)
      CR.shake = CR.shake * math.exp(-dt / .25) + d
      if CR.shake > 650 and now > CR.growUntil then CR.growUntil = now + .9 CR.shake = 0 end
    end
    this.lx, this.ly, this.lt = x, y, now
    this:ClearAllPoints()
    this:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x, y)

    local L = CR.look
    local cast, gcd
    local s, e, chan = CR.Cast()
    if (CR.tryUntil or 0) > now then
      -- the options' "Try it": a 2 s cast, then the GCD
      local t = 2.6 - (CR.tryUntil - now)
      if t < 2 then cast = t / 2 elseif t < 2.6 then gcd = (t - 2) / .6 end
    elseif s then
      cast = (now - s) / (e - s)
      if chan then cast = 1 - cast end
      if cast < 0 then cast = 0 end
    end
    if not ((CR.tryUntil or 0) > now) then
      gcd = CR.GCD(now)
      if gcd and cast and G().gcdcast == "1" then gcd = nil end
    end
    -- the finish flash: a normal cast that got to the end
    if CR.lastCast and not chan and not cast and CR.lastCast > .9 and G().flash == "1" then CR.flashAt = now end
    CR.lastCast = (not chan) and cast or nil

    local grow = 1
    if now < CR.growUntil then
      local k = (CR.growUntil - now) / .9
      grow = 1 + 2 * math.sin(k * math.pi / 2)
    end
    local looking = G().look == "1" and IsMouselooking and IsMouselooking()
    local show = CR.Visible(now, (cast or gcd) and true or false) and not looking
    if show then L.f:SetAlpha(1) else L.f:SetAlpha(0) end
    CR.DrawLook(L, cast, gcd, true, grow)
    if CR.flashAt then
      CR.FlashLook(L, now - CR.flashAt)
      if now - CR.flashAt > .35 then CR.flashAt = nil end
    end
  end)

  local ev = CreateFrame("Frame")
  ev:RegisterEvent("SPELL_UPDATE_COOLDOWN")
  ev:RegisterEvent("ACTIONBAR_UPDATE_COOLDOWN")
  ev:RegisterEvent("SPELLS_CHANGED")
  ev:RegisterEvent("LEARNED_SPELL_IN_TAB")
  ev:RegisterEvent("PLAYER_ENTERING_WORLD")
  ev:RegisterEvent("ACTIONBAR_SLOT_CHANGED")
  ev:SetScript("OnEvent", function()
    if event == "SPELLS_CHANGED" or event == "LEARNED_SPELL_IN_TAB" then CR.probe, CR.dllProbe = nil, nil end
    if event == "PLAYER_ENTERING_WORLD" or event == "ACTIONBAR_SLOT_CHANGED" then CH.attack = nil end
    if CR.NeedGCD() and (event == "SPELL_UPDATE_COOLDOWN" or event == "ACTIONBAR_UPDATE_COOLDOWN") then
      CR.ScanGCD()
    end
  end)

  function CR.Apply()
    CR.ApplyLook(CR.look, 1)
    CR.look.grow = nil
    if G().enable == "1" or (CR.tryUntil or 0) > GetTime() then ring:Show() else ring:Hide() end
  end

  -- the options' "Try it": shows the ring (also when off) with a pretend cast and GCD
  function CR.Try()
    CR.tryUntil = GetTime() + 2.6
    CR.Apply()
    local t = CreateFrame("Frame")
    t:SetScript("OnUpdate", function()
      if GetTime() > (CR.tryUntil or 0) then this:SetScript("OnUpdate", nil) CR.Apply() end
    end)
  end

  -- ---------------------------------------------------------------- the crosshair
  CH.SHAPES = { "cross", "crossdot", "dot", "circle", "circlecross", "circledot" }
  function CH.NewLook(parent)
    local L = { lines = {}, outs = {} }
    L.f = CreateFrame("Frame", nil, parent)
    L.f:SetWidth(1) L.f:SetHeight(1)
    for i = 1, 4 do
      L.outs[i] = L.f:CreateTexture(nil, "BORDER")
      L.outs[i]:SetTexture(0, 0, 0, 1)
      L.lines[i] = L.f:CreateTexture(nil, "ARTWORK")
      L.lines[i]:SetTexture(1, 1, 1, 1)
    end
    L.dotout = L.f:CreateTexture(nil, "BORDER")
    L.dotout:SetTexture(IMG .. "dot")
    L.dotout:SetVertexColor(0, 0, 0, 1)
    L.dot = L.f:CreateTexture(nil, "ARTWORK")
    L.dot:SetTexture(IMG .. "dot")
    L.ringout = L.f:CreateTexture(nil, "BORDER")
    L.ring = L.f:CreateTexture(nil, "ARTWORK")
    Turn(L.ring, 0) Turn(L.ringout, 0)
    L.ringout:SetVertexColor(0, 0, 0, 1)
    return L
  end

  function CH.ApplyLook(L, scale)
    scale = scale or 1
    local shape = X().shape or "cross"
    local size = Num(X().size, 22) * scale
    local th = math.max(1, Num(X().thick, 2) * scale)
    local gap = Num(X().gap, 5) * scale
    local outline = X().outline == "1"
    local o = outline and math.max(1, scale) or 0
    local lines = shape == "cross" or shape == "crossdot" or shape == "circlecross"
    local half = size / 2
    local len = math.max(1, half - gap)
    -- up, down, left, right
    local spots = { { 0, gap + len / 2, th, len }, { 0, -(gap + len / 2), th, len }, { -(gap + len / 2), 0, len, th }, { gap + len / 2, 0, len, th } }
    for i = 1, 4 do
      local sp = spots[i]
      local ln, ou = L.lines[i], L.outs[i]
      ln:ClearAllPoints() ou:ClearAllPoints()
      ln:SetPoint("CENTER", L.f, "CENTER", sp[1], sp[2])
      ou:SetPoint("CENTER", L.f, "CENTER", sp[1], sp[2])
      ln:SetWidth(sp[3]) ln:SetHeight(sp[4])
      ou:SetWidth(sp[3] + o * 2) ou:SetHeight(sp[4] + o * 2)
      if lines then ln:Show() else ln:Hide() end
      if lines and outline then ou:Show() else ou:Hide() end
    end
    local hasDot = shape == "dot" or shape == "crossdot" or shape == "circledot"
    local ds = (shape == "dot" and math.max(4, size * .35) or math.max(3, th * 2))
    L.dot:SetWidth(ds) L.dot:SetHeight(ds)
    L.dotout:SetWidth(ds + o * 2 + 1) L.dotout:SetHeight(ds + o * 2 + 1)
    L.dot:SetPoint("CENTER", L.f, "CENTER", 0, 0)
    L.dotout:SetPoint("CENTER", L.f, "CENTER", 0, 0)
    if hasDot then L.dot:Show() else L.dot:Hide() end
    if hasDot and outline then L.dotout:Show() else L.dotout:Hide() end
    local hasRing = shape == "circle" or shape == "circlecross" or shape == "circledot"
    local rt = th <= 1.5 and 1 or (th <= 3 and 2 or 3)
    local rs = half / K
    L.ring:SetTexture(IMG .. "ring" .. rt)
    L.ringout:SetTexture(IMG .. "ring" .. math.min(3, rt + 1))
    L.ring:SetWidth(rs) L.ring:SetHeight(rs)
    L.ringout:SetWidth(rs * (half + o) / half) L.ringout:SetHeight(rs * (half + o) / half)
    L.ring:SetPoint("CENTER", L.f, "CENTER", 0, 0)
    L.ringout:SetPoint("CENTER", L.f, "CENTER", 0, 0)
    if hasRing then L.ring:Show() else L.ring:Hide() end
    if hasRing and outline then L.ringout:Show() else L.ringout:Hide() end
    L.f:SetAlpha(Num(X().alpha, .9))
  end

  function CH.Paint(L, state)
    local key = X().range == "1" and ("c_" .. (state or "none")) or "c_none"
    local r, g, b, a = Col(X()[key])
    for i = 1, 4 do L.lines[i]:SetVertexColor(r, g, b, a) end
    L.dot:SetVertexColor(r, g, b, a)
    L.ring:SetVertexColor(r, g, b, a)
    L.state = state
  end

  -- the Attack action on your bars says melee range best (it turns red on the bar the same way)
  function CH.AttackSlot()
    if CH.attack == nil then
      CH.attack = false
      if IsAttackAction and HasAction then
        for i = 1, 120 do
          if HasAction(i) and IsAttackAction(i) then CH.attack = i break end
        end
      end
    end
    return CH.attack
  end

  -- none (no enemy target) | melee | ranged | out
  function CH.Range()
    if not UnitExists("target") or UnitIsDeadOrGhost("target") then return "none" end
    if UnitCanAttack and not UnitCanAttack("player", "target") then return "none" end
    local my, ry = Num(X().meleeyd, 5), Num(X().rangeyd, 30)
    local d = LC and LC.Distance and LC.Distance("target")
    local slot = CH.AttackSlot()
    local melee
    if slot and IsActionInRange then
      local r = IsActionInRange(slot)
      if r == 1 then melee = true elseif r == 0 then melee = false end
    end
    if melee == nil then
      if d then melee = d <= my
      elseif CheckInteractDistance then melee = CheckInteractDistance("target", 3) and true or false end
    end
    if melee then return "melee" end
    if d then return d <= ry and "ranged" or "out" end
    if CheckInteractDistance and CheckInteractDistance("target", 4) then return "ranged" end
    return "out"
  end

  function CH.Visible()
    if (CH.tryUntil or 0) > GetTime() then return true end
    local m = X().show
    local fight = UnitAffectingCombat and UnitAffectingCombat("player")
    local foe = UnitExists("target") and UnitCanAttack and UnitCanAttack("player", "target") and not UnitIsDeadOrGhost("target")
    if m == "combat" then return fight and true or false end
    if m == "target" then return foe and true or false end
    if m == "either" then return (fight or foe) and true or false end
    return true
  end

  local cross = CreateFrame("Frame", "pfCrosshair", UIParent)
  cross:SetFrameStrata("BACKGROUND")
  cross:SetWidth(1) cross:SetHeight(1)
  cross:EnableMouse(false)
  cross:Hide()
  CH.frame = cross
  CH.look = CH.NewLook(cross)
  CH.look.f:SetPoint("CENTER", cross, "CENTER", 0, 0)

  cross:SetScript("OnUpdate", function()
    if (this.tick or 0) > GetTime() then return end
    this.tick = GetTime() + .1
    if CH.Visible() then CH.look.f:Show() else CH.look.f:Hide() return end
    local st = CH.Range()
    if (CH.tryUntil or 0) > GetTime() then
      st = ({ "none", "melee", "ranged", "out" })[math.mod(math.floor(GetTime() / 1.2), 4) + 1]
    end
    if st ~= CH.look.state then CH.Paint(CH.look, st) end
  end)

  function CH.Apply()
    cross:ClearAllPoints()
    cross:SetPoint("CENTER", UIParent, "CENTER", Num(X().x, 0), Num(X().y, 0))
    CH.ApplyLook(CH.look, 1)
    CH.look.state = nil
    CH.Paint(CH.look, "none")
    cross.tick = 0
    if X().enable == "1" or (CH.tryUntil or 0) > GetTime() then cross:Show() else cross:Hide() end
  end

  -- the options' "Line it up": shown for 20 s (also when off), going through the range colours
  function CH.Try(secs)
    CH.tryUntil = GetTime() + (secs or 20)
    CH.Apply()
    local t = CreateFrame("Frame")
    t:SetScript("OnUpdate", function()
      if GetTime() > (CH.tryUntil or 0) then this:SetScript("OnUpdate", nil) CH.Apply() end
    end)
  end

  -- ---------------------------------------------------------------- slash commands
  local function Say(t) DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r: " .. t) end
  local function OpenPage()
    local O = pfUI.octoui and pfUI.octoui.Options
    if O and O.Open then O:Open("qolcursor") end
  end
  _G.SLASH_PFCURSOR1, _G.SLASH_PFCURSOR2 = "/pfcursor", "/cursorring"
  _G.SlashCmdList.PFCURSOR = function(msg)
    msg = string.lower(msg or "")
    if msg == "" or msg == "options" then OpenPage() return end
    if msg == "on" or msg == "off" or msg == "toggle" then
      G().enable = (msg == "on" or (msg == "toggle" and G().enable ~= "1")) and "1" or "0"
      CR.Apply()
      Say("cursor ring " .. (G().enable == "1" and "on" or "off") .. ".")
    end
  end
  _G.SLASH_PFCROSSHAIR1, _G.SLASH_PFCROSSHAIR2 = "/pfcrosshair", "/crosshair"
  _G.SlashCmdList.PFCROSSHAIR = function(msg)
    msg = string.lower(msg or "")
    if msg == "" or msg == "options" then OpenPage() return end
    if msg == "on" or msg == "off" or msg == "toggle" then
      X().enable = (msg == "on" or (msg == "toggle" and X().enable ~= "1")) and "1" or "0"
      CH.Apply()
      Say("crosshair " .. (X().enable == "1" and "on" or "off") .. ".")
    end
  end

  CR.Apply()
  CH.Apply()
end)
