if UpsiUI_Skip then return end pfUI:RegisterModule("themes", "vanilla:tbc", function ()
  -- pfUI Octo :: themes for everything (21 Dec 2026, Discord: "Support for skinning your pfUI as a whole so
  -- they can fully customize what they need"; user: "Themes for everything").
  -- A theme is every LOOK setting of every module at once: colours, borders, backdrops, fonts, bar textures,
  -- skins, glows and styles. Never sizes, positions or what is switched on. Ready-made themes, your own saved
  -- ones, and a theme string to share. Applying one saves the look you had as "Before ..." first (a way back
  -- without chat), then reloads.

  local TH = {}
  pfUI.themes = TH

  -- ------------------------------------------------------------ which settings are look

  -- a setting is look when its name has one of these in it ...
  local LOOK = { "color", "colour", "texture", "font", "skin", "background", "backdrop", "border",
                 "tint", "glow", "accent", "shadow", "style", "look", "theme" }
  -- ... and none of these (sizes, places, switches)
  local NOTLOOK = { "size", "width", "height", "pos", "anchor", "offset", "spacing", "enable", "scale",
                    "point", "_x", "_y", "count", "list", "filter" }
  -- whole groups that are never look
  local SKIPGROUP = { themes = true, position = true, disabled = true, addonskin = true, octonew = true,
                      layouts = true, profiles = true }
  -- look settings whose names say nothing
  local EXTRA = { ["appearance.accent.mode"] = true, ["global.font_unit_style"] = true,
                  ["appearance.border.default"] = true }
  -- names with a look word in them that are switches or lists of your own, not looks
  local SKIPKEY = { autolookup = true, lookall = true, firstlook = true, shadowform = true, glow_names = true,
                    glow_procs = true, glow_reactive = true, glownew = true, glowrange = true, borderonlygear = true,
                    borderlimit = true }

  local function Has(name, words)
    for _, w in ipairs(words) do
      if string.find(name, w, 1, true) then return true end
    end
    return false
  end

  function TH.IsLook(path, key)
    if EXTRA[path] then return true end
    if SKIPKEY[key] then return false end
    local k = string.lower(key)
    return Has(k, LOOK) and not Has(k, NOTLOOK)
  end

  -- every look setting now: { ["group.sub.key"] = "value" }
  function TH.Capture(config)
    local out = {}
    local function Walk(t, path, depth)
      for k, v in pairs(t) do
        if type(k) == "string" and not string.find(k, "[%.=%^~]") then
          local p = path and (path .. "." .. k) or k
          if type(v) == "table" then
            if depth < 3 and not (depth == 0 and SKIPGROUP[k]) then Walk(v, p, depth + 1) end
          elseif depth > 0 and (type(v) == "string" or type(v) == "number") and TH.IsLook(p, k) then
            local s = tostring(v)
            if not string.find(s, "[\n=%^~]") then out[p] = s end
          end
        end
      end
    end
    Walk(config or pfUI_config, nil, 0)
    return out
  end

  -- a font someone else has and you have not would leave text without any font
  local probe
  local function FontLoads(path)
    if not probe then probe = UIParent:CreateFontString(nil, "OVERLAY") end
    probe:SetFont("Fonts\\FRIZQT__.TTF", 12, "")
    probe:SetFont(path, 12, "")
    local now = probe:GetFont()
    local function N(s) return string.lower(string.gsub(s or "", "/", "\\")) end
    return type(now) == "string" and N(now) == N(path)
  end

  -- writes a theme into the config; only LOOK settings (a pasted theme may hold anything) that exist already
  function TH.Apply(theme, config)
    config = config or pfUI_config
    local n = 0
    for p, v in pairs(theme) do
      local t, last = config, nil
      local keys = {}
      for part in string.gfind(p, "[^%.]+") do table.insert(keys, part) end
      for i = 1, table.getn(keys) - 1 do
        t = type(t) == "table" and t[keys[i]] or nil
      end
      last = keys[table.getn(keys)]
      if type(t) == "table" and last and t[last] ~= nil and type(t[last]) ~= "table"
        and table.getn(keys) > 1 and not SKIPGROUP[keys[1]] and TH.IsLook(p, last)
        and not (string.find(string.lower(v), "%.ttf$") and not FontLoads(v)) then
        if type(t[last]) == "number" then t[last] = tonumber(v) or t[last] else t[last] = v end
        n = n + 1
      end
    end
    return n
  end

  -- pfUI's own default for every look setting there is
  function TH.Defaults(config)
    local out = {}
    for p in pairs(TH.Capture(config)) do
      local keys = {}
      for part in string.gfind(p, "[^%.]+") do table.insert(keys, part) end
      local d = pfUI.configDefaults and pfUI.configDefaults[keys[1]]
      local v
      if d then
        if table.getn(keys) == 2 then v = d.v[keys[2]]
        elseif table.getn(keys) == 3 then v = d.s[keys[2]] and d.s[keys[2]][keys[3]] end
      end
      if v ~= nil then out[p] = tostring(v) end
    end
    return out
  end

  -- ------------------------------------------------------------ ready-made themes

  local FONT = pfUI_DIR .. "fonts\\"
  local IMG = pfUI_DIR .. "img\\"
  local UNITS = { "player", "target", "focus", "focustarget", "group", "grouptarget", "grouppet",
                  "raid", "ttarget", "pet", "ptarget", "fallback", "tttarget" }

  -- one design: fonts, bar texture, border, backdrop, shadow, accent
  local function Design(d)
    local t = {
      ["global.font_default"] = FONT .. d.text,
      ["global.font_unit_name"] = FONT .. d.text,
      ["global.font_unit"] = FONT .. d.numbers,
      ["global.font_combat"] = FONT .. d.numbers,
      ["global.font_unit_style"] = d.outline or "OUTLINE",
      ["appearance.border.color"] = d.border,
      ["appearance.border.background"] = d.bg,
      ["appearance.border.shadow"] = d.shadow and "1" or "0",
      ["appearance.border.default"] = d.edge or "1",
      ["appearance.accent.mode"] = d.accent and "custom" or "class",
      ["appearance.castbar.texture"] = IMG .. d.bar,
      ["appearance.cd.font"] = FONT .. d.numbers,
      ["bars.font"] = FONT .. d.numbers,
      ["chat.global.border"] = d.border,
      ["chat.global.background"] = d.chatbg or d.bg,
      ["tooltip.font_tooltip"] = FONT .. d.text,
      ["tooltip.statusbar.texture"] = IMG .. d.bar,
      ["panel.xp.texture"] = IMG .. d.bar,
      ["nameplates.healthtexture"] = IMG .. d.bar,
    }
    if d.accent then t["appearance.accent.color"] = d.accent end
    for _, u in ipairs(UNITS) do
      t["unitframes." .. u .. ".bartexture"] = IMG .. d.bar
      t["unitframes." .. u .. ".pbartexture"] = IMG .. d.bar
    end
    return t
  end

  TH.BUILTIN = {
    { key = "octo", label = "Octo Dark", text = "Black 1 px borders, near-black panels, narrow text. The UpsiUI look.",
      theme = Design({ text = "PT-Sans-Narrow-Bold.ttf", numbers = "Expressway.ttf", bar = "bar_elvui",
        border = "0,0,0,1", bg = "0.06,0.06,0.06,0.9", chatbg = "0.06,0.06,0.06,0.75" }) },
    { key = "soft", label = "Soft Shadow", text = "Rounder text, grey edges and a soft shadow under every frame.",
      theme = Design({ text = "Roboto.ttf", numbers = "Roboto.ttf", bar = "bar_gradient", shadow = true,
        border = "0.25,0.25,0.28,1", bg = "0.1,0.1,0.12,0.85", accent = "0.45,0.65,0.95,1" }) },
    { key = "sharp", label = "Tuk Sharp", text = "Square text, flat bars, thick dark edges.",
      theme = Design({ text = "Share.ttf", numbers = "ShareBold.ttf", bar = "bar_tukui", edge = "2",
        border = "0.1,0.1,0.1,1", bg = "0.08,0.08,0.08,0.95" }) },
    { key = "parchment", label = "Parchment", text = "Warm brown panels, gold edges, hand-written text.",
      theme = Design({ text = "Homespun.ttf", numbers = "FiraSansCondensed-SemiBold.ttf", bar = "bar_striped",
        outline = "", border = "0.55,0.43,0.25,1", bg = "0.16,0.12,0.08,0.92", accent = "0.85,0.68,0.3,1" }) },
    { key = "neon", label = "Neon", text = "Black glass, bright cyan edges and tall numbers.",
      theme = Design({ text = "FiraSansCondensed-Regular.ttf", numbers = "SquadaOne.ttf", bar = "bar", shadow = true,
        border = "0,0.8,1,1", bg = "0,0,0,0.8", accent = "0,0.8,1,1" }) },
    { key = "pfui", label = "UpsiUI's own", text = "Every look setting of every module back to its default.",
      theme = nil },
  }

  -- ------------------------------------------------------------ theme strings

  -- "OctoTheme1^<name>^<packed>" (packed by pfUI's share window when there), or "OctoTheme0^<name>^<plain>"
  function TH.Encode(name, theme)
    local lines, keys = {}, {}
    for p in pairs(theme) do table.insert(keys, p) end
    table.sort(keys)
    for _, p in ipairs(keys) do table.insert(lines, p .. "=" .. theme[p]) end
    local text = UpsiUI_FixPaths(table.concat(lines, "~"), "pfUI")
    name = string.gsub(name or "Theme", "[%^~=|]", "")
    local S = pfUI.share
    if S and S.compress and S.enc then
      local good, packed = pcall(function() return S.enc(S.compress(text)) end)
      if good and packed then return "OctoTheme1^" .. name .. "^" .. packed end
    end
    return "OctoTheme0^" .. name .. "^" .. text
  end

  -- theme table and name, or nil and why
  function TH.Decode(str)
    if type(str) ~= "string" then return nil, "Paste a theme string." end
    -- (Discord code blocks and quotes round it; settings may have spaces inside)
    str = string.gsub(str, "[\r\n]", "")
    str = string.gsub(str, "^[`\"'%s]+", "")
    str = string.gsub(str, "[`\"'%s]+$", "")
    local _, _, ver, name, body = string.find(str, "OctoTheme(%d)%^([^%^]*)%^(.+)$")
    if not ver then return nil, "This is not a theme string." end
    if ver == "1" then
      local S = pfUI.share
      if not (S and S.dec and S.decompress) then return nil, "The share window is off: it unpacks theme strings." end
      local good, text = pcall(function() return S.decompress(S.dec(body)) end)
      if not good or type(text) ~= "string" then return nil, "The string is cut short. Copy all of it." end
      body = text
    end
    local theme, n = {}, 0
    for line in string.gfind(body, "[^~]+") do
      local _, _, p, v = string.find(line, "^([^=]+)=(.*)$")
      if p then theme[p] = UpsiUI_FixPaths(v) n = n + 1 end
    end
    if n == 0 then return nil, "This theme string is empty." end
    return theme, name
  end

  -- ------------------------------------------------------------ saved themes

  local function Saved()
    if type(pfUI_config.themes) ~= "table" then pfUI_config.themes = {} end
    if type(pfUI_config.themes.saved) ~= "table" then pfUI_config.themes.saved = {} end
    return pfUI_config.themes.saved
  end
  TH.Saved = Saved

  function TH.Save(name, theme)
    if not name or name == "" then return end
    Saved()[name] = TH.Encode(name, theme or TH.Capture())
  end

  function TH.Forget(name) Saved()[name] = nil end

  function TH.Names()
    local out = {}
    for n in pairs(Saved()) do table.insert(out, n) end
    table.sort(out)
    return out
  end

  -- the theme a built-in key or saved name stands for
  function TH.Get(key)
    for _, b in ipairs(TH.BUILTIN) do
      if b.key == key then return b.theme or TH.Defaults(), b.label end
    end
    local s = Saved()[key]
    if s then return TH.Decode(s) end
  end

  -- keeps the look you have now as "Before <label>"; one kept already is never written over
  function TH.Keep(label)
    local now = TH.Capture()
    local function Same(name)
      local t = TH.Get(name)
      if not t then return false end
      for p, v in pairs(now) do if t[p] ~= v then return false end end
      return true
    end
    for _, n in ipairs(TH.Names()) do if Same(n) then return n end end
    local base = "Before " .. string.gsub(label or "theme", "^Before ", "")
    local name, i = base, 2
    while Saved()[name] do name = base .. " " .. i i = i + 1 end
    TH.Save(name, now)
    return name
  end

  -- puts a theme on: the old look saved first, then a reload
  function TH.Use(theme, label, noreload)
    if not theme then return 0 end
    TH.Keep(label)
    local n = TH.Apply(theme)
    pfUI_config.themes.last = label or ""
    if not noreload then
      CreateQuestionDialog("Theme '" .. (label or "") .. "' is set (" .. n .. " settings). Reload the UI to see it?",
        function() ReloadUI() end)
    end
    return n
  end

  -- ------------------------------------------------------------ slash command

  _G.SLASH_PFTHEME1 = "/pftheme"
  _G.SlashCmdList["PFTHEME"] = function(msg)
    msg = msg or ""
    if msg == "" then
      if pfUI.octoui and pfUI.octoui.Options and pfUI.octoui.Options.Open then
        pfUI.octoui.Options:Open("themes")
      end
      return
    end
    local theme, label = TH.Get(msg)
    if not theme then theme, label = TH.Get(string.lower(msg)) end
    if theme then TH.Use(theme, label or msg)
    else DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r theme: no theme called '" .. msg .. "'.") end
  end

  -- ------------------------------------------------------------ options page

  local OU = pfUI.octoui
  local W = OU and OU.W
  local O = OU and OU.Options
  if not (W and O and O.AddPage) then return end

  O:AddPage("Themes", "themes", "Themes", function(p)
    W.Heading(p, "Themes", { about = "One click changes the look of ALL of UpsiUI: colours, borders, "
      .. "backgrounds, fonts, bar textures, skins and glows of every module. Sizes, places and what is on stay as they are." })

    W.Card(p, "Ready-made")
    W.Note(p, "Your look now is saved as |cffffd100Before ...|r under Your themes first, so you can always go back.", 10)
    -- (22 Dec 2026) three tiles a line: the name and what it looks like
    local line = {}
    for i, bb in ipairs(TH.BUILTIN) do
      local b = bb
      table.insert(line, { b.label, b.text, nil, function()
        CreateQuestionDialog("Use the theme '" .. b.label .. "'? The UI reloads.", function()
          TH.Use(b.theme or TH.Defaults(), b.label, true) ReloadUI()
        end)
      end, plain = true })
      if table.getn(line) == 3 or i == table.getn(TH.BUILTIN) then W.Tiles(p, line, 3) line = {} end
    end

    W.Card(p, "Your themes")
    TH.newName = TH.newName or ""
    local nameBox = W.Edit(p, "Name", "A name for the look you have now.", function() return TH.newName end,
      function(v) TH.newName = v or "" end)
    W.Buttons(p, { { "Save my look", function()
      -- (what stands in the box, also when Enter was not pressed)
      local n = nameBox:GetText()
      if not n or n == "" then
        local i = 1
        while Saved()["My theme " .. i] do i = i + 1 end
        n = "My theme " .. i
      end
      TH.Save(n)
      TH.newName = ""
      if O.Rebuild then O:Rebuild("themes") end
    end, 150, "Saves every look setting of every module as a theme." } })
    local names = TH.Names()
    if table.getn(names) == 0 then W.Note(p, "|cff999999None yet.|r", 10) end
    for _, nn in ipairs(names) do
      local n = nn
      W.Buttons(p, {
        { n, function()
          CreateQuestionDialog("Use your theme '" .. n .. "'? The UI reloads.", function()
            local t = TH.Get(n)
            if t then TH.Use(t, n, true) ReloadUI() end
          end)
        end, 170, "Puts this theme on.", role = "go" },
        { "Share", function()
          TH.shareText = Saved()[n]
          local LC = pfUI.api.libclient
          if LC and LC.Copy and LC.Copy(TH.shareText) then
            DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r theme '" .. n .. "' copied - paste it anywhere with Ctrl+V.")
          end
          if O.Rebuild then O:Rebuild("themes") end
        end, 80, "Its theme string, to copy and send." },
        { "Forget", function()
          CreateQuestionDialog("Forget your theme '" .. n .. "'?", function()
            TH.Forget(n)
            if O.Rebuild then O:Rebuild("themes") end
          end)
        end, 80, "Takes it off this list." },
      })
    end

    W.Card(p, "Share")
    local shareBox = W.Edit(p, "Theme string", "Paste a theme string someone sent you, or copy one of yours from here.",
      function() return TH.shareText or "" end, function(v) TH.shareText = v end)
    W.Buttons(p, { { "Use pasted theme", function()
      TH.shareText = shareBox:GetText()
      local pasted = TH.shareText
      local t, name = TH.Decode(pasted)
      if not t then DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r theme: " .. tostring(name)) return end
      CreateQuestionDialog("Use the theme '" .. (name or "") .. "'? It is saved under Your themes too. The UI reloads.", function()
        -- (never over one of your own with the same name; your look now is kept first)
        TH.Keep(name)
        local base = name ~= "" and name or "Pasted theme"
        local as, i = base, 2
        while Saved()[as] and Saved()[as] ~= pasted do as = base .. " " .. i i = i + 1 end
        Saved()[as] = pasted
        TH.Use(t, name, true) ReloadUI()
      end)
    end, 170, "Checks the string, saves it under Your themes and puts it on.", role = "go" } })
    W.Note(p, "|cff999999Or type /upsitheme <name> - a ready-made key (octo, soft, sharp, parchment, neon, pfui) or one of yours.|r", 10)
  end)
end)
