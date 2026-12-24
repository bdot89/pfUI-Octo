if UpsiUI_Skip then return end pfUI:RegisterModule("plates-fx", "vanilla:tbc", function ()
  -- pfUI Octo nameplates, phase 4 (docs/plates-spec.md): Plater's
  -- animations and scripts, made for 1.12 (Plater is All Rights Reserved:
  -- nothing of it is copied).
  --   Animations  your crits make the plate pop (grow and settle), bounce
  --               (a quick wobble) or flash white; a plate can pop as it
  --               becomes your target.
  --   Rules       Plater's scripts without code: up to six "when ... then
  --               ..." rules. When: the name has a word, it casts a spell,
  --               its health is below a %, it has a debuff, it is your
  --               target. Then: colour the bar, glow, bigger, smaller, hide.
  -- Settings: C.plates.anim* and C.plates.ruleN = { on, when, value,
  -- effect, color, size }. Options: Nameplates > Animations and rules.
  local P = pfUI.plates
  if not P then return end
  local Fx = {}
  P.Fx = Fx
  local S = C.plates

  local function Col(s)
    local r, g, b, a = GetStringColor(s or "1,1,1,1")
    return tonumber(r) or 1, tonumber(g) or 1, tonumber(b) or 1, tonumber(a) or 1
  end

  -- ---------------------------------------------------------------- animations

  -- (11 Nov 2026) Pop and Bounce grew and shrank the plate every frame, and while a plate's scale
  -- changes the client draws its health fill full or empty (the user's "flashes full when I target
  -- him"; confirmed by switching them off). They are gone: a saved pop / bounce plays the white flash.
  Fx.ANIMS = { { "none", "None" }, { "flash", "Flash white" } }
  local DUR = { flash = .35 }
  local OLD = { pop = "flash", bounce = "flash" }
  for _, k in ipairs({ "animtarget", "animcrit" }) do
    if OLD[S[k] or ""] then S[k] = OLD[S[k]] end
  end

  function Fx.Play(o, kind, now)
    kind = OLD[kind or ""] or kind
    if not kind or kind == "none" or not o or not DUR[kind] then return end
    o.anim, o.animAt = kind, now or GetTime()
  end

  -- the size the animation gives the plate now: always its own (see above)
  local function AnimScale(o, now)
    return 1
  end

  -- a white flash over the health bar
  local function Flash(plate, o, now)
    if o.anim ~= "flash" then
      if o.fxflash then o.fxflash:Hide() end
      return
    end
    local t = (now - (o.animAt or 0)) / DUR.flash
    if t >= 1 then
      o.anim = nil
      if o.fxflash then o.fxflash:Hide() end
      return
    end
    if not o.fxflash then
      o.fxflash = plate.health:CreateTexture(nil, "OVERLAY")
      o.fxflash:SetTexture("Interface\\Buttons\\WHITE8X8")
      o.fxflash:SetBlendMode("ADD")
      -- (6 Nov 2026, GratisNinja: "the bar is full for half a second, then back to its fill": the white
      -- covered the whole bar, so a half empty bar looked full. Now only the filled part lights up.)
      -- (10 Nov 2026: the fill drawn is P.Fill's o.fill)
      local fill = o.fill or (plate.health.GetStatusBarTexture and plate.health:GetStatusBarTexture())
      o.fxflash:SetAllPoints(fill or plate.health)
    end
    o.fxflash:SetVertexColor(1, 1, 1, .7 * (1 - t))
    o.fxflash:Show()
  end

  -- ---------------------------------------------------------------- rules

  Fx.WHEN = { { "name", "Its name has" }, { "cast", "It casts" }, { "health", "Its health is below (%)" },
              { "debuff", "It has the debuff" }, { "target", "It is your target" } }
  Fx.THEN = { { "color", "Colour the health bar" }, { "glow", "Glow round it" }, { "bigger", "Make it bigger" },
              { "smaller", "Make it smaller" }, { "hide", "Hide it" } }
  Fx.RULES = 6

  -- does the plate have a debuff by that name (or icon)?
  local function HasDebuff(o, value)
    local unit = o.unit
    if not unit or value == "" then return false end
    local want = string.lower(value)
    local lc = pfUI.api and pfUI.api.libclient
    for i = 1, 16 do
      local tex = UnitDebuff(unit, i)
      if not tex then break end
      if string.find(string.lower(tex), want, 1, true) then return true end
      local name = lc and lc.Aura and lc.Aura(unit, i, true, tex)
      if name and string.lower(name) == want then return true end
    end
    return false
  end

  local function Matches(plate, o, r)
    local value = r.value or ""
    local when = r.when
    if when == "target" then return plate.istarget and true or false end
    if when == "name" then
      local name = plate.original and plate.original.name and plate.original.name:GetText() or ""
      return value ~= "" and string.find(string.lower(name), string.lower(value), 1, true) ~= nil
    end
    if when == "cast" then
      if not plate.castbar:IsShown() or value == "" then return false end
      local spell = o.castname or (plate.castbar.spell and plate.castbar.spell:GetText()) or ""
      return string.lower(spell) == string.lower(value)
    end
    if when == "health" then
      local h = plate.health
      local v = h:GetValue() or 0
      local _, mx = h:GetMinMaxValues()
      local pct = (mx and mx > 0) and v / mx * 100 or 100
      return pct < (tonumber(value) or 0)
    end
    if when == "debuff" then return HasDebuff(o, value) end
    return false
  end

  -- every rule that matches, five times a second: o.fx = { color, glow, scale, hide }
  local RULE = {}
  for i = 1, Fx.RULES do RULE[i] = "rule" .. i end
  local function Rules(plate, o, now)
    if (o.fxAt or 0) > now then return end
    o.fxAt = now + .2
    local fx
    for i = 1, Fx.RULES do
      local r = S[RULE[i]]
      if r and r.on == "1" and Matches(plate, o, r) then
        fx = fx or {}
        local e = r.effect
        if e == "color" or e == "glow" then fx[e] = r.color or "1,0.5,0,1"
        elseif e == "bigger" then fx.scale = (fx.scale or 1) * (tonumber(r.size) or 130) / 100
        elseif e == "smaller" then fx.scale = (fx.scale or 1) * 100 / (tonumber(r.size) or 130)
        elseif e == "hide" then fx.hide = true end
      end
    end
    o.fx = fx
  end
  Fx.Rules = Rules

  -- ---------------------------------------------------------------- plates.lua calls

  -- the size multiplier (animation x rules)
  function Fx.Scale(plate, o, now)
    local m = AnimScale(o, now)
    if o.fx and o.fx.scale then m = m * o.fx.scale end
    return m
  end

  -- (15 Nov 2026, user: a target you can spot through smoke) pfUI's target glow (plate.glow, shown by
  -- nameplates.lua) made bigger, additive and pulsing per C.plates.tglow*. Plates already draw through walls.
  function Fx.TargetGlow(plate, now)
    local g = plate.glow
    if not g or not g:IsShown() then return end
    local N = C.nameplates
    local k = (tonumber(S.tglowsize) or 100) / 100
    local w = ((tonumber(N.width) or 120) + 60) * k
    local h = ((tonumber(N.heighthealth) or 8) + 30) * k
    -- (compared with the live size: pfUI sets it back on every config change)
    if math.abs(g:GetWidth() - w) > .5 or math.abs(g:GetHeight() - h) > .5 then g:SetWidth(w) g:SetHeight(h) end
    local blend = S.tglowbright == "1" and "ADD" or "BLEND"
    if g.octoBlend ~= blend then g:SetBlendMode(blend) g.octoBlend = blend end
    local r, gg, b, a = Col(N.glowcolor)
    if S.tglowpulse == "1" then a = a * (.55 + .45 * math.sin(now * 5)) end
    g:SetVertexColor(r, gg, b, a)
  end

  function Fx.Tick(plate, o, now)
    Fx.seen[plate] = now
    -- (7 Nov 2026, GratisNinja, again: in a pop the bar was full and the wrong colour for the length of the
    -- animation, in the options preview too.) While a plate moves its bar is set again every frame - the
    -- value from the game's own bar, the colour it had just before - so nothing else can leave it full
    local hb = plate.health
    if o.anim and hb then
      local ob = plate.original and plate.original.healthbar
      if ob and ob.GetValue then
        local mn, mx = ob:GetMinMaxValues()
        local v = ob:GetValue()
        if v and mn and mx and mx > mn then P.Refill(hb, v, mn, mx) end
      end
      local c = o.lastColor
      if c and o.anim ~= "flash" then hb:SetStatusBarColor(c[1], c[2], c[3], c[4]) end
    elseif hb and hb.GetStatusBarColor then
      -- (one table per plate, filled in place: a new one each frame on every plate was garbage
      -- the client had to collect, a stutter in raids with many plates)
      local r, g, b, a = hb:GetStatusBarColor()
      local c = o.lastColor
      if not c then c = {} o.lastColor = c end
      c[1], c[2], c[3], c[4] = r or 1, g or 1, b or 1, a or 1
    end
    -- a plate that becomes your target pops
    local target = plate.istarget and true or false
    if target and not o.wasTarget then Fx.Play(o, S.animtarget, now) end
    o.wasTarget = target
    Flash(plate, o, now)
    Fx.TargetGlow(plate, now)
    Rules(plate, o, now)
    local fx = o.fx
    if fx then
      if fx.color then plate.health:SetStatusBarColor(Col(fx.color)) end
      if fx.glow and o.glow then
        local r, g, b = Col(fx.glow)
        o.glow:SetBackdropBorderColor(r, g, b, 1)
        o.glow:Show()
        o.fxglow = true
      end
      if fx.hide then plate:SetAlpha(0) end
    end
    -- the rule's glow goes when the rule does (the aggro glow is plates.lua's)
    if o.fxglow and not (fx and fx.glow) then
      o.fxglow = nil
      if o.glow then o.glow:Hide() end
    end
  end

  -- your crits: the plate of the one you crit animates. With the meters
  -- on, their reader parses the line (any language); else the English one.
  local ev = CreateFrame("Frame")
  for _, e in ipairs({ "CHAT_MSG_COMBAT_SELF_HITS", "CHAT_MSG_SPELL_SELF_DAMAGE", "CHAT_MSG_COMBAT_PET_HITS",
                       "CHAT_MSG_SPELL_PET_DAMAGE" }) do
    ev:RegisterEvent(e)
  end
  -- (21 Dec 2026, "super optimize": every hit of yours was read a second time here, crit or not) the fixed words of
  -- this language's crit lines ("... crits ..."): a line with none of them is no crit
  local words
  local function MayCrit(M, msg)
    if not words then
      words = {}
      local have = {}
      for _, spec in ipairs(M.specs or {}) do
        if spec.crit and spec[2] == "dmg" then
          local w = PatternNeedle(spec.template)
          if not w then words = { false } break end
          if not have[w] then have[w] = true table.insert(words, w) end
        end
      end
    end
    if words[1] == false then return true end
    for i = 1, table.getn(words) do
      if string.find(msg, words[i], 1, true) then return true end
    end
  end
  local function CritTarget(event, msg)
    local M = pfUI.meters
    if M and M.Read then
      if type(msg) ~= "string" or not MayCrit(M, msg) then return end
      local r = M.Read(event, msg)
      if r and r.kind == "dmg" and r.crit then return r.tgt end
      return
    end
    local _, _, who = string.find(msg or "", "^Your .- crits (.-) for %d+")
    if not who then _, _, who = string.find(msg or "", "^You crit (.-) for %d+") end
    return who
  end
  Fx.CritTarget = CritTarget
  function Fx.OnCrit(name)
    if not name or S.animcrit == "none" then return end
    local now = GetTime()
    for _, plate in pairs(Fx.Plates()) do
      local o = plate.octo
      if o and plate.original and plate.original.name and plate.original.name:GetText() == name then
        Fx.Play(o, S.animcrit, now)
      end
    end
  end
  ev:SetScript("OnEvent", function()
    if S.enable ~= "1" or (S.animcrit or "none") == "none" then return end
    Fx.OnCrit(CritTarget(event, arg1))
  end)

  -- the plates on screen: the ones that ticked in the last second (pfUI
  -- keeps its own list private)
  Fx.seen = {}
  function Fx.Plates()
    local out, old = {}, GetTime() - 1
    for plate, t in pairs(Fx.seen) do
      if t >= old then table.insert(out, plate) else Fx.seen[plate] = nil end
    end
    return out
  end
end)
