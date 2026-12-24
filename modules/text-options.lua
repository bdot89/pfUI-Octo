-- pfUI Octo :: the Text & fonts page (10 Dec 2026, user: "I want text options ... easy to do ... change all at once or
-- just one at a time"). Pick where, pick a font, pick a style: every choice shows at once in the UI and in the preview.
-- The work is done by text-engine.lua.
pfUI:RegisterModule("text-options", "vanilla:tbc", function ()
  local B = pfUI.octoui
  local W = B and B.W
  local O = B and B.Options
  local E = pfUI.text
  if not (W and O and O.AddPage and E) then return end

  local FONTS, MORE = "Interface\\AddOns\\pfUI\\fonts\\", "Interface\\AddOns\\pfUI\\custommedia\\fonts\\"
  -- the gallery: file, name. No folder = pfUI\fonts, "+" = pfUI\custommedia\fonts
  local GALLERY = {
    { "Clean", { { "FiraSansCondensed-SemiBold", "Fira Sans" }, { "Roboto", "Roboto" }, { "+RobotoCondensed-Bold", "Roboto Condensed" },
      { "+Lato-Bold", "Lato" }, { "+SourceSans3-Bold", "Source Sans" }, { "+BarlowCondensed-Medium", "Barlow" },
      { "PT-Sans-Narrow-Bold", "PT Sans Narrow" }, { "+Oswald-SemiBold", "Oswald" } } },
    { "Game and fantasy", { { "Fonts\\FRIZQT__.TTF", "Friz Quadrata" }, { "Fonts\\MORPHEUS.ttf", "Morpheus" }, { "Fonts\\skurri.ttf", "Skurri" },
      { "+Cinzel-Bold", "Cinzel" }, { "+Alegreya-Bold", "Alegreya" }, { "+Metamorphous-Regular", "Metamorphous" },
      { "+MedievalSharp-Regular", "Medieval" }, { "+UncialAntiqua-Regular", "Uncial" }, { "+PirataOne-Regular", "Pirata" },
      { "+CaesarDressing", "Caesar" }, { "+Almendra-Regular", "Almendra" }, { "+Marcellus-Regular", "Marcellus" } } },
    { "Bold and loud", { { "+Bangers-Regular", "Bangers" }, { "+Bungee", "Bungee" }, { "+Exo2-Bold", "Exo 2" }, { "+Rajdhani-Bold", "Rajdhani" },
      { "Expressway", "Expressway" }, { "BigNoodleTitling", "Big Noodle" }, { "SquadaOne", "Squada One" }, { "LondrinaSolid", "Londrina" },
      { "+RoadRage-Regular", "Road Rage" }, { "BalooBhaina", "Baloo" }, { "Sniglet", "Sniglet" }, { "+FjallaOne-Regular", "Fjalla" } } },
    { "Pixel and even width", { { "Homespun", "Homespun" }, { "Hooge", "Hooge" }, { "RobotoMono", "Roboto Mono" }, { "Share", "Share" } } },
  }
  local function Path(f)
    if string.sub(f, 1, 1) == "+" then return MORE .. string.sub(f, 2) .. ".ttf" end
    if string.find(f, "\\") then return f end
    return FONTS .. f .. ".ttf"
  end
  E.GALLERY, E.Path = GALLERY, Path

  local picked = "all"
  -- saving: the sliders move many times a second, the UI follows a moment later
  local late = CreateFrame("Frame")
  late:Hide()
  late:SetScript("OnUpdate", function()
    if GetTime() < this.at then return end
    this:Hide()
    E.Apply()
  end)
  local paint
  local function Set(key, v, slow)
    C.text[picked] = C.text[picked] or {}
    C.text[picked][key] = v
    if slow then
      E.Forget()
      late.at = GetTime() + .15
      late:Show()
    else
      E.Apply()
    end
    if paint then paint() end
  end
  local function Raw(key) return C.text[picked] and C.text[picked][key] or "" end
  local function Changed(place)
    local t = C.text[place]
    return t and ((t.font or "") ~= "" or (t.style or "") ~= "" or (tonumber(t.size) or 0) ~= 0 or (t.shade or "") ~= "")
  end
  E.Changed = Changed
  function E.Reset(place)
    for _, p in ipairs({ "all", unpack(E.KEYS) }) do
      if not place or p == place then C.text[p] = { font = "", style = "", size = "0", shade = "" } end
    end
    E.Apply()
  end

  O:AddPage("Settings", "sttext", "Text & fonts", function(p)
    W.Heading(p, "Text & fonts", { about = "Every text of the UI: all at once, or one place at a time." })

    local tiles = { place = {}, font = {}, style = {} }
    -- a row of equal buttons
    local function Grid(list, cols, h, make)
      local n = table.getn(list)
      local i = 1
      while i <= n do
        local row = W.Row(p, h, 0, 5)
        local w = math.floor((row:GetWidth() - (cols - 1) * 6) / cols)
        for c = 0, cols - 1 do
          local d = list[i + c]
          if d then
            local b = W.Button(row, " ", w, h)
            b:SetPoint("LEFT", row, "LEFT", c * (w + 6), 0)
            make(b, d)
          end
        end
        i = i + cols
      end
    end

    -- ---------------- preview
    local box
    W.Pin(p, "Preview", "Your choices on sample text. Pictured for the place you picked.", function(pp) box = W.Box(pp, 112) end)
    local draw = {}
    local function Sample(text, size, r, g, b, pt, x, y)
      local fs = box:CreateFontString(nil, "OVERLAY")
      fs:SetPoint(pt, box, pt, x, y)
      fs:SetTextColor(r, g, b)
      table.insert(draw, { fs = fs, text = text, size = size })
      return fs
    end
    Sample("Upsilon  60", 16, 1, 1, 1, "TOPLEFT", 14, -8)
    Sample("4213 / 5200   81%", 13, .55, .95, .6, "TOPLEFT", 14, -32)
    Sample("Frostbolt   1.4", 13, .6, .85, 1, "TOPLEFT", 14, -54)
    Sample("[Party] Pull in 5, watch the adds! 0123456789", 13, .67, .67, 1, "BOTTOMLEFT", 14, 10)
    Sample("1847", 40, 1, .82, .2, "TOP", -70, -6)
    Sample("Critical!", 22, 1, .35, .3, "TOP", -70, -52)
    Sample("12", 34, 1, 1, 1, "TOP", 70, -8)
    Sample("S-3", 12, .9, .9, .9, "TOP", 70, -54)
    Sample("AaBbGgQq", 20, 1, 1, 1, "TOPRIGHT", -14, -10)
    Sample("Onyxia  ??", 14, 1, .5, .4, "TOPRIGHT", -14, -40)
    Sample("2:35   x5", 14, 1, 1, .6, "BOTTOMRIGHT", -14, 10)
    local probe = box:CreateFontString(nil, "OVERLAY")
    local function Draw(fs, m, font, size)
      E.Draw(fs, m, font, size, "OUTLINE", probe.SetFont, probe.SetShadowOffset, probe.SetShadowColor)
    end

    -- ---------------- ready-made (was on UI look > Text too, 22 Dec 2026: one place)
    W.Card(p, "Ready-made", { basic = true, tip = "A whole look for every text in one click. As drawn = each part's own fonts." })
    do
      local FT = "Interface\\AddOns\\pfUI\\fonts\\"
      local list = {}
      for _, rd in ipairs({
        { "Clear", { font = FT .. "Roboto.ttf", style = "shadow", size = "0" } },
        { "Crisp", { font = FT .. "Expressway.ttf", style = "outline", size = "0" } },
        { "Large", { font = FT .. "Roboto.ttf", style = "shadow", size = "2" } },
        { "Strong", { font = FT .. "FiraSansCondensed-SemiBold.ttf", style = "thick", size = "1" } },
        { "Storybook", { font = "Fonts\\FRIZQT__.TTF", style = "raised", size = "1" } },
        { "As drawn" },
      }) do
        local set = rd[2]
        table.insert(list, { rd[1], function()
          if set then
            C.text.all = { font = set.font, style = set.style, size = set.size, shade = "" }
            E.Forget()
            E.Apply()
          else
            E.Reset()
          end
          W.Refresh(p)
          paint()
        end, 110 })
      end
      W.Buttons(p, list)
    end

    -- ---------------- where
    W.Card(p, "1  Where", { text = "Everything changes the whole UI. A place you change on its own keeps its own font, style and colour; its size is added to Everything's." })
    local function Place(b, d)
      b.place = d[1]
      b.word = d[2]
      b:SetScript("OnClick", function()
        picked = this.place
        if PlaySound then PlaySound("igMainMenuOptionCheckBoxOn") end
        W.Refresh(p)
        paint()
      end)
      W.Tip(b, d[2], d.tip or "Change only this. A star: it has its own settings.")
      table.insert(tiles.place, b)
    end
    Grid({ { "all", "Everything", tip = "All text at once." } }, 1, 28, Place)
    for _, g in ipairs({ { "unit", "Unit frames and nameplates" }, { "fight", "In a fight" }, { "rest", "The rest" } }) do
      W.Note(p, g[2])
      local list = {}
      for _, pl in ipairs(E.PLACES) do if pl[3] == g[1] then table.insert(list, pl) end end
      Grid(list, 4, 24, Place)
    end

    -- ---------------- font
    W.Card(p, "2  Font")
    local function Font(b, d)
      b.font, b.word = d[1], d[2]
      if d[1] ~= "" and d[1] ~= "own" then b.label:SetFont(d[1], 14, "") end
      b.label:SetText(d[2])
      b:SetScript("OnClick", function() Set("font", this.font) end)
      W.Tip(b, d[2], d[3])
      table.insert(tiles.font, b)
    end
    Grid({ { "", "As it is", "No change: every part keeps the font it has." },
      { "own", "UpsiUI's own", "This place keeps UpsiUI's own font, whatever Everything says." } }, 2, 26, Font)
    for _, g in ipairs(GALLERY) do
      W.Note(p, g[1])
      local list = {}
      for _, f in ipairs(g[2]) do
        local path = Path(f[1])
        if W.FontOK(path) then table.insert(list, { path, f[2] }) end
      end
      Grid(list, 4, 28, Font)
    end
    W.Dropdown(p, "More fonts", "Every font UpsiUI knows, also those of other add-ons you have.", function()
      local out = { { key = "", label = "As it is" } }
      for _, f in ipairs(W.Fonts()) do table.insert(out, { key = f.key, label = f.label, font = f.key }) end
      return out
    end, function() return Raw("font") end, function(v) Set("font", v) end)

    -- ---------------- style
    W.Card(p, "3  Style")
    local styles = { { "", "As it is", tip = "No change." } }
    for _, s in ipairs(E.STYLES) do table.insert(styles, { s.key, s.label, tip = s.tip, style = s }) end
    table.insert(styles, { "own", "UpsiUI's own", tip = "This place keeps UpsiUI's own style, whatever Everything says." })
    Grid(styles, 5, 40, function(b, d)
      b.style, b.st, b.word = d[1], d.style, d[2]
      b.label:SetText(d[2])
      b:SetScript("OnClick", function() Set("style", this.style) end)
      W.Tip(b, d[2], d.tip)
      table.insert(tiles.style, b)
    end)

    W.Card(p, "4  Size and 3D colour")
    W.Slider(p, "Bigger or smaller", "Added to the size each text has, so big stays big and small stays small.", -6, 10, 1,
      function() return tonumber(Raw("size")) or 0 end, function(v) Set("size", tostring(v), true) end,
      function(v) return v > 0 and "+" .. v or tostring(v) end)
    W.Color(p, "Shadow and 3D side", "The colour of the shadow and of the 3D side. Black reads best; dark gold, red or blue look great on big text.",
      function()
        local v = Raw("shade")
        if v == "" then v = C.text.all and C.text.all.shade or "" end
        if v == "" then return 0, 0, 0, 1 end
        return GetStringColor(v)
      end, function(r, g, b) Set("shade", string.format("%.3f,%.3f,%.3f,1", r, g, b), true) end, "0,0,0,1")
    W.Buttons(p, {
      { "Reset this place", function() E.Reset(picked) W.Refresh(p) paint() end, 150, "Back to how UpsiUI sets it." },
      { "Reset all text", function() E.Reset() W.Refresh(p) paint() end, 150, "Everything and every place back to how UpsiUI sets them." },
    })
    -- (from pfUI's old Settings > General page) the fonts under all of it
    W.Card(p, "Game fonts", { tip = "The font every text starts from, and the texts the game draws itself. Changes after a reload; names and damage numbers after you log in again." })
    local function Fonts(extra)
      local out = {}
      local list = pfUI.gui and pfUI.gui.dropdowns and pfUI.gui.dropdowns.fonts or {}
      for _, e in ipairs(list) do
        local _, _, k, l = string.find(e, "^(.-):(.*)$")
        if k then table.insert(out, { key = k, label = l }) end
      end
      if extra then table.insert(out, extra) end
      return out
    end
    local function GG() return C.global end
    local function Later() pfUI.gui.settingChanged = true end
    O.Drop(p, "Main font", "Every text without a font of its own.", Fonts(), GG, "font_default", Later)
    O.PfSld(p, "Main size", nil, 6, 24, 1, GG, "font_size", Later, function(v) return v .. " px" end)
    O.Drop(p, "Names over heads", "Drawn by the game.", Fonts(), GG, "font_unit_name", Later)
    O.Drop(p, "Damage numbers", "The game's own numbers over units. Invisible hides them.",
      Fonts({ key = "Interface\\AddOns\\pfUI\\fonts\\AdobeBlank.ttf", label = "Invisible" }), GG, "font_combat", Later)
    O.PfChk(p, "Keep the game's own fonts", "UpsiUI leaves every font as the game has it.", GG, "font_blizzard", Later)
    O.PfChk(p, "Font for my language", "Picks a font that has your client language's letters.", GG, "force_region", Later)

    function paint()
      for _, b in ipairs(tiles.place) do
        W.Pick(b, b.place == picked)
        b.label:SetText((Changed(b.place) and "|cffffd24d*|r " or "") .. W.T(b.word))
      end
      local font, style = Raw("font"), Raw("style")
      for _, b in ipairs(tiles.font) do
        if b.font == "" then b.label:SetText(picked == "all" and "As it is" or "Same as Everything") end
        if b.font == "own" then if picked == "all" then b:Hide() else b:Show() end end
        W.Pick(b, string.lower(b.font) == string.lower(font))
      end
      local m = E.Get(picked)
      for _, b in ipairs(tiles.style) do
        if b.style == "" then b.label:SetText(picked == "all" and "As it is" or "Same as Everything") end
        if b.style == "own" then if picked == "all" then b:Hide() else b:Show() end end
        W.Pick(b, b.style == style)
        if b.st then
          Draw(b.label, { font = m.font, style = b.st, size = 0, r = m.r, g = m.g, b = m.b }, pfUI.font_default, 15)
          b.label:SetTextColor(1, 1, 1)
        end
      end
      for _, d in ipairs(draw) do
        Draw(d.fs, m, pfUI.font_default, d.size)
        d.fs:SetText(d.text)
      end
    end
    table.insert(p.items, { Refresh = function() paint() end })
    paint()
  end)

  _G.SLASH_PFTEXT1, _G.SLASH_PFTEXT2 = "/pftext", "/fonts"
  _G.SlashCmdList["PFTEXT"] = function() O:Open("sttext") end
end)
