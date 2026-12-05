pfUI:RegisterModule("perf-pc", "vanilla", function ()
  -- pfUI Octo :: Settings > Performance > "Best FPS for your PC" (5 Dec 2026, user: "add in recommended PC setup for the
  -- best FPS in the performance tab ... it detects your gfx card and if you are on windows or not ... what to enable in
  -- graphics settings what to run and how. Make it dependant on their system ... Tell them if it detects a wrong setting
  -- and they could try something else. Make it alert them to the performance tab if there is something wrong").
  --
  -- The game's Lua can't see the graphics card or Windows: the Octo Installer (2.3.0, Write-PcReport; Linux:
  -- install-linux.sh) writes them as a data-only addon, Interface\AddOns\OctoPC, global OCTO_PC:
  --   made (unix time), os ("Windows" / "Linux"), osname, build, cpu, cores, threads, ram (GB),
  --   gpu = { { name, maker = nvidia/amd/intel/other, driver, date = "yyyy-mm-dd", vram (MB), active } },
  --   gpupref (Windows' per-app choice for WoW.exe: 2 = high performance, 1 = power saving), hz / maxhz (desktop now /
  --   fastest at that size), laptop, onbattery, power (balanced/high/ultimate/saver/custom), powermode
  --   (efficiency/balanced/performance), hags, gamemode, dvr, dvrbg (background recording), compat (WoW.exe's
  --   compatibility flags), dxvk (d3d9.dll is DXVK), vulkan, dxvkcap, dxvktex, disk (SSD/HDD), vf (VanillaFixes.exe),
  --   Linux: kernel, gamemodeinstalled.
  -- Without it, only what the game itself shows is checked (CVars, DLLs, memory) and the page says how to get it.
  local PF = pfUI.perf
  if not PF or not PF.CVar then return end
  local PC = {}
  pfUI.perfpc = PC
  local CVar = PF.CVar
  local function G() return C.perf end
  local function Say(msg) DEFAULT_CHAT_FRAME:AddMessage("|cff33ccffpfUI Octo|r: " .. msg) end

  function PC.Report() local s = _G.OCTO_PC if type(s) == "table" then return s end end
  local function Num(v) return tonumber(v) or 0 end

  -- the card that draws the game: the first NVIDIA / AMD one, else the first listed
  function PC.MainGPU()
    local s = PC.Report()
    if not s or type(s.gpu) ~= "table" then return end
    for _, g in ipairs(s.gpu) do if g.maker == "nvidia" or g.maker == "amd" then return g end end
    return s.gpu[1]
  end
  -- a laptop-style pair: an Intel (or AMD) chip in the processor plus a separate card
  function PC.Hybrid()
    local s = PC.Report()
    if not s or type(s.gpu) ~= "table" or table.getn(s.gpu) < 2 then return false end
    local big, small = false, false
    for _, g in ipairs(s.gpu) do
      if g.maker == "nvidia" or (g.maker == "amd" and Num(g.vram) >= 3000) then big = true end
      if g.maker == "intel" or (g.maker == "amd" and Num(g.vram) < 3000) then small = true end
    end
    return big and small
  end
  -- how strong the card is: "high", "mid" or "low" (Intel only / little memory); nil = not known
  function PC.Tier()
    local g = PC.MainGPU()
    if not g then return end
    local v = Num(g.vram)
    if g.maker == "intel" and not string.find(string.lower(g.name or ""), "arc") then return "low" end
    if v > 0 and v < 2000 then return "low" end
    if v > 0 and v < 4000 then return "mid" end
    return "high"
  end
  -- NVIDIA's own version number from Windows' (32.0.16.1692 -> 616.92)
  function PC.DriverText(g)
    if not g or not g.driver then return "?" end
    if g.maker == "nvidia" then
      local digits = string.gsub(g.driver, "%D", "")
      local n = string.len(digits)
      if n >= 5 then
        local last = string.sub(digits, n - 4)
        return string.sub(last, 1, 3) .. "." .. string.sub(last, 4)
      end
    end
    return g.driver
  end
  local function DayNum(ymd)
    local _, _, y, m, d = string.find(tostring(ymd or ""), "(%d+)%-(%d+)%-(%d+)")
    if not y then return end
    return tonumber(y) * 365 + tonumber(m) * 30.4 + tonumber(d)
  end
  local function Today()
    if type(_G.date) ~= "function" then return end
    return DayNum(_G.date("%Y-%m-%d"))
  end
  -- days since the report was written
  function PC.Age()
    local s = PC.Report()
    if not s or not s.made or type(_G.time) ~= "function" then return end
    return math.floor((_G.time() - Num(s.made)) / 86400)
  end
  function PC.DriverAge(g)
    local a, b = DayNum(g and g.date), Today()
    if a and b then return math.floor(b - a) end
  end
  function PC.OnLinux()
    local s = PC.Report()
    return (s and s.os == "Linux") or G().linux == "1"
  end

  -- the game's graphics that suit each kind of card { cvar, value, what }
  PC.LOOKS = {
    high = { { "gxMultisample", "4", "Multisampling 4x" }, { "anisotropic", "16", "Texture filtering 16x" }, { "farclip", "777", "Full view distance" },
      { "gxFixLag", "0", "No forced wait for the card" } },
    mid = { { "gxMultisample", "2", "Multisampling 2x" }, { "anisotropic", "8", "Texture filtering 8x" }, { "farclip", "500", "View distance 500" },
      { "weatherDensity", "1", "Light weather" }, { "gxFixLag", "0", "No forced wait for the card" } },
    low = { { "gxMultisample", "1", "No multisampling" }, { "anisotropic", "4", "Texture filtering 4x" }, { "farclip", "350", "View distance 350" },
      { "weatherDensity", "0", "No weather" }, { "particleDensity", "0.5", "Half the spell particles" }, { "specular", "0", "No shine on surfaces" },
      { "gxFixLag", "0", "No forced wait for the card" } },
  }
  function PC.LookFor() return PC.Tier() or "mid" end
  function PC.LookDiffs(tier)
    local out = {}
    for _, c in ipairs(PC.LOOKS[tier or PC.LookFor()] or {}) do
      local cur = CVar(c[1])
      if cur ~= nil and tonumber(cur) ~= tonumber(c[2]) then table.insert(out, c) end
    end
    return out
  end

  -- ---------------------------------------------------------------- the checks
  -- lvl 3 = slows the game a lot, 2 = worth changing, 1 = a tip; cvars = { { cvar, value } } this page can set
  -- (with the 15 s keep-or-undo box), fix = function for anything else
  local function Add(list, lvl, id, text, how, extra)
    local f = extra or {}
    f.lvl, f.id, f.text, f.how = lvl, id, text, how
    table.insert(list, f)
  end
  function PC.Check()
    local out = {}
    local s = PC.Report()
    local g = PC.MainGPU()
    local tier = PC.Tier()
    local win = s and s.os == "Windows"
    -- how the game was started
    local dlls = 0
    for _, d in ipairs(PF.DLLs()) do if d[2] then dlls = dlls + 1 end end
    if dlls == 0 then
      Add(out, 3, "nodlls", "The game was started without its DLLs.",
        "Start it with OctoLauncher's Play (its vanillaFixes mod on) or the \"Play OctoWoW\" desktop shortcut - never WoW.exe itself. Without them there is no PerfBoost, no nampower and no memory fixes.")
    end
    if PF.profiling then
      Add(out, 3, "profiling", "Measuring (the game's profiler) is on - it costs frames all the time.",
        "Switch it off when you have your numbers.", { fixlabel = "Stop measuring (reload)", fix = function() PF.SetProfiling(false) end })
    end
    if CVar("gxFixLag") == "1" then
      Add(out, 2, "fixlag", "The game waits for the graphics card after every frame (gxFixLag).",
        "Off = more frames; the difference in mouse delay is tiny.", { cvars = { { "gxFixLag", "0" } } })
    end
    -- the screen
    local hz = PF.CurrentHz() or 60
    local maxhz = s and Num(s.maxhz) or 0
    if PF.Windowed() then
      if s and Num(s.hz) > 0 and maxhz > Num(s.hz) then
        Add(out, 2, "deskhz", "Windows runs your screen at " .. s.hz .. " Hz, but it can do " .. maxhz .. " Hz.",
          "In windowed mode the game uses the desktop's rate. Windows: Settings > System > Display > Advanced display > Choose a refresh rate > " .. maxhz .. " Hz.")
      end
    elseif maxhz > hz + 1 then
      Add(out, 2, "gamehz", "The game draws at " .. hz .. " Hz in full screen, your screen can do " .. maxhz .. " Hz.",
        "Set the refresh rate to " .. maxhz .. " Hz (the Your monitor card below, or this button).", { cvars = { { "gxRefresh", tostring(maxhz) } } })
    end
    if CVar("gxVSync") == "0" and not (s and Num(s.dxvkcap) > 0) then
      Add(out, 1, "nocap", "Vsync is off and there is no frame cap: the card runs flat out (heat, fan noise, battery).",
        "Turn vsync on, or put a frame cap in dxvk.conf (the \"Copy frame cap (dxvk.conf)\" button in Your monitor).")
    end
    if CVar("gxCursor") == "0" then
      Add(out, 1, "cursor", "The mouse pointer is drawn by the game, so it stutters when the frame rate drops.",
        "Hardware cursor on: Windows draws it, always smooth.", { cvars = { { "gxCursor", "1" } } })
    end
    -- the game's graphics against the card
    if tier == "low" or tier == "mid" then
      local d = PC.LookDiffs(tier)
      if table.getn(d) > 0 then
        local names = {}
        local cv = {}
        for _, c in ipairs(d) do table.insert(names, c[3]) table.insert(cv, { c[1], c[2] }) end
        Add(out, 2, "look", "Some graphics settings are heavy for " .. (g and g.name or "this card") .. ".",
          "Suggested: " .. table.concat(names, ", ") .. ".", { cvars = cv })
      end
    end
    -- memory
    if PF.kb and PF.kb > 350 * 1024 then
      Add(out, 2, "luamem", "Add-ons hold " .. string.format("%.0f", PF.kb / 1024) .. " MB of Lua memory.",
        "The 32-bit game has 4 GB for everything. /pfperf shows which add-on holds it; turn off what you don't use.")
    end
    if not PF.HasPB() and dlls > 0 then
      Add(out, 1, "perfboost", "PerfBoost isn't loaded.", "The biggest gain in raids and cities: tick it under Optional extras in the Octo Installer.")
    end
    -- Linux
    if s and s.os == "Linux" and G().linux ~= "1" then
      Add(out, 2, "linux", "You play on Linux, but the Linux settings are off.", "Turns on the settings in Playing on Linux below.",
        { fixlabel = "Linux settings on", fix = function() G().linux = "1" PF.ApplyLinux() end })
    end
    if s and s.os == "Linux" and s.gamemodeinstalled == false then
      Add(out, 1, "lxgamemode", "Feral GameMode isn't installed.", "Install the gamemode package and start the game with gamemoderun (the Copy launch option button below).")
    end
    -- Windows (from the Octo Installer's report)
    if win then
      if s.onbattery then
        Add(out, 3, "battery", "Your laptop runs on battery.", "Plug it in: on battery the graphics card is held back to a fraction of its speed.")
      end
      if PC.Hybrid() and Num(s.gpupref) ~= 2 then
        Add(out, 3, "gpupref", "Windows may run the game on the slow chip instead of " .. (g and g.name or "your graphics card") .. ".",
          "Octo Installer > Set up Windows does it. By hand: Settings > System > Display > Graphics > Add desktop app > WoW.exe and VanillaFixes.exe > Options > High performance. Then restart the game.")
      end
      if s.power == "saver" or s.powermode == "efficiency" then
        Add(out, 2, "power", "Windows is set to save power.", "Settings > System > Power & battery > Power mode > Best performance.")
      end
      if s.dvrbg then
        Add(out, 2, "dvrbg", "Windows records your games in the background (Game Bar).", "Settings > Gaming > Captures > \"Record what happened\" Off.")
      end
      if s.gamemode == false then
        Add(out, 1, "gamemode", "Windows' Game Mode is off.", "Settings > Gaming > Game Mode > On: Windows gives the game first go at the processor.")
      end
      local age = PC.DriverAge(g)
      if g and age and age > 365 then
        local where = g.maker == "nvidia" and "nvidia.com/drivers (or the NVIDIA app)" or g.maker == "amd" and "amd.com/support (AMD Software: Adrenalin)"
          or g.maker == "intel" and "intel.com (Driver & Support Assistant)" or "the maker's site"
        Add(out, 2, "driver", "Your graphics driver is " .. math.floor(age / 30) .. " months old (" .. (g.date or "?") .. ").", "Get the newest from " .. where .. ".")
      end
      if s.dxvk and s.vulkan == false then
        Add(out, 3, "novulkan", "DXVK is in the game folder but Windows has no Vulkan.",
          "DXVK needs Vulkan: update the graphics driver. If the card is too old for Vulkan, rename d3d9.dll in the game folder to d3d9.dll.off.")
      end
      if s.dxvk and not s.dxvktex then
        Add(out, 2, "dxvktex", "dxvk.conf lacks the white-textures crash fix.", "Open the Octo Installer and press Install / update: it adds d3d9.textureMemory = 0.")
      end
      if not s.dxvk and s.vulkan and tier ~= "low" then
        Add(out, 1, "nodxvk", "The game runs on its own old DirectX 9, not DXVK.",
          "DXVK (d3d9.dll in the game folder) usually gives more and steadier frames on NVIDIA and AMD cards. OctoLauncher brings it.")
      end
      if s.compat and (string.find(s.compat, "WIN") or string.find(s.compat, "COLOR") or string.find(s.compat, "640X480")) then
        Add(out, 2, "compat", "WoW.exe has Windows compatibility settings on (" .. s.compat .. ").",
          "Right-click WoW.exe > Properties > Compatibility: untick \"Run this program in compatibility mode\" and reduced colour.")
      end
      if s.disk == "HDD" then
        Add(out, 1, "hdd", "The game is on a hard disk.", "Moving the game folder to an SSD makes loading screens and new zones much faster.")
      end
    end
    if s then
      local age = PC.Age()
      if age and age > 30 then
        Add(out, 1, "old", "Your PC was last checked " .. age .. " days ago.", "Open the Octo Installer once to check again (it only reads, changes nothing).")
      end
    end
    table.sort(out, function(a, b) if a.lvl ~= b.lvl then return a.lvl > b.lvl end return a.id < b.id end)
    return out
  end

  -- every in-game setting the checks and the card's look want, as one keep-or-undo change
  function PC.SetupAll(after)
    local list, seen = {}, {}
    local function Want(cv, v) if not seen[cv] then seen[cv] = true table.insert(list, { cv, v }) end end
    for _, f in ipairs(PC.Check()) do
      if f.cvars then for _, c in ipairs(f.cvars) do Want(c[1], c[2]) end end
    end
    for _, c in ipairs(PC.LookDiffs(PC.LookFor())) do Want(c[1], c[2]) end
    local s = PC.Report()
    if s and s.os == "Linux" and G().linux ~= "1" then G().linux = "1" PF.ApplyLinux(true) end
    if PF.HasPB() and PF.PBLook() ~= "balanced" and PF.PBLook() ~= "raid" then PF.SetPBLook("balanced") end
    if table.getn(list) == 0 or not PF.GxChange(list, "Everything set up for your PC.", after) then
      Say("the game's settings already suit your PC.")
      if after then after(false) end
    end
  end

  -- ---------------------------------------------------------------- what to set, by card maker
  PC.GUIDE = {
    nvidia = { "NVIDIA Control Panel (right-click the desktop) > Manage 3D settings > Program settings > Add > WoW.exe:",
      "Power management mode: Prefer maximum performance",
      "Low latency mode: On",
      "Vertical sync: Use the 3D application setting (pfUI's Your monitor card sets it)",
      "Texture filtering - Quality: High performance",
      "Shader cache size: Driver default (or 10 GB)",
      "Preferred graphics processor (laptops): High-performance NVIDIA processor",
      "NVIDIA app: Instant Replay off unless you use it." },
    amd = { "AMD Software: Adrenalin (right-click the desktop) > Gaming > Games > WoW.exe (Add a game if it is missing):",
      "Radeon Anti-Lag: On",
      "Radeon Chill: Off",
      "Radeon Boost: Off",
      "Wait for Vertical Refresh: Off, unless application specifies",
      "Texture Filtering Quality: Performance",
      "Record & Stream: Instant Replay off unless you use it." },
    intel = { "Intel graphics: the chip shares the processor's power, so the game's own settings matter most:",
      "Press \"Set the game's graphics for my PC\" below (lower multisampling, view distance, weather)",
      "PerfBoost distances on \"Most FPS in raids\" (below)",
      "Plug the laptop in, and Windows' power mode on Best performance",
      "Keep the driver new: Intel Driver & Support Assistant." },
  }
  PC.WINDOWS = {
    "Start the game with OctoLauncher's Play (vanillaFixes on) or the \"Play OctoWoW\" shortcut - never WoW.exe.",
    "Settings > Gaming > Game Mode: On.",
    "Settings > Gaming > Captures: \"Record what happened\" Off.",
    "Settings > System > Power & battery > Power mode: Best performance (laptops: plugged in).",
    "Settings > System > Display > Advanced display: the highest refresh rate your screen offers.",
    "In the game's Video options: Windowed + Maximized is fine and alt-tabs at once; full screen can feel a touch quicker.",
    "Close what you don't need while playing: video in a browser, overlays, recording tools.",
  }
  PC.HYBRID = "Two graphics chips: Settings > System > Display > Graphics > Add desktop app > WoW.exe and VanillaFixes.exe > Options > High performance."

  -- ---------------------------------------------------------------- the card on the Performance page
  local COL = { [3] = "|cffff5555", [2] = "|cffffcc00", [1] = "|cff66bbff" }
  local MARK = { [3] = "Fix this: ", [2] = "Could be better: ", [1] = "Tip: " }
  function PC.Build(p, W, O)
    local function Again() if O and O.Rebuild then O:Rebuild("stperf") end end
    W.Card(p, "Best FPS for your PC", { icon = "Interface\\Icons\\INV_Misc_Gear_08",
      tip = "What your PC has, what slows the game down, and what to set - in the game, in Windows and in your graphics card's own app." })
    local s = PC.Report()
    local g = PC.MainGPU()
    -- what the PC is
    if s then
      local l = {}
      table.insert(l, (s.osname or s.os or "?") .. (s.kernel and (" (" .. s.kernel .. ")") or ""))
      if g then
        table.insert(l, "Graphics: |cffffffff" .. (g.name or "?") .. "|r" .. (Num(g.vram) > 0 and (", " .. string.format("%.0f", Num(g.vram) / 1024) .. " GB") or "")
          .. ", driver " .. PC.DriverText(g) .. (g.date and g.date ~= "" and (" (" .. g.date .. ")") or ""))
      end
      if PC.Hybrid() then
        for _, o in ipairs(s.gpu) do if o ~= g then table.insert(l, "Also: " .. (o.name or "?") .. " (the slower chip)") end end
      end
      if s.cpu then table.insert(l, "Processor: " .. s.cpu .. (s.ram and (", " .. s.ram .. " GB memory") or "")) end
      local scr = {}
      if Num(s.maxhz) > 0 then table.insert(scr, "screen up to " .. s.maxhz .. " Hz" .. (Num(s.hz) > 0 and Num(s.hz) ~= Num(s.maxhz) and (" (now " .. s.hz .. ")") or "")) end
      if s.dxvk ~= nil then table.insert(scr, s.dxvk and "DXVK on" or "no DXVK") end
      if s.laptop then table.insert(scr, s.onbattery and "laptop on battery" or "laptop, plugged in") end
      if s.disk then table.insert(scr, "game on " .. s.disk) end
      if table.getn(scr) > 0 then table.insert(l, table.concat(scr, ", ")) end
      local age = PC.Age()
      table.insert(l, "|cff999999Checked by " .. (s.by or "the Octo Installer") .. (age and (age == 0 and " today" or (" " .. age .. " days ago")) or "") .. ".|r")
      W.Note(p, table.concat(l, "\n"), 0, true)
    else
      W.Note(p, "|cffffcc00Your graphics card and Windows settings aren't known yet.|r The game can't see them: open the Octo Installer "
        .. "once (github.com/bdot89/OctoInstaller - Linux: install-linux.sh) and it writes them for this page (it only reads, changes "
        .. "nothing). Then /reload. Until then only the game's own settings are checked.", 0, true)
    end
    -- what is wrong
    local list = PC.Check()
    local gx = {}
    if table.getn(list) == 0 then
      W.Note(p, "|cff55ff55Nothing found that slows the game down.|r", 0, true)
    end
    for _, f in ipairs(list) do
      W.Note(p, COL[f.lvl] .. MARK[f.lvl] .. "|r" .. f.text, 0, true)
      if f.how then W.Note(p, f.how, 14) end
      if f.cvars then for _, c in ipairs(f.cvars) do table.insert(gx, c) end end
      if f.fix then
        local fn = f.fix
        W.Buttons(p, { { f.fixlabel or "Fix it", function() fn() Again() end, 170 } })
      end
    end
    -- (user: "add a setup to your system button ... that changes all settings") everything the game can set, at once
    W.Buttons(p, { { "Set up everything for my PC", function() PC.SetupAll(Again) end, 230,
      "In one go: the game's graphics for your card, the fixes marked above, your screen's fastest refresh rate, "
      .. "PerfBoost on Balanced (if loaded) and the Linux settings on Linux. Restarts the graphics (a second of black) and "
      .. "asks to keep it - not kept within 15 s = all put back. Windows and graphics-card settings stay yours (the steps below).", role = "go" } })
    local btns = {}
    if table.getn(gx) > 0 then
      table.insert(btns, { "Fix the game's settings (" .. table.getn(gx) .. ")", function()
        PF.GxChange(gx, "pfUI Octo set the game's settings for your PC.", function() Again() end)
      end, 210, "Sets the ones marked above and restarts the graphics (a second of black). Not kept within 15 s = put back by itself.", role = "go" })
    end
    table.insert(btns, { "Check again", Again, 120, "Looks at everything again." })
    W.Buttons(p, btns)
    -- the game's graphics for this card
    local tier = PC.LookFor()
    local looks = {}
    for _, c in ipairs(PC.LOOKS[tier]) do table.insert(looks, c[3]) end
    W.Note(p, "|cffffffffThe game's graphics for " .. (PC.Tier() and ((g and g.name) or "your card") or "a card we don't know (middle settings)") .. ":|r "
      .. table.concat(looks, ", ") .. ".", 0, true)
    W.Buttons(p, { { "Set the game's graphics for my PC", function()
      local d = PC.LookDiffs(tier)
      local cv = {}
      for _, c in ipairs(d) do table.insert(cv, { c[1], c[2] }) end
      if table.getn(cv) == 0 or not PF.GxChange(cv, "Graphics set for your PC.", function() Again() end) then Say("the graphics are already set like that.") end
    end, 240, "Restarts the graphics (a second of black) and asks to keep it; not kept within 15 s = put back by itself.", role = "go" } })
    -- the graphics card's own app
    local maker = g and g.maker
    if maker == "nvidia" or maker == "amd" or maker == "intel" then
      local gl = PC.GUIDE[maker]
      local t = { "|cffffffff" .. gl[1] .. "|r" }
      for i = 2, table.getn(gl) do table.insert(t, "  - " .. gl[i]) end
      W.Note(p, table.concat(t, "\n"), 0, true)
    elseif not s then
      W.Note(p, "|cffffffffIn your graphics card's app|r (NVIDIA Control Panel / AMD Adrenalin) for WoW.exe: maximum performance, "
        .. "low latency / Anti-Lag on, vsync left to the game, texture filtering on performance.", 0, true)
    end
    -- Windows / Linux
    if PC.OnLinux() then
      W.Note(p, "|cffffffffOn Linux:|r keep DXVK on (not WineD3D), Esync / Fsync on (Lutris, Proton do it), start with gamemoderun, "
        .. "and use the Playing on Linux card below.", 0, true)
    else
      local t = { "|cffffffffIn Windows|r (the Octo Installer's |cff33ccffSet up Windows|r button does the Game Mode, recording, "
        .. "graphics card and power steps for you, asks first, and can put them back):" }
      for _, w in ipairs(PC.WINDOWS) do table.insert(t, "  - " .. w) end
      if PC.Hybrid() then table.insert(t, "  - " .. PC.HYBRID) end
      W.Note(p, table.concat(t, "\n"), 0, true)
    end
    W.Check(p, "Tell me at login when something slows the game", "One message after you log in when a check above is red or yellow - "
      .. "again only when something new turns up.", function() return G().pcalert == "1" end, function(v) G().pcalert = v and "1" or "0" end)
  end

  -- ---------------------------------------------------------------- the login alert
  local function Cache()
    _G.pfUI_cache = _G.pfUI_cache or {}
    return _G.pfUI_cache
  end
  function PC.Problems()
    local out = {}
    for _, f in ipairs(PC.Check()) do if f.lvl >= 2 then table.insert(out, f) end end
    return out
  end
  function PC.OpenPage()
    local O = pfUI.octoui and pfUI.octoui.Options
    if O and O.Open then O:Open("stperf") end
  end
  function PC.Toast(list)
    local b = PC.toast
    if not b then
      b = CreateFrame("Frame", "pfOctoPerfAlert", UIParent)
      PC.toast = b
      b:SetWidth(380) b:SetHeight(104)
      b:SetPoint("TOP", UIParent, "TOP", 0, -140)
      b:SetFrameStrata("DIALOG")
      if pfUI.api.CreateBackdrop then pfUI.api.CreateBackdrop(b) end
      b.text = b:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
      b.text:SetPoint("TOP", b, "TOP", 0, -12)
      b.text:SetWidth(356)
      local function Btn(label, x, fn)
        local bt = CreateFrame("Button", nil, b, "UIPanelButtonTemplate")
        bt:SetWidth(150) bt:SetHeight(24)
        bt:SetPoint("BOTTOM", b, "BOTTOM", x, 12)
        bt:SetText(label)
        bt:SetScript("OnClick", fn)
        if pfUI.api.SkinButton then pcall(pfUI.api.SkinButton, bt) end
        return bt
      end
      Btn("Show me", -80, function() Cache().perfpcsig = PC.toast.sig PC.toast:Hide() PC.OpenPage() end)
      Btn("Later", 80, function() PC.toast:Hide() end)
      b:SetScript("OnUpdate", function() if GetTime() > (this.till or 0) then this:Hide() end end)
    end
    local first = list[1]
    local more = table.getn(list) - 1
    b.text:SetText("|cff33ccffpfUI Octo|r: something slows your game down\n|cffffcc00" .. first.text .. "|r"
      .. (more > 0 and ("\n+ " .. more .. " more") or "") .. "\nSettings > Performance > Best FPS for your PC")
    b.till = GetTime() + 40
    b:Show()
  end
  function PC.Alert()
    if G().pcalert ~= "1" then return end
    local list = PC.Problems()
    if table.getn(list) == 0 then Cache().perfpcsig = nil return end
    local ids = {}
    for _, f in ipairs(list) do table.insert(ids, f.id) end
    local sig = table.concat(ids, ",")
    if Cache().perfpcsig == sig then return end
    Say(table.getn(list) .. " thing(s) slow your game down: " .. list[1].text .. " - /pfperf pc (Settings > Performance).")
    PC.Toast(list)
    PC.toast.sig = sig
  end
  local ev = CreateFrame("Frame")
  ev:RegisterEvent("PLAYER_ENTERING_WORLD")
  ev:SetScript("OnEvent", function()
    this:UnregisterEvent("PLAYER_ENTERING_WORLD")
    this.at = GetTime() + 20
    this:SetScript("OnUpdate", function()
      if GetTime() < this.at then return end
      this:SetScript("OnUpdate", nil)
      if UnitAffectingCombat and UnitAffectingCombat("player") then this.at = GetTime() + 30 return end
      pcall(PC.Alert)
    end)
  end)

  -- /pfperf pc
  local old = _G.SlashCmdList and _G.SlashCmdList.PFPERF
  if old then
    _G.SlashCmdList.PFPERF = function(msg)
      if string.lower(msg or "") == "pc" then PC.OpenPage() return end
      old(msg)
    end
  end
end)
