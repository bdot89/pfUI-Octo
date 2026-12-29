if UpsiUI_Skip then return end pfUI:RegisterModule("perf-pc", "vanilla", function ()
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
  local function Say(msg) DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r: " .. msg) end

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

  -- (10 Dec 2026, Deathanu: "is there a way to update in mac?") install-linux.sh runs on a Mac too and says so
  function PC.OnMac()
    local s = PC.Report()
    return s and s.os == "Mac" or false
  end

  -- the game's graphics that suit each kind of card { cvar, value, what }
  PC.LOOKS = {
    high = { { "gxMultisample", "4", "Multisampling 4x" }, { "anisotropic", "16", "Texture filtering 16x" }, { "farclip", "777", "Full view distance" },
      { "gxFixLag", "0", "No forced wait for the card" }, { "shadowLOD", "0", "No blob shadows (DucielPerf's tip)" } },
    mid = { { "gxMultisample", "2", "Multisampling 2x" }, { "anisotropic", "8", "Texture filtering 8x" }, { "farclip", "500", "View distance 500" },
      { "weatherDensity", "1", "Light weather" }, { "gxFixLag", "0", "No forced wait for the card" }, { "shadowLOD", "0", "No blob shadows (DucielPerf's tip)" } },
    low = { { "gxMultisample", "1", "No multisampling" }, { "anisotropic", "4", "Texture filtering 4x" }, { "farclip", "350", "View distance 350" },
      { "weatherDensity", "0", "No weather" }, { "particleDensity", "0.5", "Half the spell particles" }, { "specular", "0", "No shine on surfaces" },
      { "gxFixLag", "0", "No forced wait for the card" }, { "shadowLOD", "0", "No blob shadows (DucielPerf's tip)" } },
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
  -- (29 Dec 2026, Lobo in ZG: #132 at 0069C715, again and again; brues: "your farclip is really really high") The game
  -- draws a line from the mouse to the edge of the view and notes every map cell on it in a list made for 777 yards.
  -- Launchers raised the limit of the setting, not the list: a longer line writes past its end and the game is gone.
  PC.FARMAX = 777
  local function Kept()
    local c = _G.pfUI_cache
    return type(c) == "table" and type(c.perfsaved) == "table" and c.perfsaved or nil
  end
  -- the view distance when it is too far: as it is now, or as the raid graphics (perf.lua ApplyFX) would put it back
  function PC.TooFar()
    local now, kept = tonumber(CVar("farclip")) or 0, Kept()
    kept = kept and tonumber(kept.farclip) or 0
    local far = math.max(now, kept)
    if far > PC.FARMAX then return far end
  end
  function PC.FixFar()
    local kept = Kept()
    if kept and (tonumber(kept.farclip) or 0) > PC.FARMAX then kept.farclip = tostring(PC.FARMAX) end
    if (tonumber(CVar("farclip")) or 0) > PC.FARMAX then pcall(SetCVar, "farclip", tostring(PC.FARMAX)) end
    if PC.TooFar() then
      Say("the view distance could not be changed. Close the game and set farclip to 777 in WTF\\Config.wtf.")
      return false
    end
    Say("view distance set to 777. If a launcher or tweak raises it, turn it down there too.")
    return true
  end
  -- its own window, soon after login: this one crashes the game, it does not only slow it. "Leave it" is remembered
  -- for that distance.
  function PC.WarnFar()
    local far = PC.TooFar()
    _G.pfUI_cache = _G.pfUI_cache or {}
    if not far then _G.pfUI_cache.farclipok = nil return false end
    if tonumber(_G.pfUI_cache.farclipok) == far then return false end
    if not StaticPopupDialogs or not StaticPopup_Show then return false end
    StaticPopupDialogs["UPSIUI_FARCLIP"] = {
      text = "|cff33b3ffUpsi|cffffffffUI|r\n\nYour view distance is |cffff6060" .. string.format("%d", far) .. "|r. "
        .. "Above 777 the game can crash with error #132.\n\nSet it to 777 now?",
      button1 = "Set to 777", button2 = "Leave it",
      OnAccept = function() PC.FixFar() end,
      -- (another window closing it asks again next time; the game sends "clicked" for Esc too)
      OnCancel = function(_, why) if why == "clicked" then _G.pfUI_cache.farclipok = far end end,
      timeout = 0, whileDead = 1, hideOnEscape = 1,
    }
    StaticPopup_Show("UPSIUI_FARCLIP")
    return true
  end
  function PC.Check()
    local out = {}
    local far = PC.TooFar()
    if far then
      Add(out, 3, "farclip", "Your view distance is " .. string.format("%d", far) .. ": the game can crash (error #132).",
        "777 is as far as the game was made for.", { fixlabel = "Set to 777", fix = function() PC.FixFar() end })
    end
    local s = PC.Report()
    local g = PC.MainGPU()
    local tier = PC.Tier()
    local win = s and s.os == "Windows"
    -- how the game was started
    local dlls = 0
    for _, d in ipairs(PF.DLLs()) do if d[2] then dlls = dlls + 1 end end
    if dlls == 0 then
      Add(out, 3, "nodlls", "The game was started without its DLLs.",
        "Start it with OctoLauncher's Play (its vanillaFixes mod on) or the \"Play OctoWoW\" desktop shortcut - never WoW.exe itself. Without them there is no DucielPerf, no nampower and no memory fixes.")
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
        "Set the refresh rate to " .. maxhz .. " Hz (One-click setup does it, or the Your monitor card).", { cvars = { { "gxRefresh", tostring(maxhz) } } })
    end
    if CVar("gxVSync") == "0" and not (s and Num(s.dxvkcap) > 0) then
      Add(out, 1, "nocap", "Vsync is off and there is no frame cap: the card runs flat out (heat, fan noise, battery).",
        "Turn vsync on, or put a frame cap in dxvk.conf (the \"Copy frame cap (dxvk.conf)\" button in Your monitor).")
    end
    -- (no hardware-cursor tip: user 5 Dec 2026, "this makes people lag usually")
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
        "The 32-bit game has 4 GB for everything. /upsiperf shows which add-on holds it; turn off what you don't use.")
    end
    -- (user: "why is perfboost not on our install?" - it is an old archived copy, an optional extra; DucielPerf is the
    -- speed DLL in our standard set, so only say something when neither is there)
    if dlls > 0 and not PF.HasDuciel() then
      Add(out, 2, "duciel", "DucielPerf isn't loaded.", "The speed and crash-fix DLL in our standard set (BigWigs' danger areas need it too): "
        .. "tick DucielPerf on the Octo Installer's DLLs tab, press Install / update and restart the game.")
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
  function PC.HasDuciel() return PF.HasDuciel() end

  -- ---------------------------------------------------------------- one-click setup with before / after
  -- (user 5 Dec 2026: "if you press the setup buttons that do settings for you it should show before and after and
  -- able to go back to before".) What it would change is listed before the click; what it did is kept in
  -- pfUI_cache.perfpcundo = { when, rows = { { cvar, before, after } } } until "Go back to before" (or until none of
  -- them is still at its new value - the 15 s keep box put them back, or they were changed by hand).
  local function OnOff(v) return tostring(v) == "1" and "on" or "off" end
  PC.NAMES = {
    gxMultisample = { "Multisampling", function(v) return tonumber(v) and tonumber(v) > 1 and (v .. "x") or "off" end },
    anisotropic = { "Texture filtering", function(v) return v .. "x" end },
    farclip = { "View distance", function(v) return string.format("%d", tonumber(v) or 0) .. " yd" end },
    gxFixLag = { "Wait for the graphics card", OnOff },
    weatherDensity = { "Weather", function(v) return ({ ["0"] = "off", ["1"] = "low", ["2"] = "medium", ["3"] = "high" })[string.format("%d", tonumber(v) or 0)] or v end },
    particleDensity = { "Spell particles", function(v) return string.format("%d", (tonumber(v) or 0) * 100 + .5) .. " %" end },
    specular = { "Surface shine", OnOff },
    shadowLOD = { "Blob shadows under units", OnOff },
    gxRefresh = { "Refresh rate", function(v) return v .. " Hz" end },
  }
  function PC.Pretty(cv, v)
    local n = PC.NAMES[cv]
    if v == nil then return n and n[1] or cv, "?" end
    if n then return n[1], n[2](tostring(v)) end
    return cv, tostring(v)
  end
  -- what "Set up everything" would change: { { cvar, wanted } }
  function PC.Planned()
    local list, seen = {}, {}
    local function Want(cv, v)
      if seen[cv] then return end
      local cur = CVar(cv)
      if cur == nil or tonumber(cur) == tonumber(v) then return end
      seen[cv] = true
      table.insert(list, { cv, tostring(v) })
    end
    for _, f in ipairs(PC.Check()) do
      if f.cvars then for _, c in ipairs(f.cvars) do Want(c[1], c[2]) end end
    end
    for _, c in ipairs(PC.LookDiffs(PC.LookFor())) do Want(c[1], c[2]) end
    return list
  end
  local function Store()
    _G.pfUI_cache = _G.pfUI_cache or {}
    return _G.pfUI_cache
  end
  -- the last setup, while at least one of its settings still has the value it set
  function PC.Undo()
    local u = Store().perfpcundo
    if type(u) ~= "table" or type(u.rows) ~= "table" then return end
    for _, r in ipairs(u.rows) do
      if tostring(CVar(r[1])) == tostring(r[3]) then return u end
    end
    Store().perfpcundo = nil
  end
  function PC.SetupAll(after)
    local plan = PC.Planned()
    if table.getn(plan) == 0 then Say("the game's settings already suit your PC.") if after then after(false) end return end
    local rows = {}
    for _, c in ipairs(plan) do table.insert(rows, { c[1], tostring(CVar(c[1])), c[2] }) end
    local when = type(_G.date) == "function" and _G.date("%d %b %H:%M") or ""
    -- (an earlier setup's "before" is kept for the settings it already changed)
    local prev = Store().perfpcundo
    local old = PC.Undo()
    if old then
      local have = {}
      for _, r in ipairs(old.rows) do have[r[1]] = r end
      for _, r in ipairs(rows) do if have[r[1]] then r[2] = have[r[1]][2] end end
      for _, r in ipairs(old.rows) do
        local again = false
        for _, n in ipairs(rows) do if n[1] == r[1] then again = true end end
        if not again then table.insert(rows, r) end
      end
    end
    -- saved BEFORE the change: GxChange calls after (the page rebuild) right away, and the page shows this
    Store().perfpcundo = { when = when, rows = rows }
    if not PF.GxChange(plan, "Set up for your PC: " .. table.getn(plan) .. " setting(s) changed.", after) then Store().perfpcundo = prev end
  end
  function PC.GoBack(after)
    local u = PC.Undo()
    if not u then Say("nothing to put back.") return end
    local list = {}
    for _, r in ipairs(u.rows) do
      local v = r[2]
      -- (never back to a view distance that crashes)
      if r[1] == "farclip" and (tonumber(v) or 0) > PC.FARMAX then v = tostring(PC.FARMAX) end
      table.insert(list, { r[1], v })
    end
    -- (the record stays: PC.Undo drops it once nothing is at its new value - and if the 15 s box puts the setup back,
    -- "Go back to before" is still there)
    if not PF.GxChange(list, "Your settings from before the setup are back.", after) and after then after(false) end
  end

  -- ---------------------------------------------------------------- what to set, by card maker
  PC.GUIDE = {
    nvidia = { title = "NVIDIA settings", icon = "Interface\\Icons\\INV_Misc_Gear_02",
      where = "NVIDIA Control Panel (right-click the desktop) > Manage 3D settings > Program settings > Add > WoW.exe",
      { "Power management mode", "Prefer maximum performance" },
      { "Low latency mode", "On" },
      { "Vertical sync", "Use the 3D application setting" },
      { "Texture filtering - Quality", "High performance" },
      { "Shader cache size", "Driver default (or 10 GB)" },
      { "Preferred graphics processor", "High-performance NVIDIA processor" },
      { "NVIDIA app > Instant Replay", "Off, unless you use it" } },
    amd = { title = "AMD settings", icon = "Interface\\Icons\\INV_Misc_Gear_02",
      where = "AMD Software: Adrenalin (right-click the desktop) > Gaming > Games > WoW.exe (Add a game if it is missing)",
      { "Radeon Anti-Lag", "On" },
      { "Radeon Chill", "Off" },
      { "Radeon Boost", "Off" },
      { "Wait for Vertical Refresh", "Off, unless application specifies" },
      { "Texture Filtering Quality", "Performance" },
      { "Record & Stream > Instant Replay", "Off, unless you use it" } },
    intel = { title = "Intel graphics", icon = "Interface\\Icons\\INV_Misc_Gear_02",
      where = "The chip shares the processor's power, so the game's own settings matter most",
      { "One-click setup (above)", "Lower multisampling, view distance and weather" },
      { "Power", "Plugged in, power mode Best performance" },
      { "Driver", "Intel Driver & Support Assistant keeps it new" } },
  }
  PC.WINDOWS = {
    { "Starting the game", "OctoLauncher's Play (vanillaFixes on) or the \"Play OctoWoW\" shortcut - never WoW.exe" },
    { "Game Mode", "On (Settings > Gaming)" },
    { "Record what happened", "Off (Settings > Gaming > Captures)" },
    { "Power mode", "Best performance (Settings > System > Power & battery)" },
    { "Refresh rate", "The highest (Settings > System > Display > Advanced display)" },
    { "While playing", "Close videos, overlays and recording tools you don't need" },
  }
  PC.HYBRID = { "Graphics chip", "High performance for WoW.exe and VanillaFixes.exe (Settings > System > Display > Graphics)" }

  -- ---------------------------------------------------------------- the cards on the Performance page
  local LVL = { [3] = { "|cffff5555", "Needs fixing" }, [2] = { "|cffffcc00", "Could be better" }, [1] = { "|cff66bbff", "Tips" } }
  local DIM, WHITE = "|cff999999", "|cffffffff"
  -- "label   value" lines, the label dim
  local function Rows(list)
    local t = {}
    for _, r in ipairs(list) do table.insert(t, DIM .. r[1] .. ":|r  " .. r[2]) end
    return table.concat(t, "\n")
  end
  function PC.Build(p, W, O)
    local function Again() if O and O.Rebuild then O:Rebuild("stperf") end end
    local s = PC.Report()
    local g = PC.MainGPU()

    -- 1. what the PC is
    W.Card(p, "Your PC", { icon = "Interface\\Icons\\INV_Misc_Spyglass_03",
      tip = "Read by the Octo Installer each time it opens (the game itself can't see your graphics card or Windows)." })
    if s then
      local r = {}
      table.insert(r, { "System", (s.osname or s.os or "?") .. (s.kernel and (" (" .. s.kernel .. ")") or "") })
      if g then
        table.insert(r, { "Graphics", WHITE .. (g.name or "?") .. "|r" .. (Num(g.vram) > 0 and ("  " .. string.format("%.0f", Num(g.vram) / 1024) .. " GB") or "") })
        table.insert(r, { "Driver", PC.DriverText(g) .. (g.date and g.date ~= "" and ("  (" .. g.date .. ")") or "") })
      end
      if PC.Hybrid() then
        for _, o in ipairs(s.gpu) do if o ~= g then table.insert(r, { "Second chip", (o.name or "?") .. "  (slower, built into the processor)" }) end end
      end
      if s.cpu then table.insert(r, { "Processor", s.cpu .. (s.ram and ("  " .. s.ram .. " GB memory") or "") }) end
      if Num(s.maxhz) > 0 then table.insert(r, { "Screen", "up to " .. s.maxhz .. " Hz" .. (Num(s.hz) > 0 and Num(s.hz) ~= Num(s.maxhz) and (", Windows has it at " .. s.hz .. " Hz") or "") }) end
      local more = {}
      if s.dxvk ~= nil then table.insert(more, s.dxvk and "DXVK on" or "no DXVK") end
      if s.laptop then table.insert(more, s.onbattery and "laptop on battery" or "laptop, plugged in") end
      if s.disk then table.insert(more, "game on " .. s.disk) end
      if table.getn(more) > 0 then table.insert(r, { "Also", table.concat(more, ", ") }) end
      W.Note(p, Rows(r), 0, true)
      local age = PC.Age()
      W.Note(p, "Checked by " .. (s.by or "the Octo Installer") .. (age and (age == 0 and " today" or (" " .. age .. " days ago")) or "") .. ". Open the Installer again to update it.")
    else
      W.Note(p, "|cffffcc00Not known yet.|r The game can't see your graphics card or Windows. Open the Octo Installer once "
        .. "(github.com/bdot89/OctoInstaller - Linux and Mac: install-linux.sh): it reads them for this page and changes nothing. Then /reload.", 0, true)
    end

    -- 2. what slows the game
    local list = PC.Check()
    W.Card(p, "What slows your game", { icon = "Interface\\Icons\\Spell_Holy_BorrowedTime",
      tip = "Checked each time this page opens: the game's settings, the DLLs, memory, and your PC (when the Installer has read it)." })
    if table.getn(list) == 0 then
      W.Note(p, "|cff55ff55All good - nothing found that slows the game down.|r", 0, true)
    end
    local shown = {}
    for _, f in ipairs(list) do
      local l = LVL[f.lvl]
      if not shown[f.lvl] then shown[f.lvl] = true W.Note(p, l[1] .. l[2] .. "|r", 0, true) end
      W.Note(p, WHITE .. f.text .. "|r", 10, true)
      if f.how then W.Note(p, f.how, 10) end
      if f.fix then
        local fn = f.fix
        W.Buttons(p, { { f.fixlabel or "Fix it", function() fn() Again() end, 170 } })
      end
    end
    W.Buttons(p, { { "Check again", Again, 120, "Looks at everything again." } })
    W.Check(p, "Tell me at login when something slows the game", "One message after you log in when something here is red or yellow - "
      .. "again only when something new turns up.", function() return G().pcalert == "1" end, function(v) G().pcalert = v and "1" or "0" end)

    -- 3. one click, with before / after
    W.Card(p, "One-click setup", { icon = "Interface\\Icons\\INV_Gizmo_01",
      tip = "Sets the game's side for your PC: graphics for your card, the fixes above, your screen's fastest rate, no blob shadows. Windows and your graphics card's app stay yours (the cards below)." })
    local plan = PC.Planned()
    if table.getn(plan) == 0 then
      W.Note(p, "|cff55ff55The game's settings already suit your PC.|r", 0, true)
    else
      local r = {}
      for _, c in ipairs(plan) do
        local name, now = PC.Pretty(c[1], CVar(c[1]))
        local _, want = PC.Pretty(c[1], c[2])
        table.insert(r, { name, now .. "  " .. DIM .. "->|r  " .. WHITE .. want .. "|r" })
      end
      W.Note(p, WHITE .. "It would change (now -> after):|r", 0, true)
      W.Note(p, Rows(r), 10, true)
      W.Buttons(p, { { "Set up everything for my PC", function() PC.SetupAll(Again) end, 230,
        "Changes the settings listed and restarts the graphics (a second of black). Keep it within 15 s or it all goes back by itself; "
        .. "\"Go back to before\" puts them back any time later.", role = "go" } })
    end
    local u = PC.Undo()
    if u then
      local r = {}
      for _, row in ipairs(u.rows) do
        local name, before = PC.Pretty(row[1], row[2])
        local _, now = PC.Pretty(row[1], CVar(row[1]))
        table.insert(r, { name, before .. "  " .. DIM .. "->|r  " .. WHITE .. now .. "|r" })
      end
      W.Note(p, WHITE .. "Changed by the setup" .. (u.when ~= "" and (" on " .. u.when) or "") .. " (before -> now):|r", 0, true)
      W.Note(p, Rows(r), 10, true)
      W.Buttons(p, { { "Go back to before", function() PC.GoBack(Again) end, 170,
        "Every setting above back to what it was before the setup (graphics restart, 15 s to keep it).", role = "danger" } })
    end

    -- 4. the graphics card's own app
    local gl = g and PC.GUIDE[g.maker]
    if gl then
      W.Card(p, gl.title, { icon = gl.icon, tip = "Settings in your graphics card's own app - UpsiUI can't change these, so set them once by hand." })
      W.Note(p, gl.where, 0, true)
      local r = {}
      for i = 1, table.getn(gl) do table.insert(r, gl[i]) end
      W.Note(p, Rows(r), 10, true)
    end

    -- 5. Windows / Linux (nothing to set on a Mac)
    if PC.OnMac() then
      W.Card(p, "Mac", { icon = "Interface\\Icons\\INV_Misc_Gear_01" })
      W.Note(p, "Run the Octo Installer's |cffffd100install-linux.sh|r again now and then: it keeps your DLLs up to date on a Mac too.", 0, true)
    elseif PC.OnLinux() then
      W.Card(p, "Linux", { icon = "Interface\\Icons\\INV_Misc_Gear_01" })
      -- (5 Dec 2026, Iso) these rows are what to have, not what pfUI found: the game can't see Wine's settings,
      -- and the old "On (Lutris and Proton do it)" read as if pfUI had checked them
      local s = PC.Report() or {}
      local gm = "Start the game with gamemoderun (if you have the gamemode package)"
      if s.gamemodeinstalled == true then gm = "Installed - start the game with gamemoderun"
      elseif s.gamemodeinstalled == false then gm = "Not installed - add the gamemode package, then start with gamemoderun" end
      W.Note(p, WHITE .. "What to have on - set outside the game; UpsiUI can't see these from inside it:|r", 0, true)
      W.Note(p, Rows({ { "DXVK", "Use it, not WineD3D" },
        { "Esync / Fsync", "Lutris and Proton turn them on. Plain Wine: start with WINEESYNC=1 WINEFSYNC=1" },
        { "GameMode", gm }, { "In the game", "The Playing on Linux card below" } }), 10, true)
    else
      W.Card(p, "Windows", { icon = "Interface\\Icons\\INV_Misc_Gear_01",
        tip = "The Octo Installer's Set up Windows button does Game Mode, recording, graphics chip and power for you - it asks first and can put them back." })
      W.Note(p, "The Octo Installer's " .. "|cff33ccffSet up Windows|r button does most of these for you (it asks first and can put them back).", 0, true)
      local r = {}
      for _, w in ipairs(PC.WINDOWS) do table.insert(r, w) end
      if PC.Hybrid() then table.insert(r, 2, PC.HYBRID) end
      W.Note(p, Rows(r), 10, true)
    end
  end

  -- ---------------------------------------------------------------- the login alert
  local function Cache()
    _G.pfUI_cache = _G.pfUI_cache or {}
    return _G.pfUI_cache
  end
  function PC.Problems()
    local out = {}
    -- (the view distance has a window of its own)
    for _, f in ipairs(PC.Check()) do if f.lvl >= 2 and f.id ~= "farclip" then table.insert(out, f) end end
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
    b.text:SetText("|cff33b3ffUpsi|cffffffffUI|r: something slows your game down\n|cffffcc00" .. first.text .. "|r"
      .. (more > 0 and ("\n+ " .. more .. " more") or "") .. "\nSettings > Performance > What slows your game")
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
    Say(table.getn(list) .. " thing(s) slow your game down: " .. list[1].text .. " - /upsiperf pc (Settings > Performance).")
    PC.Toast(list)
    PC.toast.sig = sig
  end
  local ev = CreateFrame("Frame")
  ev:RegisterEvent("PLAYER_ENTERING_WORLD")
  ev:SetScript("OnEvent", function()
    this:UnregisterEvent("PLAYER_ENTERING_WORLD")
    this.at, this.far = GetTime() + 20, GetTime() + 3
    this:SetScript("OnUpdate", function()
      if this.far and GetTime() >= this.far then this.far = nil pcall(PC.WarnFar) end
      if GetTime() < this.at then return end
      if UnitAffectingCombat and UnitAffectingCombat("player") then this.at = GetTime() + 30 return end
      this:SetScript("OnUpdate", nil)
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
