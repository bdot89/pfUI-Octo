if UpsiUI_Skip then return end pfUI:RegisterModule("plates", "vanilla:tbc", function ()
  -- pfUI Octo nameplates: Plater's ideas on pfUI's own nameplates
  -- (docs\plates-spec.md). User, 20 Oct 2026: "implement our own version of
  -- this name plate addon into our PFUI with all features and art work".
  -- Plater is All Rights Reserved, so this is written fresh and the art is
  -- our own (img\plates, drawn by tools\MakePlateArt.ps1).
  --   look     bar texture, background, fonts and text sizes
  --   size     per kind (enemy NPC / player, friendly NPC / player), smaller
  --            out of combat, bigger target - eased, by the overlay's scale
  --   threat   aggro colours that flip for tanks, "pulling" from the server's
  --            threat list (your target only), off-tank, aggro glow
  --   target   arrows / chevrons / corners / light under the bar, mouse-over
  --            highlight
  --   execute  bar colour and a marker at N % (warriors and paladins)
  --   cast bar Plater's layout, colours for cast / channel / done / stopped,
  --            spark, "Interrupted by NAME", fade out
  --   range    plates fade beyond N yards or out of sight (UnitXP)
  --   marks    elite / rare / boss icon by the name
  -- Settings: C.plates (strings). Options: Nameplates (plates-options.lua).
  -- nameplates.lua stays as upstream: its functions are wrapped here (they are
  -- looked up on pfUI.nameplates at each call, and no plate exists yet).
  local NP = pfUI.nameplates
  if not NP then return end
  local S = C.plates
  local P = {}
  pfUI.plates = P

  local function Art(name) return pfUI.media["img:plates\\" .. name] end
  P.ART = Art

  -- ---------------------------------------------------------------- settings

  local COL = {}
  local COLORS = { "c_aggro", "c_pulling", "c_safe", "c_tankaggro", "c_losing", "c_offtank", "c_lost", "c_taking",
    "executecolor", "c_cast", "c_channel", "c_done", "c_stopped", "bgcolor", "castbg", "targetcolor",
    "namecolor", "levelcolor", "hptextcolor", "casttextcolor", "bordercolor", "skincolor", "cpcustom",
    "elitecolor", "rarecolor", "bosscolor", "questcolor", "questgivercolor" }
  local function ReadColors()
    for _, k in ipairs(COLORS) do
      local r, g, b, a = GetStringColor(S[k] or "1,1,1,1")
      COL[k] = { tonumber(r) or 1, tonumber(g) or 1, tonumber(b) or 1, tonumber(a) or 1 }
    end
    for _, kind in ipairs(P.KINDLIST) do
      local t = S[kind]
      local r, g, b, a = GetStringColor(type(t) == "table" and t.color or "1,1,1,1")
      COL["k_" .. kind] = { tonumber(r) or 1, tonumber(g) or 1, tonumber(b) or 1, tonumber(a) or 1 }
    end
  end
  P.COL = COL

  -- (3 Dec 2026, user: "add more custom options per plate you choose to edit ... fully customizable") every kind of
  -- plate can have its own bar, colour, texts, name size, see-through and cast bar (C.plates.<kind>, api/config.lua);
  -- the "This kind" card edits the kind shown in the preview.
  P.KINDLIST = { "enemynpc", "enemyplayer", "friendlynpc", "friendlyplayer" }
  P.KINDNAME = { enemynpc = "Enemy NPCs", enemyplayer = "Enemy players", friendlynpc = "Friendly NPCs",
    friendlyplayer = "Friendly players" }
  function P.KindSet(kind)
    local t = S[kind or "enemynpc"]
    return type(t) == "table" and t or nil
  end

  -- other tanks: pfUI's raid tank roles and its off-tank names
  local offtanks = {}
  local function ReadTanks()
    offtanks = {}
    for _, v in pairs({ strsplit("#", C.nameplates.combatofftanks or "") }) do
      if v and v ~= "" then offtanks[string.lower(v)] = true end
    end
  end
  function P.IsTank(name)
    if not name then return end
    if offtanks[string.lower(name)] then return true end
    local raid = pfUI.uf and pfUI.uf.raid
    return raid and raid.tankrole and raid.tankrole[name] and true or nil
  end

  -- ---------------------------------------------------------------- role, threat, execute

  local role, roleAt = "dps", 0
  -- "tank" in Defensive Stance, bear form or with Righteous Fury (or marked a
  -- tank in pfUI's raid frames), else "dps"; or the role picked in the options
  function P.Role()
    if S.role == "tank" or S.role == "dps" then return S.role end
    if GetTime() < roleAt then return role end
    roleAt = GetTime() + 1
    role = "dps"
    local _, class = UnitClass("player")
    if class == "WARRIOR" or class == "DRUID" then
      for i = 1, (GetNumShapeshiftForms() or 0) do
        local icon, _, active = GetShapeshiftFormInfo(i)
        if active and icon and (string.find(icon, "DefensiveStance") or string.find(icon, "BearForm")) then role = "tank" end
      end
    elseif class == "PALADIN" then
      for i = 1, 32 do
        local tex = UnitBuff("player", i)
        if not tex then break end
        if string.find(tex, "SealOfFury") then role = "tank" end
      end
    end
    if P.IsTank(UnitName("player")) then role = "tank" end
    return role
  end

  -- the server's threat list for your target, while fresh
  local function ServerThreat()
    local TH = pfUI.meters and pfUI.meters.threat
    if not TH or not TH.list or GetTime() - (TH.at or 0) > 2 then return end
    return TH.list
  end

  -- What a mob is doing about you (nil = not fighting you, or not a mob).
  -- unit: the plate's GUID (SuperWoW) or "target"; istarget: it is your target
  -- (only then the server's threat list is about it).
  --   damage / healer: aggro (on you), pulling (you are near the tank), safe
  --   tank:            aggro (on you), losing (someone is near you),
  --                    offtank (on another tank), lost (on someone else)
  function P.ThreatState(unit, istarget)
    if not unit or not UnitExists(unit) or UnitIsPlayer(unit) then return end
    if not UnitAffectingCombat("player") or not UnitAffectingCombat(unit) then return end
    if not UnitCanAttack("player", unit) then return end
    local tu = unit .. "target"
    local onme = UnitIsUnit(tu, "player")
    local tname = UnitName(tu)
    local me = UnitName("player")
    local pull = tonumber(S.pullat) or 90
    local list = istarget and ServerThreat()
    if P.Role() == "tank" then
      if onme then
        for _, e in ipairs(list or {}) do
          if e.name ~= me and (e.perc or 0) >= pull then return "losing" end
        end
        return "aggro"
      end
      if not tname then return end
      if P.IsTank(tname) then
        -- you are about to take it from the other tank (Plater's pulling_from_tank)
        for _, e in ipairs(list or {}) do
          if e.name == me and (e.perc or 0) >= pull then return "taking" end
        end
        return "offtank"
      end
      return "lost"
    end
    if onme then return "aggro" end
    for _, e in ipairs(list or {}) do
      if e.name == me and not e.tank and (e.perc or 0) >= pull then return "pulling" end
    end
    if tname then return "safe" end
  end

  local THREATCOL = {
    dps = { aggro = "c_aggro", pulling = "c_pulling", safe = "c_safe" },
    tank = { aggro = "c_tankaggro", losing = "c_losing", offtank = "c_offtank", lost = "c_lost", taking = "c_taking" },
  }
  -- the bar colour of a threat state, nil = keep the normal colour
  function P.ThreatColor(state)
    local key = state and THREATCOL[P.Role()][state]
    if not key or (key == "c_safe" and S.safenormal == "1") then return end
    return COL[key]
  end
  -- (3 Dec 2026, user: "even textures per threat if its on you or someone") the bar texture of a threat state,
  -- nil = the plate's own (C.plates.tx_<colour key>, "" = as the plate)
  function P.ThreatTexture(state)
    local key = state and THREATCOL[P.Role()][state]
    local t = key and S["tx_" .. key]
    return t and t ~= "" and pfUI.media[t] or nil
  end
  -- the states that light the aggro glow: a mob on a damage dealer, or off a tank
  function P.Alarming(state)
    if P.Role() == "tank" then return state == "lost" end
    return state == "aggro"
  end

  local myclass
  -- execute range in %, nil = off (auto: warriors and paladins)
  function P.ExecutePct()
    if S.execute == "off" then return end
    if S.execute == "auto" then
      if not myclass then local _, class = UnitClass("player") myclass = class end
      if myclass ~= "WARRIOR" and myclass ~= "PALADIN" then return end
    end
    local v = tonumber(S.executepct) or 20
    if v <= 0 then return end
    return v
  end

  -- enemynpc / enemyplayer / friendlynpc / friendlyplayer, from the game's bar
  -- colour (blue = friendly player, green = friendly NPC) and pfUI's cache
  function P.Kind(plate)
    -- (a preview sample says what it is)
    local pv = plate.parent and plate.parent.preview
    if pv and pv.data and pv.data.kind then return pv.data.kind end
    local r, g, b = plate.original.healthbar:GetStatusBarColor()
    local player = plate.cache and plate.cache.player == "PLAYER"
    r, g, b = r or 1, g or 0, b or 0
    if r < .2 and g < .2 and b > .9 then return "friendlyplayer" end
    if r < .2 and g > .9 and b < .2 then return player and "friendlyplayer" or "friendlynpc" end
    return player and "enemyplayer" or "enemynpc"
  end

  -- the name's own offset: parts that hang off the name take it back off, so
  -- moving the name moves nothing else (user, 22 Oct 2026: parts "stay locked
  -- together ... make sure they are free")
  function P.NameOff()
    return tonumber(S.nameoffx) or 0, tonumber(S.nameoffy) or 0
  end

  -- SuperWoW is there (pfUI's own superwow_active only turns on after the
  -- first cast event it sees, so it reads "missing" until someone casts)
  function P.SuperWoW()
    return (superwow_active or SUPERWOW_VERSION) and true or nil
  end

  -- the plate's unit: its GUID with SuperWoW, else "target" for your target
  local function UnitOf(plate)
    if plate.parent and plate.parent.preview then return end
    if P.SuperWoW() and plate.parent and plate.parent.GetName then
      local guid = plate.parent:GetName(1)
      if guid and guid ~= "" then return guid end
    end
    if plate.istarget then return "target" end
  end

  -- ---------------------------------------------------------------- interrupts

  -- victim's name -> { by = kicker, spell = spell, at = time }
  local kicks = {}
  P.kicks = kicks
  function P.ParseInterrupt(msg)
    if type(msg) ~= "string" then return end
    local victim, spell, by
    if SPELLINTERRUPTSELFOTHER then
      victim, spell = cmatch(msg, SPELLINTERRUPTSELFOTHER)
      if victim then by = T["You"] end
    end
    if not victim and SPELLINTERRUPTOTHEROTHER then
      by, victim, spell = cmatch(msg, SPELLINTERRUPTOTHEROTHER)
    end
    if not victim or not by then return end
    kicks[victim] = { by = by, spell = spell, at = GetTime() }
    return victim, by, spell
  end

  local log = CreateFrame("Frame")
  for _, e in ipairs({ "CHAT_MSG_SPELL_SELF_DAMAGE", "CHAT_MSG_SPELL_PARTY_DAMAGE", "CHAT_MSG_SPELL_PET_DAMAGE",
      "CHAT_MSG_SPELL_FRIENDLYPLAYER_DAMAGE", "CHAT_MSG_SPELL_HOSTILEPLAYER_DAMAGE",
      "CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE" }) do
    log:RegisterEvent(e)
  end
  log:SetScript("OnEvent", function()
    if S.enable == "1" then P.ParseInterrupt(arg1) end
  end)

  -- ---------------------------------------------------------------- plate parts

  local function Build(plate)
    local o = {}
    plate.octo = o
    local h, cb = plate.health, plate.castbar

    o.hl = h:CreateTexture(nil, "OVERLAY")
    o.hl:SetAllPoints(h)
    o.hl:SetBlendMode("ADD")
    o.hl:SetVertexColor(1, 1, 1, .22)
    o.hl:Hide()

    o.tick = h:CreateTexture(nil, "OVERLAY")
    o.tick:SetTexture(Art("tick"))
    o.tick:SetWidth(4)
    o.tick:Hide()

    o.left = h:CreateTexture(nil, "OVERLAY")
    o.right = h:CreateTexture(nil, "OVERLAY")
    o.corners = {}
    for i = 1, 4 do
      o.corners[i] = h:CreateTexture(nil, "OVERLAY")
      o.corners[i]:SetTexture(Art("corner"))
      o.corners[i]:Hide()
    end
    o.under = plate:CreateTexture(nil, "BACKGROUND")
    o.under:SetTexture(Art("underglow"))
    o.under:SetBlendMode("ADD")
    o.under:Hide()
    o.left:Hide()
    o.right:Hide()

    o.glow = CreateFrame("Frame", nil, h)
    o.glow:SetPoint("TOPLEFT", h, "TOPLEFT", -7, 7)
    o.glow:SetPoint("BOTTOMRIGHT", h, "BOTTOMRIGHT", 7, -7)
    o.glow:SetBackdrop({ edgeFile = pfUI.media["img:glow"], edgeSize = 8,
                         insets = { left = 0, right = 0, top = 0, bottom = 0 } })
    o.glow:Hide()

    -- border skins around the health and cast bars
    o.skinH = CreateFrame("Frame", nil, h)
    o.skinC = CreateFrame("Frame", nil, cb)
    o.skinH:Hide()
    o.skinC:Hide()

    o.mark = plate:CreateTexture(nil, "OVERLAY")
    o.mark:Hide()

    o.spark = cb:CreateTexture(nil, "OVERLAY")
    o.spark:SetTexture(Art("spark"))
    o.spark:SetBlendMode("ADD")
    o.spark:SetWidth(10)
    o.spark:Hide()

    -- the cast bar's last look after it ends (pfUI hides its bar at once)
    o.cend = CreateFrame("StatusBar", nil, h)
    o.cend:SetAllPoints(cb)
    o.cend:SetMinMaxValues(0, 1)
    o.cend:SetValue(1)
    o.cend.text = o.cend:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    o.cend.text:SetPoint("LEFT", o.cend, "LEFT", 3, 0)
    o.cend.text:SetPoint("RIGHT", o.cend, "RIGHT", -3, 0)
    o.cend.text:SetTextColor(1, 1, 1, 1)
    o.cend:Hide()
    return o
  end

  local function Vis(region, on) if on then region:Show() else region:Hide() end end

  -- border skins: an edge around each bar, outside pfUI's own 1 px border
  -- (pfui = only that border)
  local WHITE = "Interface\\Buttons\\WHITE8X8"
  local SKINS = {
    shadow = { edge = pfUI.media["img:glow2"], size = 6, off = 4, color = { 0, 0, 0, .9 } },
    thick = { edge = WHITE, size = 2, off = 2, color = { 0, 0, 0, 1 } },
    accent = { edge = WHITE, size = 1, off = 1, color = { 1, 1, 1, 1 }, accent = true },
    neon = { edge = pfUI.media["img:glow"], size = 6, off = 5, color = { 1, 1, 1, .8 }, accent = true },
    gold = { edge = WHITE, size = 1, off = 1, color = { .85, .68, .3, 1 } },
  }
  P.SKINS = SKINS

  local function Font()
    local font = C.nameplates.use_unitfonts == "1" and pfUI.font_unit or pfUI.font_default
    local size = C.nameplates.use_unitfonts == "1" and C.global.font_unit_size or C.global.font_size
    if S.font and S.font ~= "" then font = S.font end
    return font, tonumber(size) or 12
  end

  -- everything that only changes with the settings
  function P.Configure(plate)
    if not plate or not plate.health then return end
    local o = plate.octo or Build(plate)
    if S.enable ~= "1" then
      P.Off(plate)
      return
    end
    local _, border = GetBorderSize("nameplates")
    border = tonumber(border) or 1
    local font, fsize = Font()
    local style = C.nameplates.name.fontstyle
    local namesize = tonumber(S.namesize) or 0
    if namesize <= 0 then namesize = fsize end
    local hpsize = tonumber(S.hpsize) or 0
    if hpsize <= 0 then hpsize = fsize - 2 end
    local h, cb = plate.health, plate.castbar

    -- places: the bar hangs from the top of the plate (pfUI hangs it from the
    -- name) so the name can be moved on its own; health text moves too
    local nx, ny = tonumber(S.nameoffx) or 0, tonumber(S.nameoffy) or 0
    local na = S.namealign
    if na ~= "LEFT" and na ~= "RIGHT" then na = "CENTER" end
    plate.name:ClearAllPoints()
    if na == "CENTER" then
      plate.name:SetPoint("TOP", plate, "TOP", nx, ny)
    else
      -- same starting spot for every name, whatever its length
      -- (the bar's top lies namesize - offset below the plate's top: same height as centred)
      local up = namesize - (tonumber(C.nameplates.health.offset) or -3)
      plate.name:SetPoint("TOP" .. na, h, "TOP" .. na, nx + (na == "LEFT" and 2 or -2), ny + up)
    end
    plate.name:SetJustifyH(na)
    h:ClearAllPoints()
    h:SetPoint("TOP", plate, "TOP", 0, -namesize + (tonumber(C.nameplates.health.offset) or -3))
    local hx, hy = tonumber(S.hpoffx) or 0, tonumber(S.hpoffy) or 0
    h.text:ClearAllPoints()
    h.text:SetPoint("TOPLEFT", h, "TOPLEFT", 2 + hx, hy)
    h.text:SetPoint("BOTTOMRIGHT", h, "BOTTOMRIGHT", -2 + hx, hy)

    -- look
    plate.name:SetFont(font, namesize, style)
    plate.level:SetFont(font, namesize, style)
    plate.guild:SetFont(font, fsize, style)
    h.text:SetFont(font, hpsize, "OUTLINE")
    local tex = (S.bartexture and S.bartexture ~= "") and pfUI.media[S.bartexture] or pfUI.media[C.nameplates.healthtexture]
    h:SetStatusBarTexture(tex)
    o.barPath = tex
    -- (the kind's own bar and name size go on again in P.Tick)
    o.kbar, o.basenamesize, o.knsize = tex, namesize, nil
    cb:SetStatusBarTexture(tex)
    o.cend:SetStatusBarTexture(tex)
    o.hl:SetTexture(tex)
    local bg, cbg = COL.bgcolor, COL.castbg
    if h.backdrop then h.backdrop:SetBackdropColor(bg[1], bg[2], bg[3], bg[4]) end
    -- the cast bar's empty part is lighter: a cast just started still shows
    if cb.backdrop then cb.backdrop:SetBackdropColor(cbg[1], cbg[2], cbg[3], cbg[4]) end
    if not o.cend.backdrop then CreateBackdrop(o.cend, border) end
    if o.cend.backdrop then o.cend.backdrop:SetBackdropColor(cbg[1], cbg[2], cbg[3], cbg[4]) end

    -- cast bar: Plater's layout (icon to the left, name left, time right)
    local ch = tonumber(S.castheight) or 12
    local tsize = math.max(8, math.min(fsize, ch + 1))
    if (tonumber(S.casttextsize) or 0) > 0 then tsize = tonumber(S.casttextsize) end
    -- the cast bar's place: under the health bar, moved by your offsets
    -- (dragged in the preview or set on Cast bar)
    local cx, cy = tonumber(S.castoffx) or 0, tonumber(S.castoffy) or 0
    cb:ClearAllPoints()
    cb:SetPoint("TOPLEFT", h, "BOTTOMLEFT", cx, -border * 3 + cy)
    cb:SetPoint("TOPRIGHT", h, "BOTTOMRIGHT", cx, -border * 3 + cy)
    if S.castlayout == "plater" then
      cb:SetHeight(pfUI.api.Px(ch))
      cb.icon:ClearAllPoints()
      cb.icon:SetPoint("TOPRIGHT", cb, "TOPLEFT", -border * 3, 0)
      local isz = (tonumber(S.casticonsize) or 0) > 0 and tonumber(S.casticonsize) or ch
      cb.icon:SetWidth(isz)
      cb.icon:SetHeight(isz)
      cb.spell:ClearAllPoints()
      cb.spell:SetPoint("LEFT", cb, "LEFT", 3, 0)
      cb.spell:SetPoint("RIGHT", cb, "RIGHT", -30, 0)
      cb.spell:SetJustifyH("LEFT")
      cb.spell:SetFont(font, tsize, "OUTLINE")
      cb.text:ClearAllPoints()
      cb.text:SetPoint("RIGHT", cb, "RIGHT", -2, 0)
      cb.text:SetJustifyH("RIGHT")
      cb.text:SetFont(font, tsize, "OUTLINE")
      cb.text:SetTextColor(1, 1, 1, 1)
    else
      -- (3 Dec 2026, user: "when i change the layout to pfui or plater nothing in preview changes") pfUI's own
      -- layout put back as nameplates.lua builds it: the Plater branch above moved the parts and nothing moved them
      -- back until a reload. Icon to the right of both bars, spell centred, time left of the bar.
      -- (the page's Height slider sets castheight for both layouts)
      cb:SetHeight(pfUI.api.Px(ch))
      cb.icon:ClearAllPoints()
      cb.icon:SetPoint("BOTTOMLEFT", cb, "BOTTOMRIGHT", border * 3, 0)
      cb.icon:SetPoint("TOPLEFT", h, "TOPRIGHT", border * 3, 0)
      cb.icon:SetWidth(ch + border * 3 + (tonumber(C.nameplates.heighthealth) or 8))
      cb.spell:ClearAllPoints()
      cb.spell:SetPoint("CENTER", cb, "CENTER", 0, 0)
      cb.spell:SetJustifyH("CENTER")
      cb.spell:SetFont(font, tsize, "OUTLINE")
      cb.text:ClearAllPoints()
      cb.text:SetPoint("RIGHT", cb, "LEFT", -4, 0)
      cb.text:SetJustifyH("RIGHT")
      cb.text:SetFont(font, tsize, "OUTLINE")
    end
    o.cend.text:SetFont(font, tsize, "OUTLINE")
    -- pfUI recolours name / level only when the game's colour changes: make it
    -- do so again (a colour of yours switched off goes back to pfUI's)
    plate.cache.namecolor, plate.cache.levelcolor = nil, nil
    -- text colours (pfUI's white unless picked)
    local tc, cc = COL.hptextcolor, COL.casttextcolor
    h.text:SetTextColor(tc[1], tc[2], tc[3], tc[4])
    cb.spell:SetTextColor(cc[1], cc[2], cc[3], cc[4])
    cb.text:SetTextColor(cc[1], cc[2], cc[3], cc[4])
    o.cend.text:SetJustifyH(S.castlayout == "plater" and "LEFT" or "CENTER")
    o.spark:SetHeight(ch * 2.4)

    -- target indicators
    local hh = tonumber(C.nameplates.heighthealth) or 8
    local r, g, b, a = COL.targetcolor[1], COL.targetcolor[2], COL.targetcolor[3], COL.targetcolor[4]
    if S.targetaccent == "1" and GetAccentColor then r, g, b = GetAccentColor() end
    local isz = (tonumber(S.targetsize) or 0) > 0 and tonumber(S.targetsize) or math.max(12, hh * 2)
    local tgap = tonumber(S.targetgap) or 0
    local arrow = S.indicator == "chevrons" and Art("chevron") or Art("arrow")
    o.left:SetTexture(arrow)
    o.right:SetTexture(arrow)
    o.left:SetTexCoord(0, 1, 0, 1)
    o.right:SetTexCoord(1, 0, 0, 1)
    for _, t in ipairs({ o.left, o.right }) do
      t:SetWidth(isz)
      t:SetHeight(isz)
      t:SetVertexColor(r, g, b, a)
    end
    o.left:ClearAllPoints()
    -- (the left arrow's x is set on each update from the level's width, so
    -- moving the level does not move it)
    o.left:SetPoint("RIGHT", h, "LEFT", -24 - tgap, 0)
    o.tgap = tgap
    o.right:ClearAllPoints()
    o.right:SetPoint("LEFT", h, "RIGHT", 3 + tgap, 0)
    local csz = math.max(6, hh)
    local CORNERS = {
      { "TOPLEFT", -3, 3, 0, 1, 0, 1 }, { "TOPRIGHT", 3, 3, 1, 0, 0, 1 },
      { "BOTTOMLEFT", -3, -3, 0, 1, 1, 0 }, { "BOTTOMRIGHT", 3, -3, 1, 0, 1, 0 },
    }
    for i = 1, 4 do
      local c, d = o.corners[i], CORNERS[i]
      c:ClearAllPoints()
      c:SetPoint(d[1], h, d[1], d[2], d[3])
      c:SetTexCoord(d[4], d[5], d[6], d[7])
      c:SetWidth(csz)
      c:SetHeight(csz)
      c:SetVertexColor(r, g, b, a)
    end
    o.under:ClearAllPoints()
    o.under:SetPoint("CENTER", h, "CENTER", 0, -hh * .2)
    o.under:SetWidth((tonumber(C.nameplates.width) or 120) * 1.5)
    o.under:SetHeight(hh * 5)
    o.under:SetVertexColor(r, g, b, a * .9)

    -- border skin
    local sk = SKINS[S.skin or "pfui"]
    for _, pair in ipairs({ { o.skinH, h }, { o.skinC, cb } }) do
      local f, bar = pair[1], pair[2]
      if sk then
        local off = sk.off + border
        f:ClearAllPoints()
        f:SetPoint("TOPLEFT", bar, "TOPLEFT", -off, off)
        f:SetPoint("BOTTOMRIGHT", bar, "BOTTOMRIGHT", off, -off)
        f:SetBackdrop({ edgeFile = sk.edge, edgeSize = sk.size, insets = { left = 0, right = 0, top = 0, bottom = 0 } })
        local c = sk.color
        if S.skincustom == "1" then
          c = { COL.skincolor[1], COL.skincolor[2], COL.skincolor[3], COL.skincolor[4] }
        elseif sk.accent and GetAccentColor then
          local ar, ag, ab = GetAccentColor()
          c = { ar, ag, ab, sk.color[4] }
        end
        f:SetBackdropBorderColor(c[1], c[2], c[3], c[4])
        f:Show()
      else
        f:Hide()
      end
    end

    -- parts you can switch off (they keep their place so the bar does not move)
    cb.icon:SetAlpha(S.casticon == "0" and 0 or 1)
    cb.text:SetAlpha(S.casttimer == "0" and 0 or 1)
    cb.spell:SetAlpha(S.castname == "0" and 0 or 1)
    local msz = (tonumber(S.marksize) or 0) > 0 and tonumber(S.marksize) or (namesize + 2)
    o.mark:SetWidth(msz)
    o.mark:SetHeight(msz)
    o.mark:ClearAllPoints()
    o.mark:SetPoint("RIGHT", plate.name, "LEFT", -2 + (tonumber(S.markoffx) or 0) - nx, (tonumber(S.markoffy) or 0) - ny)

    o.scale = nil
    if P.Lists then P.Lists.Configure(plate, o) end
    if P.Auras then P.Auras.Configure(plate, o) end
    P.Update(plate)
  end

  -- module switched off: our parts go, pfUI's own look stays (its config ran)
  function P.Off(plate)
    local o = plate.octo
    if not o then return end
    for _, region in ipairs({ o.hl, o.tick, o.left, o.right, o.under, o.glow, o.mark, o.spark, o.cend, o.skinH, o.skinC }) do region:Hide() end
    for i = 1, 4 do o.corners[i]:Hide() end
    o.tickUp, o.indUp, o.markUp, o.hlUp = nil, nil, nil, nil
    if P.Auras then P.Auras.Off(o) end
    if P.Lists then P.Lists.Off(o) end
    if o.cp then for i = 1, 5 do o.cp[i]:Hide() end end
    if o.scale then
      plate:SetScale(UIParent:GetScale())
      o.scale, o.applied = nil, nil
    end
  end

  -- ---------------------------------------------------------------- combo points

  -- Our own combo points (user, 22 Oct 2026: pfUI's tiny squares are
  -- "pathetic"): orbs, gems, squares or segments of a bar, empty slots
  -- shown as rings, coloured by count / class / one colour, a glow at 5.
  local CPSTYLE = { orbs = "cp-orb", gems = "cp-gem", squares = "cp-square" }
  P.CPSTYLE = CPSTYLE
  local CPGRAD = { { 1, .95, .3 }, { 1, .8, .2 }, { 1, .6, .1 }, { 1, .4, .1 }, { 1, .2, .1 } }

  function P.ComboColor(i)
    if S.cpcolor == "class" then
      local _, class = UnitClass("player")
      local c = class and RAID_CLASS_COLORS[class]
      if c then return c.r, c.g, c.b end
    elseif S.cpcolor == "custom" then
      return COL.cpcustom[1], COL.cpcustom[2], COL.cpcustom[3]
    end
    local c = CPGRAD[i] or CPGRAD[5]
    return c[1], c[2], c[3]
  end

  local function ComboBuild(plate, o)
    o.cp = {}
    for i = 1, 5 do
      local f = CreateFrame("Frame", nil, plate)
      f:SetFrameLevel(plate.health:GetFrameLevel() + 3)
      f.glow = f:CreateTexture(nil, "BACKGROUND")
      f.glow:SetTexture(Art("cp-glow"))
      f.glow:SetBlendMode("ADD")
      f.glow:SetPoint("CENTER", f, "CENTER", 0, 0)
      f.tex = f:CreateTexture(nil, "ARTWORK")
      f.tex:SetAllPoints(f)
      f:Hide()
      o.cp[i] = f
    end
  end

  -- n points (nil = none); shown under the cast bar or the health bar
  function P.Combo(plate, o, n)
    if not o.cp then
      ComboBuild(plate, o)
      for i = 1, 5 do P.Hot(plate.parent, o.cp[i], "combo", 34) end
    end
    local style = S.cpstyle or "orbs"
    local on = C.nameplates.cpdisplay == "1" and style ~= "pfui" and S.enable == "1" and n and n > 0
    o.cpn = on and n or 0
    -- ours replace pfUI's little squares
    if style ~= "pfui" and plate.combopoints then
      for i = 1, 5 do plate.combopoints[i]:Hide() end
    end
    if not on then
      for i = 1, 5 do o.cp[i]:Hide() end
      return
    end
    local size, gap = tonumber(S.cpsize) or 12, tonumber(S.cpgap) or 3
    local h, cb = plate.health, plate.castbar
    -- under the health bar, clear of where a cast bar sits by default (moving
    -- the cast bar does not move them)
    local under = cb:IsShown() and -((tonumber(S.castheight) or 12) + 8) or -3
    local nx, ny = P.NameOff()
    local seg = style == "segments"
    local w = seg and ((h:GetWidth() - gap * 4) / 5) or size
    local ht = seg and math.max(3, math.floor(size / 3)) or size
    for i = 1, 5 do
      local f = o.cp[i]
      local lit = i <= n
      f:SetWidth(w)
      f:SetHeight(ht)
      f:ClearAllPoints()
      local x = (i - 3) * (w + gap) + (tonumber(S.cpoffx) or 0)
      local y = tonumber(S.cpoffy) or 0
      if S.cpplace == "above" then
        f:SetPoint("BOTTOM", plate.name, "TOP", x - nx, 2 + y - ny)
      elseif S.cpplace == "inside" then
        f:SetPoint("CENTER", h, "BOTTOM", x, y)
      else
        f:SetPoint("TOP", h, "BOTTOM", x, under + y)
      end
      if seg then
        f.tex:SetTexture(pfUI.media[S.bartexture ~= "" and S.bartexture or C.nameplates.healthtexture])
      else
        f.tex:SetTexture(Art(lit and CPSTYLE[style] or "cp-ring"))
      end
      local r, g, b = P.ComboColor(i)
      if lit then
        f.tex:SetVertexColor(r, g, b, 1)
      else
        f.tex:SetVertexColor(.5, .5, .5, seg and .35 or .6)
      end
      f.glow:SetWidth(w * 2.4)
      f.glow:SetHeight(ht * 2.4)
      f.glow:SetVertexColor(r, g, b, 1)
      f.glow:Hide()
      if lit or S.cpempty == "1" then f:Show() else f:Hide() end
    end
  end

  -- at 5 points the glows pulse
  function P.ComboTick(o, now)
    if not o.cp or (o.cpn or 0) < 5 or S.cpglow ~= "1" then
      if o.cp and o.cpglowing then
        for i = 1, 5 do o.cp[i].glow:Hide() end
        o.cpglowing = nil
      end
      return
    end
    local a = .45 + .4 * math.sin(now * 6)
    for i = 1, 5 do
      o.cp[i].glow:SetAlpha(a)
      o.cp[i].glow:Show()
    end
    o.cpglowing = true
  end

  -- the art you can pick for any mark (user, 22 Oct 2026: "different elite
  -- markers and different quest icons all should have art options")
  P.MARKART = {
    { key = "star", label = "Star", art = "star" }, { key = "crown", label = "Crown", art = "mark-crown" },
    { key = "sparkle", label = "Sparkle", art = "mark-sparkle" }, { key = "shield", label = "Shield", art = "mark-shield" },
    { key = "hex", label = "Hexagon", art = "mark-hex" }, { key = "gem", label = "Gem", art = "cp-gem" },
    { key = "orb", label = "Orb", art = "cp-orb" }, { key = "skull", label = "Skull", art = "skull" },
    { key = "diamond", label = "Diamond !", art = "quest-objective" }, { key = "circle", label = "Circle !", art = "quest-circle" },
    { key = "bang", label = "!", art = "quest-start" }, { key = "ask", label = "?", art = "quest-end" },
    { key = "circleask", label = "Circle ?", art = "quest-circle-ask" },
    -- 3D chrome crests (5 Nov 2026, tools\MakeMarkArt.ps1): wide, tinted by the mark's colour
    { key = "crest-wings", label = "3D winged gem", art = "crest-wings", wide = true },
    { key = "crest-star", label = "3D star", art = "crest-star", wide = true },
    { key = "crest-shield", label = "3D shield", art = "crest-shield", wide = true },
    { key = "crest-skull", label = "3D skull", art = "crest-skull", wide = true },
    { key = "crest-crown", label = "3D crown", art = "crest-crown", wide = true },
    { key = "none", label = "None" },
  }
  -- (16 Nov 2026) the game-icons.net crests (modules\art-icons.lua), before "None": chrome, tinted like the rest
  local none = table.remove(P.MARKART)
  for _, ic in ipairs(pfUI.artIcons or {}) do
    table.insert(P.MARKART, { key = "gi-" .. ic[1], label = ic[2] .. " (" .. ic[3] .. ")", art = "gi\\" .. ic[1] })
  end
  -- (6 Dec 2026, user: "should be options on this page for our elite crests also for quick changing") the Art page's
  -- crest set on the plate, in its own colours (not tinted): each kind gets its own piece / colour
  table.insert(P.MARKART, { key = "crest", label = "Our crest (Art page)" })
  table.insert(P.MARKART, none)
  local MARKBY = {}
  P.MARKWIDE = {}
  for _, m in ipairs(P.MARKART) do MARKBY[m.key] = m.art P.MARKWIDE[m.key] = m.wide end
  function P.MarkArt(key, kind)
    if key == "crest" then
      local A = pfUI.art
      if not A then return nil end
      return A.Crest(nil, kind or "elite") or A.Crest(A.FALLBACK, kind or "elite")
    end
    return MARKBY[key or ""] and Art(MARKBY[key])
  end
  -- unit kind -> its style and colour settings
  local MARKS = {
    elite = { "markelite", "elitecolor" }, rareelite = { "markrareelite", "rarecolor" }, rare = { "markrare", "rarecolor" },
    worldboss = { "markboss", "bosscolor" }, boss = { "markboss", "bosscolor" },
  }

  -- everything that changes with the unit (runs after pfUI's own update)
  function P.Update(plate)
    local o = plate and plate.octo
    if not o or S.enable ~= "1" or not plate:IsVisible() then return end
    local h = plate.health
    local unit = UnitOf(plate)
    local istarget = plate.istarget
    o.unit = unit
    o.kind = P.Kind(plate)
    local enemy = o.kind == "enemynpc" or o.kind == "enemyplayer"
    local shown = h:IsShown()

    -- bar colour: execute, then threat, else pfUI's
    local hp = h:GetValue() or 0
    local _, maxhp = h:GetMinMaxValues()
    maxhp = maxhp or 0
    local pct = maxhp > 0 and hp / maxhp * 100 or 100
    local ex = enemy and P.ExecutePct()
    local col
    if ex and pct > 0 and pct <= ex then col = COL.executecolor end
    o.exlow = ex and pct <= ex and true or false
    local state = (S.threat == "1" and enemy) and P.ThreatState(unit, istarget) or nil
    local pv = plate.parent and plate.parent.preview
    if pv then
      state = S.threat == "1" and pv.state or nil
    elseif P.Testing() and enemy and S.threat == "1" then
      state = P.TestState(o)
    end
    o.state = state
    if P.Lists then o.quest = P.Lists.QuestFor(plate) end
    -- (24 Nov 2026, Simpson: "i set the targets that don't attack me to be orange and they are all red ... casting and
    -- stunned targets also don't have their correct colors ... they do in the old pfui") pfUI's combat state colours
    -- (Nameplates > Colours: "Combat state on the bar") are your own choice: when one applies it wins over the threat
    -- colours when you pick them (C.plates.barby = "combat"; "threat" = ours, the default). SuperWoW gives the GUID.
    if not col and enemy and not pv and S.barby == "combat" and C.nameplates.barcombatstate == "1" and superwow_active
      and pfUI.nameplatesCombatColor then
      local guid = plate.parent and plate.parent.GetName and plate.parent:GetName(1)
      local cs = guid and guid ~= "" and pfUI.nameplatesCombatColor(guid)
      if cs then col = { cs.r, cs.g, cs.b, cs.a or 1 } end
    end
    if not col then
      -- (pfUI's combat state picked: its colours stay on the bar when none of ours applies)
      col = S.barby ~= "combat" and P.ThreatColor(state) or nil
      -- NPC colours (threat wins unless set otherwise), then quest units
      if P.Lists then col = P.Lists.QuestColor(o, P.Lists.BarColor(plate, state, col)) end
    end
    -- the kind's own colour: "custom" when nothing above coloured it, "always" over everything
    local ks = P.KindSet(o.kind)
    if ks and (ks.colormode == "always" or (ks.colormode == "custom" and not col)) then
      col = COL["k_" .. o.kind]
    end
    -- (3 Dec 2026, user screenshots: Healbot and the Stormwind Guard were red) a sample has no unit, so pfUI's
    -- combat state colour (SuperWoW) gave friendly samples its red; they keep their own colour
    if not col and pv and not enemy and pv.data and pv.data.color then
      local c = pv.data.color
      col = { c[1], c[2], c[3], 1 }
    end
    if col then
      h:SetStatusBarColor(col[1], col[2], col[3], col[4])
      plate.cache.r, plate.cache.g, plate.cache.b = col[1], col[2], col[3]
    end

    -- your own border colour on the bars (pfUI's target / combat state colours otherwise)
    if S.bordercustom == "1" then
      local bc = COL.bordercolor
      if h.backdrop then h.backdrop:SetBackdropBorderColor(bc[1], bc[2], bc[3], bc[4]) end
      if plate.castbar.backdrop then plate.castbar.backdrop:SetBackdropBorderColor(bc[1], bc[2], bc[3], bc[4]) end
    end

    -- execute marker
    -- (tickUp, indUp, markUp, hlUp: what is on the screen now, so a redraw that changes nothing calls nothing)
    if ex and S.executemark == "1" and pct > ex and shown and C.nameplates.verticalhealth ~= "1" then
      local x, high = h:GetWidth() * ex / 100, h:GetHeight() + 2
      if o.tickx ~= x or o.tickh ~= high then
        o.tickx, o.tickh = x, high
        o.tick:ClearAllPoints()
        o.tick:SetPoint("CENTER", h, "LEFT", x, 0)
        o.tick:SetHeight(high)
      end
      if not o.tickUp then o.tickUp = true o.tick:Show() end
    elseif o.tickUp ~= false then
      o.tickUp = false
      o.tick:Hide()
    end

    -- aggro glow
    if S.aggroglow == "1" and shown and P.Alarming(state) then
      local c = P.ThreatColor(state) or COL.c_aggro
      o.glow:SetBackdropBorderColor(c[1], c[2], c[3], 1)
      o.glow:Show()
    else
      o.glow:Hide()
    end

    -- target indicator
    local ind = istarget and shown and S.indicator or "none"
    if ind == "arrows" or ind == "chevrons" then
      -- left of where the level text sits by default, whatever its width
      o.left:ClearAllPoints()
      o.left:SetPoint("RIGHT", h, "LEFT", -6 - (plate.level:GetStringWidth() or 12) - (o.tgap or 0), 0)
    end
    if o.indUp ~= ind then
      o.indUp = ind
      Vis(o.left, ind == "arrows" or ind == "chevrons")
      Vis(o.right, ind == "arrows" or ind == "chevrons")
      for i = 1, 4 do Vis(o.corners[i], ind == "corners") end
      Vis(o.under, ind == "underglow")
    end

    -- elite / rare / boss mark
    local mark
    if S.eliteicon == "1" and plate.name:IsShown() then
      local cls = unit and UnitClassification and UnitClassification(unit)
      if not cls or cls == "normal" then
        local _, _, elite = GetUnitData(plate.original.name:GetText(), true)
        cls = elite
      end
      if plate.original.levelicon and plate.original.levelicon:IsShown() then cls = "worldboss" end
      if pv then cls = pv.class end
      mark = cls and MARKS[cls]
    end
    local tex = mark and P.MarkArt(S[mark[1]], cls)
    if tex then
      local c = COL[mark[2]]
      if S[mark[1]] == "crest" then c = { 1, 1, 1, 1 } end
      o.mark:SetTexture(tex)
      -- (a 3D crest is twice as wide as tall)
      local mh = o.mark:GetHeight() or 0
      if mh > 0 then o.mark:SetWidth(P.MARKWIDE[S[mark[1]] or ""] and mh * 2 or mh) end
      o.mark:SetVertexColor(c[1], c[2], c[3], c[4])
      if not o.markUp then o.markUp = true o.mark:Show() end
    elseif o.markUp ~= false then
      o.markUp = false
      o.mark:Hide()
    end

    -- combo points: yours on your target (the preview and the test act them out)
    local cp
    if pv then cp = pv.cp
    elseif P.Testing() and enemy then cp = math.mod(math.floor(GetTime() / .7), 6)
    elseif istarget and GetComboPoints then cp = GetComboPoints("target") end
    P.Combo(plate, o, cp)

    if P.Lists then P.Lists.Update(plate, o, unit, enemy) end
    if P.Auras then P.Auras.Update(plate, o, unit, enemy) end
  end

  -- ---------------------------------------------------------------- every frame

  -- (7 Nov 2026, GratisNinja: with Pop and Bounce - not Flash white - the bar was full for the length of the
  -- animation, in the options preview too.) Those scale the plate every frame, and the client lays a status
  -- bar's fill out when the value is set. So after a scale change the fill is laid out again: the value off by a
  -- hair and back, and the bar's texture set again (the colour it had put back).
  function P.Refill(hb, v, mn, mx)
    if not hb or not hb.GetValue then return end
    if v == nil then v = hb:GetValue() end
    if mn == nil then mn, mx = hb:GetMinMaxValues() end
    if not (v and mn and mx and mx > mn) then return end
    local r, g, b, a = hb:GetStatusBarColor()
    -- (10 Nov 2026: no longer sets the bar's texture again - a fresh texture can draw full for a
    -- frame; the fill shown is P.Fill's own anyway)
    hb:SetMinMaxValues(mn, mx)
    local nudge = (mx - mn) * .002
    hb:SetValue(v + nudge > mx and v - nudge or v + nudge)
    hb:SetValue(v)
    if r then hb:SetStatusBarColor(r, g, b, a) end
  end

  -- (10 Nov 2026, user, arenas: "their health was kind of flashing between damage and it would show for a split
  -- second that the health was full when it wasn't this should never happen") The game lays a status bar's fill
  -- out only when its value changes, so after a resize (pop / bounce on a crit, the target's size, target zoom)
  -- it could draw the old or the full width for a frame - two earlier fixes (P.Refill) only made that rarer.
  -- Now the bar's own fill is invisible and o.fill is drawn from the value itself: width = the health share of
  -- the bar's width at this moment, its colour = the bar's colour. Run on every health change, at the end of
  -- every P.Tick and after P.Refill. Octo plates off: the game's fill comes back.
  function P.Fill(plate)
    local o = plate and plate.octo
    local hb = plate and plate.health
    if not o or not hb or not hb.GetStatusBarTexture then return end
    local tex = hb:GetStatusBarTexture()
    -- (11 Nov 2026, user's own screen: every plate's bar black at 100%. In game o.fill is set up but never
    -- seen, the mock draws it fine - cause not found yet. Switched off until it is understood: the game's
    -- own fill is shown, as before 10 Nov. P.OWNFILL = true turns it back on for testing.)
    if S.enable ~= "1" or not P.OWNFILL then
      if o.fill and o.fill:IsShown() then o.fill:Hide() end
      if tex and tex:GetAlpha() < 1 then tex:SetAlpha(1) end
      return
    end
    if not tex then return end
    -- (11 Nov 2026, Lilexx on Discord after updating: enemy plates' bars empty, "100%" on them.) Our fill
    -- only takes over when it can be drawn: the bar's picture is known and the bar has a width. Otherwise
    -- the game's own fill stays on, so a bar can never end up showing nothing.
    local path = tex:GetTexture() or o.barPath
    local w = C.nameplates.verticalhealth == "1" and hb:GetHeight() or hb:GetWidth()
    if not path or path == "" or not w or w <= 0 then
      if o.fill and o.fill:IsShown() then o.fill:Hide() end
      if tex:GetAlpha() < 1 then tex:SetAlpha(1) end
      return
    end
    if not o.fill then o.fill = hb:CreateTexture(nil, "ARTWORK") end
    local f = o.fill
    if path ~= o.fillPath then
      f:SetTexture(path)
      o.fillPath = path
    end
    if tex:GetAlpha() > 0 then tex:SetAlpha(0) end
    local v = hb:GetValue() or 0
    local mn, mx = hb:GetMinMaxValues()
    local share = 0
    if mn and mx and mx > mn then share = (v - mn) / (mx - mn) end
    if share > 1 then share = 1 end
    local r, g, b, a = hb:GetStatusBarColor()
    f:SetVertexColor(r or 1, g or 1, b or 1, a or 1)
    if share <= 0 then
      f:Hide()
      return
    end
    f:ClearAllPoints()
    if C.nameplates.verticalhealth == "1" then
      f:SetPoint("BOTTOMLEFT", hb, "BOTTOMLEFT", 0, 0)
      f:SetPoint("BOTTOMRIGHT", hb, "BOTTOMRIGHT", 0, 0)
      f:SetHeight(math.max(.01, (hb:GetHeight() or 0) * share))
      f:SetTexCoord(0, 1, 1 - share, 1)
    else
      f:SetPoint("TOPLEFT", hb, "TOPLEFT", 0, 0)
      f:SetPoint("BOTTOMLEFT", hb, "BOTTOMLEFT", 0, 0)
      f:SetWidth(math.max(.01, (hb:GetWidth() or 0) * share))
      f:SetTexCoord(0, share, 0, 1)
    end
    f:Show()
  end

  function P.CastEnd(plate, o, done, now)
    if S.castend ~= "1" then return end
    local unit = o.unit
    -- still casting: the bar was hidden for another reason (target-only bars)
    if unit and ((UnitCastingInfo and UnitCastingInfo(unit)) or (UnitChannelInfo and UnitChannelInfo(unit))) then return end
    local c = done and COL.c_done or COL.c_stopped
    o.cend:SetStatusBarColor(c[1], c[2], c[3], c[4])
    o.cend:SetValue(1)
    o.cendAt, o.cendDone, o.kicked = now, done, nil
    o.victim = plate.original.name:GetText()
    o.cend.text:SetText(done and "" or T["Interrupted"])
    if not done then P.Kicker(o) end
    o.cend:SetAlpha(1)
    o.cend:Show()
  end

  -- "Interrupted by NAME" once the combat log names who did it
  function P.Kicker(o)
    local k = o.victim and kicks[o.victim]
    if k and o.cendAt and math.abs(k.at - o.cendAt) < 1 then
      o.kicked = true
      if S.kicker == "1" then o.cend.text:SetText(string.format(T["Interrupted by %s"], k.by)) end
    end
  end

  function P.TickCast(plate, o, now)
    local cb = plate.castbar
    if cb:IsShown() then
      local _, max = cb:GetMinMaxValues()
      local v = cb:GetValue() or 0
      max = max or 0
      -- a new cast: its name and whether it is channelled
      if not o.casting or max ~= o.castmax then
        o.casting, o.castmax, o.channel, o.castname = true, max, nil, nil
        local unit = o.unit
        local name = plate.original.name:GetText()
        local spell
        for _, who in ipairs({ unit or false, name or false }) do
          if who and not spell then
            spell = UnitCastingInfo and UnitCastingInfo(who)
            if not spell and UnitChannelInfo then
              spell = UnitChannelInfo(who)
              if spell then o.channel = true end
            end
          end
        end
        o.castname = spell
        -- cast colours and new names (phase 3)
        local ce = P.Lists and P.Lists.CastEntry(spell or cb.spell:GetText())
        o.castcol, o.castrename = ce and ce.color, ce and ce.rename
      end
      o.castv = v
      local c = o.castcol or (o.channel and COL.c_channel or COL.c_cast)
      cb:SetStatusBarColor(c[1], c[2], c[3], c[4] or 1)
      if o.castrename then cb.spell:SetText(o.castrename)
      elseif S.castlayout == "plater" and o.castname then cb.spell:SetText(o.castname) end
      if S.spark == "1" and max > 0 then
        o.spark:ClearAllPoints()
        o.spark:SetPoint("CENTER", cb, "LEFT", cb:GetWidth() * math.min(1, math.max(0, v / max)), 0)
        o.spark:Show()
      else
        o.spark:Hide()
      end
      o.cend:Hide()
    elseif o.casting then
      -- it ended: done when it reached its end, else stopped
      o.casting = nil
      o.spark:Hide()
      local done
      if o.channel then done = (o.castv or 1) <= .3 else done = (o.castv or 0) >= (o.castmax or 0) - .3 end
      P.CastEnd(plate, o, done, now)
    end

    if o.cend:IsShown() then
      if not o.cendDone and not o.kicked then P.Kicker(o) end
      local left = 1 - (now - (o.cendAt or 0)) / (o.cendDone and .35 or 1.2)
      if left <= 0 then o.cend:Hide() else o.cend:SetAlpha(math.min(1, left * 1.5)) end
    end
  end

  -- can far plates be told apart at all? (UnitXP SP3, or ClassicAPI / SuperWoW positions)
  function P.FadeDistanceKnown()
    if pfUI.api.libclient and pfUI.api.libclient.HasSP3() then return true end
    return (_G.UnitDistanceSquared or _G.UnitPosition) and true or false
  end

  -- (11 Nov 2026, Wolfahrt: "I don't understand how to setup the nameplate display range") How far away
  -- plates appear is the client's, not pfUI's: SuperWoW adds the setting "NameplateRange", nampower
  -- "NP_NameplateDistance". C.plates.drawrange = "" leaves the game's own; a number is set on each one
  -- this client has (at login and when changed).
  P.RANGECVARS = { "NameplateRange", "NP_NameplateDistance" }
  function P.PlateRangeCVars()
    local out = {}
    if not GetCVar then return out end
    for _, n in ipairs(P.RANGECVARS) do
      local ok, v = pcall(GetCVar, n)
      if ok and v ~= nil and v ~= "" then table.insert(out, { n, tonumber(v) }) end
    end
    return out
  end
  function P.PlateRange()
    local list = P.PlateRangeCVars()
    return list[1] and list[1][2], list
  end
  -- (25 Nov 2026, Javelin: set to 41 yd, his hunter's range, plates went at about 38) spell range is counted from the
  -- edges of both units (each about 1.5 yd round), the plate distance from their middles: "like spell range" (on by
  -- default, C.plates.drawreach) adds the two together so a plate stays up as far as the spell reaches
  -- (25 Nov 2026) the "cross at 38" came from ClassicAPI's distance (centre to centre in one build, put back by its
  -- author), not from how far plates show: off by default since 1.2.49, and switched off once for those who got it on
  P.REACH = 3
  if S.drawreachfix ~= "1" then
    S.drawreach = "0"
    S.drawreachfix = "1"
  end
  function P.SetPlateRange(yd)
    yd = tonumber(yd)
    if not yd then return 0 end
    -- (the old on / off: 3 yd; since 1.2.52 a margin of your own, C.plates.drawmargin)
    if S.drawreach == "1" and not tonumber(S.drawmargin) then S.drawmargin = tostring(P.REACH) S.drawreach = "0" end
    yd = yd + (tonumber(S.drawmargin) or 0)
    local n = 0
    for _, c in ipairs(P.PlateRangeCVars()) do
      if pcall(SetCVar, c[1], tostring(yd)) then n = n + 1 end
    end
    return n
  end
  do
    local login = CreateFrame("Frame")
    login:RegisterEvent("PLAYER_ENTERING_WORLD")
    -- (22 Dec 2026, Morlitanan: "every login I need to go to nameplate settings and touch nameplate distance knob to
    -- actually make it work") the number was saved and written back, but the game took no notice: the same number again is
    -- no change to it, and right at login may be too early. So it is moved by one yard and back, at login and twice after.
    function P.TouchPlateRange()
      local set = tonumber(S.drawrange)
      for _, c in ipairs(P.PlateRangeCVars()) do
        local v = set and set + (tonumber(S.drawmargin) or 0) or c[2]
        if v then
          pcall(SetCVar, c[1], tostring(v - 1))
          pcall(SetCVar, c[1], tostring(v))
        end
      end
    end
    login:SetScript("OnEvent", function()
      this.left, this.at = 3, GetTime()
      this:SetScript("OnUpdate", function()
        if GetTime() < this.at then return end
        P.TouchPlateRange()
        this.left, this.at = this.left - 1, GetTime() + 3
        if this.left <= 0 then this:SetScript("OnUpdate", nil) end
      end)
    end)
  end

  -- (24 Dec 2026: the client works on every such call, also one that changes nothing; 60 calls a second a plate)
  function P.Alpha(f, a)
    local d = f:GetAlpha() - a
    if d > .003 or d < -.003 then f:SetAlpha(a) end
  end

  function P.Tick(plate)
    local o = plate and plate.octo
    if not o or S.enable ~= "1" then return end
    local now = GetTime()
    local dt = now - (o.last or now)
    o.last = now
    local istarget = plate.istarget
    local pv = plate.parent and plate.parent.preview
    local fighting = UnitAffectingCombat("player")
    if pv then fighting = pv.combat end

    -- size: kind, out of combat, target - eased
    local want = (tonumber(S["size_" .. (o.kind or "enemynpc")]) or 100) / 100
    if not fighting then want = want * (tonumber(S.size_ooc) or 100) / 100 end
    if istarget then want = want * (tonumber(S.size_target) or 100) / 100 end
    -- (10 Dec 2026) a clean friend's name and mark: always one size
    if plate.octoClean then want = (tonumber(S.cleansize) or 100) / 100 end
    -- (11 Nov 2026, user, confirmed by switching them off: while a plate's scale changed every frame -
    -- easing to the target size, pop - the client gave its health bar no layout and drew the fill
    -- full (targeting) or empty (untargeting) for ~300 ms; nothing we did to the fill held. So sizes
    -- change in one step: the bar is laid out again on the next frame.)
    o.scale = want
    -- (phase 4: animations and rules can make it bigger or smaller for a moment)
    local mul = P.Fx and P.Fx.Scale(plate, o, now) or 1
    local final = o.scale * mul
    if o.applied ~= final then
      -- a preview plate sits in the options window, already at the UI's scale
      plate:SetScale((pv and 1 or UIParent:GetScale()) * final)
      o.applied = final
      -- (10 Dec 2026) 1 pixel borders stay 1 pixel at this size too
      if mul == 1 and not pv and pfUI.api.SnapPlate then pfUI.api.SnapPlate(plate) end
      -- (7 Nov 2026, GratisNinja: the bar looked full while a plate popped or zoomed - a status bar lays its fill
      -- out when its value is set, so a scale change after that left it stretched to the whole bar.)
      -- The value is set again at the new scale: once off by a hair, then as it was.
      P.Refill(plate.health)
    end

    -- range / line of sight: fade (after pfUI's non-target alpha)
    -- (11 Nov 2026, Wolfahrt: the fade "doesn't seem to change anything" - it needed UnitXP SP3; the
    -- centre-to-centre distance of ClassicAPI / SuperWoW (libclient.Distance) is the fallback now)
    if S.range == "1" and o.unit and o.unit ~= "target" and P.FadeDistanceKnown() then
      if now >= (o.rangeAt or 0) then
        o.rangeAt = now + .2
        local d
        local sp3 = pfUI.api.libclient and pfUI.api.libclient.HasSP3()
        if sp3 then
          local ok, v = pcall(UnitXP, "distanceBetween", "player", o.unit)
          if ok and type(v) == "number" then d = v end
        end
        if not d then
          local lc = pfUI.api and pfUI.api.libclient
          d = lc and lc.Distance and lc.Distance(o.unit)
        end
        o.far = (type(d) == "number" and d > (tonumber(S.rangeyards) or 40)) or nil
        o.unseen = nil
        if S.los == "1" and sp3 then
          local ok2, seen = pcall(UnitXP, "inSight", "player", o.unit)
          o.unseen = (ok2 and seen == false) or nil
        end
      end
      if (o.far or o.unseen) and not istarget then
        plate:SetAlpha(plate:GetAlpha() * (tonumber(S.rangealpha) or .4))
      end
    end

    local lit = S.mouseover == "1" and plate.cache.mouseover and plate.health:IsShown() and true or false
    if o.hlUp ~= lit then o.hlUp = lit Vis(o.hl, lit) end
    -- the level's place (pfUI puts it back on every update)
    if plate.health:IsShown() and ((tonumber(S.leveloffx) or 0) ~= 0 or (tonumber(S.leveloffy) or 0) ~= 0) then
      plate.level:ClearAllPoints()
      plate.level:SetPoint("RIGHT", plate.health, "LEFT", -5 + (tonumber(S.leveloffx) or 0), tonumber(S.leveloffy) or 0)
    end
    -- name / level shown or not (see-through, so the bar under them stays put)
    local ks = P.KindSet(o.kind)
    P.Alpha(plate.name, (S.nameshow == "0" or (ks and ks.name == "0")) and 0 or 1)
    P.Alpha(plate.level, (S.levelshow == "0" or plate.octoClean or (ks and ks.level == "0")) and 0 or 1)
    if ks then
      P.Alpha(plate.health.text, ks.hptext == "0" and 0 or 1)
      P.Alpha(plate.castbar, ks.cast == "0" and 0 or 1)
      if ks.cast == "0" and o.cend:IsShown() then o.cend:Hide() end
      -- its own bar texture (only when it changes)
      local bar = (S.threat == "1" and P.ThreatTexture(o.state)) or (ks.bar ~= "" and pfUI.media[ks.bar]) or o.barPath
      if bar and o.kbar ~= bar then
        plate.health:SetStatusBarTexture(bar)
        o.kbar = bar
        P.Refill(plate.health)
      end
      -- its own name size
      local ns = tonumber(ks.namesize) or 0
      ns = ns > 0 and ns or o.basenamesize
      if ns and o.knsize ~= ns then
        local f, _, fl = plate.name:GetFont()
        if f then plate.name:SetFont(f, ns, fl) end
        o.knsize = ns
      end
      -- see-through, never on your target
      local ka = tonumber(ks.alpha) or 100
      if ka < 100 and not istarget then plate:SetAlpha(plate:GetAlpha() * ka / 100) end
    end
    -- name / level colours picked by you (pfUI recolours them as units change)
    if S.namecustom == "1" then
      local c = COL.namecolor
      plate.name:SetTextColor(c[1], c[2], c[3], c[4])
    end
    if S.levelcustom == "1" then
      local c = COL.levelcolor
      plate.level:SetTextColor(c[1], c[2], c[3], c[4])
    end
    -- the test leaves friendly plates alone (quest givers casting Fireball confused)
    local enemy = o.kind == "enemynpc" or o.kind == "enemyplayer"
    if (pv and pv.cast) or (not pv and enemy and P.Testing() and S.enable == "1") then P.FakeCast(plate, o, now) end
    P.TickCast(plate, o, now)
    if P.Auras then P.Auras.Tick(plate, o, now) end
    P.ComboTick(o, now)
    if P.Fx then P.Fx.Tick(plate, o, now) end
    -- (last: after every resize, refill and animation of this frame)
    P.Fill(plate)
    -- something on it moves: keep it on every frame (P.Calm)
    o.busy = o.scale ~= want or o.anim or o.casting or o.cend:IsShown() or o.cpglowing
      or plate.health.zoomed or plate.health.zoomTransition or nil
  end

  -- ---------------------------------------------------------------- test mode and preview

  -- "Test on real nameplates": for a while every plate on screen gets
  -- pretend threat states and casts (one in two is interrupted by "Bob")
  P.testUntil = 0
  function P.Testing() return GetTime() < (P.testUntil or 0) end
  function P.Test(seconds)
    P.testUntil = (seconds and seconds > 0) and (GetTime() + seconds) or 0
  end

  local TESTSTATES = { dps = { "aggro", "pulling", "safe" }, tank = { "aggro", "losing", "offtank", "taking", "lost" } }
  P.TESTSTATES = TESTSTATES
  local testCount = 0
  function P.TestState(o)
    if not o.testi then testCount = testCount + 1 o.testi = testCount end
    local list = TESTSTATES[P.Role()]
    return list[math.mod(math.floor(GetTime() / 3) + o.testi, table.getn(list)) + 1]
  end

  -- a pretend cast: 2.5 s, every other one stopped at 1.5 s by Bob
  local FAKE = { "Fireball", "Interface\\Icons\\Spell_Fire_FlameBolt" }
  function P.FakeCast(plate, o, now)
    if not o.testi then testCount = testCount + 1 o.testi = testCount end
    local cb = plate.castbar
    -- a 2.5 s cast every 3 s (a short gap, so the bar is easy to click in the preview)
    local t = now + o.testi * 1.3
    local k = math.floor(t / 3)
    t = t - k * 3
    local kicked = math.mod(k, 2) == 1
    if t < 2.5 and not (kicked and t >= 1.5) then
      cb:SetMinMaxValues(0, 2.5)
      cb:SetValue(t)
      cb.text:SetText(string.format("%.1f", 2.5 - t))
      cb.spell:SetText(FAKE[1])
      cb.icon.tex:SetTexture(FAKE[2])
      cb.icon.tex:SetTexCoord(.1, .9, .1, .9)
      cb:Show()
      o.castname = FAKE[1]
    else
      if kicked and o.casting then
        local victim = plate.original.name:GetText()
        if victim then kicks[victim] = { by = "Bob", spell = FAKE[1], at = now } end
      end
      cb:Hide()
    end
  end

  P.previews = {}

  -- Sample plates in an options box, drawn by pfUI's real nameplate code and
  -- ours: your target casting, a mob going through the threat colours, one in
  -- execute range and a friendly player. They follow every setting at once.
  -- (3 Dec 2026, user: "i want the preview to show one at a time not all 4 you choose which you want to see") one
  -- sample shows, picked by C.plates.previewpick; `label` names it in the chooser, `kind` is the kind it edits.
  -- (3 Dec 2026, user: "why would a rare come in the middle ... it should be clear whats what") your target first,
  -- then enemies, then friends, the rare / quest mob last; `role` picks the extra options beside the preview
  local SAMPLES = {
    { name = "Defias Pillager", level = "17", hp = 80, color = { 1, 0, 0 }, target = true, class = "elite", state = "aggro",
      cast = true, auras = "all", caption = "your target - elite - casting", label = "Target", kind = "enemynpc", role = "target" },
    { name = "Defias Thug", level = "16", hp = 55, color = { 1, 0, 0 }, cycle = true, auras = "few", ghost = true,
      raidmark = true, far = true, label = "Enemy NPC", kind = "enemynpc", role = "threat" },
    { name = "Gankalot", level = "60", hp = 64, color = { 1, 0, 0 }, cast = true, auras = "few",
      caption = "enemy player - casting", label = "Enemy player", kind = "enemyplayer" },
    { name = "Stormwind Guard", level = "55", hp = 100, color = { 0, 1, 0 }, caption = "friendly NPC",
      label = "Friendly NPC", kind = "friendlynpc" },
    { name = "Healbot", level = "60", hp = 100, color = { 0, 0, 1 }, caption = "friendly player", guild = "Octo Raiders", hover = true,
      label = "Friendly player", kind = "friendlyplayer" },
    { name = "Defias Watchman", level = "16", hp = 15, color = { 1, 0, 0 }, state = "safe", quest = "objective", class = "rare",
      caption = "rare - quest mob - execute range", label = "Rare / quest", kind = "enemynpc", role = "rare" },
  }
  P.SAMPLES = SAMPLES
  function P.PreviewPick()
    local i = tonumber(S.previewpick) or 1
    if i < 1 or i > table.getn(SAMPLES) then i = 1 end
    return i
  end
  function P.PreviewKind() return SAMPLES[P.PreviewPick()].kind end
  local STATEWORDS = { aggro = "on you", pulling = "you are pulling it", safe = "on someone else",
    losing = "someone is pulling it", offtank = "on another tank", lost = "loose on someone else",
    taking = "you are taking it from a tank" }

  -- What pfUI only shows for a real target / mouse-over / guild, acted out on
  -- the samples so every setting can be seen: combo points rolling 0-5 on the
  -- target, a skull raid mark, a guild name, the mouse-over light, target zoom.
  function P.Show(plate, pv)
    local d = pv.data
    local now = GetTime()
    if pv.target then
      local n = math.mod(math.floor(now / .7), 6)
      pv.cp = n
      if S.cpstyle == "pfui" then
        for i = 1, 5 do
          if C.nameplates.cpdisplay == "1" and i <= n then plate.combopoints[i]:Show() else plate.combopoints[i]:Hide() end
        end
      elseif plate.octo then
        P.Combo(plate, plate.octo, n)
      end
      local w, h = tonumber(C.nameplates.width) or 120, tonumber(C.nameplates.heighthealth) or 8
      if C.nameplates.targetzoom == "1" then
        local z = (tonumber(C.nameplates.targetzoomval) or .4) + 1
        w, h = w * z, h * z * .9
      end
      plate.health:SetWidth(w)
      plate.health:SetHeight(h)
    end
    if d.raidmark then
      plate.raidicon:SetTexCoord(.75, 1, .25, .5)
      plate.raidicon:Show()
    end
    if d.guild then
      if C.nameplates.showguildname == "1" then
        plate.guild:SetText(d.guild)
        plate.guild:SetTextColor(0, .9, 0, 1)
        plate.guild:Show()
      else
        plate.guild:Hide()
      end
    end
    if d.hover then plate.cache.mouseover = math.mod(math.floor(now / 2), 2) == 0 or nil end
  end

  -- Clickable parts of the samples (user, 22 Oct 2026: "EVERY PIECE can be
  -- clicked on, this will take you straight to that menu of options"). A
  -- see-through button over the part; P.OnPreviewClick(what) is set by the
  -- options. Parts made later (combo points, aura icons) get theirs then.
  P.HOTLABEL = { name = "Name and text", level = "Level", health = "Health bar", hptext = "Health text",
    threat = "Threat colours", cast = "Cast bar", combo = "Combo points", auras = "Auras", special = "Special auras",
    target = "Target marker", elite = "Elite, rare and boss marks", quest = "Quest marks", raid = "Raid mark",
    icons = "Class and pet icons", guild = "Name and text" }
  -- what can be dragged, and its x / y settings (pf = pfUI's own keys)
  P.DRAG = {
    cast = { "castoffx", "castoffy" }, combo = { "cpoffx", "cpoffy" },
    auras = { "auraoffx", "auraoffset" }, special = { "specialoffx", "specialoffy" },
    raid = { "raidiconoffx", "raidiconoffy", pf = true },
    name = { "nameoffx", "nameoffy" }, level = { "leveloffx", "leveloffy" }, hptext = { "hpoffx", "hpoffy" },
    elite = { "markoffx", "markoffy" }, quest = { "questoffx", "questoffy" }, icons = { "ciconoffx", "ciconoffy" },
    target = { "targetgap" },
  }
  -- what the mouse wheel makes bigger / smaller (pf = pfUI's own keys)
  P.SIZE = {
    name = { "namesize" }, level = { "namesize" }, guild = { "namesize" }, hptext = { "hpsize" },
    cast = { "castheight" }, combo = { "cpsize" }, auras = { "aurawidth", "auraheight" }, special = { "specialsize" },
    elite = { "marksize" }, quest = { "questsize" }, icons = { "ciconsize" }, target = { "targetsize" },
    raid = { "raidiconsize", pf = true }, health = { "heighthealth", pf = true }, threat = { "heighthealth", pf = true },
  }
  -- what right-click puts back
  P.PUTBACK = {
    namesize = "0", hpsize = "0", castheight = "12", cpsize = "12", aurawidth = "20", auraheight = "16",
    specialsize = "32", marksize = "0", questsize = "0", ciconsize = "0", targetsize = "0", auraoffset = "2",
    raidiconsize = "64", heighthealth = "12", raidiconoffy = "0",
  }
  function P.Hot(game, region, what, level)
    if not region or not game or not game.preview then return end
    region.hots = region.hots or {}
    if region.hots[game] then return end
    local b = CreateFrame("Button", nil, game)
    b:SetFrameLevel((game:GetFrameLevel() or 1) + (level or 30))
    b:SetAllPoints(region)
    b.region, b.what = region, what
    b.hl = b:CreateTexture(nil, "OVERLAY")
    b.hl:SetAllPoints(b)
    b.hl:SetTexture("Interface\\Buttons\\WHITE8X8")
    local ar, ag, ab = 1, 1, 1
    if GetAccentColor then ar, ag, ab = GetAccentColor() end
    b.hl:SetVertexColor(ar, ag, ab, .25)
    b.hl:Hide()
    -- (the cast bar comes and goes: its spot answers even between casts)
    b.always = what == "cast"
    b:SetScript("OnEnter", function()
      if not this.region:IsVisible() and not this.always then return end
      this.hl:Show()
      GameTooltip:SetOwner(this, "ANCHOR_TOP")
      GameTooltip:AddLine(P.HOTLABEL[this.what] or this.what)
      GameTooltip:AddLine("Click: its options", 1, 1, 1)
      if P.DRAG[this.what] then GameTooltip:AddLine("Drag: move it", 1, 1, 1) end
      if P.SIZE[this.what] then GameTooltip:AddLine("Shift + mouse wheel: bigger / smaller", 1, 1, 1) end
      GameTooltip:AddLine("Right-click: its options", 1, 1, 1)
      GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function()
      this.hl:Hide()
      GameTooltip:Hide()
    end)
    b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    b:SetScript("OnClick", function()
      -- a drag is not a click
      local dragged = this.dragged
      this.dragged = nil
      if dragged and arg1 ~= "RightButton" then return end
      if not this.region:IsVisible() and not this.always then return end
      if P.OnPreviewClick then
        local what = this.what
        local W = pfUI.octoui and pfUI.octoui.W
        if W and W.ByClick then
          W.ByClick(function() P.OnPreviewClick(what) end, { name = P.HOTLABEL[what], back = function() P.PutBack(what) end })
        else
          P.OnPreviewClick(what)
        end
      end
    end)
    -- Shift + mouse wheel makes the part bigger or smaller; the plain wheel
    -- still scrolls the page (user, 22 Oct 2026: the wheel only scrolled)
    b:EnableMouseWheel(true)
    b:SetScript("OnMouseWheel", function()
      if IsShiftKeyDown() and P.SIZE[this.what] and this.region:IsVisible() then
        P.Resize(this.what, arg1 or 0, this.region)
      else
        P.PassWheel(this)
      end
    end)
    -- (user, 22 Oct 2026: "you should be able to drag features") parts with a
    -- place of their own move with the mouse; the setting follows
    local drag = P.DRAG[what]
    if drag then
      b:SetScript("OnMouseDown", function()
        if arg1 == "RightButton" then return end
        local cx, cy = GetCursorPosition()
        local t = drag.pf and C.nameplates or S
        this.down = { cx, cy, tonumber(t[drag[1]]) or 0, drag[2] and tonumber(t[drag[2]]) or 0 }
        -- How far the part may go: measured once now (positions read while
        -- moving come a frame late), from all its pieces and the box. A part
        -- already outside may still come back in.
        this.lim = P.Limits(game, this.what)
        this.dragged = nil
        this:SetScript("OnUpdate", function()
          local d = this.down
          if not d then return end
          local x, y = GetCursorPosition()
          local s = this:GetEffectiveScale() or 1
          local dx, dy = math.floor((x - d[1]) / s + .5), math.floor((y - d[2]) / s + .5)
          if not this.dragged and math.abs(dx) + math.abs(dy) < 3 then return end
          if not this.dragged then P.Front(game, this.region, this.what) end
          this.dragged = true
          -- it stops at the edge of the preview box
          local lim = this.lim
          if lim then
            dx = math.max(lim[1], math.min(lim[2], dx))
            dy = math.max(lim[3], math.min(lim[4], dy))
          end
          local t = drag.pf and C.nameplates or S
          local ox, oy = t[drag[1]], drag[2] and t[drag[2]]
          t[drag[1]] = tostring(d[3] + dx)
          if drag[2] then t[drag[2]] = tostring(d[4] + dy) end
          if t[drag[1]] == ox and (not drag[2] or t[drag[2]] == oy) then return end
          P.Refresh()
        end)
      end)
      b:SetScript("OnMouseUp", function()
        this.down = nil
        this:SetScript("OnUpdate", nil)
        if this.dragged then P.Refresh() end
      end)
    end
    region.hots[game] = b
    game.hotlist = game.hotlist or {}
    table.insert(game.hotlist, b)
    P.FitSpot(b)
    return b
  end

  -- A text's spot is as big as its words, not the whole box the text sits in
  -- (user, 23 Oct 2026: the health text's spot covered the whole bar, so the
  -- bar was hard to pick or resize). Run again when the text changes.
  function P.FitSpot(b)
    local r = b.region
    if not (r.IsObjectType and r:IsObjectType("FontString")) then return end
    local w = math.floor((r:GetStringWidth() or 0) + 6)
    local _, size = r:GetFont()
    local h = math.floor((tonumber(size) or 10) + 4)
    local j = r.GetJustifyH and r:GetJustifyH() or "CENTER"
    local key = w .. ":" .. h .. ":" .. tostring(j)
    if b.fit == key then return end
    b.fit = key
    b:ClearAllPoints()
    b:SetWidth(math.max(w, 10))
    b:SetHeight(h)
    if j == "LEFT" then
      b:SetPoint("LEFT", r, "LEFT", -3, 0)
    elseif j == "RIGHT" then
      b:SetPoint("RIGHT", r, "RIGHT", 3, 0)
    else
      b:SetPoint("CENTER", r, "CENTER", 0, 0)
    end
  end

  -- How far all visible pieces of a part may move and stay in the preview
  -- box: { min dx, max dx, min dy, max dy } (0 where it is already outside,
  -- so it can only come back in).
  -- (limits are the sample's column inside the box, in the part's own units)
  function P.Limits(game, what)
    local l, r, t, b = P.Column(game)
    local ul, ur, ut, ub = P.Extent(game, what)
    if not l or not ul then return end
    local k = game:GetEffectiveScale() or 1
    return { math.min(0, l - ul) / k, math.max(0, r - ur) / k, math.min(0, b - ub) / k, math.max(0, t - ut) / k }
  end

  -- the part under the mouse in a preview box (Shift + wheel on the box)
  function P.HotUnderMouse(samples)
    local best
    for _, game in ipairs(samples or {}) do
      for _, b in ipairs(game.hotlist or {}) do
        if b.region:IsVisible() and MouseIsOver(b) and (not best or b:GetFrameLevel() > best:GetFrameLevel()) then best = b end
      end
    end
    return best
  end

  -- the part being dragged comes to the front (and stays there), with the
  -- pieces that belong to it
  local function Lift(f, level)
    f:SetFrameLevel(level)
    for _, kid in ipairs({ f:GetChildren() }) do Lift(kid, level + 1) end
  end
  function P.Front(game, region, what)
    local pl, o = game.nameplate, game.nameplate.octo
    local list
    if what == "combo" then list = o.cp
    elseif what == "auras" then list = o.aicons
    elseif what == "special" then list = o.bicons
    elseif what == "cast" then list = { pl.castbar, o.cend }
    elseif region.GetChildren then list = { region } end
    P.frontLevel = (P.frontLevel or 12) + 1
    if P.frontLevel > 26 then P.frontLevel = 13 end
    for _, f in ipairs(list or {}) do Lift(f, game:GetFrameLevel() + P.frontLevel) end
  end

  -- hands the wheel to the nearest frame above that scrolls (the page)
  function P.PassWheel(from)
    local f = from:GetParent()
    while f and not (f.GetScript and f:GetScript("OnMouseWheel")) do f = f:GetParent() end
    if not f then return end
    -- the game's own `this` (_G): a plain `this = f` in pfUI's environment
    -- made a pfUI-only `this` that hid the real one from every pfUI script
    -- afterwards (errors all over, a blank options page - 22 Oct 2026)
    local old = _G.this
    _G.this = f
    f:GetScript("OnMouseWheel")()
    _G.this = old
  end

  -- one step of the mouse wheel on a part: its size settings go up / down
  -- a pixel ("0" = automatic starts from the size it has now)
  function P.Resize(what, step, region)
    local keys = P.SIZE[what]
    if not keys then return end
    local t = keys.pf and C.nameplates or S
    local was = {}
    -- growing stops a few pixels before the box's edge (measured before the
    -- change: positions read after it come a frame late)
    local host = region and region.hots and next(region.hots)
    if step > 0 and host then
      local lim = P.Limits(host, what)
      if lim and (lim[1] > -3 or lim[2] < 3 or lim[3] > -3 or lim[4] < 3) then return end
    end
    for _, k in ipairs(keys) do
      was[k] = t[k]
      local cur = tonumber(t[k]) or 0
      if cur <= 0 and region then cur = math.floor((region:GetHeight() or 10) + .5) end
      -- (6 Dec 2026) raid marks may grow to 160 like their slider; the rest stop at 80
      t[k] = tostring(math.max(2, math.min(k == "raidiconsize" and 160 or 80, cur + step)))
    end
    P.Refresh()
  end

  -- right-click on a part: its place and size go back to the first ones
  function P.PutBack(what)
    for _, set in ipairs({ P.DRAG[what], P.SIZE[what] }) do
      local t = set and set.pf and C.nameplates or S
      for _, k in ipairs(set or {}) do t[k] = P.PUTBACK[k] or "0" end
    end
    P.Refresh()
  end

  -- A sample's parts that pfUI put on a fixed low level (below the sample
  -- itself) go up by the sample's level - 1: as on a real plate (level 1),
  -- only above the preview box. Called again after pfUI sets levels anew.
  function P.Raise(game)
    local base = game and game.preview and game:GetFrameLevel()
    if not base or base < 10 then return end
    local function Walk(f)
      for _, kid in ipairs({ f:GetChildren() }) do
        local l = kid:GetFrameLevel() or 0
        if l < base - 1 then kid:SetFrameLevel(l + base - 1) end
        Walk(kid)
        -- (8 Nov 2026) pfUI's dark backdrop is a child one level UNDER its bar;
        -- the client puts children above a parent whose level changes, so it
        -- lay over the bar (dark previews). Kept under it.
        local b = kid.backdrop
        local kl = kid:GetFrameLevel() or 0
        if b and b.GetFrameLevel and kl >= 1 and (b:GetFrameLevel() or 0) >= kl then b:SetFrameLevel(kl - 1) end
        -- (8 Nov 2026, "STILL DARK") and drawn as textures on the parent, under
        -- the bar whatever the client does with levels (W.Underlay)
        local OW = pfUI.octoui and pfUI.octoui.W
        if b and OW and OW.Underlay then OW.Underlay(kid) end
      end
    end
    Walk(game)
  end

  local function SamplePlate(box, d)
    local game = CreateFrame("Button", nil, box)
    -- pfUI builds a plate on low frame levels (bar 4, its dark backdrop 3).
    -- In the options window those sit under the window and the backdrop
    -- covered the fill; a layer of its own above the window (menus and
    -- tooltips stay on top) lets every part keep pfUI's own levels.
    -- Children made later take this layer too.
    -- (8 Nov 2026) Not on level 1 though: inside a zoom box the plate's parts
    -- (pfUI's own levels 1-8) lay under the box's frames and came out dark
    -- (user screenshots, twice). The plate starts above the box and P.Raise
    -- moves pfUI's fixed low levels up by the same amount, keeping their order.
    game:SetFrameStrata("FULLSCREEN")
    game:SetFrameLevel((box:GetFrameLevel() or 0) + 20)
    game:SetWidth(150)
    game:SetHeight(60)
    local hb = CreateFrame("StatusBar", nil, game)
    CreateFrame("StatusBar", nil, game)
    hb:SetMinMaxValues(0, 100)
    hb:SetValue(d.hp)
    hb:SetStatusBarColor(d.color[1], d.color[2], d.color[3], 1)
    local regions, ordered = {}, {}
    for _, k in ipairs(NAMEPLATE_OBJECTORDER) do
      local r
      if k == "name" or k == "level" then
        r = game:CreateFontString(nil, "OVERLAY", "GameFontNormal")
      else
        r = game:CreateTexture(nil, "OVERLAY")
      end
      regions[k] = r
      table.insert(ordered, r)
    end
    -- in the game's order, as a real plate gives them
    game.GetRegions = function() return unpack(ordered) end
    regions.name:SetText(d.name)
    regions.level:SetText(d.level)
    regions.name:SetTextColor(1, 1, 1)
    regions.level:SetTextColor(.7, .7, .3)
    regions.levelicon:Hide()
    regions.raidicon:Hide()
    regions.glow:Hide()
    game.preview = { state = d.state, target = d.target, class = d.class, cast = d.cast, combat = true, ghost = d.ghost,
      quest = d.quest, data = d }
    NP.OnCreate(game)
    P.Raise(game)
    -- every part can be clicked to open its options
    local pl = game.nameplate
    local po = pl.octo
    P.Hot(game, pl.health, d.cycle and "threat" or "health", 30)
    P.Hot(game, pl.health.text, "hptext", 31)
    P.Hot(game, pl.name, "name", 32)
    P.Hot(game, pl.level, "level", 32)
    P.Hot(game, pl.guild, "guild", 32)
    P.Hot(game, pl.castbar, "cast", 30)
    P.Hot(game, pl.raidicon, "raid", 33)
    if po then
      P.Hot(game, po.cend, "cast", 31)
      P.Hot(game, po.left, "target", 33)
      P.Hot(game, po.right, "target", 33)
      for i = 1, 4 do P.Hot(game, po.corners[i], "target", 33) end
      P.Hot(game, po.mark, "elite", 33)
      if po.qmark then P.Hot(game, po.qmark, "quest", 33) end
      if po.cicon then P.Hot(game, po.cicon, "icons", 33) end
    end
    -- pfUI's own every-frame code needs the real target and casts: the sample
    -- runs its own instead
    game:SetScript("OnUpdate", function()
      local plate = this.nameplate
      local pv = this.preview
      if pv.data.cycle then
        local list = TESTSTATES[P.Role()]
        pv.state = list[math.mod(math.floor(GetTime() / 2.5), table.getn(list)) + 1]
      end
      plate.istarget = pv.target
      if (this.tick or 0) < GetTime() then
        this.tick = GetTime() + .2
        if pv.data.auras and P.Auras then
          local all = P.Auras.TestAuras()
          pv.auras = (pv.data.auras == "few") and { all[1] } or all
        end
        NP:OnDataChanged(plate)
        for _, h in ipairs(this.hotlist or {}) do P.FitSpot(h) end
        if this.caption then
          local word = pv.data.caption or ("mob " .. (STATEWORDS[pv.state] or ""))
          if pv.data.cycle and S.threat ~= "1" then word = "threat colours are off" end
          if pv.data.raidmark then word = word .. " - skull raid mark" end
          if pv.data.hp < 20 and not P.ExecutePct() then word = string.gsub(word, "execute range", "low health") end
          if pv.away then word = word .. ", out of range" end
          this.caption:SetText(word)
        end
      end
      -- (the preview keeps every sample easy to see: the fade for plates you
      -- have not targeted shows, but never darker than 3 in 4 - user, 26 Oct
      -- 2026: "nameplates DARK TOO")
      plate:SetAlpha((pv.target or not pv.anyTarget) and 1 or math.max(.75, tonumber(C.nameplates.notargalpha) or 1))
      P.Show(plate, pv)
      P.Tick(plate)
      -- range fade: the thug walks out of range every other few seconds
      if pv.data.far and S.range == "1" and math.mod(math.floor(GetTime() / 3), 2) == 1 then
        plate:SetAlpha(math.max(.6, plate:GetAlpha() * (tonumber(S.rangealpha) or .4)))
        pv.away = true
      else
        pv.away = nil
      end
    end)
    return game
  end

  -- the samples are shown this much bigger than in the game (they shrink
  -- only when something does not fit their cell)
  P.ZOOM = 1.15

  -- Faint grid lines over the box, each sample's cell outlined, and a yellow
  -- middle line across and down every cell to line plates up against
  -- (user, 22 Oct 2026). C.plates.previewgrid.
  local function Grid(box, cells)
    local g = CreateFrame("Frame", nil, box)
    g:SetAllPoints(box)
    g.lines = {}
    local function Line(x, y, w, h, r, gg, b, a)
      local t = g:CreateTexture(nil, "BACKGROUND")
      t:SetTexture("Interface\\Buttons\\WHITE8X8")
      t:SetVertexColor(r, gg, b, a)
      t:SetPoint("TOPLEFT", box, "TOPLEFT", x, -y)
      t:SetWidth(w)
      t:SetHeight(h)
      table.insert(g.lines, t)
    end
    local W, H = box:GetWidth() or 640, box:GetHeight() or 320
    for x = 20, W - 1, 20 do Line(x, 0, 1, H, 1, 1, 1, .05) end
    for y = 20, H - 1, 20 do Line(0, y, W, 1, 1, 1, 1, .05) end
    for _, c in ipairs(cells) do
      Line(c[1], c[2], c[3], 1, 1, 1, 1, .14)
      Line(c[1], c[2] + c[4] - 1, c[3], 1, 1, 1, 1, .14)
      Line(c[1], c[2], 1, c[4], 1, 1, 1, .14)
      Line(c[1] + c[3] - 1, c[2], 1, c[4], 1, 1, 1, .14)
      Line(c[1] + 6, c[2] + c[4] * .62, c[3] - 12, 1, 1, .82, 0, .45)
      Line(c[1] + c[3] / 2, c[2] + 6, 1, c[4] - 12, 1, .82, 0, .45)
    end
    function g.Apply()
      if S.previewgrid == "0" then g:Hide() else g:Show() end
    end
    g.Apply()
    return g
  end

  -- own (22 Dec 2026): { pick = n } = this preview's own sample instead of the Look page's choice
  function P.AttachPreview(box, own)
    local list = {}
    local n = table.getn(SAMPLES)
    -- one row of four in a wide box (compact: the options below keep their
    -- room), two by two in a narrow one
    -- (3 Dec 2026) one sample at a time, the whole box its cell
    local W, H = box:GetWidth() or 640, box:GetHeight() or 320
    local cells = {}
    for i = 1, n do cells[i] = { 0, 0, W, H } end
    box.grid = Grid(box, { cells[1] })
    -- (8 Nov 2026) the grid under the plates (bar 4, backdrop 3), not over the
    -- bars; the box's dark fill is in the window's layer (W.ZoomBox)
    box.grid:SetFrameLevel((box:GetFrameLevel() or 0) + 1)
    for i = 1, n do
      local game = SamplePlate(box, SAMPLES[i])
      local c = cells[i]
      game.cell, game.fit = c, P.ZOOM
      -- the health bar on the cell's yellow middle line (a little below the
      -- middle, as the aura rows above it take more room than the cast bar)
      game.at = { c[1] + c[3] / 2, -(c[2] + c[4] * .62) + 18 }
      game:SetScale(P.ZOOM)
      game:SetPoint("TOP", box, "TOPLEFT", game.at[1] / P.ZOOM, game.at[2] / P.ZOOM)
      game.preview.anyTarget = true
      game.caption = box:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
      game.caption:SetPoint("BOTTOM", box, "TOPLEFT", c[1] + c[3] / 2, -(c[2] + c[4]) + 6)
      game.caption:SetTextColor(.6, .6, .6)
      table.insert(list, game)
      table.insert(P.previews, game)
    end
    -- The samples draw in their own layer, which the page's scrolling does
    -- not cut off: while the box is not wholly in view they hide, so nothing
    -- of them shows outside the window (user, 22 Oct 2026).
    local W = pfUI.octoui and pfUI.octoui.W
    local watch = CreateFrame("Frame", nil, box)
    watch:SetScript("OnUpdate", function()
      if not W or not W.Visible then return end
      -- (a zoomed preview: its stage grows past the box, the box is what is seen -
      -- the samples hid as soon as you zoomed, user 26 Oct 2026)
      local vb = box.outer or box
      local l, r, t, b = W.Visible(vb)
      local k = (vb:GetEffectiveScale() or 1) / (UIParent:GetEffectiveScale() or 1)
      local whole = l and vb:GetTop() and math.abs(t - vb:GetTop() * k) < 4 and math.abs(b - vb:GetBottom() * k) < 4
      -- (while the window is resized positions come a frame late: only hide
      -- once the box has been out of view for a moment)
      if whole then this.outSince = nil elseif not this.outSince then this.outSince = GetTime() end
      local hide = this.outSince and GetTime() - this.outSince > .25
      local pick = own and own.pick or P.PreviewPick()
      for i, game in ipairs(list) do
        local off = hide or i ~= pick
        if off then
          if game:IsShown() then game:Hide() end
          if game.caption:IsShown() then game.caption:Hide() end
        else
          if not game:IsShown() then game:Show() end
          if not game.caption:IsShown() then game.caption:Show() end
          if whole then P.Fit(game) end
          P.Raise(game)
        end
      end
    end)
    return list
  end

  -- A sample's column of its box, in screen units, with a margin all round
  -- (and room for the caption at the bottom).
  function P.Column(game)
    local box = game:GetParent()
    local k = box:GetEffectiveScale() or 1
    local l, t = box:GetLeft(), box:GetTop()
    local c = game.cell
    if not (l and t and c) then return end
    local m = 6
    -- (the bottom keeps room for the caption)
    return (l + c[1] + m) * k, (l + c[1] + c[3] - m) * k, (t - c[2] - m) * k, (t - c[2] - c[4] + 20) * k
  end

  -- All visible parts of a sample (or only those of one kind), screen units.
  function P.Extent(game, what)
    local ul, ur, ut, ub
    for _, h in ipairs(game.hotlist or {}) do
      if (not what or h.what == what) and h.region:IsVisible() and h:GetLeft() then
        local k = h:GetEffectiveScale() or 1
        ul = math.min(ul or h:GetLeft() * k, h:GetLeft() * k)
        ur = math.max(ur or h:GetRight() * k, h:GetRight() * k)
        ut = math.max(ut or h:GetTop() * k, h:GetTop() * k)
        ub = math.min(ub or h:GetBottom() * k, h:GetBottom() * k)
      end
    end
    return ul, ur, ut, ub
  end

  -- Keeps every part of a sample inside its column (user, 22 Oct 2026: "the
  -- plates should sit inside better"): a sample whose parts stick out
  -- shrinks a little each frame; one with room to spare grows back to full.
  function P.Fit(game)
    local cl, cr, ct, cb = P.Column(game)
    local ul, ur, ut, ub = P.Extent(game)
    if not cl or not ul then return end
    local fit = game.fit or P.ZOOM
    if ul < cl or ur > cr or ut > ct or ub < cb then
      fit = math.max(.45, fit * .97)
    elseif fit < P.ZOOM and ul - cl > 10 and cr - ur > 10 and ct - ut > 10 and ub - cb > 10 then
      fit = math.min(P.ZOOM, fit * 1.01)
    end
    if fit ~= game.fit then
      game.fit = fit
      game:SetScale(fit)
      -- its place in the box stays (offsets count in the sample's own scale)
      game:ClearAllPoints()
      game:SetPoint("TOP", game:GetParent(), "TOPLEFT", game.at[1] / fit, game.at[2] / fit)
    end
  end

  -- ---------------------------------------------------------------- wrap pfUI's nameplates

  local OnConfigChange = NP.OnConfigChange
  NP.OnConfigChange = function(frame)
    OnConfigChange(frame)
    P.Configure(frame and frame.nameplate)
    if frame and frame.preview then P.Raise(frame) end
  end

  local OnDataChanged = NP.OnDataChanged
  NP.OnDataChanged = function(self, plate)
    -- our aura rows replace pfUI's debuff row: it skips its own (and its
    -- scan) while they are on; the setting is put back even on an error
    if S.enable == "1" and S.auras == "1" and C.nameplates.showdebuffs == "1" then
      C.nameplates.showdebuffs = "0"
      local good, err = pcall(OnDataChanged, self, plate)
      C.nameplates.showdebuffs = "1"
      if not good then error(err) end
    else
      OnDataChanged(self, plate)
    end
    if plate and not plate.octo then return end
    P.Update(plate)
    P.Fill(plate)
    if plate.parent and plate.parent.preview then P.Raise(plate.parent) end
  end

  -- Calm plates redraw C.plates.calmfps times a second instead of on every
  -- frame (idea from the ClassicAPI pfUI fork, which throttles plates by kind):
  -- pfUI's OnUpdate and our Tick both read a dozen things per plate per frame.
  -- Health is event-driven (OnValueChanged), so only these need every frame:
  -- the target (and the plate just leaving it), queued events, mouseover,
  -- casts, anything animating (o.busy, set by P.Tick), previews and the test.
  -- (24 Dec 2026, user: "a big AoE fight ... 100 adds getting aoed") The calm plates share one amount of work: up to
  -- CROWD plates each gets calmfps, more of them take turns (100 plates: 5 a second each, never under 3), so 100 adds
  -- cost about what 30 do. (later that day: "1000 adds") a plate between two redraws is one short look (NP.OnUpdate), its
  -- full refresh comes once a second at the slowest, and a mob that starts a cast is redrawn at once (Wake). What is the same for every plate in a frame is asked once a frame, not once a plate.
  P.CROWD = 30
  local crowd = { n = 0, up = 0, every = 1 / 30, now = 0, guids = {}, ng = 0 }
  P.crowd = crowd
  function P.CrowdFps(n, fps)
    if n <= P.CROWD then return fps end
    -- (24 Dec 2026, the real fight: 140 plates still took 900 redraws a second; hits move the bars at once anyway)
    return math.min(fps, math.max(3, fps * P.CROWD / n * (n > 60 and .6 or 1)))
  end
  local function CrowdFrame()
    local fps = tonumber(S.calmfps) or 30
    crowd.n, crowd.up = crowd.up, 0
    NP.frame = NP.frame + 1
    crowd.off = fps >= 60 or S.enable ~= "1"
    crowd.every = 1 / P.CrowdFps(crowd.n, fps)
    crowd.target, crowd.mouse, crowd.test = UnitExists("target"), UnitExists("mouseover"), P.Testing()
    NP.crowd = not crowd.off and not crowd.test and crowd.n > P.CROWD
    NP.tickevery = NP.crowd and math.max(.4, math.min(1, crowd.n / 300)) or .4
    -- (a new target or mouseover: every plate looks at itself for a moment, the game changes alpha and glow around then)
    crowd.now = GetTime()
    crowd.sleep = NP.crowd and crowd.now >= (crowd.wake or 0)
    if not NP.crowd and next(crowd.guids) then crowd.guids, crowd.ng = {}, 0 end
  end
  -- (no parent: it counts while the interface is hidden too)
  local counter = CreateFrame("Frame")
  counter:RegisterEvent("PLAYER_TARGET_CHANGED")
  counter:RegisterEvent("UPDATE_MOUSEOVER_UNIT")
  pcall(counter.RegisterEvent, counter, "UNIT_CASTEVENT")
  counter:SetScript("OnEvent", function()
    if event == "UNIT_CASTEVENT" then
      -- (SuperWoW: who starts casting; the plate it was last seen on)
      local plate = (arg3 == "START" or arg3 == "CHANNEL") and crowd.guids[arg1 or ""]
      if plate then plate.calmAt = 0 end
      return
    end
    local mouse, guid = UnitExists("mouseover")
    crowd.target, crowd.mouse = UnitExists("target"), mouse
    -- (24 Dec 2026, timed in the real fight: the mouse was over somebody new 1.8 times a FRAME, bots running under it, so
    -- no plate ever slept) SuperWoW names the unit: its plate alone looks up. The one just left is awake anyway.
    if event == "UPDATE_MOUSEOVER_UNIT" and P.SuperWoW() and (guid or not mouse) then
      local plate = guid and crowd.guids[guid]
      if plate then plate.calmAt = 0 end
      return
    end
    crowd.wake, crowd.sleep = GetTime() + .1, nil
  end)
  counter:SetScript("OnUpdate", CrowdFrame)

  -- (calmAt in the future = asleep until then; anything that has to redraw on every frame sets it to 0)
  function P.Calm(parent, plate)
    crowd.up = crowd.up + 1
    if crowd.off then return end
    local o = plate.octo
    local asleep = plate.calmAt or 0
    plate.calmAt = 0
    if plate.istarget or plate.eventcache or parent.preview or not o or o.busy then return end
    if plate.castbar:IsShown() or plate.cache.mouseover then return end
    if crowd.target and parent:GetAlpha() == 1 then return end
    if crowd.mouse and plate.original.glow and plate.original.glow:IsShown() then return end
    if crowd.test then return end
    local now = GetTime()
    if asleep > now then plate.calmAt = asleep return true end
    -- (a little early or late each time: plates that came up together would all redraw in the same frame for ever)
    plate.calmAt = now + crowd.every * (.75 + math.random() * .5)
  end

  -- may a hit in a crowd move the bar and its text alone? Not when it takes the mob into (or out of) execute range
  function NP.QuickOk(plate, hp, maxhp)
    local o = plate.octo
    if not o or o.anim then return false end
    if S.enable ~= "1" then return true end
    local ex = (o.kind == "enemynpc" or o.kind == "enemyplayer") and P.ExecutePct()
    if not ex then return not o.exlow end
    if S.executemark == "1" and P.OWNFILL then return false end
    return (maxhp > 0 and hp / maxhp * 100 <= ex) == (o.exlow or false)
  end

  -- Battleground filters (16 Nov 2026, user: "Enemy name plates only / Ignore enemy pet nameplates /
  -- only show enemy nameplates ignore all NPCs ... give us everything possible"). C.plates.bg_*: where
  -- (bg / arena / everywhere else), what to hide (enemy NPCs, pets, totems; friendly players, NPCs, pets;
  -- neutral), what always stays (target, casting, raid mark). Enemy players are never hidden. Kind from the
  -- game bar's colour (red enemy, green friendly NPC, blue friendly player, yellow neutral); player from
  -- pfUI's cache (UnitIsPlayer while targeted / moused over, or SuperWoW's GUID) or pfUI_playerDB; pet =
  -- SuperWoW GUID controlled by a player (without SuperWoW pets count as NPCs). Hidden = alpha 0 and no
  -- clicks (bg_nameonly: only the bar goes).
  -- Pet names (17 Nov 2026, user: pets still showed in battlegrounds with the pet switches on). A friendly
  -- pet's bar is BLUE like a friendly player's, so every blue plate counted as a player. Names of pets:
  -- your own, party / raid pets (refreshed every 2 s), and any unit seen as target / mouseover that a
  -- player controls but is not a player (enemy pets without SuperWoW). Players' names are never pets.
  P.petNames = P.petNames or {}
  P.groupPets = {}
  P.petsAt = 0
  function P.NotePet(unit)
    if not UnitExists(unit) or UnitIsPlayer(unit) then return end
    if not (UnitPlayerControlled and UnitPlayerControlled(unit)) then return end
    local n = (UnitName(unit))
    if n and n ~= "" then
      -- (25 Nov 2026, code review: never emptied) a fresh list after 400 names
      P.petN = (P.petN or 0) + (P.petNames[n] and 0 or 1)
      if P.petN > 400 then P.petNames, P.petN = {}, 1 end
      P.petNames[n] = true
    end
  end
  function P.GroupPets()
    local now = GetTime()
    if now < P.petsAt then return P.groupPets end
    P.petsAt = now + 2
    local t = {}
    local function add(u)
      if UnitExists(u) then
        local n = (UnitName(u))
        if n and n ~= "" then t[n] = true end
      end
    end
    add("pet")
    for i = 1, 4 do add("partypet" .. i) end
    for i = 1, (GetNumRaidMembers and GetNumRaidMembers() or 0) do add("raidpet" .. i) end
    P.groupPets = t
    return t
  end
  function P.IsPetName(name)
    if not name or name == "" then return end
    if pfUI_playerDB and pfUI_playerDB[name] and pfUI_playerDB[name].class then return end
    return P.GroupPets()[name] or P.petNames[name]
  end
  local petwatch = CreateFrame("Frame")
  petwatch:RegisterEvent("PLAYER_TARGET_CHANGED")
  petwatch:RegisterEvent("UPDATE_MOUSEOVER_UNIT")
  petwatch:SetScript("OnEvent", function()
    P.NotePet(event == "PLAYER_TARGET_CHANGED" and "target" or "mouseover")
  end)

  -- (24 Dec 2026: 26 totem names searched for every plate at every update) once per name
  local totemName, ntotemName = {}, 0
  function P.FilterKind(plate)
    local hb = plate.original and plate.original.healthbar
    if not hb then return end
    local r, g, b = hb:GetStatusBarColor()
    r, g, b = r or 0, g or 0, b or 0
    local guid = (P.SuperWoW() or superwow_active) and plate.parent and plate.parent.GetName and plate.parent:GetName(1)
    if guid == "" then guid = nil end
    local name = plate.cache and plate.cache.name or (plate.name and plate.name:GetText()) or ""
    local isPet
    if guid and UnitExists(guid) then
      isPet = not UnitIsPlayer(guid) and UnitPlayerControlled and UnitPlayerControlled(guid) and true
    else
      isPet = P.IsPetName(name) and true
    end
    local isPlayer = not isPet and ((plate.cache and plate.cache.player == "PLAYER")
      or (guid and UnitIsPlayer(guid))
      or (pfUI_playerDB and pfUI_playerDB[name] and pfUI_playerDB[name].class and true))
    local isTotem
    if not isPlayer and L and L["totems"] then
      isTotem = totemName[name]
      if isTotem == nil then
        isTotem = false
        for totem in pairs(L["totems"]) do
          if string.find(name, totem, 1, true) then isTotem = true break end
        end
        if ntotemName > 300 then totemName, ntotemName = {}, 0 end
        totemName[name], ntotemName = isTotem, ntotemName + 1
      end
    end
    local side
    if r > .9 and g > .9 and b < .2 then side = "neutral"
    elseif r > .9 and g < .2 and b < .2 then side = "enemy"
    elseif b > .9 and r < .2 and g < .2 then side = "friend" isPlayer = not isPet
    elseif g > .9 and r < .2 and b < .2 then side = "friend"
    else side = "enemy" end
    if side == "enemy" then
      if isPlayer then return "enemyplayer" end
      if isTotem then return "enemytotem" end
      if isPet then return "enemypet" end
      -- (27 Nov 2026, Khijazi: "Can't see nameplates on enemies ... unless I have them targeted") without SuperWoW an
      -- enemy player nobody targeted or moused over is unknown, and counted as an NPC it was hidden. Only a plate
      -- known to be an NPC (pfUI's cache from target / mouseover, or SuperWoW's GUID) is one; an unknown red
      -- plate stays, since it may be a player
      local npc = (plate.cache and plate.cache.player == "NPC") or (guid and UnitExists(guid) and not UnitIsPlayer(guid))
      if not npc then return "enemyplayer" end
      return "enemynpc"
    elseif side == "friend" then
      if isPlayer then return "friendplayer" end
      if isPet then return "friendpet" end
      return "friendnpc"
    end
    return "neutral"
  end
  -- (27 Dec 2026, Morlitanan: no plates on the mobs of Alterac Valley; user: "we need it optional") the one battleground
  -- full of mobs: with bg_avmobs they keep their plates there, whatever the three NPC boxes say
  P.AV = { ["Alterac Valley"] = true, ["Альтеракская долина"] = true, ["Альтеракская Долина"] = true, ["Alteractal"] = true,
    ["Vallée d'Alterac"] = true, ["Valle de Alterac"] = true, ["奥特兰克山谷"] = true, ["奧特蘭克山谷"] = true, ["알터랙 계곡"] = true }
  local AVMOB = { enemynpc = true, friendnpc = true, neutral = true }
  local zoneAt, zoneBy, zoneIs, zoneAV
  function P.FilterOn()
    if S.bg_on ~= "1" then return false end
    -- (asked for every plate: worked out once for all of a frame; GetTime moves on within one)
    local now = GetTime()
    local ask = pfUI.context and pfUI.context.Zone
    if not zoneAt or now < zoneAt or now - zoneAt > .01 or zoneBy ~= ask then
      zoneAt, zoneBy, zoneIs = now, ask, ask and ask() or "world"
      zoneAV = S.bg_avmobs == "1" and zoneIs == "bg" and P.AV[GetRealZoneText() or ""]
    end
    local z = zoneIs
    if z == "bg" then return S.bg_bg == "1" end
    if z == "arena" then return S.bg_arena == "1" end
    return S.bg_world == "1"
  end
  function P.Filtered(plate)
    if not plate or (plate.parent and plate.parent.preview) or not P.FilterOn() then return false end
    if S.bg_keeptarget == "1" and plate.istarget then return false end
    if S.bg_keepmark == "1" and plate.raidicon and plate.raidicon:IsShown() then return false end
    if S.bg_keepcasting == "1" and plate.castbar and plate.castbar:IsShown() then return false end
    local kind = P.FilterKind(plate)
    if not kind or kind == "enemyplayer" or zoneAV and AVMOB[kind] then return false end
    return S["bg_" .. kind] == "1"
  end
  -- Other add-ons' frames on the same game plate (17 Nov 2026, user: the filter "should hard over write any
  -- other addon"): while a plate is filtered they are held at alpha 0 (their own alpha noted once and put back
  -- when the plate shows again). Only the plate's direct children; the game's own bars are left alone.
  function P.HideOthers(parent, plate, on)
    if not parent.GetChildren then return end
    local own = plate.original or {}
    local held = parent.octoHeld
    if on then
      local now = GetTime()
      if not held or (parent.octoHeldAt or 0) <= now then
        -- look for new frames once a second; between looks only the ones known are held at 0
        held = held or {}
        parent.octoHeld = held
        parent.octoHeldAt = now + 1
        local kids = { parent:GetChildren() }
        for _, k in ipairs(kids) do
          if k ~= plate and k ~= own.healthbar and k ~= own.castbar and k.GetAlpha and held[k] == nil then
            held[k] = k:GetAlpha()
          end
        end
      end
      for k in pairs(held) do
        if k:GetAlpha() ~= 0 then k:SetAlpha(0) end
      end
    elseif held then
      for k, a in pairs(held) do if k.SetAlpha then k:SetAlpha(a) end end
      parent.octoHeld = nil
    end
  end
  function P.ApplyFilter(parent, plate)
    if not plate then return end
    local hide = P.Filtered(plate)
    if hide then
      if S.bg_nameonly == "1" then
        if plate.health and plate.health:IsShown() then plate.health:Hide() plate.octoHidHealth = true end
      else
        plate:SetAlpha(0)
        if parent.EnableMouse then parent:EnableMouse(false) end
        P.HideOthers(parent, plate, true)
      end
      plate.octoFiltered = true
    elseif plate.octoFiltered then
      plate.octoFiltered = nil
      P.HideOthers(parent, plate, false)
      if parent.EnableMouse then parent:EnableMouse(true) end
      if plate:GetAlpha() == 0 then plate:SetAlpha(1) end
      if plate.octoHidHealth then plate.octoHidHealth = nil if plate.health then plate.health:Show() end end
    end
  end

  local OnUpdate = NP.OnUpdate
  NP.OnUpdate = function(frame)
    local parent = frame or this
    local plate = parent and parent.nameplate
    if plate and plate.hitDue then
      plate.hitDue, plate.hitAt = nil, nil
      if not NP.QuickHealth(plate) then NP:OnDataChanged(plate) end
    end
    if crowd.sleep and plate and plate.calmAt and plate.calmAt > crowd.now and not plate.eventcache and not plate.octoFiltered then
      crowd.up = crowd.up + 1
      return
    end
    if plate and P.Calm(parent, plate) then
      -- a filtered plate stays hidden between redraws, whatever else touched it
      if plate.octoFiltered and S.bg_nameonly ~= "1" then
        if plate:GetAlpha() ~= 0 then plate:SetAlpha(0) end
        P.HideOthers(parent, plate, true)
      end
      return
    end
    OnUpdate(frame)
    if parent then P.Tick(parent.nameplate) P.ApplyFilter(parent, parent.nameplate) end
    if crowd.sleep and plate then
      -- (now casting, growing or animating: every frame from here on)
      if plate.istarget or plate.cache.mouseover or plate.octo and plate.octo.busy or plate.castbar:IsShown() then plate.calmAt = 0 end
      local g = P.SuperWoW() and parent.GetName and parent:GetName(1)
      if g and crowd.guids[g] ~= plate then
        if crowd.ng > 2000 then crowd.guids, crowd.ng = {}, 0 end
        crowd.guids[g], crowd.ng = plate, crowd.ng + 1
      end
    end
  end

  local UpdateConfig = NP.UpdateConfig
  NP.UpdateConfig = function(a1, a2)
    ReadColors()
    ReadTanks()
    UpdateConfig(a1, a2)
  end

  -- Settings changed on our pages. pfUI's UpdateConfig also re-applies "show
  -- on enemies / friends", which switched plates the V key had turned on off
  -- (user, 21 Oct): only the Show tick boxes do that (P.ApplyShow).
  function P.Refresh()
    local SetGameVariables = NP.SetGameVariables
    NP.SetGameVariables = function() end
    NP.UpdateConfig()
    NP.SetGameVariables = SetGameVariables
    for _, game in ipairs(P.previews) do
      NP.OnConfigChange(game)
      local box = game:GetParent()
      if box and box.grid then box.grid.Apply() end
    end
  end
  -- (10 Dec 2026) clean names and marks over friends on / off: friendly plates go with it, enemy plates stay as they are
  function P.SetClean(on)
    S.cleanfriends = on and "1" or "0"
    P.Refresh()
    if S.enable ~= "1" then return end
    if on or C.nameplates.showfriendly == "1" then
      _G.FRIENDNAMEPLATES_ON = true
      ShowFriendNameplates()
    else
      _G.FRIENDNAMEPLATES_ON = nil
      HideFriendNameplates()
    end
  end
  function P.ApplyShow()
    NP.UpdateConfig()
    for _, game in ipairs(P.previews) do NP.OnConfigChange(game) end
  end

  -- One-click looks ("skins"): { key, label, { plates keys }, { nameplates keys } }.
  -- Each sets bars, border skin, text, sizes and target marker; colours stay.
  local OCTO = pfUI_DIR .. "img\\plates\\"
  local PRESETS = {
    { "plater", "Plater", {
        bartexture = OCTO .. "bar-soft", skin = "pfui", indicator = "arrows", castlayout = "plater", castheight = "12",
        size_target = "110", size_ooc = "90", size_enemyplayer = "100", size_friendlynpc = "80", size_friendlyplayer = "80" },
      { width = "130", heighthealth = "12", showhp = "1", hptextpos = "CENTER", hptextformat = "percent",
        targetglow = "0", targetzoom = "0" } },
    { "slim", "Slim", {
        bartexture = OCTO .. "bar-flat", skin = "pfui", indicator = "corners", castlayout = "plater", castheight = "8",
        size_target = "105", size_ooc = "90", size_enemyplayer = "100", size_friendlynpc = "80", size_friendlyplayer = "80" },
      { width = "110", heighthealth = "6", showhp = "0", targetglow = "0", targetzoom = "0" } },
    { "elvui", "ElvUI", {
        bartexture = pfUI_DIR .. "img\\bar_elvui", skin = "shadow", indicator = "corners", castlayout = "plater",
        castheight = "10", size_target = "105", size_ooc = "100", size_enemyplayer = "100", size_friendlynpc = "80", size_friendlyplayer = "80" },
      { width = "125", heighthealth = "10", showhp = "1", hptextpos = "RIGHT", hptextformat = "percent",
        targetglow = "0", targetzoom = "0" } },
    { "big", "Big and bold", {
        bartexture = OCTO .. "bar-gloss", skin = "thick", indicator = "arrows", castlayout = "plater", castheight = "14",
        size_target = "115", size_ooc = "90", size_enemyplayer = "100", size_friendlynpc = "75", size_friendlyplayer = "75" },
      { width = "150", heighthealth = "16", showhp = "1", hptextpos = "CENTER", hptextformat = "curperc",
        targetglow = "0", targetzoom = "0" } },
    { "neon", "Neon", {
        bartexture = OCTO .. "bar-glass", skin = "neon", indicator = "underglow", castlayout = "plater", castheight = "10",
        size_target = "110", size_ooc = "90", size_enemyplayer = "100", size_friendlynpc = "80", size_friendlyplayer = "80" },
      { width = "130", heighthealth = "10", showhp = "1", hptextpos = "CENTER", hptextformat = "percent",
        targetglow = "0", targetzoom = "0" } },
    { "classic", "Classic", {
        bartexture = "Interface\\TargetingFrame\\UI-StatusBar", skin = "gold", indicator = "chevrons", castlayout = "plater",
        castheight = "10", size_target = "110", size_ooc = "100", size_enemyplayer = "100", size_friendlynpc = "85", size_friendlyplayer = "85" },
      { width = "120", heighthealth = "10", showhp = "0", targetglow = "0", targetzoom = "0" } },
    { "pvp", "PvP", {
        bartexture = OCTO .. "bar-split", skin = "accent", indicator = "chevrons", castlayout = "plater", castheight = "12",
        size_target = "115", size_ooc = "100", size_enemyplayer = "115", size_friendlynpc = "70", size_friendlyplayer = "75" },
      { width = "135", heighthealth = "12", showhp = "1", hptextpos = "RIGHT", hptextformat = "percent",
        enemyclassc = "1", targetglow = "0", targetzoom = "0" } },
    { "pfui", "UpsiUI", {
        bartexture = pfUI_DIR .. "img\\bar", skin = "pfui", indicator = "none", castlayout = "pfui", castheight = "8",
        size_target = "100", size_ooc = "100", size_enemyplayer = "100", size_friendlynpc = "100", size_friendlyplayer = "100" },
      { width = "120", heighthealth = "8", showhp = "0", hptextpos = "RIGHT", hptextformat = "curmaxs",
        targetglow = "1" } },
  }
  P.PRESETS = PRESETS

  function P.ApplyPreset(key)
    for _, p in ipairs(PRESETS) do
      if p[1] == key then
        for k, v in pairs(p[3]) do S[k] = v end
        for k, v in pairs(p[4]) do C.nameplates[k] = v end
        C.nameplates.heightcast = p[3].castheight
      end
    end
    P.Refresh()
  end

  -- Every nameplate setting back to a fresh install (user, 22 Oct 2026: "a
  -- reset all back to out of the box"): pfUI's own nameplate settings and
  -- ours are emptied in place (other code holds these tables), pfUI fills
  -- in its defaults, then the Plater look as on a first load.
  function P.ResetAll()
    for _, t in ipairs({ C.plates, C.nameplates }) do
      for k in pairs(t) do t[k] = nil end
    end
    pfUI:LoadConfig()
    S.firstlook = "1"
    P.ApplyPreset("plater")
  end

  -- the look whose settings are all still as it set them (nil = your own mix)
  function P.CurrentLook()
    for _, p in ipairs(PRESETS) do
      local same = true
      for k, v in pairs(p[3]) do if S[k] ~= v then same = false end end
      for k, v in pairs(p[4]) do if C.nameplates[k] ~= v then same = false end end
      if same then return p[1], p[2] end
    end
  end

  ReadColors()
  ReadTanks()

  -- once: Plater's look (the user asked for Plater's nameplates)
  if S.firstlook ~= "1" then
    S.firstlook = "1"
    P.ApplyPreset("plater")
  end

  -- (11 Nov 2026) /pfplateprobe: the health bar still flashes full for a moment when you target
  -- someone, after two fixes that guessed at the cause. This records, every frame for 0.8 s after
  -- the next target change, what each shown plate's bar holds (value, min, max), what the game's
  -- own plate bar holds, the bar's width, the fill picture's drawn width and the plate's scale.
  -- A line is printed only when something changed, and the whole record is kept in
  -- pfUI_cache.plateprobe (WTF ... SavedVariables\pfUI.lua after a /reload).
  local probe = CreateFrame("Frame")
  probe:Hide()
  local function R(v) return v and (math.floor(v * 10 + .5) / 10) or "-" end
  local function Line(plate)
    local hb = plate.health
    if not hb then return end
    local v, mn, mx = hb:GetValue(), hb:GetMinMaxValues()
    local ob = plate.original and plate.original.healthbar
    local ov, omn, omx
    if ob then ov = ob:GetValue() omn, omx = ob:GetMinMaxValues() end
    local tex = hb.GetStatusBarTexture and hb:GetStatusBarTexture()
    local tw = tex and tex.GetWidth and tex:GetWidth()
    local tl, tr = tex and tex.GetLeft and tex:GetLeft(), tex and tex.GetRight and tex:GetRight()
    local fill = plate.octo and plate.octo.fill
    local placed = ""
    local hl, hr = hb:GetLeft(), hb:GetRight()
    return string.format("%s%s v%s/%s-%s orig%s/%s-%s w%s barLR%s fillW%s fillLR%s sc%s a%s pts%s%s%s",
      plate.istarget and "*" or " ", tostring(plate.name and plate.name:GetText() or "?"),
      R(v), R(mn), R(mx), R(ov), R(omn), R(omx), R(hb:GetWidth()), (hl and hr) and R(hr - hl) or "-", R(tw),
      (tl and tr) and R(tr - tl) or "-", R(plate:GetScale()), R(tex and tex:GetAlpha()),
      tostring(tex and tex.GetNumPoints and tex:GetNumPoints() or "-"), placed,
      (fill and fill:IsShown()) and " ownfill" or "")
  end
  probe:SetScript("OnEvent", function()
    -- (clearing the target fires it too: wait for a real one - or, for "/pfplateprobe clear", for the clearing)
    if (this.mode == "clear") == (UnitExists("target") and true or false) then return end
    this.start, this.last, this.log = GetTime(), {}, {}
    _G.pfUI_cache = _G.pfUI_cache or {}
    _G.pfUI_cache.plateprobe = this.log
    this:Show()
    this:UnregisterEvent("PLAYER_TARGET_CHANGED")
    DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r plate probe: recording...")
  end)
  probe:SetScript("OnUpdate", function()
    local t = GetTime() - this.start
    local plates = P.Fx and P.Fx.Plates and P.Fx.Plates() or {}
    for _, plate in ipairs(plates) do
      local ok, l = pcall(Line, plate)
      if ok and l and this.last[plate] ~= l then
        this.last[plate] = l
        local s = string.format("%4dms %s", t * 1000, l)
        table.insert(this.log, s)
        if table.getn(this.log) <= 40 then DEFAULT_CHAT_FRAME:AddMessage(s) end
      end
    end
    if t > .8 then
      this:Hide()
      DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r plate probe: done, " .. table.getn(this.log)
        .. " lines (all kept in pfUI_cache.plateprobe; /reload writes them to the saved file).")
    end
  end)
  _G.SLASH_PFPLATEPROBE1 = "/pfplateprobe"
  _G.SlashCmdList.PFPLATEPROBE = function(msg)
    probe.mode = (string.lower(msg or "") == "clear") and "clear" or "target"
    probe:RegisterEvent("PLAYER_TARGET_CHANGED")
    DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r plate probe: " .. (probe.mode == "clear"
      and "target your friend, then clear your target (his plate on screen)."
      or "clear your target, then target your friend (his plate on screen)."))
  end
end)
