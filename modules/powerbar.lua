if UpsiUI_Skip then return end pfUI:RegisterModule("powerbar", "vanilla:tbc", function ()
  -- pfUI Octo :: power bar (22 Dec 2026; user, a friend's screen: "look at how he can have his bars"). Your mana, rage or
  -- energy as one plain bar of its own, anywhere on the screen (Move Frames) - the top line of the ready-made layouts'
  -- middle block (modules\layouts-ready.lua). It works from the game's events only: nothing runs between two changes.
  -- Settings C.powerbar; page Unit Frames > Power bar.
  local PB = {}
  pfUI.powerbar = PB
  local function G() return C.powerbar end
  local function Num(v, d) return tonumber(v) or d end
  local function Col(str)
    local r, g, b, a = GetStringColor(str or "1,1,1,1")
    return tonumber(r) or 1, tonumber(g) or 1, tonumber(b) or 1, tonumber(a) or 1
  end
  PB.TEXTS = { { key = "none", label = "Nothing" }, { key = "percent", label = "Percent" }, { key = "value", label = "Number" },
    { key = "both", label = "Number and percent" } }
  PB.SHOWS = { { key = "always", label = "Always" }, { key = "combat", label = "In combat" },
    { key = "notfull", label = "While it is not at rest" },
    { key = "active", label = "In combat or not at rest" } }

  -- one bar (the real one and the preview)
  function PB.New(parent, name)
    local f = CreateFrame("Frame", name, parent)
    f:SetWidth(240)
    f:SetHeight(12)
    CreateBackdrop(f)
    f.bar = CreateFrame("StatusBar", nil, f)
    f.bar:SetAllPoints(f)
    f.back = f.bar:CreateTexture(nil, "BACKGROUND")
    f.back:SetAllPoints(f.bar)
    f.over = CreateFrame("Frame", nil, f.bar)
    f.over:SetAllPoints(f)
    f.text = f.over:CreateFontString(nil, "OVERLAY")
    f.text:SetPoint("CENTER", f, "CENTER", 0, 0)
    return f
  end
  -- 0 mana, 1 rage, 2 focus, 3 energy: pfUI's own unit frame colours
  local TYPES = { [0] = "manacolor", [1] = "ragecolor", [2] = "focuscolor", [3] = "energycolor" }
  function PB.Color(kind)
    if G().colormode == "own" then return Col(G().color) end
    if G().colormode == "class" then
      local _, class = UnitClass("player")
      local c = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
      if c then return c.r, c.g, c.b, 1 end
    end
    return Col(C.unitframes[TYPES[kind] or "manacolor"] or C.unitframes.player[TYPES[kind] or "manacolor"])
  end
  function PB.Look(f)
    local Px = pfUI.api.Px
    f:SetWidth(Px(Num(G().width, 240)))
    f:SetHeight(Px(Num(G().height, 12)))
    f.bar:SetStatusBarTexture(G().texture)
    f.back:SetTexture("Interface\\Buttons\\WHITE8X8")
    f.back:SetVertexColor(Col(G().bg))
    f.text:SetFont(pfUI.font_unit or pfUI.font_default, math.max(6, Num(G().textsize, 11)), "OUTLINE")
  end
  function PB.Draw(f, now, max, kind)
    if f.now ~= now or f.max ~= max or f.kind ~= kind or f.dirty then
      f.now, f.max, f.kind, f.dirty = now, max, kind, nil
      f.bar:SetMinMaxValues(0, math.max(1, max))
      f.bar:SetValue(now)
      f.bar:SetStatusBarColor(PB.Color(kind))
      local t = G().text
      local pct = max > 0 and math.floor(now / max * 100 + .5) or 0
      if t == "percent" then f.text:SetText(pct .. "%")
      elseif t == "value" then f.text:SetText(now)
      elseif t == "both" then f.text:SetText(now .. " | " .. pct .. "%")
      else f.text:SetText("") end
    end
  end

  local f = PB.New(UIParent, "pfPowerBar")
  PB.frame = f
  f:SetFrameStrata("MEDIUM")
  f:SetPoint("CENTER", UIParent, "CENTER", 0, -120)
  if UpdateMovable then UpdateMovable(f) end

  function PB.Wanted()
    if G().enable ~= "1" then return false end
    if pfUI.unlock and pfUI.unlock:IsShown() then return true end
    local s = G().show
    if s == "combat" or s == "active" then
      if UnitAffectingCombat("player") then return true end
      if s == "combat" then return false end
    end
    if s == "notfull" or s == "active" then
      -- (rage rests at nothing, the others at full)
      if UnitPowerType("player") == 1 then return (UnitMana("player") or 0) > 0 end
      return (UnitMana("player") or 0) < (UnitManaMax("player") or 0)
    end
    return true
  end
  -- (26 Dec 2026) it fades away over C.powerbar.fade seconds and is back at once; 0 = no fade. The script is only there
  -- while it fades.
  local function Fading()
    this.left = this.left - (arg1 or 0)
    if this.left <= 0 then
      this:SetScript("OnUpdate", nil)
      this.left = nil
      this:Hide()
      this:SetAlpha(1)
      return
    end
    this:SetAlpha(this.left / this.fade)
  end
  function PB.Update()
    if not PB.Wanted() then
      if not f:IsShown() then return end
      local fade = Num(G().fade, 0)
      if fade <= 0 or G().enable ~= "1" then
        f:SetScript("OnUpdate", nil)
        f.left = nil
        f:SetAlpha(1)
        f:Hide()
        return
      end
      if not f.left then
        f.left, f.fade = fade, fade
        f:SetScript("OnUpdate", Fading)
      end
      PB.Draw(f, UnitMana("player") or 0, UnitManaMax("player") or 0, UnitPowerType("player") or 0)
      return
    end
    if f.left then
      f.left = nil
      f:SetScript("OnUpdate", nil)
      f:SetAlpha(1)
    end
    PB.Draw(f, UnitMana("player") or 0, UnitManaMax("player") or 0, UnitPowerType("player") or 0)
    if not f:IsShown() then f:Show() end
  end
  local ev = CreateFrame("Frame")
  PB.ev = ev
  ev:SetScript("OnEvent", function()
    if arg1 and arg1 ~= "player" and string.find(event, "^UNIT_") then return end
    PB.Update()
  end)
  local EVENTS = { "UNIT_MANA", "UNIT_RAGE", "UNIT_ENERGY", "UNIT_FOCUS", "UNIT_MAXMANA", "UNIT_MAXRAGE", "UNIT_MAXENERGY",
    "UNIT_DISPLAYPOWER", "PLAYER_ENTERING_WORLD", "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED" }
  function PB.Apply()
    PB.ver = (PB.ver or 0) + 1
    PB.Look(f)
    f.dirty = true
    -- off: it hears nothing at all
    ev:UnregisterAllEvents()
    if G().enable == "1" then for _, e in ipairs(EVENTS) do ev:RegisterEvent(e) end end
    PB.Update()
  end
  PB.Apply()

  -- ---------------------------------------------------------------- its page

  local OU = pfUI.octoui
  local W = OU and OU.W
  local O = OU and OU.Options
  if not W or not O or not O.AddPage then return end
  local function Sld(p, label, desc, min, max, step, key, fmt) return O.PfSld(p, label, desc, min, max, step, G, key, PB.Apply, fmt) end
  local function Drop(p, label, desc, options, key)
    return W.Dropdown(p, label, desc, options, function() return G()[key] end, function(v) G()[key] = v PB.Apply() end)
  end
  local function Color(p, label, desc, key)
    return W.Color(p, label, desc, function() return Col(G()[key]) end, function(r, g, b, a)
      G()[key] = string.format("%.2f,%.2f,%.2f,%.2f", r, g, b, a or 1)
      PB.Apply()
    end, function() return pfUI.ConfigDefault(G(), key) end)
  end
  local function Px(v) return math.floor(v + .5) .. " px" end
  local function Textures()
    local out = {}
    for _, e in ipairs(pfUI.gui and pfUI.gui.dropdowns and pfUI.gui.dropdowns.uf_bartexture or {}) do
      local _, _, k, l = string.find(e, "^(.-):(.*)$")
      if k then table.insert(out, { key = k, label = l, texture = k }) end
    end
    if table.getn(out) == 0 then table.insert(out, { key = pfUI_DIR .. "img\\bar", label = "UpsiUI" }) end
    return out
  end
  local function Build(p)
    W.Heading(p, "Power bar", { on = O.KeySwitch(G, "enable", "The power bar on or off.", PB.Apply),
      about = "Your mana, rage or energy as a bar of its own, anywhere on the screen. Your player frame keeps its own." })
    W.Pin(p, "Preview", "The bar with your settings, on made-up power. Click it for its look.", function(pp)
      local box = W.Box(pp, 80)
      local holder = CreateFrame("Frame", nil, box)
      holder:SetAllPoints(box)
      holder:SetFrameStrata("FULLSCREEN")
      local b = PB.New(holder)
      b:SetPoint("CENTER", box, "CENTER", 0, 0)
      if W.Underlay then W.Underlay(b) end
      local hot = CreateFrame("Button", nil, b)
      hot:SetAllPoints(b)
      hot:SetFrameLevel(b:GetFrameLevel() + 6)
      W.PartClick(hot, function()
        if pfUI.plates and pfUI.plates.OpenSection then pfUI.plates.OpenSection("ufpower", "Look") end
      end)
      local seen
      holder:SetScript("OnUpdate", function()
        if (this.tick or 0) > GetTime() then return end
        this.tick = GetTime() + .1
        if seen ~= PB.ver then
          seen = PB.ver
          PB.Look(b)
          b:SetScale(math.min(1.4, 560 / math.max(1, b:GetWidth())))
          b.dirty = true
        end
        local max = 4200
        PB.Draw(b, math.floor(max * (.6 + .35 * math.sin(GetTime() * .8))), max, UnitPowerType("player") or 0)
        b:SetAlpha(G().enable == "1" and 1 or .45)
      end)
      W.Buttons(pp, { { "Move it", function()
        if pfUI.unlock and pfUI.unlock.Focus then pfUI.unlock.Focus("pfPowerBar") elseif pfUI.unlock then pfUI.unlock:Show() end
      end, 100, "Drag the bar where you want it." } })
    end)
    W.Card(p, "Look", { icon = "Interface\\Icons\\INV_Potion_76", tip = "Size, texture and colours." })
    Sld(p, "Width", nil, 60, 700, 1, "width", Px)
    Sld(p, "Height", nil, 3, 40, 1, "height", Px)
    W.Dropdown(p, "Bar texture", nil, Textures(), function() return G().texture end, function(v) G().texture = v PB.Apply() end)
    Drop(p, "Bar colour", nil, { { key = "power", label = "By power (mana blue, rage red, energy yellow)" }, { key = "class", label = "Class colour" },
      { key = "own", label = "My own colour" } }, "colormode")
    Color(p, "Own colour", "Used with \"My own colour\".", "color")
    Color(p, "Background", nil, "bg")
    W.Card(p, "Text", { icon = "Interface\\Icons\\INV_Misc_Note_01", tip = "What is written on the bar." })
    Drop(p, "Text on the bar", nil, PB.TEXTS, "text")
    Sld(p, "Text size", nil, 6, 24, 1, "textsize", Px)
    W.Card(p, "When it shows", { icon = "Interface\\Icons\\Spell_Holy_BorrowedTime", tip = "When the bar is on the screen." })
    Drop(p, "Show it", "Not at rest: mana and energy below full, rage above nothing.", PB.SHOWS, "show")
    Sld(p, "Fade out", "How long it takes to fade away when it is not needed. 0 = gone at once.", 0, 3, .1, "fade",
      function(v) return v <= 0 and T["Off"] or string.format("%.1f s", v) end)
  end
  O:AddPage("Unit Frames", "ufpower", "Power bar", Build)
end)
