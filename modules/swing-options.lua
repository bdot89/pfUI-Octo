if UpsiUI_Skip then return end pfUI:RegisterModule("swing-options", "vanilla", function ()
  -- pfUI Octo :: the Swing Timer section (24 Oct 2026, modules/swing.lua).
  -- One page with every setting of WeaponSwingTimer's bars (its option list
  -- as the model; GPL-3, nothing copied), a pinned preview that runs the
  -- three bars on a made-up fight with the real drawing code, and a test on
  -- the real bars. Click a bar in the preview for its card; Shift + wheel
  -- over it = its height.
  local OU = pfUI.octoui
  local W = OU and OU.W
  local O = OU and OU.Options
  local ST = pfUI.swing
  if not W or not O or not O.AddPage or not ST then return end
  local SO = {}
  pfUI.swingOcto = SO

  local function G(bar) return function() return C.swing[bar] end end
  local function Px(v) return v .. " px" end
  local function Pct(v) return math.floor(v * 100 + .5) .. "%" end
  local function Up() ST.ApplyLayout() if SO.Layout then SO.Layout() end end
  local function Chk(p, label, desc, group, key) return O.PfChk(p, label, desc, group, key, Up) end
  local function Sld(p, label, desc, min, max, step, group, key, fmt) return O.PfSld(p, label, desc, min, max, step, group, key, Up, fmt) end
  local function Drop(p, label, desc, options, group, key)
    return W.Dropdown(p, label, desc, options, function() return group()[key] end, function(v) group()[key] = v Up() end)
  end
  local function Color(p, label, desc, group, key)
    return W.Color(p, label, desc, function()
      local r, g, b, a = GetStringColor(group()[key] or "1,1,1,1")
      return tonumber(r) or 1, tonumber(g) or 1, tonumber(b) or 1, tonumber(a) or 1
    end, function(r, g, b, a)
      group()[key] = string.format("%.2f,%.2f,%.2f,%.2f", r, g, b, a or 1)
      Up()
    end, function() return pfUI.ConfigDefault(group(), key) end)
  end

  -- the bar textures: the four looks, then every pfUI bar texture
  local function BarList()
    local out = {}
    for _, b in ipairs(ST.BARS) do table.insert(out, { key = b.key, label = b.label, texture = b.tex }) end
    local list = pfUI.gui and pfUI.gui.dropdowns and pfUI.gui.dropdowns.uf_bartexture
    for _, e in ipairs(list or {}) do
      local _, _, k, l = string.find(e, "^(.-):(.*)$")
      if k then table.insert(out, { key = k, label = l, texture = k }) end
    end
    return out
  end

  local ORDER = { "player", "target", "ranged", "cast" }
  local CARD = { player = "Your swing", target = "Target's swing", ranged = "Auto Shot and wand", cast = "Aimed and Multi-Shot" }
  function SO.Open(card)
    if pfUI.plates and pfUI.plates.OpenSection then pfUI.plates.OpenSection("stbars", card) else O:Open("stbars") end
  end

  -- ---------------------------------------------------------------- preview

  local function Preview(p)
    W.Pin(p, "Preview", "Your bars on a made-up fight, drawn by the real bar code with your settings: your swing "
      .. "(main and off hand; every third swing a Heroic Strike waits on it), your target's swing, Auto Shot and an Aimed Shot cast. Click "
      .. "a bar for its settings, hold Shift and scroll the mouse wheel over it for a taller or shorter bar. Click "
      .. "this bar to fold it away.", function(pp)
      local box = (W.ZoomBox or W.Box)(pp, 238, nil, 1.4)
      local holder = CreateFrame("Frame", nil, box)
      holder:SetAllPoints(box)
      holder:SetFrameStrata("FULLSCREEN")
      -- a made-up fight with its own clock
      local st = { mhStart = 0, ohStart = -.7, tgStart = -.4, rgStart = 0, mhSpeed = 2.6, ohSpeed = 1.8, tgSpeed = 2.0,
                   rgSpeed = 2.9, lastSwing = 0, tgName = "Onyxia", n = 0, preview = true }
      -- (a wand for every class but hunters, as on the real bar)
      local _, cls = UnitClass("player")
      st.wand = cls ~= "HUNTER"
      SO.state = st
      local bars = {}
      for _, bar in ipairs(ORDER) do
        local f = ST.NewBar(nil, holder)
        f:SetFrameStrata("FULLSCREEN")
        f.bar = bar
        local hot = CreateFrame("Button", nil, holder)
        hot:SetFrameLevel(f:GetFrameLevel() + 6)
        hot:SetAllPoints(f)
        hot.bar = bar
        W.PartClick(hot, function() SO.Open(CARD[this.bar]) end)
        hot:EnableMouseWheel(true)
        hot:SetScript("OnMouseWheel", function()
          if IsShiftKeyDown() then
            local set = C.swing[this.bar]
            set.height = tostring(math.max(4, math.min(40, (tonumber(set.height) or 12) + (arg1 or 0))))
            Up()
            O:Refresh()
          elseif pfUI.plates and pfUI.plates.PassWheel then
            pfUI.plates.PassWheel(this)
          end
        end)
        hot:SetScript("OnEnter", function()
          GameTooltip:SetOwner(this, "ANCHOR_TOP")
          GameTooltip:AddLine(CARD[this.bar])
          GameTooltip:AddLine("Click: its settings   Right-click: its options here", 1, 1, 1)
          GameTooltip:AddLine("Shift + mouse wheel: taller / shorter", 1, 1, 1)
          GameTooltip:Show()
        end)
        hot:SetScript("OnLeave", function() GameTooltip:Hide() end)
        f.hot = hot
        bars[bar] = f
      end
      SO.bars = bars

      local function Layout()
        -- (22 Dec 2026) spread evenly from top to bottom, however high the bars are
        local room, total = 238 / 1.4, 0
        for _, bar in ipairs(ORDER) do
          local f, set = bars[bar], C.swing[bar]
          local two = (bar == "player" and set.offhand == "1") or (bar == "ranged" and set.onebar ~= "1" and not st.wand)
          f:SetScale(math.min(1, ((box:GetWidth() or 600) / 1.4 - 60) / math.max(1, tonumber(set.width) or 300)))
          ST.Layout(f, set, two)
          f:SetAlpha(set.enabled == "1" and 1 or .3)
          total = total + f:GetHeight() * f:GetScale()
        end
        local gap = math.max(6, (room - total) / (table.getn(ORDER) + 1))
        local y = gap
        for _, bar in ipairs(ORDER) do
          local f = bars[bar]
          f:ClearAllPoints()
          f:SetPoint("TOP", box, "TOP", 0, -y / f:GetScale())
          y = y + f:GetHeight() * f:GetScale() + gap
          ST.Align(f)
        end
        ST.Icons(bars)
      end
      SO.Layout = Layout
      Layout()

      holder:SetScript("OnUpdate", function()
        -- (3 Dec 2026, Rag's performance report) a preview: 30 updates a second is smooth enough
        if (this.fps or 0) > GetTime() then return end
        this.fps = GetTime() + .033
        local t = GetTime()
        -- the fight: swings, a queued Heroic Strike every third swing, shots
        if t - st.mhStart >= st.mhSpeed then
          st.mhStart, st.lastSwing = t, t
          st.n = st.n + 1
        end
        st.queued = (math.mod(st.n, 3) == 2 and t - st.mhStart > st.mhSpeed * .4) and "queue" or nil
        if t - st.ohStart >= st.ohSpeed then st.ohStart = t end
        if t - st.tgStart >= st.tgSpeed then st.tgStart = t end
        if t - st.rgStart >= st.rgSpeed then st.rgStart = t end
        -- an Aimed Shot, a pause, a Multi-Shot, a pause
        if not st.cast or t > st.cast.start + st.cast.dur + 1 then
          local aimed = not st.cast or st.cast.name ~= "Aimed Shot"
          st.cast = { name = aimed and "Aimed Shot" or "Multi-Shot", kind = aimed and "aimed" or "multi", start = t,
                      dur = aimed and 3 or .5 }
        end
        for bar, f in pairs(bars) do ST.Paint(f, bar, t, st) end
      end)

      local ar, ag, ab = .2, .55, .9
      if GetAccentColor then ar, ag, ab = GetAccentColor() end
      local band = W.Row(pp, 20, 0, 3)
      local bg = band:CreateTexture(nil, "BACKGROUND")
      bg:SetAllPoints(band)
      bg:SetTexture("Interface\\Buttons\\WHITE8X8")
      bg:SetVertexColor(ar, ag, ab, .22)
      local how = band:CreateFontString(nil, "OVERLAY")
      how:SetFont(W.UIFont(), 11, "OUTLINE")
      how:SetPoint("LEFT", band, "LEFT", 12, 0)
      local k = string.format("|cff%02x%02x%02x", math.floor(ar * 255), math.floor(ag * 255), math.floor(ab * 255))
      how:SetText(k .. "Click|r a bar  its settings     " .. k .. "Shift + wheel|r  taller / shorter     " .. k .. "Move frames|r  move the bars")
      W.HowTo(pp, band, how:GetText(), nil, 0)
      W.Buttons(pp, {
        { "Test on my bars (20 s)", function()
          if ST.testUntil and GetTime() < ST.testUntil then ST.testUntil = 0 else ST.Test(20) end
        end, nil, "Your real bars run a made-up fight for 20 seconds, so you can place them. Click again to stop.",
          on = function() return ST.testUntil and GetTime() < ST.testUntil end },
        { "Move frames", function() if pfUI.unlock then pfUI.unlock:Show() end end, nil, "Drag the bars where you want them." },
      })
    end)
  end

  -- ---------------------------------------------------------------- page

  local function LookSet() return C.swing.look end
  local function PlusShared(list)
    local out = { { key = "", label = "Same as Look" } }
    for _, e in ipairs(list) do table.insert(out, e) end
    return out
  end
  local NAMEPOS = { { key = "left", label = "Left" }, { key = "center", label = "Middle" }, { key = "right", label = "Right" },
    { key = "above", label = "Above the bar" }, { key = "outside", label = "Beside the bar" } }
  local function NamePos(p, g, label)
    W.More(p, label, function(q) Drop(q, "Where", nil, NAMEPOS, g, "namepos") end, "Where this text goes.")
  end
  local function TimePos(p, g, label)
    W.More(p, label, function(q) Drop(q, "Where", nil, NAMEPOS, g, "timepos") end, "Where the time goes.")
  end

  -- the cards every bar has
  local function Common(p, bar)
    local g = G(bar)
    Chk(p, "Show it", nil, g, "enabled")
    W.More(p, "A look of its own", function(q)
      Drop(q, "Texture", "Only for this bar.", PlusShared(BarList()), g, "tex")
      Drop(q, "Border", "Only for this bar.", PlusShared(ST.BORDERS), g, "border")
      Drop(q, "Grows to the", nil, { { key = "right", label = "Right" }, { key = "left", label = "Left" } }, g, "dir")
    end, "Its own texture and border, and which way it runs.")
    Chk(p, "Icon", "A picture beside the bar: your weapon, your target's face or the shot.", g, "icon")
    Sld(p, "Width", nil, 50, 600, 1, g, "width", Px)
    Sld(p, "Height", "Or Shift + wheel over it in the preview.", 4, 40, 1, g, "height", Px)
    -- (3 Dec 2026, simpler cards) text size and the fading behind the "..." on Height
    W.More(p, "Text size and fading", function(q)
      Sld(q, "Text size", nil, 6, 24, 1, g, "fontsize", Px)
      Sld(q, "Opacity in combat", nil, 0, 1, .05, g, "alpha", Pct)
      Sld(q, "Opacity out of combat", nil, 0, 1, .05, g, "oocalpha", Pct)
      Chk(q, "Fade when idle", "Goes to its out-of-combat opacity a moment after the last swing.", g, "fadeidle")
    end, "Text size, opacity in and out of combat, and fading when idle.")
  end

  local function Build(p)
    W.Heading(p, "Swing Timer", { on = O.ModuleSwitch("swing", "Swing Timer"), about = "Bars counting down to your next swing, your target's next swing and your next Auto "
      .. "Shot or wand shot - WeaponSwingTimer's bars, built in. Swings come from SuperWoW, ClassicAPI or nampower when one runs (the exact hand), "
      .. "else from the combat log." })
    Preview(p)
    -- (22 Dec 2026, "should be full control") Look has its own button now, it was under every tab
    O.CardTabs(p, {
      { "look", "Look", "INV_Misc_Gem_Sapphire_02", { "Look", "Spark and hit", "Text" } },
      { "melee", "Your swing", "INV_Sword_04", { "Your swing", "Queued attacks" } },
      { "target", "Target", "Ability_Warrior_Challange", { "Target's swing" } },
      { "ranged", "Ranged", "INV_Weapon_Bow_02", { "Auto Shot and wand", "Aimed and Multi-Shot" } },
      { "class", "Class marks", "Ability_Warrior_DecisiveStrike", { "Warrior: Slam", "Paladin: seal twisting" } },
    })

    W.Card(p, "Look", { tip = "The same looks for every bar." })
    local styles = {}
    for _, s in ipairs(ST.STYLES) do
      local tex = s.bar
      for _, b in ipairs(ST.BARS) do if b.key == s.bar then tex = b.tex end end
      table.insert(styles, { key = s.key, label = s.label, texture = tex })
    end
    W.Dropdown(p, "Style", "A whole look in one pick: texture, border, shadow, spark, height and colours. "
      .. "The settings under it change one piece at a time.", styles,
      function() return ST.CurrentStyle() end, function(v) ST.ApplyStyle(v) Up() O:Refresh() end)
    Drop(p, "Bar", "The bars' texture: any of UpsiUI's bar textures.", BarList(), LookSet, "bar")
    Drop(p, "Border", nil, ST.BORDERS, LookSet, "border")
    W.More(p, "Border", function(q)
      Sld(q, "Thickness", "In screen pixels. 0 = the border's own.", 0, 6, 1, LookSet, "bordersize", Px)
      Chk(q, "My own colour", nil, LookSet, "borderown")
      Color(q, "Border colour", nil, LookSet, "bordercolor")
    end, "How thick the border is, and its colour.")
    Sld(p, "Shadow", "A soft shadow round the bars. 0 = none.", 0, 12, 1, LookSet, "shadow", Px)
    W.More(p, "Shadow", function(q) Sld(q, "How dark", nil, .1, 1, .05, LookSet, "shadowalpha", Pct) end, "How dark the shadow is.")
    Sld(p, "Back opacity", "The empty part of the bar.", 0, 1, .05, LookSet, "backalpha", Pct)
    W.More(p, "Empty part", function(q)
      Color(q, "Back colour", nil, LookSet, "backcolor")
      Chk(q, "Texture on it too", "The empty part shows the bar's texture instead of a flat colour.", LookSet, "backtex")
    end, "The empty part's colour and texture.")
    Sld(p, "Gap between hands", "The space between the main and the off hand bar.", 0, 20, 1, LookSet, "gap", Px)

    W.Card(p, "Spark and hit", { tip = "What shows as the bar moves and as the swing lands." })
    Chk(p, "Spark", "A bright line where the bar ends.", LookSet, "spark")
    W.More(p, "Spark", function(q)
      Drop(q, "Kind", nil, { { key = "soft", label = "Soft glow" }, { key = "line", label = "Sharp line" } }, LookSet, "sparkstyle")
      Sld(q, "Size", nil, .5, 3, .1, LookSet, "sparksize", Pct)
      Color(q, "Spark colour", nil, LookSet, "sparkcolor")
    end, "The spark's kind, size and colour.")
    Chk(p, "Flash on a hit", "The bar lights up for a moment as the swing lands.", LookSet, "flash")
    Sld(p, "Warn before the hit", "The bar changes colour this long before the swing. 0 = off.", 0, 1, .05, LookSet, "soon",
      function(v) return v <= 0 and "off" or string.format("%.2f s", v) end)
    Color(p, "Warning colour", nil, LookSet, "sooncolor")

    W.Card(p, "Text", { tip = "The letters on every bar. Their size is on each bar's Height line." })
    local fonts = { { key = "", label = "Same as UpsiUI" } }
    for _, e in ipairs(W.Fonts()) do table.insert(fonts, e) end
    Drop(p, "Font", nil, fonts, LookSet, "font")
    Drop(p, "Outline", nil, { { key = "none", label = "Soft shadow" }, { key = "OUTLINE", label = "Thin" }, { key = "THICKOUTLINE", label = "Thick" } }, LookSet, "outline")
    Drop(p, "Time as", "The second number is your attack speed right now, with every haste and slow on you.",
      { { key = "1", label = "1.4" }, { key = "2", label = "1.42" }, { key = "of", label = "1.4 / 2.6" }, { key = "of2", label = "1.42 / 2.63" } }, LookSet, "timefmt")

    W.Card(p, "Your swing", { tip = "Main hand on top; the off hand under it when you dual wield." })
    Common(p, "player")
    Chk(p, "Off hand bar", nil, G("player"), "offhand")
    Chk(p, "Both in one bar", "The off hand as a thin bar inside the main hand's.", G("player"), "combined")
    Chk(p, "Bar fills up", "Off: the bar empties as the swing comes.", G("player"), "fill")
    O.Part(p, "Your swing: text")
    Chk(p, "Hand's name", "Main hand / Off hand.", G("player"), "lefttext")
    NamePos(p, G("player"), "Hand's name")
    Chk(p, "Time left", nil, G("player"), "righttext")
    TimePos(p, G("player"), "Time left")
    W.Dropdown(p, "Colours", nil, { { key = "own", label = "My own" }, { key = "class", label = "Class colour" } },
      function() return C.swing.player.colormode end, function(v) C.swing.player.colormode = v Up() end)
    Color(p, "Main hand", nil, G("player"), "maincolor")
    Color(p, "Off hand", nil, G("player"), "offcolor")
    Color(p, "Text", nil, G("player"), "textcolor")
    W.Dropdown(p, "While you cast (Slam)", "What your swing does while you cast a spell with a cast time, like Slam. "
      .. "Pauses: it waits and goes on from where it was when the cast ends (this server). Starts again: a new full "
      .. "swing when the cast lands (the old 1.12 rule). As the game client says: ClassicAPI's own timer, untouched.",
      { { key = "pause", label = "It pauses", tip = "The swing waits while you cast, then goes on from where it was." },
        { key = "restart", label = "It starts again", tip = "A new full swing when the cast lands." },
        { key = "client", label = "As the game client says", tip = "ClassicAPI's own swing timer, untouched (needs ClassicAPI)." } },
      function() return C.swing.castswing or "pause" end, function(v) C.swing.castswing = v end)

    W.Card(p, "Queued attacks", { tip = "The main hand bar changes colour while an attack waits on your next swing." })
    Color(p, "Heroic Strike / Raptor Strike", nil, G("warrior"), "queuecolor")
    Color(p, "Cleave", nil, G("warrior"), "cleavecolor")
    Color(p, "Maul", nil, G("warrior"), "maulcolor")

    W.Card(p, "Target's swing", { tip = "Your target's swing at you; shows while you fight it." })
    Common(p, "target")
    Chk(p, "Bar fills up", nil, G("target"), "fill")
    Chk(p, "Name", nil, G("target"), "lefttext")
    NamePos(p, G("target"), "Name")
    Chk(p, "Time left", nil, G("target"), "righttext")
    TimePos(p, G("target"), "Time left")
    Color(p, "Bar", nil, G("target"), "maincolor")
    Color(p, "Text", nil, G("target"), "textcolor")

    W.Card(p, "Auto Shot and wand", { tip = "A wand: one bar, full when the next shot is ready. Auto Shot (hunters): the reload, then the half-second aim (moving restarts it)." })
    Common(p, "ranged")
    Chk(p, "One bar", "Auto Shot: reload and aim in one bar (its colour changes for the aim). A wand is always one bar.", G("ranged"), "onebar")
    Chk(p, "Bar fills up", nil, G("ranged"), "fill")
    Chk(p, "Texts", nil, G("ranged"), "text")
    W.More(p, "Texts", function(q)
      Drop(q, "Name", nil, NAMEPOS, G("ranged"), "namepos")
      Drop(q, "Time", nil, NAMEPOS, G("ranged"), "timepos")
      Color(q, "Text", nil, G("ranged"), "textcolor")
    end, "Where the texts go, and their colour.")
    Color(p, "Reload / wand", nil, G("ranged"), "cooldowncolor")
    Color(p, "Aim", nil, G("ranged"), "castcolor")
    Chk(p, "Multi-Shot clip zone", "A red zone on the reload: a Multi-Shot started in it pushes your next Auto Shot back.", G("cast"), "clip")
    Color(p, "Clip zone", nil, G("cast"), "clipcolor")

    W.Card(p, "Aimed and Multi-Shot", { tip = "A cast bar for your Aimed Shot and Multi-Shot." })
    Common(p, "cast")
    Chk(p, "Aimed Shot", nil, G("cast"), "aimed")
    Chk(p, "Multi-Shot", nil, G("cast"), "multi")
    Chk(p, "Bar fills up", nil, G("cast"), "fill")
    Chk(p, "Texts", "The shot's name and the time left.", G("cast"), "text")
    W.More(p, "Texts", function(q)
      Drop(q, "Name", nil, NAMEPOS, G("cast"), "namepos")
      Drop(q, "Time", nil, NAMEPOS, G("cast"), "timepos")
      Color(q, "Text", nil, G("cast"), "textcolor")
    end, "Where the texts go, and their colour.")
    Chk(p, "Latency", "A red part at the cast's end as long as your latency: you can move once the bar reaches it.", G("cast"), "latency")
    Color(p, "Bar", nil, G("cast"), "castcolor")
    Color(p, "Latency part", nil, G("cast"), "latencycolor")

    W.Card(p, "Warrior: Slam", { tip = "Marks on your main hand bar for Slam (warriors who know it)." })
    Chk(p, "Show Slam marks", nil, G("warrior"), "slam")
    Sld(p, "Slam window", "How much of the swing's end is marked: Slam started in it delays your next swing the least.", 0, .5, .01, G("warrior"), "slamdelay",
      function(v) return string.format("%.2f s", v) end)
    Color(p, "Slam window", nil, G("warrior"), "slamcolor")
    Chk(p, "GCD mark", "A spark 1.5 s before the swing: an attack after it still leaves the global cooldown done in time for Slam.", G("warrior"), "slamgcd")
    Color(p, "GCD mark", nil, G("warrior"), "gcdcolor")
    Chk(p, "With one-handers too", "Off: only with a two-hander.", G("warrior"), "slamonehand")

    W.Card(p, "Paladin: seal twisting", { tip = "Lines on your main hand bar for seal twisting (paladins)." })
    Chk(p, "Twist line", "0.4 s before the swing: change seal after it and both seals hit.", G("paladin"), "twist")
    Chk(p, "GCD line", "1.5 s before the swing: the last moment to start a 1.5 s global cooldown that ends in time.", G("paladin"), "gcd")
    Color(p, "Twist line", nil, G("paladin"), "twistcolor")
    Color(p, "GCD line", nil, G("paladin"), "gcdcolor")
    Sld(p, "Line height", "How far the lines stand out above and below the bar.", 0, 20, 1, G("paladin"), "offset", Px)
    O.TabFilter(p)
  end

  O:AddPage("Swing Timer", "stbars", "Bars", Build)
end)
