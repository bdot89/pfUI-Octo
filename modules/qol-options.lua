if UpsiUI_Skip then return end pfUI:RegisterModule("qol-options", "vanilla:tbc", function ()
  -- pfUI Octo :: the Quality of Life section (8 Nov 2026; user with
  -- EllesmereUI's Quality of Life page: "can we get a QoL section like this
  -- adding all of our QoL into one page simple easy to find and navigate raid
  -- markers auto loot everything in here"). Every small helper that was spread
  -- over Settings, Bags, Loot, Tooltip, the module list and its own pages:
  --   QoL          vendor, loot, map, tooltips, screen glow, errors and the
  --                helpers that had no switch but the module list
  --   Raid Tools   the Raid Tools window (raidtools.lua), WeirdUtils' markers
  --   Screenshots  pfUI's automatic screenshots
  --   Auto Loot    its own page, listed in this section (O.NAV)
  -- The same settings stay where they were too; these are the same keys.
  local OU = pfUI.octoui
  local W = OU and OU.W
  local O = OU and OU.Options
  if not W or not O or not O.AddPage then return end

  -- pfUI reads most of these at load: a change offers the reload
  local function Reload() if pfUI.gui then pfUI.gui.settingChanged = true end end
  local function Group(a, b) return function() return b and C[a][b] or C[a] end end
  local function Chk(p, label, desc, a, b, key, after)
    -- (a settings group this client's config lacks: no row)
    if not C[a] or (b and not C[a][b]) then return end
    return O.PfChk(p, label, desc, Group(a, b), key, after or Reload)
  end
  local function Mod(p, label, desc, name)
    local sw = O.ModuleSwitch(name, label)
    return W.Check(p, label, desc .. " (Takes a reload.)", sw[1], sw[2])
  end
  local function Drop(p, label, desc, options, a, b, key, after)
    return W.Dropdown(p, label, desc, options, function() return Group(a, b)()[key] end, function(v)
      Group(a, b)()[key] = v
      if after then after(v) else Reload() end
    end)
  end

  -- ---------------------------------------------------------------- QoL
  local function BuildQoL(p)
    W.Heading(p, "Quality of life", { about = "The small helpers in one place: vendor and loot, the map, tooltips, "
      .. "screen glows, error messages, and helpers that are whole modules. Each setting is in one place only." })
    -- (19 Nov 2026) Demo mode has its own row in the sidebar (More); a way there from here too
    -- (24 Nov 2026) Frame fade, its own tab (framefade-options.lua): a way there from the top of this page
    local tiles = {}
    if pfUI.demo then
      table.insert(tiles, { "Raid demo", "A pretend raid with your settings", "Interface\\Icons\\INV_Misc_Head_Dragon_01", function() pfUI.demo.Start("raid") end, "go" })
      table.insert(tiles, { "Target dummy demo", "Every rank and crest in turn", "Interface\\Icons\\INV_Misc_Bone_HumanSkull_01", function() pfUI.demo.Start("dummy") end, "go" })
      table.insert(tiles, { "Demo mode page", "All demos and their settings", "Interface\\Icons\\INV_Misc_Spyglass_03", function() O:Open("demo") end, "open" })
    end
    if pfUI.framefade then
      table.insert(tiles, { "Frame fade", "A clean screen while nothing is going on", "Interface\\Icons\\Spell_Nature_Invisibilty", function() O:Open("framefade") end, "open" })
    end
    -- (1 Jan 2027, Discord - Fqte: auto marker + voice for rare mobs; user: "full UI control ... all options") Rare tracker (rares.lua)
    if pfUI.rares then
      table.insert(tiles, { "Rare tracker", "Find and farm rare mobs near you", "Interface\\Icons\\INV_Misc_Head_Dragon_01", function() O:Open("rares") end, "open" })
    end
    if W.Tiles and table.getn(tiles) > 0 then W.Tiles(p, tiles) end
    -- (1 Jan 2027, Ire on Discord: an addon to find a weapon proc's internal cooldown) Proc check (procwatch.lua)
    if pfUI.procwatch then
      W.Card(p, "Proc check", { icon = "Interface\\Icons\\INV_Sword_48", tip = "Find the internal cooldown of a weapon's "
        .. "proc. Press Watch and attack a level 60 dummy for a few minutes: it shows how often each proc fires, how many "
        .. "a minute, and the shortest gap between two procs, which is about the internal cooldown. Buff procs (Crusader) "
        .. "and damage procs (like Decapitate) both show." })
      W.Buttons(p, { { "Open Proc check", function() pfUI.procwatch.Open() end, 150, "A small window: press Watch, then hit a dummy. Also /upsiproc." } })
    end
    -- (6 Dec 2026, user: "give it some options in the UI in QoL") Fill my quiver (octolazy.lua LZ.QuiverMove)
    if C.octolazy then
      W.Card(p, "Quiver", { icon = "Interface\\Icons\\INV_Misc_Quiver_09", tip = "Keeps your quiver or ammo pouch topped up "
        .. "from your bags by itself: an empty quiver slot gets a stack, a part stack is filled up." })
      local function QChk(label, desc, key) return Chk(p, label, desc, "octolazy", nil, key, function() end) end
      QChk("Fill my quiver", "Moves ammo from your normal bags into your quiver or ammo pouch whenever there is room.", "quiverfill")
      Drop(p, "Which ammo", nil, { { key = "equipped", label = "The ammo I have equipped" }, { key = "most", label = "The ammo I carry most of" },
        { key = "any", label = "Any arrows or bullets" } }, "octolazy", nil, "quiverammo", function() end)
      QChk("Also in combat", "Off: it waits until you leave combat.", "quivercombat")
      QChk("Say it in chat", "A line in your chat for each stack moved.", "quivertell")
      if W.Buttons then
        W.Buttons(p, { { "Fill now", function()
          local LZ = pfUI.octolazy
          local r = LZ and LZ.QuiverMove and LZ.QuiverMove() or "OctoLazy is not loaded"
          DEFAULT_CHAT_FRAME:AddMessage("|cff33ffccOctoLazy|r quiver: " .. tostring(r))
        end, 120, "One step now, and what it found (also /lazy quiver)." } })
      end
    end
    -- (21 Nov 2026, Bread: "keeps track of when world buffs are going to go off and what buff it is")
    if C.worldbuffs then
      W.Card(p, "World buffs", { icon = "Interface\\Icons\\INV_Misc_Head_Dragon_01", tip = "When a head is handed in (Onyxia, Nefarian, "
        .. "Rend, Hakkar), a bar counts down to the buff landing, with its name and where. Passed on to your guild and group "
        .. "with UpsiUI, so you see it anywhere. /wb lists the last drops." })
      local function WChk(label, desc, key) return Chk(p, label, desc, "worldbuffs", nil, key, function() end) end
      WChk("World buff warnings", "A bar with the buff, where it lands and the seconds to it. Takes a reload to switch on or off.", "enable")
      WChk("Popup", "A line in the middle of the screen when a drop starts.", "popup")
      WChk("Sound", "The raid warning sound when a drop starts.", "sound")
      -- (3 Dec 2026, no option twice) passing drops on: Quality of Life > Data sharing
      W.Live(p, function()
        local WBm = pfUI.worldbuffs
        if not WBm then return "|cff888888Needs a full restart of the game once (new file).|r" end
        local parts = {}
        for _, d in ipairs(WBm.DROPS) do
          local secs, learnt = WBm.Delay(d)
          table.insert(parts, d.what .. " (" .. d.zone .. ") " .. secs .. " s" .. (learnt and "" or "*"))
        end
        return "|cff888888Seconds from the yell to the buff:|r " .. table.concat(parts, ", ") .. "  |cff888888* a guess until it lands on you once|r"
      end)
    end
    W.Card(p, "Vendor")
    Chk(p, "Auto sell grey items", "Grey items are sold when you open a vendor.", "global", nil, "autosell")
    -- (25 Nov 2026, Лев: Automaton's "Always sell" list) items sold with the greys, and greys you keep
    W.Live(p, function()
      local AV = pfUI.autovendor
      if not AV then return "" end
      local s = AV.Lists()
      local a, nv = {}, {}
      for _, n in pairs(s.always) do table.insert(a, n) end
      for _, n in pairs(s.never) do table.insert(nv, n) end
      table.sort(a) table.sort(nv)
      return "|cffff6a55Always sell|r (" .. table.getn(a) .. "): " .. (table.getn(a) > 0 and table.concat(a, ", ") or "|cff888888nothing|r")
        .. "\n|cff55ff55Never sell|r (" .. table.getn(nv) .. "): " .. (table.getn(nv) > 0 and table.concat(nv, ", ") or "|cff888888nothing|r")
        .. "\n|cff888888Ctrl + Alt + right-click a bag item: Always sell on / off (Shift too: Never sell). /sell for the rest.|r"
    end)
    local function BagMenu(anchor, which)
      local AV = pfUI.autovendor
      if not AV then return end
      local out, seen = {}, {}
      for bag = 0, 4 do
        for slot = 1, GetContainerNumSlots(bag) do
          local link = GetContainerItemLink(bag, slot)
          local id = AV.IdOf(link)
          if id and not seen[id] then
            seen[id] = true
            local tex = GetContainerItemInfo(bag, slot)
            local _, _, n = string.find(link, "%[(.-)%]")
            table.insert(out, { key = link, label = n or ("item " .. id), icon = tex })
          end
        end
      end
      table.sort(out, function(x, y) return x.label < y.label end)
      W.LongMenu(anchor, out, 280, function(link) AV.Toggle(link, which) O:Refresh() end):Show()
    end
    local function ListMenu(anchor)
      local AV = pfUI.autovendor
      if not AV then return end
      local s, out = AV.Lists(), {}
      for id, n in pairs(s.always) do table.insert(out, { key = id, label = "|cffff6a55Always|r  " .. n }) end
      for id, n in pairs(s.never) do table.insert(out, { key = id, label = "|cff55ff55Never|r  " .. n }) end
      if table.getn(out) == 0 then return end
      W.LongMenu(anchor, out, 280, function(id) s.always[id], s.never[id] = nil, nil O:Refresh() end):Show()
    end
    W.Buttons(p, {
      { "Always sell...", function() BagMenu(this, "always") end, 120, "Pick an item from your bags: it is sold at every vendor, with the greys." },
      { "Never sell...", function() BagMenu(this, "never") end, 120, "Pick an item from your bags: it is never sold, even when it is grey." },
      { "Take off a list...", function() ListMenu(this) end, 140, "Pick an item on either list to take it off." },
    })
    Chk(p, "Auto repair", "Everything is repaired when you open a vendor that repairs.", "global", nil, "autorepair")

    W.Card(p, "Map and tooltips")
    Chk(p, "UpsiUI minimap button", "A button on the minimap: click opens these options, right-click moves frames, "
      .. "drag moves it round the map. The Esc menu's UpsiUI button is there too, skin or not.", "global", nil, "mmbutton",
      function() if O.ShowMinimap then O.ShowMinimap() end end)
    Chk(p, "Reveal the whole map", "Areas you have not been to show on the world map.", "appearance", "worldmap", "mapreveal")
    Chk(p, "Map exploration points", "Marks the spots that count for exploration.", "appearance", "worldmap", "mapexploration")
    if C.appearance.worldmap then
      local function DD(name)
        local out = {}
        for _, e in ipairs(pfUI.gui.dropdowns[name] or {}) do
          local _, _, k, l = string.find(e, "^(.-):(.*)$")
          if k then table.insert(out, { key = k, label = l }) end
        end
        return out
      end
      W.Color(p, "Colour of unseen areas", "The tint of the parts you have not been to.",
        function() return GetStringColor(C.appearance.worldmap.mapreveal_color) end, function(r, g, b, a)
          C.appearance.worldmap.mapreveal_color = string.format("%.2f,%.2f,%.2f,%.2f", r, g, b, a or 1)
          Reload()
        end)
      Chk(p, "Class colours on the map", "Your group's names on the world map and the battle map.", "appearance", "worldmap", "colornames")
      Drop(p, "Group dots", "How big your group and raid show on the map.", DD("mapcircle"), "appearance", "worldmap", "groupcircles")
      Drop(p, "Map tooltip size", nil, DD("maptooltip"), "appearance", "worldmap", "tooltipsize")
    end
    -- (21 Nov 2026, Lo5t1ncyb3r: Magnify built in)
    Chk(p, "Zoom into the world map", "Mouse wheel over the map zooms in where the cursor is (up to 4x), drag moves the "
      .. "view, a new zone starts whole again (Magnify built in). Shift + wheel: map opacity, Ctrl + wheel: window size. "
      .. "Steps aside when Magnify, Cartographer or MetaMap is loaded. Takes a reload.", "appearance", "worldmap", "zoom")
    -- (24 Nov 2026, Simpson)
    Chk(p, "Ping on you when the map opens", "The game's ring that marks you each time the world map opens. Off: no ring.",
      "appearance", "worldmap", "ping", function() end)
    Chk(p, "Boats and zeppelins on the map", "Where each boat and zeppelin is right now, worked out from its route. "
      .. "It gets exact once you or a guild / group member with UpsiUI sees one move (ClassicAPI).", "appearance", "worldmap", "transports", function() end)
    Chk(p, "Never open the battle map", "The game's small zone map (Shift-M) pops up by itself whenever the server "
      .. "shows a battle or world PvP bar. This keeps it shut.", "appearance", "worldmap", "nobattlemap",
      function() if pfUI.context and pfUI.context.ShutBattleMap then pfUI.context.ShutBattleMap() end end)
    -- (4 Dec 2026, no option twice) every tooltip setting is on the Tooltip page (tooltip-options.lua)
    W.Buttons(p, { { "Tooltip settings", function() O:Open("tttips") end, nil,
      "What every tooltip shows and how it looks, with a live preview: the Tooltip page." } })
    -- (3 Dec 2026, no option twice) OctoLoot's tooltip lines are on the OctoLoot page, the auction price on Auctions

    W.Card(p, "Screen and messages")
    Chk(p, "Glow: in combat", "A soft glow round the screen's edge while you fight.", "appearance", "infight", "screen")
    Chk(p, "Glow: you have aggro", "The edge glows while a mob is on you.", "appearance", "infight", "aggro")
    Chk(p, "Glow: low health", "The edge glows when your health is low.", "appearance", "infight", "health")
    do
      local list = {}
      for _, e in ipairs(pfUI.gui.dropdowns.glowintensity or {}) do
        local _, _, k, l = string.find(e, "^(.-):(.*)$")
        if k then table.insert(list, { key = k, label = l }) end
      end
      Drop(p, "Glow strength", "For the three glows above.", list, "appearance", "infight", "intensity")
    end
    -- (3 Dec 2026, no option twice) energy and mana ticks: Unit frames > Frames > All frames: class extras
    Chk(p, "Add-on errors in chat", "Lua errors print in chat instead of a pop-up.", "global", nil, "errors")
    Chk(p, "One line of red errors", "\"Not enough mana\" and friends: one line at a time.", "global", nil, "errors_limit")
    Chk(p, "No red error text", "Hides the red error messages in the middle of the screen.", "global", nil, "errors_hide")
    Chk(p, "\"Screen Captured\" message", "The game's message after a screenshot.", "global", nil, "screenshotmsg")

    -- (5 Dec 2026, Rag: the Logs folder back to 226 MB) the combat log switch, modules/logsnotice.lua
    if C.logs and pfUI.logsnotice then
      local LN = pfUI.logsnotice
      W.Card(p, "Combat logging", { icon = "Interface\\Icons\\INV_Misc_Note_02", tip = "While combat logging is on every "
        .. "fight is written to the Logs folder three times (the game, SuperWoW and ClassicAPI), and nothing cleans it up. "
        .. "You only need it to upload raid logs. /upsilogs off | raids | keep." })
      local opts = {}
      for _, m in ipairs(LN.MODES) do table.insert(opts, { key = m.key, label = m.label }) end
      Drop(p, "Combat logging", "Leave it: as you or your add-ons set it. Always off: switched off at every login and "
        .. "loading screen. Raids only: on inside raids, off everywhere else. With OctoLink on, its raid logging wins.",
        opts, "logs", nil, "mode", function() LN.Apply() LN.Refresh() end)
      Chk(p, "LOG button while logging", "A small red LOG button under the map while combat logging is on: click "
        .. "switches it off, right-click opens the Logs window.", "logs", nil, "button", function() LN.Refresh() end)
      W.Buttons(p, { { "Logs window", function() LN.Show() end, 120, "What fills the Logs folder, and how big ClassicAPI's logs are." } })
    end

    -- (11 Nov 2026, user / Origummy on Discord) auto attack on the target you pick, once in reach
    if C.autoattack and pfUI.autoattack then
      local AA = pfUI.autoattack
      local function A() return C.autoattack end
      W.Card(p, "Auto attack", { icon = "Ability_MeleeDamage", tip = "Your auto attack starts by itself on the target you "
        .. "pick once it is in melee reach. Stop it yourself and it leaves that target alone until you pick another. "
        .. "/autoattack on | off | why, or a key: Key Bindings > UpsiUI: auto attack.",
        on = { function() return A().enable == "1" end, function(v) AA.Toggle(v) end, "Auto attack on or off." } })
      O.PfChk(p, "Players too", "Also start on enemy players (PvP).", A, "players", function() end)
      O.PfChk(p, "Neutral mobs too", "Also start on yellow (neutral) mobs you target.", A, "neutral", function() end)
      O.PfChk(p, "Only in combat", "Only once you are in combat - it never starts a fight.", A, "combatonly", function() end)
      O.PfChk(p, "Not on crowd control", "Never on a target that is sheeped, sapped, gouged, blinded, asleep or trapped.",
        A, "skipcc", function() end)
      O.PfSld(p, "Melee reach", "Yards counted as in reach when the game's own check is not there (ClassicAPI has it).",
        3, 10, .5, A, "reach", function() end, function(v) return v .. " yd" end)
    end

    W.Card(p, "Helpers", { tip = "Whole little modules: on or off takes a reload (the Reload button turns gold)." })
    Mod(p, "Cancel form when needed", "A spell that needs you out of a form or off a mount cancels it for you.", "autoshift")
    Mod(p, "Feign death health", "Shows a feigning hunter's real health.", "feigndeath")
    Mod(p, "Click items to auction / trade", "Clicking a bag item puts it in the auction search, the sell slot or trade.", "itemclick")
    Mod(p, "Mouseover casting", "/upsicast and /upsimouse cast on the unit under the mouse without changing target.", "mouseover")
    Mod(p, "Farm map", "/farm: a big see-through map for gathering.", "farmmode")
    Mod(p, "AFK camera", "The camera spins round you with a clock while you are away.", "afkcam")
    Mod(p, "Chat copy button", "A button on the chat to copy its last lines.", "chatcopy")
    Mod(p, "Whisper forwarding", "A chat button that forwards whispers to another character.", "whisperproxy")
    Mod(p, "Friend and guild list extras", "Last seen, class and zone colours, notes on friends.", "socialmod")
    Chk(p, "Friend groups", "Your own groups in the friends list, such as Raiders or PvP. Right-click a friend > Move to group. Click a heading to "
      .. "fold it, right-click it to rename, move or remove it. (Needs the extras above.)", "friendgroups", nil, "enable",
      function() if pfUI.friendgroups then pfUI.friendgroups.Redraw() end end)
    Mod(p, "Clean macro history", "/run, /script and /cast lines stay out of the chat history.", "macrotweak")
    -- (22 Nov 2026) OctoArcade, the flight minigames (its own page: Quality of Life > Minigames)
    Mod(p, "Minigames on flights (OctoArcade)", "The quiz and aim trainer: pop up on flights, /arcade, /quiz, /aim.", "minigames")

    -- (11 Nov 2026) add-ons that do what pfUI Octo already does: listed, and asked about again
    local AC = pfUI.addoncompat
    if AC then
      W.Card(p, "Add-ons UpsiUI already does", { tip = "At login UpsiUI asks about each switched-on add-on that does "
        .. "the same as a part of UpsiUI. \"No\" is remembered; the button below asks again." })
      local found = AC.Doubled()
      if table.getn(found) == 0 then
        W.Note(p, "None switched on: nothing does the same job twice.")
      else
        for _, e in ipairs(found) do W.Note(p, "|cffffd100" .. e[1] .. "|r - " .. e[2]) end
      end
      W.Buttons(p, { { "Ask about them again", function()
        if not AC.Check() then DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r: no switched-on add-on does what UpsiUI already does.") end
      end, 180, "Asks about each switched-on add-on that UpsiUI already does, even ones you said No to." } })
    end
  end
  O:AddPage("Quality of Life", "qolgeneral", "QoL", BuildQoL)

  -- ---------------------------------------------------------------- Raid Tools
  local SHOW = {
    { key = "lead", label = "When I lead or assist" }, { key = "group", label = "In any group" },
    { key = "raid", label = "In a raid" }, { key = "always", label = "Always" }, { key = "never", label = "Never" },
  }
  local function RT() return pfUI.raidtools end
  local function RTUp() if RT() then RT().Update() end end
  local function BuildRaid(p)
    W.Heading(p, "Raid tools", { about = "A small window with Ready Check, Convert to Raid, Disband, a pull countdown "
      .. "and the eight target markers. Move it in layout mode (Move Frames). 1.12 has no world markers of its own: "
      .. "WeirdUtils' marker bar below adds them when its DLL is installed." })
    W.Card(p, "Window")
    Drop(p, "Show it", "When the Raid Tools window is on screen.", SHOW, "raidtools", nil, "show", RTUp)
    O.PfChk(p, "Start folded", "Only its title bar until you open it.", Group("raidtools"), "collapsed", RTUp)
    O.PfSld(p, "Size", "The window's scale.", .6, 1.6, .05, Group("raidtools"), "scale", RTUp, function(v) return math.floor(v * 100 + .5) .. "%" end)
    W.Buttons(p, {
      { "Show it now", function()
        C.raidtools.show = "always"
        RTUp()
        O:Refresh()
      end, 120, "Shows the window whatever the group (Show it: Always)." },
      { "Move it", function() if pfUI.unlock then pfUI.unlock:Show() end end, 100, "Layout mode: drag its box." },
    })
    -- (20 Dec 2026, Divinefail's MCRunes: "we often miss douses")
    if C.mcrunes then
      W.Card(p, "Molten Core runes", { icon = "Interface\Icons\Spell_Frost_SummonWaterElemental", tip = "Sees a raid member douse a rune in "
        .. "Molten Core and says in raid chat which one and by whom, with the count; on the 7th, that Majordomo is up. "
        .. "Needs SuperWoW to see douses. Only one person with UpsiUI posts (the raid leader first). /douse lists the runes." })
      O.PfChk(p, "Molten Core runes", "Rune douses in raid chat. Takes a reload to switch on or off.", Group("mcrunes"), "enable", Reload)
      Drop(p, "Say it", "Who posts a douse in raid chat.", {
        { key = "auto", label = "Leader first, else one of us" }, { key = "on", label = "Always me" },
        { key = "off", label = "Only in my chat" } }, "mcrunes", nil, "mode", function() end)
      O.PfChk(p, "Ask for douses", "After each boss with a rune, asks the raid (twice) to douse it, unless it is done.",
        Group("mcrunes"), "ask", function() end)
      W.Live(p, function()
        local MR = pfUI.mcrunes
        if not MR then return "|cff888888Needs a full restart of the game once (new file).|r" end
        return "|cff888888Runes doused this lockout:|r " .. MR.Count() .. "/" .. MR.TOTAL .. "  |cff888888/douse for the list|r"
      end)
    end
    -- (23 Dec 2026, Fqte: "World boss tracker that only shares timer with people in your guild")
    if C.bosstimers then
      W.Card(p, "World bosses", { icon = "Interface\\Icons\\INV_Misc_Head_Dragon_Blue", tip = "Notes when a world boss dies near you or is your "
        .. "target alive, and tells your guild - nobody else. Everyone in the guild with this on sees the same list. /bosses" })
      local function BTUp() if pfUI.bosstimers then pfUI.bosstimers.Apply() end end
      local function Known()
        local BT = pfUI.bosstimers
        local d = BT and BT.Store()
        return BT, d, d and d.win[BT.pick or "azuregos"]
      end
      O.PfChk(p, "World boss timers", "Shared with your guild only.", Group("bosstimers"), "enable", BTUp)
      O.PfChk(p, "Show the list", "A small window, there only when a boss is on it. Move it in layout mode.", Group("bosstimers"), "window", BTUp)
      O.PfChk(p, "Tell me in chat", "A line when a boss dies or is seen.", Group("bosstimers"), "tell", BTUp)
      if pfUI.bosstimers then
        local list = {}
        for _, b in ipairs(pfUI.bosstimers.BOSSES) do table.insert(list, { key = b[1], label = b[2] }) end
        W.Dropdown(p, "Respawn times of", "How long this boss stays dead. The game does not say, so your guild fills it in once.", list,
          function() return pfUI.bosstimers.pick or "azuregos" end, function(v) pfUI.bosstimers.pick = v O:Refresh() end)
        local function Hours(v) return v == 0 and "not set" or v .. " h" end
        W.Slider(p, "Back at the earliest", "Hours after the kill. Goes to your guild too.", 0, 336, 1,
          function() local _, _, w = Known() return w and w[1] or 0 end,
          function(v) local BT, _, w = Known() if BT then BT.Window(BT.pick or "azuregos", v, math.max(v, w and w[2] or 0)) end end, Hours)
        W.Slider(p, "Back at the latest", "Hours after the kill. Goes to your guild too.", 0, 336, 1,
          function() local _, _, w = Known() return w and w[2] or 0 end,
          function(v) local BT, _, w = Known() if BT then BT.Window(BT.pick or "azuregos", math.min(v, w and w[1] or 0), v) end end, Hours)
      end
    end
    if C.weirdutils then
      W.Card(p, "World markers", { tip = "Needs DucielPerf or WeirdUtils (world markers on)." })
      W.Buttons(p, { { "World markers", function() O:Open("weirdutils") end, 150, "Place and clear them, and the marker bar: the WeirdUtils page." } })
    end
  end
  O:AddPage("Quality of Life", "qolraid", "Raid Tools", BuildRaid)

  -- ---------------------------------------------------------------- Screenshots
  local BG = { { key = "0", label = "Never" }, { key = "1", label = "When we win" }, { key = "2", label = "When it ends" } }
  local LOOT = { { key = "0", label = "Never" }, { key = "3", label = "Rare or better" }, { key = "4", label = "Epic or better" }, { key = "5", label = "Legendary" } }
  local function BuildShots(p)
    W.Heading(p, "Screenshots", { about = "Screenshots taken for you at moments worth keeping, with a line saying what happened." })
    W.Card(p, "Take one when")
    Chk(p, "You level up", nil, "screenshot", nil, "levelup")
    Chk(p, "Your PvP rank goes up", nil, "screenshot", nil, "pvprank")
    Chk(p, "A reputation level goes up", nil, "screenshot", nil, "faction")
    Chk(p, "You get an honourable kill", nil, "screenshot", nil, "hk")
    Drop(p, "Battlegrounds", "The score at the end of a battleground.", BG, "screenshot", nil, "battleground")
    Drop(p, "Loot", "When you loot an item this good.", LOOT, "screenshot", nil, "loot")
    O.PfSld(p, "Every few minutes", "A screenshot every so many minutes; 0 = off.", 0, 60, 1, Group("screenshot"), "interval", Reload,
      function(v) return (v == 0) and "off" or (v .. " min") end)
    W.Card(p, "The picture")
    Chk(p, "A line saying what happened", nil, "screenshot", nil, "caption")
    local fonts = {}
    for _, e in ipairs(pfUI.gui.dropdowns.fonts or {}) do
      local _, _, k, l = string.find(e, "^(.-):(.*)$")
      if k then table.insert(fonts, { key = k, label = l }) end
    end
    Drop(p, "The line's font", nil, fonts, "screenshot", nil, "caption_font")
    O.PfSld(p, "The line's size", nil, 8, 40, 1, Group("screenshot"), "caption_size", Reload, function(v) return v .. " px" end)
    Chk(p, "Hide the interface", "Everything but the game world is hidden for the picture.", "screenshot", nil, "hideui")
  end
  O:AddPage("Quality of Life", "qolshots", "Screenshots", BuildShots)

  -- ---------------------------------------------------------------- Loot window (Bags & Loot)
  -- (22 Dec 2026) the loot window's settings were half on QoL > Vendor and loot, all on pfUI's old Loot page
  local function BuildLoot(p)
    W.Heading(p, "Loot window and rolls", { about = "The window you loot from, the roll bars and what is said about rolls. "
      .. "What is picked up by itself: Auto Loot. What is left behind: Loot Filter." })
    W.Card(p, "Loot window")
    Chk(p, "Open at the mouse", "The loot window opens where your mouse is.", "loot", nil, "mousecursor")
    Chk(p, "Fit its items", "The loot window grows and shrinks with what is in it.", "loot", nil, "autoresize")
    Chk(p, "No loot confirmation (solo)", "Bind-on-pickup loot is taken without asking while you are not in a group.", "loot", nil, "autopickup")
    Chk(p, "Advanced master loot menu", "A bigger master loot menu.", "loot", nil, "advancedloot")
    W.Card(p, "Rolls")
    Chk(p, "Timer in the item's colour", "The roll timer bar in the item's rarity colour.", "loot", nil, "raritytimer")
    Chk(p, "Announce who won", "Who won and with what, in chat.", "loot", nil, "rollannounce")
    local list = {}
    local rar = pfUI.gui.dropdowns.loot_rarity
    if type(rar) == "function" then rar = rar() end
    for _, e in ipairs(rar or {}) do
      local _, _, k, l = string.find(e, "^(.-):(.*)$")
      if k then table.insert(list, { key = k, label = l }) end
    end
    Drop(p, "Announce from", "The lowest quality that is announced.", list, "loot", nil, "rollannouncequal")
  end
  O:AddPage("Loot", "lootwin", "Loot window", BuildLoot)
end)
