if UpsiUI_Skip then return end pfUI:RegisterModule("weirdutils-options", "vanilla", function ()
  -- pfUI Octo :: the WeirdUtils section (29 Oct 2026; user: "a menu in pfui
  -- that is for weirdutils ... control over everything utils brings world
  -- marker control etc"). WeirdUtils (codeberg.org/MarcelineVQ/WeirdUtils,
  -- public domain) is a client DLL; this page only calls the Lua API it
  -- registers (README of v0.7.1): GetWeirdUtilsVersion, WorldMarker /
  -- ClearWorldMarker / GetWorldMarker / CanSetWorldMarker, Set/GetCursorScale,
  -- the screenshotQuality CVar, GetCombatLogPath / GetChatLogPath and the
  -- minimap tracking table its embedded addon keeps
  -- (WeirdUtils_MinimapIconsSettings, the same table it reads) with
  -- WeirdUtils.SetObjectTypeBlip / SetMinimapCityToggle. Every call is
  -- guarded: without the DLL the page says how to get it.
  local OU = pfUI.octoui
  local W = OU and OU.W
  local O = OU and OU.Options
  if not W or not O or not O.AddPage then return end
  local WU = {}
  pfUI.weirdutils = WU

  local function Has(fn) return type(_G[fn]) == "function" end
  -- (5 Dec 2026) DucielPerf registers GetWeirdUtilsVersion too (for the four parts it carries), so that alone does
  -- not mean WeirdUtils is in the game. Only the real WeirdUtils has WeirdUtils_IsModuleActive, the cursor calls and
  -- the tracking table.
  function WU.Loaded()
    return Has("WeirdUtils_IsModuleActive") or Has("SetCursorScale") or type(_G.WeirdUtils_MinimapIconsSettings) == "table"
  end
  function WU.Duciel()
    return Has("DucielPerf_IsDllLoaded") or (pfUI.perf and pfUI.perf.HasDuciel and pfUI.perf.HasDuciel()) or false
  end
  -- DucielPerf's own switch for a part it carries (ducielperf.cfg, read at the game's start): true / false / nil
  function WU.DucielWants(mod)
    local PF = pfUI.perf
    local v = PF and PF.DucielGet and PF.DucielGet(mod)
    if v == nil or tonumber(v) == -1 then return nil end
    return v == true or (tonumber(v) or 0) > 0
  end
  function WU.Version(mod)
    if not Has("GetWeirdUtilsVersion") then return nil end
    -- (never through pcall: WeirdUtils functions crashed the client when called that way, 29 Oct 2026)
    return _G.GetWeirdUtilsVersion(mod)
  end
  -- WeirdUtils itself runs this part (nil = not known: an older WeirdUtils without the call)
  function WU.Runs(mod)
    if not WU.Loaded() then return false end
    if Has("WeirdUtils_IsModuleActive") then
      local r = _G.WeirdUtils_IsModuleActive(mod)
      return r and r ~= 0 and true or false
    end
    return nil
  end

  -- what each part does, in the order the page lists them; shared = DucielPerf has its own copy of it
  WU.MODULES = {
    { "minimapicons", "Minimap tracking", "Bankers, mailboxes, trainers, vendors, flight masters and more on the minimap." },
    { "bigcursor", "Big cursor", "A larger, still sharp mouse cursor (1x to 4x)." },
    { "pngscreenshots", "PNG screenshots", "Screenshots saved as small PNG files instead of huge TGA ones." },
    { "logsessions", "Log sessions", "Combat and chat logs split per character and day." },
    { "healtextfix", "Heal text fix", "Stops SuperWoW's doubled floating heal numbers." },
    { "customassets", "Loose Data files", "Models and textures from the Data folder without repacking MPQs." },
    { "worldmarkers", "World markers", "Five coloured markers on the ground, shared with your group.", shared = true },
    { "clickthrough", "Smart clicking", "Clicks pick loot, objects and NPCs behind other units (not in battlegrounds).", shared = true },
    { "transmogfix", "Transmog fix", "Stops the frame drops when transmogged gear loses durability.", shared = true },
  }

  -- who runs a shared part: "WeirdUtils", "DucielPerf", or nil (neither). Both DLLs take a lock per part, so the one
  -- loaded first (higher in dlls.txt) runs it and the other skips it.
  function WU.Owner(mod)
    local wu = WU.Runs(mod)
    if wu then return "WeirdUtils" end
    if WU.Duciel() and WU.DucielWants(mod) ~= false then return "DucielPerf" end
    if wu == nil and WU.Version(mod) then return "WeirdUtils" end
    return nil
  end
  -- the merge choice: which DLL should run a shared part from the next start. DucielPerf's switch decides it: on =
  -- DucielPerf (it loads first and takes the part), off = it leaves the part for WeirdUtils.
  -- (5 Dec 2026, user: "it wont let me change to weird utils in the drop downs") the choice was read back from
  -- DucielPerf's setting, which did not take it, so the box snapped back. pfUI keeps the choice itself now
  -- (C.weirdutils.own_<part>) and still tells DucielPerf; the page says when DucielPerf has not followed it.
  function WU.Choose(mod, who)
    C.weirdutils = C.weirdutils or {}
    C.weirdutils["own_" .. mod] = who
    local PF = pfUI.perf
    if PF and PF.DucielSet then PF.DucielSet(mod, who == "DucielPerf" and 1 or 0) end
  end
  function WU.Chosen(mod)
    local own = C.weirdutils and C.weirdutils["own_" .. mod]
    if own == "WeirdUtils" or own == "DucielPerf" then return own end
    if WU.DucielWants(mod) == false then return "WeirdUtils" end
    return "DucielPerf"
  end
  -- DucielPerf was told to leave a part but still holds its switch on: its own window has to do it
  function WU.DucielIgnored(mod)
    return WU.Chosen(mod) == "WeirdUtils" and WU.DucielWants(mod) ~= false
  end
  local GOLD, GREY, GREEN, RED = "|cffffd24d", "|cff9a9ca5", "|cff55ff55", "|cffff5555"

  -- ---------------------------------------------------------- world markers
  WU.MARKS = {
    { "Blue square", "Place Blue Square", 0, .44, 1 },
    { "Green triangle", "Place Green Triangle", .2, 1, .2 },
    { "Purple diamond", "Place Purple Diamond", .8, .3, 1 },
    { "Red cross", "Place Red Cross", 1, .2, .2 },
    { "Yellow star", "Place Yellow Star", 1, .9, .1 },
  }
  function WU.Place(i, unit)
    if not Has("WorldMarker") then return end
    local ui = type(_G.WorldMarkers) == "table" and _G.WorldMarkers.UI_WorldMarker
    if ui then ui(i, unit) return end
    local x = _G.WorldMarker(i, unit)
    if x == nil then UIErrorsFrame:AddMessage("World markers: you must be the group leader or an assistant.", 1, .4, .2) end
  end
  function WU.Clear(i)
    if not Has("ClearWorldMarker") then return end
    local ui = type(_G.WorldMarkers) == "table" and _G.WorldMarkers.UI_ClearWorldMarker
    if ui then ui(i) elseif i then _G.ClearWorldMarker(i) else _G.ClearWorldMarker() end
  end
  function WU.MarkerText()
    if not Has("GetWorldMarker") then return "|cffff5555World markers are not loaded.|r" end
    local can = Has("CanSetWorldMarker") and _G.CanSetWorldMarker()
    local out = can and "|cff55ff55You can place markers.|r" or "|cffffcc00Only the group leader or an assistant can place markers - you still see theirs.|r"
    local on = {}
    for i, m in ipairs(WU.MARKS) do
      local x = _G.GetWorldMarker(i)
      if x then table.insert(on, string.format("|cff%02x%02x%02x%s|r", m[3] * 255, m[4] * 255, m[5] * 255, m[1])) end
    end
    if table.getn(on) > 0 then return out .. "\nOn the ground now: " .. table.concat(on, ", ") end
    return out .. "\nNo markers on the ground."
  end

  -- ------------------------------------------------------- minimap tracking
  -- the embedded addon's categories (MinimapIcons.lua). Vendor sub-kinds use
  -- name lists only that addon has, so those apply after a reload.
  local TR = "Interface\\Minimap\\Tracking\\"
  WU.TRACK = {
    { "Banker", "banker", "Banker" }, { "Auctioneer", "auctioneer", "Auctioneer" }, { "Repair", "repair", "Repair" },
    { "Mailbox", "mailbox", "Mailbox" }, { "Innkeeper", "innkeeper", "Innkeeper" }, { "Flight Master", "flightmaster", "FlightMaster" },
    { "Quest Available", "quest_available", "QuestAvailable" }, { "Stable Master", "stablemaster", "StableMaster" },
    { "Battle Master", "battlemaster", "BattleMaster" }, { "Oranges", "oranges", "Orange" },
    { "Brainwasher", "brainwasher", "Brainwasher", 1.8 }, { "General Vendor", "vendor", "Food" },
    { "Class Trainer", "trainer", "Class", nil, "class" }, { "Profession Trainer", "trainer", "Profession", nil, "prof" },
    { "Reagent Vendor", nil, "Reagents" }, { "Poison Vendor", nil, "Poison" },
    { "Trade Goods", nil, "Trade" }, { "Ammunition", nil, "Ammunition" },
  }
  function WU.TrackOn(name)
    local s = _G.WeirdUtils_MinimapIconsSettings
    return s and s[name] and true or false
  end
  function WU.SetTrack(t, on)
    local s = _G.WeirdUtils_MinimapIconsSettings
    if not s then return end
    s[t[1]] = on and 1 or nil
    local api = _G.WeirdUtils
    if not t[2] then WU.needReload = true return end
    if not (type(api) == "table" and api.SetObjectTypeBlip) then return end
    local inc, exc
    local cls = UnitClass("player")
    if t[5] == "class" then inc = cls elseif t[5] == "prof" then exc = cls end
    if on then api.SetObjectTypeBlip(t[2], TR .. t[3], t[4] or 1.5, inc, exc)
    else api.SetObjectTypeBlip(t[2], nil, nil, inc, exc) end
  end
  function WU.SetCityHide(on)
    local s = _G.WeirdUtils_MinimapIconsSettings
    if not s then return end
    s["City Toggle"] = on and 1 or nil
    local api = _G.WeirdUtils
    if type(api) == "table" and api.SetMinimapCityToggle then api.SetMinimapCityToggle(on and 1 or 0) end
  end

  -- ------------------------------------------------------------------ cvars
  local function CVar(name)
    local ok, v = pcall(GetCVar, name)
    if ok then return tonumber(v) end
  end
  local function SetCV(name, v) pcall(SetCVar, name, tostring(v)) end

  -- ------------------------------------------------------------------- page
  local function Build(p)
    -- (5 Dec 2026, user: "keep weird utils ... just optional ... next to duciperf ... tidy and direct") an optional
    -- DLL beside DucielPerf: it adds what DucielPerf doesn't (tracking, cursor, PNG, per-day logs, heal text fix)
    W.Heading(p, "WeirdUtils", { about = "Optional DLL (codeberg.org/MarcelineVQ/WeirdUtils), beside DucielPerf: minimap tracking, "
      .. "a big cursor, PNG screenshots, per-day logs, the heal text fix and world markers. Everything it does is set here." })
    W.Buttons(p, { { "Back to Performance", function() O:Open("stperf") end, 170, "The rest of the Performance settings." },
                   { "DucielPerf", function() O:Open("stdperf") end, 120, "DucielPerf's page." } })

    -- what it brings: always shown, installed or not - its own parts first, then the three DucielPerf also has
    local loaded = WU.Loaded()
    W.Card(p, "What WeirdUtils brings", { icon = "Interface\\Icons\\INV_Gizmo_02",
      tip = loaded and "Each part and whether this game runs it." or "WeirdUtils is not in this game: this is what it would add." })
    W.Live(p, function()
      local lines = { GOLD .. "Only in WeirdUtils|r" }
      local sharedHead
      for _, m in ipairs(WU.MODULES) do
        if m.shared and not sharedHead then
          sharedHead = true
          table.insert(lines, " ")
          table.insert(lines, GOLD .. "Also in DucielPerf|r " .. GREY .. "(one DLL runs each, never both)|r")
        end
        local state
        if not loaded then state = GREY .. "-|r  "
        elseif m.shared then
          local who = WU.Owner(m[1])
          state = who and (GREEN .. who .. "|r  ") or (RED .. "OFF|r  ")
        else
          local on = WU.Runs(m[1])
          if on == nil then on = WU.Version(m[1]) and true or false end
          state = on and (GREEN .. "ON|r  ") or (RED .. "OFF|r  ")
        end
        table.insert(lines, state .. "|cffffffff" .. m[2] .. "|r " .. GREY .. "- " .. m[3] .. "|r")
      end
      return table.concat(lines, "\n")
    end)

    if not loaded then
      W.Card(p, "Add it", { tip = "WeirdUtils is optional. It runs beside DucielPerf without clashing." })
      W.Note(p, "Close the game, run |cffffd100Install UpsiUI DLLs.bat|r in the pfUI folder and answer |cffffd100Y|r "
        .. "when it asks about WeirdUtils. Then start the game again. DucielPerf keeps running world markers, smart "
        .. "clicking and the transmog fix; WeirdUtils adds the rest.", 0, true)
      return
    end

    -- both in the game: who runs each shared part, and a warning if both ever do
    if WU.Duciel() then
      local G = pfUI.wuguard
      W.Card(p, "DucielPerf + WeirdUtils together", { icon = "Interface\\Icons\\Spell_Holy_PrayerOfSpirit",
        tip = "Both work at once. The three parts they share are run by ONE of them: the DLL higher in dlls.txt. "
          .. "The UpsiUI installer puts DucielPerf first (its copies are newer: markers drawn on top, markers when alone)." })
      W.Live(p, function()
        local out = {}
        for _, m in ipairs(WU.MODULES) do
          if m.shared then
            local who = WU.Owner(m[1])
            table.insert(out, "|cffffffff" .. m[2] .. "|r: " .. (who and (GREEN .. who .. "|r") or (RED .. "off|r")))
          end
        end
        if G and G.clash then
          table.insert(out, RED .. "Both DLLs sent the same world marker (" .. G.dropped .. " copies stopped by UpsiUI)."
            .. " Fix it: choose one below for World markers, then restart the game.|r")
        else
          table.insert(out, GREEN .. "No clash: every marker goes to the group once.|r")
        end
        return table.concat(out, "\n")
      end)
      -- the merge: pick who runs each shared part (DucielPerf's own switch, so it can never be both)
      local WHO = { { key = "DucielPerf", label = "DucielPerf (recommended)" }, { key = "WeirdUtils", label = "WeirdUtils" } }
      for _, m in ipairs(WU.MODULES) do
        if m.shared then
          local mod = m[1]
          W.Dropdown(p, m[2] .. " run by", "One DLL runs it, the other leaves it alone. Applies at the next game start.",
            WHO, function() return WU.Chosen(mod) end, function(v) WU.Choose(mod, v) end)
        end
      end
      W.Live(p, function()
        local ign = {}
        for _, m in ipairs(WU.MODULES) do
          if m.shared and WU.DucielIgnored(m[1]) and WU.Owner(m[1]) == "DucielPerf" then table.insert(ign, m[2]) end
        end
        if table.getn(ign) > 0 then
          return GOLD .. "DucielPerf keeps " .. table.concat(ign, ", ") .. " switched on itself: untick "
            .. (table.getn(ign) == 1 and "it" or "them") .. " in DucielPerf's Features tab (button below), then restart the game.|r"
        end
        for _, m in ipairs(WU.MODULES) do
          if m.shared and WU.Owner(m[1]) ~= WU.Chosen(m[1]) then
            -- DucielPerf chosen and switched on, yet WeirdUtils took it: WeirdUtils is higher in dlls.txt
            if WU.Chosen(m[1]) == "DucielPerf" and WU.Runs(m[1]) and WU.DucielWants(m[1]) then
              return GOLD .. "WeirdUtils loads before DucielPerf, so it took " .. m[2] .. ". Run Install UpsiUI DLLs.bat "
                .. "(it puts DucielPerf first) or choose WeirdUtils here.|r"
            end
            return GOLD .. "Restart the game (not /reload) to apply your choice.|r"
          end
        end
        return GREY .. "Each shared part runs where you chose.|r"
      end)
      W.Buttons(p, { { "Open DucielPerf's window", function()
        local PF = pfUI.perf
        if PF and PF.OpenDuciel then PF.OpenDuciel() end
      end, 200, "Its Features tab switches its own world markers, smart clicking and transmog fix (next game start)." } })
    end

    W.Card(p, "World markers", { icon = "Interface\\Icons\\Ability_Hunter_MarkedForDeath",
      tip = "Leader or assistant: place a marker at your target, or bind keys to place one where the mouse points. Everyone in the group with WeirdUtils sees them." })
    W.Live(p, WU.MarkerText)
    for i, m in ipairs(WU.MARKS) do
      local n = i
      W.Buttons(p, {
        { m[1] .. ": on my target", function() WU.Place(n, "target") end, 190, "Puts the marker under your target." },
        { "On me", function() WU.Place(n, "player") end, 90, "Puts the marker where you stand." },
        { "Remove", function() WU.Clear(n) end, 90, "Takes this marker away." },
      })
    end
    W.Buttons(p, { { "Remove all markers", function() WU.Clear() end, 190, "Takes every marker away." } })
    local MB = pfUI.markbar
    if MB then
      W.Check(p, "Marker bar on screen", "A small bar with the five marks: left-click = on you, right-click then click the ground = "
        .. "there, Shift-click = remove. Drag it to move it.",
        function() return C.weirdutils.bar == "1" end, function(v) C.weirdutils.bar = v and "1" or "0" MB.Apply() end)
      W.Check(p, "Lock the bar", "It stays where it is (Move Frames still moves it).",
        function() return C.weirdutils.lock == "1" end, function(v) C.weirdutils.lock = v and "1" or "0" end)
      -- (5 Dec 2026) the bar's look and when it shows; Move Frames' right-click on the bar opens this card
      W.Card(p, "Marker bar", { icon = "Interface\\TargetingFrame\\UI-RaidTargetingIcon_8",
        tip = "How the marker bar looks and when it shows. Right-click it in Move Frames to come here." })
      local function Set(k) return function(v) C.weirdutils[k] = v MB.Apply() end end
      local function Num(k, d) return function() return tonumber(C.weirdutils[k]) or d end end
      local function Flag(k) return function(v) C.weirdutils[k] = v and "1" or "0" MB.Apply() end end
      W.Dropdown(p, "Show", "Hover: faded out until the mouse is on it. In a group / Leading: hidden otherwise (Move Frames still shows it).",
        { { key = "always", label = "Always" }, { key = "hover", label = "On mouse-over" },
          { key = "group", label = "In a group" }, { key = "lead", label = "When I lead or assist" } },
        function() return C.weirdutils.show end, Set("show"))
      W.Slider(p, "Faded to", "On mouse-over: how much shows while the mouse is away. 0 = gone.", 0, 1, .05,
        Num("barfade", 0), function(v) C.weirdutils.barfade = tostring(v) MB.Apply() end)
      W.Slider(p, "Mark size", "Each mark's size in pixels.", 12, 64, 1, Num("size", 24),
        function(v) C.weirdutils.size = tostring(v) MB.Apply() end)
      W.Slider(p, "Spacing", "The gap between marks.", 0, 20, 1, Num("gap", 3),
        function(v) C.weirdutils.gap = tostring(v) MB.Apply() end)
      W.Slider(p, "Scale", "The whole bar.", .5, 2, .05, Num("barscale", 1),
        function(v) C.weirdutils.barscale = tostring(v) MB.Apply() end)
      W.Check(p, "Up and down", "The marks in a column instead of a row.",
        function() return C.weirdutils.vertical == "1" end, Flag("vertical"))
      W.Check(p, "Backdrop", "The dark box behind the marks.",
        function() return C.weirdutils.barbg == "1" end, Flag("barbg"))
      W.Check(p, "Remove-all button", "The red button at the end that takes every marker away.",
        function() return C.weirdutils.clearbtn == "1" end, Flag("clearbtn"))
      W.Live(p, function()
        local why = MB.Why and MB.Why()
        if not why then return GREEN .. "The bar is on screen.|r" end
        return RED .. "The bar is not shown: " .. why .. ".|r"
      end)
      W.Buttons(p, { { "Bring the bar back", function() C.weirdutils.bar = "1" MB.Apply() MB.Reset() end, 170,
        "Switches it on and puts it at the top middle of the screen (or type /upsimarkbar reset)." } })
    end
    for _, m in ipairs(WU.MARKS) do
      W.KeyBind(p, m[1] .. " at the mouse", "Press the key with the mouse over the ground. Right-click the box to clear the key.", m[2])
    end
    W.KeyBind(p, "Remove all markers", nil, "Clear All Markers")

    if WU.Version("minimapicons") then
      W.Card(p, "Minimap tracking", { icon = "Interface\\Icons\\INV_Misc_Map_01",
        tip = "Which people and things show on the minimap. Saved for this character." })
      W.Check(p, "Hide in cities", "No tracking icons in capital cities (they fill the map there).",
        function() return WU.TrackOn("City Toggle") end, function(v) WU.SetCityHide(v) end)
      for _, t in ipairs(WU.TRACK) do
        local tt = t
        W.Check(p, tt[1], tt[2] and nil or "Applies after a reload.", function() return WU.TrackOn(tt[1]) end, function(v) WU.SetTrack(tt, v) end)
      end
      W.Buttons(p, { { "Reload now", function() ReloadUI() end, 130, "Applies the vendor kinds.", on = function() return WU.needReload end } })
    end

    local TB = pfUI.trackbutton
    if TB then
      W.Card(p, "Tracking button", { icon = "Interface\\Icons\\INV_Misc_Spyglass_02",
        tip = "The round button that opens the tracking menu (find herbs, the people above)." })
      local function Up() TB.Apply() end
      W.Dropdown(p, "Where it goes", "On the map: where the game puts it. Free: put it anywhere with Move Frames. "
        .. "Addon bar: with your other addon buttons. Hidden: gone (the menu is then only on this page).",
        { { key = "map", label = "On the map" }, { key = "free", label = "Free - Move Frames" },
          { key = "bar", label = "In the addon button bar" }, { key = "hide", label = "Hidden" } },
        function() return C.weirdutils.track end, function(v) C.weirdutils.track = v Up() end)
      W.Check(p, "Gold ring", "Off: a square icon in UpsiUI's thin frame.",
        function() return C.weirdutils.track_border ~= "0" end, function(v) C.weirdutils.track_border = v and "1" or "0" Up() end)
      W.Slider(p, "Size", "0 = the game's own size.", 0, 64, 1,
        function() return tonumber(C.weirdutils.track_size) or 0 end, function(v) C.weirdutils.track_size = v Up() end,
        function(v) return v == 0 and "Game's" or (v .. " px") end)
    end

    if WU.Version("bigcursor") and Has("SetCursorScale") then
      W.Card(p, "Big cursor", { icon = "Interface\\Icons\\INV_Misc_Spyglass_02", tip = "1x = the normal cursor. Changes with the next cursor change." })
      W.Slider(p, "Cursor size", nil, 1, 4, .1,
        function() return tonumber(_G.GetCursorScale()) or 1 end,
        function(v) _G.SetCursorScale(v) end,
        function(v) return string.format("%.1fx", v) end)
    end

    if WU.Version("pngscreenshots") then
      W.Card(p, "Screenshots", { icon = "Interface\\Icons\\INV_Misc_Ticket_Tarot_Portal", tip = "Print Screen saves to the Screenshots folder." })
      W.Check(p, "Save as PNG", "Off: the game's own big TGA files.",
        function() return (CVar("screenshotQuality") or 6) > 0 end,
        function(v) SetCV("screenshotQuality", v and 6 or 0) end)
      W.Slider(p, "PNG squeeze", "1 = fastest, 9 = smallest files.", 1, 9, 1,
        function() local q = CVar("screenshotQuality") or 6 if q < 1 then q = 6 end return q end,
        function(v) SetCV("screenshotQuality", v) end)
      W.Buttons(p, { { "Take one now", function() Screenshot() end, 130 } })
    end

    W.Card(p, "Logs", { icon = "Interface\\Icons\\INV_Misc_Book_09",
      tip = "With Log sessions the files go to Logs\\<realm>\\<character>\\, one per day." })
    W.Check(p, "Write the combat log", "Turns the combat log file on (for log uploads).",
      function() return LoggingCombat() and true or false end, function(v) LoggingCombat(v and 1 or 0) end)
    W.Check(p, "Write the chat log", nil,
      function() return LoggingChat() and true or false end, function(v) LoggingChat(v and 1 or 0) end)
    W.Live(p, function()
      local c = Has("GetCombatLogPath") and _G.GetCombatLogPath()
      local t = Has("GetChatLogPath") and _G.GetChatLogPath()
      if not c and not t then return "|cffaaaaaaFiles: Logs\\WoWCombatLog.txt and Logs\\WoWChatLog.txt|r" end
      return "Combat log: |cffffd100" .. (c or "-") .. "|r\nChat log: |cffffd100" .. (t or "-") .. "|r"
    end)
  end

  -- the page itself is added by perf-options.lua, right after the DucielPerf tab
  WU.Build = Build
end)
