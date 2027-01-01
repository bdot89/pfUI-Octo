if UpsiUI_Skip then return end pfUI:RegisterModule("perf-options", "vanilla", function ()
  -- pfUI Octo :: Settings > Performance (16 Nov 2026, modules\perf.lua): smooth fights, raid graphics, measuring.
  local OU = pfUI.octoui
  local W = OU and OU.W
  local O = OU and OU.Options
  local PF = pfUI.perf
  if not W or not O or not O.AddPage or not PF or not PF.Hold then return end
  local function G() return C.perf end
  local function Chk(p, label, desc, key, after) return O.PfChk(p, label, desc, G, key, after) end
  local function FX() if PF.ApplyFX then PF.ApplyFX() end end

  -- (5 Dec 2026) the DucielPerf card, on its own DucielPerf tab (22 Dec 2026: Performance only has a button to it)
  local function DucielCard(p)
    W.Card(p, "DucielPerf (faster game)", { icon = "Interface\\Icons\\INV_Gizmo_02",
      tip = "Hapto's DLL for OctoWoW: makes the game itself faster - loading, add-ons, the interface, raids, view distance - "
        .. "and fixes crashes. BigWigs needs it for its danger areas on the ground." })
    if not PF.HasDuciel() then
      W.Note(p, "|cffffcc00DucielPerf isn't loaded.|r What it does: loading screens and /reload in about a second, no freezes "
        .. "when panels open, faster nameplates and add-ons, no memory clean-up stops in a fight, a long view distance for "
        .. "a third of the cost, crash fixes - and BigWigs' danger areas on the ground.", 0, true)
      W.Note(p, "How to get it: open the Octo Installer, DLLs tab, tick |cffffffffDucielPerf|r (it is in the list our "
        .. "addons use), press Install / update, then start the game with OctoLauncher's Play or the Play OctoWoW shortcut. "
        .. "Linux and Mac: install-linux.sh. Its page: git.duciel.dev/duciel/DucielPerf")
    else
      W.Live(p, function()
        local v = PF.DucielVersion()
        local on, part = 0, {}
        for _, g in ipairs(PF.DUCIEL) do
          local s = PF.DucielGroup(g)
          if s == "on" then on = on + 1 elseif s == "custom" then table.insert(part, W.T(g[2])) end
        end
        return "DucielPerf" .. (v and (" " .. v) or "") .. " is loaded: |cff55ff55" .. on .. " of " .. table.getn(PF.DUCIEL)
          .. "|r speed groups fully on."
          .. (table.getn(part) > 0 and "\nPartly on (some of their settings are off in its window): " .. table.concat(part, ", ") or "")
          .. (PF.DucielGC() and "\nIt holds the memory clean-up while your group fights." or "")
      end, 2)
      W.Note(p, "Each switch is one of DucielPerf's groups (several of its settings). They are saved in ducielperf.cfg for "
        .. "every character; most work at once. All on is what DucielPerf ships with and what we recommend.")
      for _, gg in ipairs(PF.DUCIEL) do
        local g = gg
        if PF.DucielGroup(g) then
          W.Check(p, g[2], g[3] .. (g[5] and " Takes effect at the next game start." or ""),
            function() return PF.DucielGroup(g) == "on" end, function(v) PF.SetDucielGroup(g, v) end)
        end
      end
      -- (24 Dec 2026) ready in DucielPerf, but it ships them off: only on by your own choice, never by "All on"
      local b = PF.DUCIELTRY
      if PF.DucielGroup(b) then
        W.Check(p, b[2], b[3], function() return PF.DucielGroup(b) == "on" end, function(v) PF.SetDucielGroup(b, v) end)
      end
      W.Buttons(p, {
        { "All on (recommended)", function() for _, g in ipairs(PF.DUCIEL) do PF.SetDucielGroup(g, true) end end, 170,
          "Every group above on, as DucielPerf ships.", role = "go" },
        { "Open DucielPerf's window", function()
          if not PF.OpenDuciel() then DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r: type /dperf to open DucielPerf's window.") end
        end, 190, "All of its settings one by one (Expert mode), damage numbers, world markers, its status and diagnostics. Also /dperf or its minimap button." },
      })
      W.Note(p, "Its own tips: |cffffffff/dperf report|r lists the log files to send when something is wrong; the One-click "
        .. "setup above also sets the game's shadowLOD 0 (no blob shadows, 1-2 ms a frame back in cities), as DucielPerf recommends.")
    end
  end

  local function Build(p)
    W.Heading(p, "Performance", { about = "Smoother fights and more frames: the game's memory clean-up kept out of fights, "
      .. "costly screen effects lowered in raids, and a way to measure what takes the time." })
    p.items = p.items or {}
    W.Live(p, function()
      local fps = GetFramerate and math.floor((GetFramerate() or 0) + .5) or 0
      local mb = PF.kb and string.format("%.1f", PF.kb / 1024) or "?"
      local rate = PF.rate and string.format("%.0f", PF.rate) or "?"
      local s = "FPS |cffffffff" .. fps .. "|r    Lua memory |cffffffff" .. mb .. " MB|r    growing |cffffffff" .. rate .. " KB/s|r"
      if PF.held then s = s .. "    |cff55ff55clean-up held for the fight|r" end
      if PF.last then s = s .. "\nLast clean-up " .. PF.last.why .. ": " .. string.format("%.1f", PF.last.freed / 1024) .. " MB freed in " .. PF.last.ms .. " ms" end
      return s
    end, 2)
    PF.Watch(true, O.frame)
    W.Buttons(p, { { "Raid stress test (60 s)", function() PF.Stress(60) end, 170,
      "A pretend 40-man raid fight for a minute: the Demo's raid (40 players, a boss, casts, heals, damage), 40 mobs "
      .. "on OctoDoTs with 14 debuffs each (800 aura changes a second, adds dying and coming back), a raid's combat log (400 lines a second) to every add-on that listens (needs ClassicAPI; add-ons that save fights record it too), plus 40 characters, 50 adds and AoE on screen (target a mob first to make it the boss). Then says your FPS, worst frames, memory and "
      .. "OctoDoTs' share in chat. Click again to stop. Also /upsistress [seconds] [lite] (lite = no characters on screen)." } })
    W.Buttons(p, { { "Check my add-ons", function() if PF.checkup then PF.checkup.Open() end end, 170,
      "Play for a minute, then see in plain words what each add-on costs you and which ones to look at. It can also wait for a stutter and tell you what caused it (/upsiperf stutter). Also /upsiperf check." },
      { "Open the live window", function() if PF.win then PF.win.Toggle(true) end end, 170,
      "A window of its own (/upsiperf): FPS, memory, every script's time and memory like pfDebug, and each add-on's CPU and memory - safe to scan." },
      { "Memory map", function() if PF.win then PF.win.Toggle(true) PF.win.Show("map") end end, 130,
        "Every add-on as a block, as big as the memory it uses: see at a glance what fills it up. Needs ClassicAPI. Also /upsiperf map." } })
    Chk(p, "Performance HUD", "A small click-through text in a corner: FPS, latency, memory and the 5 busiest scripts right now, "
      .. "updated once a second. Move it in layout mode. Also /upsiperf hud.", "hud", function() if PF.win then PF.win.SetHUD(G().hud == "1") end end)

    -- (5 Dec 2026) your PC: what it has, what slows the game, what to set (perf-pc.lua)
    if pfUI.perfpc then pfUI.perfpc.Build(p, W, O) end

    -- (20 Nov 2026) the monitor's refresh rate and what follows from it
    local lc = pfUI.api.libclient
    local function Copy(text, what)
      if lc and lc.Copy and lc.Copy(text, true) then
        DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r: copied " .. what .. " - paste it with Ctrl+V.")
      else
        DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r: " .. what .. ": |cffffffff" .. text .. "|r (copying needs ClassicAPI).")
      end
    end
    local pick = {}
    local function Picked() return pick.hz or PF.CurrentHz() or 60 end
    W.Card(p, "Your monitor", { icon = "Interface\\Icons\\INV_Misc_Spyglass_02",
      tip = "Tell the game your screen's refresh rate (Hz). Many games stay at 60 Hz on a faster screen until it is set." })
    W.Live(p, function()
      local hz = PF.CurrentHz()
      local s = "The game draws at |cffffffff" .. (hz and (hz .. " Hz") or "?") .. "|r, vsync |cffffffff" ..
        (PF.CVar("gxVSync") == "1" and "on" or "off") .. "|r, now |cffffffff" .. (GetFramerate and math.floor((GetFramerate() or 0) + .5) or 0) .. " FPS|r."
      if PF.Windowed() then s = s .. "\n|cffffcc00Windowed mode: the desktop's own rate is used, the setting below counts in full screen.|r" end
      if not PF.ratesFromGame then s = s .. "\n|cff999999The game did not list your screen's rates: the usual ones are offered.|r" end
      return s
    end, 2)
    local rates = {}
    for _, hz in ipairs(PF.Rates()) do table.insert(rates, { key = tostring(hz), label = hz .. " Hz" }) end
    W.Dropdown(p, "Refresh rate", "Your monitor's Hz. Only the rates the game offers for your screen are listed.", rates,
      function() return tostring(Picked()) end, function(v) pick.hz = tonumber(v) end)
    W.Dropdown(p, "Vsync", "On: no tearing, the game waits for the screen (frames = your Hz). Off: every frame it can make, "
      .. "a little less mouse delay - add the frame cap below so it doesn't run hotter than it needs.",
      { { key = "1", label = "On (no tearing)" }, { key = "0", label = "Off + frame cap" } },
      function() return pick.vsync or PF.CVar("gxVSync") or "0" end, function(v) pick.vsync = v end)
    W.Check(p, "Triple buffering", "With vsync on: smoother when the frame rate dips under your Hz, a frame more delay.",
      function() if pick.triple ~= nil then return pick.triple end return PF.CVar("gxTripleBuffer") == "1" end, function(v) pick.triple = v end)
    Chk(p, "G-Sync / FreeSync screen", "The frame cap goes 3 under your Hz, so it stays inside the screen's own sync.", "vrr")
    if type(_G.SetMaxAnimFramerate) == "function" then
      Chk(p, "Animations at your Hz", "ClassicAPI's animations change 30 times a second unless told otherwise: this makes them "
        .. "follow your screen.", "hzanim", function() PF.ApplyAnim() end)
    end
    W.Buttons(p, {
      { "Apply", function()
        local v = pick.vsync or PF.CVar("gxVSync") or "0"
        local t = pick.triple
        if t == nil then t = PF.CVar("gxTripleBuffer") == "1" end
        if not PF.SetDisplay(Picked(), v == "1", t) then DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r: the screen is already set like that.") end
      end, 110, "Sets them and restarts the graphics (a second of black). Not kept within 15 s = put back by itself.", role = "go" },
      { "Copy frame cap (Linux)", function() Copy(PF.CapLines(Picked()).steam, "the Steam / Lutris launch option") end, 170,
        "DXVK_FRAME_RATE=<n> %command% - paste into Steam's Launch Options (Lutris: System options > Environment variables, without %command%)." },
      { "Copy frame cap (dxvk.conf)", function() Copy(PF.CapLines(Picked()).conf, "the dxvk.conf line") end, 180,
        "d3d9.maxFrameRate = <n> - one line in dxvk.conf in the game folder (Windows and Linux; OctoLauncher's DXVK reads it)." },
    })
    local UX = pfUI.unitxp
    if UX and UX.Ready() then
      W.Buttons(p, {
        { "Cap frames now", function()
          UX.Set("FPSCap", PF.CapFor(Picked()))
          DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r: frames capped at " .. (UX.Get("FPSCap") or "?") .. ".")
        end, 130, "UnitXP_SP3 caps the frames at your Hz (3 under it with G-Sync / FreeSync), at once and kept. No file to edit." },
        { "No cap", function() UX.Set("FPSCap", 0) end, 80, "Takes UnitXP's cap away." },
      })
      W.Note(p, "UnitXP_SP3 caps the frames for you: Cap frames now. Any other number: its own page (Quality of Life > DLLs).")
    else
      W.Note(p, "1.12 has no frame cap of its own: vsync caps at your Hz, or with vsync off DXVK can cap it (the two copy buttons).")
    end

    -- (22 Dec 2026) two graphics versions side by side (OctoGfx.dll); without it, or on Linux, no card
    local gfx = PF.Gfx()
    if gfx and gfx.there and not gfx.wine then
      W.Card(p, "Graphics version", { icon = "Interface\\Icons\\INV_Misc_Gem_Variety_01",
        tip = "Which version of DXVK draws the game. Both stay on your PC. If the game won't start with New, start it again: "
          .. "it goes back to Standard by itself. Holding Shift while it starts does the same." })
      W.Dropdown(p, "Version", "Standard: the one you have always had. New: DXVK 3.2, made for less stutter and fewer memory "
        .. "crashes. Changes at the next game start.",
        { { key = "1", label = "Standard" }, { key = "2", label = "New (3.2)" } },
        function() local g = PF.Gfx() return tostring(g and g.want or 1) end,
        function(v)
          if not PF.SetGfx(tonumber(v)) then
            DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r: the choice could not be saved in the game folder.")
          end
        end)
      W.Live(p, PF.GfxText, 1)
    end

    -- (20 Nov 2026) Linux (Wine / Proton / Lutris)
    W.Card(p, "Playing on Linux", { icon = "Interface\\Icons\\INV_Misc_Gear_01",
      tip = "For the game run through Wine, Proton or Lutris. The game can't tell, so switch it on yourself." })
    Chk(p, "I play on Linux (Wine / Proton)", "Sets the parts ticked below and keeps your own values to put back when switched off.",
      "linux", function() PF.ApplyLinux() end)
    for _, e in ipairs(PF.LINUX) do Chk(p, e.label, e.tip, e.key, function() if G().linux == "1" then PF.ApplyLinux() end end) end
    Chk(p, "Lower effects in dungeons too, memory ceiling on", "Raid graphics (Raid Settings! tab) also in 5-mans, and the memory ceiling: "
      .. "Wine and DXVK share the 32-bit game's room, so running out comes sooner.", "lxfx", function() if G().linux == "1" then PF.ApplyLinux() end end)
    W.Live(p, function()
      local have, miss = {}, {}
      for _, d in ipairs(PF.DLLs()) do if d[2] then table.insert(have, d[1]) else table.insert(miss, d[1]) end end
      local s = "DLLs loaded: |cff55ff55" .. (table.getn(have) > 0 and table.concat(have, ", ") or "none") .. "|r"
      if table.getn(miss) > 0 then s = s .. "\nNot loaded: |cff999999" .. table.concat(miss, ", ") .. "|r" end
      if table.getn(have) == 0 then s = s .. "\n|cffffcc00None loaded: start the game through VanillaFixes.exe, not WoW.exe.|r" end
      return s
    end, 3)
    W.Buttons(p, { { "Copy launch option", function() Copy("DXVK_FRAME_RATE=" .. PF.CapFor(Picked()) .. " gamemoderun %command%", "the Steam launch option") end, 160,
      "Steam's Launch Options: the frame cap + Feral GameMode (only if you have gamemode installed; else take gamemoderun out)." } })
    W.Note(p, "Get the DLLs with the Octo Installer's install-linux.sh (github.com/bdot89/OctoInstaller). Outside the game: "
      .. "keep DXVK on (not WineD3D), Fsync / Esync on in Lutris, GameMode on. A short stutter the first time you see a new "
      .. "spell or zone is DXVK building its shader cache - it goes away.")

    -- (5 Dec 2026) DucielPerf, the speed DLL (PerfBoost's card is gone: an archived DLL never tried on OctoWoW)
    W.Card(p, "DucielPerf (faster game)", { icon = "Interface\\Icons\\INV_Gizmo_02", tip = "Hapto's DLL that makes the game itself faster." })
    W.Buttons(p, { { "DucielPerf settings", function() O:Open("stdperf") end, 170, "Its switches, its window and how to get it: the DucielPerf tab." } })

    W.Card(p, "Smooth fights", { icon = "Interface\\Icons\\Spell_Nature_TimeStop",
      tip = "The game cleans its Lua memory all at once and the picture stops while it does: kept out of fights here." })
    if PF.HasDuciel() and PF.DucielGC() then
      W.Note(p, "|cff55ff55DucielPerf holds the clean-up during fights|r (until your whole group is out of combat, with a 400 MB "
        .. "safety limit), so UpsiUI's own hold below waits. The memory ceiling still works.", 0, true)
    end
    Chk(p, "No memory clean-up during fights", "The clean-up waits until the fight is over instead of hitching in the middle of a pull. "
      .. "With DucielPerf's \"Raids and big pulls\" on, DucielPerf does this instead (it also waits for your group).", "gc")
    O.PfSld(p, "Room for it", "How much more memory a fight may use before the clean-up runs anyway.", 50, 400, 10, G, "gcextra", nil, function(v) return v .. " MB" end)
    -- (18 Nov 2026: out-of-memory crashes, #132 in d3d9.dll) the ceiling
    Chk(p, "Memory ceiling (stops out-of-memory crashes)", "Lua lets its garbage pile up until memory doubles before "
      .. "cleaning. With UpsiQuest's database that can run the game out of memory (crash #132 in d3d9.dll). On: garbage may "
      .. "only grow by the room below, and never past the ceiling - in a fight too.", "gccap", function() PF.Steer() end)
    O.PfSld(p, "Room outside fights", "How much garbage may pile up before a clean-up when you are not fighting. Smaller = less "
      .. "memory, a short hitch a little more often.", 32, 256, 8, G, "gcroom", function() PF.Steer() end, function(v) return v .. " MB" end)
    O.PfSld(p, "Ceiling", "Lua memory never goes past this: at it, a clean-up runs at once, even in a fight.", 300, 1200, 50, G,
      "gcmax", function() PF.Steer() end, function(v) return v .. " MB" end)
    -- (27 Nov 2026) the chat warning when add-ons hold a lot
    O.PfSld(p, "Warn in chat above", "When add-ons hold more than this (after a clean-up), one chat line says so and what "
      .. "helps - the game has 4 GB for everything, and running out crashes it (\"Not enough memory\"). 0 = never.", 0, 800, 50, G,
      "memwarn", nil, function(v) return tonumber(v) == 0 and "Off" or (v .. " MB") end)
    Chk(p, "Clean up two seconds after a fight", nil, "gcafter")
    Chk(p, "Clean up after a loading screen", nil, "gcload")
    W.Buttons(p, { { "Clean up now", function() PF.Clean("by hand") end, 130, "Runs the clean-up at once (a short hitch)." } })
    Chk(p, "Game's own UI ticker 30 times a second", "The game runs its fades, flashes, chat-frame mouse check, button pulses and "
      .. "battleground map dots every frame - the costliest script in /upsiperf. This runs them 30 times a second at their real speed. "
      .. "Off = every frame, as the game does.", "uitick")
    Chk(p, "Lighter world frame script", "The game's world frame looks over its popups and breath bars every frame, work that "
      .. "only matters while the interface is hidden (Alt+Z, the map). On: only then. Off = as the game does.", "wftick")
    if not PF.CanGC() then W.Note(p, "|cffffcc00This client does not let add-ons steer the clean-up.|r") end

    -- (5 Dec 2026, user: "bring the raid settings ... over and merge it in") raid graphics are on the Raid Settings! tab
    W.Card(p, "Raid graphics", { icon = "Interface\\Icons\\Spell_Holy_PrayerOfHealing02",
      tip = "Lighter graphics in raids are on the Raid Settings! tab now, with UpsiQuest put away in raids." })
    W.Note(p, "Lighter graphics in raids, UpsiQuest put away in raids and the fight settings are together on the "
      .. W.C.titleHex .. "Raid Settings!|r tab.", 0, true)
    W.Buttons(p, { { "Open Raid Settings!", function() O:Open("straid") end, 170, "Everything that is set by itself when you go into a raid.", role = "open" } })

    W.Card(p, "Measure", { icon = "Interface\\Icons\\INV_Misc_PocketWatch_02",
      tip = "ClassicAPI's profiler: CPU time of each add-on and of the busiest frames. Measuring itself costs a little, so switch it off after." })
    if not PF.CanMeasure() then
      W.Note(p, "|cffffcc00Measuring needs ClassicAPI|r (\"Install UpsiUI DLLs.bat\").")
    else
      W.Live(p, function()
        if not PF.profiling then return "Measuring is |cffffcc00off|r. Switch it on (the game reloads), play - a raid boss is best - then come back here." end
        local r = PF.report
        if not r or (PF.reportAt or 0) < GetTime() - 3 then r = PF.Measure() PF.reportAt = GetTime() end
        if not r then return "No numbers yet." end
        return table.concat(PF.Lines(r, 8), "\n")
      end, 30)
      W.Buttons(p, {
        { PF.profiling and "Stop measuring (reload)" or "Start measuring (reload)", function() PF.SetProfiling(not PF.profiling) end, 190,
          "Switches the game's profiler (scriptProfile) and reloads." },
        { "Reset numbers", function() PF.Reset() end, 130, "Counts from now on: reset before the pull." },
      })
      W.Note(p, "Or in chat: /upsiperf on, /upsiperf (the live window), /upsiperf chat (the top lines in chat), /upsiperf reset, /upsiperf off. A screenshot of these lines after a raid boss shows what to make faster next.")
    end
  end

  O:AddPage("Settings", "stperf", "Performance", Build)
  do -- its NEW mark only where the card is there
    local g = PF.Gfx()
    if g and g.there and not g.wine and pfUI.octonew and pfUI.octonew.Add then
      pfUI.octonew.Add({ id = "gfxversion", page = "stperf", card = "Graphics version", label = "Version", ver = "1.7.10",
        text = "Performance: pick the standard or a newer graphics version for the game." })
    end
  end

  -- ---------------------------------------------------------------- Raid Settings! (5 Dec 2026)
  -- (user: "Make a Raid settings tab at the top make it gold with a ! ... Make it clear what raid settings does and how
  -- much it saves make it easy to use", after Iso: "I usually disabled [pfQuest] for 40man") one page for everything
  -- that is set by itself when you go into a raid: lighter graphics (perf.lua, live, no reload), pfQuest put away and
  -- its data freed (questing.lua, takes a reload) and the fight memory settings. First of the Settings tabs.
  local QS = function() return pfUI.questing end
  local function QG() return C.questing end
  local GOLD, WH = "|cffffd24d", "|cffffffff"
  local function Tick(on) return on and "|cff55ff55ON |r " or "|cff777777off|r " end
  local function PfqState()
    local q = QS()
    local st = q and q.State and q.State() or "none"
    if st == "standalone" then return "standalone" end
    if st == "none" then return "none" end
    if QG().pfquest == "0" then return "alloff" end
    return q.RaidMode and q.RaidMode() or "keep"
  end
  local function FreedMB()
    local q = QS()
    local kb = q and (q.freedKB or (q.Cache and q.Cache().freed))
    if kb and kb > 0 then return math.floor(kb / 1024 + .5) end
  end
  local function Refresh() if O.Rebuild then O:Rebuild("straid") end end

  local function BuildRaid(p)
    W.Heading(p, "Raid Settings!", { about = "Everything that makes a 40-man run better, in one place. Pick what you want "
      .. "once: it is all set by itself when you go into a raid, and your own settings come back when you leave." })

    -- what happens, in plain words, and where you are now
    W.Card(p, "When you go into a raid", { icon = "Interface\\Icons\\INV_Misc_Head_Dragon_01",
      tip = "What Raid Settings! does for you inside a raid, and what each part saves." })
    W.Live(p, function()
      local mb = FreedMB()
      local st = PfqState()
      local lines = {}
      table.insert(lines, Tick(G().raidfx == "1" and (G().raidfxwhere or "raid") ~= "off") .. WH ..
        "Lighter graphics|r - glow, weather, spell particles, footstep dust, view distance. More frames when 40 players cast at once.")
      local pq
      if st == "auto" or st == "ask" then pq = Tick(true) .. WH .. "UpsiQuest put away|r - frees "
        .. (mb and ("about " .. mb .. " MB (measured on your PC)") or "about 15-25 MB") .. " of the game's add-on memory"
        .. (st == "auto" and " (reloads by itself)" or " (asks first)") .. "."
      elseif st == "alloff" then pq = Tick(true) .. WH .. "UpsiQuest|r is switched off everywhere (UpsiQuest page)."
      elseif st == "standalone" then pq = Tick(false) .. WH .. "pfQuest|r is the separate add-on: turn it off in the add-on list for raids."
      elseif st == "none" then pq = nil
      else pq = Tick(false) .. WH .. "UpsiQuest put away|r - would free about " .. (mb and (mb .. " MB") or "15-25 MB") .. " of memory." end
      if pq then table.insert(lines, pq) end
      table.insert(lines, Tick(G().gc == "1") .. WH .. "No memory clean-up mid-fight|r - no freeze in the middle of a pull.")
      table.insert(lines, Tick(G().gccap == "1") .. WH .. "Memory ceiling|r - stops out-of-memory crashes on long raid nights.")
      local q = QS()
      local inraid = q and q.InRaidZone and q.InRaidZone()
      local mem = type(gcinfo) == "function" and math.floor((gcinfo() or 0) / 1024) or nil
      table.insert(lines, "")
      table.insert(lines, (inraid and (GOLD .. "You are in a raid now.|r") or "|cff999999You are not in a raid now.|r")
        .. (mem and ("  Add-on memory: |cffffffff" .. mem .. " MB|r") or "")
        .. ((q and q.raidOff) and "  |cff55ff55UpsiQuest is put away.|r" or ""))
      local on = PF.fxOn or {}
      if table.getn(on) > 0 then table.insert(lines, "|cff55ff55Lowered now:|r " .. table.concat(on, ", ")) end
      return table.concat(lines, "\n")
    end, 2)
    W.Buttons(p, {
      { "Use the recommended raid settings", function()
        G().raidfx = "1"
        if (G().raidfxwhere or "off") == "off" then G().raidfxwhere = "raid" end
        for _, fx in ipairs(PF.FX) do G()[fx.key] = "1" end
        G().gc, G().gccap = "1", "1"
        if PfqState() == "keep" or PfqState() == "ask" then QG().raid = "auto" end
        FX()
        if PF.Steer then PF.Steer() end
        Refresh()
      end, 250, "Every part above on: lighter graphics in raids, UpsiQuest put away by itself, no clean-up mid-fight, the memory ceiling.", role = "go" },
      { "Nothing in raids", function()
        G().raidfx = "0"
        QG().raid = "keep"
        FX()
        Refresh()
      end, 150, "Raids look and load like everywhere else: no lighter graphics, UpsiQuest stays (the fight memory settings stay as they are).", role = "danger" },
    })
    W.Buttons(p, { { "Raid stress test (60 s)", function() PF.Stress(60) end, 190,
      "See what it does for you: a pretend 40-man fight for a minute, then your FPS and memory in chat. Run it with the raid settings on and off." } })

    -- 1. graphics
    W.Card(p, "Lighter graphics", { icon = "Interface\\Icons\\Spell_Holy_PrayerOfHealing02",
      tip = "Forty players casting at once: these effects cost the most frames. Set the moment you go in, no reload; your own settings come back when you leave." })
    W.Note(p, "Saves: frames in big fights - the most on the full screen glow and spell particles. How many depends on your PC "
      .. "(the stress test above shows it).", 0, true)
    Chk(p, "Lower effects in raids", "Only while you are inside; leaving puts your own settings back.", "raidfx", FX)
    W.Dropdown(p, "Where", "Nowhere: never lowered, your own settings everywhere.", { { key = "off", label = "Nowhere (off)" }, { key = "raid", label = "Raids" }, { key = "group", label = "Raids and dungeons" },
      { key = "all", label = "Every instance (battlegrounds too)" } }, function() return G().raidfxwhere end, function(v) G().raidfxwhere = v FX() end)
    for _, fx in ipairs(PF.FX) do Chk(p, fx.label, fx.tip, fx.key, FX) end
    O.PfSld(p, "View distance in raids", "With \"Shorter view distance\".", 177, 777, 10, G, "farclip", FX, function(v) return v .. " yd" end)

    -- 2. pfQuest
    W.Card(p, "UpsiQuest in raids", { icon = "Interface\\Icons\\INV_Misc_Book_08",
      tip = "UpsiQuest's quest database is the biggest part of UpsiUI's memory, and a raid never needs it." })
    local st = PfqState()
    if st == "standalone" then
      W.Note(p, "|cffffcc00The separate pfQuest add-on is loaded|r, so UpsiUI's switch can't reach it: turn it off in the "
        .. "add-on list (character screen) before a raid.", 0, true)
    elseif st == "none" then
      W.Note(p, "UpsiQuest isn't loaded.", 0, true)
    elseif st == "alloff" then
      W.Note(p, "UpsiQuest is switched off everywhere (UpsiQuest page), so there is nothing to put away in raids.", 0, true)
      W.Check(p, "Free its memory too", "With UpsiQuest switched off, its quest and mob data is emptied as well (needs a reload).",
        function() return QG().freeoff == "1" end, function(v) QG().freeoff = v and "1" or "0" pfUI.gui.settingChanged = true end)
    else
      local mb = FreedMB()
      W.Note(p, "Saves: " .. (mb and ("|cffffffffabout " .. mb .. " MB|r, measured the last time it ran on your PC")
          or "|cffffffffabout 15-25 MB|r of the game's add-on memory (the real number shows here after the first time)")
        .. ". Less memory means fewer and shorter clean-up stops and no \"not enough memory\" crash late in a raid night.", 0, true)
      W.Dropdown(p, "When I go into a raid", "UpsiQuest can only be put away by a reload (its files load before any setting). "
        .. "Inside, its quest and mob data is emptied too. It comes back when you leave and reload.",
        { { key = "auto", label = "Put UpsiQuest away by itself" }, { key = "ask", label = "Ask me first" },
          { key = "keep", label = "Keep UpsiQuest on" } },
        function() local m = QS() and QS().RaidMode and QS().RaidMode() or "keep" return m end,
        function(v) QG().raid = v Refresh() end)
      W.Note(p, "|cff999999By itself: 5 seconds after you go in the game reloads (with DucielPerf about a second), with a "
        .. "\"Not this time\" button; never during a fight. Away in the raid: quest map pins, the quest tracker, /db and "
        .. "\"dropped by\" on tooltips. Gathering, auctions and item names keep working.|r", 0, true)
    end

    -- (12 Dec 2026, Simple mode: "no duplicate") the fight memory switches live only on Performance > Smooth fights
  end
  O:AddPage("Settings", "straid", W.C.titleHex .. "Raid Settings!|r", BuildRaid)

  -- (5 Dec 2026, user: "add a tab at the top next to performance that opens this perf window it should be important and
  -- connected to the performance tab as an extra easy to see") a gold DucielPerf tab right after Performance.
  -- (22 Dec 2026: its window opened by itself over this page; now the page's button opens it)
  O:AddPage("Settings", "stdperf", W.C.titleHex .. "DucielPerf|r", function(p)
    W.Heading(p, "DucielPerf", { about = "Hapto's speed DLL for OctoWoW, part of Performance: its speed groups, "
      .. "and a button to its own window with every setting (its minimap button or /dperf open that too)." })
    DucielCard(p)
    W.Buttons(p, { { "Back to Performance", function() O:Open("stperf") end, 170, "The rest of the Performance settings." } })
  end)
  -- (5 Dec 2026, user: "the same for weirdutils") its page next to DucielPerf's (weirdutils-options.lua builds it)
  if pfUI.weirdutils and pfUI.weirdutils.Build then
    O:AddPage("Settings", "weirdutils", W.C.titleHex .. "WeirdUtils|r", pfUI.weirdutils.Build)
  end
  -- ---------------------------------------------------------------- nampower's own settings (20 Nov 2026)
  -- (user: "can we not bring the settings into our pfui ?") nampower.dll keeps its settings as NP_* CVars (saved by the
  -- game in Config.wtf, for every character - not part of pfUI profiles or layouts). Names, defaults and meanings from
  -- brues-code/nampower README (checked against the DLL's strings 20 Nov). Left out: the deprecated event toggles
  -- (pfUI registers the events it wants), the demon autocast data, NP_NameplateDistance (Nameplates page) and the
  -- per-token unit events (pet / party / raid / mouseover: pfUI's frames may count on them).
  local NP = {}
  pfUI.nampowerOptions = NP
  -- { cvar, label, tip, default, min, max, step, unit } ; min = nil = on / off
  NP.CARDS = {
    { "Spell queue", "Interface\\Icons\\Spell_Holy_BorrowedTime", "Press your next spell a little early and it goes off the moment the last one ends - no gap from your ping.", {
      { "QueueCastTimeSpells", "Queue spells with a cast time", "Frostbolt, Heal ... pressed during the last part of a cast go off right after it.", "1" },
      { "QueueInstantSpells", "Queue instant spells", "Instants on the global cooldown, pressed just before it ends.", "1" },
      { "QueueChannelingSpells", "Queue during channels", "Spells pressed near the end of a channel wait for it (and channels can be queued).", "1" },
      { "QueueTargetingSpells", "Queue ground spells", "Blizzard, Flamestrike, Rain of Fire ... queued too (cast at your cursor).", "1" },
      { "QueueOnSwingSpells", "Queue on-swing spells", "Heroic Strike, Cleave, Maul, Raptor Strike. Off by default since nampower 1.17.2.", "0" },
      { "QueueSpellsOnCooldown", "Queue spells coming off cooldown", "A spell with only a moment of cooldown left waits for it instead of 'Spell is not ready yet'.", "1" },
      { "SpellQueueWindowMs", "Queue window", "How long before a cast ends the next one can be queued. Bigger = easier, but a misclick is harder to take back.", "500", 0, 1000, 10, "ms" },
      { "CooldownQueueWindowMs", "Cooldown window", "How much cooldown may be left for a spell to be queued.", "250", 0, 1000, 10, "ms" },
      { "TargetingQueueWindowMs", "Ground spell window", "The queue window for ground spells.", "500", 0, 1000, 10, "ms" },
      { "OnSwingBufferCooldownMs", "On-swing wait", "After an on-swing spell, how long before the next on-swing spell can be queued.", "500", 0, 1000, 10, "ms" },
    } },
    { "Channels", "Interface\\Icons\\Spell_Nature_Lightning", "Drain Life, Arcane Missiles, Blizzard, Mind Flay, Tranquility ...", {
      { "ChannelQueueWindowMs", "Channel queue window", "How long before a channel ends the next spell can be queued.", "1500", 0, 3000, 50, "ms" },
      { "ChannelLatencyReductionPercentage", "End channels early by", "This much of your ping is taken off the end of a channel, so the next spell starts sooner without losing the last tick.", "75", 0, 100, 5, "%" },
      { "InterruptChannelsOutsideQueueWindow", "A new spell stops the channel", "Outside the queue window, casting stops your channel at once (the game's own way). Off = it waits.", "0" },
      { "DoubleCastToEndChannelEarly", "Press twice to end it on the next tick", "Press the same spell twice within 350 ms during a channel: it ends after its next tick.", "0" },
    } },
    { "Ground spells", "Interface\\Icons\\Spell_Arcane_Blink", "Spells you aim on the ground with the green circle.", {
      { "QuickcastTargetingSpells", "Quick cast every ground spell", "They land on your cursor at once, no circle to click.", "0" },
      { "QuickcastOnDoubleCast", "Quick cast by pressing twice", "Press a ground spell twice to cast it at the cursor (the game would cancel the circle instead).", "0" },
    } },
    { "Safety", "Interface\\Icons\\Spell_Holy_SealOfSacrifice", "Stops a few costly accidents.", {
      { "PreventRightClickTargetChange", "Right-click doesn't change target in combat", "Turning the camera with the right mouse button no longer picks someone else in a fight.", "0" },
      { "PreventRightClickPvPAttack", "Right-click doesn't attack PvP-flagged players", "No accidental PvP flag from a right-click.", "0" },
      { "PreventMountingWhenBuffCapped", "No mounting with 32 buffs", "With a full buff bar the mount aura can't land and you could not get off again: this blocks the mount instead.", "1" },
      { "SpamProtectionEnabled", "Spam protection", "While the server answers your cast, more presses of it are ignored (spamming confuses the queue).", "1" },
      { "RetryServerRejectedSpells", "Retry spells the server turned down", "'Not ready yet' / 'another action in progress' from the server: tried again by itself.", "1" },
    } },
    { "Chat bubbles", "Interface\\Icons\\INV_Misc_Note_01", "Speech bubbles over heads.", {
      { "ChatBubbleDistance", "Bubble distance", "How far away chat bubbles are still drawn.", "60", 10, 150, 5, "yd" },
      { "ChatBubblesWhisper", "Bubbles for whispers", nil, "0" },
      { "ChatBubblesRaid", "Bubbles for raid leader and warnings", nil, "0" },
      { "ChatBubblesBattleground", "Bubbles for battleground chat", nil, "0" },
    } },
    { "Extras", "Interface\\Icons\\INV_Misc_Book_09", nil, {
      { "EnableEnhancedTooltips", "More on tooltips", "Proc chance, internal cooldowns and item cooldowns on spell and item tooltips.", "1" },
      { "EnableLocalSetRaidTarget", "Raid marks when alone", "Marks work for you even out of a group (only you see them).", "1" },
      { "PreserveGreaterDemonAutocast", "Warlocks: keep Felguard / Doomguard autocast", "Their autocast choices come back when you resummon or swap them.", "1" },
    } },
    { "Fine tuning (advanced)", "Interface\\Icons\\INV_Misc_PocketWatch_01", "Leave these alone unless you know why: nampower's defaults suit most connections.", {
      { "MinBufferTimeMs", "Smallest buffer", "Added to each cast so the server never gets it too early. nampower adjusts it, never below this.", "55", 0, 200, 5, "ms" },
      { "NonGcdBufferTimeMs", "Buffer after off-GCD spells", "Wait after each spell that isn't on the global cooldown.", "100", 0, 300, 5, "ms" },
      { "MaxBufferIncreaseMs", "Biggest buffer step", "How much the buffer may grow each time the server turns a cast down.", "30", 0, 100, 5, "ms" },
      { "OptimizeBufferUsingPacketTimings", "Tune the buffer from your ping", "Uses your latency and the server's timings to set the buffer.", "0" },
      { "ReplaceMatchingNonGcdCategory", "Newer off-GCD spell replaces the queued one", "Two off-GCD spells of the same kind: the last one pressed goes.", "0" },
    }, true },
    { "Unit events (advanced)", "Interface\\Icons\\Spell_ChargePositive", "nampower can send health / mana / aura events for every unit around you by GUID. In crowds that is a lot of events.", {
      { "EnableUnitEventsGuid", "Unit events by GUID", "Health, mana and aura events for every unit near you, named by GUID (like SuperWoW). Add-ons that track any unit by GUID (DoT trackers, auto markers) want this.", "1" },
      { "EnableUnitEventsGuidFiltering", "Filter the busiest GUID events", "Keeps the GUID events but drops the ones that fire hundreds of times a second in raids (they have their own _GUID events). Keep it on.", "1" },
    }, true },
  }
  local function Get(cv)
    local ok, v = pcall(GetCVar, "NP_" .. cv)
    if ok then return v end
  end
  local function Set(cv, v) pcall(SetCVar, "NP_" .. cv, tostring(v)) end
  NP.Get, NP.Set = Get, Set
  function NP.Loaded() return Get("SpellQueueWindowMs") ~= nil end
  -- every setting back to nampower's own default
  function NP.Defaults()
    for _, c in ipairs(NP.CARDS) do for _, s in ipairs(c[4]) do if Get(s[1]) ~= nil then Set(s[1], s[4]) end end end
  end
  -- how many differ from the defaults
  function NP.Changed()
    local n = 0
    for _, c in ipairs(NP.CARDS) do
      for _, s in ipairs(c[4]) do
        local v = Get(s[1])
        if v ~= nil and tonumber(v) ~= tonumber(s[4]) then n = n + 1 end
      end
    end
    return n
  end

  local function BuildNP(p)
    W.Heading(p, "nampower", { about = "The settings of nampower.dll: spell queueing (your next spell goes off with no gap "
      .. "from your ping), channels, ground spells, safety and chat bubbles. Saved by the game for all your characters." })
    if not NP.Loaded() then
      W.Note(p, "|cffffcc00nampower isn't loaded.|r Get it with the Octo Installer (Linux and Mac: install-linux.sh) and start the "
        .. "game through VanillaFixes.exe (OctoLauncher's Play with vanillaFixes on). Then come back here.")
      return
    end
    W.Live(p, function()
      local v = ""
      if type(_G.GetNampowerVersion) == "function" then
        local ok, a, b, c = pcall(_G.GetNampowerVersion)
        if ok and a then v = " " .. a .. "." .. (b or 0) .. "." .. (c or 0) end
      end
      local n = NP.Changed()
      return "nampower" .. v .. " is loaded.  " .. (n == 0 and "|cff999999All on nampower's defaults.|r" or ("|cffffd24d" .. n .. " changed from its defaults.|r"))
    end, 2)
    W.Buttons(p, { { "Back to nampower's defaults", function() NP.Defaults() if O.Rebuild then O:Rebuild("stnampower") end end, 200,
      "Every setting on this page back to what nampower ships with.", role = "danger" } })
    for _, card in ipairs(NP.CARDS) do
      W.Card(p, card[1], { icon = card[2], tip = card[3], folded = card[5] })
      for _, s in ipairs(card[4]) do
        local cv, def = s[1], s[4]
        if Get(cv) ~= nil then
          local tip = (s[3] and (s[3] .. " ") or "") .. "nampower's default: " .. (s[5] and (def .. " " .. s[8]) or (def == "1" and "on" or "off")) .. ". (NP_" .. cv .. ")"
          if s[5] then
            local u = s[8]
            W.Slider(p, s[2], tip, s[5], s[6], s[7], function() return tonumber(Get(cv)) or tonumber(def) end,
              function(v) Set(cv, math.floor(v + .5)) end, function(v) return (v or 0) .. " " .. u end)
          else
            W.Check(p, s[2], tip, function() return Get(cv) == "1" end, function(v) Set(cv, v and "1" or "0") end)
          end
        end
      end
    end
    W.Note(p, "Nameplate distance is on the Nameplates page. The settings above are the game's own (Config.wtf): profiles "
      .. "and UI layouts don't change them.")
  end
  O:AddPage("DLLs", "stnampower", "nampower", BuildNP)
end)
