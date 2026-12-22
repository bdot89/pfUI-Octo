pfUI:RegisterModule("sct-preview", "vanilla", function ()
  -- pfUI Octo :: combat text preview (user, 22 Oct 2026: "a preview box for
  -- our SCT showing what each does, what it looks like, how it animates,
  -- where it animates ... a mock screen"). A small copy of your screen: every
  -- scroll area as an outlined box where it sits, a pretend enemy nameplate,
  -- and sample texts moving with the engine's own movements (CT.MOVE), sizes,
  -- crit styles, directions, times and speed. Every area box can be clicked
  -- (its options), dragged (moves the real area), Shift + wheel (text size)
  -- and right-clicked (22 Dec 2026: a menu - which messages show here, movement, size, remove); right-click the empty
  -- screen for an area of your own there. CT.Mini(box, onPick).
  local B = pfUI.sctB
  local CT = B and B.SCT
  local W = pfUI.octoui and pfUI.octoui.W
  if not CT or not W or not CT.MOVE then return end
  local MOVE = CT.MOVE
  local random, floor = math.random, math.floor

  local SAMPLES = {
    inc = { { "-1234", 1, .25, .25 }, { "Dodge", 1, 1, 1 }, { "-386 Fire", 1, .5, .1 } },
    out = { { "2468", 1, 1, 1 }, { "612", 1, 1, 0 }, { "Parry", .8, .8, .8 } },
    heal = { { "+850", .2, 1, .2 }, { "+120 Mana", .35, .55, 1 }, { "+Combat", 1, .2, .2 } },
    note = { { "Killing Blow!", 1, .3, .3 }, { "Clearcasting", .6, .8, 1 }, { "+15 Honor", 1, .82, 0 } },
    extra = { { "Extra", .7, .7, 1 } },
    plate = { { "1840", 1, 1, 1 }, { "977", 1, 1, 0 }, { "Miss", .8, .8, .8 } },
  }
  local EDGE = { inc = { 1, .35, .35 }, out = { 1, 1, 1 }, heal = { .35, 1, .35 }, note = { 1, .82, 0 }, extra = { .6, .6, 1 } }
  -- your own areas, each its own colour
  local OWN = { { .4, .85, 1 }, { 1, .6, .2 }, { .8, .5, 1 }, { .4, 1, .75 }, { 1, .5, .8 }, { .75, .85, .4 } }
  local function EdgeOf(key)
    local _, _, n = string.find(key, "^own(%d+)$")
    if n then return OWN[math.mod(tonumber(n) - 1, table.getn(OWN)) + 1] end
    return EDGE[key] or { 1, 1, 1 }
  end
  local STRAIGHT_ORIGIN = { vertical = true, parabola = true, sway = true, wave = true, zigzag = true, spiral = true }
  local POOL = CT.RANDOM_POOL or { "vertical", "rainbow", "horizontal", "sprinkler", "parabola", "fountain", "rainfall", "sway",
                 "wave", "zigzag", "spiral", "bounce", "comet" }

  -- B.db is filled when combat text starts; options search can build this
  -- preview before that (JCriterio, 12 Dec 2026: sct-preview.lua:30 'db' nil)
  local EMPTY = { areas = {} }
  local function DB() return (B.db and B.db.sct) or EMPTY end

  -- where texts start in an area (as the engine's Origin)
  local function Origin(a, anim, dir)
    if CT.Origin then return CT.Origin(a, anim, dir) end
    if STRAIGHT_ORIGIN[a.anim] then return (a.dir == "down") and "TOP" or "BOTTOM" end
    return "CENTER"
  end

  -- the size crits pop in with (as the engine's Step)
  local function CritScale(cs, e)
    if cs == "pow" or cs == "shake" then if e < .12 then return 2 - e / .12 end
    elseif cs == "flash" then if e < .3 then return 2 - e / .3 end
    elseif cs == "sticky" then if e < .1 then return 1.3 - e * 3 end
    elseif cs == "blizzard" then
      if e < .08 then return 1 + e / .08 * .7 elseif e < .22 then return 1.7 - (e - .08) / .14 * .5 end
      return 1.2
    elseif cs == "zoom" then
      if e < .15 then return .3 + e / .15 * .9 elseif e < .25 then return 1.2 - (e - .15) / .1 * .2 end
    end
    return 1
  end

  -- hands the wheel to the page (the game's `this`, never a pfUI-only one)
  local function PassWheel(from)
    local f = from:GetParent()
    while f and not (f.GetScript and f:GetScript("OnMouseWheel")) do f = f:GetParent() end
    if not f then return end
    local old = _G.this
    _G.this = f
    f:GetScript("OnMouseWheel")()
    _G.this = old
  end

  -- ---------------------------------------------------------------- the right-click menus
  -- (22 Dec 2026, user: "choose what messages go where all in the easy preview with right clicks on areas similar to
  -- our cdm preview")
  local function Name(key) return key == "plate" and "Over nameplates" or CT.AREA_LABEL[key] or "?" end
  local function Changed(M)
    M.Refresh()
    local O = pfUI.octoui and pfUI.octoui.Options
    if O and O.Refresh then O:Refresh() end
  end
  -- one line per kind of message, its messages beside it: ticked = shows here
  function CT.MessageLines(M, key)
    local out = {}
    for _, grp in ipairs(CT.GROUPS) do
      if grp[1] ~= "obg" or IsAddOnLoaded("OctoBG") then
        local gk = grp[1]
        local here, all = 0, 0
        for _, e in ipairs(CT.EVENTS) do
          if e.group == gk then
            local s = DB().events[e.key]
            all = all + 1
            if s and s.on and s.area == key then here = here + 1 end
          end
        end
        table.insert(out, { label = grp[2] .. (here > 0 and ("  |cff40d977" .. here .. "|r") or ""), on = here > 0, sub = function()
          local full = true
          for _, e in ipairs(CT.EVENTS) do
            local s = e.group == gk and DB().events[e.key]
            if s and not (s.on and s.area == key) then full = false end
          end
          local l = { { label = full and "Switch all of these off" or "All of these here", fn = function()
            for _, e in ipairs(CT.EVENTS) do
              if e.group == gk then if full then CT:Unsend(e.key) else CT:Send(e.key, key) end end
            end
            Changed(M)
          end }, { rule = true } }
          for _, ev in ipairs(CT.EVENTS) do
            if ev.group == gk then
              local e = ev
              local s = DB().events[e.key]
              local on = s.on and s.area == key
              -- (a short name: what is in brackets goes to the tooltip)
              local short = string.gsub(e.label, "%s*%(.-%)", "")
              local now = not s.on and "off" or Name(s.area)
              table.insert(l, { label = short .. (on and "" or ("  |cff8a8f99" .. now .. "|r")), on = on,
                tip = e.label .. "\n" .. (on and "Shows here. Click: off." or "Click: show it here. Now: " .. now .. "."), fn = function()
                  if on then CT:Unsend(e.key) else CT:Send(e.key, key) end
                  Changed(M)
                end })
            end
          end
          return l
        end })
      end
    end
    return out
  end
  -- (22 Dec 2026, user: "could we also get the glow and crit and colour behaviour in this menu") a place's crits, glow
  -- and colours: the page's own settings (CT.PlaceCtls), and the colour of every message that shows here
  local function Dot(r, g, b) return "|cff" .. string.gsub(W.Hex(r, g, b), "#", "") .. "\226\150\160|r " end
  local function Lines(what, key)
    local l = { w = 340 }
    for _, c in ipairs(CT.PlaceCtls(what, key)) do table.insert(l, W.CtlLine(c)) end
    return l
  end
  -- a choice as ticked lines
  local function Choices(l, M, c)
    local now = c.get()
    for _, o in ipairs(c.options) do
      local k = o.key
      table.insert(l, { label = W.T(o.label), on = now == k, tip = W.T(o.tip), fn = function() c.set(k) Changed(M) end })
    end
  end
  local function OnOff(v) return v and "|cff55dd66" .. W.T("On") .. "|r" or "|cffe07070" .. W.T("Off") .. "|r" end
  function CT.LookLines(M, key)
    local function T() return key == "plate" and DB().plates or DB().areas[key] end
    -- (22 Dec 2026, user: "right click menu and in options to remove or add the name")
    local function Say(label, what, tip)
      return { label = label, tip = tip, on = CT.EV.Says(key, what) and true or false, val = OnOff(CT.EV.Says(key, what)), fn = function()
        T()[what] = not CT.EV.Says(key, what)
        Changed(M)
      end }
    end
    return {
      Say("Mob or player name", "names", "\"Elder Mottled Boar: 133\". Ticked: the name is written here."),
      Say("Spell name", "spellNames", "\"133 (Shoot)\". Ticked: the spell is written here."),
      { label = "Crits", tip = "How crits appear here, how big, and which way they go.", sub = function() return Lines("crits", key) end },
      { label = "Glow", tip = "The flash behind the text here.", sub = function()
        local l = { w = 340 }
        local ctls = CT.PlaceCtls("glow", key)
        Choices(l, M, ctls[1])
        table.insert(l, { rule = true })
        table.insert(l, W.CtlLine(ctls[2]))
        return l
      end },
      { label = "Colours", tip = "The colour of crits here, and of each message.", sub = function()
        local l = { { label = "CRITS", head = true } }
        Choices(l, M, CT.PlaceCtls("colour", key)[1])
        local own = table.getn(l)
        l[own].label = Dot(CT.OwnCrit(T())) .. l[own].label
        l[own].close, l[own].fn = true, function() CT.PickOwnCrit(key, function() Changed(M) end) end
        table.insert(l, { rule = true })
        table.insert(l, { label = "MESSAGES HERE", head = true })
        local n = 0
        for _, ev in ipairs(CT.EVENTS) do
          local e = ev
          local s = DB().events[e.key]
          if s and s.on and s.area == key and (e.group ~= "obg" or IsAddOnLoaded("OctoBG")) then
            n = n + 1
            table.insert(l, { label = Dot(s.r, s.g, s.b) .. string.gsub(e.label, "%s*%(.-%)", ""), close = true,
              tip = "Click: pick its colour. The same colour as on Messages and sounds.", fn = function()
                CT.PickMessage(e.key, function() Changed(M) end)
              end })
          end
        end
        if n == 0 then table.insert(l, { label = "none yet", head = true }) end
        return l
      end },
    }
  end
  function CT.AreaLines(M, key, onPick)
    local a = DB().areas[key]
    local out = { { label = Name(key), head = true } }
    if key ~= "plate" and not a then return out end
    table.insert(out, { rule = true })
    for _, l in ipairs(CT.MessageLines(M, key)) do table.insert(out, l) end
    table.insert(out, { rule = true })
    if key == "plate" then
      for _, l in ipairs(CT.LookLines(M, key)) do table.insert(out, l) end
      table.insert(out, { label = "Its options", close = true, fn = function() if onPick then onPick("plate") end end })
      return out
    end
    local function Set(k, v) a[k] = v CT:PlaceArea(key) Changed(M) end
    table.insert(out, { label = "Movement", sub = function()
      local l = {}
      for _, m in ipairs(CT.MOVES) do
        local mm = m
        table.insert(l, { label = mm.label, on = a.anim == mm.key, tip = mm.tip, fn = function() Set("anim", mm.key) end })
      end
      return l
    end })
    table.insert(out, { label = "Text size: " .. a.size, sub = function()
      local l = {}
      for _, n in ipairs({ 12, 14, 16, 18, 20, 22, 24, 28, 32 }) do
        local nn = n
        table.insert(l, { label = tostring(nn), on = a.size == nn, fn = function() Set("size", nn) end })
      end
      return l
    end })
    for _, l in ipairs(CT.LookLines(M, key)) do table.insert(out, l) end
    table.insert(out, { label = "Show this area", on = a.enabled, val = OnOff(a.enabled), fn = function() Set("enabled", not a.enabled) end })
    table.insert(out, { label = "Test it", fn = function()
      CT:Show("1234", 1, 1, 1, key, {})
      CT:Show("5678", 1, .82, .2, key, { crit = true })
    end })
    table.insert(out, { label = "Name and more options", close = true, fn = function() if onPick then onPick(key) end end })
    local def = B.DEFAULTS.sct.areas[key]
    if def then
      table.insert(out, { label = "Put it back in its place", fn = function()
        a.x, a.y = def.x, def.y
        CT:PlaceArea(key)
        Changed(M)
      end })
    end
    if CT:CanRemove(key) then
      table.insert(out, { rule = true })
      table.insert(out, { label = "Remove this area", red = true, close = true, tip = "Its messages go back to their usual places.", fn = function()
        CT:RemoveArea(key)
        if onPick then onPick("inc") end
        Changed(M)
      end })
    end
    return out
  end
  function CT.AreaMenu(M, key, onPick) return W.TreeMenu(function() return CT.AreaLines(M, key, onPick) end) end
  function CT.ScreenLines(M, x, y, onPick)
    local out = { { label = "Scrolling areas", head = true }, { rule = true } }
    if table.getn(DB().own or {}) < CT.MAX_OWN then
      table.insert(out, { label = "New area here", close = true, tip = "An area of your own. Right-click it to pick what shows in it.", fn = function()
        local key = CT:NewArea(x, y)
        Changed(M)
        if key and onPick then onPick(key) end
      end })
    else
      table.insert(out, { label = CT.MAX_OWN .. " own areas is the most", head = true })
    end
    if (DB().gone or {}).heal then
      table.insert(out, { label = "Bring back Healing and power", fn = function() CT:BringHealing() Changed(M) end })
    end
    table.insert(out, { label = CT:Testing() and "Stop the test" or "Test everything", fn = function() CT:TestMode(not CT:Testing()) end })
    return out
  end
  function CT.ScreenMenu(M, x, y, onPick) return W.TreeMenu(function() return CT.ScreenLines(M, x, y, onPick) end) end

  -- mode (22 Dec 2026, user: "they all need to be perfect and unique to their page"):
  --   nil        the small screen with every area (Scrolling areas)
  --   "plate"    one big enemy nameplate, its numbers rising from it at their real size (Over plates)
  --   "letters"  hits, crits, healing and alerts side by side at their real size (Looks and letters)
  function CT.Mini(box, onPick, mode)
    local M = { live = {}, pool = {}, rects = {}, next = {}, mode = mode }
    local BW, BH = box:GetWidth() or 640, box:GetHeight() or 320
    local SW, SH = UIParent:GetWidth() or 1920, UIParent:GetHeight() or 1080
    if SW < 100 then SW, SH = 1920, 1080 end
    local k = math.min((BW - 12) / SW, (BH - 12) / SH)
    M.k = k
    -- text is drawn a little bigger than true scale so it can be read
    local tk = math.min(1, k * 1.8)
    -- the drawn screen's size; a mode's stage is the whole box, its texts near their real size
    local VW, VH = SW * k, SH * k
    if mode then VW, VH, tk = BW - 12, BH - 12, .95 end
    -- (22 Dec 2026) the map shows the part of the screen your areas are in, over the whole box, so they stand apart;
    -- measured again when one was moved
    local k0 = k
    local function Fit()
      local ex, ey = 160, 120
      for _, key in ipairs(CT:Order() or CT.AREA_ORDER) do
        local a = DB().areas[key]
        local h = (a.anim == "static") and (a.size + 8) or a.height
        ex = math.max(ex, math.abs(a.x) + a.width / 2)
        ey = math.max(ey, math.abs(a.y) + h / 2)
      end
      k = math.max(k0, math.min((BW - 40) / 2 / ex, (BH - 48) / 2 / ey))
      M.k, tk = k, math.min(1, k * 1.8)
    end
    if not mode then
      Fit()
      VW, VH = BW - 12, BH - 12
    end

    -- the pretend screen: dark, a middle cross, your character, an enemy plate
    local scr = CreateFrame("Frame", nil, box)
    scr:SetWidth(VW)
    scr:SetHeight(VH)
    scr:SetPoint("CENTER", box, "CENTER", 0, 0)
    local bg = scr:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(scr)
    bg:SetTexture("Interface\\Buttons\\WHITE8X8")
    bg:SetGradient("VERTICAL", .05, .07, .09, .12, .15, .19)
    local function Line(w, h, x, y, a)
      local t = scr:CreateTexture(nil, "BORDER")
      t:SetTexture("Interface\\Buttons\\WHITE8X8")
      t:SetVertexColor(1, .82, 0, a)
      t:SetWidth(w)
      t:SetHeight(h)
      t:SetPoint("CENTER", scr, "CENTER", x, y)
    end
    if not mode then
      Line(VW, 1, 0, 0, .25)
      Line(1, VH, 0, 0, .25)
    end
    local me = scr:CreateTexture(nil, "ARTWORK")
    me:SetTexture("Interface\\AddOns\\pfUI\\img\\plates\\cp-orb")
    me:SetVertexColor(.6, .65, .75, 1)
    me:SetWidth(14)
    me:SetHeight(14)
    me:SetPoint("CENTER", scr, "CENTER", 0, 0)
    local meLabel = scr:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    meLabel:SetPoint("LEFT", me, "RIGHT", 3, 0)
    meLabel:SetText("you")
    meLabel:SetTextColor(.6, .65, .75)
    if mode then me:Hide() meLabel:Hide() end

    -- the enemy's nameplate (text set to "Nameplate" rises from it)
    local plate = CreateFrame("Button", nil, scr)
    plate:SetWidth(130 * k * 1.6)
    plate:SetHeight(8)
    plate:SetPoint("CENTER", scr, "CENTER", SW * k * .18, SH * k * .1)
    local pbg = plate:CreateTexture(nil, "BACKGROUND")
    pbg:SetAllPoints(plate)
    pbg:SetTexture("Interface\\Buttons\\WHITE8X8")
    pbg:SetVertexColor(0, 0, 0, .8)
    local pbar = plate:CreateTexture(nil, "ARTWORK")
    pbar:SetTexture("Interface\\AddOns\\pfUI\\img\\plates\\bar-soft")
    pbar:SetVertexColor(.9, .2, .2, 1)
    pbar:SetPoint("TOPLEFT", plate, "TOPLEFT", 1, -1)
    pbar:SetPoint("BOTTOMRIGHT", plate, "BOTTOMRIGHT", -30, 1)
    local pname = plate:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    pname:SetPoint("BOTTOM", plate, "TOP", 0, 1)
    pname:SetText("Enemy")
    pname:SetTextColor(1, 1, 1)
    M.plate = plate
    -- (your character and the enemy at their places on the map)
    local function PlaceUnits()
      me:SetPoint("CENTER", scr, "CENTER", 0, 0)
      plate:SetWidth(math.max(40, 110 * k))
      plate:SetPoint("CENTER", scr, "CENTER", 420 * k, 150 * k)
    end
    if not mode then PlaceUnits() end
    if mode == "plate" then
      plate:SetWidth(190)
      plate:SetHeight(15)
      plate:ClearAllPoints()
      plate:SetPoint("CENTER", scr, "CENTER", 0, -VH * .26)
      pbar:SetPoint("BOTTOMRIGHT", plate, "BOTTOMRIGHT", -50, 1)
      -- (the numbers rise over it, so its name goes under it)
      pname:ClearAllPoints()
      pname:SetPoint("TOP", plate, "BOTTOM", 0, -3)
      pname:SetText("Defias Pillager")
      plate:EnableMouse(false)
    elseif mode == "letters" then
      plate:Hide()
    end

    -- the area boxes
    local over = CreateFrame("Frame", nil, scr)
    over:SetAllPoints(scr)
    over:SetFrameLevel(scr:GetFrameLevel() + 6)

    local function Tip(f, title)
      f:SetScript("OnEnter", function()
        this.hl:Show()
        GameTooltip:SetOwner(this, "ANCHOR_TOP")
        GameTooltip:AddLine(this.key ~= "plate" and CT.AREA_LABEL[this.key] or title)
        GameTooltip:AddLine("Click: its options", 1, 1, 1)
        if this.key ~= "plate" then
          GameTooltip:AddLine("Drag: move it (the real area moves)", 1, 1, 1)
          GameTooltip:AddLine("Shift + mouse wheel: text size", 1, 1, 1)
        end
        GameTooltip:AddLine("Right-click: which messages show here, and more", 1, 1, 1)
        GameTooltip:Show()
      end)
      f:SetScript("OnLeave", function()
        this.hl:Hide()
        GameTooltip:Hide()
      end)
    end

    local function Highlight(f)
      f.hl = f:CreateTexture(nil, "HIGHLIGHT")
      f.hl:SetAllPoints(f)
      f.hl:SetTexture("Interface\\Buttons\\WHITE8X8")
      f.hl:SetVertexColor(1, 1, 1, .12)
      f.hl:Hide()
    end
    Highlight(plate)
    plate.key = "plate"
    Tip(plate, "Nameplate text")
    plate:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    plate:SetScript("OnClick", function()
      if arg1 == "RightButton" then CT.AreaMenu(M, "plate", onPick) return end
      if onPick then onPick("plate") end
    end)
    -- the empty screen: an area of your own where you click
    if not mode then
      scr:EnableMouse(true)
      scr:SetScript("OnMouseUp", function()
        if arg1 ~= "RightButton" then return end
        local cx, cy = GetCursorPosition()
        local sx, sy = scr:GetCenter()
        local s = scr:GetEffectiveScale() or 1
        CT.ScreenMenu(M, sx and (cx / s - sx) / k or 0, sy and (cy / s - sy) / k or 0, onPick)
      end)
    end

    -- an area's box from its settings
    function M.Place(key)
      local a = DB().areas[key]
      local r = M.rects[key]
      if not a or not r then return end
      local h = (a.anim == "static") and (a.size + 8) or a.height
      r:SetWidth(math.max(8, a.width * k))
      r:SetHeight(math.max(6, h * k))
      r:ClearAllPoints()
      r:SetPoint("CENTER", scr, "CENTER", a.x * k, a.y * k)
      local c = EdgeOf(key)
      local on = a.enabled
      r:SetBackdropColor(c[1], c[2], c[3], on and .08 or .03)
      r:SetBackdropBorderColor(c[1], c[2], c[3], on and .85 or .3)
      r.label:SetText(CT.AREA_LABEL[key] .. (on and "" or " (off)"))
      r.label:SetTextColor(c[1], c[2], c[3], on and 1 or .5)
    end

    local function Rect(key)
      local r = CreateFrame("Button", nil, over)
      r.key = key
      r:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1,
                      insets = { left = 0, right = 0, top = 0, bottom = 0 } })
      r.label = r:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
      r.label:SetPoint("BOTTOM", r, "TOP", 0, 1)
      Highlight(r)
      Tip(r, "Combat text: " .. CT.AREA_LABEL[key])
      r:RegisterForClicks("LeftButtonUp", "RightButtonUp")
      r:SetScript("OnMouseDown", function()
        if arg1 ~= "LeftButton" then return end
        local a = DB().areas[this.key]
        local cx, cy = GetCursorPosition()
        this.from = { cx, cy, a.x, a.y }
        this.dragged = nil
        this:SetScript("OnUpdate", function()
          local d = this.from
          if not d then return end
          local x, y = GetCursorPosition()
          local s = (this:GetEffectiveScale() or 1) * k
          local dx, dy = (x - d[1]) / s, (y - d[2]) / s
          if not this.dragged and math.abs(dx) + math.abs(dy) < 6 / k then return end
          this.dragged = true
          local a = DB().areas[this.key]
          -- the whole area stays on the screen
          local hw, hh = a.width / 2, ((a.anim == "static") and (a.size + 8) or a.height) / 2
          a.x = floor(math.max(-SW / 2 + hw, math.min(SW / 2 - hw, d[3] + dx)) + .5)
          a.y = floor(math.max(-SH / 2 + hh, math.min(SH / 2 - hh, d[4] + dy)) + .5)
          M.Place(this.key)
          if (this.at or 0) < GetTime() then
            this.at = GetTime() + .1
            CT:PlaceArea(this.key)
          end
        end)
      end)
      r:SetScript("OnMouseUp", function()
        this.from = nil
        this:SetScript("OnUpdate", nil)
        if this.dragged then CT:PlaceArea(this.key) M.Sync() end
      end)
      r:SetScript("OnClick", function()
        if this.dragged then this.dragged = nil return end
        local key = this.key
        if arg1 == "RightButton" then
          CT.AreaMenu(M, key, onPick)
        elseif onPick then
          onPick(key)
        end
      end)
      r:EnableMouseWheel(true)
      r:SetScript("OnMouseWheel", function()
        if IsShiftKeyDown() then
          local a = DB().areas[this.key]
          a.size = math.max(8, math.min(48, (a.size or 20) + (arg1 or 0)))
          M.Place(this.key)
          CT:PlaceArea(this.key)
        else
          PassWheel(this)
        end
      end)
      M.rects[key] = r
      return r
    end
    -- a box for every area there is now, none for one that was removed
    function M.Sync()
      if mode then return end
      Fit()
      PlaceUnits()
      local have = {}
      for i = 1, table.getn(CT.AREA_ORDER) do
        local key = CT.AREA_ORDER[i]
        have[key] = true
        local r = M.rects[key] or Rect(key)
        M.Place(key)
        r:Show()
      end
      for key, r in pairs(M.rects) do if not have[key] then r:Hide() end end
      M.have = have
    end
    M.Sync()

    -- the moving texts, on top of everything
    local top = CreateFrame("Frame", nil, scr)
    top:SetAllPoints(scr)
    top:SetFrameLevel(scr:GetFrameLevel() + 12)

    -- where samples come from: { key, crit = always / never, anchor }
    local spots = {}
    if mode == "plate" then
      spots[1] = { key = "plate" }
    elseif mode == "letters" then
      local cw = VW / 4
      for i, d in ipairs({ { "Hits", "out", false }, { "Crits", "out", true }, { "Healing", "heal", false }, { "Alerts", "note", false } }) do
        local a = CreateFrame("Frame", nil, scr)
        a:SetWidth(cw * .8)
        a:SetHeight(VH * .6)
        a:SetPoint("CENTER", scr, "LEFT", cw * (i - .5), VH * .04)
        local l = scr:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        l:SetPoint("BOTTOM", scr, "BOTTOMLEFT", cw * (i - .5), 4)
        l:SetText(W.T(d[1]))
        l:SetTextColor(.6, .65, .75)
        spots[i] = { key = d[2], crit = d[3], anchor = a, wide = cw * .7 }
      end
    end
    M.spots = spots
    -- (the map: one spot per area there is, and the plate)
    local function Spots()
      if mode then return spots end
      local n = table.getn(CT.AREA_ORDER)
      for i = 1, n + 1 do
        spots[i] = spots[i] or {}
        spots[i].key = CT.AREA_ORDER[i] or "plate"
      end
      for i = table.getn(spots), n + 2, -1 do table.remove(spots, i) end
      return spots
    end
    -- the messages that go to an area now (looked up again after a change)
    local function Goes(key)
      local now = GetTime()
      if not M.goes or now - M.goesAt > 1 or now < M.goesAt then
        M.goes, M.goesAt = {}, now
        for _, e in ipairs(CT.EVENTS) do
          local s = DB().events and DB().events[e.key]
          if s and s.on and e.group ~= "obg" then
            M.goes[s.area] = M.goes[s.area] or {}
            table.insert(M.goes[s.area], e.key)
          end
        end
      end
      return M.goes[key]
    end

    local function Get()
      local o = table.remove(M.pool)
      if not o then
        o = { fs = top:CreateFontString(nil, "OVERLAY"), glow = top:CreateTexture(nil, "ARTWORK") }
        o.glow:SetTexture(B.U.MEDIA .. "burst")
        o.glow:SetBlendMode("ADD")
        o.glow:SetPoint("CENTER", o.fs, "CENTER", 0, 0)
      end
      return o
    end

    -- a sample text in an area (or on the plate)
    function M.Spawn(spot)
      if type(spot) == "string" then spot = { key = spot } end
      local key = spot.key
      local db = DB()
      local a = key ~= "plate" and db.areas[key]
      local P = db.plates
      if key ~= "plate" and not a or not a and not P then return end
      if a and not a.enabled and not mode then return end
      -- (a mode shrinks only what would leave its stage: a path as high as set, up to six tenths of the box)
      local k = k
      if mode then k = math.min(1, VH * .6 / math.max(20, (a or P).height or 100)) end
      local s, crit
      if mode == "letters" then
        local list = SAMPLES[key]
        s = list[random(1, table.getn(list))]
        crit = random() < .3
      else
        -- a line of one of the messages that really go there; none go there: no text
        local g = Goes(key)
        if not g then return end
        local text, sr, sg, sb, sc = CT.EV.Sample(g[random(1, table.getn(g))])
        if not text then return end
        s, crit = { text, sr, sg, sb }, sc
      end
      if spot.crit ~= nil then crit = spot.crit end
      local o = Get()
      o.key = key
      local move, cs, size, dur, alpha
      if a then
        move, cs, size, dur, alpha = a.anim, crit and a.crit or nil, a.size * (crit and a.critScale or 1), a.time, a.alpha
        o.H, o.W = a.height * k, a.width * k
        o.d = (a.dir == "down") and -1 or 1
        o.origin = Origin(a)
      else
        move = P.hit
        cs, size, dur, alpha = crit and P.crit or nil, P.size * (crit and P.critScale or 1), P.time, 1
        o.H, o.W = P.height * k, P.width * k
        o.d = 1
        o.origin = "TOP"
      end
      -- a crit's own movement (as the engine's Show)
      local critT = crit and (a or P) or nil
      if critT then
        local path = CT.CritPath and CT.CritPath(critT, not a) or "same"
        if path == "still" then move = "pin" elseif path ~= "same" then move = path end
        if critT.critOwn then
          dur = critT.critTime or dur
          o.H, o.W = (critT.critHeight or o.H / k) * k, (critT.critWidth or o.W / k) * k
        end
      end
      if spot.wide then o.W = math.min(o.W, spot.wide) end
      if db.style == "blizzard" and not a then
        move = "vertical"
        if crit then cs = "blizzard" end
      end
      if move == "random" then move = POOL[random(1, table.getn(POOL))] end
      o.move, o.cs = move, cs
      o.feel = (a or P).feel or "steady"
      o.size = math.max(6, size * (db.scale or 1) * tk)
      o.dur = dur * ((crit and db.critLook and db.critLook.hold) or 1) / math.max(.25, db.speed or 1)
      o.alpha = alpha or 1
      -- which way, as the engine turns it (direction, side, diagonal)
      if CT.Aim then
        local critAim = critT and (critT.critOwn or (CT.CritPath and CT.CritPath(critT, not a) ~= "same"))
        local dir = CT.Aim(o, a or P, critAim, move, key == "heal")
        if a then o.origin = Origin(a, move, dir) end
      else
        o.s = (random() < .5) and -1 or 1
      end
      o.r1, o.r2, o.r3 = random(), random(), random()
      o.spr = (random() - .5) * 36
      o.slot = 0
      o.pinY = 0
      if move == "static" then
        for _, q in ipairs(M.live) do if q.key == key then q.slot = (q.slot or 0) + 1 end end
      end
      local font = (a and a.font ~= "" and a.font) or db.font
      local outline = (a and a.outline ~= "" and a.outline) or db.outline
      if crit and db.critLook and db.critLook.font ~= "" then font = db.critLook.font end
      if crit and db.critLook and db.critLook.outline ~= "same" then outline = db.critLook.outline end
      if db.style == "blizzard" then font, outline = CT.GameDamageFont(), "OUTLINE" end
      -- (the engine's own letters: whole pixels, never stretched)
      o.font, o.outline, o.pxl, o.sc, o.fsSize = B.SpyData.Font(font, db.font), outline, CT.Pixel(top), nil, nil
      CT.Letters(o, o.pxl, 1)
      local text = s[1]
      if crit and db.critLook then text = CT.Mark(db.critLook.mark, text) end
      o.fs:SetText(text)
      local r, g, b = s[2], s[3], s[4]
      if crit and db.critLook then r, g, b = CT.CritColour(a or P, r, g, b) end
      o.fs:SetTextColor(r, g, b)
      local shines, gs = false, 1
      if db.critLook then shines, gs = CT.GlowOf(a or P, crit) end
      o.shines = shines
      if shines then
        o.glowW, o.glowH = math.max((o.fs:GetStringWidth() or 0) * 1.35, o.size * 2.5) * gs, o.size * 2.4 * gs
        o.glow:SetVertexColor(r, g, b)
        o.glow:Show()
      else
        o.glow:Hide()
      end
      if db.shadow then o.fs:SetShadowOffset(1, -1) else o.fs:SetShadowOffset(0, 0) end
      o.anchor = spot.anchor or a and M.rects[key] or plate
      o.start = GetTime()
      o.fs:Show()
      table.insert(M.live, o)
    end

    -- one step of every text; false = it is over
    local function Step(o, now)
      local e = now - o.start
      if e >= o.dur then return false end
      local t = e / o.dur
      local x, y = 0, 0
      -- the engine's entrance (size + shake) and feel when it has them
      local sc, dx = 1, 0
      if CT.Entrance then
        if o.cs then sc, dx = CT.Entrance(o.cs, e) dx = dx * .5 end
      else
        sc = CritScale(o.cs, e)
      end
      if o.move ~= "pin" then
        local f = MOVE[o.move] or MOVE.vertical
        local te = t
        if CT.Ease and o.feel and o.feel ~= "steady" and o.move ~= "static" then te = CT.Ease(o.feel, t) end
        x, y = f(o, te)
        if CT.Bend then x, y = CT.Bend(o, x, y) end
        x = x + dx
      elseif o.cs == "shake" and e < .5 and not CT.Entrance then
        x = math.sin(e * 60) * 3 * (1 - e / .5)
      else
        x = dx
      end
      if sc ~= o.sc then CT.Letters(o, o.pxl, sc) o.sc = sc end
      local al = o.alpha
      local fo = math.max(.05, math.min(.9, DB().fade or .25))
      if e < .06 then al = al * e / .06 elseif t > 1 - fo then al = al * (1 - t) / fo end
      x, y = CT.Snap(o.pxl, x, y, -(o.fs:GetStringWidth() or 0) / 2, -(o.fsSize or 0) / 2)
      o.fs:ClearAllPoints()
      o.fs:SetPoint("CENTER", o.anchor, o.origin, x, y)
      -- texts that would leave the pretend screen are not drawn
      local ax, ay = o.anchor:GetCenter()
      local sx, sy = scr:GetCenter()
      if ax and sx then
        local px = ax - sx + x
        local py = ay - sy + y + ((o.origin == "TOP") and o.anchor:GetHeight() / 2 or (o.origin == "BOTTOM") and -o.anchor:GetHeight() / 2 or 0)
        if math.abs(px) > VW / 2 - 4 or math.abs(py) > VH / 2 - 4 then al = 0 end
      end
      o.fs:SetAlpha(al)
      if o.shines then
        o.glow:SetWidth(o.glowW * sc)
        o.glow:SetHeight(o.glowH * sc)
        o.glow:SetAlpha(al * ((e < .5) and (.95 - e * .9) or .5))
      end
      return true
    end

    scr:SetScript("OnUpdate", function()
      local now = GetTime()
      -- a new text in each area now and then
      for i, spot in ipairs(Spots()) do
        if (M.next[i] or 0) < now then
          local wait = .55 + random() * .8 + ((spot.key == "note") and 1 or 0)
          if mode == "plate" then wait = .3 + random() * .45 end
          M.next[i] = now + wait
          M.Spawn(spot)
        end
      end
      local i = 1
      while i <= table.getn(M.live) do
        local o = M.live[i]
        if Step(o, now) then
          i = i + 1
        else
          o.fs:Hide()
          o.glow:Hide()
          table.remove(M.live, i)
          table.insert(M.pool, o)
        end
      end
    end)

    -- settings changed elsewhere: every box again
    function M.Refresh()
      M.goes = nil
      M.Sync()
    end
    scr:SetScript("OnShow", function() M.Refresh() end)
    M.scr = scr
    return M
  end
end)
