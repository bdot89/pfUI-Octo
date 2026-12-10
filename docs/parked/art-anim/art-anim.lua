pfUI:RegisterModule("art-anim", "vanilla", function ()
  -- pfUI Octo :: animated art (6 Dec 2026; user: "can we animate any of our frames add glows etc ?", then "do all but
  -- the pipes and gears for now add a menu ingame for all this alongside the art window"). Art > Animations.
  -- The 1.12 client has no animation system: one driver frame (OnUpdate, 30 a second, only while an effect is on)
  -- moves alphas, tints and a streak's points on textures made once per frame:
  --   gem      the centre ornament of a bar outline breathes (an ADD copy of the outline's centre slice)
  --   shimmer  a light streak sweeps along a painted fill, inside the filled part only (no clipping on 1.12)
  --   lowhp    under N% health the health outline (else the frame border) pulses red
  --   boss     a boss target's frame border glows red, slowly
  --   window   the painted window frames (options, talents, character, professions, spellbook, friends) shimmer softly
  --   full     the power bar flashes when it fills up
  --   heal     the health bar flashes green on a big heal (15% or more at once)
  -- Settings in C.art (anim_*): new on a new character, off on an existing setup (api\config.lua).
  local UO = pfUI.ufExtras
  if not UO or not UO.BarArt then return end

  local AN = { frames = {}, t = 0 }
  pfUI.artAnim = AN
  setmetatable(AN.frames, { __mode = "k" })
  local WHITE = "Interface\\BUTTONS\\WHITE8X8"
  local OCTO = "Interface\\AddOns\\pfUI\\img\\octo\\"
  local TWO_PI = 6.2832

  AN.EFFECTS = { "gem", "shimmer", "lowhp", "boss", "window", "full", "heal" }
  local function On(k) return C.art and C.art["anim_" .. k] == "1" end
  local function Num(k, d) return tonumber(C.art and C.art["anim_" .. k]) or d end
  function AN.AnyOn()
    for _, k in ipairs(AN.EFFECTS) do if On(k) then return true end end
    return false
  end
  -- 0..1..0 once every `period` seconds (scaled by the speed setting)
  local function Pulse(period)
    local p = period / math.max(.2, Num("speed", 1))
    return .5 - .5 * math.cos(math.mod(AN.t, p) / p * TWO_PI)
  end

  -- ------------------------------------------------------------------ parts made once
  local function Fx(o)
    if o.octoFx then return o.octoFx end
    local fx = CreateFrame("Frame", nil, o)
    fx:SetAllPoints(o)
    fx:SetFrameLevel(o:GetFrameLevel() + 1)
    fx.gem = fx:CreateTexture(nil, "OVERLAY")
    fx.gem:SetBlendMode("ADD")
    fx.gem:Hide()
    o.octoFx = fx
    return fx
  end
  local function BarFx(sb)
    if sb.octoFx then return sb.octoFx end
    local fx = CreateFrame("Frame", nil, sb)
    fx:SetAllPoints(sb)
    fx:SetFrameLevel(sb:GetFrameLevel() + 1)
    -- the streak: two halves, fading in and out
    fx.a = fx:CreateTexture(nil, "OVERLAY")
    fx.b = fx:CreateTexture(nil, "OVERLAY")
    for _, t in ipairs({ fx.a, fx.b }) do
      t:SetTexture(WHITE)
      t:SetBlendMode("ADD")
      t:Hide()
    end
    fx.a:SetGradientAlpha("HORIZONTAL", 1, 1, 1, 0, 1, 1, 1, 1)
    fx.b:SetGradientAlpha("HORIZONTAL", 1, 1, 1, 1, 1, 1, 1, 0)
    -- the flash (full power / a big heal)
    fx.flash = fx:CreateTexture(nil, "OVERLAY")
    fx.flash:SetTexture(WHITE)
    fx.flash:SetBlendMode("ADD")
    fx.flash:SetAllPoints(sb)
    fx.flash:Hide()
    sb.octoFx = fx
    return fx
  end

  -- every frame that has bar art or a painted border (the unit frames and the art editor's preview)
  function AN.Track(f) if f then AN.frames[f] = true end AN.Wake() end
  local BarArt, Border = UO.BarArt, UO.Border
  UO.BarArt = function(f) BarArt(f) AN.Track(f) end
  UO.Border = function(f, key, flip) Border(f, key, flip) AN.Track(f) end

  -- ------------------------------------------------------------------ the effects
  local function Tint(list, r, g, b)
    for _, t in ipairs(list) do t:SetVertexColor(r, g, b) end
  end
  local function Outline(holder)
    local o = holder and holder.octoBarFrame
    if o and o:IsShown() then return o end
  end
  local function Pct(sb)
    if not sb then return nil end
    local lo, hi = sb.min or 0, sb.max or 0
    if hi <= lo then return nil end
    return ((sb.val_ or sb.val or 0) - lo) / (hi - lo)
  end

  local function Gem(o, bright)
    local fx = Fx(o)
    if not On("gem") or not o.midu0 or not o.s or not o.s[3]:IsShown() then fx.gem:Hide() return end
    local g = fx.gem
    g:SetTexture(o.s[3]:GetTexture())
    g:SetTexCoord(o.midu0, o.midu1, 0, 1)
    g:ClearAllPoints()
    g:SetAllPoints(o.s[3])
    g:SetAlpha(bright * .75 * Pulse(2.6))
    g:Show()
  end

  local function Shimmer(sb, bright)
    local fx = BarFx(sb)
    local p = Pct(sb)
    if not On("shimmer") or not sb.octoCrop or not p or p <= .02 then fx.a:Hide() fx.b:Hide() return end
    local w, h = sb:GetWidth() or 0, sb:GetHeight() or 0
    local fill = w * math.min(1, p)
    local sw = math.max(12, h * 2.5)
    -- a 1.2 s sweep, then a rest: 4 s in all at speed 1
    local period = 4 / math.max(.2, Num("speed", 1))
    local u = math.mod(AN.t + (sb.octoPhase or 0), period) / (1.2 / math.max(.2, Num("speed", 1)))
    if u > 1 then fx.a:Hide() fx.b:Hide() return end
    local x = -sw + u * (fill + sw)
    local alpha = bright * .45
    for i, t in ipairs({ fx.a, fx.b }) do
      local l = x + (i - 1) * sw / 2
      local r = l + sw / 2
      if l < 0 then l = 0 end
      if r > fill then r = fill end
      if r - l < 1 then
        t:Hide()
      else
        t:ClearAllPoints()
        t:SetPoint("TOPLEFT", sb, "TOPLEFT", l, 0)
        t:SetPoint("BOTTOMLEFT", sb, "BOTTOMLEFT", l, 0)
        t:SetWidth(r - l)
        t:SetAlpha(alpha)
        t:Show()
      end
    end
  end

  -- a flash that fades over 0.7 s
  local function Flash(sb, r, g, b)
    local fx = BarFx(sb)
    fx.flashAt, fx.fr, fx.fg, fx.fb = AN.t, r, g, b
  end
  AN.Flash = Flash
  local function FlashStep(sb, bright)
    local fx = sb.octoFx
    if not fx or not fx.flashAt then return end
    local k = 1 - (AN.t - fx.flashAt) / .7
    if k <= 0 then fx.flash:Hide() fx.flashAt = nil return end
    fx.flash:SetVertexColor(fx.fr, fx.fg, fx.fb)
    fx.flash:SetAlpha(bright * .7 * k)
    fx.flash:Show()
  end

  -- full power / a big heal: compared with the last look at the same unit
  local function Watch(f, sb, which)
    local p = Pct(sb)
    if not p then return end
    local unit = f.label and (f.label .. (f.id or ""))
    local who = unit and UnitExists and UnitExists(unit) and UnitName(unit)
    local last, lastWho = f["octoLast" .. which], f["octoWho" .. which]
    f["octoLast" .. which], f["octoWho" .. which] = p, who
    if not who or who ~= lastWho or not last then return end
    if which == "pw" and On("full") and p >= .999 and last < .97 then Flash(sb, 1, 1, 1) end
    if which == "hp" and On("heal") and p - last >= .15 and last > 0 then Flash(sb, .3, 1, .4) end
  end

  local function Frame(f, bright)
    local hpsb = f.hp and f.hp.bar
    local pwsb = f.power and f.power.bar
    local oh, op = Outline(f.hp), Outline(f.power)
    if oh then Gem(oh, bright) end
    if op then Gem(op, bright) end
    if hpsb then Shimmer(hpsb, bright) Watch(f, hpsb, "hp") FlashStep(hpsb, bright) end
    if pwsb then Shimmer(pwsb, bright) Watch(f, pwsb, "pw") FlashStep(pwsb, bright) end

    -- red pulses: low health on the health outline (else the border), a boss on the border
    local border = f.octoBorder and f.octoBorder:IsShown() and f.octoBorderPart
    local p = Pct(hpsb)
    local low = On("lowhp") and p and p > 0 and p < Num("lowhpat", .3)
    local onOutline, onBorder
    if low then
      local k = Pulse(.8)
      if oh then Tint(oh.s, 1, 1 - .75 * k, 1 - .75 * k) onOutline = true
      elseif border then Tint(border, 1, 1 - .75 * k, 1 - .75 * k) onBorder = true end
    end
    if not onBorder and border and On("boss") and f.octoKind == "worldboss" then
      local k = Pulse(2.2)
      Tint(border, 1, 1 - .5 * k, 1 - .55 * k)
      onBorder = true
    end
    if oh and oh.octoTinted and not onOutline then Tint(oh.s, 1, 1, 1) end
    if oh then oh.octoTinted = onOutline end
    if border and f.octoBorderTinted and not onBorder then Tint(border, 1, 1, 1) end
    f.octoBorderTinted = onBorder
  end

  -- the painted window frames: { the art frame, its picture }
  function AN.Windows()
    local out = {}
    local O = pfUI.octoui and pfUI.octoui.Options
    local function Add(art, pic) if art then table.insert(out, { art, pic }) end end
    Add(O and O.frameArt, "window-frame")
    Add(pfUI.talentart and pfUI.talentart.art, "talentframe")
    Add(pfUI.charart and pfUI.charart.art, "charframe")
    Add(pfUI.spellart and pfUI.spellart.art, "spellframe")
    Add(pfUI.friendart and pfUI.friendart.art, "friendframe")
    Add(_G.TradeSkillFrame and _G.TradeSkillFrame.paArt, "profframe")
    Add(_G.CraftFrame and _G.CraftFrame.paArt, "profframe")
    return out
  end
  local function Window(art, pic, bright)
    local fx = art.octoFx
    if not On("window") then if fx then fx:Hide() end return end
    if not fx then
      fx = CreateFrame("Frame", nil, art)
      fx:SetAllPoints(art)
      fx:SetFrameLevel(art:GetFrameLevel() + 1)
      fx.tex = fx:CreateTexture(nil, "OVERLAY")
      fx.tex:SetTexture(OCTO .. pic)
      fx.tex:SetAllPoints(fx)
      fx.tex:SetBlendMode("ADD")
      fx:EnableMouse(false)
      art.octoFx = fx
    end
    fx.tex:SetAlpha(bright * .22 * Pulse(3.4))
    fx:Show()
  end

  -- ------------------------------------------------------------------ the driver
  local driver = CreateFrame("Frame")
  driver:Hide()
  AN.driver = driver
  function AN.Step()
    local bright = math.max(.05, math.min(1, Num("bright", .6)))
    for f in pairs(AN.frames) do
      if f.IsVisible and f:IsVisible() then Frame(f, bright) end
    end
    for _, w in ipairs(AN.Windows()) do
      if w[1]:IsVisible() then Window(w[1], w[2], bright) end
    end
  end
  driver:SetScript("OnUpdate", function()
    AN.t = GetTime()
    if (this.next or 0) > AN.t then return end
    this.next = AN.t + 1 / 30
    AN.Step()
    -- the Test button runs the timer for a second even with every effect off
    if this.untilT and AN.t > this.untilT then
      this.untilT = nil
      if not AN.AnyOn() then this:Hide() end
    end
  end)
  function AN.Wake()
    if AN.AnyOn() then driver:Show() else driver:Hide() end
  end
  -- after a change on the page: switched-off effects put back as they were
  function AN.Apply()
    AN.t = GetTime()
    for f in pairs(AN.frames) do
      for _, h in ipairs({ f.hp, f.power }) do
        local o = h and h.octoBarFrame
        if o and o.octoFx then o.octoFx.gem:Hide() end
        if o and o.s then Tint(o.s, 1, 1, 1) o.octoTinted = nil end
        local sb = h and h.bar
        if sb and sb.octoFx then sb.octoFx.a:Hide() sb.octoFx.b:Hide() end
      end
      if f.octoBorderPart then Tint(f.octoBorderPart, 1, 1, 1) end
      f.octoBorderTinted = nil
    end
    for _, w in ipairs(AN.Windows()) do if w[1].octoFx then w[1].octoFx:Hide() end end
    if AN.AnyOn() then AN.Step() end
    AN.Wake()
  end
  -- the page's Test button: every flash once on every frame in view
  function AN.Test()
    AN.t = GetTime()
    for f in pairs(AN.frames) do
      if f.IsVisible and f:IsVisible() then
        if f.hp and f.hp.bar then Flash(f.hp.bar, .3, 1, .4) end
        if f.power and f.power.bar then Flash(f.power.bar, 1, 1, 1) end
      end
    end
    driver:Show()
    driver.untilT = AN.t + 1
  end
  AN.Wake()

  -- ------------------------------------------------------------------ Art > Animations
  local OU = pfUI.octoui
  local W = OU and OU.W
  local O = OU and OU.Options
  if not W or not O or not O.AddPage then return end
  local function G() return C.art end
  local function Changed() AN.Apply() end
  local function Pct100(v) return math.floor(v * 100 + .5) .. "%" end

  local function Build(p)
    W.Heading(p, "Animations", { about = "Glows and movement on the painted art: the gems breathe, the fills shimmer, "
      .. "low health pulses red, bars flash when they fill. Each one is its own switch." })

    W.Card(p, "Unit frames", { icon = "Interface\\Icons\\Spell_Holy_PowerInfusion",
      tip = "On the frames' painted bar outlines, fills and borders (Art > Unit frames)." })
    O.PfChk(p, "Gems breathe", "The centre ornament of every bar outline (gem, heart, sun disc, crystal) glows in and out.",
      G, "anim_gem", Changed)
    O.PfChk(p, "Shimmer on the fills", "A streak of light sweeps along a painted fill every few seconds, inside the full part only.",
      G, "anim_shimmer", Changed)
    O.PfChk(p, "Low health pulses red", "Under the level below, the health outline pulses red (a frame without one: its painted border).",
      G, "anim_lowhp", Changed)
    O.PfSld(p, "Low health under", nil, .1, .5, .05, G, "anim_lowhpat", Changed, Pct100)
    O.PfChk(p, "Bosses glow red", "A boss target's painted frame border glows red, slowly.", G, "anim_boss", Changed)
    O.PfChk(p, "Flash when power is full", "The power bar flashes as it fills up (mana, energy, rage).", G, "anim_full", Changed)
    O.PfChk(p, "Flash on a big heal", "The health bar flashes green when 15% or more comes back at once.", G, "anim_heal", Changed)

    W.Card(p, "Windows", { icon = "Interface\\Icons\\INV_Misc_Gem_Pearl_04",
      tip = "The painted frames round the options, talent, character, profession, spellbook and friends windows (Art > Frames)." })
    O.PfChk(p, "Window frames shimmer", "A soft light breathes over the painted window frames: gems, runes and metal catch the light.",
      G, "anim_window", Changed)

    W.Card(p, "Speed and brightness", { icon = "Interface\\Icons\\Spell_Nature_Invisibilty",
      tip = "For every animation at once." })
    O.PfSld(p, "Speed", "Slower or faster pulses and sweeps.", .5, 2, .1, G, "anim_speed", Changed,
      function(v) return string.format("%.1fx", v) end)
    O.PfSld(p, "Brightness", "How strong the glows and flashes are.", .2, 1, .05, G, "anim_bright", Changed, Pct100)
    W.Buttons(p, {
      { "Test the flashes", function() AN.Test() end, 140, "Every frame in view flashes once: green on health, white on power." },
      { "See it on a frame...", function() O:Open("artunits") end, 150,
        "Art > Unit frames: the live preview animates too. Drag its health slider under the low-health level to see the pulse." },
      { "All on", function()
        for _, k in ipairs(AN.EFFECTS) do G()["anim_" .. k] = "1" end
        AN.Apply()
        if W.Changed then W.Changed() end
      end, 80, "Every animation on." },
      { "All off", function()
        for _, k in ipairs(AN.EFFECTS) do G()["anim_" .. k] = "0" end
        AN.Apply()
        if W.Changed then W.Changed() end
      end, 80, "Every animation off: the art stands still." },
    })
    W.Note(p, "Gems, shimmer, low health and the flashes show on frames that wear painted bar art; bosses and low health "
      .. "also on a painted frame border. One light timer drives all of it, and only while something is switched on.")
  end
  O:AddPage("Art", "artanim", "Animations", Build)
end)
