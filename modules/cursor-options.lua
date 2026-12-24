if UpsiUI_Skip then return end pfUI:RegisterModule("cursor-options", "vanilla:tbc", function ()
  -- pfUI Octo :: the Cursor page (5 Dec 2026, modules/cursor.lua), Quality of Life's second tab: the cursor ring and the
  -- player crosshair, with a live preview of both. /pfcursor, /pfcrosshair open it.
  local OU = pfUI.octoui
  local W = OU and OU.W
  local O = OU and OU.Options
  local CR, CH = pfUI.cursor, pfUI.crosshair
  if not W or not O or not O.AddPage or not CR or not CH then return end
  local function G() return C.cursor end
  local function X() return C.crosshair end
  CR.ver = CR.ver or 0
  local function Up()
    CR.ver = CR.ver + 1
    CR.Apply()
    CH.Apply()
  end
  local function Chk(p, label, desc, grp, key) return O.PfChk(p, label, desc, grp, key, Up) end
  local function Sld(p, label, desc, min, max, step, grp, key, fmt) return O.PfSld(p, label, desc, min, max, step, grp, key, Up, fmt) end
  local function Drop(p, label, desc, options, grp, key)
    return W.Dropdown(p, label, desc, options, function() return grp()[key] end, function(v) grp()[key] = v Up() end)
  end
  local function Color(p, label, desc, grp, key)
    return W.Color(p, label, desc, function()
      return CR.Col(grp()[key] or "1,1,1,1")
    end, function(r, g, b, a)
      grp()[key] = string.format("%.2f,%.2f,%.2f,%.2f", r, g, b, a or 1)
      Up()
    end, function() return pfUI.ConfigDefault(grp(), key) end)
  end
  local function Px(v) return math.floor(v + .5) .. " px" end
  local function Yd(v) return math.floor(v + .5) .. " yd" end
  local function Pct(v) return math.floor(v * 100 + .5) .. "%" end
  local STATE = { none = "No enemy target", melee = "In melee range", ranged = "In spell range", out = "Too far" }

  local function Build(p)
    W.Heading(p, "Cursor ring & crosshair", {
      about = "A ring that follows your mouse, so you never lose it in a fight, with your casts and the global cooldown "
        .. "running round it. And a crosshair over your character that turns green, yellow or red with your target's "
        .. "range. Both are off until you tick them below. /upsicursor and /upsicrosshair open this page; add on or off "
        .. "to switch them (/upsicursor on)." })

    W.Pin(p, "Preview", "Both, live, with your settings: the ring plays a cast, then the global cooldown; the crosshair goes through its range colours.", function(pp)
      local box = W.Box(pp, 150)
      local holder = CreateFrame("Frame", nil, box)
      holder:SetAllPoints(box)
      holder:SetFrameStrata("FULLSCREEN")
      local L = CR.NewLook(holder)
      L.f:SetPoint("CENTER", box, "CENTER", -140, 4)
      local XL = CH.NewLook(holder)
      XL.f:SetPoint("CENTER", box, "CENTER", 140, 4)
      local lt = W.Font(holder:CreateFontString(nil, "OVERLAY"), 11, 1, 1, 1)
      lt:SetPoint("BOTTOM", box, "BOTTOM", -140, 8)
      local rt = W.Font(holder:CreateFontString(nil, "OVERLAY"), 11, 1, 1, 1)
      rt:SetPoint("BOTTOM", box, "BOTTOM", 140, 8)
      local seen
      local function Paint()
        if seen ~= CR.ver then
          seen = CR.ver
          CR.ApplyLook(L, 1.4)
          L.grow = nil
          CH.ApplyLook(XL, 1.6)
          XL.f:SetAlpha(tonumber(X().alpha) or .9)
          XL.state = nil
        end
        local t = math.mod(GetTime(), 4)
        local cast, gcd
        if t < 2 then cast = t / 2 elseif t < 2.6 then gcd = (t - 2) / .6 end
        CR.DrawLook(L, cast, gcd, true, 1)
        if G().flash == "1" and t >= 2 and t < 2.35 then CR.FlashLook(L, t - 2) else CR.FlashLook(L, nil) end
        lt:SetText((G().enable == "1" and "" or "|cff999999(off)|r ") .. (cast and "Casting" or (gcd and "Global cooldown" or "Cursor ring")))
        local st = ({ "none", "melee", "ranged", "out" })[math.mod(math.floor(GetTime() / 1.2), 4) + 1]
        if X().range ~= "1" then st = "none" end
        if st ~= XL.state then CH.Paint(XL, st) end
        rt:SetText((X().enable == "1" and "" or "|cff999999(off)|r ") .. (X().range == "1" and STATE[st] or "Crosshair"))
      end
      holder:SetScript("OnUpdate", function() Paint() end)
      Paint()
      if p.items then table.insert(p.items, { Refresh = function() seen = nil Paint() end }) end
      W.Buttons(pp, {
        { "Try the ring", function() CR.Try() end, 120, "Shows the ring at your mouse with a pretend cast and global cooldown (also when it is off)." },
        { "Line up the crosshair", function() CH.Try(20) end, 160, "Shows the crosshair for 20 seconds (also when it is off) so you can move it over your character with the sliders below." },
      })
    end)

    W.Card(p, "Cursor ring", { icon = "Interface\\Icons\\Spell_Nature_WispSplode", tip = "A ring round your mouse pointer." })
    Chk(p, "Cursor ring", "A ring that follows your mouse pointer.", G, "enable")
    Drop(p, "Show it", "When the ring is there. Casts and the global cooldown always show while the ring is on.",
      { { key = "always", label = "Always" }, { key = "combat", label = "In combat (and while casting)" }, { key = "busy", label = "Only while casting / GCD" } }, G, "show")
    Sld(p, "Size", "How big the ring is (its outer edge from the pointer).", 12, 70, 1, G, "size", Px)
    Drop(p, "Thickness", nil, { { key = "1", label = "Thin" }, { key = "2", label = "Normal" }, { key = "3", label = "Thick" } }, G, "thick")
    Drop(p, "Ring colour", nil, { { key = "class", label = "Class colour" }, { key = "custom", label = "My own colour" } }, G, "colormode")
    Color(p, "Own colour", "The ring's colour when \"My own colour\" is picked. Its see-through-ness counts for the class colour too.", G, "color")
    Chk(p, "Centre dot", "A small dot in the middle of the ring.", G, "dot")
    Sld(p, "Dot size", nil, 2, 14, 1, G, "dotsize", Px)

    W.Card(p, "Casts and the global cooldown", { icon = "Interface\\Icons\\Spell_Holy_MagicalSentry", tip = "Your casts fill the ring; the global cooldown runs round a smaller ring inside it." })
    Chk(p, "Cast ring", "Your casts fill the ring as they go; channels start full and drain.", G, "cast")
    Color(p, "Cast colour", nil, G, "castcolor")
    Chk(p, "Flash when a cast lands", "A quick flash of the ring when a cast finishes.", G, "flash")
    Chk(p, "Global cooldown ring", "The global cooldown runs round a smaller ring inside.", G, "gcd")
    Color(p, "Global cooldown colour", nil, G, "gcdcolor")
    Chk(p, "Hide the GCD while casting", "Only the cast shows while a cast runs; the GCD comes back if any is left after it.", G, "gcdcast")
    W.Buttons(p, { { "GCD bar too", function() O:Open("gcdbar") end, 120, "The global cooldown as a bar, under your cast bar or anywhere (Swing Timer > GCD bar)." } })

    W.Card(p, "Finding your mouse", { icon = "Interface\\Icons\\INV_Misc_Spyglass_02", tip = "Extras that help you keep track of the pointer." })
    Chk(p, "Shake to find", "Shake the mouse and the ring grows big for a moment, so you can see where the pointer is.", G, "shake")
    Chk(p, "Hide while turning the camera", "The game hides the pointer while you hold the right mouse button; the ring hides with it.", G, "look")

    W.Card(p, "Crosshair", { icon = "Interface\\Icons\\Ability_Hunter_SniperShot", tip = "A mark over your character." })
    Chk(p, "Crosshair", "A mark over your character, coloured by your target's range.", X, "enable")
    Drop(p, "Show it", nil, { { key = "always", label = "Always" }, { key = "combat", label = "In combat" }, { key = "target", label = "With an enemy targeted" }, { key = "either", label = "In combat or with an enemy targeted" } }, X, "show")
    Drop(p, "Shape", nil, { { key = "cross", label = "Cross" }, { key = "crossdot", label = "Cross + dot" }, { key = "dot", label = "Dot" }, { key = "circle", label = "Circle" }, { key = "circledot", label = "Circle + dot" }, { key = "circlecross", label = "Circle + cross" } }, X, "shape")
    Sld(p, "Size", nil, 8, 80, 1, X, "size", Px)
    Sld(p, "Line thickness", nil, 1, 6, 1, X, "thick", Px)
    Sld(p, "Gap in the middle", "Space between the cross's lines and the middle.", 0, 20, 1, X, "gap", Px)
    Sld(p, "See-through", nil, .1, 1, .05, X, "alpha", Pct)
    Chk(p, "Black outline", "A thin black edge so it shows on bright ground.", X, "outline")

    W.Card(p, "Lining it up", { icon = "Interface\\Icons\\INV_Misc_Map_01", tip = "The 1.12 game cannot tell an addon where your character is on the screen, so the crosshair sits at the middle and you move it over your character here." })
    W.Note(p, "Click \"Line up the crosshair\" in the preview, then move it over your character. Zooming the camera moves your character a little, so line it up at the zoom you play at.")
    Sld(p, "Left / right", nil, -400, 400, 1, X, "x", Px)
    Sld(p, "Up / down", nil, -400, 400, 1, X, "y", Px)
    W.Buttons(p, { { "Back to the middle", function() X().x, X().y = "0", "0" Up() O:Refresh() end, 150, "Puts the crosshair back at the middle of the screen." } })

    W.Card(p, "Range colours", { icon = "Interface\\Icons\\Ability_Hunter_Pathfinding", tip = "The crosshair's colour says how far your target is." })
    Chk(p, "Colour by range", "Off: always the first colour.", X, "range")
    Color(p, "No enemy target", nil, X, "c_none")
    Color(p, "In melee range", nil, X, "c_melee")
    Color(p, "In spell range", nil, X, "c_ranged")
    Color(p, "Too far", nil, X, "c_out")
    W.Note(p, "Melee range comes from the Attack button on your action bars when you have one there (the same check that turns it red), else from the distance below. Distance needs ClassicAPI, SuperWoW or UnitXP; without them the game's own 10 and 28 yard checks are used.")
    Sld(p, "Melee range", "Used when there is no Attack button on your bars.", 3, 10, .5, X, "meleeyd", Yd)
    Sld(p, "Spell range", "30 for most spells, 35 for hunters, 40 for heals.", 20, 45, 1, X, "rangeyd", Yd)
  end

  O:AddPage("Cursor", "qolcursor", "Cursor & crosshair", Build)
end)
