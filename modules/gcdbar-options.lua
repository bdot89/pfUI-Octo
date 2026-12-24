if UpsiUI_Skip then return end pfUI:RegisterModule("gcdbar-options", "vanilla:tbc", function ()
  -- pfUI Octo :: the GCD bar page (5 Dec 2026, modules/gcdbar.lua), a tab beside the swing bars (Swing Timer > GCD bar),
  -- with a live preview. /pfgcd opens it.
  local OU = pfUI.octoui
  local W = OU and OU.W
  local O = OU and OU.Options
  local GB, CR = pfUI.gcdbar, pfUI.cursor
  if not W or not O or not O.AddPage or not GB or not CR then return end
  local function G() return C.gcdbar end
  GB.ver = GB.ver or 0
  local function Up()
    GB.ver = GB.ver + 1
    GB.Apply()
  end
  local function Chk(p, label, desc, key) return O.PfChk(p, label, desc, G, key, Up) end
  local function Sld(p, label, desc, min, max, step, key, fmt) return O.PfSld(p, label, desc, min, max, step, G, key, Up, fmt) end
  local function Drop(p, label, desc, options, key)
    return W.Dropdown(p, label, desc, options, function() return G()[key] end, function(v) G()[key] = v Up() end)
  end
  local function Color(p, label, desc, key)
    return W.Color(p, label, desc, function() return CR.Col(G()[key] or "1,1,1,1") end, function(r, g, b, a)
      G()[key] = string.format("%.2f,%.2f,%.2f,%.2f", r, g, b, a or 1)
      Up()
    end, function() return pfUI.ConfigDefault(G(), key) end)
  end
  local function Px(v) return math.floor(v + .5) .. " px" end
  local function Pct(v) return math.floor(v * 100 + .5) .. "%" end
  local function Secs(v) return string.format("%.2f s", v) end
  local function Textures()
    local out = {}
    local list = pfUI.gui and pfUI.gui.dropdowns and pfUI.gui.dropdowns.uf_bartexture
    for _, e in ipairs(list or {}) do
      local _, _, k, l = string.find(e, "^(.-):(.*)$")
      if k then table.insert(out, { key = k, label = l, texture = k }) end
    end
    if table.getn(out) == 0 then table.insert(out, { key = pfUI_DIR .. "img\\bar", label = "UpsiUI" }) end
    return out
  end
  local SOURCE = {
    nampower = "nampower (exact, straight from the game)",
    ClassicAPI = "ClassicAPI (exact, straight from the game)",
    spellbook = "your spellbook (the plain game's way)",
  }
  function GB.SourceText()
    local src = CR.gcdSource
    if not src then
      if _G.GetSpellIdCooldown then src = "nampower" elseif C_Spell and C_Spell.GetSpellCooldown then src = "ClassicAPI" else src = "spellbook" end
      return "Read from: " .. SOURCE[src] .. " |cff999999(not seen yet: use a spell)|r"
    end
    return "Read from: " .. (SOURCE[src] or src)
  end

  local function Build(p)
    W.Heading(p, "GCD bar", { on = O.KeySwitch(G, "enable", "The GCD bar on or off.", Up),
      about = "A bar for the global cooldown: the 1.5 seconds (1 second for rogues and cat form) after a spell when "
        .. "your other spells wait. Watch it to press the next spell the moment it is ready. It reads the global "
        .. "cooldown from nampower or ClassicAPI when you have them (exact), else from your spellbook. /upsigcd opens "
        .. "this page; /upsigcd on or off switches it." })

    W.Pin(p, "Preview", "The bar with your settings, running a global cooldown again and again.", function(pp)
      local box = W.Box(pp, 110)
      local holder = CreateFrame("Frame", nil, box)
      holder:SetAllPoints(box)
      holder:SetFrameStrata("FULLSCREEN")
      local L = GB.NewLook(holder)
      L.f:SetPoint("CENTER", box, "CENTER", 0, 6)
      local src = W.Font(holder:CreateFontString(nil, "OVERLAY"), 10, .8, .8, .8)
      src:SetPoint("BOTTOM", box, "BOTTOM", 0, 6)
      local seen
      local function Paint()
        if seen ~= GB.ver then
          seen = GB.ver
          local w = tonumber(G().width) or 200
          local scale = math.min(1.5, 420 / math.max(1, w))
          if G().dir == "up" or G().dir == "down" then scale = math.min(1.2, 80 / math.max(1, w)) end
          GB.ApplyLook(L, scale)
        end
        local t = math.mod(GetTime(), 2.2)
        local frac, left
        if t < 1.5 then frac, left = t / 1.5, 1.5 - t end
        GB.Draw(L, frac, left, "Interface\\Icons\\Spell_Frost_FrostBolt02")
        if G().flash == "1" and t >= 1.5 then GB.Flash(L, t - 1.5) else GB.Flash(L, nil) end
        src:SetText((G().enable == "1" and "" or "|cff999999(off)|r  ") .. GB.SourceText())
      end
      holder:SetScript("OnUpdate", function() Paint() end)
      Paint()
      if p.items then table.insert(p.items, { Refresh = function() seen = nil Paint() end }) end
      W.Buttons(pp, {
        { "Try it on screen", function() GB.Try() end, 140, "Shows the real bar for 6 seconds with pretend global cooldowns (also when it is off)." },
        { "Move it", function()
          G().anchor = "free"
          Up()
          if pfUI.unlock and pfUI.unlock.Focus then pfUI.unlock.Focus("pfGCDBar") elseif pfUI.unlock then pfUI.unlock:Show() end
          O:Refresh()
        end, 100, "Frees the bar from the cast bar and opens Move Frames so you can drag it anywhere." },
      })
    end)

    W.Card(p, "Where", { icon = "Interface\\Icons\\INV_Misc_Map_01", tip = "Under your cast bar, or anywhere you move it." })
    Drop(p, "Where", nil, { { key = "castbar", label = "With the cast bar" }, { key = "free", label = "Anywhere (Move Frames)" } }, "anchor")
    Drop(p, "Side of the cast bar", nil, { { key = "below", label = "Below" }, { key = "above", label = "Above" } }, "side")
    Sld(p, "Gap to the cast bar", nil, 0, 30, 1, "gap", Px)
    Chk(p, "As wide as the cast bar", "Takes the cast bar's width (the width slider is used otherwise).", "matchwidth")

    W.Card(p, "Size and look", { icon = "Interface\\Icons\\INV_Misc_Gem_Variety_01", tip = "How the bar looks." })
    Sld(p, "Width", "Its length (height for an up / down bar).", 40, 600, 1, "width", Px)
    Sld(p, "Height", "Its thickness.", 2, 40, 1, "height", Px)
    Drop(p, "Direction", nil, { { key = "right", label = "Left to right" }, { key = "left", label = "Right to left" }, { key = "up", label = "Bottom to top" }, { key = "down", label = "Top to bottom" } }, "dir")
    Drop(p, "Fill", nil, { { key = "fill", label = "Fills up (full = ready)" }, { key = "drain", label = "Empties (empty = ready)" } }, "fill")
    W.Dropdown(p, "Bar texture", nil, Textures(), function() return G().texture end, function(v) G().texture = v Up() end)
    Drop(p, "Bar colour", nil, { { key = "class", label = "Class colour" }, { key = "custom", label = "My own colour" } }, "colormode")
    Color(p, "Own colour", "Used with \"My own colour\". Its see-through-ness counts for the class colour too.", "color")
    Color(p, "Background", nil, "bg")
    Chk(p, "Border", "UpsiUI's thin border round the bar.", "border")
    Chk(p, "Spark", "A bright line at the bar's moving edge.", "spark")
    Color(p, "Spark colour", nil, "sparkcolor")
    Sld(p, "See-through", nil, .1, 1, .05, "alpha", Pct)

    W.Card(p, "Text and icon", { icon = "Interface\\Icons\\INV_Misc_Note_01", tip = "The time left and the spell that started the global cooldown." })
    Chk(p, "Time left", "Seconds left on the global cooldown.", "text")
    Drop(p, "Time place", nil, { { key = "center", label = "In the middle" }, { key = "end", label = "Past the end" } }, "textpos")
    Drop(p, "Decimals", nil, { { key = "1", label = "1.2" }, { key = "2", label = "1.25" } }, "decimals")
    Sld(p, "Text size", nil, 6, 24, 1, "textsize", Px)
    Color(p, "Text colour", nil, "textcolor")
    Chk(p, "Spell icon", "The icon of the spell that started the global cooldown. With SuperWoW any spell (macros too); without it, the action button you pressed.", "icon")
    Sld(p, "Icon size", nil, 8, 48, 1, "iconsize", Px)

    W.Card(p, "When it shows", { icon = "Interface\\Icons\\Spell_Holy_BorrowedTime", tip = "When the bar is on the screen." })
    Drop(p, "Show it", nil, { { key = "busy", label = "Only while the GCD runs" }, { key = "combat", label = "In combat (empty when ready)" }, { key = "always", label = "Always (empty when ready)" } }, "show")
    Chk(p, "Hide while casting", "The cast bar already shows a cast: the GCD bar waits until it ends.", "hidecast")
    Chk(p, "Flash when ready", "A quick flash the moment the global cooldown ends.", "flash")
    Sld(p, "Fade time", "How long it takes to fade in and out (0 = at once).", 0, 1, .05, "fade", Secs)
  end

  O:AddPage("GCD Bar", "gcdbar", "GCD bar", Build)
end)
