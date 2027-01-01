if UpsiUI_Skip then return end pfUI:RegisterModule("bigwigs-options", "vanilla:tbc", function ()
  -- pfUI Octo :: the BigWigs pages (5 Dec 2026, modules\bigwigs.lua). Every switch, slider and list here is drawn from
  -- BigWigs' own settings tree (BigWigs.cmdtable, the Ace2 options /bw uses) and reads / writes through BigWigs' own
  -- get / set, so a BigWigs update with new settings shows up here by itself. Three pages: BigWigs (quick buttons,
  -- pfUI's look, every plugin), Boss modules (one raid at a time), Extras.
  local OU = pfUI.octoui
  local W = OU and OU.W
  local O = OU and OU.Options
  local BW = pfUI.bigwigs
  if not W or not O or not O.AddPage or not BW then return end

  local function CT() return _G.BigWigs and _G.BigWigs.cmdtable end

  -- Ace2 options: get / set / hidden ... are a function or a method name on the handler, called with passValue first
  local function Call(fn, handler, pass, a1, has)
    if type(fn) == "string" then
      local m = handler and handler[fn]
      if type(m) ~= "function" then return nil end
      local ok, r
      if pass ~= nil then
        if has then ok, r = pcall(m, handler, pass, a1) else ok, r = pcall(m, handler, pass) end
      else
        if has then ok, r = pcall(m, handler, a1) else ok, r = pcall(m, handler) end
      end
      if ok then return r end
      return nil
    elseif type(fn) == "function" then
      local ok, r
      if pass ~= nil then
        if has then ok, r = pcall(fn, pass, a1) else ok, r = pcall(fn, pass) end
      else
        if has then ok, r = pcall(fn, a1) else ok, r = pcall(fn) end
      end
      if ok then return r end
      return nil
    end
    return fn
  end
  -- the same for a colour: get gives three or four numbers, set takes them (1 Jan 2027, user: "Big wigs also needs
  -- implementing": its colours and typed settings were the two kinds our pages left out)
  local function Colour(fn, handler, pass, r, g, b, a)
    local self = type(fn) == "string" and handler or nil
    if self then fn = self[fn] end
    if type(fn) ~= "function" then return end
    local arg = {}
    if self then table.insert(arg, self) end
    if pass ~= nil then table.insert(arg, pass) end
    if r then for _, v in ipairs({ r, g, b, a or 1 }) do table.insert(arg, v) end end
    local ok, x, y, z, w = pcall(fn, unpack(arg))
    if ok then return tonumber(x), tonumber(y), tonumber(z), tonumber(w) end
  end
  BW.Colour = Colour
  local function Flag(node, field, handler)
    local v = node[field]
    if v == nil then return false end
    if type(v) == "boolean" then return v end
    return Call(v, handler, node.passValue) and true or false
  end

  local function Sorted(args)
    local list = {}
    for k, v in pairs(args or {}) do
      if type(v) == "table" then table.insert(list, { key = k, node = v }) end
    end
    table.sort(list, function(a, b)
      local oa, ob = a.node.order or 100, b.node.order or 100
      if oa ~= ob then return oa < ob end
      return tostring(a.node.name or a.key) < tostring(b.node.name or b.key)
    end)
    return list
  end

  local function Plain(t)
    t = tostring(t or "")
    t = string.gsub(t, "|c%x%x%x%x%x%x%x%x", "")
    t = string.gsub(t, "|r", "")
    return t
  end


  -- one level of the tree onto page p; groups at the top become cards, deeper ones a gold line
  local function Render(p, node, handler, depth)
    handler = node.handler or handler
    local buttons = {}
    local function Flush()
      -- (5 Dec 2026, in game: Resist check's six buttons ran out of the card) four to a row
      local row = {}
      for i = 1, table.getn(buttons) do
        table.insert(row, buttons[i])
        if table.getn(row) == 4 or i == table.getn(buttons) then W.Buttons(p, row) row = {} end
      end
      buttons = {}
    end
    for _, e in ipairs(Sorted(node.args)) do
      local n = e.node
      local h = n.handler or handler
      local pass = n.passValue
      -- (a bar's third and fourth colour hide themselves while it uses fewer: they stay, the slider beside them says how many)
      if (n.type == "color" and type(n.hidden) ~= "boolean") or not (Flag(n, "hidden", h) or Flag(n, "guiHidden", h)) then
        local name = Plain(n.name or e.key)
        local desc = n.desc and Plain(n.desc) or nil
        local t = n.type
        if t == "execute" then
          local fn = n.func
          table.insert(buttons, { name, function()
            Call(fn, h, pass)
            -- (loading a raid's modules adds to the tree: draw the page again)
            if p.bwKey then O:Rebuild(p.bwKey) end
          end, nil, desc })
        else
          Flush()
          if t == "group" and n.args then
            if depth == 0 then
              W.Card(p, name, { tip = desc, folded = p.bwFold })
            else
              W.Note(p, "|cffffd100" .. name .. "|r")
            end
            Render(p, n, h, depth + 1)
          elseif t == "toggle" then
            W.Check(p, name, desc,
              function() return Call(n.get, h, pass) and true or false end,
              function(v) Call(n.set, h, pass, v, true) end)
          elseif t == "range" then
            local min, max = n.min or 0, n.max or 1
            local step = n.step or ((max - min) / 100)
            local fmt
            if n.isPercent then fmt = function(v) return math.floor(v * 100 + .5) .. "%" end end
            W.Slider(p, name, desc, min, max, step,
              function() return tonumber(Call(n.get, h, pass)) or min end,
              function(v) Call(n.set, h, pass, v, true) end, fmt)
          elseif t == "text" and type(n.validate) == "table" then
            local opts = {}
            local list = n.validate
            if table.getn(list) > 0 then
              for i = 1, table.getn(list) do table.insert(opts, { key = list[i], label = Plain(list[i]) }) end
            else
              for k, v in pairs(list) do table.insert(opts, { key = k, label = Plain(v) }) end
              table.sort(opts, function(a, b) return a.label < b.label end)
            end
            W.Dropdown(p, name, desc, opts,
              function() return Call(n.get, h, pass) end,
              function(v) Call(n.set, h, pass, v, true) end)
          elseif t == "text" and n.set then
            -- typed: a setting with a value shows it, a command (get = false) starts empty again after Enter
            local usage = type(n.usage) == "string" and n.usage ~= "" and Plain(n.usage) or nil
            W.Edit(p, name, (desc or name) .. (usage and ("\n|cffffd100" .. usage .. "|r") or ""),
              function()
                local v = n.get and Call(n.get, h, pass)
                return v and tostring(v) or ""
              end,
              function(v) if n.get or v ~= "" then Call(n.set, h, pass, v, true) end end)
          elseif t == "header" and n.name and name ~= "" and name ~= " " then
            W.Note(p, "|cffffd100" .. name .. "|r")
          elseif t == "color" then
            W.Color(p, name, desc, function()
              local r, g, b, a = Colour(n.get, h, pass)
              return r or 1, g or 1, b or 1, n.hasAlpha and a or 1
            end, function(r, g, b, a) Colour(n.set, h, pass, r, g, b, n.hasAlpha and a or 1) end)
          end
        end
      end
    end
    Flush()
  end


  -- ---------------------------------------------------------------- what is there
  -- (5 Dec 2026, user: "this should be clear to people what to do if they have the old version ... tell them about the
  -- new raid visuals and make them install it") three lights at the top of the page: BigWigs, its boss packs, the
  -- ground visuals (DucielPerf)
  local LINK_BW = "https://octowow.st/git/Hapto/Bigwigs"
  local LINK_INST = "https://github.com/bdot89/OctoInstaller/releases/latest"
  local LINK_DP = "https://git.duciel.dev/duciel/DucielPerf"

  local function State()
    local s = {}
    local bw = _G.BigWigs
    s.bw = BW.Here()
    -- (Hapto's BigWigs draws areas; an older BigWigs has no Areas plugin)
    s.new = s.bw and (_G.BigWigsAreas ~= nil or type(bw.modulePrototype) == "table" and type(bw.modulePrototype.CanDrawAreas) == "function")
    -- (5 Dec 2026, user: "if it has the version it tells you its upto date if it isnt it tells you to update") the
    -- installed version against the newest pfUI knows of (BW.NEWEST, raised with each pfUI release)
    s.ver = GetAddOnMetadata and GetAddOnMetadata("BigWigs", "Version") or nil
    s.behind = s.bw and s.new and s.ver and BW.Older(s.ver, BW.NEWEST) or false
    s.packs = 0
    if GetNumAddOns and GetAddOnInfo then
      for i = 1, GetNumAddOns() do
        local name = GetAddOnInfo(i)
        if name and string.sub(name, 1, 8) == "BigWigs_" then s.packs = s.packs + 1 end
      end
    end
    s.dll = (_G.DP_SpawnGroundShape ~= nil)
    s.draw = s.dll and _G.BigWigsAreas and _G.BigWigsAreas.CanDraw and _G.BigWigsAreas:CanDraw() and true or false
    return s
  end
  BW.State = State

  -- a link to copy: a box with the address, all of it picked when clicked (Ctrl+C)
  local function LinkRow(p, label, url)
    local row = W.Row(p, 24, 0, 6)
    local fs = W.Font(row:CreateFontString(nil, "OVERLAY"), 12, 1, .82, .2)
    fs:SetPoint("LEFT", row, "LEFT", 4, 0)
    fs:SetWidth(150)
    fs:SetJustifyH("LEFT")
    fs:SetText(label)
    local eb = W.EditBox(row, 420)
    eb:SetPoint("LEFT", row, "LEFT", 160, 0)
    eb:SetText(url)
    eb:SetScript("OnEditFocusGained", function() this:HighlightText() end)
    eb:SetScript("OnTextChanged", function() if this:GetText() ~= url then this:SetText(url) this:HighlightText() end end)
    eb:SetScript("OnEscapePressed", function() this:ClearFocus() end)
    return row
  end

  -- the three lights
  local function Lights(p, s)
    local box = W.Box(p, 74)
    local items = {
      { on = s.bw and s.new and not s.behind, warn = s.bw and (not s.new or s.behind), title = "BigWigs",
        text = (not s.bw) and "not installed"
          or ((not s.new) and "an OLD BigWigs - update it"
          or (s.behind and ("version " .. s.ver .. " - update to " .. BW.NEWEST)
          or ("up to date" .. (s.ver and (" (" .. s.ver .. ")") or "")))) },
      { on = s.packs > 0, title = "Boss packs",
        text = s.packs > 0 and (s.packs .. " raids ready") or "none - run BigWigs\\tools\\link-lod-addons.bat" },
      { on = s.draw, warn = s.dll and not s.draw, title = "Raid visuals",
        text = s.draw and "danger areas drawn on the ground" or (s.dll and "DucielPerf there, drawing off" or "DucielPerf missing - see below") },
    }
    local w = math.floor(((box:GetWidth() or 600) - 16) / 3)
    for i = 1, 3 do
      local it = items[i]
      local f = CreateFrame("Frame", nil, box)
      f:SetWidth(w - 8)
      f:SetHeight(58)
      f:SetPoint("TOPLEFT", box, "TOPLEFT", 8 + (i - 1) * w, -8)
      local r, g, b = .35, .85, .45
      if not it.on then
        if it.warn then r, g, b = 1, .75, .2 else r, g, b = .95, .3, .3 end
      end
      local bar = f:CreateTexture(nil, "ARTWORK")
      bar:SetTexture(r, g, b, 1)
      bar:SetWidth(3)
      bar:SetPoint("TOPLEFT", f, "TOPLEFT", 0, 0)
      bar:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 0, 0)
      local wash = f:CreateTexture(nil, "BACKGROUND")
      wash:SetTexture(r, g, b, .08)
      wash:SetAllPoints(f)
      local t = W.Font(f:CreateFontString(nil, "OVERLAY"), 14, 1, 1, 1)
      t:SetPoint("TOPLEFT", f, "TOPLEFT", 12, -10)
      t:SetText((it.on and "|cff59d973OK|r  " or (it.warn and "|cffffbf33!|r  " or "|cfff24d4dX|r  ")) .. it.title)
      local d = W.Font(f:CreateFontString(nil, "OVERLAY"), 11, .75, .77, .8)
      d:SetPoint("TOPLEFT", t, "BOTTOMLEFT", 0, -6)
      d:SetWidth(w - 24)
      d:SetJustifyH("LEFT")
      d:SetText(it.text)
    end
  end

  -- the pitch: how good the raid visuals are, and how to get them
  local function Pitch(p, s)
    local title = (not s.bw) and "Get BigWigs + the new raid visuals"
      or ((not s.new) and "Update to Hapto's BigWigs + the new raid visuals"
      or (s.behind and "Update BigWigs" or "Turn on the new raid visuals"))
    W.Card(p, title, { icon = "Interface\\Icons\\Spell_Fire_SelfDestruct", tip = "What you get and how to put it in: two minutes." })
    W.Note(p, "|cffffd100See every mechanic before it hits you.|r Hapto's BigWigs with the DucielPerf DLL draws boss "
      .. "danger areas right on the ground: fire patches, cleave cones, bomb circles around the marked player, the "
      .. "spot a Flamestrike will land - with their exact size, coloured and fading as they run out. No more guessing how "
      .. "far to run.", 0, true)
    if s.behind then
      W.Note(p, "|cffff9933Your BigWigs is " .. s.ver .. "; the newest is " .. BW.NEWEST .. ".|r Update it: OctoLauncher "
        .. "updates it if you added it there, or run our Octo Installer (Addons tab, BigWigs ticked).", 0, true)
    end
    if s.bw and not s.new then
      W.Note(p, "|cffff9933You have an older BigWigs.|r It has no raid visuals and misses the newest boss modules. "
        .. "Replace it with Hapto's (delete the old Interface\\AddOns\\BigWigs folder first).", 0, true)
    end
    W.Note(p, "|cff66ccffHow to install:|r", 0, true)
    if not (s.bw and s.new) then
      W.Note(p, "1.  BigWigs: OctoLauncher > Addons > Add custom git addon > paste the BigWigs link below. "
        .. "Or let our installer do it (step 2: tick BigWigs on its Addons tab).")
    end
    if not s.dll then
      W.Note(p, (s.bw and s.new and "1" or "2") .. ".  Close the game, then double-click |cffffd100Install UpsiUI DLLs.bat|r "
        .. "in your Interface\\AddOns\\UpsiUI (or pfUI) folder. It puts in DucielPerf (and the other DLLs UpsiUI uses), each checked "
        .. "against its tested copy. No pfUI folder handy? Get our |cffffd100Octo Installer|r (link below) - tick "
        .. "DucielPerf on its DLLs tab.")
    end
    if s.packs == 0 then
      W.Note(p, "3.  Once, after installing BigWigs: double-click Interface\\AddOns\\BigWigs\\tools\\link-lod-addons.bat "
        .. "so the game finds its raid packs.")
    end
    W.Note(p, "Then start the game through OctoLauncher (or Play OctoWoW) - a /reload is not enough for new DLLs.")
    LinkRow(p, "BigWigs", LINK_BW)
    LinkRow(p, "Octo Installer", LINK_INST)
    LinkRow(p, "DucielPerf", LINK_DP)
    W.Note(p, "Click a box and press Ctrl+C to copy the link.")
  end

  -- ---------------------------------------------------------------- the raid tools showcase
  -- (5 Dec 2026, user: "resistant checks etc are important could be setup alot better than this to showcase everything
  -- it offers not hidden in menus") the tools as tiles: picture, what it does, its own switch; their settings follow as
  -- open cards in the same order
  -- (the tools, their real switches and their Tests live in modules\bigwigs.lua: the demo uses them too)
  local TOOLS = BW.TOOLS or {}
  local function Mod(g) return _G[g] end
  local function Tiles(p)
    local have = {}
    for _, t in ipairs(TOOLS) do if Mod(t.g) then table.insert(have, t) end end
    if table.getn(have) == 0 then return end
    local cols = 3
    local rows = math.ceil(table.getn(have) / cols)
    local box = W.Box(p, rows * 80 + 10)
    local w = math.floor(((box:GetWidth() or 600) - 10) / cols)
    for i = 1, table.getn(have) do
      local t = have[i]
      local col, row = math.mod(i - 1, cols), math.floor((i - 1) / cols)
      local f = CreateFrame("Button", nil, box)
      f:SetWidth(w - 8)
      f:SetHeight(72)
      f:SetPoint("TOPLEFT", box, "TOPLEFT", 5 + col * w, -5 - row * 80)
      local wash = f:CreateTexture(nil, "BACKGROUND")
      wash:SetAllPoints(f)
      local ic = f:CreateTexture(nil, "ARTWORK")
      ic:SetTexture("Interface\\Icons\\" .. t.icon)
      ic:SetTexCoord(.08, .92, .08, .92)
      ic:SetWidth(34)
      ic:SetHeight(34)
      ic:SetPoint("TOPLEFT", f, "TOPLEFT", 8, -10)
      local tt = W.Font(f:CreateFontString(nil, "OVERLAY"), 13, 1, 1, 1)
      tt:SetPoint("TOPLEFT", ic, "TOPRIGHT", 9, 1)
      tt:SetText(t.title)
      local dd = W.Font(f:CreateFontString(nil, "OVERLAY"), 10, .7, .72, .76)
      dd:SetPoint("TOPLEFT", tt, "BOTTOMLEFT", 0, -3)
      dd:SetWidth(w - 8 - 34 - 24 - 30)
      dd:SetJustifyH("LEFT")
      dd:SetText(t.text)
      -- what is missing (a DLL, a group), in orange at the bottom
      local nd = W.Font(f:CreateFontString(nil, "OVERLAY"), 10, 1, .6, .2)
      -- (5 Dec 2026, user: "overlap again") it takes the description's place: a 3-line description ran into it
      nd:SetPoint("TOPLEFT", tt, "BOTTOMLEFT", 0, -3)
      nd:SetWidth(w - 8 - 34 - 24 - 30)
      nd:SetJustifyH("LEFT")
      -- every tool has a Test: it shows the tool's window, bar or circle
      local tb = W.Button(f, "Test", 46, 18)
      tb:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -6, 5)
      tb:SetScript("OnClick", function()
        local ok, err = pcall(t.test)
        if not ok then BW.Say("Test failed: " .. tostring(err)) end
      end)
      W.Tip(tb, t.title .. ": Test", "Shows it now, for you only: its window, bar, circle or list. The chat says what you see and what it needs.")
      -- the switch: the tool's own BigWigs setting (only tools that have one)
      local tg
      if t.get then
        tg = W.Toggle(f)
        tg:SetPoint("TOPRIGHT", f, "TOPRIGHT", -6, -6)
      end
      local function Paint()
        local on = true
        if t.get then
          local ok, r = pcall(t.get)
          on = ok and r and true or false
          tg.Set(on)
        end
        local need = t.need and t.need()
        nd:SetText(need or "")
        if need then dd:Hide() else dd:Show() end
        if on and not need then wash:SetTexture(.35, .85, .45, .07) ic:SetDesaturated(nil) ic:SetAlpha(1)
        elseif on then wash:SetTexture(1, .75, .2, .06) ic:SetDesaturated(nil) ic:SetAlpha(.85)
        else wash:SetTexture(1, 1, 1, .025) ic:SetDesaturated(1) ic:SetAlpha(.6) end
      end
      local function Flip()
        if t.get then
          local ok, r = pcall(t.get)
          pcall(t.set, not (ok and r))
          Paint()
        else
          pcall(t.test)
        end
      end
      f:SetScript("OnClick", Flip)
      if tg and tg.SetScript then tg:SetScript("OnClick", Flip) end
      W.Tip(f, t.title, t.text .. (t.get and "\n\nClick to turn it on or off (BigWigs' own setting, kept between sessions). Test shows it now."
        or "\n\nIt has no on/off of its own: it works whenever it's used. Click (or Test) to try it now.")
        .. " Its settings are on the card further down.")
      Paint()
      if p.items then table.insert(p.items, { Refresh = Paint }) end
    end
  end

  -- one plugin's card: its own description first, then its settings
  local function PlugCard(p, node, folded, icon)
    local h = node.handler or _G.BigWigs
    W.Card(p, Plain(node.name or "?"), { tip = node.desc and Plain(node.desc), folded = folded, icon = icon and ("Interface\\Icons\\" .. icon) })
    if node.desc and Plain(node.desc) ~= Plain(node.name) then W.Note(p, Plain(node.desc)) end
    Render(p, node, h, 1)
  end

  -- the three top branches of BigWigs' tree: bosses (order 1), plugins (2), extras (3)
  local function Branch(order)
    local ct = CT()
    if not ct then return nil end
    for _, e in ipairs(Sorted(ct.args)) do
      if e.node.type == "group" and e.node.order == order then return e.node end
    end
  end
  local function Missing(p)
    local s = State()
    Lights(p, s)
    Pitch(p, s)
  end

  local function BuildMain(p)
    p.bwKey = "bigwigs"
    W.Heading(p, "BigWigs", { about = "BigWigs is a separate add-on by Hapto and others and keeps updating itself; this page "
      .. "shows it in UpsiUI's look. Everything here is BigWigs' own setting: changing it here is the same as in its /bw "
      .. "menu, and new BigWigs settings appear here by themselves." })
    local s = State()
    Lights(p, s)
    if not (s.bw and s.new and not s.behind and s.draw and s.packs > 0) then Pitch(p, s) end
    if not s.bw then return end
    local ct = CT()

    W.Card(p, "Quick", { icon = "Interface\\Icons\\INV_Misc_PocketWatch_01", tip = "Try the bars and move them." })
    W.Buttons(p, {
      { "Test bars", function() Call(ct.args.test and ct.args.test.func, _G.BigWigs) end, nil,
        "Starts (or stops) BigWigs' test fight: sample timer bars, messages and the warning sign, so you can see your settings." },
      { "Edit layout", function() Call(ct.args.editlayout and ct.args.editlayout.func, _G.BigWigs) end, nil,
        "BigWigs' layout mode: drag the bars, messages and warning sign where you want them and size them." },
      { "Show anchors", function() BW.Event("BigWigs_ShowAnchors") end, nil,
        "Shows the boxes the bars and messages hang from, so you can drag them." },
      { "Hide anchors", function() BW.Event("BigWigs_HideAnchors") end, nil, "Hides those boxes again." },
    })

    -- (5 Dec 2026, user: "add more profiles and hover over explains what they do")
    W.Card(p, "Profiles", { icon = "Interface\\Icons\\INV_Misc_Book_09", tip = "One click sets BigWigs up for your role. Hover a button to see what it changes. You can fine-tune anything after on the cards below." })
    local list = {}
    for _, pr in ipairs(BW.PROFILES) do
      local k = pr.key
      table.insert(list, { pr.label, function() BW.Apply(k) O:Refresh() end, 110, pr.tip,
        on = function() return C.bigwigs.profile == k end })
    end
    W.Buttons(p, { list[1], list[2], list[3] })
    W.Buttons(p, { list[4], list[5], list[6] })
    W.Note(p, "The one you picked last is lit. Only Default and Healer move your bars; the rest keep them where they are.")

    W.Card(p, "Raid tools", { icon = "Interface\\Icons\\INV_Misc_Head_Dragon_01", tip = "Everything BigWigs does besides boss timers. Click a tile to switch it on or off." })
    Tiles(p)

    -- the tools' own settings, open, in the tiles' order; then the rest folded
    local plug = Branch(2)
    local ex = Branch(3)
    local done = {}
    for _, t in ipairs(TOOLS) do
      local m = Mod(t.g)
      local node = m and m.consoleOptions
      if node and node.args then
        for _, br in ipairs({ plug, ex }) do
          if br then for _, e in pairs(br.args or {}) do if e == node then done[node] = true end end end
        end
        if done[node] then PlugCard(p, node, false, t.icon) end
      end
    end

    W.Card(p, "UpsiUI look", { icon = "Interface\\Icons\\INV_Misc_Gem_Pearl_04", tip = "BigWigs' bars dressed like the rest of UpsiUI." })
    O.PfChk(p, "UpsiUI bars", "Timer bars get UpsiUI's bar texture, thin border and font. Off: BigWigs' own look (the bars that are up keep theirs until they end).",
      function() return C.bigwigs end, "skin", function() BW.SkinBars() end)
    W.Note(p, "BigWigs' texture list also has \"UpsiUI\" (Bars below).")

    if plug then
      for _, e in ipairs(Sorted(plug.args)) do
        if e.node.type == "group" and not done[e.node] and not (Flag(e.node, "hidden", _G.BigWigs)) then PlugCard(p, e.node, true) end
      end
    end
  end

  local zone
  local function BuildBosses(p)
    p.bwKey = "bigwigsboss"
    W.Heading(p, "Boss modules", { about = "Each raid's bosses and what BigWigs warns you about for them. Pick a raid; "
      .. "a raid whose modules are not loaded yet has a button to load them." })
    if not BW.Here() then Missing(p) return end
    local boss = Branch(1)
    if not boss then return end
    local zones = {}
    local here = GetRealZoneText and GetRealZoneText() or ""
    for _, e in ipairs(Sorted(boss.args)) do
      if e.node.type == "group" then
        table.insert(zones, { key = e.key, label = Plain(e.node.name or e.key) })
        if not zone and Plain(e.node.name) == here then zone = e.key end
      end
    end
    table.sort(zones, function(a, b) return a.label < b.label end)
    if table.getn(zones) == 0 then W.Note(p, "No boss modules yet.") return end
    if not (zone and boss.args[zone]) then zone = zones[1].key end
    W.Card(p, "Raid", { icon = "Interface\\Icons\\INV_Misc_Head_Dragon_01" })
    W.Dropdown(p, "Raid", "The raid or dungeon whose boss modules show below.", zones,
      function() return zone end, function(v) zone = v O:Rebuild("bigwigsboss") end)
    local z = boss.args[zone]
    p.bwFold = true
    -- (a raid not loaded yet: its load button first)
    Render(p, z, boss.handler or _G.BigWigs, 0)
  end

  local function BuildExtras(p)
    p.bwKey = "bigwigsextra"
    W.Heading(p, "Extras", { about = "BigWigs' extra tools (range, proximity, respawn timers and more), from its own settings." })
    if not BW.Here() then Missing(p) return end
    local ex = Branch(3)
    if ex then p.bwFold = true Render(p, ex, _G.BigWigs, 0) end
  end

  O:AddPage("BigWigs", "bigwigs", "BigWigs", BuildMain)
  O:AddPage("BigWigs", "bigwigsboss", "Boss modules", BuildBosses)
  O:AddPage("BigWigs", "bigwigsextra", "Extras", BuildExtras)
end)
