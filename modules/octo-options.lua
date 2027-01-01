if UpsiUI_Skip then return end pfUI:RegisterModule("octo-options", "vanilla:tbc", function ()
  -- pfUI Octo :: the options window in OctoBG's look.
  -- User, 20 Oct 2026 (screenshots of ElvUI and of OctoBG's options): "copy
  -- Octo BGS style of UI and update PFUI into being my own addon". pfUI's own
  -- window (pfUI.gui, so everything that opens, closes or reloads it keeps
  -- working) gets OctoBG's shell: the title row, a quick bar (Move frames,
  -- Keybinds, Install, Profiles, Background, Find a setting), a folding topic
  -- list on the left and the page on the right.
  --
  -- Two kinds of page live in it:
  --   * Octo pages - built with octo-widgets.lua (folding cards, switches,
  --     sliders), registered with O:AddPage(group, key, label, build).
  --     Combat text's pages (sct-options.lua) are these.
  --   * pfUI's own pages - every category and page made by CreateGUIEntry.
  --     Their areas are moved into the page panel and shown from here; the
  --     old tree buttons are kept (hidden) because gui.lua still drives them.
  -- The Find box searches both (pfUI's labels via pfUI.gui.searchDB).

  local B = pfUI.octoui
  local W = B and B.W
  local g = pfUI.gui
  if not W or not g or not g.frames then return end
  local K = W.C

  local O = B.Options or { pages = {}, groups = {}, BUILD = {} }
  B.Options = O
  O.pages, O.BUILD = O.pages or {}, O.BUILD or {}
  O.octo = O.octo or {}   -- { { name, { { key, label }, ... } }, ... } in order
  -- pfUI categories an Octo section replaces (name -> true): hidden from the
  -- topic list and from Find (plates-options.lua replaces "Nameplates")
  O.replaced = O.replaced or {}
  -- the topic list, most used first: { section title, { sources... } };
  -- a source is an Octo section or a pfUI category, by name
  -- (8 Nov 2026, user: "re order these by importance Gear for example should be at the top of combat and
  -- items"): most used first within each sidebar heading
  -- (12 Dec 2026, options overhaul step 1, docs\options-overhaul-plan.md) the sections sorted under seven headings
  -- (O.NAVGROUPS), in the order they show. The history of each entry is in git (before 1.4.54).
  O.NAV = {
    { "Home", { "Home" } },
    -- Look
    { "Settings", { "Settings" } },
    -- (22 Dec 2026, user: "make a fresh area in the left menu for this ... alot of our ui and art is buried") whole
    -- screens, themes, window skins and every picture in one place, with a big button of its own (BuildSideTop)
    { "Layouts & Art", { "UI layouts", "Themes", "Art", "WeirdUtils" } },
    { "Blizzard UI", { "Blizzard UI" } },
    -- Frames and bars
    { "Unit Frames", { "Unit Frames", "Castbar" } },
    { "Nameplates", { "Nameplates" } },
    { "CoolDownManager", { "CoolDownManager" } },
    { "Action Bars", { "Action Bars", "Actionbar" } },
    { "Swing Timer", { "Swing Timer", "GCD Bar" } },
    -- Chat and map
    { "Chat & Panels", { "Chat", "Panel", "XP Bar" } },
    { "Minimap & Buffs", { "Minimap", "Buffs" } },
    { "Tooltip", { "Tooltip" } },
    -- Combat
    { "OctoRinse", { "OctoRinse" } },
    { "OctoDoTs", { "OctoDoTs" } },
    { "OctoTotems", { "OctoTotems" } },
    { "Meters", { "Meters" } },
    { "BigWigs", { "BigWigs" } },
    { "Combat Text", { "Combat Text" } },
    { "OctoConsumes", { "OctoConsumes" } },
    -- Bags and loot
    { "Auctions", { "Auctions", "Mail" } },
    { "ItemRack", { "ItemRack" } },
    { "OctoLazy", { "OctoLazy" } },
    { "Bags & Loot", { "Bags", "Bags & Bank", "Loot", "Auto Loot", "Loot Filter" } },
    -- Helpers
    { "Quality of Life", { "Quality of Life", "Cursor", "Gathering", "Flight Timer", "Frame Fade", "Rare Tracker", "Honor", "DLLs" } },
    { "UpsiQuest", { "UpsiQuest" } },
    { "SCRM", { "SCRM" } },
    -- More
    { "Demo Mode", { "Demo Mode" } },
    { "OctoRanks", { "OctoRanks" } },
    { "OctoLoot", { "OctoLoot" } },
    { "Add-ons", { "Addon Skins", "Thirdparty", "Components" } },
    { "About", { "About" } },
  }

  -- (wider and taller since 22 Oct 2026; it shrinks itself to fit the screen)
  -- (10 Dec 2026) the Christmas skin: the window fills the opening of its picture (xmas-skin.lua); the header and footer
  -- bars are on the picture, outside the window
  local X = pfUI.xmas
  local WIDTH, HEIGHT, NAV_W, NAV_ROW = X.WIDTH, X.HEIGHT, 204, 20
-- (12 Dec 2026) a skin with a pillar between the sidebar and the pages (KeenhoofArtERROR) moves the pages right by this
local function PadL() return X.Def and X.Def().pillar and 40 or 0 end
X.NAV_W = NAV_W
  -- (8 Nov 2026, the EllesmereUI-like shell) where the section list starts in
  -- the sidebar (under the name and the big entries), where the page tabs
  -- sit, and the footer's height
  -- (16 Nov 2026: a fifth big entry - Quality of Life - under Install; the entries 22 px apart, was 26)
  -- (24 Nov 2026: a sixth - OctoRanks - above Move Frames; the entries 20 px apart)
  -- (26 Nov 2026: a seventh - OctoLoot - under OctoRanks; the entries 18 px apart, so the list starts where it did)
  -- (27 Nov 2026: an eighth - Realm Leaderboards - above OctoRanks; the entries 16 px apart, the list starts 2 px lower)
  -- (22 Dec 2026) Install went to the sidebar's foot, beside the version: the list starts right under OctoLoot
  local TAB_TOP, SIDE_TOP = 78, 12
  local NAV_X, NAV_IN = 7, 14 -- the one left edge of everything in the sidebar, and what both sides take off its width
  local BIG = 40 -- the OctoLoot button over the sidebar's list
  local NAV_TOP = SIDE_TOP + 2 * BIG + 4 + 8
  local EDGE_R = 44 -- from the window's right edge to the cards' (the scroll bar stands in it)
  -- the sidebar's small headings: { heading, { section titles from O.NAV } };
  -- sections not named here go under the last heading
  -- (in O.NAV's order: a heading shows above the first section it holds)
  O.NAVGROUPS = {
    { "Look", { "Settings", "Blizzard UI" } },
    { "Frames & bars", { "Unit Frames", "Nameplates", "CoolDownManager", "Action Bars", "Swing Timer" } },
    { "Chat & map", { "Chat & Panels", "Minimap & Buffs", "Tooltip" } },
    { "Combat", { "OctoRinse", "OctoDoTs", "OctoTotems", "Meters", "BigWigs", "Combat Text", "OctoConsumes" } },
    { "Bags & loot", { "Auctions", "ItemRack", "OctoLazy", "Bags & Loot" } },
    { "Helpers", { "Quality of Life", "UpsiQuest", "SCRM" } },
    { "More", { "Demo Mode", "Add-ons", "About" } },
  }
  -- (16 Nov 2026, user: "Put quality of life in the Top under install with its own logo") sections opened
  -- from a big entry at the sidebar's top (BuildSideTop) in place of a row in the list
  -- (24 Nov 2026, user: OctoRank "a big feature ... put above move frames under pfUI in its own section saying OctoRanks")
  -- (26 Nov 2026, user: Atlas-CFM as our own, "We call this OctoLoot") a seventh entry, under OctoRanks
  -- (10 Dec 2026, user: "The side bar had some of these buttons if they are now above or below remove them space the
  -- others out") Quality of Life, OctoRanks and Home are on the header bar, Add-ons on the footer
  O.TOPENTRY = { ["Home"] = true, ["Quality of Life"] = true, ["OctoRanks"] = true, ["OctoLoot"] = true, ["Add-ons"] = true, ["Layouts & Art"] = true }
  function O.NavColor(name, off)
    if name == "Settings" then return K.title[1], K.title[2], K.title[3] end -- (5 Dec 2026, user: "Move settings to the top of its list and make it gold")
    -- (21 Dec 2026, user: "simple and clean ... less cluttered") one tone for every section that is on, grey for one
    -- that is switched off; white / grey and a gold square used to mark "featured", which nobody could read
    if off then return .5, .52, .56 end
    return .9, .91, .93
  end
  -- the power dot beside a section: its parts pfUI Octo's (green) or the
  -- game's (red), from octo-blizzard's BZ.GROUPS; Gear = its module
  O.POWERMOD = { ["ItemRack"] = { "gear", "ItemRack" }, ["OctoConsumes"] = { "consumes", "OctoConsumes" }, ["CoolDownManager"] = { "cdm", "CoolDownManager" }, ["OctoDoTs"] = { "dots", "OctoDoTs" }, ["OctoRinse"] = { "rinse", "OctoRinse" }, ["OctoTotems"] = { "octototems", "OctoTotems" }, ["Auctions"] = { "auction", "The auction house" }, ["OctoLazy"] = { "octolazy", "OctoLazy" }, ["SCRM"] = { "scrm", "SCRM (SuperCleveRoidMacros)" },
    -- (20 Nov 2026, user: "add on off switches here like the rest anything that can be turned off should be able to
    -- be done here") every section with a module of its own; pfQuest is built in and loads before any setting can
    -- stop it (its switch is O.POWERCUSTOM below), and Blizzard UI, UI layouts, Settings, Add-ons and About are not things to switch off
    ["Swing Timer"] = { "swing", "Swing Timer" }, ["Demo Mode"] = { "demo", "Demo mode" } }
  -- (5 Dec 2026, user: "add on off toggles to SCRM and pfquest. big wigs also") switches that are not a pfUI module:
  -- { get, set, tip }. pfQuest = the Questing page's own off switch; BigWigs = its own add-on, on / off in the
  -- add-on list. Both take a reload, offered when the window closes.
  local function Reload(what, v)
    pfUI.gui.settingChanged = true
    DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r: " .. what .. (v and " on" or " off") .. " after a reload - close the options to reload.")
  end
  function O.BigWigsInstalled()
    if type(GetAddOnInfo) ~= "function" then return false end
    local name = GetAddOnInfo("BigWigs")
    return name ~= nil
  end
  function O.BigWigsEnabled()
    if type(GetAddOnInfo) ~= "function" then return false end
    local name, _, _, enabled = GetAddOnInfo("BigWigs")
    return name ~= nil and enabled and enabled ~= 0 and true or false
  end
  O.POWERCUSTOM = {
    ["UpsiQuest"] = { function() return not (C.questing and C.questing.pfquest == "0") end, function(v)
      C.questing = C.questing or {}
      C.questing.pfquest = v and "1" or "0"
      Reload("UpsiQuest", v)
    end },
    ["BigWigs"] = { function() return O.BigWigsEnabled() end, function(v)
      if not O.BigWigsInstalled() then return end
      if v then EnableAddOn("BigWigs") else DisableAddOn("BigWigs") end
      Reload("BigWigs", v)
    end },
  }
  -- (5 Dec 2026, user: "If big wigs isn't installed it says in red next to it or if wrong version. short says need new
  -- version and new raid vis") a short red word beside BigWigs in the sidebar; nil when all is well
  function O.BigWigsTag()
    if not O.BigWigsInstalled() then return "not installed" end
    if not O.BigWigsEnabled() then return nil end
    local BW = pfUI.bigwigs
    local s = BW and BW.State and BW.State()
    if not s or not s.bw then return nil end
    if not s.new or s.behind then return "new version" end
    if not s.dll then return "new raid vis" end
    return nil
  end
  -- the same word for other add-ons with a section here (1 Jan 2027, octobg-info.lua): section = function; its tooltip line
  O.TAGS = { ["BigWigs"] = O.BigWigsTag }
  O.TAGTIPS = {}
  -- one grey line under the big title for each section
  O.SUBTITLE = {
    ["Settings"] = "Scale, profiles, fonts and the look of everything.",
    ["Demo Mode"] = "A pretend raid or target dummy on your screen with all your settings running.",
    ["Blizzard UI"] = "Use the game's own frames for any part, switched at once.",
    ["Layouts & Art"] = "Finished layouts, your saved ones, themes, window skins and every picture.",
    ["Unit Frames"] = "Player, target, party and raid frames, and their cast bars.",
    ["Action Bars"] = "Bars, buttons, key text, cooldowns and procs.",
    ["Nameplates"] = "Plates over every unit: bars, auras, casts and colours.",
    ["Chat & Panels"] = "Chat windows, tabs, the info panels and the XP bar.",
    ["Minimap & Buffs"] = "The minimap, its buttons, and your buffs and debuffs.",
    ["Bags & Loot"] = "Bags, bank and loot rolls.",
    ["Quality of Life"] = "Small helpers in one place: vendor, loot, raid tools, screenshots and auto loot.",
    ["UpsiQuest"] = "UpsiQuest's map pins, tracker and database, and the quest helpers.",
    ["OctoLazy"] = "Rolls by your rules, invites, summons, battlegrounds, NPCs and bags - done for you.",
    ["SCRM"] = "SuperCleveRoidMacros, built in: [@mouseover] [mod] [harm] in every macro.",
    ["Combat Text"] = "Numbers over heads and around your character.",
    ["Meters"] = "Damage, healing, threat and every cast, Details!-deep.",
    ["Swing Timer"] = "Your melee and ranged swings as bars, and the GCD bar.",
    ["OctoRinse"] = "One key cures your group's debuffs, with boss lists of what to skip, hide or cure first.",
    ["OctoTotems"] = "Shaman totems: bars, timers, one-key sets, alerts, smart heals and your earthen bulwark.",
    ["OctoDoTs"] = "Every enemy and its debuffs: your DoTs and the raid's, real timers (Cursive Raid built in).",
    ["ItemRack"] = "Gear sets, talent specs and swaps that happen by themselves.",
    ["OctoConsumes"] = "Flasks, elixirs, food and oils: what is missing, what runs out, one click to put it on.",
    ["Auctions"] = "Our own auction window and mailbox: search every page, sell at the going price, collect mail.",
    ["BigWigs"] = "Boss timers, warnings and raid tools - and danger areas drawn on the ground.",
    ["CoolDownManager"] = "Bars of your cooldowns that fill by themselves: ready, on cooldown, active.",
    ["OctoProcs"] = "Big pulsing alerts round your character the moment a proc is up, with timers and stacks.",
    ["Tooltip"] = "What the tooltip shows and where.",
    ["Add-ons"] = "Other add-ons UpsiUI skins or works with.",
    ["Home"] = "Everything in one place.",
    ["About"] = "Version, updates and thanks.",
  }
  local SEARCH = "[" .. T["Search"] .. "]"

  -- ---------------------------------------------------------------- one colour language

  -- (user, 25 Oct 2026, after the talent specs window: "copy this colour and
  -- layout ... keep it a rule Red for off green for on etc purple for multi
  -- choice ... keep it all the same and make this look highly prof")
  --   go / on    green   Activate, Wear, Test, Show, New, ticked boxes, ON
  --   danger     red     Delete, Reset, Remove, Clear, OFF
  --   pick       purple  dropdowns and menus: one of many
  --   save       gold    Save, Copy, Buy, Import / Export
  --   open       blue    Open, Move frames, Options, other pages
  -- Done here, on top of the widgets, so every Octo page follows it.
  W.ROLE = {
    go = { .25, .85, .4 }, on = { .25, .85, .4 }, danger = { .95, .3, .3 }, off = { .95, .3, .3 },
    pick = { .68, .45, 1 }, save = { 1, .78, .2 }, open = { .35, .7, 1 },
  }
  -- a button in its role's colour: dark fill, bright edge and words
  function W.Tint(b, role)
    local col = role and W.ROLE[role]
    if not b or not col or not b.SetBackdropColor then return b end
    b.role = role
    local function Paint()
      if b.picked then return end
      b:SetBackdropColor(col[1] * .28, col[2] * .28, col[3] * .28, 1)
      b:SetBackdropBorderColor(col[1] * .85, col[2] * .85, col[3] * .85, 1)
      if b.label then b.label:SetTextColor(math.min(1, col[1] + .3), math.min(1, col[2] + .3), math.min(1, col[3] + .3)) end
    end
    b.PaintRole = Paint
    Paint()
    b:SetScript("OnMouseUp", Paint)
    return b
  end
  -- a button's role from its words (first match wins)
  W.ROLEWORDS = {
    { "danger", { "delete", "remove", "reset", "clear", "forget", "unbind", "take off", "turn off", " off", "disable", "stop" } },
    { "save", { "save", "copy", "buy", "export", "import", "match", "rename", "share" } },
    { "go", { "activate", "wear", "apply", "test", "start", "try", "show", "switch", "new", "add", "+ ", "play", "turn on", "dress" } },
    { "open", { "open", "move", "keybind", "options", "gear sets", "layouts", "profiles", "install", "find", "breakdown", "page" } },
    { "pick", { "pick", "choose", "look", "..." } },
  }
  function W.RoleOf(text)
    local t = " " .. string.lower(string.gsub(text or "", "|c%x%x%x%x%x%x%x%x", "")) .. " "
    for _, r in ipairs(W.ROLEWORDS) do
      for _, w in ipairs(r[2]) do
        if string.find(t, w, 1, true) then return r[1] end
      end
    end
  end

  -- Action tiles (8 Nov 2026, the EllesmereUI-like look): the big buttons of a
  -- page as a row of tiles, each a picture, a title and a one-line hint on a
  -- soft wash of its role's colour. list: { { title, hint, icon, fn, role } }
  -- (role from the title's words when not given).
  -- per: how many fit on a line (else as many as there are); plain = true in an entry: no picture
  function W.Tiles(p, list, per)
    local n = per or table.getn(list)
    local row = W.Row(p, 46, 0, 8)
    local gap = 10
    local tw = math.floor((row:GetWidth() - gap * (n - 1)) / math.max(n, 1))
    for i = 1, table.getn(list) do
      local d = list[i]
      local col = W.ROLE[d[5] or W.RoleOf(d[1]) or "open"] or W.ROLE.open
      local b = CreateFrame("Button", nil, row)
      b:SetWidth(tw)
      b:SetHeight(46)
      b:SetPoint("TOPLEFT", row, "TOPLEFT", (i - 1) * (tw + gap), 0)
      -- (22 Dec 2026, "as clean as" EllesmereUI's) one quiet box for every tile; its colour comes with the mouse
      W.Flat(b, K.field, .8, K.cardLine)
      local wash = W.Fill(b, { 1, 1, 1 }, .02, "BORDER")
      wash:SetPoint("TOPLEFT", b, "TOPLEFT", 1, -1)
      wash:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -1, 1)
      local hl = W.Fill(b, col, .16, "HIGHLIGHT")
      hl:SetAllPoints(wash)
      local ic = b:CreateTexture(nil, "ARTWORK")
      if not d.plain then ic:SetTexture(d[3] or W.CardArt(d[1])) end
      ic:SetTexCoord(.08, .92, .08, .92)
      ic:SetWidth(d.plain and 1 or 26)
      ic:SetHeight(26)
      ic:SetPoint("LEFT", b, "LEFT", 10, 0)
      local t = W.Font(b:CreateFontString(nil, "OVERLAY"), 12, 1, 1, 1)
      t:SetPoint("TOPLEFT", ic, "TOPRIGHT", 10, 0)
      t:SetPoint("RIGHT", b, "RIGHT", -8, 0)
      t:SetJustifyH("LEFT")
      t:SetText(d[1])
      local h = W.Font(b:CreateFontString(nil, "OVERLAY"), 10, K.dim[1], K.dim[2], K.dim[3])
      h:SetPoint("BOTTOMLEFT", ic, "BOTTOMRIGHT", 10, 0)
      h:SetPoint("RIGHT", b, "RIGHT", -8, 0)
      h:SetJustifyH("LEFT")
      -- (one line: a longer one ends in "...", the mouse shows all of it)
      h:SetHeight(12)
      if h.SetNonSpaceWrap then h:SetNonSpaceWrap(false) end
      h:SetText(d[2] or "")
      if string.len(d[2] or "") * 5 > tw - 54 then W.Tip(b, d[1], d[2]) end
      b.fn = d[4]
      b:SetScript("OnClick", function() if this.fn then this.fn() end end)
      b.tile = true
    end
    return row
  end

  -- Small text links in a centred row (8 Nov 2026, user picked "Small text
  -- links" for the buttons under the nameplate preview): same list as
  -- W.Buttons ({ label, fn, width, tip, on = fn, role = ... }); each word in
  -- its role's colour, " - " between them, an accent line under a link while
  -- its `on` says so, white on hover.
  function W.Links(p, list)
    local row = W.Row(p, 20, 0, 4)
    local links, x = {}, 0
    for i = 1, table.getn(list) do
      local d = list[i]
      local col = W.ROLE[d.role or W.RoleOf(d[1]) or "open"] or W.ROLE.open
      local b = CreateFrame("Button", nil, row)
      b:SetHeight(18)
      b.text = W.Font(b:CreateFontString(nil, "OVERLAY"), 12, col[1], col[2], col[3])
      b.text:SetPoint("CENTER", b, "CENTER", 0, 1)
      b.text:SetText(d[1])
      local w = math.floor((b.text:GetStringWidth() or 60) + 8)
      b:SetWidth(w)
      b.col, b.fn, b.on = col, d[2], d.on or d[5]
      b.line = W.Fill(b, K.accent, 1, "ARTWORK")
      b.line:SetHeight(2)
      b.line:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", 4, 0)
      b.line:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -4, 0)
      b.line:Hide()
      local function Paint()
        local on = b.on and b.on()
        if on then b.line:Show() else b.line:Hide() end
        local c = on and { math.min(1, b.col[1] + .25), math.min(1, b.col[2] + .25), math.min(1, b.col[3] + .25) } or b.col
        b.text:SetTextColor(c[1], c[2], c[3])
      end
      b.Paint = Paint
      b:SetScript("OnClick", function() this.fn() this.Paint() W.Changed() end)
      local tipTitle, tipText = d[4] and d[1], d[4]
      b:SetScript("OnEnter", function()
        this.text:SetTextColor(1, 1, 1)
        if tipText then
          GameTooltip:SetOwner(this, "ANCHOR_TOP")
          GameTooltip:AddLine(W.T(tipTitle), K.title[1], K.title[2], K.title[3])
          GameTooltip:AddLine(W.T(tipText), 1, 1, 1, 1)
          GameTooltip:Show()
        end
      end)
      b:SetScript("OnLeave", function() this.Paint() GameTooltip:Hide() end)
      Paint()
      if i > 1 then
        local dot = W.Font(row:CreateFontString(nil, "OVERLAY"), 12, .4, .41, .45)
        dot:SetText("-")
        dot:SetPoint("LEFT", row, "LEFT", x + 6, 0)
        x = x + 20
        dot.ox = x - 14
        table.insert(links, dot)
      end
      b.ox = x
      x = x + w
      table.insert(links, b)
    end
    -- centred in the row
    local shift = math.floor(((row:GetWidth() or W.CW) - x) / 2)
    for _, it in ipairs(links) do
      it:ClearAllPoints()
      it:SetPoint("LEFT", row, "LEFT", shift + it.ox, 0)
    end
    local function PaintAll()
      for _, it in ipairs(links) do if it.Paint and not MouseIsOver(it) then it.Paint() end end
    end
    if p.items then table.insert(p.items, { Refresh = PaintAll }) end
    -- (a timed one - the nameplate test - goes out by itself)
    row:SetScript("OnUpdate", function()
      if (this.tick or 0) > GetTime() then return end
      this.tick = GetTime() + .25
      PaintAll()
    end)
    row.links = links
    return row
  end

  -- rows of buttons: each tinted by its role (d.role, else its words); lit
  -- buttons ("on" while something holds) light green, not blue
  local Buttons = W.Buttons
  W.Buttons = function(p, list)
    local row = Buttons(p, list)
    if not row then return end -- (W.Ctls: nothing is drawn)
    local kids = { row:GetChildren() }
    for i = 1, table.getn(list) do
      local b, d = kids[i], list[i]
      if b and d and not (d.on or d[5]) then
        local role = d.role or W.RoleOf(d[1])
        if role then W.Tint(b, role) end
      end
    end
    return row
  end
  local Lit = W.Lit
  W.Lit = function(b, on)
    Lit(b, on)
    if on then
      local g = W.ROLE.on
      b:SetBackdropBorderColor(g[1], g[2], g[3], 1)
      b:SetBackdropColor(g[1] * .35, g[2] * .35, g[3] * .35, 1)
    elseif b.PaintRole then
      b.PaintRole()
    end
  end
  -- switches: green ON, red OFF (the pill and the word)
  local Toggle = W.Toggle
  W.Toggle = function(parent)
    local b = Toggle(parent)
    local set = b.Set
    b.Set = function(on)
      set(on)
      if not on then
        local r = W.ROLE.off
        local regions = { b:GetRegions() }
        for _, t in ipairs(regions) do
          if t.GetDrawLayer and t:GetDrawLayer() == "ARTWORK" and t.SetVertexColor then t:SetVertexColor(r[1] * .7, r[2] * .7, r[3] * .7, 1) end
        end
      end
    end
    b.Set(b.on and true or false)
    return b
  end
  local Switch = W.Switch
  W.Switch = function(parent, get, set, tip)
    local f = Switch(parent, get, set, tip)
    local refresh = f.Refresh
    f.Refresh = function()
      refresh()
      if not get() then
        local r = W.ROLE.off
        for _, fs in ipairs({ f:GetRegions() }) do
          if fs.GetText and fs:GetText() == "OFF" then fs:SetTextColor(r[1], r[2] + .1, r[3] + .1) end
        end
      end
    end
    return f
  end
  -- tick boxes: green inside when ticked
  local CheckBox = W.CheckBox
  W.CheckBox = function(parent, size)
    local cb = CheckBox(parent, size)
    local t = cb:GetCheckedTexture()
    local g = W.ROLE.on
    if t then t:SetVertexColor(g[1], g[2], g[3], 1) end
    return cb
  end
  -- dropdowns (pick one of many): a purple edge and arrow
  local DropBox = W.DropBox
  W.DropBox = function(parent, width)
    local f, text, a, b = DropBox(parent, width)
    local pc = W.ROLE.pick
    f:SetBackdropBorderColor(pc[1] * .7, pc[2] * .7, pc[3] * .7, 1)
    for _, t in ipairs({ f:GetRegions() }) do
      if t.GetDrawLayer and t:GetDrawLayer() == "OVERLAY" and t.SetVertexColor and not t.GetText then t:SetVertexColor(pc[1], pc[2], pc[3], 1) end
    end
    return f, text, a, b
  end

  -- every menu closes on a click anywhere outside it (user, 25 Oct 2026, the
  -- trinket queue menu): ClassicAPI's GLOBAL_MOUSE_DOWN (fires for clicks on
  -- frames and on the world); without it a menu closes 1.5 s after the mouse
  -- has left it and what opened it
  local Menu = W.Menu
  -- (rightToo: its entries take right-clicks too; onPick reads arg1)
  W.Menu = function(anchor, options, width, onPick, rightToo)
    local m = Menu(anchor, options, width, onPick)
    if rightToo then
      for _, e in ipairs({ m:GetChildren() }) do
        if e.RegisterForClicks then e:RegisterForClicks("LeftButtonUp", "RightButtonUp") end
      end
    end
    m.anchor = anchor
    m.away = 0
    m:SetScript("OnUpdate", function()
      if W.globalClicks then return end
      if MouseIsOver(this) or (this.anchor and this.anchor.IsVisible and this.anchor:IsVisible() and MouseIsOver(this.anchor)) then
        this.away = 0
      else
        this.away = (this.away or 0) + (arg1 or 0)
        if this.away > 1.5 then this:Hide() end
      end
    end)
    return m
  end
  local clicks = CreateFrame("Frame")
  W.globalClicks = pcall(clicks.RegisterEvent, clicks, "GLOBAL_MOUSE_DOWN") and C_EventUtils ~= nil or nil
  clicks:SetScript("OnEvent", function()
    for _, m in ipairs(W.menus or {}) do
      -- (22 Dec 2026, user: "clicking any of these does nothing just closes menu") m.sub: the list beside a right-click
      -- menu is a window of its own - a click in it counted as outside, and the menu was gone before the click arrived
      if m:IsShown() and not MouseIsOver(m) and not (m.sub and m.sub:IsShown() and MouseIsOver(m.sub))
        and not (m.anchor and m.anchor.IsVisible and m.anchor:IsVisible() and MouseIsOver(m.anchor)) then
        m:Hide()
      end
    end
  end)

  -- The "how to use this preview" strips (user, 25 Oct 2026: "this looks horrid
  -- on all pages hard to read and no alignment"): W.HowTo(page, band, text
  -- [, text2]) reads the old one-line text ("|cff..KEY|r  what it does" pairs)
  -- and draws a grid instead - each key a keycap (white on a dark button with
  -- an accent edge), what it does in light grey beside it, columns lined up;
  -- the band becomes a dark card with an accent edge and grows to fit.
  -- reserve = px kept free at the right end (a status text there).
  -- A preview box you can look closer into (user, 25 Oct 2026: "make all
  -- preview windows able to be zoomed in and out on and dragged ... if you
  -- scroll outside of anything you can edit it will zoom and you can drag").
  -- W.Box with a ScrollFrame in it (the client clips what is drawn there),
  -- a canvas as its child and a stage on the canvas: callers draw on the
  -- stage, which is as big as the box. The wheel anywhere that does not use
  -- it itself zooms (towards the mouse; parts that pass a plain wheel on with
  -- PassWheel reach the stage's OnMouseWheel), dragging empty space moves
  -- the view, a double-click or "Fit" puts it back. Parts the zoom pushed
  -- out of the box stop taking the mouse (the client clips the drawing but
  -- not the mouse). Returns the stage; stage.view = the zoom state.
  W.ZOOM_MIN, W.ZOOM_MAX = 1, 5
  -- locked: (15 Dec 2026, user on the meter preview pulled off to the right at 207%: "should NEVER do this ever keep
  -- it locked central") zoom stays on the centre and the view cannot be dragged
  -- base: (22 Dec 2026, user: "make previews better") how much bigger than life the samples are drawn; the stage is that
  -- much smaller inside, so what a page places by the box's edges and size still fits. wide: the most room the samples
  -- get across (in their own units), so parts at the left and right stay together in the middle of the wide window.
  function W.ZoomBox(p, h, locked, base, wide)
    base = base or 1
    p.hasZoom = true
    p.zoomLocked = locked
    local box = W.Box(p, h)
    local bw = box:GetWidth() or 700
    local sf = CreateFrame("ScrollFrame", nil, box)
    sf:SetPoint("TOPLEFT", box, "TOPLEFT", 1, -1)
    sf:SetPoint("BOTTOMRIGHT", box, "BOTTOMRIGHT", -1, 1)
    -- (the previews draw in the FULLSCREEN layer, over the window: the clip
    -- is in that layer too, so what they put there is cut at the box)
    sf:SetFrameStrata("FULLSCREEN")
    local canvas = CreateFrame("Frame", nil, sf)
    canvas:SetWidth(bw - 2)
    canvas:SetHeight(h - 2)
    sf:SetScrollChild(canvas)
    -- The dark fill stays the box's own backdrop, in the window's layer: under
    -- ALL of FULLSCREEN, whatever frame levels a preview uses. (26 Oct it moved
    -- onto the canvas; 8 Nov the user found the cast bar and nameplate previews
    -- dark: their parts sit on levels 1-4, under the canvas, so that fill lay
    -- over them. Nothing in the clip may draw a fill.)
    local stage = CreateFrame("Frame", nil, canvas)
    stage:SetWidth(math.min(bw / base, wide or bw))
    stage:SetHeight(h / base)
    stage:SetScale(base)
    stage:SetPoint("CENTER", canvas, "CENTER", 0, 0)
    stage.outer = box
    local V = { z = 1, x = 0, y = 0, stage = stage, box = box, locked = locked, base = base }
    stage.view = V

    -- the mouse's spot on the canvas, from its centre (canvas units)
    local function Cursor()
      local cx, cy = GetCursorPosition()
      local s = canvas:GetEffectiveScale() or 1
      local l, b = canvas:GetLeft(), canvas:GetBottom()
      if not l then return 0, 0 end
      return cx / s - l - canvas:GetWidth() / 2, cy / s - b - canvas:GetHeight() / 2
    end
    -- parts pushed out of the box by the zoom: no mouse there
    local function Shield()
      local l, r, b, t = sf:GetLeft(), sf:GetRight(), sf:GetBottom(), sf:GetTop()
      if not l then return end
      local ss = sf:GetEffectiveScale()
      local function Walk(f)
        for _, k in ipairs({ f:GetChildren() }) do
          if k.IsMouseEnabled and (k:IsMouseEnabled() or k.octoNoMouse) then
            local x, y = k:GetCenter()
            local ks = k:GetEffectiveScale() / ss
            local out = x and (x * ks < l or x * ks > r or y * ks < b or y * ks > t)
            if out and not k.octoNoMouse then
              k.octoNoMouse = true
              k:EnableMouse(false)
            elseif not out and k.octoNoMouse then
              k.octoNoMouse = nil
              k:EnableMouse(true)
            end
          end
          Walk(k)
        end
      end
      Walk(stage)
    end
    local function Place()
      local s = V.z * base
      stage:SetScale(s)
      stage:ClearAllPoints()
      -- (offsets are in the stage's own units: scaled by the zoom)
      stage:SetPoint("CENTER", canvas, "CENTER", V.x / s, V.y / s)
      V.shield = 2
      if V.fit then
        local zoomed = V.z > 1.001 or V.x ~= 0 or V.y ~= 0
        V.fit.text:SetText(zoomed and (math.floor(V.z * 100 + .5) .. "%   |cffffffffFit|r") or "wheel: zoom")
        V.fit.text:SetAlpha(zoomed and 1 or .5)
      end
    end
    -- keep some of the picture in the box
    local function Clamp()
      local mx, my = (bw * V.z) / 2, (h * V.z) / 2
      V.x = math.max(-mx, math.min(mx, V.x))
      V.y = math.max(-my, math.min(my, V.y))
    end
    function V.Zoom(dir)
      local z1 = V.z
      local z2 = math.max(W.ZOOM_MIN, math.min(W.ZOOM_MAX, z1 * (dir > 0 and 1.2 or 1 / 1.2)))
      if z2 == z1 then return end
      -- the spot under the mouse stays under it
      local ux, uy = Cursor()
      V.x = ux - (ux - V.x) * z2 / z1
      V.y = uy - (uy - V.y) * z2 / z1
      V.z = z2
      if z2 <= W.ZOOM_MIN + .001 or V.locked then V.x, V.y = 0, 0 end
      Clamp()
      Place()
    end
    function V.Fit()
      V.z, V.x, V.y = 1, 0, 0
      Place()
    end
    -- (PassWheel(part) walks up from the part's parent: the stage or, for
    -- the stage itself, the canvas)
    stage:SetScript("OnMouseWheel", function() V.Zoom(arg1 or 0) end)
    canvas:SetScript("OnMouseWheel", function() V.Zoom(arg1 or 0) end)

    -- empty space: behind everything drawn on the stage
    local pan = CreateFrame("Button", nil, canvas)
    pan:SetAllPoints(sf)
    pan:SetFrameLevel(canvas:GetFrameLevel())
    stage:SetFrameLevel(canvas:GetFrameLevel() + 2)
    pan:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    pan:EnableMouseWheel(true)
    pan:SetScript("OnMouseWheel", function() V.Zoom(arg1 or 0) end)
    pan:SetScript("OnMouseDown", function()
      local ux, uy = Cursor()
      this.from = { ux, uy, V.x, V.y }
    end)
    pan:SetScript("OnMouseUp", function() this.from = nil end)
    pan:SetScript("OnDoubleClick", function() V.Fit() end)
    pan:SetScript("OnClick", function() if arg1 == "RightButton" and p.key then W.PartMenu(p.key) end end)
    pan:SetScript("OnUpdate", function()
      local f = this.from
      if f and V.z > W.ZOOM_MIN + .001 and not V.locked then
        local ux, uy = Cursor()
        V.x, V.y = f[3] + ux - f[1], f[4] + uy - f[2]
        Clamp()
        Place()
      end
      if V.shield then
        V.shield = V.shield - 1
        if V.shield <= 0 then V.shield = nil Shield() end
      end
    end)
    V.pan = pan

    -- the zoom and "Fit" in the top right corner (only while zoomed)
    local fit = CreateFrame("Button", nil, box)
    fit:SetFrameLevel(canvas:GetFrameLevel() + 30)
    fit:SetWidth(90)
    fit:SetHeight(16)
    -- (bottom left: a page's own labels sit along the top - "SAMPLE BUTTON")
    fit:SetPoint("BOTTOMLEFT", box, "BOTTOMLEFT", 6, 4)
    fit.text = fit:CreateFontString(nil, "OVERLAY")
    fit.text:SetFont(W.UIFont(), 10, "OUTLINE")
    fit.text:SetAllPoints(fit)
    fit.text:SetJustifyH("LEFT")
    fit.text:SetTextColor(.75, .78, .82)
    fit:SetScript("OnClick", function() V.Fit() end)
    V.fit = fit
    Place()
    return stage
  end

  function W.HowToPairs(text)
    local out = {}
    -- (plain "Key: what it does" pieces, three or more spaces apart, too)
    if text and not string.find(text, "|c", 1, true) then
      local t = string.gsub(text, "%s%s%s+", "~")
      for seg in string.gfind(t, "[^~]+") do
        local _, _, key, act = string.find(seg, "^%s*(.-):%s*(.-)%s*$")
        if key and key ~= "" then table.insert(out, { key, act }) end
      end
      return out
    end
    for key, act in string.gfind(text or "", "|c%x%x%x%x%x%x%x%x(.-)|r([^|]*)") do
      act = string.gsub(act, "^%s+", "")
      act = string.gsub(act, "%s+$", "")
      table.insert(out, { key, act })
    end
    return out
  end
  -- the picture for a key: the game's own cursors (names checked in the
  -- client's listfile) and a spyglass for zoom
  function W.HowIcon(key, act)
    local k, a = string.lower(key or ""), string.lower(act or "")
    if string.find(a, "zoom", 1, true) then return "Interface\\Icons\\INV_Misc_Spyglass_02" end
    if string.find(k, "drag", 1, true) then return "Interface\\Cursor\\Pickup" end
    if string.find(k, "wheel", 1, true) then return "Interface\\Buttons\\UI-ScrollBar-ScrollUpButton-Up" end
    if string.find(k, "move frames", 1, true) then return "Interface\\Icons\\INV_Misc_Map_01" end
    if string.find(k, "right", 1, true) then return "Interface\\Cursor\\Interact" end
    return "Interface\\Cursor\\Point"
  end
  function W.HowTo(p, band, text, text2, reserve)
    if not band then return end
    local pairs_ = W.HowToPairs(text)
    for _, e in ipairs(W.HowToPairs(text2)) do table.insert(pairs_, e) end
    -- (22 Dec 2026) a right-click shows the part's settings everywhere; putting it back is a line of that menu
    if p and p.key then
      local right
      for _, e in ipairs(pairs_) do
        if string.find(string.lower(e[1] or ""), "right", 1, true) then
          right = true
          if string.find(string.lower(e[2] or ""), "put", 1, true) or string.find(string.lower(e[2] or ""), "back", 1, true) then e[2] = "all its options" end
        end
      end
      if not right then table.insert(pairs_, 1, { "Right-click", "all its options" }) end
    end
    if table.getn(pairs_) == 0 then return end
    -- a preview you can zoom: say how (user, 25 Oct 2026: "add how it can be
    -- zoomed in on and dragged make it clear with icons")
    if p and p.hasZoom then
      local has
      for _, e in ipairs(pairs_) do if string.find(string.lower(e[2] or ""), "zoom") then has = true end end
      if not has then
        table.insert(pairs_, { "Wheel", "zoom in / out", view = true })
        if not p.zoomLocked then table.insert(pairs_, { "Drag", "empty space: move the view", view = true }) end
        table.insert(pairs_, { "Double-click", "fit the view again", view = true })
      end
    end
    -- the old text and colour wash go
    for _, r in ipairs({ band:GetRegions() }) do
      if r.GetText then
        -- (only the old help lines: a status text beside them stays)
        local t = r:GetText()
        if t and table.getn(W.HowToPairs(t)) > 0 then r:Hide() end
      elseif r.GetDrawLayer and (r:GetDrawLayer() == "BACKGROUND" or r:GetDrawLayer() == "BORDER") then r:Hide() end
    end
    -- (22 Dec 2026, user: "Make all these CLEAR AS FUCK on all pages that they can edit by using previews!") a gold
    -- "EDIT IN THE PREVIEW" tag, then each key as a button with what it does beside it. A second line when they do not
    -- fit; the "?" lists them all, zoom too. (8 Nov - 22 Dec it was one grey line of the first three.)
    if p then p.howDone = true end
    if band.howto then for _, c in ipairs(band.howto) do c:Hide() end end
    band.howto = {}
    if band.SetBackdrop then band:SetBackdrop(nil) end
    if band.howEdge then band.howEdge:Hide() end
    local A = W.C.accent
    local LINE = 26
    local bar = CreateFrame("Frame", nil, band)
    bar:SetAllPoints(band)
    W.Flat(bar, { A[1] * .16, A[2] * .16, A[3] * .16 }, 1, A)
    table.insert(band.howto, bar)
    local tag = CreateFrame("Frame", nil, bar)
    W.Flat(tag, A, 1, A)
    tag:SetPoint("TOPLEFT", bar, "TOPLEFT", 0, 0)
    tag:SetPoint("BOTTOMLEFT", bar, "BOTTOMLEFT", 0, 0)
    local tt = W.Font(tag:CreateFontString(nil, "OVERLAY"), 12, 0, 0, 0)
    tt:SetShadowOffset(0, 0)
    tt:SetTextColor(0, 0, 0)
    tt:SetPoint("CENTER", tag, "CENTER", 0, 0)
    tt:SetText("EDIT IN THE PREVIEW")
    local tagW = math.floor((tt:GetStringWidth() or 130) + 16)
    tag:SetWidth(tagW)
    bar.tag = tag
    local x0, right = tagW + 10, (W.PW or 700) - (reserve or 0) - 30
    local x, ln, caps = x0, 0, {}
    for _, e in ipairs(pairs_) do
      local act = string.gsub(e[2] or "", "^:%s*", "")
      act = string.gsub(act, "%s%s+", ": ")
      -- (zoom and view: only under the "?")
      if not e.view then
        local cap = CreateFrame("Frame", nil, bar)
        cap:SetHeight(18)
        W.Flat(cap, W.C.btn, 1, A)
        local kt = W.Font(cap:CreateFontString(nil, "OVERLAY"), 12, 1, 1, 1)
        kt:SetPoint("CENTER", cap, "CENTER", 0, 0)
        kt:SetText(e[1])
        local kw = math.floor((kt:GetStringWidth() or 40) + 14)
        cap:SetWidth(kw)
        local at = W.Font(bar:CreateFontString(nil, "OVERLAY"), 12, 1, 1, 1)
        at:SetPoint("LEFT", cap, "RIGHT", 6, 0)
        at:SetText(act)
        local w = kw + 6 + math.floor(at:GetStringWidth() or 60)
        if x > x0 and x + w > right then x, ln = x0, ln + 1 end
        cap:SetPoint("TOPLEFT", bar, "TOPLEFT", x, -4 - ln * LINE)
        cap.right = x + w
        table.insert(caps, cap)
        x = x + w + 14
      end
    end
    bar.caps = caps
    local all = pairs_
    local q = CreateFrame("Button", nil, bar)
    q:SetWidth(18)
    q:SetHeight(18)
    q:SetPoint("TOPRIGHT", bar, "TOPRIGHT", -6 - (reserve or 0), -4)
    W.Flat(q, W.C.btn, 1, A)
    local qt = W.Font(q:CreateFontString(nil, "OVERLAY"), 12, 1, 1, 1)
    qt:SetPoint("CENTER", q, "CENTER", 0, 0)
    qt:SetText("?")
    q:SetScript("OnEnter", function()
      GameTooltip:SetOwner(this, "ANCHOR_TOP")
      GameTooltip:SetText("Mouse controls", K.title[1], K.title[2], K.title[3])
      for _, a in ipairs(all) do GameTooltip:AddDoubleLine(a[1], a[2], W.C.accent[1], W.C.accent[2], W.C.accent[3], 1, 1, 1) end
      GameTooltip:Show()
    end)
    q:SetScript("OnLeave", function() GameTooltip:Hide() end)
    table.insert(band.howto, q)
    band:SetHeight(LINE * (ln + 1))
    band.bar = bar
    if p and W.Measure then pcall(W.Measure, p) end
  end

  -- previews without a line of their own: what the mouse does there, by page
  W.PINHOW = {
    tttips = "Right-click a tooltip or its price: its options",
    abbuttons = "Click a part: its settings",
    abgryphons = "Shift + wheel: size",
    bulwark = "Shift + wheel: wider / narrower",
    cdmbars = "Click an icon: pick it     Right-click: its menu     Shift + wheel: icon size",
    consumes = "Shift + wheel: icon size",
    consumesbar = "Shift + wheel: icon size",
    dotdisplay = "Click a row: its look",
    dotgeneral = "Click a row: its look",
    dottarget = "Click an icon: its glow, numbers and animations",
    flight = "Shift + wheel: longer / shorter",
    framefade = "Click a box: fade it or not",
    gearslots = "Click a slot: on / off your bar     Shift + wheel: button size",
    thwindow = "Click: its look",
    totemsets = "Click a totem: in / out of the set     Right-click: hide it on your bars",
  }

  -- a picture on every card (user: "add more artwork throughout"): one given
  -- by the page, else one found from the card's words (names checked in the
  -- client's listfile, 25 Oct 2026)
  W.CARDART = {
    { { "automatic", "auto ", "status", "time" }, "INV_Misc_PocketWatch_01" },
    { { "spec", "talent", "brain" }, "Spell_Shadow_ShadowWordDominate" },
    { { "switch", "swap" }, "Spell_Arcane_Blink" },
    { { "wait" }, "Spell_Nature_TimeStop" },
    { { "colour", "color", "look", "skin", "border", "background" }, "INV_Fabric_Silk_02" },
    { { "text", "font", "word", "name", "letter" }, "INV_Scroll_03" },
    { { "preview", "test", "try", "sample" }, "INV_Misc_Spyglass_02" },
    { { "where", "position", "place", "frame", "layout", "map", "zone" }, "INV_Misc_Map_01" },
    { { "sound", "popup", "alert", "warn", "message", "notice" }, "INV_Misc_Bell_01" },
    { { "key", "bind" }, "INV_Misc_Key_01" },
    { { "gear", "set", "equip", "item", "wear" }, "INV_Chest_Cloth_17" },
    { { "trinket", "ring" }, "INV_Jewelry_Ring_03" },
    { { "threat", "tank", "aggro" }, "Ability_Warrior_DefensiveStance" },
    { { "heal" }, "Spell_Holy_Heal02" },
    { { "damage", "swing", "weapon", "melee" }, "INV_Sword_04" },
    { { "cast", "spell" }, "Spell_Nature_Lightning" },
    { { "aura", "buff", "debuff" }, "Spell_Holy_MagicalSentry" },
    { { "chat", "whisper", "tell" }, "INV_Letter_15" },
    { { "raid", "party", "group" }, "INV_Banner_02" },
    { { "share", "profile", "export", "import", "report" }, "INV_Misc_Book_11" },
    { { "boss", "elite" }, "INV_Misc_Head_Dragon_01" },
    { { "data", "number", "fight", "segment" }, "INV_Misc_Book_08" },
    { { "bar", "button", "slot" }, "INV_Misc_StoneTablet_05" },
    { { "icon", "picture", "art" }, "INV_Misc_Gem_Pearl_04" },
    { { "remove", "delete" }, "INV_Misc_Bomb_04" },
    { { "window", "meter" }, "INV_Misc_EngGizmos_01" },
  }
  function W.CardArt(title)
    local t = " " .. string.lower(string.gsub(title or "", "|c%x%x%x%x%x%x%x%x", "")) .. " "
    for _, e in ipairs(W.CARDART) do
      for _, w in ipairs(e[1]) do
        if string.find(t, w, 1, true) then return "Interface\\Icons\\" .. e[2] end
      end
    end
    return "Interface\\Icons\\INV_Misc_Rune_01"
  end
  local Card = W.Card
  W.Card = function(p, title, o)
    o = o or {}
    if o.icon == nil then o.icon = W.CardArt(title) end
    if o.icon == false then o.icon = nil end
    return Card(p, title, o)
  end

  -- ---------------------------------------------------------------- helpers for pages

  -- Check / slider / dropdown bound to a key of a settings table (tbl is a
  -- function, so a reset table is picked up). As in OctoBG's Options.lua.
  function O.Chk(p, label, desc, tbl, key, after)
    return W.Check(p, label, desc, function() return tbl()[key] end, function(v)
      tbl()[key] = v
      if after then after(v) end
    end)
  end
  function O.Sld(p, label, desc, min, max, step, tbl, key, after, fmt)
    return W.Slider(p, label, desc, min, max, step, function() return tbl()[key] end, function(v)
      tbl()[key] = v
      if after then after(v) end
    end, fmt)
  end
  function O.Drop(p, label, desc, options, tbl, key, after)
    return W.Dropdown(p, label, desc, options, function() return tbl()[key] end, function(v)
      tbl()[key] = v
      if after then after(v) end
    end)
  end
  function O.On(tbl, key, after, tip)
    return { function() return tbl()[key] end, function(v)
      tbl()[key] = v
      if after then after(v) end
    end, tip }
  end
  function O.Pct(v) return math.floor(v * 100 + 0.5) .. "%" end
  function O.Px(v) return v .. " px" end
  function O.Sec(v) return v .. " s" end

  -- pfUI's string settings ("1" / "0", numbers as text) as Octo widgets
  function O.PfChk(p, label, desc, group, key, after)
    return W.Check(p, label, desc, function() return group()[key] == "1" end, function(v)
      group()[key] = v and "1" or "0"
      if after then after(v) end
    end)
  end
  function O.PfSld(p, label, desc, min, max, step, group, key, after, fmt)
    return W.Slider(p, label, desc, min, max, step, function() return tonumber(group()[key]) end, function(v)
      group()[key] = tostring(v)
      if after then after(v) end
    end, fmt)
  end

  -- ON / OFF for a whole pfUI module (user, 24 Oct 2026: "things like this
  -- should be simply able to be toggled on and off"). pfUI starts or skips a
  -- module at load, so the change asks for a reload when the window closes.
  -- (22 Dec 2026) the modules with a switch of their own: the QoL page's helpers and every section with a power dot
  -- (pfUI's Components > Modules lists the rest)
  O.OWNSWITCH = { autoshift = true, feigndeath = true, itemclick = true, mouseover = true, farmmode = true, afkcam = true,
    chatcopy = true, whisperproxy = true, socialmod = true, macrotweak = true, minigames = true }
  function O.HasSwitch(mod)
    if O.OWNSWITCH[mod] then return true end
    for _, m in pairs(O.POWERMOD) do if m[1] == mod then return true end end
    for _, s in ipairs(O.STANDIN) do if s[1] == mod then return true end end
    return false
  end
  function O.ModuleSwitch(mod, what)
    return { function() return not (C.disabled and C.disabled[mod] == "1") end, function(v)
      C.disabled = C.disabled or {}
      C.disabled[mod] = v and "0" or "1"
      pfUI.gui.settingChanged = true
      DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r: " .. (what or mod) .. (v and " on" or " off")
        .. " after a reload - close the options to reload.")
    end, (what or mod) .. " on or off (takes a reload: the options window offers it when you close it)." }
  end
  -- ON / OFF for a "1" / "0" setting; after(v) runs when it changes
  -- the flag of the language in use is lit and underlined, the others dimmed
  function O.PaintFlags()
    local cur = W.Lang()
    local lb = O.langButton
    if lb then
      local code, name = "enUS", "English"
      for _, l in ipairs(O.LANGS or {}) do if l[1] == cur then code, name = l[1], l[2] end end
      lb.flag:SetTexture(pfUI_DIR .. "img\\flags\\" .. code)
      lb:SetText(name)
    end
    local fl = pfUI.gui and pfUI.gui.flags
    if not fl then return end
    for _, b in ipairs(fl) do
      local on = b.lang == cur
      b.tex:SetAlpha(on and 1 or .55)
      if on then b.mark:Show() else b.mark:Hide() end
    end
  end
  function O.SetLanguage(code)
    if W.Lang() == code then return end
    C.global.language = code
    O.PaintFlags()
    CreateQuestionDialog(T["Do you want to reload the UI now?"], function() ReloadUI() end)
  end

  function O.KeySwitch(group, key, tip, after)
    return { function() return group()[key] ~= "0" end, function(v)
      group()[key] = v and "1" or "0"
      if after then after(v) end
    end, tip }
  end

  -- A feature whose page needs its module running would lose its page - and
  -- its switch - once switched off. Then a stand-in page holds the switch.
  O.STANDIN = {
    { "actionbar", "Action Bars", "abgeneral", "General", "Action bars" },
    { "swing", "Swing Timer", "stbars", "Bars", "Swing Timer" },
    { "minimap", "Minimap", "mmmap", "Map", "Minimap" },
    { "meters", "Meters", "mtwindows", "Windows", "Meters" },
    { "gear", "ItemRack", "gearsets", "Gear sets", "ItemRack" },
    -- (20 Nov 2026) every section with a power dot keeps a page while off, or the dot went with it
    { "demo", "Demo Mode", "demo", "Demo mode", "Demo mode" },
    { "art", "Art", "art", "Art", "Art" },
    { "octototems", "OctoTotems", "totembars", "Bars", "OctoTotems" },
    { "rinse", "OctoRinse", "rinsegeneral", "General", "OctoRinse" },
    { "dots", "OctoDoTs", "dotgeneral", "General", "OctoDoTs" },
    { "consumes", "OctoConsumes", "consumes", "Tracker", "OctoConsumes" },
    { "cdm", "CoolDownManager", "cdmbars", "Bars", "CoolDownManager" },
    -- { "procs", "OctoProcs", "procs", "Procs", "OctoProcs" }, (parked 21 Nov 2026)
    { "octolazy", "OctoLazy", "lzrolls", "Loot rolls", "OctoLazy" },
    { "auction", "Auctions", "auction", "Auction house", "The auction house" },
    { "scrm", "SCRM", "scrmmain", "Settings", "SCRM (SuperCleveRoidMacros)" },
  }
  function O:AddStandIns()
    for _, s in ipairs(O.STANDIN) do
      if C.disabled and C.disabled[s[1]] == "1" and not self.BUILD[s[3]] then
        local mod, title = s[1], s[5]
        self:AddPage(s[2], s[3], s[4], function(p)
          W.Heading(p, title, { on = O.ModuleSwitch(mod, title),
            about = title .. " is switched off. Switch it on and close the options to reload; its settings come back." })
          W.Note(p, title .. " is off. Use the switch at the top right to turn it back on.")
        end)
      end
    end
  end

  -- the gold tabs first, then Performance (see O:AddPage)
  O.TABFIRST = { ["Settings"] = { "straid", "stdperf", "weirdutils", "stperf", "stdlls", "sttext" },
    -- (1 Jan 2027) the DLL pages (dll-options.lua), a room of their own in Quality of Life
    ["DLLs"] = { "dlls", "dllsuper", "dllcapi", "dlltarget", "dllpad", "stnampower", "stunitxp", "dllrings" } }

  -- a page of the Octo kind; group = the topic list section it goes under
  function O:AddPage(group, key, label, build)
    local sec
    for _, s in ipairs(self.octo) do if s[1] == group then sec = s end end
    if not sec then
      sec = { group, {} }
      table.insert(self.octo, sec)
    end
    table.insert(sec[2], { key, label })
    -- (5 Dec 2026, user: "Make a Raid settings tab at the top ... move all of gold titles to the start performance just
    -- after") tabs named in O.TABFIRST go first, in its order; the rest keep the order they were added in
    local rank = O.TABFIRST[group]
    if rank then
      local list, out = sec[2], {}
      for r = 1, table.getn(rank) do
        for _, t in ipairs(list) do if t[1] == rank[r] then table.insert(out, t) end end
      end
      for _, t in ipairs(list) do
        local named = false
        for r = 1, table.getn(rank) do if t[1] == rank[r] then named = true end end
        if not named then table.insert(out, t) end
      end
      sec[2] = out
    end
    self.BUILD[key] = build
    if rawget(self, "frame") then
      if g:IsShown() and not self.starting then self:BuildNav() else self:NavDirty() end
    end
  end
  -- (22 Dec 2026, "see if we can save memory anywhere") the sidebar was built again for every page a module added at
  -- login - 30 times over, ten thousand pieces, and the game never frees one. A new page now only marks the lists as
  -- old; whoever reads one of them first (the window opening, a page opened from elsewhere) gets it built, once.
  local NAVLISTS = { nav = true, groups = true, groupOf = true, legacy = true, navItems = true }
  function O:NavDirty()
    for _, it in ipairs(rawget(self, "navItems") or {}) do it:Hide() end
    for k in pairs(NAVLISTS) do self[k] = nil end
  end
  -- (24 Dec 2026) the window itself - header, sidebar, footer, the painted frame round it, some 400 pieces and the skin's
  -- pictures - is made when it is first opened, or when somebody asks for one of its parts, not at every login
  local SHELL = {}
  for k in string.gfind("LANGS PaintMark addonsButton content frame frameArt frameParts grip headButtons header langButton "
    .. "leaderboards lookButton lootButton mark moveButton navFrame pageArt quick quickAlpha quickAlphaText quickFind reload "
    .. "saveButton simpleButton subRoom swap tabLine tabRow winScale winScaleText", "%a+") do SHELL[k] = true end
  local built
  function O.Shell()
    if built or not O.canBuild then return end
    built = true
    O:Build()
  end
  setmetatable(O, { __index = function(t, k)
    if SHELL[k] and not built then
      t.Shell()
      return rawget(t, k)
    end
    if not NAVLISTS[k] then return nil end
    t.Shell()
    if not rawget(t, "navFrame") then return nil end
    t:BuildNav()
    return rawget(t, k)
  end })

  -- ---------------------------------------------------------------- the shell

  local function QuickTip(frame, title, text)
    frame:SetScript("OnEnter", function()
      GameTooltip:SetOwner(this, "ANCHOR_BOTTOMRIGHT")
      GameTooltip:AddLine(title, K.title[1], K.title[2], K.title[3])
      GameTooltip:AddLine(text, 1, 1, 1, 1)
      GameTooltip:Show()
    end)
    frame:SetScript("OnLeave", function() GameTooltip:Hide() end)
  end

  -- what the header, footer and Home page open (10 Dec 2026)
  function O:OpenGroup(name)
    for _, grp in ipairs(self.groups or {}) do
      if grp.name == O.En(name) then
        local key = grp.lastKey and self.nav[grp.lastKey] and grp.lastKey or (grp.buttons[1] and grp.buttons[1].key) or grp.single
        if key then self:Select(key) end
        return key
      end
    end
  end
  function O.MoveFrames()
    -- layout mode closes this window and opens it again when done
    if pfUI.unlock then pfUI.unlock:Show() end
  end
  function O.RunInstall()
    if pfUI.firstrun then
      g:Hide()
      pfUI.firstrun:Restart()
    end
  end
  -- the installer straight at its Parts step (Home > Quick setup > Pick parts)
  function O.PickParts()
    if not pfUI.firstrun then return end
    g:Hide()
    for _, step in ipairs(pfUI.firstrun.steps) do pfUI_init[step.name] = true end
    pfUI_init.modules, pfUI_init.finalize = nil, nil
    pfUI.firstrun:NextStep()
  end
  function O.ShowBoards()
    if pfUI.boards and pfUI.boards.Show then g:Hide() pfUI.boards.Show("realm") end
  end
  function O.ShowLoot()
    if pfUI.octoloot then g:Hide() pfUI.octoloot.Show() else O:OpenGroup("OctoLoot") end
  end
  -- a button that opens or closes its own menu
  local function MenuButton(b, opts, width, pick)
    b:SetScript("OnClick", function()
      GameTooltip:Hide()
      if not b.menu then b.menu = W.Menu(b, opts, width, pick) end
      local open = b.menu:IsShown()
      W.CloseMenus()
      if not open then b.menu:Show() end
    end)
  end

  local hidden = CreateFrame("Frame", nil, g)
  hidden:Hide()
  O.hidden = hidden

  function O:Build()
    local f = g
    self.frame = f
    -- (12 Dec 2026) the picked skin's colours and the ones picked on UI look, before anything is drawn
    if W.ApplyPalette then W.ApplyPalette() end
    f:SetWidth(WIDTH)
    f:SetHeight(HEIGHT)
    f:SetClampedToScreen(true)

    -- flat backdrop (pfUI's backdrop frame takes OctoBG's colours)
    local bd = f.backdrop or f
    W.Flat(bd, K.bg, 1, K.lineHi)
    if f.backdrop_shadow then f.backdrop_shadow:Hide() end

    -- pfUI's title bar parts make way
    for _, k in ipairs({ "share", "install", "hoverbind", "unlock", "search", "close" }) do
      if f[k] then f[k]:Hide() end
    end
    -- (8 Nov 2026) the window's title and version line are now the open
    -- section's big title and its one grey line; the name moved into the sidebar
    -- (8 Nov 2026, user with EllesmereUI's Global Settings: "how open it is,
    -- colour matching how the header and side columns work together ... LOOK
    -- HOW CENTERED IT ALL IS AND IN LINE") The header and the sidebar are the
    -- window's one tone, split from the page by thin accent lines; the page
    -- itself is a darker well. Title 28 px, a grey line under it.
    f.title:ClearAllPoints()
    f.title:SetPoint("TOPLEFT", f, "TOPLEFT", NAV_W + 32 + PadL(), -14)
    W.Font(f.title, 34, K.text[1], K.text[2], K.text[3])
    -- (8 Nov 2026, user: "the header shows in BIG what page you are on")
    -- a bold face for the big title, where the language has its letters
    local BOLD = pfUI_DIR .. "fonts\\FiraSansCondensed-SemiBold.ttf"
    local lang = W.Lang()
    if lang ~= "ruRU" and lang ~= "koKR" and lang ~= "zhCN" and lang ~= "zhTW" and W.FontOK(BOLD) then
      f.title:SetFont(BOLD, 34, "")
    end
    f.title:SetText("")
    f.version:ClearAllPoints()
    f.version:SetPoint("TOPLEFT", f.title, "BOTTOMLEFT", 0, -6)
    W.Font(f.version, 13, .72, .73, .77)
    f.version:SetText("")
    -- (10 Dec 2026) the Christmas picture round the window, then the header bar's working parts on it
    local art, parts = X.Frame(f)
    self.frameArt, self.frameParts = art, parts
    local close = X.Close(f, function() g:Hide() end)
    W.Tip(close, "Close", "Escape closes it too.")
    -- (12 Dec 2026, user: "when you click the cog in the top right it takes you to UI settings") as OctoOps' cog
    if X.Cog then
      local cog = X.Cog(f, function() O:Open("stlook") end)
      W.Tip(cog, "UI settings", "Skin, colours and text colours of this window.")
      if pfUI.coffee then pfUI.coffee.Attach(f, cog) end
    end
    self:BuildHeader(f)

    -- language flags (4 Nov 2026; user: "add flags at the top linked to languages quick easy"):
    -- one click sets pfUI's language and offers the reload it needs
    O.LANGS = {
      { "enUS", "English" }, { "deDE", "German" }, { "frFR", "French" }, { "esES", "Spanish" },
      { "huHU", "Hungarian" }, { "ruRU", "Russian" }, { "koKR", "Korean" }, { "zhCN", "Chinese (Simplified)" }, { "zhTW", "Chinese (Traditional)" },
    }
    -- (8 Nov 2026) the eight flags along the top are one language button in
    -- the footer now (O:BuildFooter); f.flags stays for O.PaintFlags
    f.flags = {}

    local nav = CreateFrame("Frame", nil, f)
    nav:SetPoint("TOPLEFT", f, "TOPLEFT", 4, 0)
    nav:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 4, 0)
    nav:SetWidth(NAV_W)
    nav:EnableMouseWheel(true)
    nav:SetScript("OnMouseWheel", function()
      O.navOffset = (O.navOffset or 0) - arg1 * NAV_ROW * 3
      O:LayoutNav()
    end)
    W.Flat(nav, K.panel, 1, K.line)
    self.navFrame = nav
    -- the list fills whatever height the panel has, laid out again when it changes
    nav:SetScript("OnSizeChanged", function() if O.groups then O:LayoutNav() end end)
    nav:SetScript("OnShow", function() if O.groups then O:LayoutNav() end end)
    -- (1.12 sends no OnSizeChanged to a frame sized by its anchors: when the
    -- window changes height - fitting the screen - the list kept its first,
    -- smaller room and showed ten sections with empty space under them, user
    -- 25 Oct 2026. A watcher lays it out again whenever the height moves.)
    local watch = CreateFrame("Frame", nil, nav)
    watch:SetScript("OnUpdate", function()
      local h = nav:GetHeight() or 0
      if h > 110 and math.abs(h - (nav.laidH or 0)) > 1 and O.groups then
        nav.laidH = h
        O:LayoutNav()
      end
    end)
    nav.up = W.Arrow(nav, 9, "up")
    nav.up:SetPoint("TOP", nav, "TOP", 0, -NAV_TOP + 8)
    nav.down = W.Arrow(nav, 9, "down")
    nav.down:SetPoint("BOTTOM", nav, "BOTTOM", 0, 2)

    local content = CreateFrame("Frame", nil, f)
    content:SetPoint("TOPLEFT", f, "TOPLEFT", NAV_W + 18 + PadL(), -(TAB_TOP + 32))
    X.builtPillar = PadL() > 0
    -- the pages are laid out for the page's real width (the pillar takes 40 of it): three settings side by side
    W.SetWidth(WIDTH - (NAV_W + 18 + PadL()) - 14 - 32)
    X.ContentW = function() return WIDTH - (NAV_W + 18 + PadL()) - 14 end
    g.pageWidth = X.ContentW() - 4 -- (pfUI's own pages: gui.lua Flow)
    content:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -14, 12)
    W.Flat(content, K.panel, 1, K.line)
    W.PAINTED[content] = nil -- (no box is drawn round the page: a skin change must not paint one)
    self.content = content
    -- (8 Nov 2026, user: "even this logo in the background looks nice we could
    -- add the octo label in the same way") our own octopus emblem, very faint,
    -- centred behind the pages: a texture of the page panel itself, so every
    -- card, control and preview draws over it (bright previews rule). Hidden
    -- with Settings > Options window > "Octo mark behind the pages".
    local mark = content:CreateTexture(nil, "BACKGROUND")
    mark:SetTexture(pfUI_DIR .. "img\\octo\\icons\\octomark")
    mark:SetWidth(380)
    mark:SetHeight(380)
    mark:SetPoint("CENTER", content, "CENTER", 0, 0)
    mark:SetVertexColor(1, 1, 1, .045)
    self.mark = mark
    -- (12 Dec 2026, user: "where has my background gone for this skin make sure they all have them back hard saved to
    -- their skin") a skin's own painted page (img\skin-<key>\page.tga, tools\MakeSkinPages.ps1): texture and emblem,
    -- always that skin's, whatever colour profile is picked. Over the page's fill, under everything on the page.
    local page = content:CreateTexture(nil, "BACKGROUND")
    page:SetPoint("TOPLEFT", content, "TOPLEFT", 1, -1)
    page:SetPoint("BOTTOMRIGHT", content, "BOTTOMRIGHT", -1, 1)
    page:Hide()
    self.pageArt = page
    function O.PaintMark()
      local def = X.Def and X.Def()
      if def and def.page then
        page:SetTexture(def.art .. "page")
        local tone = def.pagetone or 1
        page:SetVertexColor(tone, tone, tone, 1)
        page:Show()
      else
        page:Hide()
      end
      if B.Store().mark == false or (def and (def.scene or def.page)) then mark:Hide() else mark:Show() end
    end
    O.PaintMark()
    -- (12 Dec 2026) a skin's painted scene along the bottom of the pages (xmas-skin.lua X.Restyle shows it)
    -- two halves meeting in the middle, across the whole page; their height follows the page's width
    local scene = content:CreateTexture(nil, "BACKGROUND")
    scene:SetPoint("BOTTOMLEFT", content, "BOTTOMLEFT", 1, 1)
    scene:SetPoint("BOTTOMRIGHT", content, "BOTTOM", 0, 1)
    scene:Hide()
    local scene2 = content:CreateTexture(nil, "BACKGROUND")
    scene2:SetPoint("BOTTOMLEFT", content, "BOTTOM", 0, 1)
    scene2:SetPoint("BOTTOMRIGHT", content, "BOTTOMRIGHT", -1, 1)
    scene2:Hide()
    content:SetScript("OnSizeChanged", function() if X.SceneSize then X.SceneSize() end end)
    X.scene, X.scene2, X.mark, X.PaintMark = scene, scene2, mark, O.PaintMark
    if X.Restyle then X.Restyle() end

    self:BuildSideTop(nav)
    self:BuildTabs(f)
    self:BuildFooter(f)

    -- pfUI Octo or Blizzard, per section, over the page (octo-blizzard.lua;
    -- user, 23 Oct 2026: "EVERY PAGE / ADDON Should be easily toggled on or
    -- off at the top"). Shown on the pages of a section that has one; the
    -- page panel moves down under it.
    local swap = CreateFrame("Frame", nil, f)
    swap:SetPoint("TOPLEFT", f, "TOPLEFT", NAV_W + 18 + PadL(), -74)
    swap:SetPoint("TOPRIGHT", f, "TOPRIGHT", -12, -74)
    swap:SetHeight(32)
    -- (8 Nov 2026) no box: the switches sit on the header's tone, like the tabs
    W.Flat(swap, K.panel, 1, K.line)
    W.PAINTED[swap] = nil
    swap:SetBackdropColor(0, 0, 0, 0)
    swap:SetBackdropBorderColor(0, 0, 0, 0)
    swap:Hide()
    swap.parts = {}
    for i = 1, 3 do
      local part = {}
      part.label = W.Font(swap:CreateFontString(nil, "OVERLAY"), 12, K.text[1], K.text[2], K.text[3])
      part.octo = W.Button(swap, "UpsiUI", 76, 22)
      part.blizz = W.Button(swap, "Blizzard", 68, 22)
      -- (18 Nov 2026) a section may offer a third choice between them (Meters: ClassicAPI's own meter); its
      -- section says how: BZ.S[id].third = { label, tip, shown(), on(), pick(), off() }
      part.third = W.Button(swap, "ClassicAPI", 86, 22)
      part.third:Hide()
      W.Tip(part.octo, "UpsiUI", "Its own frames for this part. Switches at once, no reload.")
      W.Tip(part.blizz, "Blizzard", "The game's own frames for this part. Switches at once, no reload.")
      part.octo.which, part.blizz.which = "octo", "blizz"
      for _, b in ipairs({ part.octo, part.blizz }) do
        b:SetScript("OnClick", function()
          local BZ = pfUI.blizz
          local third = BZ and this.id and BZ.S and BZ.S[this.id] and BZ.S[this.id].third
          if third and third.on() then pcall(third.off) end
          if BZ and this.id then (BZ.Pick or BZ.Set)(this.id, this.which) end
          O:PaintSwap()
          O:PaintPower()
        end)
      end
      part.third:SetScript("OnClick", function()
        local BZ = pfUI.blizz
        local third = BZ and this.id and BZ.S and BZ.S[this.id] and BZ.S[this.id].third
        if third and not third.on() then pcall(third.pick) end
        O:PaintSwap()
        O:PaintPower()
        if O.current then O:Select(O.current) end
      end)
      part.third:SetScript("OnEnter", function()
        local BZ = pfUI.blizz
        local third = BZ and this.id and BZ.S and BZ.S[this.id] and BZ.S[this.id].third
        if not third then return end
        GameTooltip:SetOwner(this, "ANCHOR_BOTTOM")
        GameTooltip:SetText(third.label, 1, 1, 1)
        if third.tip then GameTooltip:AddLine(third.tip, .8, .82, .86, 1) end
        GameTooltip:Show()
      end)
      part.third:SetScript("OnLeave", function() GameTooltip:Hide() end)
      swap.parts[i] = part
    end
    self.swap = swap

    -- pfUI's page area fills the page panel; its tree column is gone
    local root = g.frames
    root.area:ClearAllPoints()
    root.area:SetAllPoints(content)
    root.area:SetFrameLevel(content:GetFrameLevel() + 1)
    if root.area.backdrop then root.area.backdrop:Hide() end
    for _, k in ipairs({ "tree", "divider", "moreUp", "more", "wheel" }) do
      if root.area[k] then root.area[k]:Hide() end
    end
    if root.area.wheel then root.area.wheel:EnableMouseWheel(false) end

    self:BuildGrip(f)
    self:ApplyAlpha()
    -- (the sidebar's list is made when the window opens: NavDirty)
  end

  -- The window's size (user, 22 Oct 2026: "a window resize slider on the
  -- bottom right ... make the dragger stand out"): a grip in the accent
  -- colour; dragging it scales the whole window, its top left corner stays
  -- put. Right-click = normal size. Kept per account (B.Store().winscale).
  -- (11 Dec 2026, Javelin: "so big i cant see the settings window properly, and worse - cant even see the scale
  -- settings to set it back") never bigger than the screen, whatever was saved or dragged; /pfui size resets it
  -- (12 Dec 2026, user: "this needs having max as 100% it is too small") fitting the whole window on screen
  -- stopped the slider near 65 % on many screens. It now always goes to 100 %; the top left corner is kept on
  -- screen (ApplyScale), so the header with this slider can always be reached to make it smaller again.
  function O.MaxScale()
    return 1
  end
  function O:ResetScale()
    B.Store().winscale = nil
    if not self.frame then return end
    self:ApplyScale(math.min(1, O.MaxScale()))
    X.Middle(self.frame)
  end
  -- hold: { x, y, dx, dy } - the point of the window (dx right of, dy down from its top left, in its own units) that
  -- stays at x, y on the screen (pixels); without it the top left corner stays
  function O:ApplyScale(s, hold)
    s = math.max(.4, math.min(O.MaxScale(), s or tonumber(B.Store().winscale) or 1))
    local f = self.frame
    local l, t = f:GetLeft(), f:GetTop()
    local old = f:GetEffectiveScale() or 1
    f:SetScale(s)
    if l and t then
      -- keep the top left corner where it was on screen
      local new = f:GetEffectiveScale() or 1
      local x, y = l * old, t * old
      if hold then x, y = hold[1] - hold[3] * new, hold[2] + hold[4] * new end
      -- a big window may not fit: keep its top left (title bar, this slider) on screen
      local us = UIParent:GetEffectiveScale() or 1
      local sw, sh = pfUI.api.ScreenSize()
      sw, sh = sw * us, sh * us
      if sw > 0 and sh > 0 then
        x = math.max(0, math.min(x, sw - (f:GetWidth() or 0) * new))
        y = math.min(sh, y)
        if x < 0 then x = 0 end
      end
      f:ClearAllPoints()
      f:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x / new, y / new)
    end
    B.Store().winscale = s
    -- the sidebar's rows are whole screen pixels at this scale
    if self.groups and self.navFrame then self:LayoutNav() end
    -- the header's Window Scale slider follows (the grip changes it too)
    if self.winScale then
      self.winScale.loading = true
      self.winScale:SetMinMaxValues(.4, O.MaxScale())
      self.winScale:SetValue(s)
      self.winScale.loading = nil
      W.SliderPaint(self.winScale)
      self.winScaleText:SetText(math.floor(s * 100 + .5) .. "%")
    end
  end

  function O:BuildGrip(f)
    local grip = CreateFrame("Button", nil, f)
    grip:SetWidth(26)
    grip:SetHeight(26)
    grip:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -2, 2)
    grip:SetFrameLevel(f:GetFrameLevel() + 20)
    grip:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    local tex = grip:CreateTexture(nil, "OVERLAY")
    tex:SetAllPoints(grip)
    tex:SetTexture(pfUI_DIR .. "img\\octo\\resize-bottomright")
    tex:SetVertexColor(K.accent[1], K.accent[2], K.accent[3], 1)
    local glow = grip:CreateTexture(nil, "BACKGROUND")
    glow:SetPoint("TOPLEFT", grip, "TOPLEFT", -6, 6)
    glow:SetPoint("BOTTOMRIGHT", grip, "BOTTOMRIGHT", 4, -4)
    glow:SetTexture(pfUI_DIR .. "img\\plates\\cp-glow")
    glow:SetBlendMode("ADD")
    glow:SetVertexColor(K.accent[1], K.accent[2], K.accent[3], .7)
    grip:SetScript("OnEnter", function()
      glow:SetVertexColor(1, 1, 1, .9)
      GameTooltip:SetOwner(this, "ANCHOR_TOPLEFT")
      GameTooltip:AddLine("Window size", K.title[1], K.title[2], K.title[3])
      GameTooltip:AddLine("Drag: bigger or smaller", 1, 1, 1)
      GameTooltip:AddLine("Right-click: normal size", 1, 1, 1)
      GameTooltip:Show()
    end)
    grip:SetScript("OnLeave", function()
      glow:SetVertexColor(K.accent[1], K.accent[2], K.accent[3], .7)
      GameTooltip:Hide()
    end)
    grip:SetScript("OnMouseDown", function()
      if arg1 == "RightButton" then return end
      local x, y = GetCursorPosition()
      this.from = { x, y, f:GetScale() or 1 }
      this:SetScript("OnUpdate", function()
        local d = this.from
        if not d then return end
        local cx, cy = GetCursorPosition()
        -- right and down = bigger, about 1 % per 6 px
        local move = ((cx - d[1]) + (d[2] - cy)) / (UIParent:GetEffectiveScale() or 1)
        O:ApplyScale(d[3] * (1 + move / 600))
      end)
    end)
    grip:SetScript("OnMouseUp", function()
      this.from = nil
      this:SetScript("OnUpdate", nil)
    end)
    grip:SetScript("OnClick", function()
      if arg1 == "RightButton" then O:ApplyScale(1) end
    end)
    self.grip = grip
    local sw, sh = pfUI.api.ScreenSize()
    if sw <= 0 then sw, sh = WIDTH, HEIGHT end
    -- (the whole picture, octopus to bells, is about 1000 of its 1024 px)
    local fit = math.min(1, (sw - 20) / ((1000 + X.EX) * X.FS), (sh - 10) / ((1000 + X.EY) * X.FS))
    -- (22 Dec 2026) a size picked for the narrower window: once, no bigger than what fits now
    if not B.Store().widewin then
      B.Store().widewin = true
      if tonumber(B.Store().winscale) and fit > .4 then B.Store().winscale = math.min(tonumber(B.Store().winscale), fit) end
    end
    if tonumber(B.Store().winscale) then
      f:SetScale(math.max(.4, math.min(O.MaxScale(), tonumber(B.Store().winscale))))
    else
      -- never bigger than the screen the first time it opens
      if fit > .4 and fit < 1 then f:SetScale(fit) end
    end
    -- (only a window nobody has moved: the game keeps the place of one that was)
    if X.Def().emblem and not (f.IsUserPlaced and f:IsUserPlaced()) then X.Middle(f) end
  end

  -- (8 Nov 2026, user liked EllesmereUI's options: "clean ... less
  -- overwhelming and organised better") The quick bar is gone: its buttons
  -- are big entries at the top of the sidebar, Find sits right of the page
  -- tabs, Background and the language go into a footer with Reload and Close.

  -- The sidebar's top: the name, the version, then the big entries.
  function O:BuildSideTop(nav)
    -- the version sits at the sidebar's foot (8 Nov 2026)
    local ver = W.Font(nav:CreateFontString(nil, "OVERLAY"), 10, K.dim[1], K.dim[2], K.dim[3])
    ver:SetPoint("LEFT", nav, "BOTTOMLEFT", NAV_X + 8, 17)
    ver:SetText("v" .. ((pfUI.version and pfUI.version.octo) or "?"))
    -- (22 Dec 2026) the small entry at the foot, right of the version
    local function Entry(text, icon, tip, fn)
      local b = CreateFrame("Button", nil, nav)
      b:SetHeight(20)
      local hl = W.Fill(b, { 1, 1, 1 }, 0.05, "HIGHLIGHT")
      hl:SetAllPoints(b)
      b.pic = b:CreateTexture(nil, "ARTWORK")
      -- (8 Nov 2026, user: the item icons "look childish": our own white line glyphs, img\octo\icons)
      b.pic:SetTexture(pfUI_DIR .. "img\\octo\\icons\\" .. icon)
      b.pic:SetVertexColor(.86, .87, .9, 1)
      b.pic:SetWidth(15)
      b.pic:SetHeight(15)
      b.pic:SetPoint("LEFT", b, "LEFT", 8, 0)
      b.text = W.Font(b:CreateFontString(nil, "OVERLAY"), 12, K.text[1], K.text[2], K.text[3])
      b.text:SetPoint("LEFT", b.pic, "RIGHT", 6, 0)
      b.text:SetText(text)
      b:SetWidth(8 + 15 + 6 + math.floor((b.text:GetStringWidth() or 40) + .5) + 8)
      b:SetPoint("RIGHT", nav, "BOTTOMRIGHT", -NAV_X, 17)
      b:SetScript("OnClick", function() GameTooltip:Hide() fn() end)
      QuickTip(b, text, tip)
      return b
    end
    -- (10 Dec 2026) two entries are left: the rest moved onto the header and footer bars
    -- (10 Dec 2026, user: "Octo loot should be bigger and stand out") the red and gold button of the bars, as wide as
    -- the sidebar, big gold words, a chest, and a light that swells and fades with the window's own lights
    local ol = W.Button(nav, "OctoLoot", 100, 40)
    X.Button(ol, (NAV_W - NAV_IN) / X.FS, "chest", BIG, 28)
    ol.text = ol.label
    ol:SetPoint("TOPLEFT", nav, "TOPLEFT", NAV_X, -SIDE_TOP)
    W.Font(ol.label, 18)
    X.Fit(ol, 18)
    ol.label:SetTextColor(K.title[1], K.title[2], K.title[3])
    ol:SetScript("OnClick", function() GameTooltip:Hide() O.ShowLoot() end)
    QuickTip(ol, "OctoLoot", "Every dungeon, raid and world boss on OctoWoW and what it drops - the server's own "
      .. "drop chances, with each instance's loading screen art. Costs nothing in fights (/ol).")
    -- (22 Dec 2026) the second one: everything about how it looks
    local lk = W.Button(nav, "Layouts & Art", 100, 40)
    X.Button(lk, (NAV_W - NAV_IN) / X.FS, "look", BIG, 24)
    lk.text = lk.label
    lk:SetPoint("TOPLEFT", ol, "BOTTOMLEFT", 0, -4)
    W.Font(lk.label, 16)
    X.Fit(lk, 16)
    lk.label:SetTextColor(K.title[1], K.title[2], K.title[3])
    lk:SetScript("OnClick", function() GameTooltip:Hide() O:OpenGroup("Layouts & Art") end)
    QuickTip(lk, "Layouts & Art", "Finished layouts for your class in one click, your own saved layouts, themes, window skins and every picture.")
    self.lookButton = lk
    local shine = CreateFrame("Frame", nil, ol)
    shine:SetAllPoints(ol)
    ol.Skin("ARTWORK", true, shine)
    shine:SetAlpha(0)
    shine:SetScript("OnUpdate", function()
      if (this.at or 0) > GetTime() then return end
      this.at = GetTime() + .05
      local on = X.lights and X.lights:IsShown()
      this:SetAlpha(on and .55 * X.Glow(GetTime(), 0, X.lights.period) or .2)
    end)
    self.lootButton = ol
    Entry(T["Install"], "install", "Run the setup again: profile, layout, chat (/upsiui install).", O.RunInstall)
  end

  -- The header bar on the picture: players online, the server's time, five buttons, Window Scale. Places are the
  -- picture's own pixels (X.At).
  function O:BuildHeader(f)
    local bar = CreateFrame("Frame", nil, f)
    bar:SetAllPoints(X.art)
    bar:SetFrameLevel(X.art:GetFrameLevel() + 2)
    self.header = bar
    X.Header(bar)
    local list = {}
    local function Add(text, icon, w, x, tip, fn)
      local b = W.Button(bar, text, 80, 26)
      X.Button(b, w, icon)
      X.Spot(b, x, 150, "LEFT")
      -- (12 Dec 2026) where it sits on the Christmas picture; a skin with its own painted header places it itself
      b.headX, b.headW, b.headKey = x, w, table.getn(list) + 1
      if fn then b:SetScript("OnClick", function() GameTooltip:Hide() fn() end) end
      QuickTip(b, text, tip)
      table.insert(list, b)
      return b
    end
    local lb = Add("Leaderboards & OctoRanks", "crown", 178, 292, "This week's best players on every realm, and your own "
      .. "5-man runs timed and ranked.")
    MenuButton(lb, { { key = "boards", label = "Realm Leaderboards" }, { key = "ranks", label = "OctoRanks" } }, 174 * X.FS,
      function(k) if k == "boards" then O.ShowBoards() else O:OpenGroup("OctoRanks") end end)
    self.leaderboards = lb
    local kb = Add(T["Keybinds"], "key", 92, 480, "Pick how to bind keys: hover an action button and press a key, or a "
      .. "picture of your keyboard to drag spells onto (/keymap).")
    MenuButton(kb, {
      { key = "hover", label = "Original hover binding" },
      { key = "keymap", label = "Keyboard layout (Key Map)" },
      { key = "keybinds", label = "Every key binding (list)" },
    }, 200, function(k)
      if k == "keybinds" then
        if pfUI.keybinds then pfUI.keybinds:Toggle() end
      elseif k == "keymap" then
        if pfUI.keymap then pfUI.keymap:Toggle() end
      elseif pfUI.hoverbind then
        g:Hide()
        pfUI.hoverbind:Show()
      end
    end)
    Add(T["Profiles"], "person", 86, 796, "Named profiles for every character on this account, and profile strings to share.", function()
      -- (31 Oct 2026, GratisNinja: this once pressed Export by itself and froze the game; it only opens the Profiles card)
      if pfUI.plates and pfUI.plates.OpenSection then pfUI.plates.OpenSection("stgeneral", "Profiles") else O:Open("stgeneral") end
    end)
    Add(T["Quality of Life"], "star", 116, 892, "Small helpers in one place: vendor, loot, raid tools, screenshots, auto loot, "
      .. "gathering, flight times and frame fade.", function() O:OpenGroup("Quality of Life") end)
    Add("Home", "home", 78, 1018, "The first page: the quickest way to everything.", function() O:OpenGroup("Home") end)
    self.headButtons = list
    X.headList = list
    X.FitAll(list)
    if X.LayoutHeader then X.LayoutHeader() end

    local ws = W.SliderBar(bar, 136 * X.FS, "pfOctoWinScale")
    X.Slider(ws)
    X.Spot(ws, 819 + X.EX, 158, "LEFT")
    ws:SetMinMaxValues(.4, O.MaxScale())
    ws:SetValueStep(.05)
    local wsl = W.Font(bar:CreateFontString(nil, "OVERLAY"), 12, K.text[1], K.text[2], K.text[3])
    X.Spot(wsl, 820 + X.EX, 143, "LEFT")
    wsl:SetText("Window Scale")
    local wsv = W.Font(bar:CreateFontString(nil, "OVERLAY"), 12, K.title[1], K.title[2], K.title[3])
    wsv:SetPoint("LEFT", wsl, "RIGHT", 6, 0)
    ws:SetScript("OnValueChanged", function()
      W.SliderPaint(this)
      wsv:SetText(math.floor(this:GetValue() * 100 + .5) .. "%")
      if this.loading then return end
      -- applied when the mouse lets go (scaling the window under the mouse
      -- while dragging its own slider makes the knob run away)
      this.want = this:GetValue()
    end)
    -- (12 Dec 2026, Andayko: "i can't change pfui-octo window scale") the knob went to 160 % but the window stops at
    -- the screen's size (often ~65 %), so it jumped back; and OnMouseUp never came when the mouse let go off the knob.
    -- Now the slider ends at the biggest size that fits, and the size is applied as soon as the button is up.
    ws:SetScript("OnUpdate", function()
      if this.want and not IsMouseButtonDown("LeftButton") then
        local s = this.want
        this.want = nil
        O:ApplyScale(s)
      end
    end)
    -- (21 Dec 2026, user: "when using UI slider the mouse should stay on the slider when sizing the window shouldnt
    -- fully move") the window grows and shrinks round the knob while you drag it, so the knob stays under the mouse. The
    -- mouse's way is measured against the slider's length as the drag began: the window changing size under the mouse
    -- cannot feed back into it (that made the knob run away before).
    local pad = CreateFrame("Button", nil, ws)
    pad:SetPoint("TOPLEFT", ws, "TOPLEFT", -4, 4)
    pad:SetPoint("BOTTOMRIGHT", ws, "BOTTOMRIGHT", 4, -4)
    pad:SetFrameLevel(ws:GetFrameLevel() + 3)
    pad:EnableMouse(true)
    ws.pad = pad
    local KNOB = 14
    function pad.Begin()
      local win, cx = O.frame, GetCursorPosition()
      local we, fe = ws:GetEffectiveScale() or 1, win:GetEffectiveScale() or 1
      local l, t, b = ws:GetLeft(), ws:GetTop(), ws:GetBottom()
      local wl, wt = win:GetLeft(), win:GetTop()
      if not (cx and l and t and b and wl and wt) then return end
      local lo, hi = ws:GetMinMaxValues()
      local run = math.max(1, (ws:GetWidth() or 100) - KNOB)
      local v = ws:GetValue()
      local knob = (l + KNOB / 2 + (v - lo) / math.max(.001, hi - lo) * run) * we
      local d = { x = cx, v = v, lo = lo, hi = hi, px = run * we, left = l * we / fe - wl, run = run * we / fe, half = KNOB / 2 * we / fe,
        y = (t + b) / 2 * we, down = wt - (t + b) / 2 * we / fe, off = cx - knob }
      -- a click beside the knob takes it there
      if math.abs(d.off) > KNOB * we then d.v, d.off = math.max(lo, math.min(hi, v + d.off / d.px * (hi - lo))), 0
      else d.shown = math.floor(v / .05 + .5) * .05 end -- (just taking hold of the knob changes nothing)
      pad.drag = d
      pad.Move()
    end
    function pad.Move()
      local d, cx = pad.drag, GetCursorPosition()
      if not d or not cx then return end
      local v = d.v + (cx - d.x) / d.px * (d.hi - d.lo)
      v = math.max(d.lo, math.min(d.hi, math.floor(v / .05 + .5) * .05))
      if d.shown == v then return end
      d.shown = v
      -- the knob's place in the window at this value, held under the mouse (never past the slider's ends)
      local at = d.left + d.half + (v - d.lo) / math.max(.001, d.hi - d.lo) * d.run
      local x = math.max(d.x - (d.v - d.lo) / (d.hi - d.lo) * d.px, math.min(d.x + (d.hi - d.v) / (d.hi - d.lo) * d.px, cx))
      O:ApplyScale(v, { x - d.off, d.y, at, d.down })
    end
    pad:SetScript("OnMouseDown", function() if arg1 ~= "RightButton" then pad.Begin() end end)
    pad:SetScript("OnUpdate", function()
      if not pad.drag then return end
      if IsMouseButtonDown and not IsMouseButtonDown("LeftButton") then pad.drag = nil return end
      pad.Move()
    end)
    pad:SetScript("OnMouseUp", function() pad.drag = nil end)
    QuickTip(pad, "Window Scale", "How big this window is. Right-click the corner grip for normal size.")
    self.winScale, self.winScaleText = ws, wsv
    -- (12 Dec 2026) a skin may move them (ERROR's scale panel)
    X.scaleParts = { ws, wsl }
    if X.PlaceClock then X.PlaceClock() end
  end

  -- the line under the big title, cut at a word with "..." so it never runs under Find (19 Nov 2026)
  function O.SetSubtitle(fs, text, room)
    fs.fullText = text
    fs:SetText(text)
    if not room or room <= 0 or (fs:GetStringWidth() or 0) <= room then return text end
    local words = {}
    for w in string.gfind(pfUI.lang.Tr(text), "%S+") do table.insert(words, w) end
    for n = table.getn(words) - 1, 1, -1 do
      local cut = table.concat(words, " ", 1, n)
      cut = string.gsub(cut, "[,;:%.%-]+$", "") .. "..."
      fs:SetText(cut)
      if (fs:GetStringWidth() or 0) <= room then return cut end
    end
    return fs:GetText()
  end

  -- The page tabs (the open section's pages) and Find at their right.
  function O:BuildTabs(f)
    local row = CreateFrame("Frame", nil, f)
    row:SetPoint("TOPLEFT", f, "TOPLEFT", NAV_W + 32 + PadL(), -TAB_TOP)
    -- (8 Nov 2026) the whole width: Find moved up into the header
    row:SetWidth(WIDTH - NAV_W - 32 - EDGE_R - PadL())
    row:SetHeight(24)
    self.tabRow = row
    local line = W.Fill(f, K.accent, .45, "ARTWORK")
    line:SetHeight(1)
    -- (22 Dec 2026) from the cards' left edge to their right edge, and Find ends there too
    line:SetPoint("TOPLEFT", row, "BOTTOMLEFT", 0, 0)
    line:SetPoint("RIGHT", f, "RIGHT", -EDGE_R, 0)
    self.tabLine = line

    -- find a setting
    local find = W.EditBox(f, 144, "pfOctoQuickFind") -- (230 less the Simple / All button, 12 Dec 2026)
    find:SetPoint("TOPRIGHT", f, "TOPRIGHT", -EDGE_R, -22)
    local hint = W.Font(find:CreateFontString(nil, "OVERLAY"), 11, K.dim[1], K.dim[2], K.dim[3])
    hint:SetPoint("LEFT", find, "LEFT", 7, 0)
    hint:SetText("Find a setting")
    local function Hint() if find.typing or (find:GetText() or "") ~= "" then hint:Hide() else hint:Show() end end
    -- (22 Dec 2026) the list of settings is read when the box is clicked, so the first letters cost nothing
    find.OnFocus = function(on)
      Hint()
      if on then O:SearchReady() O:SearchPage() end
    end
    find:SetScript("OnHide", function() O.FreeSearch() end)
    find:SetScript("OnEscapePressed", function()
      this:SetText("")
      this:ClearFocus()
    end)
    find:SetScript("OnEnterPressed", function()
      this:ClearFocus()
      local r = O.results
      if r and r[1] then O:Reveal(r[1]) end
    end)
    find:SetScript("OnTextChanged", function()
      Hint()
      O:Search(this:GetText())
    end)
    QuickTip(find, "Find a setting", "Type a word (\"font\", \"crit\", \"castbar\"): every setting that mentions it is "
      .. "listed. Click one to go straight to it. Enter goes to the first.")
    self.quickFind = find
    -- (12 Dec 2026, user: "we are going to start simplifying the whole addon") Simple / All: Simple hides the
    -- extra cards on every page; Find a setting still finds them (and switches to All when one is picked)
    -- (22 Dec 2026) an on / off switch: the button said "All options" while they showed, which read as "click for all"
    local simple = W.CheckPill(f)
    simple:SetPoint("RIGHT", find, "LEFT", -16, 0)
    local sl = W.Font(f:CreateFontString(nil, "OVERLAY"), 11, K.dim[1], K.dim[2], K.dim[3])
    sl:SetPoint("RIGHT", simple, "LEFT", -7, 0)
    sl:SetText("All options")
    local function SimplePaint() simple:SetChecked(not W.IsSimple() and 1 or nil) end
    simple:SetScript("OnClick", function()
      W.SetSimple(not W.IsSimple())
      SimplePaint()
    end)
    W.onSimple = function()
      SimplePaint()
      local grp = O.groupOf and O.current and O.groupOf[O.current]
      if grp then O:LayoutTabs(grp) end
    end
    SimplePaint()
    QuickTip(simple, "All options", "On: every setting. Off: only the settings most people change. "
      .. "Nothing is lost either way - hidden settings keep working, and Find a setting still finds them.")
    self.simpleButton = simple
    -- (19 Nov 2026, user: "text goes behind search bar i notice this on a few pages stop this") the section's
    -- line under the big title stops before Find: one line, cut with "..." when longer, the whole text on hover
    local v = f.version
    if v then
      local room = WIDTH - (NAV_W + 32) - EDGE_R - 230 - 16 - PadL()
      v:SetWidth(room)
      v:SetHeight(16)
      v:SetJustifyH("LEFT")
      if v.SetNonSpaceWrap then v:SetNonSpaceWrap(false) end
      self.subRoom = room
      local hot = CreateFrame("Frame", nil, f)
      hot:SetAllPoints(v)
      hot:EnableMouse(true)
      hot:SetScript("OnEnter", function()
        local t = v.fullText
        if not t or t == "" or t == v:GetText() then return end
        GameTooltip:SetOwner(this, "ANCHOR_BOTTOMLEFT")
        GameTooltip:SetText(t, 1, 1, 1, 1, 1)
        GameTooltip:Show()
      end)
      hot:SetScript("OnLeave", function() GameTooltip:Hide() end)
    end
  end

  -- Lays out the open section's tabs, a new line when one runs out of room.
  -- Returns the height they take.
  function O:LayoutTabs(grp)
    local row = self.tabRow
    if not row then return 24 end
    for _, other in ipairs(self.groups or {}) do
      if other ~= grp then for _, b in ipairs(other.buttons) do b:Hide() end end
    end
    local x, line, width = 0, 0, row:GetWidth() or 600
    -- (8 Nov 2026) one row: the words step down (15 -> 12 px, less padding)
    -- until every tab fits; only past that does a second row start
    -- (20 Nov 2026, user: threat "inside meters tab with then a big option inside for threat that toggles") a section
    -- can hold two sets of tabs (O.TABSIDE[key] = side): only the open page's set shows, the page's own switch
    -- flips between them
    local list = {}
    local side = O.TABSIDE and O.TABSIDE[self.current or ""]
    for _, b in ipairs(grp and grp.buttons or {}) do
      local bs = O.TABSIDE and O.TABSIDE[b.key or ""]
      -- (12 Dec 2026) Simple: pages that are only extras (W.SIMPLE_EXTRA_PAGES) leave the tabs, unless open now
      -- (21 Dec 2026) and pfUI's own old pages in Settings: 16 tabs on three lines (Find a setting still finds them)
      local old = grp.name == "Settings" and string.sub(b.key or "", 1, 2) == "l:"
      local extra = W.IsSimple() and (old or W.SIMPLE_EXTRA_PAGES[string.gsub(b.key or "", "^o:", "")]) and b.key ~= self.current
      -- (1 Jan 2027) a room of pages behind one tab (O.TABROOM[key] = room; a door, O.TABDOOR, shows on both sides)
      local away = O.TABROOM and O.TABROOM[b.key or ""] ~= O.TABROOM[self.current or ""] and not O.TABDOOR[b.key or ""]
      if (side and bs and bs ~= side) or extra or away then b:Hide() else table.insert(list, b) end
    end
    -- (21 Dec 2026) one page = no tab: the title right above says it already (Home)
    if table.getn(list) == 1 then
      list[1]:Hide()
      row:SetHeight(1)
      return 1
    end
    local size, pad = 15, 30
    for _, try in ipairs({ { 15, 30 }, { 14, 24 }, { 13, 20 }, { 12, 16 }, { 12, 10 } }) do
      size, pad = try[1], try[2]
      local total = 0
      for _, b in ipairs(list) do
        W.Font(b.text, size)
        total = total + math.max(48, math.floor((b.text:GetStringWidth() or 60) + pad)) + 6
      end
      if total - 6 <= width then break end
    end
    for _, b in ipairs(list) do
      local w = math.max(48, math.floor((b.text:GetStringWidth() or 60) + pad))
      if x > 0 and x + w > width then x, line = 0, line + 1 end
      b:ClearAllPoints()
      b:SetPoint("TOPLEFT", row, "TOPLEFT", x, -line * 34)
      b:SetWidth(w)
      b:Show()
      x = x + w + 6
    end
    local h = line * 34 + 30
    row:SetHeight(h)
    return h
  end

  -- The footer: Reload UI, Background, language; Close on the right.
  function O:BuildFooter(f)
    -- (10 Dec 2026) on the picture's bottom bar, places in its pixels: Reload UI, Move Frames, Add-ons | Background,
    -- Language | Save Layout, Close
    local bar = CreateFrame("Frame", nil, f)
    bar:SetAllPoints(X.art)
    bar:SetFrameLevel(X.art:GetFrameLevel() + 2)
    self.quick = bar
    local FY = 962

    -- Reload UI: gold while a change waits for a reload
    local rl = W.Button(bar, "Reload UI", 120, 26)
    X.Button(rl, 90)
    X.Spot(rl, 61, FY, "LEFT")
    rl:SetScript("OnClick", function() ReloadUI() end)
    QuickTip(rl, "Reload UI", "Reloads the interface. Turns gold when a change you made only takes effect after a reload.")
    local watch = CreateFrame("Frame", nil, bar)
    watch:SetScript("OnUpdate", function()
      if (this.at or 0) > GetTime() then return end
      this.at = GetTime() + .5
      local need = g.settingChanged and true or false
      if need ~= rl.need then
        rl.need = need
        if need then rl.label:SetTextColor(1, .82, .2) else rl.label:SetTextColor(1, .95, .86) end
        rl.lit:SetAlpha(need and .9 or 0)
      end
    end)
    -- a golden light behind it while a change waits
    rl.lit = rl:CreateTexture(nil, "ARTWORK")
    rl.lit:SetTexture(X.PATH .. "glow")
    rl.lit:SetBlendMode("ADD")
    rl.lit:SetVertexColor(1, .65, .15, 1)
    rl.lit:SetAllPoints(rl)
    rl.lit:SetAlpha(0)
    self.reload = rl

    local mv = W.Button(bar, T["Move Frames"], 100, 26)
    X.Button(mv, 92)
    X.Spot(mv, 157, FY, "LEFT")
    mv:SetScript("OnClick", function() GameTooltip:Hide() O.MoveFrames() end)
    QuickTip(mv, "Move Frames", "Every frame gets a box you can drag. Boxes snap to each other and to the grid. "
      .. "Alt-click two boxes to give the second the first one's size; right-click a box for its options.")
    local ad = W.Button(bar, T["Add-ons"] or "Add-ons", 100, 26)
    X.Button(ad, 90)
    X.Spot(ad, 255, FY, "LEFT")
    ad:SetScript("OnClick", function() GameTooltip:Hide() O:OpenGroup("Add-ons") end)
    QuickTip(ad, "Add-ons", "How UpsiUI dresses other add-ons, and which of its own parts are on.")
    self.moveButton, self.addonsButton = mv, ad

    -- background opacity of this window
    local bl = W.Font(bar:CreateFontString(nil, "OVERLAY"), 12, K.dim[1], K.dim[2], K.dim[3])
    X.Spot(bl, 385 + X.EX / 2, FY, "LEFT")
    bl:SetText("Background")
    local s = W.SliderBar(bar, 90, "pfOctoQuickAlpha")
    X.Slider(s)
    s:SetPoint("LEFT", bl, "RIGHT", 10, 0)
    s:SetMinMaxValues(0.3, 1)
    s:SetValueStep(0.05)
    local sv = W.Font(bar:CreateFontString(nil, "OVERLAY"), 11, K.accent[1], K.accent[2], K.accent[3])
    sv:SetPoint("LEFT", s, "RIGHT", 8, 0)
    s:SetScript("OnValueChanged", function()
      if this.loading then return end
      B.Store().alpha = math.floor(this:GetValue() * 20 + 0.5) / 20
      sv:SetText(math.floor(B.Store().alpha * 100 + 0.5) .. "%")
      W.SliderPaint(this)
      O:ApplyAlpha()
    end)
    QuickTip(s, "Background", "How solid this window's background is: lower to see the game through it.")
    self.quickAlpha, self.quickAlphaText = s, sv

    -- the language: its flag and name; a click lists the others (4 Nov 2026,
    -- user: "flags ... linked to languages quick easy")
    local lang = W.Button(bar, "", 130, 22)
    local ll = W.Font(bar:CreateFontString(nil, "OVERLAY"), 12, K.dim[1], K.dim[2], K.dim[3])
    ll:SetPoint("RIGHT", lang, "LEFT", -8, 0)
    ll:SetText("Language:")
    X.Spot(lang, 640 + X.EX / 2, FY, "LEFT")
    lang.flag = lang:CreateTexture(nil, "ARTWORK")
    lang.flag:SetWidth(22)
    lang.flag:SetHeight(14)
    lang.flag:SetPoint("LEFT", lang, "LEFT", 6, 0)
    lang.flag:SetTexCoord(0, 1, 0, .625)
    lang.label:ClearAllPoints()
    lang.label:SetPoint("LEFT", lang.flag, "RIGHT", 7, 0)
    lang.label:SetPoint("RIGHT", lang, "RIGHT", -18, 0)
    lang.label:SetJustifyH("LEFT")
    local arrow = W.Arrow(lang, 8, "down", W.ROLE.pick)
    arrow:SetPoint("RIGHT", lang, "RIGHT", -7, 0)
    local opts = {}
    for _, l in ipairs(O.LANGS) do table.insert(opts, { key = l[1], label = l[2] }) end
    table.insert(opts, { key = "what", label = "What to translate..." })
    lang:SetScript("OnClick", function()
      GameTooltip:Hide()
      if not lang.menu then lang.menu = W.Menu(lang, opts, 170, function(k)
        if k == "what" then O:Open("stgeneral") else O.SetLanguage(k) end
      end) end
      local open = lang.menu:IsShown()
      W.CloseMenus()
      if not open then lang.menu:Show() end
    end)
    QuickTip(lang, "Language", "UpsiUI's language. Picking another one reloads the interface.")
    self.langButton = lang
    O.PaintFlags()

    local close = W.Button(bar, "Close", 120, 26)
    X.Button(close, 80)
    X.Spot(close, 866 + X.EX, FY, "LEFT")
    close:SetScript("OnClick", function() g:Hide() end)
    QuickTip(close, "Close", "Escape closes it too. If a change needs a reload, you are asked.")

    -- Save Layout: everything as it is now kept in the UI layout you are in (octo-layouts.lua)
    local sl = W.Button(bar, "Save Layout", 100, 26)
    X.Button(sl, 92)
    X.Spot(sl, 768 + X.EX, FY, "LEFT")
    sl:SetScript("OnClick", function()
      GameTooltip:Hide()
      local L = pfUI.layouts
      if not L or not L.SaveCurrent then return end
      L.SaveCurrent()
      this.label:SetText("Saved!")
      this.back = GetTime() + 1.5
      this:SetScript("OnUpdate", function()
        if GetTime() < this.back then return end
        this:SetScript("OnUpdate", nil)
        this.label:SetText("Save Layout")
      end)
    end)
    QuickTip(sl, "Save Layout", "Keeps your whole screen as it is now in the UI layout you are in (UI layouts page: Normal, Raid, PvP and your own).")
    self.saveButton = sl
  end

  function O:RefreshQuick()
    if not self.quick then return end
    local a = B.Store().alpha or 0.95
    self.quickAlpha.loading = true
    self.quickAlpha:SetValue(a)
    self.quickAlpha.loading = nil
    W.SliderPaint(self.quickAlpha)
    self.quickAlphaText:SetText(math.floor(a * 100 + 0.5) .. "%")
    if self.winScale then
      local s = math.min(O.MaxScale(), tonumber(B.Store().winscale) or (self.frame and self.frame:GetScale()) or 1)
      self.winScale.loading = true
      self.winScale:SetMinMaxValues(.4, O.MaxScale())
      self.winScale:SetValue(s)
      self.winScale.loading = nil
      W.SliderPaint(self.winScale)
      self.winScaleText:SetText(math.floor(s * 100 + .5) .. "%")
    end
  end

  -- The window's and its panels' backgrounds follow the Background slider.
  function O:ApplyAlpha()
    if not self.frame then return end
    local a = B.Store().alpha or 0.95
    -- (8 Nov 2026) header, sidebar and footer = the window's one tone; the
    -- page is a darker well
    local bd = self.frame.backdrop or self.frame
    bd:SetBackdropColor(0, 0, 0, 0)
    bd:SetBackdropBorderColor(0, 0, 0, 0)
    X.bg:SetAlpha(a)
    self.navFrame:SetBackdropColor(0, 0, 0, 0)
    self.navFrame:SetBackdropBorderColor(0, 0, 0, 0)
    self.content:SetBackdropColor(0, 0, 0, 0)
    self.content:SetBackdropBorderColor(0, 0, 0, 0)
  end

  -- ---------------------------------------------------------------- topic list

  -- One topic = a text tab over the page (8 Nov 2026; they used to unfold
  -- under their section in the sidebar): grey words, the picked one white
  -- with an accent line under it. O:LayoutTabs places them.
  -- (8 Nov 2026) Tabs, second go. User first: they "don't stand out", so they
  -- became lit buttons; then, with EllesmereUI's window: "look how it shows
  -- things are selected with an underline". Now big plain words (15 px) on
  -- the header's tone: grey, the open one white with a thick accent line
  -- under its words that sits on the header's accent line.
  local TAB_H = 30
  local function NavButton(label, indent)
    local b = CreateFrame("Button", nil, O.tabRow or O.navFrame)
    b:SetHeight(TAB_H)
    b.tab = true
    b.sel = W.Fill(b, K.accent, 0, "BACKGROUND")
    b.sel:SetAllPoints(b)
    b.sel:Hide()
    b.bar = W.Fill(b, K.accent, 1, "OVERLAY")
    b.bar:SetHeight(3)
    b.bar:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", 8, 0)
    b.bar:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -8, 0)
    b.bar:Hide()
    local hl = W.Fill(b, K.accent, 0.08, "HIGHLIGHT")
    hl:SetAllPoints(b)
    b.text = W.Font(b:CreateFontString(nil, "OVERLAY"), 15, .68, .69, .73)
    b.text:SetPoint("CENTER", b, "CENTER", 0, 2)
    b.text:SetText(label)
    b.indent = indent
    b:Hide()
    return b
  end

  local function NavMark(b, on)
    if on then
      b.sel:Show()
      b.bar:Show()
      b.text:SetTextColor(1, 1, 1)
    else
      b.sel:Hide()
      b.bar:Hide()
      b.text:SetTextColor(b.tab and .68 or K.dim[1], b.tab and .69 or K.dim[2], b.tab and .73 or K.dim[3])
    end
  end

  -- A picture for each section (user, 20 Oct 2026: "use actual picture and
  -- logos of spells"), from the game's icons; every name checked against
  -- the client's MPQ file lists. Keyed by the section name, lower case,
  -- letters only.
  local ICON = "Interface\\Icons\\"
  O.ICONS = {
    bigwigs = "INV_Misc_Head_Dragon_01", combattext = "Spell_Fire_FlameBolt", settings = "INV_Misc_Gear_01", unitframes = "INV_Misc_Head_Human_01",
    bagsbank = "INV_Misc_Bag_08", bags = "INV_Misc_Bag_08", loot = "INV_Misc_Coin_01", minimap = "INV_Misc_Map_01",
    buffs = "Spell_Holy_WordFortitude", actionbar = "Ability_DualWield", panel = "INV_Misc_Note_01",
    xpbar = "INV_Misc_Book_11", tooltip = "INV_Letter_15", castbar = "Spell_Nature_Lightning",
    chat = "INV_Scroll_03", nameplates = "Ability_Hunter_SniperShot", meters = "Ability_Marksmanship",
    thirdparty = "INV_Gizmo_01", components = "Trade_Engineering", about = "INV_Misc_QuestionMark",
    skins = "INV_Misc_Orb_01", threat = "Ability_Warrior_DefensiveStance", uilayouts = "INV_Misc_Map_01",
    actionbars = "Ability_DualWield", chatpanels = "INV_Scroll_03", minimapbuffs = "INV_Misc_Map_01",
    bagsloot = "INV_Misc_Bag_08", addons = "INV_Gizmo_01", swingtimer = "INV_Sword_04", dottracker = "Spell_Shadow_AbominationExplosion", gear = "INV_Chest_Plate06", weirdutils = "Ability_Hunter_MarkedForDeath", autoloot = "INV_Misc_Bag_10_Blue", qualityoflife = "INV_Misc_PocketWatch_01", questing = "INV_Misc_Book_08", artextras = "INV_Misc_Gem_Variety_01", combat = "Spell_Fire_FlameBolt", art = "INV_Misc_Gem_Variety_01", octoprocs = "Spell_Holy_PowerInfusion",
  }
  function O.IconFor(name)
    local k = string.gsub(string.lower(name or ""), "[^%a]", "")
    return ICON .. (O.ICONS[k] or "INV_Misc_Rune_01")
  end

  -- A section header that folds its topics open or shut (one open at a time).
  -- A section without topics (a pfUI category with one page) opens its page.
  -- (8 Nov 2026) No folding any more: a click opens the section (its pages are
  -- the tabs over the page); the open one has a wash and an accent edge.
  local function NavHeader(label, single)
    local h = CreateFrame("Button", nil, O.navFrame)
    h:SetHeight(24)
    h.icon = W.Arrow(h, 9, "right")
    h.icon:SetPoint("RIGHT", h, "RIGHT", -6, 0)
    h.icon:Hide()
    h.bar = W.Fill(h, K.accent, 1, "BORDER")
    h.bar:SetWidth(2)
    h.bar:SetPoint("TOPLEFT", h, "TOPLEFT", 0, 0)
    h.bar:SetPoint("BOTTOMLEFT", h, "BOTTOMLEFT", 0, 0)
    h.bar:Hide()
    h.pic = h:CreateTexture(nil, "ARTWORK")
    h.pic:SetTexture(O.IconFor(label))
    h.pic:SetTexCoord(.08, .92, .08, .92)
    h.pic:SetWidth(18)
    h.pic:SetHeight(18)
    h.pic:SetPoint("LEFT", h, "LEFT", 14, 0)
    -- (8 Nov 2026, user: the item icons "look childish") the sections are plain
    -- text under their headings; the picture stays only for the page's own use
    h.pic:Hide()
    h.sel = W.Fill(h, { .55, .07, .07 }, .75, "BACKGROUND")
    h.sel:SetAllPoints(h)
    h.sel:Hide()
    local hl = W.Fill(h, { 1, 1, 1 }, 0.04, "HIGHLIGHT")
    hl:SetAllPoints(h)
    h.text = W.Font(h:CreateFontString(nil, "OVERLAY"), 13, O.NavColor(label))
    h.label = label
    h.text:SetPoint("LEFT", h, "LEFT", 16, 0)
    h.text:SetPoint("RIGHT", h, "RIGHT", -26, 0)
    h.text:SetJustifyH("LEFT")
    h.text:SetText(label)
    h:EnableMouseWheel(true)
    h:SetScript("OnMouseWheel", O.navFrame:GetScript("OnMouseWheel"))
    -- (29 Oct 2026) About flashes NEW while a newer pfUI Octo was seen
    if label == "About" then
      local new = W.Font(h:CreateFontString(nil, "OVERLAY"), 11, 1, .82, .25)
      new:SetPoint("RIGHT", h, "RIGHT", -6, 0)
      new:SetText("NEW")
      new:Hide()
      h.newMark = new
      local tick = CreateFrame("Frame", nil, h)
      tick:SetScript("OnUpdate", function()
        -- (3 Dec 2026, Rag's performance report) 20 times a second is enough for the pulse
        if (this.at or 0) > GetTime() then return end
        this.at = GetTime() + .05
        local newer = pfUI.octoUpdate and pfUI.octoUpdate.Newer()
        if not newer then new:Hide() return end
        new:Show()
        new:SetAlpha(pfUI.octonew and pfUI.octonew.Calm() and 1 or .35 + .65 * math.abs(math.sin(GetTime() * 3)))
      end)
    end
    return h
  end

  -- pfUI's categories and pages, in their order: key "l:<category>" or
  -- "l:<category>/<page>"; O.legacy[key] = { cat = button, page = button }
  -- (20 Dec 2026, Antimuggles' video, Spanish) a section goes by its English name everywhere - power dots, the strip at
  -- the top (Chat: Old / New), headings, subtitles are all kept under it - and is only shown translated. It used to
  -- carry the translated name: in every other language the strip was gone, half the sections sat under "More", and
  -- "Settings" was there twice. O.En: the English name of a section or pfUI category, from either.
  local english
  function O.En(name)
    if not english then
      english = {}
      local ours = {}
      for _, sec in ipairs(O.octo) do ours[sec[1]] = true end
      for _, n in ipairs(O.NAV) do
        for _, src in ipairs(n[2]) do
          local t = T[src]
          -- (two names, one translation - Chinese "Bags" and "Bags & Bank": the one that is pfUI's own category)
          if t and (not english[t] or ours[english[t]]) then english[t] = src end
        end
        local t = T[n[1]]
        if t and not english[t] then english[t] = n[1] end
      end
      -- (an English name always means itself, also where it is another one's translation)
      for _, n in ipairs(O.NAV) do
        english[n[1]] = n[1]
        for _, src in ipairs(n[2]) do english[src] = src end
      end
    end
    return name and english[name] or name
  end
  function O.ResetEn() english = nil end -- (tests change the language)

  local function LegacyList()
    local out = {}
    for _, cat in ipairs(g.frames.order or {}) do
      local name = cat.text and cat.text:GetText()
      -- (22 Dec 2026) one that an Octo section took over is put away too: it stood over the page, now that this list is
      -- made once, after every section has come
      if name and name ~= SEARCH and cat:GetParent() ~= hidden then
        cat:SetParent(hidden)
        for _, child in ipairs(cat.children or {}) do child:SetParent(hidden) end
      end
      if name and name ~= SEARCH and not O.replaced[name] and not O.replaced[O.En(name)] then
        local entry = { name = name, en = O.En(name), cat = cat, pages = {} }
        for _, child in ipairs(cat.children or {}) do
          table.insert(entry.pages, { name = child.text:GetText(), btn = child })
        end
        table.insert(out, entry)
      end
    end
    return out
  end

  -- (re)builds the topic list: Octo sections first, then pfUI's categories
  function O:BuildNav()
    if not self.navFrame then return end
    for _, it in ipairs(rawget(self, "navItems") or {}) do it:Hide() end
    self.navItems, self.groups, self.nav, self.groupOf, self.legacy = {}, {}, {}, {}, {}

    local function Group(name, single)
      local grp = { header = NavHeader(name, single), buttons = {}, name = name, top = O.TOPENTRY[name] }
      grp.header.group = grp
      table.insert(self.navItems, grp.header)
      table.insert(self.groups, grp)
      return grp
    end
    local function Topic(grp, key, label)
      local b = NavButton(label, 12)
      b.key = key
      b:SetScript("OnClick", function() O:Select(this.key) end)
      table.insert(grp.buttons, b)
      table.insert(self.navItems, b)
      self.nav[key] = b
      self.groupOf[key] = grp
    end

    -- every source (an Octo section or a pfUI category) by name
    local sources, order = {}, {}
    for _, sec in ipairs(self.octo) do
      sources[sec[1]] = { octo = sec }
      table.insert(order, sec[1])
    end
    for _, e in ipairs(LegacyList()) do
      -- pfUI's own children are hidden away; gui.lua keeps driving them
      e.cat:SetParent(hidden)
      for _, pg in ipairs(e.pages) do pg.btn:SetParent(hidden) end
      -- (8 Nov 2026) an Octo section and a pfUI category of the same name
      -- ("Settings") are one section with both sets of pages: the category
      -- used to replace the Octo pages, so "Scale, profiles and look" had no
      -- topic - opened from Profiles it showed with an empty header and tabs
      if sources[e.en] then
        sources[e.en].legacy = e
      else
        sources[e.en] = { legacy = e }
        table.insert(order, e.en)
      end
    end

    -- the sections in O.NAV's order (user, 22 Oct 2026: "reorder them in order
    -- of importance", grouped); anything not named there follows in its own order
    local plan, used = {}, {}
    for _, n in ipairs(O.NAV) do
      local list = {}
      for _, src in ipairs(n[2]) do
        local name = src
        if sources[name] and not used[name] then table.insert(list, name) used[name] = true end
      end
      if table.getn(list) > 0 then table.insert(plan, { n[1], list }) end
    end
    for _, name in ipairs(order) do
      if not used[name] then table.insert(plan, { name, { name } }) end
    end

    -- a section opens on the page last seen in it, else its first
    local function Opener(grp)
      grp.header:SetScript("OnClick", function()
        local gr = this.group
        local key = gr.lastKey and O.nav[gr.lastKey] and gr.lastKey or (gr.buttons[1] and gr.buttons[1].key)
        if key then O:Select(key) end
      end)
    end

    for _, sec in ipairs(plan) do
      local title, list = sec[1], sec[2]
      local only = sources[list[1]]
      if table.getn(list) == 1 and only.legacy and not only.octo and table.getn(only.legacy.pages) == 0 then
        -- one pfUI category without pages: the header is the topic
        local e = only.legacy
        local grp = Group(title, true)
        local key = "l:" .. e.name
        self.legacy[key] = { cat = e.cat }
        self.nav[key] = grp.header
        self.groupOf[key] = grp
        grp.single = key
        grp.header.key = key
        grp.header:SetScript("OnClick", function() O:Select(this.key) end)
      else
        local grp = Group(title)
        local merged = table.getn(list) > 1
        for _, name in ipairs(list) do
          local s = sources[name]
          if s.octo then
            for _, pg in ipairs(s.octo[2]) do Topic(grp, "o:" .. pg[1], pg[2]) end
          end
          if s.legacy then
            local e = s.legacy
            if table.getn(e.pages) == 0 then
              local key = "l:" .. e.name
              self.legacy[key] = { cat = e.cat }
              Topic(grp, key, e.name)
            end
            for _, pg in ipairs(e.pages) do
              local key = "l:" .. e.name .. "/" .. pg.name
              self.legacy[key] = { cat = e.cat, page = pg.btn }
              -- pages of several categories in one section say whose they are
              -- (not their own section's again: "General" in Settings, not "Settings: General")
              Topic(grp, key, merged and e.en ~= title and (e.name .. ": " .. pg.name) or pg.name)
            end
          end
        end
        Opener(grp)
      end
    end

    -- the small headings: each above the first section it holds
    local headOf, lastHead = {}, nil
    for _, hg in ipairs(O.NAVGROUPS) do
      for _, n in ipairs(hg[2]) do headOf[n] = hg[1] end
      lastHead = hg[1]
    end
    local seen = {}
    for _, grp in ipairs(self.groups) do
      local hname = headOf[grp.name] or lastHead
      if hname and not seen[hname] and not grp.top then
        seen[hname] = true
        local hf = CreateFrame("Frame", nil, self.navFrame)
        hf:SetHeight(20)
        -- (8 Nov 2026, user: "headers for each section") clear headings in the
        -- accent colour, the sections' words indented under them
        -- (16 Nov 2026, user: "stuff just blends in") small capitals in the accent colour with a thin line
        -- running to the edge, so each group reads as its own block
        -- (22 Dec 2026, user: "the titles should be better to see") a square strip as wide as the rows under it, an
        -- accent edge, and the heading in the bright title colour; it was 11 px on the bare panel with a thin line
        hf.back = W.Fill(hf, K.accent, .2, "BACKGROUND")
        hf.back:SetAllPoints(hf)
        hf.edge = W.Fill(hf, K.accent, 1, "BORDER")
        hf.edge:SetWidth(2)
        hf.edge:SetPoint("TOPLEFT", hf, "TOPLEFT", 0, 0)
        hf.edge:SetPoint("BOTTOMLEFT", hf, "BOTTOMLEFT", 0, 0)
        hf.text = W.Font(hf:CreateFontString(nil, "OVERLAY"), 13, K.title[1], K.title[2], K.title[3])
        hf.text:SetPoint("LEFT", hf, "LEFT", 9, 0)
        hf.text:SetText(string.upper(hname))
        hf:EnableMouseWheel(true)
        hf:SetScript("OnMouseWheel", self.navFrame:GetScript("OnMouseWheel"))
        grp.headFrame = hf
        table.insert(self.navItems, hf)
      end
    end
    self.navCount = self:CountLegacy()
    self:LayoutNav()
  end

  -- The power dot of a section (made the first time its section is laid out
  -- with something to switch): green = pfUI Octo's, red = the game's / off.
  function O:PowerParts(grp)
    local BZ = pfUI.blizz
    local ids = BZ and BZ.GROUPS and BZ.GROUPS[grp.name]
    if ids and BZ.S then
      local out = {}
      for _, id in ipairs(ids) do if BZ.S[id] then table.insert(out, id) end end
      if table.getn(out) > 0 then return out end
    end
  end
  function O:PowerOn(grp)
    local ids = self:PowerParts(grp)
    if ids then
      for _, id in ipairs(ids) do if not pfUI.blizz.Shown(id) then return true end end
      return false
    end
    local m = O.POWERMOD[grp.name]
    if m then return O.ModuleSwitch(m[1], m[2])[1]() and true or false end
    local c = O.POWERCUSTOM[grp.name]
    if c then return c[1]() and true or false end
  end
  function O:PaintPower()
    for _, grp in ipairs(self.groups or {}) do
      local d = grp.power
      if d then
        local on = self:PowerOn(grp)
        local col = W.ROLE[on and "on" or "off"]
        -- (21 Dec 2026) thirty green signs down the list said nothing: a section that is on shows its sign while the
        -- mouse is on its row, one that is off keeps a red one
        d.dot:SetVertexColor(col[1], col[2], col[3], (not on or grp.over) and 1 or 0)
        local h = grp.header
        if not (h.sel and h.sel:IsShown()) then h.text:SetTextColor(O.NavColor(h.label or grp.name, not on)) end
      end
    end
  end
  -- the row (or its sign) under the mouse
  function O:RowOver(grp, on)
    grp.over = on
    self:PaintPower()
  end
  function O:PowerFor(grp)
    if grp.power or not (self:PowerParts(grp) or O.POWERMOD[grp.name] or O.POWERCUSTOM[grp.name]) then return end
    local h = grp.header
    local d = CreateFrame("Button", nil, h)
    d:SetWidth(18)
    d:SetHeight(18)
    d:SetPoint("RIGHT", h, "RIGHT", -3, 0)
    d:SetFrameLevel(h:GetFrameLevel() + 2)
    -- (8 Nov 2026) a power glyph of our own (img\octo\icons\power), green on / red off
    d.dot = d:CreateTexture(nil, "OVERLAY")
    d.dot:SetTexture(pfUI_DIR .. "img\\octo\\icons\\power")
    d.dot:SetWidth(14)
    d.dot:SetHeight(14)
    d.dot:SetPoint("CENTER", d, "CENTER", 0, 0)
    d.grp = grp
    d:SetScript("OnClick", function()
      local gr = this.grp
      local ids = O:PowerParts(gr)
      local on = O:PowerOn(gr)
      if ids then
        local BZ = pfUI.blizz
        for _, id in ipairs(ids) do (BZ.Pick or BZ.Set)(id, on and "blizz" or "octo", on) end
        O:PaintSwap()
      else
        local m, c = O.POWERMOD[gr.name], O.POWERCUSTOM[gr.name]
        if m then O.ModuleSwitch(m[1], m[2])[2](not on) elseif c then c[2](not on) end
        O:PaintTags()
      end
      O:PaintPower()
      if MouseIsOver(this) then this:GetScript("OnEnter")() end
    end)
    if not h.octoOver then
      h.octoOver = true
      local enter, leave = h:GetScript("OnEnter"), h:GetScript("OnLeave")
      h:SetScript("OnEnter", function() if enter then enter() end O:RowOver(grp, true) end)
      h:SetScript("OnLeave", function() if leave then leave() end O:RowOver(grp, nil) end)
    end
    d:SetScript("OnEnter", function()
      local gr = this.grp
      O:RowOver(gr, true)
      local on = O:PowerOn(gr)
      GameTooltip:SetOwner(this, "ANCHOR_RIGHT")
      GameTooltip:AddLine((T[gr.name] or gr.name) .. ": " .. (on and "|cff40d966on|r" or "|cfff24d4doff|r"), K.title[1], K.title[2], K.title[3])
      if O:PowerParts(gr) then
        GameTooltip:AddLine(on and "Click: the game's own frames for this whole section, at once (click again for UpsiUI's)."
          or "Click: UpsiUI's frames again for this whole section, at once.", 1, 1, 1, 1)
      else
        GameTooltip:AddLine("Click to switch it " .. (on and "off" or "on") .. " (takes a reload: the options window offers it when you close it).", 1, 1, 1, 1)
        local t = gr.name == "BigWigs" and O.BigWigsTag()
        if t == "not installed" then GameTooltip:AddLine("BigWigs is not installed: get it from the OctoLauncher or the BigWigs page.", 1, .4, .4, 1)
        elseif t == "new version" then GameTooltip:AddLine("Your BigWigs is old: update it (BigWigs page).", 1, .4, .4, 1)
        elseif t == "new raid vis" then GameTooltip:AddLine("Raid visuals need DucielPerf: install it (BigWigs page).", 1, .4, .4, 1) end
        local tips = O.TAGTIPS[gr.name]
        local line = tips and tips[O.TAGS[gr.name]() or ""]
        if line then GameTooltip:AddLine(line, 1, .4, .4, 1) end
      end
      GameTooltip:Show()
    end)
    d:SetScript("OnLeave", function() O:RowOver(this.grp, nil) GameTooltip:Hide() end)
    grp.power = d
    -- (5 Dec 2026) BigWigs: a short red word left of the power button when it is missing or out of date
    if O.TAGS[grp.name] then
      grp.tag = W.Font(h:CreateFontString(nil, "OVERLAY"), 10, 1, .3, .3)
      grp.tag:SetPoint("RIGHT", d, "LEFT", -2, 0)
      grp.tag:SetJustifyH("RIGHT")
    end
    self:PaintTags()
    self:PaintPower()
  end
  function O:PaintTags()
    for _, grp in ipairs(self.groups or {}) do
      if grp.tag then
        local ok, t = pcall(O.TAGS[grp.name])
        t = ok and t or nil
        grp.tag:SetText(t or "")
        -- the name gives way to the tag
        if grp.header and grp.header.text then
          grp.header.text:SetPoint("RIGHT", grp.header, "RIGHT", t and -(30 + (grp.tag:GetStringWidth() or 60)) or -26, 0)
        end
      end
    end
  end

  -- pfUI's categories and pages (the list is rebuilt when this changes)
  function O:CountLegacy()
    local n = 0
    for _, cat in ipairs(g.frames.order or {}) do
      n = n + 1 + table.getn(cat.children or {})
    end
    return n
  end

  -- Stacks the section list under the sidebar's top (a small heading above
  -- each group of sections), scrolled by the mouse wheel when it is taller
  -- than the column. The pages are tabs over the page, not rows here.
  function O:LayoutNav()
    local nav = self.navFrame
    -- (8 Nov 2026, user: "should not need scrolling ... ALL SHOULD SHOW
    -- ALWAYS") the rows shrink to whatever height the sidebar has
    -- (the same day, user screenshot: rows at their smallest, the list still
    -- scrolled, half the column empty - the client reported the sidebar far
    -- shorter than it is.) The sidebar is the window minus 12 px top and
    -- bottom, and the window's height is set by us: measure from that.
    local known = (self.frame and self.frame:GetHeight() or HEIGHT) - 34
    if known < 300 then known = HEIGHT - 34 end
    local fit = known
    local n, m = 0, 0
    for _, grp in ipairs(self.groups) do
      if grp.top then grp.header:Hide() else n = n + 1 end
      if grp.headFrame then m = m + 1 end
    end
    -- (22 Dec 2026, user: "make this row better ... should be squred pixel perfect easier to read") Every step is a
    -- whole number of the screen's pixels at the window's scale, the same for all rows and the same for all headings:
    -- rows were placed at fractions and rounded one by one, so they came out 19 and 20 px in turn. What does not
    -- divide goes to the room over the headings.
    local px = pfUI.api.ScreenPixel(nav:GetEffectiveScale()) or 1
    local function Whole(v, least) return math.max(least or 1, math.floor(v / px + .001)) * px end
    local navTop = NAV_TOP
    local nh = math.max(1, m)
    -- a small window: thinner headings close together, so the rows keep their room
    -- (every section must show without scrolling: 27 rows and 7 headings in a 600 px window)
    local hh, gap = Whole(20), Whole(4)
    local all = fit - navTop
    if (all - m * hh - (nh - 1) * gap) / math.max(n, 1) < 17 then hh, gap = Whole(15), Whole(1) end
    local rh = Whole(math.min(28, math.max(10, (all - m * hh - (nh - 1) * gap) / math.max(n, 1))))
    local spare = all - m * hh - (nh - 1) * gap - n * rh
    if spare > 0 and m > 1 then gap = gap + math.min(Whole(spare / (m - 1), 0), Whole(20)) end
    local start = navTop
    local rows, y = {}, start
    for _, grp in ipairs(self.groups) do
      -- (a section with a big entry at the top - Quality of Life - is opened from there, not a row here)
      if not grp.top then
      if grp.headFrame then
        y = y + ((y > start) and gap or 0)
        grp.headFrame:SetHeight(hh)
        W.Font(grp.headFrame.text, hh >= 18 and 13 or 11)
        table.insert(rows, { grp.headFrame, 0, y, hh })
        y = y + hh
      end
      local h = grp.header
      if h.rowH ~= rh then
        h.rowH = rh
        h:SetHeight(rh - px)
        -- (8 Nov 2026) plain words under the headings, no pictures
        W.Font(h.text, (rh >= 24) and 15 or ((rh >= 19) and 14 or ((rh >= 13) and 12 or 11)))
      end
      table.insert(rows, { h, 0, y, rh - px })
      y = y + rh
      self:PowerFor(grp)
      end
    end
    local room = known
    if room >= 100 then nav.laidH = room + 10 end
    if room < 100 then
      -- the height is not known yet (the client reports it a frame late):
      -- a guess now, the real layout on the next frame. (A fixed 540 used to
      -- stay, and in the taller window the last sections vanished instead of
      -- moving down when a section opened - user, 22 Oct 2026.)
      room = 700
      nav:SetScript("OnUpdate", function()
        this:SetScript("OnUpdate", nil)
        if (this:GetHeight() or 0) > 110 then O:LayoutNav() end
      end)
    end
    local most = math.max(0, y - room)
    -- keep the open section in view
    if self.reveal then
      for _, r in ipairs(rows) do
        if r[1] == self.reveal then
          if r[3] - (self.navOffset or 0) < navTop then self.navOffset = r[3] - navTop end
          if r[3] + r[4] - (self.navOffset or 0) > room then self.navOffset = r[3] + r[4] - room end
        end
      end
      self.reveal = nil
    end
    local off = math.max(0, math.min(most, self.navOffset or 0))
    self.navOffset = off
    for _, r in ipairs(rows) do
      local b, top = r[1], r[3] - off
      if top < navTop - 2 or top + r[4] > room + 6 then
        b:Hide()
      else
        b:ClearAllPoints()
        b:SetPoint("TOPLEFT", nav, "TOPLEFT", NAV_X + r[2], -top)
        b:SetWidth(NAV_W - NAV_IN - r[2])
        b:Show()
      end
    end
    if off > 0 then nav.up:Show() else nav.up:Hide() end
    if off < most then nav.down:Show() else nav.down:Hide() end
  end

  -- ---------------------------------------------------------------- pages

  -- every pfUI category area fills the page panel (new ones too)
  local function AnchorLegacy()
    for _, cat in ipairs(g.frames.order or {}) do
      if cat.area and not cat.area.octoPlaced then
        cat.area:ClearAllPoints()
        cat.area:SetAllPoints(O.content)
        cat.area.octoPlaced = true
      end
    end
  end

  local function HideLegacy(except)
    for _, cat in ipairs(g.frames.order or {}) do
      if cat ~= except and cat.area then cat.area:Hide() end
    end
  end

  function O:Page(key)
    local p = self.pages[key]
    if p then return p end
    p = W.Page(self.content)
    p.key = key
    -- (the performance window names a script inside this page by its key)
    p.frame.octoPageKey = key
    p.frame:SetFrameLevel(self.content:GetFrameLevel() + 2)
    for _, sec in ipairs(self.octo) do
      for _, pg in ipairs(sec[2]) do
        if pg[1] == key then p.icon = O.IconFor(sec[1]) end
      end
    end
    self.BUILD[key](p)
    O.AutoSections(p)
    W.Done(p)
    self.pages[key] = p
    -- (5 Dec 2026, Andayko on Discord: typing in Find a setting drew pieces of every page over the window - unit
    -- frames, nameplates, Move Frames boxes, the tooltip sample) A page is built hidden. Previews that put real frames
    -- on it (moved onto the page, or kept above it and hidden by the page's OnHide) are only put away when the page
    -- is shown and hidden once: the 1.12 client does not hide a frame moved into a hidden parent, and a page never
    -- shown never fires OnHide. Find a setting builds every page and shows none, so each is settled here.
    if not p.frame:IsShown() then
      p.frame:Show()
      p.frame:Hide()
    end
    return p
  end

  -- Builds a page again (one whose cards depend on things added since: a new
  -- UI layout, a new talent spec); shown again at once when it is on screen.
  function O:Rebuild(key)
    local p = self.pages[key]
    if not p then return end
    p.frame:Hide()
    self.pages[key] = nil
    for i = table.getn(W.index), 1, -1 do
      if W.index[i].page == p then table.remove(W.index, i) end
    end
    if self.current == "o:" .. key and pfUI.gui and pfUI.gui:IsShown() then self:Select(self.current) end
  end

  local function HideOcto(except)
    for _, q in pairs(O.pages) do
      if q ~= except then q.frame:Hide() end
    end
    if O.searchPage and O.searchPage ~= except then O.searchPage.frame:Hide() end
  end

  -- Shows one Octo page (or the search results), hides the rest.
  function O:Show(p)
    W.CloseMenus()
    HideLegacy()
    HideOcto(p)
    p.frame:Show()
    W.Refresh(p)
  end

  -- Shows one of pfUI's pages in the page panel.
  function O:ShowLegacy(key)
    local l = self.legacy[key]
    if not l then return end
    W.CloseMenus()
    HideOcto()
    AnchorLegacy()
    HideLegacy(l.cat)
    l.cat.area:Show()
    if l.page then
      for _, child in ipairs(l.cat.children or {}) do
        if child ~= l.page and child.area then child.area:Hide() end
      end
      l.page.area:Show()
    end
  end

  -- the switch strip for the section this page is in
  function O:LayoutSwap(key)
    local swap, BZ = self.swap, pfUI.blizz
    if not swap then return end
    local grp = key and self.groupOf and self.groupOf[key]
    local ids = BZ and grp and BZ.GROUPS and BZ.GROUPS[grp.name]
    -- (28 Nov 2026, user on Chat & Panels: "the 3 tabs at the top make little sense now i want old and new toggle")
    -- O.SWAPONLY[section] = only the section's own choice in the strip; its pfUI Octo / Blizzard switches live on a page
    if ids and grp and self.SWAPONLY and self.SWAPONLY[grp.name] then ids = {} end
    -- (21 Dec 2026, user: "less cluttered") the switch is for the whole section: on its first tab, and on every tab only
    -- while something is the game's (that is why a page's settings would do nothing) or the strip has its own choice
    if ids and grp and not (self.SWAPEXTRA and self.SWAPEXTRA[grp.name]) then
      local first
      for _, b in ipairs(grp.buttons or {}) do if not first and b:IsShown() then first = b.key end end
      -- (one page: no tab shown, so first is empty and the strip stays)
      local game
      for _, id in ipairs(ids) do
        local s = BZ.S and BZ.S[id]
        if s and (BZ.Shown(id) or (s.third and s.third.on())) then game = true end
      end
      if first and first ~= key and not game then ids = nil end
    end
    -- (8 Nov 2026) under the page tabs, above the footer
    local top = TAB_TOP + (self.tabsH or 30) + 8
    self.content:ClearAllPoints()
    self.content:SetPoint("BOTTOMRIGHT", self.frame, "BOTTOMRIGHT", -14, 12)
    if not ids then
      swap:Hide()
      self.content:SetPoint("TOPLEFT", self.frame, "TOPLEFT", NAV_W + 18 + PadL(), -top)
      return
    end
    swap:ClearAllPoints()
    swap:SetPoint("TOPLEFT", self.frame, "TOPLEFT", NAV_W + 18 + PadL(), -top)
    swap:SetPoint("TOPRIGHT", self.frame, "TOPRIGHT", -12, -top)
    self.content:SetPoint("TOPLEFT", self.frame, "TOPLEFT", NAV_W + 18 + PadL(), -(top + 36))
    local x = 14 -- (the cards' left edge)
    for i, part in ipairs(swap.parts) do
      local id = ids[i]
      local s = id and BZ.S[id]
      if s then
        part.label:ClearAllPoints()
        part.label:SetPoint("LEFT", swap, "LEFT", x, 0)
        part.label:SetText(s.label)
        local lw = math.max(60, (part.label:GetStringWidth() or 60) + 10)
        part.octo:ClearAllPoints()
        part.octo:SetPoint("LEFT", swap, "LEFT", x + lw, 0)
        part.blizz:ClearAllPoints()
        local third = s.third and (not s.third.shown or s.third.shown()) and s.third
        part.third.id = id
        if third then
          part.third:ClearAllPoints()
          part.third:SetPoint("LEFT", part.octo, "RIGHT", 2, 0)
          if part.third.label then part.third.label:SetText(third.label) end
          part.third:Show()
          part.blizz:SetPoint("LEFT", part.third, "RIGHT", 2, 0)
        else
          part.third:Hide()
          part.blizz:SetPoint("LEFT", part.octo, "RIGHT", 2, 0)
        end
        part.octo.id, part.blizz.id = id, id
        part.label:Show() part.octo:Show() part.blizz:Show()
        x = x + lw + 76 + 2 + 68 + 20 + (third and 88 or 0)
      else
        part.label:Hide() part.octo:Hide() part.blizz:Hide() part.third:Hide()
      end
    end
    -- (24 Nov 2026, user: "add our new bar selector at the top with the others") a section may add its own choice to
    -- the strip: O.SWAPEXTRA[section name] = { label, { { text, pick(), on(), tip }, ... } } (Chat: Old chat / New style)
    local ex = self.SWAPEXTRA and grp and self.SWAPEXTRA[grp.name]
    swap.extra = swap.extra or { label = W.Font(swap:CreateFontString(nil, "OVERLAY"), 12, K.text[1], K.text[2], K.text[3]), btns = {} }
    local E = swap.extra
    for _, b in ipairs(E.btns) do b:Hide() end
    E.label:Hide()
    E.def = ex
    if ex then
      E.label:ClearAllPoints()
      E.label:SetPoint("LEFT", swap, "LEFT", x, 0)
      E.label:SetText(ex[1])
      E.label:Show()
      local bx = x + math.max(40, (E.label:GetStringWidth() or 40) + 10)
      for i, c in ipairs(ex[2]) do
        local b = E.btns[i]
        if not b then
          b = W.Button(swap, "", 84, 22)
          b.index = i
          b:SetScript("OnClick", function()
            local d = O.swap.extra.def
            local choice = d and d[2][this.index]
            if choice and choice[2] then pcall(choice[2]) end
            O:PaintSwap()
            if O.current then O:Refresh() end
          end)
          b:SetScript("OnEnter", function()
            local d = O.swap.extra.def
            local choice = d and d[2][this.index]
            if not choice or not choice[4] then return end
            GameTooltip:SetOwner(this, "ANCHOR_BOTTOM")
            GameTooltip:SetText(choice[1], 1, 1, 1)
            GameTooltip:AddLine(choice[4], .8, .82, .86, 1)
            GameTooltip:Show()
          end)
          b:SetScript("OnLeave", function() GameTooltip:Hide() end)
          E.btns[i] = b
        end
        if b.label then b.label:SetText(c[1]) end
        b:ClearAllPoints()
        b:SetPoint("LEFT", swap, "LEFT", bx, 0)
        b:Show()
        bx = bx + 86
      end
      x = bx + 20
    end
    swap:Show()
    self:PaintSwap()
  end
  function O:PaintSwap()
    local BZ = pfUI.blizz
    if not self.swap or not BZ then return end
    for _, part in ipairs(self.swap.parts) do
      if part.octo.id then
        local blizz = BZ.Shown(part.octo.id)
        local third = BZ.S and BZ.S[part.octo.id] and BZ.S[part.octo.id].third
        local thirdOn = third and part.third:IsShown() and third.on()
        W.Lit(part.octo, not blizz and not thirdOn)
        W.Lit(part.blizz, blizz and not thirdOn)
        W.Lit(part.third, thirdOn and true or false)
      end
    end
    -- the section's own choice (O.SWAPEXTRA)
    local E = self.swap.extra
    if E and E.def then
      for i, b in ipairs(E.btns) do
        local c = E.def[2][i]
        if c and b:IsShown() then W.Lit(b, c[3] and c[3]() and true or false) end
      end
    end
  end

  function O:Select(key)
    -- (24 Nov 2026) a page merged into another (O.ALIAS, e.g. the old nameplate tabs) opens that one
    if key and self.ALIAS and string.sub(key, 1, 2) == "o:" and self.ALIAS[string.sub(key, 3)] then
      key = "o:" .. self.ALIAS[string.sub(key, 3)]
    end
    if not key or not (self.nav[key]) then key = self.first end
    if not key then return end
    self.current = key
    self.searching = nil
    local grp = self.groupOf[key]
    -- the section's pages as tabs, its name and line as the big title
    self.tabsH = self:LayoutTabs((grp and not grp.single) and grp or nil)
    if grp then
      grp.lastKey = key
      self.frame.title:SetText(grp.name)
      O.SetSubtitle(self.frame.version, O.SUBTITLE[grp.name] or "", self.subRoom)
    end
    self:LayoutSwap(key)
    for k, b in pairs(self.nav) do
      if not b.group and b.sel and b.bar then NavMark(b, k == key) end
    end
    -- the open section in the sidebar: a wash, an accent edge, white words
    for _, gr in ipairs(self.groups or {}) do
      local h = gr.header
      if gr == grp then
        h.sel:Show() h.bar:Show() if (h.label or gr.name) == "Settings" then h.text:SetTextColor(O.NavColor("Settings")) else h.text:SetTextColor(1, 1, 1) end -- (the open section)
      else
        h.sel:Hide() h.bar:Hide() h.text:SetTextColor(O.NavColor(h.label or gr.name, gr.power and not self:PowerOn(gr)))
      end
    end
    if grp then
      self.openGroup = grp
      self.reveal = grp.header
    end
    self:LayoutNav()
    if string.sub(key, 1, 2) == "o:" then
      self:Show(self:Page(string.sub(key, 3)))
    else
      self:ShowLegacy(key)
    end
  end

  -- The topic key of a pfUI category (and page) by their names, forgiving:
  -- colour codes, case and punctuation do not matter; a page that is not in
  -- that category is looked for in every category; a category alone gives
  -- its first page.
  local function Norm(s)
    s = string.gsub(s or "", "|c%x%x%x%x%x%x%x%x", "")
    s = string.gsub(s, "|r", "")
    s = string.gsub(string.lower(s), "[^%w\128-\255]", "")
    return s
  end
  function O:FindLegacy(cat, page)
    -- (the pages are named in the picked language, the callers ask in English)
    local nc, np = Norm(cat), page and Norm(page)
    local tc, tp = Norm(pfUI.lang.Tr(cat)), page and Norm(pfUI.lang.Tr(page))
    local catFirst, anyPage
    for _, grp in ipairs(self.groups or {}) do
      local gname = Norm(grp.header.text:GetText())
      if grp.single then
        if (gname == nc or gname == tc) and not catFirst then catFirst = grp.single end
      else
        for _, b in ipairs(grp.buttons) do
          local _, _, kc, kp = string.find(b.key or "", "^l:(.-)/(.*)$")
          -- a category without pages inside a merged section ("l:Castbar")
          local _, _, whole = string.find(b.key or "", "^l:([^/]+)$")
          whole = whole and Norm(whole)
          if whole and (whole == nc or whole == tc) and not catFirst then catFirst = b.key end
          if kc then
            kc, kp = Norm(kc), Norm(kp)
            local sameCat, samePage = kc == nc or kc == tc, np and (kp == np or kp == tp)
            if sameCat and samePage then return b.key end
            if sameCat and not catFirst then catFirst = b.key end
            if samePage and not anyPage then anyPage = b.key end
          end
        end
      end
    end
    return catFirst or anyPage
  end

  -- Opens the window on a page: an Octo page key ("ctgeneral"), or a pfUI
  -- category (and page) by their shown names.
  function O:Open(key, page)
    if pfUI.UpsiCommands then pfUI:UpsiCommands() end
    if key and self.ALIAS and self.ALIAS[key] then key = self.ALIAS[key] end
    if W.rightMenu and self.BUILD[key or ""] then
      if page and self.tabs and self.tabs[key] then self.tabs[key](page) end
      W.TakeRight(key)
      return
    end
    if not g:IsShown() then
      self.opening = true
      g:Show()
      self.opening = nil
    end
    if key and self.BUILD[key] then
      -- an Octo page with tabs can open on one (unitframes-options: a frame)
      if page and self.tabs and self.tabs[key] then self.tabs[key](page) end
      self:Select("o:" .. key)
    elseif key and self.replaced[key] then
      -- pfUI's category has Octo pages now: open the section's first page
      local first
      key = O.En(key)
      for _, s in ipairs(self.octo) do
        if s[1] == key and s[2][1] then first = s[2][1][1] end
      end
      self:Select(first and ("o:" .. first) or self.current)
    elseif key then
      self:Select(self:FindLegacy(key, page) or self:FindLegacy(T[key], page and T[page]) or self.current)
    else
      self:Select(self.current)
    end
  end

  -- ---------------------------------------------------------------- find a setting

  local RESULT_ROWS = 60

  -- (22 Dec 2026, user: "there is a slight delay when using the search option find out why and make it FAST") The second
  -- letter used to build every page of the window (22,000 frames in one go), and every letter wrote 3,800 texts anew to
  -- look in them. Now modules\search-index.lua holds every setting's name, card and help (made by
  -- tools\Make-SearchIndex.ps1; tests check it is up to date), read when the box is clicked: no page is built until a
  -- result is picked, and a longer word only looks through what the shorter one found.
  local IDX -- { list, seen, at }: entries { key, label, cardName, where, hay }, pfUI's own { legacy, key, label, where, hay }
  local last -- { text, hits, n }
  local function Lower(label, where, desc) return pfUI.lang.Lower((label or "") .. "\1" .. (where or "") .. "\1" .. (desc or "")) end
  -- (en: its English name, found too in every other language - guides and friends use that one)
  local function AddEntry(e, desc, en)
    if en and en ~= e.label then desc = (desc or "") .. " " .. en end
    e.hay = Lower(e.label, e.where, desc)
    table.insert(IDX.list, e)
  end
  local function CatName(cat) return cat and cat.text and cat.text:GetText() end
  -- the shipped list
  local function AddShipped(data)
    local key, title, card, cat, page, off
    for line in string.gfind(data, "([^\n]+)") do
      local _, _, kind, a, b = string.find(line, "^#(%u)\t([^\t]*)\t?(.*)$")
      if kind == "P" then
        key, title, card, cat = a, W.T(b), nil, nil
        off = not O.BUILD[key]
        IDX.seen[key] = IDX.seen[key] or {}
      elseif kind == "C" then
        card = W.T(a)
      elseif kind == "L" then
        cat, page = T[a], b ~= "" and T[b] or nil
        off = O.replaced[cat] or O.replaced[O.En(cat)]
        IDX.cats[cat] = true
      elseif not off then
        local _, _, label, desc = string.find(line, "^([^\t]*)\t?(.*)$")
        if cat then
          AddEntry({ legacy = true, label = T[label], where = cat .. (page and (" > " .. page) or ""), key = "l:" .. cat .. (page and ("/" .. page) or "") }, nil, label)
        else
          local en = label
          label = W.T(label)
          IDX.seen[key][label] = true
          if string.find(desc, "\\n", 1, true) then desc = string.gsub(desc, "\\n", "\n") end
          AddEntry({ key = key, label = label, cardName = card or "", where = (title or key) .. " > " .. (card and card ~= "" and card or "Preview") }, W.T(desc), en)
        end
      end
    end
  end
  -- settings of pages built since that the list does not have (your own areas, specs, bars...)
  local function AddLive()
    local n = table.getn(W.index)
    if n < IDX.at then
      -- (a page was made again: its old entries go)
      local keep = {}
      for _, e in ipairs(IDX.list) do if not e.live then table.insert(keep, e) elseif IDX.seen[e.key] then IDX.seen[e.key][e.label] = nil end end
      IDX.list, IDX.at, last = keep, 0, nil
    end
    for i = IDX.at + 1, n do
      local x = W.index[i]
      local key = x.page and x.page.key
      if key and x.label then
        IDX.seen[key] = IDX.seen[key] or {}
        if not IDX.seen[key][x.label] then
          IDX.seen[key][x.label] = true
          local card = x.card and x.card.title or ""
          AddEntry({ key = key, label = x.label, cardName = W.T(card), live = x,
            where = W.T(x.page.title or key) .. " > " .. (card ~= "" and W.T(card) or "Preview") }, x.desc)
        end
      end
    end
    IDX.at = n
  end
  -- pfUI's own settings the list does not have (another add-on's pages in pfUI's window)
  local function AddOld()
    for _, obj in pairs(g.searchDB or {}) do
      local cap, n = obj[0], table.getn(obj)
      local cname, pname = CatName(obj[n]), n > 1 and CatName(obj[1]) or nil
      if cap and cname and not IDX.cats[cname] and not O.replaced[cname] and not O.replaced[O.En(cname)] then
        AddEntry({ legacy = true, label = cap, where = cname .. (pname and (" > " .. pname) or ""),
          key = "l:" .. cname .. (pname and ("/" .. pname) or ""), region = obj[-1] })
      end
    end
  end
  -- pfUI's pages fill searchDB when first shown
  local function BuildOld(cat)
    if not cat.area then return end
    local was = cat.area:IsShown()
    cat.area:Show()
    for _, child in ipairs(cat.children or {}) do
      if child.area and not child.area:IsShown() then
        child.area:Show()
        child.area:Hide()
      end
    end
    if not was then cat.area:Hide() end
  end
  function O:SearchReady()
    if not IDX then
      IDX, last = { list = {}, seen = {}, cats = {}, at = 0 }, nil
      if pfUI.octoSearchIndex then
        AddShipped(pfUI.octoSearchIndex)
        for _, cat in ipairs(g.frames.order or {}) do
          local name = CatName(cat)
          if name and not IDX.cats[name] and not O.replaced[name] and not O.replaced[O.En(name)] then BuildOld(cat) end
        end
      else
        self:BuildAll() -- (the list is a new file: not there until the game was closed once)
      end
      AddOld()
    end
    if table.getn(W.index) ~= IDX.at then AddLive() end
    return IDX.list
  end
  -- (closed: the read list goes, about a megabyte)
  function O.FreeSearch() IDX, last = nil, nil end
  -- every setting matching text, best first (only the ones that can be shown are put in order)
  local function Find(text)
    local list = O:SearchReady()
    local words = {}
    for w in string.gfind(text, "%S+") do table.insert(words, w) end
    local n = table.getn(list)
    if last and last.n == n and string.sub(text, 1, string.len(last.text)) == last.text then list = last.hits end
    local hits, find, nw = {}, string.find, table.getn(words)
    for _, e in ipairs(list) do
      local hay, all = e.hay, true
      for i = 1, nw do if not find(hay, words[i], 1, true) then all = false break end end
      if all then table.insert(hits, e) end
    end
    last = { text = text, hits = hits, n = n }
    local tally = {}
    for i, e in ipairs(hits) do
      local _, _, l, w, d = find(e.hay, "^([^\1]*)\1([^\1]*)\1(.*)$")
      e.score, e.order = W.Score(text, l, w, d) or 0, i
      local s = math.floor(e.score)
      tally[s] = (tally[s] or 0) + 1
    end
    -- the score the last shown one has: only those are sorted, the rest follows
    local scores, sum, least = {}, 0, nil
    for s in pairs(tally) do table.insert(scores, s) end
    table.sort(scores, function(a, b) return a > b end)
    for _, s in ipairs(scores) do
      sum = sum + tally[s]
      least = s
      if sum >= RESULT_ROWS then break end
    end
    local out, rest = {}, {}
    for _, e in ipairs(hits) do table.insert(e.score >= least and out or rest, e) end
    table.sort(out, function(a, b)
      if a.score ~= b.score then return a.score > b.score end
      return a.order < b.order
    end)
    for _, e in ipairs(rest) do table.insert(out, e) end
    return out
  end

  -- Every page built once (hidden): only when the shipped list is not there.
  function O:BuildAll()
    if self.allBuilt then return end
    for key in pairs(self.BUILD) do
      local p = self:Page(key)
      if self.current ~= "o:" .. key then p.frame:Hide() end
    end
    -- pfUI's pages fill searchDB when first shown
    for _, cat in ipairs(g.frames.order or {}) do BuildOld(cat) end
    self.allBuilt = true
    if self.current and not self.searching then self:Select(self.current) end
  end

  function O:SearchPage()
    if self.searchPage then return self.searchPage end
    local p = W.Page(self.content)
    p.frame:SetFrameLevel(self.content:GetFrameLevel() + 2)
    W.Heading(p, "Find a setting")
    p.count = W.Live(p, function() return O.searchText or "" end)
    p.rows = {}
    for i = 1, RESULT_ROWS do
      local row = W.Row(p, 22, 0, 2)
      local b = CreateFrame("Button", nil, row)
      b:SetAllPoints(row)
      W.Flat(b, K.card, 1, K.line)
      local hl = W.Fill(b, K.accent, 0.2, "HIGHLIGHT")
      hl:SetPoint("TOPLEFT", b, "TOPLEFT", 1, -1)
      hl:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -1, 1)
      b.text = W.Font(b:CreateFontString(nil, "OVERLAY"), 12, 1, 1, 1)
      b.text:SetPoint("LEFT", b, "LEFT", 10, 0)
      b.text:SetPoint("RIGHT", b, "RIGHT", -8, 0)
      b.text:SetJustifyH("LEFT")
      b:SetScript("OnClick", function() if this.entry then O:Reveal(this.entry) end end)
      row.b = b
      p.rows[i] = row
    end
    W.Done(p)
    self.searchPage = p
    return p
  end

  function O:Search(text)
    if not self.frame then return end
    text = string.gsub(text or "", "^%s*(.-)%s*$", "%1")
    if string.len(text) < 2 then
      self.results = nil
      if self.searching then
        self.searching = nil
        self:Select(self.current)
      end
      return
    end
    local res = Find(pfUI.lang.Lower(text))
    self.results = res
    local p = self:SearchPage()
    local n = table.getn(res)
    if n == 0 then
      O.searchText = "Nothing matches \"" .. text .. "\"."
    else
      O.searchText = n .. " match" .. ((n == 1) and "" or "es") .. " for \"" .. text .. "\", best first - click one to go straight to it."
        .. ((n > RESULT_ROWS) and ("  |cff999999(best " .. RESULT_ROWS .. " shown)|r") or "")
    end
    for i = 1, RESULT_ROWS do
      local row, e = p.rows[i], res[i]
      if e then
        row.b.entry = e
        local line = e.label .. "   |cff999999" .. e.where .. "|r"
        if row.b.line ~= line then
          row.b.line = line
          row.b.text:SetText(line)
        end
        row:Show()
      else
        row.b.entry = nil
        row:Hide()
      end
    end
    -- (the next letters: the results page is up already)
    if self.searching and p.frame:IsShown() then W.Refresh(p) return end
    for _, b in pairs(self.nav) do if b.bar and not b.group then NavMark(b, false) elseif b.sel then b.sel:Hide() end end
    self.frame.title:SetText("Find a setting")
    self.frame.version:SetText("")
    self.searching = true
    self:Show(p)
  end

  -- Opens a search result's page (and card), scrolls to it and makes it glow.
  -- the setting on its page (built now if it was not): the same words in the same card, else the same words
  local function OnPage(e)
    if e.live and O.pages[e.key] == e.live.page then return e.live end
    local p, near = O:Page(e.key), nil
    for _, x in ipairs(W.index) do
      if x.page == p and (x.label == e.label or W.T(x.label) == e.label) then
        if W.T(x.card and x.card.title or "") == e.cardName then return x end
        near = near or x
      end
    end
    return near
  end
  local function OldRegion(e)
    for _, obj in pairs(g.searchDB or {}) do
      if obj[0] == e.label then
        local n = table.getn(obj)
        local cname, pname = CatName(obj[n]), n > 1 and CatName(obj[1]) or nil
        if cname and "l:" .. cname .. (pname and ("/" .. pname) or "") == e.key then return obj[-1] end
      end
    end
  end
  function O:Reveal(e)
    if e and e.key and not e.legacy then
      local x = OnPage(e)
      if not x then
        self.searching = nil
        self:Select("o:" .. e.key)
        return
      end
      e = x
    end
    -- a find on a card Simple hides: show every option (12 Dec 2026)
    if e and e.card and W.SimpleHidden and W.SimpleHidden(e.card) then W.SetSimple(false) end
    self.searching = nil
    if e.legacy then
      self:Select(e.key)
      -- (a page shown for the first time has its places a moment later)
      local wait = O.oldWait or CreateFrame("Frame", nil, self.frame)
      O.oldWait = wait
      wait.n = 0
      wait:SetScript("OnUpdate", function()
        this.n = this.n + 1
        if this.n < 2 then return end
        this:SetScript("OnUpdate", nil)
        local region = e.region or OldRegion(e)
        local sf = region and region:GetParent() and region:GetParent().parent
        if sf and sf.SetVerticalScroll then
          local top, at = region:GetParent():GetTop(), region:GetTop()
          if top and at then sf:SetVerticalScroll(math.max(0, top - at - 40)) end
        end
        if region then W.Flash(region) end
      end)
      return
    end
    local p = e.page
    self:Select("o:" .. p.key)
    -- pages that show some cards at a time (section tabs) show this one's
    if p.onReveal then p.onReveal(e) end
    if e.card and not W.IsOpen(e.card) then W.SetOpen(e.card, true) end
    p.after = function()
      local top, at = p.body:GetTop(), e.region:GetTop()
      if top and at then
        local off = math.max(0, top - at - 40)
        local sb = getglobal(p.frame:GetName() .. "ScrollBar")
        if sb then sb:SetValue(off) else p.frame:SetVerticalScroll(off) end
      end
      W.Flash(e.region)
    end
    W.Measure(p)
  end

  -- Re-read the open page (after a setting changed somewhere).
  function O:Refresh()
    if not self.frame or not self.frame:IsShown() then return end
    self:RefreshQuick()
    local p = self.searching and self.searchPage
    if not p and self.current and string.sub(self.current, 1, 2) == "o:" then
      p = self.pages[string.sub(self.current, 3)]
    end
    if p then W.Refresh(p) end
  end

  -- ---------------------------------------------------------------- pfUI's pages, restyled

  -- pfUI's own pages get OctoBG's look once built: group boxes as cards with
  -- a title bar, square blue tick boxes, thin blue sliders with a round knob,
  -- flat text boxes, dropdowns and buttons, Roboto. Layout stays pfUI's.
  local function Field(f, col, line)
    local t = f and (f.backdrop or f)
    if t and t.SetBackdrop then W.Flat(t, col or K.field, 1, line or K.line) end
  end

  -- A pfUI number box ("200", "-12", "0.8") gets a slider beside it (user,
  -- 20 Oct 2026: "using sliders instead of numbers ... having the option to
  -- put numbers in also for accuracy"). The range is a guess from the
  -- setting's name and value; typing a bigger number widens it.
  local function Range(key, v)
    key = string.lower(key or "")
    local function Nice(n) return math.max(10, math.ceil(n / 10) * 10) end
    if (string.find(key, "alpha") or string.find(key, "opacity") or string.find(key, "transp")) and v <= 1 then
      return 0, 1, .05
    end
    if string.find(key, "scale") and v <= 5 then return .5, math.max(2, v), .05 end
    local dec = math.floor(v) ~= v
    if string.find(key, "off") or string.find(key, "pos") or string.find(key, "[xy]$") or v < 0 then
      local lim = Nice(math.max(50, math.abs(v) * 2))
      return -lim, lim, dec and .1 or 1
    end
    return 0, Nice(math.max(20, v * 2)), dec and .1 or 1
  end

  function O.NumberSlider(c)
    local v = tonumber(c.category and c.config and c.category[c.config])
    if not v or c.octoSlider then return end
    local lo, hi, step = Range(c.config, v)
    local inp = c.input
    inp:ClearAllPoints()
    inp:SetPoint("TOPRIGHT", c, "TOPRIGHT", -6, -19)
    inp:SetWidth(64)
    inp:SetHeight(20)
    inp:SetJustifyH("RIGHT")
    local s = W.SliderBar(c, 100, nil)
    s:SetPoint("TOPLEFT", c, "TOPLEFT", 6, -21)
    s:SetPoint("RIGHT", inp, "LEFT", -10, 0)
    s:SetMinMaxValues(lo, hi)
    s:SetValueStep(step)
    c.octoSlider = s
    local function Paint()
      local a, b = s:GetMinMaxValues()
      local w = (s:GetWidth() or 0) - 14
      local f = (b > a) and (s:GetValue() - a) / (b - a) or 0
      if not s.fillToThumb then s.fill:SetWidth(math.max(1, f * math.max(w, 1) + 4)) end
    end
    local function Fmt(n)
      if step >= 1 then return tostring(math.floor(n + .5)) end
      local t = string.format("%.2f", n)
      t = string.gsub(t, "0+$", "")
      return (string.gsub(t, "%.$", ""))
    end
    s.loading = true
    s:SetValue(math.max(lo, math.min(hi, v)))
    s.loading = nil
    s:SetScript("OnValueChanged", function()
      Paint()
      if this.loading then return end
      local n = math.floor(this:GetValue() / step + .5) * step
      -- the text box saves it (its OnTextChanged), as typing would
      inp:SetText(Fmt(n))
    end)
    s:SetScript("OnShow", Paint)
    s:SetScript("OnSizeChanged", Paint)
    local old = inp:GetScript("OnTextChanged")
    inp:SetScript("OnTextChanged", function()
      if old then old() end
      local n = tonumber(this:GetText())
      if n then
        local a, b = s:GetMinMaxValues()
        if n > b then
          local _, nb = Range(c.config, n)
          s:SetMinMaxValues(a, math.max(nb, n))
        end
        s.loading = true
        s:SetValue(n)
        s.loading = nil
        Paint()
      end
    end)
    W.Tip(s, c.caption and c.caption:GetText(), "Drag, or type an exact number in the box.")
    Paint()
  end

  local function SkinCell(c)
    local kind = c.cellkind
    if c.caption then W.Font(c.caption, 12, K.text[1], K.text[2], K.text[3]) end
    if c.tex then c.tex:SetTexture(1, 1, 1, .04) end
    if kind == "checkbox" and c.input and c.input.SetCheckedTexture then
      c.input:SetWidth(16)
      c.input:SetHeight(16)
      Field(c.input, K.field, K.lineHi)
      c.input:SetCheckedTexture(B.U.WHITE)
      local t = c.input:GetCheckedTexture()
      if t then
        t:ClearAllPoints()
        t:SetPoint("TOPLEFT", c.input, "TOPLEFT", 3, -3)
        t:SetPoint("BOTTOMRIGHT", c.input, "BOTTOMRIGHT", -3, 3)
        t:SetVertexColor(K.accent[1], K.accent[2], K.accent[3], 1)
      end
    elseif kind == "slider" and c.input and c.input.SetThumbTexture then
      local s = c.input
      if s.backdrop then s.backdrop:Hide() end
      if s.SetBackdrop then s:SetBackdrop(nil) end
      s:SetHeight(16)
      s:SetThumbTexture(W.ART.disc)
      local th = s:GetThumbTexture()
      if th then
        th:SetWidth(14)
        th:SetHeight(14)
        th:SetVertexColor(.95, .95, .96, 1)
      end
      local track = W.Fill(s, K.off, 1, "BACKGROUND")
      track:SetHeight(4)
      track:SetPoint("LEFT", s, "LEFT", 3, 0)
      track:SetPoint("RIGHT", s, "RIGHT", -3, 0)
      s.fill = W.Fill(s, K.accent, 1, "BORDER")
      s.fill:SetHeight(4)
      s.fill:SetPoint("LEFT", s, "LEFT", 3, 0)
      W.FillToThumb(s)
      local function Paint()
        local lo, hi = s:GetMinMaxValues()
        local w = (s:GetWidth() or 0) - 14
        local f = (hi and lo and hi > lo) and (s:GetValue() - lo) / (hi - lo) or 0
        if not s.fillToThumb then s.fill:SetWidth(math.max(1, f * math.max(w, 1) + 4)) end
      end
      -- the value: a box to type an exact number in
      local box
      if c.value then
        c.value:Hide()
        box = W.NumberBox(c, 64)
        box:SetPoint("TOPRIGHT", c, "TOPRIGHT", -6, -1)
        box.Restore = function() box:SetText(c.value:GetText() or "") end
        box.OnNumber = function(text)
          local n = W.ParseNumber(text)
          if n then s:SetValue(n) end
        end
        box.Restore()
        W.Tip(box, c.caption and c.caption:GetText(), "Click and type a number for an exact value, then press Enter.")
      end
      local old = s:GetScript("OnValueChanged")
      s:SetScript("OnValueChanged", function()
        if old then old() end
        Paint()
        if box and not box.typing then box.Restore() end
      end)
      s:SetScript("OnShow", Paint)
      s:SetScript("OnSizeChanged", Paint)
      Paint()
    elseif kind == "dropdown" and c.input then
      Field(c.input)
      if c.input.text then W.Font(c.input.text, 11, K.text[1], K.text[2], K.text[3]) end
      if c.input.button and c.input.button.icon then
        c.input.button.icon:SetVertexColor(K.dim[1], K.dim[2], K.dim[3], 1)
      end
      if c.input.menuframe then Field(c.input.menuframe, K.card, K.lineHi) end
    elseif (kind == "text" or kind == "list") and c.input then
      Field(c.input)
      if c.input.SetFont then c.input:SetFont(W.UIFont(), 12, "") end
      if kind == "text" and c.numtype == "number" then O.NumberSlider(c) end
    elseif kind == "button" and c.button then
      Field(c.button, K.btn, K.line)
      local fs = c.button.GetFontString and c.button:GetFontString()
      if fs then W.Font(fs, 11, K.text[1], K.text[2], K.text[3]) end
    elseif kind == "color" and c.color then
      Field(c.color, K.field, K.lineHi)
    end
  end

  local function SkinGroup(grp)
    W.Flat(grp, K.card, 1, K.line)
    if grp.caption then
      local bar = W.Fill(grp, K.head, 1, "BORDER")
      bar:SetPoint("TOPLEFT", grp, "TOPLEFT", 1, -1)
      bar:SetPoint("TOPRIGHT", grp, "TOPRIGHT", -1, -1)
      bar:SetHeight(22)
      W.Font(grp.caption, 12, K.text[1], K.text[2], K.text[3])
      grp.caption:ClearAllPoints()
      grp.caption:SetPoint("TOPLEFT", grp, "TOPLEFT", 12, -6)
    end
  end

  function O.SkinPage(page)
    if not page or page.octoSkinned then return end
    page.octoSkinned = true
    if page.title then
      W.Font(page.title, 17, K.text[1], K.text[2], K.text[3])
      -- the section's picture before the title
      local area = page.parent and page.parent.GetParent and page.parent:GetParent()
      local btn = area and area.button
      local cat = btn and (btn.isChild and btn.parent or btn)
      if cat and cat.text then
        local ic = page:CreateTexture(nil, "ARTWORK")
        ic:SetTexture(O.IconFor(cat.text:GetText()))
        ic:SetTexCoord(.08, .92, .08, .92)
        ic:SetWidth(22)
        ic:SetHeight(22)
        local p1, rel, p2, x, y = page.title:GetPoint()
        ic:SetPoint("TOPLEFT", page, "TOPLEFT", x or 12, (y or -12) + 3)
        page.title:ClearAllPoints()
        page.title:SetPoint("TOPLEFT", page, "TOPLEFT", (x or 12) + 30, y or -12)
      end
    end
    for _, grp in ipairs(page.groups or {}) do SkinGroup(grp) end
    for _, c in ipairs({ page:GetChildren() }) do
      if c.cellkind then SkinCell(c) end
    end
  end
  g.OnPageBuilt = O.SkinPage

  -- ---------------------------------------------------------------- card tabs
  -- (31 Oct 2026, user: menus "overwhelming". A long page of cards gets tabs:
  -- one group of cards shows at a time, the first card of a group opens.)
  -- sections = { { key, label, icon name, { card titles } }, ... }; call
  -- O.CardTabs(p, sections) where the tabs go and O.TabFilter(p) at the end
  -- of the page's build. Cards in no section show under every tab.
  O.tabMem = {} -- the section last open on each page, this session
  function O.CardTabs(p, sections)
    local t = { list = sections, of = {}, cur = p.tabsCur or O.tabMem[p.key or ""] or sections[1][1] }
    local known
    for _, s in ipairs(sections) do if s[1] == t.cur then known = true end end
    if not known then t.cur = sections[1][1] end
    for _, s in ipairs(sections) do
      for _, title in ipairs(s[4]) do t.of[title] = s[1] end
    end
    p.tabs = t
    -- (22 Dec 2026, user: "a new way to display all this info ... hidden and hard to read") big square buttons, all the
    -- same width, over the whole line; more than six go on a second line. (24 Nov - 22 Dec: small centred words.)
    local row = W.Row(p, 26, 0, 10)
    local btns = {}
    for i, s in ipairs(sections) do
      local b = W.Button(row, s[2], 100, 26)
      W.Font(b.label, 13, 1, 1, 1)
      b.key, b.name = s[1], s[2]
      W.Tip(b, s[2], "Shows: " .. table.concat(s[4], ", ") .. ".")
      b:SetScript("OnClick", function()
        O.TabSet(p, this.key)
        W.CloseMenus()
      end)
      btns[i] = b
    end
    t.btns = btns
    function t.Paint()
      -- the sections with something to show (Simple leaves some empty)
      local use, list = {}, {}
      for _, c in ipairs(p.cards) do
        if t.of[c.title] and not W.SimpleHidden(c) then use[t.of[c.title]] = true end
      end
      for _, b in ipairs(btns) do
        if use[b.key] or not t.auto then table.insert(list, b) else b:Hide() end
      end
      if t.auto and not use[t.cur] and list[1] then t.cur = list[1].key end
      local n = table.getn(list)
      if n < 2 then
        for _, b in ipairs(list) do b:Hide() end
        row:SetHeight(.001)
        return
      end
      -- a section with something NEW in it says so
      local new, NW = {}, pfUI.octonew
      if NW and NW.Pending and NW.marked then
        local wait = {}
        for _, it in ipairs(NW.Pending()) do wait[it] = true end
        for _, m in ipairs(NW.marked) do
          if m.page == p and wait[m.item] and m.card and t.of[m.card.title] then new[t.of[m.card.title]] = true end
        end
      end
      local lines = math.ceil(n / 6)
      local cols = math.ceil(n / lines)
      local w = math.floor(((row:GetWidth() or W.PW) - (cols - 1) * 6) / cols)
      for i, b in ipairs(list) do
        b:SetWidth(w)
        b:ClearAllPoints()
        b:SetPoint("TOPLEFT", row, "TOPLEFT", math.mod(i - 1, cols) * (w + 6), -math.floor((i - 1) / cols) * 32)
        b:SetText(W.T(b.name) .. (new[b.key] and "  |cffffd100NEW|r" or ""))
        W.Pick(b, b.key == t.cur)
        if b.key ~= t.cur then b.label:SetTextColor(W.C.text[1], W.C.text[2], W.C.text[3]) end
        b:Show()
      end
      row:SetHeight(lines * 32 - 6)
    end
    table.insert(p.items, { Refresh = function() O.TabFilter(p) end })
    p.tabFirst = p.last
    t.row = row
    -- Find a setting / a preview click on a card in another tab: that tab first
    p.onReveal = function(e)
      local s = e.card and t.of[e.card.title]
      if s and p.compactSimple and not p.more then p.more = true O.TabFilter(p) end
      if s and s ~= t.cur then O.TabSet(p, s, true) end
    end
  end

  -- (3 Dec 2026, user: "make sure option cards are simple") a long card split in two: the new card goes on the same
  -- tab as the card it came out of (a card no tab lists would show on every tab)
  function O.Part(p, title, o)
    local prev = p.cur and p.cur.title
    local c = W.Card(p, title, o)
    if p.tabs and prev and p.tabs.of[prev] then p.tabs.of[title] = p.tabs.of[prev] end
    return c
  end

  function O.TabFilter(p)
    local t = p and p.tabs
    if not t or not p.cards or not p.tabFirst then return end
    -- (12 Dec 2026, overhaul) a page whose preview carries its basics (p.compactSimple, Nameplates > Look): in Simple
    -- the tab row and every card wait behind one "More settings" button (p.more, for this session)
    if p.compactSimple and t.row then
      if not p.moreBtn then
        local b = W.Button(t.row:GetParent(), "More settings", 180, 24)
        b:SetPoint("TOP", t.row, "TOP", 0, -1)
        local page = p
        b:SetScript("OnClick", function()
          page.more = true
          O.TabFilter(page)
          W.Measure(page)
        end)
        W.Tip(b, "More settings", p.moreTip or "Every other setting of this page, in tabs. The basics are beside the preview.")
        p.moreBtn = b
      end
      local compact = W.IsSimple() and not p.more
      if compact then
        t.row:Hide()
        p.moreBtn:Show()
        for _, c in ipairs(p.cards) do c.card:Hide() end
        p.last = t.row
        return
      end
      t.row:Show()
      p.moreBtn:Hide()
    end
    t.Paint()
    local prev, gap = p.tabFirst, 13
    for _, c in ipairs(p.cards) do
      local s = t.of[c.title]
      if (not s or s == t.cur) and not W.SimpleHidden(c) then
        c.card:ClearAllPoints()
        c.card:SetPoint("TOPLEFT", prev, "BOTTOMLEFT", 0, -gap)
        c.card:Show()
        prev, gap = c.card, 9
      else
        c.card:Hide()
      end
    end
    p.last = prev
  end

  function O.TabSet(p, key)
    local t = p and p.tabs
    if not t then return end
    t.cur, p.tabsCur = key, key
    O.tabMem[p.key or ""] = key
    O.TabFilter(p)
    local sb = getglobal((p.frame:GetName() or "") .. "ScrollBar")
    if sb then sb:SetValue(0) elseif p.frame.SetVerticalScroll then p.frame:SetVerticalScroll(0) end
    if O.Refresh then O:Refresh() end
  end

  -- ---------------------------------------------------------------- sections for every page
  -- (22 Dec 2026, user: "can we tidy up and make a new way to display all this info ... all menus do") pages that were
  -- one long list of folded cards. page key -> { { button, { card titles, "*" at the end = starts with } }, ... };
  -- a card in no list goes to the last section. Pages with their own O.CardTabs are not here. Short pages just show
  -- their cards one under the other. tests\run.lua checks the titles.
  O.SECTIONS = {
    ctplates = { { "Numbers", { "Over nameplates", "Basics", "Keep it tidy" } }, { "Movement", { "Movement in detail" } },
      { "Crits", { "Crits in detail", "Crits: own time and travel" } }, { "Look", { "Look in detail", "Glow and crit colour" } },
      { "Teammates", { "Teammates in detail", "Teammates' look" } }, { "Help", { "Every *" } } },
    ctareas = { { "This area", { "This area", "Place" } }, { "Movement", { "Movement in detail" } },
      { "Crits", { "Crits in detail", "Crits: own time and travel" } }, { "Look", { "Look in detail", "Glow and crit colour" } }, { "Help", { "Every *" } } },
    ctgeneral = { { "Looks", { "Ready-made looks", "Letters, size and speed" } }, { "Crits", { "Crit look", "Big messages" } },
      { "Game numbers", { "The game's own numbers" } }, { "Help", { "Every *" } } },
    ctevents = { { "On and off", { "What shows", "Killing blows" } }, { "Damage you take", { "Damage you take" } },
      { "Heals you get", { "Healing, power and buffs you get" } }, { "Your damage", { "Your damage" } },
      { "Your healing", { "Your healing" } }, { "Alerts", { "Alerts and warnings", "Warnings" } }, { "Rewards", { "Rewards" } },
      { "Sounds", { "Sounds", "Your own sounds" } } },
    ctfilters = { { "Filters", { "The main ones", "Spells left out", "Less clutter", "Thresholds" } },
      { "Words and numbers", { "What the texts say", "Numbers" } }, { "Buffs and procs", { "Buffs, procs and cooldowns" } },
      { "Message wording", { "Formats: *" } } },
    rinsegeneral = { { "Look", { "Look", "Title bar", "The bar" } },
      { "What shows", { "Where it runs", "Schools to show", "Order and calm", "Range" } },
      { "Curing", { "Curing", "Messages and sounds" } }, { "Keys", { "Keys and commands" } } },
    stperf = { { "Check", { "Your PC", "What slows your game", "One-click setup", "Windows" } },
      { "Monitor", { "Your monitor", "Playing on Linux" } }, { "Fights", { "Smooth fights", "Raid graphics" } },
      { "Tools", { "DucielPerf*", "Measure" } } },
    stnampower = { { "Spell queue", { "Spell queue", "Channels", "Ground spells" } }, { "Safety", { "Safety" } },
      { "Extras", { "Chat bubbles", "Extras" } }, { "Advanced", { "Fine tuning*", "Unit events*" } } },
    stgeneral = { { "This window", { "What to translate", "Options window", "Character window" } }, { "UI scale", { "UI scale" } }, { "Profiles", { "Profiles" } } },
    stmovers = { { "Layout mode", { "Layout mode", "Picked frames", "Game windows" } }, { "Opacity", { "Opacity" } } },
    weirdutils = { { "What it brings", { "What WeirdUtils brings", "Logs" } }, { "World markers", { "World markers", "Marker bar" } } },
    dotgeneral = { { "Display", { "Display", "Your target", "Window and clicks" } }, { "Debuffs", { "Debuff border", "Debuff order", "Debuff timer" } },
      { "Raid and alerts", { "Target armor", "Sounds and alerts", "Multi-DoT" } } },
    npthreat = { { "Threat", { "Bar colours come from", "Role", "Damage and healer colours", "Tank colours", "Bar texture by threat" } },
      { "Class and NPCs", { "Class and name colours", "NPC colours and names" } },
      { "Border and combat", { "Border colours", "Combat state colours" } } },
    dotdisplay = { { "Frame", { "UI frame", "Layout", "Sizes" } }, { "Text", { "Text", "Timer position", "Stack counter" } } },
    dotraid = { { "Raid debuffs", { "Raid debuffs", "Change order" } }, { "Armor", { "Armor reduction" } },
      { "Spell damage", { "Spell vulnerability" } }, { "Weapon procs", { "Weapon procs" } } },
    qolgeneral = { { "Fighting", { "Quiver", "Auto attack", "World buffs", "Combat logging" } },
      { "Vendor and map", { "Vendor", "Map and tooltips" } }, { "Screen", { "Screen and messages" } }, { "Helpers", { "Helpers", "Add-ons *" } } },
    qolcursor = { { "Cursor ring", { "Cursor ring", "Casts and the global cooldown", "Finding your mouse" } },
      { "Crosshair", { "Crosshair", "Lining it up", "Range colours" } } },
    chdesign = { { "Layout", { "1   Layout" } }, { "Frame", { "2   Frame" } }, { "Sidebar", { "3   Sidebar" } },
      { "Colours", { "4   Colours", "Bar backgrounds" } }, { "Text and buttons", { "5   Text", "6   Buttons" } },
      { "Alerts and fade", { "Alerts and glow", "Fade when idle" } } },
    chwindows = { { "Windows", { "Windows", "Looks", "Tabs and dock" } }, { "Size and colours", { "Left window", "Loot & Spam window" } },
      { "Lines and fade", { "Lines", "Fade when idle" } } },
    chwhispers = { { "Whisper windows", { "Whisper windows", "Window look" } }, { "Chat history", { "Chat history" } } },
    chpanels = { { "Text", { "Text on the strips", "Labels, values and glow" } }, { "What shows", { "What each slot shows", "Clock and more" } },
      { "Size and hiding", { "Size", "Hide when not used", "Panel arrow" } } },
    mtdata = { { "Meters", { "Every window", "Meters", "Numbers, reports and tooltips" } }, { "Fights", { "Tracking", "Avoidable damage", "Fights" } },
      { "Sources", { "Combat log source", "ClassicAPI's damage meter" } }, { "Custom displays", { "Custom displays" } } },
    mtthreat = { { "Your cap", { "I am a tank", "Your cap" } }, { "Label", { "Label", "Colours" } }, { "Popups", { "Popups" } } },
    thwindow = { { "Threat meter", { "Threat meter" } }, { "Info lines", { "Info lines", "What is on the way" } } },
    ufrange = { { "What shows", { "Try it", "What shows" } }, { "Text", { "Text" } }, { "Distance", { "Distance" } } },
    cdmbars = { { "The bar", { "Bars", "Layout of *", "Clicks", "Look of all icons" } }, { "Icons on it", { "On *", "Add to *", "The picked icon" } } },
    gather = { { "What to look for", { "What to look for", "Priority", "The box" } }, { "On the map", { "Remembered on the map" } },
      { "Herbs", { "Herbs" } }, { "Ore and stone", { "Ore and stone" } }, { "Fishing", { "Fishing pools" } } },
    mmmap = { { "Map", { "Display", "Border", "Hide by itself" } }, { "Glow", { "Glow", "Glow in combat" } }, { "Buttons", { "Buttons" } },
      { "Spell art", { "Spell art" } } },
    mmparts = { { "Side bar", { "Side bar" } }, { "Parts", { "Part", "Details" } }, { "Addon buttons", { "Addon buttons" } } },
    totembars = { { "Layout", { "Layout", "Each element" } }, { "Order", { "Order and hidden totems" } }, { "Buttons", { "Buttons", "Clicks" } },
      { "Timers", { "Timers and marks" } } },
    totemalerts = { { "Totem alerts", { "Totem alerts", "How alerts show", "Totem advisor" } }, { "Shield and weapon", { "Shield and weapon" } } },
    autoloot = { { "Looting", { "When to loot", "In a group", "Loot key" } }, { "Master looter", { "Master looter" } },
      { "Timing and log", { "Timing", "Loot log" } } },
    npcombo = { { "Look", { "Look", "Colours", "Animations" } }, { "Where", { "Where", "Screen bar", "Extras" } } },
    auction = { { "Selling", { "Selling" } }, { "Window", { "Window", "Speed" } }, { "Sales and prices", { "Sales, ledger and sharing", "Price history" } } },
    framefade = { { "What fades", { "What fades", "Seeing them while faded", "The fade" } }, { "Shown again when", { "Shown again when" } } },
    gcdbar = { { "Where and when", { "Where", "When it shows" } }, { "Look", { "Size and look", "Text and icon" } } },
    consumesbar = { { "Warnings", { "Warnings", "Putting them on again" } }, { "The bar", { "The bar", "On the icons" } } },
    gearslots = { { "Slot buttons", { "Slot buttons", "Cooldowns" } }, { "Clicks and menus", { "Clicks and menus" } } },
  }
  local function Fits(title, want)
    if string.sub(want, -1) == "*" then
      local w = string.sub(want, 1, -2)
      return string.sub(title, 1, string.len(w)) == w
    end
    return title == want
  end
  -- after a page is built: its section buttons over the first card
  function O.AutoSections(p)
    local list = O.SECTIONS[p.key or ""]
    if not list or W.OwnLayout(p) or p.loose or table.getn(p.cards) < 2 then return end
    if p.last ~= p.cards[table.getn(p.cards)].card then return end
    local secs = {}
    for i, s in ipairs(list) do secs[i] = { s[1], s[1], nil, {} } end
    for _, c in ipairs(p.cards) do
      local at
      for i, s in ipairs(list) do
        for _, want in ipairs(s[2]) do if not at and Fits(c.title, want) then at = i end end
      end
      table.insert(secs[at or table.getn(secs)][4], c.title)
    end
    p.cur, p.last = nil, p.cardsFrom
    O.CardTabs(p, secs)
    p.tabs.auto = true
    O.TabFilter(p)
  end

  -- ---------------------------------------------------------------- Settings > General

  -- (31 Oct 2026, user: "a UI scale slider like in the original pfUI in the
  -- settings menu"). The scale is applied a moment after the slider stops,
  -- not while it moves: the window itself rescales under the mouse.
  local function BuildGeneral(p)
    local PP = pfUI.pixelperfect
    W.Heading(p, "Scale, profiles and look", { about = "UI scale, named profiles for every character, and the character window's look." })
    W.Tiles(p, {
      { "Move frames", "Drag, snap and size every frame", "Interface\\Icons\\INV_Misc_Map_01",
        function() if pfUI.unlock then pfUI.unlock:Show() end end, "open" },
      { "Key Map", "Drag spells onto your keyboard", "Interface\\Icons\\INV_Misc_Key_01",
        function() if pfUI.keymap then pfUI.keymap:Toggle() end end, "open" },
      { "Run setup again", "Profile, layout and chat in steps", "Interface\\Icons\\INV_Misc_Book_11",
        function() if pfUI.firstrun then g:Hide() pfUI.firstrun:Restart() end end, "go" },
    })
    -- (26 Dec 2026, Лев: "Why is this addon translating my entire game?") api\translate.lua TL.Choose
    W.Card(p, "What to translate", { tip = "For playing in another language than English. UpsiUI itself always follows the language you pick; here you choose what else does." })
    W.Note(p, "Switch all four off and only UpsiUI is translated, the game stays as it is. Changes count after a reload.")
    local function Lang(key, label, tip)
      W.Check(p, label, tip, function() return C.global[key] ~= "0" end,
        function(v) C.global[key] = v and "1" or "0" pfUI.gui.settingChanged = true end)
    end
    Lang("langgame", "The game's windows and messages", "The game's own windows, buttons, tooltips, chat messages and red errors.")
    Lang("langnames", "Names and spell texts", "Names of items, spells, creatures, quests and zones, and what spells and items do.")
    Lang("langquests", "Quest texts and talk", "What quests, creatures and books say.")
    Lang("langaddons", "Other add-ons", "The windows and messages of your other add-ons, as far as UpsiUI knows the words.")
    W.Card(p, "Options window", { tip = "How this window itself looks (kept for your whole account)." })
    W.Check(p, "Octo mark behind the pages", "The faint octopus emblem behind every page.",
      function() return B.Store().mark ~= false end,
      function(v) B.Store().mark = v and true or false if O.PaintMark then O.PaintMark() end end)
    -- (4 Dec 2026) modules\octo-windows.lua
    W.Check(p, "Sharp window look", "The game's windows (spellbook, talents, character, quests, mail, vendors...) get a "
      .. "solid panel instead of a see-through one, a header with an emblem for each window, and sharp accent corners. "
      .. "Talents show the tree's painting and its name in the header. Off: UpsiUI's plain see-through panel.",
      function() return C.appearance.octowin ~= "0" end,
      function(v) C.appearance.octowin = v and "1" or "0" if pfUI.octowin then pfUI.octowin.Refresh() end end)
    -- (12 Dec 2026, JCriterio: "Can't find the option to darken the text box from dialogue and quests anywhere") it was
    -- only on pfUI's old Components > Skins page; here beside the other game-window look
    W.Check(p, "Dark quest and gossip window", "Quest and NPC talk windows get a dark page with light letters instead of the "
      .. "bright parchment. Shows the next time such a window opens.",
      function() return C.appearance.questdark == "1" end,
      function(v) C.appearance.questdark = v and "1" or "0" end)
    -- (25 Dec 2026) api\translate.lua: names come from the language's own add-on
    W.Check(p, "Item's English name in tooltips", "A small grey line under an item's tooltip with its English name, the one the auction house "
      .. "and other players use. Only with another language than English.",
      function() return C.global.langenglish == "1" end,
      function(v) C.global.langenglish = v and "1" or "0" if pfUI.lang then pfUI.lang.showenglish = v and pfUI.lang.lang and true or nil end end)
    -- (12 Dec 2026) the What / Why / How box at the top of every page (W.GUIDE)
    W.Check(p, "What / Why / How tips", "Three short lines at the top of every page: what it changes, why you would, and how. "
      .. "Off: they show when the mouse is on How it works.",
      function() return B.Store().guides and true or false end, function(v) W.SetGuides(v) end)
    -- (17 Nov 2026) the update window (updatenotify.lua) is optional like everything else
    W.Check(p, "Tell me when a new version is out", "A small window at every login while a newer UpsiUI is out "
      .. "(heard in your guild, group or on the realm): the OctoLauncher link, what to do, and what is new. Off: once a "
      .. "day while you are out of date. /octoupdate shows it any time.",
      function() return C.global.updatepopup ~= "0" end,
      function(v) C.global.updatepopup = v and "1" or "0" end)
    -- (3 Dec 2026, Discord: new features should be opt-in on existing installs) modules\octo-new.lua
    local NW = pfUI.octonew
    if NW and NW.Store then
      W.Check(p, "Mark new options", "After an update, options that are new glow gold and say NEW - on the setting, its "
        .. "card, its tab and its section - until you click them (or for 21 days). /upsinew lists them.",
        function() return not NW.Store().off end,
        function(v) NW.Store().off = (not v) and true or nil if NW.Paint then NW.Paint() end end)
      W.Check(p, "New features start on", "Off (the usual): a feature added by an update starts switched off on characters "
        .. "that already had UpsiUI, so nothing changes until you turn it on. On: new features start on, as on a new install.",
        function() return NW.AutoOn() end,
        function(v) NW.Store().autoon = v and true or nil end)
      W.Buttons(p, {
        { "Show me what's new", function()
          if not NW.ShowNext or not NW.ShowNext() then B:Print("nothing new to look at - every new option has been seen.") end
        end, 150, "Goes to the first option still marked NEW." },
        { "Mark all as seen", function() if NW.SeenAll then NW.SeenAll() end end, 130, "Takes every NEW mark away." },
      })
    end
    W.Card(p, "UI scale", { icon = "Interface\\Icons\\INV_Misc_Spyglass_02",
      tip = "How big everything on the screen is. Kept per character, and applied at every login." })
    local wait = CreateFrame("Frame")
    wait:Hide()
    wait:SetScript("OnUpdate", function()
      if GetTime() < this.at then return end
      this:Hide()
      if PP and PP.Set then PP.Set(this.v) end
    end)
    local function Later(v)
      wait.v, wait.at = v, GetTime() + .35
      wait:Show()
    end
    W.Slider(p, "Scale", "Drag, or click the number and type one. .5 to 1.15. After a change a box asks to keep it; it goes back by itself after 15 s.",
      .5, 1.15, .01, function() return UIParent:GetScale() end, Later,
      function(v) return string.format("%.2f", v) end)
    local function Pick(v) return function()
      if PP and PP.Set then PP.Set(v) end
      if O.Refresh then O:Refresh() end
    end end
    local perfect = PP and PP.Perfect and PP.Perfect()
    local list = {}
    if perfect then table.insert(list, { "Pixel perfect", Pick(perfect), 110 }) end
    table.insert(list, { "Small", Pick(.64), 70 })
    table.insert(list, { "Medium", Pick(.8), 70 })
    table.insert(list, { "Large", Pick(1), 70 })
    W.Buttons(p, list)
    W.Note(p, "Pixel perfect makes one game pixel one screen pixel" .. (perfect and (" (" .. string.format("%.2f", perfect) .. " on " .. (GetCVar("gxResolution") or "") .. ")") or "")
      .. ": the sharpest borders, but small on big screens.")
    if PP and PP.FixText then
      W.Buttons(p, { { "Fix missing letters", function() PP.FixText() end, 150,
        "Letters gone from texts, or texts cut to '...'? This draws all text again. The screen goes black for a moment. Also /fixtext." } })
    end
  end
  -- named profiles (pfUI_profiles is per account: every character sees them).
  -- (2 Dec 2026, Discord: loading a main's profile on a lowbie moved no meters, left the second
  -- chat panel off and kept the lowbie's chat channels) A profile now carries everything: the
  -- settings, the UI layouts (their saved spots; the old character's layouts put its own
  -- spots back at the next layout switch) and which chat window shows which chat / channels.
  O.prof = O.prof or {}
  function O.ProfileSave(name)
    if not name or name == "" then return end
    if pfUI.layouts and pfUI.layouts.SaveCurrent then pcall(pfUI.layouts.SaveCurrent) end
    local copy = CopyTable(C)
    if pfUI.chat and pfUI.chat.CaptureWindows then
      local ok, win = pcall(pfUI.chat.CaptureWindows)
      if ok then copy.chatwindows = win end
    end
    if copy.chat then copy.chat.restore = nil end
    pfUI_profiles[name] = copy
  end
  function O.ProfileLoad(name)
    local src = pfUI.Profile(name)
    if not src then return end
    local keep = { layouts = C.layouts }
    local frames = pfUI_config.unitframes
    _G.pfUI_config = CopyTable(src)
    -- (23 Dec 2026) your own click casting stays; a character without any takes the profile's
    local LY = pfUI.layouts
    if LY and LY.HasClicks and LY.HasClicks(frames) then LY.KeepClicks(frames, pfUI_config.unitframes) end
    -- (a profile saved before 2 Dec 2026 has no layouts: this character's saved layout spots go,
    -- so a layout switch cannot put the old frames back; each layout starts from the profile)
    if type(pfUI_config.layouts) ~= "table" then
      pfUI_config.layouts = keep.layouts
      if type(keep.layouts) == "table" then keep.layouts.saved = {} end
    end
    -- the chat windows are set after the reload (pfUI.chat reads chat.restore at login)
    pfUI_config.chat = pfUI_config.chat or {}
    pfUI_config.chat.restore = pfUI_config.chatwindows
    pfUI_config.chatwindows = nil
    -- (25 Nov 2026, code review: UpdateConfig only fills a value that is missing, and the copy already holds the
    -- profile's own name - so the old one stayed "current" and Save wrote to it) set them outright
    pfUI_config.global = pfUI_config.global or {}
    pfUI_config.global.profile = name
    pfUI:LoadConfig()
    ReloadUI()
  end
  local function ProfileCard(p)
    W.Card(p, "Profiles", { icon = "Interface\\Icons\\INV_Misc_Book_11",
      tip = "Named profiles are kept for your whole account: save one here, load it on any other character." })
    local function List()
      local out = {}
      for name in pairs(pfUI_profiles or {}) do table.insert(out, { key = name, label = name }) end
      table.sort(out, function(a, b) return a.label < b.label end)
      return out
    end
    W.Dropdown(p, "Profile", "Pick one, then Load, Save over it or Delete.", List,
      function()
        -- nothing picked yet: the profile in use, when it is a saved one
        if O.prof.pick == nil then
          local cur = C.global and C.global.profile
          if cur and pfUI_profiles and pfUI_profiles[cur] then O.prof.pick = cur end
        end
        return O.prof.pick
      end, function(v) O.prof.pick = v end)
    W.Buttons(p, {
      { "Load", function()
        local n = O.prof.pick
        if n and pfUI_profiles[n] then
          CreateQuestionDialog("Load profile '" .. n .. "'? The UI reloads; your UI layouts stay.", function() O.ProfileLoad(n) end)
        end
      end, 80, "This character takes the picked profile's settings (reloads)." },
      { "Load parts...", function()
        local n, S = O.prof.pick, pfUI.share
        if not (n and pfUI_profiles[n] and S and S.Pick and S.importPicked) then return end
        local rchat = C.chat.right.enable
        local prof = CopyTable(pfUI.Profile(n))
        S.Pick(T["Load profile"] .. " '" .. n .. "': " .. T["pick the features to apply"], prof, function(picked)
          S.importPicked(prof, picked)
          pfUI_config.global.profile = n
          if pfUI_config.chat and pfUI_config.chat.right then pfUI_config.chat.right.enable = rchat end
          ReloadUI()
        end)
      end, 110, "Pick which parts of the profile you want: bars, unit frames, chat and so on." },
      { "Save", function()
        local n = O.prof.pick
        if n then CreateQuestionDialog("Save your settings over profile '" .. n .. "'?", function() O.ProfileSave(n) end) end
      end, 80, "Your settings now go into the picked profile." },
      { "New profile", function()
        CreateQuestionDialog("A name for the new profile:", function()
          local name = string.gsub(this:GetParent().input:GetText() or "", "^%s*(.-)%s*$", "%1")
          if name ~= "" then
            O.ProfileSave(name)
            O.prof.pick = name
            if O.Refresh then O:Refresh() end
          end
        end, false, true)
      end, 110, "Saves your settings now under a new name." },
      { "Delete", function()
        local n = O.prof.pick
        if n and pfUI_profiles[n] then
          CreateQuestionDialog("Delete profile '" .. n .. "'?", function()
            pfUI_profiles[n] = nil
            O.prof.pick = nil
            if O.Refresh then O:Refresh() end
          end)
        end
      end, 80, "Removes the picked profile for every character." },
    })
    W.Buttons(p, { { "Share as text...", function() if pfShare then pfShare:Show() end end, 140,
      "A string to give to someone else (Export builds it - large settings take a few seconds)." } })
  end
  local general = BuildGeneral
  local function CharCard(p)
    W.Card(p, "Character window", { icon = "Interface\\Icons\\INV_Chest_Cloth_17",
      tip = "The character and inspect windows' look: a dark title shade with a thin line, your race's scenery behind the "
        .. "model and a square Enchants button. Off: UpsiUI's plain look. Takes a reload." })
    W.Check(p, "New character window look", nil, function() return C.appearance.charlook ~= "0" end,
      function(v) C.appearance.charlook = v and "1" or "0" pfUI.gui.settingChanged = true end)
    W.Check(p, "Move freely", "Off: other windows open beside it, as in the game. On: it stays where you put it and others "
      .. "can open on top. Takes a reload.", function() return C.appearance.charfree == "1" end,
      function(v) C.appearance.charfree = v and "1" or "0" pfUI.gui.settingChanged = true end)
  end
  BuildGeneral = function(p) general(p) ProfileCard(p) CharCard(p) end
  -- ("Scale, profiles and look": pfUI's own Settings > General is a different page, 1 Nov 2026)
  O:AddPage("Settings", "stgeneral", "Scale, profiles and look", BuildGeneral)

  -- ---------------------------------------------------------------- UI look (12 Dec 2026)
  -- User with the Octo skin picture: "Add this skin into our skins option ... look at octo ops how we did the colour
  -- changer ... when you click the cog in the top right it takes you to UI settings ... very similar menu to octo ops
  -- ... with our text colour picker". As OctoOps' Settings: Skin (pictures to pick), Colours (ready-made profiles and
  -- every shade), Text (the text colours). Kept per account in B.Store().skin / .colors, shown at once (W.ApplyLive).
  -- The cog left of the X opens this page.
  local ROLE_NAMES = {
    accent = "Accent", lineHi = "Bright edges", line = "Edges", bg = "Window", panel = "Header and sidebar",
    card = "Cards", head = "Card bars", btn = "Buttons", field = "Text boxes",
    title = "Titles", text = "Text", label = "Card names", dim = "Quiet text",
  }
  local PT = W.Paint
  local OWN_MAX = 5
  local function LookStore() return B.Store() end
  local function MyColors()
    local s = LookStore()
    if type(s.colors) ~= "table" then s.colors = {} end
    return s.colors
  end
  local function Own()
    local s = LookStore()
    if type(s.ownPaint) ~= "table" then s.ownPaint = {} end
    return s.ownPaint
  end
  local function Hex6(r, g, b)
    return string.format("%02X%02X%02X", math.floor(r * 255 + .5), math.floor(g * 255 + .5), math.floor(b * 255 + .5))
  end
  local function Same(a, b)
    if a.original or b.original then return a.original and b.original and true or false end
    return math.abs(a.hue - b.hue) < .6 and math.abs(a.strength - b.strength) < .006 and math.abs(a.bright - b.bright) < .006
      and a.blend == b.blend and a.trim == b.trim
  end
  local function Tip(f, title, text)
    f:SetScript("OnEnter", function()
      GameTooltip:SetOwner(this, "ANCHOR_RIGHT")
      GameTooltip:AddLine(title, 1, .82, 0)
      if text then GameTooltip:AddLine(text, 1, 1, 1, 1) end
      GameTooltip:Show()
    end)
    f:SetScript("OnLeave", function() GameTooltip:Hide() end)
  end

  -- every change: saved now, painted a moment later (at most ~16 times a second while a slider is dragged)
  local page
  local liveTick = CreateFrame("Frame")
  liveTick:Hide()
  liveTick:SetScript("OnUpdate", function()
    if (this.at or 0) > GetTime() then return end
    this:Hide()
    W.ApplyLive()
    if page and page.Show then page.Show() end
  end)
  local function Changed(now)
    liveTick.at = GetTime() + (now and 0 or .06)
    liveTick:Show()
  end
  local function Put(profile, now)
    LookStore().paint = profile
    Changed(now)
  end
  local function Edited()
    local p = PT.Copy(PT.Profile())
    p.original, p.name = nil, nil
    p.blend, p.trim = p.blend or "one", p.trim or "gold"
    return p
  end

  -- a small card: a name and six bands of the colours the profile makes
  local CARD_ROLES = { "panel", "head", "btn", "accent", "lineHi", "title" }
  local function ProfileCard(parent, x, y, w)
    local card = CreateFrame("Button", nil, parent)
    card:SetWidth(w)
    card:SetHeight(38)
    card:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    card.rim = card:CreateTexture(nil, "BACKGROUND")
    card.rim:SetAllPoints(card)
    local back = card:CreateTexture(nil, "BORDER")
    back:SetTexture(.045, .05, .05, 1)
    back:SetPoint("TOPLEFT", card, "TOPLEFT", 1, -1)
    back:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", -1, 1)
    card.title = W.Font(card:CreateFontString(nil, "OVERLAY"), 11, 1, 1, 1)
    card.title:SetPoint("TOPLEFT", card, "TOPLEFT", 6, -5)
    card.bands = {}
    local each = (w - 10) / table.getn(CARD_ROLES)
    for i = 1, table.getn(CARD_ROLES) do
      local band = card:CreateTexture(nil, "ARTWORK")
      band:SetPoint("BOTTOMLEFT", card, "BOTTOMLEFT", 5 + (i - 1) * each, 5)
      band:SetWidth(each)
      band:SetHeight(13)
      card.bands[i] = band
    end
    function card.Fill(profile, name, used)
      card.profile = profile
      card.title:SetText(name)
      for i = 1, table.getn(CARD_ROLES) do card.bands[i]:SetTexture(PT.Colour(CARD_ROLES[i], profile)) end
      if used then card.rim:SetTexture(.95, .95, .9, 1) else card.rim:SetTexture(.22, .23, .22, 1) end
      card:Show()
    end
    return card
  end

  -- a slider on a coloured track (plain textures, so a colour slider shows its real colours)
  local function Bar(parent, x, y, w, low, high, step, change)
    local s = CreateFrame("Slider", nil, parent)
    s:SetOrientation("HORIZONTAL")
    s:SetWidth(w)
    s:SetHeight(16)
    s:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    s:EnableMouse(true)
    local rim = s:CreateTexture(nil, "BACKGROUND")
    rim:SetTexture(0, 0, 0, 1)
    rim:SetPoint("TOPLEFT", s, "TOPLEFT", 0, -3)
    rim:SetPoint("BOTTOMRIGHT", s, "BOTTOMRIGHT", 0, 3)
    s.track = s:CreateTexture(nil, "BORDER")
    s.track:SetTexture(1, 1, 1, 1)
    s.track:SetPoint("TOPLEFT", s, "TOPLEFT", 1, -4)
    s.track:SetPoint("BOTTOMRIGHT", s, "BOTTOMRIGHT", -1, 4)
    local thumb = s:CreateTexture(nil, "OVERLAY")
    thumb:SetTexture(.96, .96, .92, 1)
    thumb:SetWidth(6)
    thumb:SetHeight(16)
    s:SetThumbTexture(thumb)
    s:SetMinMaxValues(low, high)
    s:SetValueStep(step)
    s.Put = function(v) s.quiet = true s:SetValue(v) s.quiet = nil end
    s:SetScript("OnValueChanged", function() if not s.quiet then change(s:GetValue()) end end)
    s:EnableMouseWheel(true)
    s:SetScript("OnMouseWheel", function() s:SetValue(s:GetValue() + (arg1 or 0) * math.max(step, (high - low) / 50)) end)
    return s
  end

  local function Swatch(parent, x, y, w, h, title)
    local sw = CreateFrame("Button", nil, parent)
    sw:SetWidth(w)
    sw:SetHeight(h)
    sw:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    local rim = sw:CreateTexture(nil, "BACKGROUND")
    rim:SetTexture(0, 0, 0, 1)
    rim:SetAllPoints(sw)
    sw.fill = sw:CreateTexture(nil, "ARTWORK")
    sw.fill:SetPoint("TOPLEFT", sw, "TOPLEFT", 1, -1)
    sw.fill:SetPoint("BOTTOMRIGHT", sw, "BOTTOMRIGHT", -1, 1)
    sw:SetScript("OnEnter", function()
      GameTooltip:SetOwner(this, "ANCHOR_RIGHT")
      GameTooltip:AddLine(title, 1, .82, 0)
      GameTooltip:AddLine("#" .. (this.code or ""), 1, 1, 1)
      GameTooltip:Show()
    end)
    sw:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return sw
  end

  -- a small picture of a skin: its four frame pictures in a square
  local function Mini(parent, key, size)
    local def = pfUI.xmas.SKINS[key]
    local m = CreateFrame("Frame", nil, parent)
    m:SetWidth(size)
    m:SetHeight(size)
    local bg = m:CreateTexture(nil, "BACKGROUND")
    bg:SetPoint("TOPLEFT", m, "TOPLEFT", size * 50 / 1024, -size * 174 / 1024)
    bg:SetPoint("BOTTOMRIGHT", m, "TOPLEFT", size * 974 / 1024, -size * 940 / 1024)
    local c = def.bgcolor or { .04, .085, .09 }
    bg:SetTexture(c[1], c[2], c[3], 1)
    for i = 0, 3 do
      local col, row = math.mod(i, 2), math.floor(i / 2)
      local t = m:CreateTexture(nil, "ARTWORK")
      t:SetTexture(def.art .. "frame" .. (i + 1))
      t:SetTexCoord(1 / 512, 511 / 512, 1 / 512, 511 / 512)
      t:SetWidth(size * 510 / 1024)
      t:SetHeight(size * 510 / 1024)
      t:SetPoint("TOPLEFT", m, "TOPLEFT", size * (2 + col * 510) / 1024, -size * (6 + row * 510) / 1024)
    end
    -- (an emblem over the frame: as high as the little picture lets it)
    if def.emblem then
      local over = CreateFrame("Frame", nil, m)
      over:SetWidth(size * def.emblem[3] / 1024)
      over:SetHeight(size * def.emblem[3] / 1024)
      over:SetPoint("CENTER", m, "TOPLEFT", size * def.emblem[1] / 1024, -size * math.max(def.emblem[2], def.emblem[3] / 2) / 1024)
      local e = over:CreateTexture(nil, "ARTWORK")
      e:SetTexture(def.art .. "emblem")
      e:SetAllPoints(over)
    end
    return m
  end

  local function BuildLook(p)
    page = p
    local shows = {}
    local function OnShow(fn) table.insert(shows, fn) end
    function p.Show() for _, fn in ipairs(shows) do fn() end end
    table.insert(p.items, { Refresh = function() p.Show() end })

    W.Heading(p, "UI look", { about = "The skin round this window and its colours, as in OctoOps' settings. "
      .. "The cog at the top right opens this page. Every change shows at once." })
    O.CardTabs(p, {
      { "skin", "Skin", "INV_Misc_Gem_Variety_01", { "Skin" } },
      { "colours", "Colours", "INV_Fabric_Silk_02", { "Profiles", "Pick any colour", "Every shade it uses", "My profiles" } },
      { "glow", "Glow", "Spell_Holy_HolyNova", { "Glow on new things", "Glow colour", "Movement" } },
      { "text", "Text", "INV_Scroll_03", { "This window's text", "Text colours" } },
      { "sizes", "Sizes", "INV_Misc_Spyglass_03", { "All windows", "Each window" } },
    })

    -- ------------------------------------------------ Skin
    W.Card(p, "Skin", { basic = true, tip = "The frame round the options window." })
    local row = W.Row(p, math.ceil(table.getn(pfUI.xmas.SKIN_ORDER) / 4) * 250 - 12)
    local tw = math.floor((W.CW - 3 * 12) / 4)
    local tiles = {}
    for i, key in ipairs(pfUI.xmas.SKIN_ORDER) do
      local b = W.Button(row, "", tw, 238)
      b:SetPoint("TOPLEFT", row, "TOPLEFT", math.mod(i - 1, 4) * (tw + 12), -math.floor((i - 1) / 4) * 250)
      b.key = key
      local mini = Mini(b, key, 204)
      mini:SetPoint("TOP", b, "TOP", 0, -6)
      b.label:ClearAllPoints()
      b.label:SetPoint("BOTTOM", b, "BOTTOM", 0, 8)
      b:SetText(pfUI.xmas.SKINS[key].name)
      b:SetScript("OnClick", function()
        LookStore().skin = this.key
        Changed(true)
      end)
      table.insert(tiles, b)
    end
    OnShow(function() for _, t in ipairs(tiles) do W.Lit(t, pfUI.xmas.Skin() == t.key) end end)

    -- ------------------------------------------------ Profiles
    W.Card(p, "Profiles", { basic = true, tip = "Ready-made colours. Click one to use it." })
    local prow = W.Row(p, 86)
    local presets = {}
    local cw = 0
    OnShow(function()
      local cur = PT.Profile()
      for i, card in ipairs(presets) do
        local pr = PT.Copy(PT.PRESETS[i])
        card.Fill(pr, pr.name, Same(pr, cur))
      end
    end)
    local function Lay(holder, n, cards, y0, make)
      local w = math.floor((holder:GetWidth() or 600) / 5)
      for i = 1, n do
        cards[i] = make(ProfileCard(holder, math.mod(i - 1, 5) * w, y0 - math.floor((i - 1) / 5) * 43, w - 5), i)
      end
      return w
    end
    cw = Lay(prow, table.getn(PT.PRESETS), presets, 0, function(card, i)
      card:SetScript("OnClick", function() Put(PT.Copy(PT.PRESETS[i]), true) end)
      Tip(card, PT.PRESETS[i].name, PT.PRESETS[i].tip or "Click to use these colours.")
      return card
    end)

    -- ------------------------------------------------ Pick any colour
    W.Card(p, "Pick any colour", { basic = true, tip = "Drag the colour, its strength and brightness; every shade follows." })
    local crow = W.Row(p, 76)
    local bw = math.floor((crow:GetWidth() or 600) * .6)
    local bars = {}
    local names = { "Colour", "Strength", "Brightness" }
    local function SetHSV(h, s, v, now)
      local pr = Edited()
      pr.hue, pr.strength, pr.bright = h, s, v
      Put(pr, now)
    end
    for part = 1, 3 do
      local fs = W.Font(crow:CreateFontString(nil, "OVERLAY"), 12, K.label[1], K.label[2], K.label[3])
      fs:SetPoint("TOPLEFT", crow, "TOPLEFT", 0, -3 - (part - 1) * 24)
      fs:SetText(names[part])
      local pp = part
      bars[part] = Bar(crow, 90, -(part - 1) * 24, bw - 90, 0, part == 1 and 359 or 1, part == 1 and 1 or .01, function(v)
        local cur = PT.Profile()
        local h, s, b = cur.hue, cur.strength, cur.bright
        if pp == 1 then h = v elseif pp == 2 then s = v else b = v end
        SetHSV(h, s, b)
      end)
    end
    local rainbow = bars[1]
    rainbow.track:Hide()
    local piece = (bw - 92) / 6
    for step = 0, 5 do
      local part = rainbow:CreateTexture(nil, "BORDER")
      part:SetTexture(1, 1, 1, 1)
      part:SetPoint("TOPLEFT", rainbow, "TOPLEFT", 1 + step * piece, -4)
      part:SetPoint("BOTTOMLEFT", rainbow, "BOTTOMLEFT", 1 + step * piece, 4)
      part:SetWidth(piece)
      local r, g, b = PT.FromHSV(step * 60, .85, .95)
      local r2, g2, b2 = PT.FromHSV(step * 60 + 60, .85, .95)
      part:SetGradient("HORIZONTAL", r, g, b, r2, g2, b2)
    end
    local word = W.Font(crow:CreateFontString(nil, "OVERLAY"), 12, 1, 1, 1)
    word:SetPoint("TOPLEFT", crow, "TOPLEFT", bw + 20, -3)
    local cl = W.Font(crow:CreateFontString(nil, "OVERLAY"), 12, K.label[1], K.label[2], K.label[3])
    cl:SetPoint("TOPLEFT", crow, "TOPLEFT", bw + 20, -29)
    cl:SetText("Colour code")
    local code = CreateFrame("EditBox", nil, crow)
    code:SetAutoFocus(false)
    code:SetFontObject(ChatFontNormal)
    code:SetWidth(80)
    code:SetHeight(22)
    code:SetPoint("TOPLEFT", crow, "TOPLEFT", bw + 110, -24)
    code:SetTextInsets(6, 4, 0, 0)
    code:SetMaxLetters(7)
    W.Flat(code, K.field, 1, K.line)
    code:SetScript("OnEscapePressed", function() this:ClearFocus() p.Show() end)
    code:SetScript("OnEnterPressed", function()
      local _, _, r, g, b = string.find(this:GetText() or "", "^#?(%x%x)(%x%x)(%x%x)$")
      this:ClearFocus()
      if r then
        local h, s, v = PT.ToHSV(tonumber(r, 16) / 255, tonumber(g, 16) / 255, tonumber(b, 16) / 255)
        SetHSV(h, s, v, true)
      else
        p.Show()
      end
    end)
    Tip(code, "Colour code", "Type a colour like 2E8B57 and press Enter. The whole profile is built from it.")
    OnShow(function()
      local cur = PT.Profile()
      bars[1].Put(cur.hue)
      bars[2].Put(cur.strength)
      bars[3].Put(cur.bright)
      local r, g, b = PT.FromHSV(cur.hue, 1, .95)
      bars[2].track:SetGradient("HORIZONTAL", .5, .5, .5, r, g, b)
      bars[3].track:SetGradient("HORIZONTAL", .05, .05, .05, r, g, b)
      word:SetText(cur.original and "The original colours" or
        (PT.ColourName(cur.hue, cur.strength) .. ", " .. math.floor(cur.hue + .5) .. " degrees"))
      code:SetText(Hex6(PT.FromHSV(cur.hue, cur.strength, cur.bright)))
    end)

    -- ------------------------------------------------ Every shade it uses
    W.Card(p, "Every shade it uses", { tip = "Point at one to see where it is used." })
    local srow = W.Row(p, 150)
    local top = { "field", "bg", "panel", "card", "head", "line" }
    local bottom = { "btn", "lineHi", "accent", "label", "title" }
    local sws = {}
    local function ShadeRow(list, y, h)
      local each = math.floor((srow:GetWidth() or 600) / table.getn(list))
      for i, role in ipairs(list) do
        table.insert(sws, { Swatch(srow, (i - 1) * each, y, each - 2, h, ROLE_NAMES[role]), role })
      end
    end
    ShadeRow(top, 0, 34)
    ShadeRow(bottom, -38, 24)
    local hint = W.Font(srow:CreateFontString(nil, "OVERLAY"), 11, K.dim[1], K.dim[2], K.dim[3])
    hint:SetPoint("TOPLEFT", srow, "TOPLEFT", 0, -68)
    hint:SetText("Top row: the window, dark to bright. Bottom row: buttons and trim.")
    local bl = W.Font(srow:CreateFontString(nil, "OVERLAY"), 12, K.label[1], K.label[2], K.label[3])
    bl:SetPoint("TOPLEFT", srow, "TOPLEFT", 0, -98)
    bl:SetText("Button colour")
    local tl = W.Font(srow:CreateFontString(nil, "OVERLAY"), 12, K.label[1], K.label[2], K.label[3])
    tl:SetPoint("TOPLEFT", srow, "TOPLEFT", 0, -126)
    tl:SetText("Trim")
    local blends, trims = {}, {}
    for i, bd in ipairs(PT.BLENDS) do
      local key = bd.key
      local b = W.Button(srow, bd.name, 100, 22)
      b:SetPoint("TOPLEFT", srow, "TOPLEFT", 110 + (i - 1) * 104, -92)
      b:SetScript("OnClick", function() local pr = Edited() pr.blend = key Put(pr, true) end)
      Tip(b, bd.name, bd.tip)
      blends[i] = b
    end
    for i, tr in ipairs(PT.TRIMS) do
      local key = tr.key
      local b = W.Button(srow, tr.name, 76, 22)
      b:SetPoint("TOPLEFT", srow, "TOPLEFT", 110 + (i - 1) * 80, -120)
      b:SetScript("OnClick", function() local pr = Edited() pr.trim = key Put(pr, true) end)
      Tip(b, tr.name, key == "match" and "Edges and captions take a soft shade of the main colour." or
        "Edges and captions in " .. string.lower(tr.name) .. ".")
      trims[i] = b
    end
    OnShow(function()
      local cur = PT.Profile()
      for _, s in ipairs(sws) do
        local r, g, b = PT.Colour(s[2], cur)
        s[1].fill:SetTexture(r, g, b, 1)
        s[1].code = Hex6(r, g, b)
      end
      for i, b in ipairs(blends) do W.Lit(b, not cur.original and cur.blend == PT.BLENDS[i].key) end
      for i, b in ipairs(trims) do W.Lit(b, not cur.original and cur.trim == PT.TRIMS[i].key) end
    end)

    -- ------------------------------------------------ My profiles
    W.Card(p, "My profiles", { tip = "Click to use one. Right-click removes it." })
    local orow = W.Row(p, 76)
    local own = {}
    Lay(orow, OWN_MAX, own, 0, function(card, i)
      card:RegisterForClicks("LeftButtonUp", "RightButtonUp")
      card:SetScript("OnClick", function()
        if arg1 == "RightButton" then
          table.remove(Own(), i)
          p.Show()
        else
          Put(PT.Copy(card.profile), true)
        end
      end)
      Tip(card, "My profile", "Click to use it. Right-click to remove it.")
      return card
    end)
    local none = W.Font(orow:CreateFontString(nil, "OVERLAY"), 11, K.dim[1], K.dim[2], K.dim[3])
    none:SetPoint("TOPLEFT", orow, "TOPLEFT", 0, -8)
    none:SetText("Nothing saved yet. Pick colours you like, then press Save these colours.")
    local save = W.Button(orow, "Save these colours", 150, 22)
    save:SetPoint("TOPRIGHT", orow, "TOPRIGHT", 0, -48)
    save:SetScript("OnClick", function()
      local list, pr = Own(), PT.Copy(PT.Profile())
      if pr.original or table.getn(list) >= OWN_MAX then return end
      pr.name = PT.ColourName(pr.hue, pr.strength) .. " " .. (table.getn(list) + 1)
      table.insert(list, pr)
      p.Show()
    end)
    Tip(save, "Save these colours", "Keeps the colours above as one of your own profiles (up to " .. OWN_MAX .. ").")
    OnShow(function()
      local list, cur = Own(), PT.Profile()
      for i = 1, OWN_MAX do
        if list[i] then own[i].Fill(list[i], list[i].name, Same(list[i], cur)) else own[i]:Hide() end
      end
      if list[1] then none:Hide() else none:Show() end
      if cur.original or table.getn(list) >= OWN_MAX then save:Disable() else save:Enable() end
    end)

    -- ------------------------------------------------ Glow (12 Dec 2026, OctoOps' Settings > Glow)
    local GL = pfUI.glow
    if GL then
      W.Card(p, "Glow on new things", { basic = true, tip = "How NEW options light up until you click them. Click a style to use it." })
      local grow = W.Row(p, 2 * 76)
      local gw = math.floor(((grow:GetWidth() or 760) - 4 * 8) / 5)
      local tilesG = {}
      for i, st in ipairs(GL.STYLES) do
        local key = st.key
        local tile = CreateFrame("Button", nil, grow)
        tile:SetWidth(gw)
        tile:SetHeight(70)
        tile:SetPoint("TOPLEFT", grow, "TOPLEFT", math.mod(i - 1, 5) * (gw + 8), -math.floor((i - 1) / 5) * 76)
        W.Flat(tile, { .03, .035, .04 }, 1, K.line)
        local demo = CreateFrame("Frame", nil, tile)
        demo:SetWidth(gw - 50)
        demo:SetHeight(24)
        demo:SetPoint("TOP", tile, "TOP", 0, -12)
        W.Flat(demo, K.btn, 1, K.line)
        local g = GL.New(demo)
        GL.Light(g, true, key)
        local name = W.Font(tile:CreateFontString(nil, "OVERLAY"), 11, 1, 1, 1)
        name:SetPoint("BOTTOM", tile, "BOTTOM", 0, 6)
        name:SetText(st.name)
        tile.key = key
        tile:SetScript("OnClick", function() GL.Config().style = this.key p.Show() end)
        Tip(tile, st.name, st.tip .. " Click to use it.")
        table.insert(tilesG, tile)
      end
      OnShow(function()
        for _, t in ipairs(tilesG) do
          local on = GL.Config().style == t.key
          local c = on and K.accent or K.line
          t:SetBackdropBorderColor(c[1], c[2], c[3], 1)
        end
      end)

      W.Card(p, "Glow colour", { tip = "The NEW marks' colour. Match my colours = the window's accent." })
      local gcrow = W.Row(p, 104)
      local match = W.Button(gcrow, "Match my colours", 150, 24)
      match:SetPoint("TOPLEFT", gcrow, "TOPLEFT", 0, 0)
      match:SetScript("OnClick", function() GL.Config().colour = "match" p.Show() end)
      local QUICK = { { .25, 1, .38 }, { .2, .9, 1 }, { .3, .5, 1 }, { .72, .45, 1 }, { 1, .4, .8 }, { 1, .25, .25 }, { 1, .55, .15 }, { 1, .82, .25 }, { 1, 1, 1 } }
      for i, qc in ipairs(QUICK) do
        local col = qc
        local sw = CreateFrame("Button", nil, gcrow)
        sw:SetWidth(32)
        sw:SetHeight(24)
        sw:SetPoint("TOPLEFT", gcrow, "TOPLEFT", 162 + (i - 1) * 38, 0)
        local rim = sw:CreateTexture(nil, "BACKGROUND")
        rim:SetTexture(0, 0, 0, 1)
        rim:SetAllPoints(sw)
        local fill = sw:CreateTexture(nil, "ARTWORK")
        fill:SetTexture(col[1], col[2], col[3], 1)
        fill:SetPoint("TOPLEFT", sw, "TOPLEFT", 1, -1)
        fill:SetPoint("BOTTOMRIGHT", sw, "BOTTOMRIGHT", -1, 1)
        sw:SetScript("OnClick", function() GL.Config().colour = { col[1], col[2], col[3] } p.Show() end)
      end
      local gbars = {}
      local gnames = { "Colour", "Strength", "Brightness" }
      local gbw = math.floor((gcrow:GetWidth() or 700) * .75)
      for part = 1, 3 do
        local fs = W.Font(gcrow:CreateFontString(nil, "OVERLAY"), 12, K.label[1], K.label[2], K.label[3])
        fs:SetPoint("TOPLEFT", gcrow, "TOPLEFT", 0, -35 - (part - 1) * 24)
        fs:SetText(gnames[part])
        local pp = part
        gbars[part] = Bar(gcrow, 90, -32 - (part - 1) * 24, gbw - 90, 0, part == 1 and 359 or 1, part == 1 and 1 or .01, function(v)
          local c = GL.Colour()
          local h, s, b = PT.ToHSV(c[1], c[2], c[3])
          if pp == 1 then h = v elseif pp == 2 then s = v else b = v end
          local r, g, bb = PT.FromHSV(h, s, b)
          GL.Config().colour = { r, g, bb }
          p.Show()
        end)
      end
      local grb = gbars[1]
      grb.track:Hide()
      local gpiece = (gbw - 92) / 6
      for step = 0, 5 do
        local part = grb:CreateTexture(nil, "BORDER")
        part:SetTexture(1, 1, 1, 1)
        part:SetPoint("TOPLEFT", grb, "TOPLEFT", 1 + step * gpiece, -4)
        part:SetPoint("BOTTOMLEFT", grb, "BOTTOMLEFT", 1 + step * gpiece, 4)
        part:SetWidth(gpiece)
        local r, g, b = PT.FromHSV(step * 60, .85, .95)
        local r2, g2, b2 = PT.FromHSV(step * 60 + 60, .85, .95)
        part:SetGradient("HORIZONTAL", r, g, b, r2, g2, b2)
      end
      OnShow(function()
        local c = GL.Colour()
        local h, s, b = PT.ToHSV(c[1], c[2], c[3])
        gbars[1].Put(h)
        gbars[2].Put(s)
        gbars[3].Put(b)
        local r, g, bb = PT.FromHSV(h, 1, 1)
        gbars[2].track:SetGradient("HORIZONTAL", .5, .5, .5, r, g, bb)
        gbars[3].track:SetGradient("HORIZONTAL", .05, .05, .05, r, g, bb)
        W.Lit(match, GL.Config().colour == "match")
      end)

      W.Card(p, "Movement", { tip = "How fast, how big and how bright the glows are." })
      W.Slider(p, "Speed", "How fast the glows move.", .25, 3, .05, function() return GL.Config().speed end,
        function(v) GL.Config().speed = v end, function(v) return math.floor(v * 100 + .5) .. "%" end)
      W.Slider(p, "Size", "How far the glows reach.", .5, 2, .05, function() return GL.Config().size end,
        function(v) GL.Config().size = v end, function(v) return math.floor(v * 100 + .5) .. "%" end)
      W.Slider(p, "Intensity", "How bright the glows are.", .2, 1.5, .05, function() return GL.Config().bright end,
        function(v) GL.Config().bright = v end, function(v) return math.floor(v * 100 + .5) .. "%" end)
      W.Buttons(p, { { "Show demo", function()
        -- the header buttons light up for six seconds in the picked glow
        local list = X and X.headList or {}
        for _, b in ipairs(list) do
          b.demoGlow = b.demoGlow or GL.New(b)
          b.demoGlow.start = GetTime()
          GL.Light(b.demoGlow, true)
        end
        local stop = CreateFrame("Frame")
        stop.at = GetTime() + 6
        stop:SetScript("OnUpdate", function()
          if GetTime() < this.at then return end
          this:SetScript("OnUpdate", nil)
          for _, b in ipairs(list) do if b.demoGlow then GL.Light(b.demoGlow, false) end end
        end)
      end, 150, "Lights the buttons at the top of this window for six seconds." } })
    end

    -- ------------------------------------------------ Text: only this window's own (every text of the UI: Text & fonts)
    -- (15 Dec 2026, Ervi) the words of this window and pfUI Octo's other windows bigger, the window's size kept
    W.Card(p, "This window's text", { basic = true, tip = "Bigger letters in this window and UpsiUI's other windows, without making the windows bigger. Good when Window Scale is low to fit your screen." })
    W.Slider(p, "Text size", "How big the words in UpsiUI's windows are. The windows stay the same size.", W.TEXT_MIN, W.TEXT_MAX, .05,
      function() return W.TextScale() end, function(v) W.SetTextScale(v) end, function(v) return math.floor(v * 100 + .5) .. "%" end)
    W.Buttons(p, { { "Text of the whole UI", function() O:Open("sttext") end, 170, "Fonts, style, size and colour of everything else: Text & fonts." } })

    -- ------------------------------------------------ Sizes (12 Dec 2026, OctoOps' Settings > Sizes) pfUI's own windows
    local SZ = pfUI.winsizes
    if SZ then
      W.Card(p, "All windows", { basic = true, tip = "Every window below at once." })
      W.Slider(p, "Every window", "Bigger or smaller, all of UpsiUI's windows.", .5, 1.6, .05, function() return SZ.Get("all") end,
        function(v) SZ.Set("all", v) end, function(v) return math.floor(v * 100 + .5) .. "%" end)
      W.Card(p, "Each window", { tip = "One window at a time, on top of Every window. It shows the next time the window opens (or at once if it is open)." })
      for _, wn in ipairs(SZ.LIST) do
        local key = wn[1]
        W.Slider(p, wn[2], wn[3], .5, 1.6, .05, function() return SZ.Get(key) end,
          function(v) SZ.Set(key, v) end, function(v) return math.floor(v * 100 + .5) .. "%" end)
      end
      W.Buttons(p, { { "All back to 100%", function() SZ.Reset() W.Refresh(p) end, 170 } })
    end

    W.Card(p, "Text colours", { basic = true, tip = "The colours of the words in this window. Right-click a colour: back to the profile's." })
    for _, role in ipairs({ "title", "text", "label", "dim" }) do
      local rr = role
      W.Color(p, ROLE_NAMES[rr], nil,
        function() local c = K[rr] return c[1], c[2], c[3] end,
        function(r, g, b) MyColors()[rr] = { r, g, b } Changed() end,
        function() return { PT.Colour(rr, PT.Profile()) } end)
    end
    W.Buttons(p, { { "Text back to the profile's colours", function()
      local mine = MyColors()
      for k in pairs(mine) do mine[k] = nil end
      Changed(true)
    end, 260 } })
    p.Show()
    W.Done(p)
  end
  O:AddPage("Art", "stlook", "Window skins", BuildLook)

  -- ---------------------------------------------------------------- Blizzard UI
  -- (1 Nov 2026, user: "a Blizzard UI tab on the side ... a hard switch that moves
  -- everything to blizzard unlocked to move and make how you want with all the pfUI
  -- functionability"). One switch for every part, each part on its own below, and
  -- Move frames: the game's own frames get boxes too while they are Blizzard's.
  local function BuildBlizz(p)
    local BZ = pfUI.blizz
    W.Heading(p, "Blizzard UI", { about = "The game's own frames - player and target, action bars, minimap, buffs, "
      .. "chat and the rest - instead of UpsiUI's, with everything UpsiUI adds (meters, combat text, gear sets, "
      .. "specs, nameplate extras...) still on. Blizzard's frames move in Move frames like UpsiUI's, and each UI layout "
      .. "keeps its own places. Changes at once, no reload; Esc menu > \"UpsiUI: undo Blizzard\" always goes back." })
    if not BZ or not BZ.PickAll then
      W.Note(p, "This needs UpsiUI's Blizzard switches (module octo-blizzard), which are off.")
      return
    end
    W.Card(p, "The whole UI", { icon = "Interface\\Icons\\INV_Misc_Book_09",
      tip = "Every part at once. Switching to Blizzard's asks to be kept: not kept within 15 s, it goes back by itself." })
    W.Buttons(p, {
      { "Everything Blizzard's", function() BZ.PickAll(true) if O.Refresh then O:Refresh() end end, 170,
        "Every part to the game's own frames (kept only when you say so).", role = "pick" },
      { "Everything UpsiUI's", function() BZ.PickAll(false) if O.Refresh then O:Refresh() end end, 170,
        "Every part back to UpsiUI's frames.", role = "go" },
      { "Move frames", function() if pfUI.unlock then pfUI.unlock:Show() end end, 120,
        "Boxes on every frame, Blizzard's too: drag them where you want them.", role = "open" },
    })
    W.Live(p, function()
      local n, all = 0, 0
      for _, id in ipairs(BZ.ORDER) do
        if BZ.S and BZ.S[id] then
          all = all + 1
          if BZ.IsBlizz(id) then n = n + 1 end
        end
      end
      return "Blizzard's now: |cffffffff" .. n .. " of " .. all .. "|r parts"
    end, 1)

    W.Card(p, "Each part", { icon = "Interface\\Icons\\INV_Misc_Gear_01",
      tip = "Ticked: the game's own frames for that part. The same switches sit at the top of each part's page." })
    for _, id in ipairs(BZ.ORDER) do
      local s = BZ.S and BZ.S[id]
      if s then
        local key = id
        W.Check(p, "Blizzard's " .. string.lower(s.label), nil, function() return BZ.IsBlizz(key) end,
          function(v) BZ.Pick(key, v and "blizz" or "octo") end)
      end
    end
  end
  O:AddPage("Blizzard UI", "blizzui", "Blizzard UI", BuildBlizz)

  -- ---------------------------------------------------------------- ways in
  -- (23 Nov 2026, Barbeque_Squirrel: with the Game Menu skin off, the pfUI button in the Esc menu was gone -
  -- the skin made it.) The Esc menu button is made here, always; the skin only restyles it. And a minimap
  -- button (C.global.mmbutton, drag round the map, angle C.global.mmangle; pfUI's addon button bar takes it in
  -- like any other).
  if GameMenuFrame and GameMenuButtonOptions and not GameMenuButtonPFUI then
    local mb = CreateFrame("Button", "GameMenuButtonPFUI", GameMenuFrame, "GameMenuButtonTemplate")
    mb:SetPoint("TOP", 0, -10)
    mb:SetText(T["|cff33b3ffUpsi|cffffffffUI|cffcccccc Config"])
    mb:SetScript("OnClick", function()
      pfUI.gui:Show()
      HideUIPanel(GameMenuFrame)
    end)
    local point, relativeTo, relativePoint, xOffset, yOffset = GameMenuButtonOptions:GetPoint()
    GameMenuButtonOptions:SetPoint(point, relativeTo, relativePoint, xOffset, (yOffset or 0) - 22)
    GameMenuFrame:SetHeight(GameMenuFrame:GetHeight() + 22)
  end

  if Minimap and not pfUIMinimapButton then
    local mm = CreateFrame("Button", "pfUIMinimapButton", Minimap)
    mm:SetWidth(26)
    mm:SetHeight(26)
    mm:SetFrameStrata("MEDIUM")
    mm:SetFrameLevel((Minimap:GetFrameLevel() or 1) + 8)
    -- (4 Dec 2026, user: "make it square as it should be with pfUI no matter what") a pfUI square:
    -- pfUI's backdrop round the button, the icon filling it, a flat highlight - nothing round
    CreateBackdrop(mm, nil, true)
    mm.icon = mm:CreateTexture(nil, "ARTWORK")
    mm.icon:SetPoint("TOPLEFT", mm, "TOPLEFT", 1, -1)
    mm.icon:SetPoint("BOTTOMRIGHT", mm, "BOTTOMRIGHT", -1, 1)
    mm.icon:SetTexture("Interface\\Icons\\INV_Misc_Gear_01")
    mm.icon:SetTexCoord(.08, .92, .08, .92)
    mm.hl = mm:CreateTexture(nil, "HIGHLIGHT")
    mm.hl:SetTexture("Interface\\Buttons\\WHITE8X8")
    mm.hl:SetVertexColor(1, 1, 1, .15)
    mm.hl:SetAllPoints(mm.icon)
    mm:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    mm:RegisterForDrag("LeftButton")
    mm:SetScript("OnDragStart", function() this.dragging = true end)
    mm:SetScript("OnDragStop", function() this.dragging = nil end)
    mm:SetScript("OnUpdate", function()
      if not this.dragging then return end
      local mx, my = Minimap:GetCenter()
      local cx, cy = GetCursorPosition()
      local s = Minimap:GetEffectiveScale()
      C.global.mmangle = tostring(math.floor(math.deg(math.atan2(cy / s - my, cx / s - mx))))
      O.PlaceMinimap()
    end)
    mm:SetScript("OnClick", function()
      if arg1 == "RightButton" then
        if pfUI.unlock then if pfUI.unlock:IsShown() then pfUI.unlock:Hide() else pfUI.unlock:Show() end end
      elseif g:IsShown() then g:Hide() else g:Show() end
    end)
    mm:SetScript("OnEnter", function()
      GameTooltip:SetOwner(this, "ANCHOR_LEFT")
      GameTooltip:AddLine("UpsiUI", K.title[1], K.title[2], K.title[3])
      GameTooltip:AddLine("Click: options", 1, 1, 1)
      GameTooltip:AddLine("Right-click: move frames", 1, 1, 1)
      GameTooltip:AddLine("Drag: move this button", .7, .7, .7)
      GameTooltip:Show()
    end)
    mm:SetScript("OnLeave", function() GameTooltip:Hide() end)
    O.minimap = mm
    function O.PlaceMinimap()
      -- (in the addon button bar: it places it there)
      if mm:GetParent() ~= Minimap then return end
      local a = math.rad(tonumber(C.global.mmangle) or 160)
      local r = (Minimap:GetWidth() or 140) / 2 + 6
      mm:ClearAllPoints()
      mm:SetPoint("CENTER", Minimap, "CENTER", math.cos(a) * r, math.sin(a) * r)
    end
    function O.ShowMinimap()
      if C.global.mmbutton == "0" then mm:Hide() else mm:Show() O.PlaceMinimap() end
    end
    O.ShowMinimap()
  end

  -- ---------------------------------------------------------------- open / close

  if W.ApplyPalette then W.ApplyPalette() end -- (other windows made at login take their colours from it too)
  O.canBuild = true
  -- (made just before the window shows, so its parts are there when it does)
  g.Show = function(self)
    self.Show = nil
    O.Shell()
    self:Show()
  end

  local onShow = g:GetScript("OnShow")
  g:SetScript("OnShow", function()
    O.Shell()
    -- (26 Nov 2026) the options pages that waited at login start now, before the list is made
    O.starting = true
    local late = pfUI.StartDeferred and pfUI.StartDeferred()
    O.starting = nil
    if late then O.navCount = nil end
    if onShow then onShow() end
    -- categories added since (late modules, the search page) join the list
    -- (stand-in pages for switched-off features, once every module has run)
    if not O.standinsAdded then
      O.standinsAdded, O.starting = true, true
      O:AddStandIns()
      O.starting = nil
    end
    if O.navCount ~= O:CountLegacy() or not rawget(O, "groups") then O:BuildNav() end
    O.first = O.first or (O.octo[1] and O.octo[1][2][1] and ("o:" .. O.octo[1][2][1][1]))
    O:RefreshQuick()
    O:LayoutNav()
    O:PaintPower()
    if not O.opening then O:Select(O.current) end
  end)
  local onHide = g:GetScript("OnHide")
  g:SetScript("OnHide", function()
    W.CloseMenus()
    if onHide then onHide() end
  end)
end)
