if UpsiUI_Skip then return end pfUI:RegisterModule("gcdbar", "vanilla:tbc", function ()
  -- pfUI Octo :: GCD bar (5 Dec 2026; Lo5t1ncyb3r on Discord: "does this client let you make a global cool down bar? i
  -- know in 3.3.5 and later you could have one", user: "build it all amazingly fully customizable. let it use any dlls
  -- it needs ... or classic api"). A bar for the global cooldown, like Quartz's GCD bar and the GCD bars of later
  -- clients, with more choices: any size, four directions, fill or drain, bar texture, class or own colour, spark,
  -- time text, the icon of the spell that started it, flash when it ends, under the cast bar or anywhere (Move Frames).
  -- The GCD itself comes from modules\cursor.lua (CR.ScanGCD): nampower, then ClassicAPI, then the spellbook. The icon:
  -- SuperWoW's UNIT_CASTEVENT (any spell, also macros), else the action button you pressed. Settings: C.gcdbar;
  -- page modules\gcdbar-options.lua (Swing Timer > GCD bar).
  local CR = pfUI.cursor
  if not CR or not CR.ScanGCD then return end
  pfUI.gcdbar = pfUI.gcdbar or {}
  local GB = pfUI.gcdbar
  local LC = pfUI.api and pfUI.api.libclient
  local function G() return C.gcdbar end
  local function Num(v, d) return tonumber(v) or d end
  local Col = CR.Col
  local SPARK = "Interface\\CastingBar\\UI-CastingBar-Spark"

  CR.gcdUsers.gcdbar = function() return G().enable == "1" or (GB.tryUntil or 0) > GetTime() end

  -- ---------------------------------------------------------------- one bar (the real one + the preview)
  function GB.NewLook(parent, name)
    local L = {}
    L.f = CreateFrame("Frame", name, parent)
    L.f:SetWidth(200) L.f:SetHeight(8)
    L.bg = L.f:CreateTexture(nil, "BACKGROUND")
    L.bg:SetAllPoints(L.f)
    L.fill = L.f:CreateTexture(nil, "ARTWORK")
    L.flash = L.f:CreateTexture(nil, "OVERLAY")
    L.flash:SetAllPoints(L.f)
    L.flash:SetTexture(1, 1, 1, 1)
    L.flash:SetBlendMode("ADD")
    L.flash:Hide()
    L.spark = L.f:CreateTexture(nil, "OVERLAY")
    L.spark:SetTexture(SPARK)
    L.spark:SetBlendMode("ADD")
    L.icon = L.f:CreateTexture(nil, "ARTWORK")
    L.icon:SetTexCoord(.08, .92, .08, .92)
    L.iconbg = L.f:CreateTexture(nil, "BACKGROUND")
    L.iconbg:SetTexture(0, 0, 0, 1)
    L.textf = CreateFrame("Frame", nil, L.f)
    L.textf:SetAllPoints(L.f)
    L.textf:SetFrameLevel(L.f:GetFrameLevel() + 3)
    L.text = L.textf:CreateFontString(nil, "OVERLAY")
    L.text:SetFont(pfUI.font_default or STANDARD_TEXT_FONT, 10, "OUTLINE")
    L.border = CreateFrame("Frame", nil, L.f)
    L.border:SetAllPoints(L.f)
    if pfUI.api.CreateBackdrop then pfUI.api.CreateBackdrop(L.border, nil, true) end
    if L.border.SetBackdropColor then L.border:SetBackdropColor(0, 0, 0, 0) end
    return L
  end

  function GB.BarRGB()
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

  function GB.ApplyLook(L, scale)
    scale = scale or 1
    local dir = G().dir or "right"
    local vertical = dir == "up" or dir == "down"
    local w, h = Num(G().width, 200) * scale, Num(G().height, 8) * scale
    if vertical then w, h = h, w end
    L.f:SetWidth(w) L.f:SetHeight(h)
    L.w, L.h, L.dir, L.vertical = w, h, dir, vertical
    local tex = G().texture or pfUI_DIR .. "img\\bar"
    L.fill:SetTexture(tex)
    L.fill:SetVertexColor(GB.BarRGB())
    L.bg:SetTexture(tex)
    L.bg:SetVertexColor(Col(G().bg))
    L.fill:ClearAllPoints()
    local anchor = ({ right = "LEFT", left = "RIGHT", up = "BOTTOM", down = "TOP" })[dir] or "LEFT"
    L.fill:SetPoint(anchor, L.f, anchor, 0, 0)
    if vertical then L.fill:SetWidth(w) else L.fill:SetHeight(h) end
    -- spark across the bar, turned for the vertical bars
    local sr, sg, sb, sa = Col(G().sparkcolor)
    L.spark:SetVertexColor(sr, sg, sb, sa)
    if vertical then
      L.spark:SetTexCoord(0, 1, 1, 1, 0, 0, 1, 0)
      L.spark:SetWidth(w * 2.2) L.spark:SetHeight(math.max(8, w))
    else
      L.spark:SetTexCoord(0, 1, 0, 1)
      L.spark:SetWidth(math.max(8, h)) L.spark:SetHeight(h * 2.2)
    end
    -- icon beside the bar's start
    local is = Num(G().iconsize, 16) * scale
    L.icon:SetWidth(is) L.icon:SetHeight(is)
    L.iconbg:SetWidth(is + 2) L.iconbg:SetHeight(is + 2)
    L.icon:ClearAllPoints()
    local gap = 3 * scale
    if dir == "right" then L.icon:SetPoint("RIGHT", L.f, "LEFT", -gap, 0)
    elseif dir == "left" then L.icon:SetPoint("LEFT", L.f, "RIGHT", gap, 0)
    elseif dir == "up" then L.icon:SetPoint("TOP", L.f, "BOTTOM", 0, -gap)
    else L.icon:SetPoint("BOTTOM", L.f, "TOP", 0, gap) end
    L.iconbg:ClearAllPoints()
    L.iconbg:SetPoint("CENTER", L.icon, "CENTER", 0, 0)
    L.showIcon = G().icon == "1"
    -- text
    L.text:SetFont(pfUI.font_default or STANDARD_TEXT_FONT, math.max(6, Num(G().textsize, 10) * scale), "OUTLINE")
    L.text:SetTextColor(Col(G().textcolor))
    L.text:ClearAllPoints()
    local tp = G().textpos or "center"
    if vertical then
      L.text:SetPoint(tp == "end" and (dir == "up" and "BOTTOM" or "TOP") or "CENTER", L.f, tp == "end" and (dir == "up" and "TOP" or "BOTTOM") or "CENTER", 0, tp == "end" and (dir == "up" and 2 or -2) or 0)
    elseif tp == "end" then
      L.text:SetPoint(dir == "left" and "RIGHT" or "LEFT", L.f, dir == "left" and "LEFT" or "RIGHT", dir == "left" and -4 or 4, 0)
    else
      L.text:SetPoint("CENTER", L.f, "CENTER", 0, 0)
    end
    L.showText = G().text == "1"
    if G().border == "1" then L.border:Show() else L.border:Hide() end
    L.f:SetAlpha(Num(G().alpha, 1))
  end

  -- frac 0-1 done; nil = idle (empty bar)
  function GB.Draw(L, frac, left, icon)
    local drain = G().fill == "drain"
    local shown = 0
    if frac then shown = drain and 1 - frac or frac end
    local len = L.vertical and L.h or L.w
    local px = math.max(.01, len * shown)
    if L.vertical then L.fill:SetHeight(px) else L.fill:SetWidth(px) end
    -- texture coordinates follow the fill so the texture is not squeezed
    if L.vertical then
      if L.dir == "up" then L.fill:SetTexCoord(0, 1, 1 - shown, 1) else L.fill:SetTexCoord(0, 1, 0, shown) end
    else
      if L.dir == "right" then L.fill:SetTexCoord(0, shown, 0, 1) else L.fill:SetTexCoord(1 - shown, 1, 0, 1) end
    end
    if shown <= .005 then L.fill:Hide() else L.fill:Show() end
    if frac and G().spark == "1" and shown > .005 and shown < .995 then
      L.spark:ClearAllPoints()
      local d = len * shown
      if L.dir == "right" then L.spark:SetPoint("CENTER", L.f, "LEFT", d, 0)
      elseif L.dir == "left" then L.spark:SetPoint("CENTER", L.f, "RIGHT", -d, 0)
      elseif L.dir == "up" then L.spark:SetPoint("CENTER", L.f, "BOTTOM", 0, d)
      else L.spark:SetPoint("CENTER", L.f, "TOP", 0, -d) end
      L.spark:Show()
    else
      L.spark:Hide()
    end
    if L.showText and left and left > 0 then
      L.text:SetText(string.format(G().decimals == "2" and "%.2f" or "%.1f", left))
      L.text:Show()
    else
      L.text:Hide()
    end
    if L.showIcon and icon then
      L.icon:SetTexture(icon) L.icon:Show() L.iconbg:Show()
    else
      L.icon:Hide() L.iconbg:Hide()
    end
  end

  function GB.Flash(L, t)
    if not t or t >= .3 then L.flash:Hide() return end
    L.flash:SetAlpha(.7 * (1 - t / .3))
    L.flash:Show()
  end

  -- ---------------------------------------------------------------- the spell that started it
  GB.lastIcon, GB.lastAt = nil, 0
  local function Seen(icon)
    if icon then GB.lastIcon, GB.lastAt = icon, GetTime() end
  end
  local ev = CreateFrame("Frame")
  pcall(ev.RegisterEvent, ev, "UNIT_CASTEVENT")
  ev:RegisterEvent("SPELL_UPDATE_COOLDOWN")
  ev:RegisterEvent("ACTIONBAR_UPDATE_COOLDOWN")
  ev:RegisterEvent("PLAYER_REGEN_DISABLED")
  ev:RegisterEvent("PLAYER_REGEN_ENABLED")
  ev:SetScript("OnEvent", function()
    if event == "UNIT_CASTEVENT" then
      if G().icon ~= "1" or (arg3 ~= "START" and arg3 ~= "CAST" and arg3 ~= "CHANNEL") then return end
      local me = LC and LC.GUID and LC.GUID("player")
      if me and arg1 == me and LC.SpellIcon then
        GB.superwow = true
        Seen(LC.SpellIcon(arg4))
      end
      return
    end
    if (event == "SPELL_UPDATE_COOLDOWN" or event == "ACTIONBAR_UPDATE_COOLDOWN") and CR.NeedGCD() then
      -- the ring's own scan may run first or not at all (ring off): scan here too, it is cheap with a probe
      CR.ScanGCD()
    end
  end)
  -- without SuperWoW: the action button you pressed
  if _G.UseAction and not GB.wrapped then
    GB.wrapped = true
    local orig = _G.UseAction
    _G.UseAction = function(slot, a, b)
      if not GB.superwow and G().enable == "1" and G().icon == "1" and GetActionTexture then Seen(GetActionTexture(slot)) end
      return orig(slot, a, b)
    end
  end

  -- ---------------------------------------------------------------- the real bar
  GB.look = GB.NewLook(UIParent, "pfGCDBar")
  local bar = GB.look.f
  bar:SetFrameStrata("MEDIUM")
  bar:Hide()
  GB.frame = bar
  GB.alpha, GB.flashAt, GB.lastEnd = 0, nil, 0

  function GB.Place()
    bar:ClearAllPoints()
    local cb = pfUI.castbar and pfUI.castbar.player
    if G().anchor == "castbar" and cb then
      local gap = Num(G().gap, 2)
      if G().matchwidth == "1" and cb.GetWidth and (cb:GetWidth() or 0) > 10 and not GB.look.vertical then
        bar:SetWidth(cb:GetWidth())
        GB.look.w = cb:GetWidth()
      end
      if G().side == "above" then bar:SetPoint("BOTTOM", cb, "TOP", 0, gap)
      else bar:SetPoint("TOP", cb, "BOTTOM", 0, -gap) end
    else
      bar:SetPoint("CENTER", UIParent, "CENTER", Num(G().x, 0), Num(G().y, -160))
      if UpdateMovable then UpdateMovable(bar) end
    end
  end

  function GB.Visible(active, now)
    if (GB.tryUntil or 0) > now then return true end
    if G().hidecast == "1" and CR.Cast() then return false end
    if active then return true end
    local m = G().show
    if m == "always" then return true end
    if m == "combat" then return UnitAffectingCombat and UnitAffectingCombat("player") and true or false end
    return false
  end

  bar:SetScript("OnUpdate", function()
    local now = GetTime()
    local frac, left, icon
    if (GB.tryUntil or 0) > now then
      local t = math.mod(now, 2)
      if t < 1.5 then frac, left = t / 1.5, 1.5 - t end
      icon = "Interface\\Icons\\Spell_Frost_FrostBolt02"
      if not frac and not GB.tryEnded then GB.tryEnded = true GB.flashAt = now elseif frac then GB.tryEnded = nil end
    else
      frac = CR.GCD(now)
      if frac then
        left = CR.gcdStart + CR.gcdDur - now
        GB.lastEnd = CR.gcdStart + CR.gcdDur
        -- the icon seen around the GCD's start
        if GB.lastIcon and math.abs(GB.lastAt - CR.gcdStart) < .6 then icon = GB.lastIcon GB.icon = icon else icon = GB.icon end
      elseif GB.lastEnd > 0 and now >= GB.lastEnd and now - GB.lastEnd < .5 and G().flash == "1" then
        GB.flashAt, GB.lastEnd = now, 0
      end
    end
    local L = GB.look
    GB.Draw(L, frac, left, icon)
    if GB.flashAt and G().flash == "1" then
      GB.Flash(L, now - GB.flashAt)
      if now - GB.flashAt > .3 then GB.flashAt = nil end
    else
      L.flash:Hide()
    end
    -- fading in and out
    local want = GB.Visible(frac and true or false, now) or (GB.flashAt and true or false)
    local fade = Num(G().fade, .25)
    local target = want and 1 or 0
    if fade <= 0 then GB.alpha = target
    else
      local step = arg1 and arg1 / fade or 1
      if GB.alpha < target then GB.alpha = math.min(target, GB.alpha + step) elseif GB.alpha > target then GB.alpha = math.max(target, GB.alpha - step) end
    end
    this:SetAlpha(GB.alpha * Num(G().alpha, 1))
  end)

  function GB.Apply()
    GB.ApplyLook(GB.look, 1)
    GB.Place()
    if G().enable == "1" or (GB.tryUntil or 0) > GetTime() then bar:Show() else bar:Hide() end
  end

  -- the options' "Try it": a few pretend GCDs for 6 s (also when it is off)
  function GB.Try()
    GB.tryUntil = GetTime() + 6
    GB.Apply()
    local t = CreateFrame("Frame")
    t:SetScript("OnUpdate", function()
      if GetTime() > (GB.tryUntil or 0) then this:SetScript("OnUpdate", nil) GB.Apply() end
    end)
  end

  _G.SLASH_PFGCD1, _G.SLASH_PFGCD2 = "/pfgcd", "/gcdbar"
  _G.SlashCmdList.PFGCD = function(msg)
    msg = string.lower(msg or "")
    if msg == "on" or msg == "off" or msg == "toggle" then
      G().enable = (msg == "on" or (msg == "toggle" and G().enable ~= "1")) and "1" or "0"
      GB.Apply()
      DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r: GCD bar " .. (G().enable == "1" and "on" or "off") .. ".")
      return
    end
    local O = pfUI.octoui and pfUI.octoui.Options
    if O and O.Open then O:Open("gcdbar") end
  end

  GB.Apply()
end)
