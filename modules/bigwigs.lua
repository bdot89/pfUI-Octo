if UpsiUI_Skip then return end pfUI:RegisterModule("bigwigs", "vanilla:tbc", function ()
  -- pfUI Octo :: BigWigs support (5 Dec 2026, user: "Lets get full support and intergration for it in our menu").
  -- BigWigs (the Turtle fork, octowow.st/git/Hapto/Bigwigs) stays its own add-on, updated by its authors; nothing of it
  -- is copied. This file gives its timer bars pfUI Octo's look (optional, C.bigwigs.skin) and puts pfUI's bar texture
  -- in BigWigs' texture list. The options page (modules\bigwigs-options.lua) draws BigWigs' OWN settings tree
  -- (BigWigs.cmdtable, the one /bw uses), so new BigWigs settings show up in our menu without a pfUI update.
  local BW = {}
  pfUI.bigwigs = BW
  local function S() return C.bigwigs end

  -- the newest BigWigs (Hapto's, its .toc "## Version") pfUI knows of: raise it with a pfUI release when BigWigs moves on
  BW.NEWEST = "2.0.7"
  -- "2.0.5" older than "2.0.7"?
  function BW.Older(a, b)
    local pa, pb = {}, {}
    for n in string.gfind(tostring(a), "%d+") do table.insert(pa, tonumber(n)) end
    for n in string.gfind(tostring(b), "%d+") do table.insert(pb, tonumber(n)) end
    for i = 1, math.max(table.getn(pa), table.getn(pb)) do
      local x, y = pa[i] or 0, pb[i] or 0
      if x ~= y then return x < y end
    end
    return false
  end

  function BW.Here() return _G.BigWigs and _G.BigWigs.cmdtable and _G.AceLibrary and true or false end

  local skinned = {}
  local function Skin(f)
    if not f or skinned[f] then return end
    skinned[f] = true
    local tex = pfUI.media and pfUI.media["img:bar"]
    if f.statusbar then
      if tex then f.statusbar:SetStatusBarTexture(tex) end
      if CreateBackdrop then pcall(CreateBackdrop, f.statusbar, nil, true) end
    end
    if f.statusbarbg and tex then f.statusbarbg:SetStatusBarTexture(tex) end
    if f.icon then
      local nt = f.icon.GetNormalTexture and f.icon:GetNormalTexture()
      if nt then nt:SetTexCoord(.08, .92, .08, .92) end
      if CreateBackdrop then pcall(CreateBackdrop, f.icon, nil, true) end
    end
    local font = pfUI.font_default
    if font then
      if f.text then local _, size = f.text:GetFont() f.text:SetFont(font, size or 11, "OUTLINE") f.text:SetShadowOffset(0, 0) end
      if f.timertext then local _, size = f.timertext:GetFont() f.timertext:SetFont(font, size or 11, "OUTLINE") f.timertext:SetShadowOffset(0, 0) end
    end
  end

  -- every bar CandyBar holds that is not dressed yet (a handful at most)
  function BW.SkinBars()
    if S().skin ~= "1" then return end
    local ok, cb = pcall(AceLibrary, "CandyBar-2.2")
    if not ok or not cb or not cb.var or not cb.var.handlers then return end
    for _, h in pairs(cb.var.handlers) do
      if type(h) == "table" and h.frame then Skin(h.frame) end
    end
  end

  local hooked
  function BW.Hook()
    if hooked or not BW.Here() then return end
    hooked = true
    -- pfUI's bar texture in BigWigs' list (Bars > Texture)
    local ok, surface = pcall(AceLibrary, "Surface-1.0")
    if ok and surface and surface.Register and pfUI.media and pfUI.media["img:bar"] then
      pcall(surface.Register, surface, "UpsiUI", pfUI.media["img:bar"])
      pcall(surface.Register, surface, "pfUI " .. "Octo", pfUI.media["img:bar"]) -- the name saved in BigWigs before the rename
    end
    -- (a bar's texture is set again on every start: dress it right after)
    local bars = _G.BigWigsBars
    if bars then
      for _, fn in ipairs({ "BigWigs_StartBar", "BigWigs_StartCounterBar" }) do
        local name = fn
        local orig = bars[name]
        if type(orig) == "function" then
          bars[name] = function(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16, a17, a18, a19, a20)
            local r = orig(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16, a17, a18, a19, a20)
            if S().skin == "1" then
              -- (a reused frame got BigWigs' texture back: dress it again)
              skinned = {}
              BW.SkinBars()
            end
            return r
          end
        end
      end
    end
  end

  -- ---------------------------------------------------------------- profiles
  -- (5 Dec 2026, user: "add more profiles and hover over explains what they do") one click sets BigWigs up for a role.
  -- They change BigWigs' own settings (the same ones its pages show) and never move your bars or messages, except
  -- Default, which puts everything back the way BigWigs ships.
  local function P(global) local m = _G[global] return m and m.db and m.db.profile end
  local function Mods(on, off)
    local bw = _G.BigWigs
    for _, n in ipairs(off or {}) do
      if bw:HasModule(n) and bw:IsModuleActive(n) then pcall(bw.ToggleModuleActive, bw, n, false) end
    end
    for _, n in ipairs(on or {}) do
      if bw:HasModule(n) and not bw:IsModuleActive(n) then pcall(bw.ToggleModuleActive, bw, n, true) end
    end
  end
  local function Set(global, t)
    local p = P(global)
    if not p then return end
    for k, v in pairs(t) do p[k] = v end
  end
  local NOISE = { "MageTools", "Tranq", "Zombie Food", "Target Monitor", "Threat", "Resist Check", "RaidOfficer", "Combat Announcement" }
  local CORE = { "Bars", "Messages", "Colors", "Sounds", "BossBlock", "Common Auras", "WarningSign", "Range", "Proximity" }
  local function Rescale()
    local m = _G.BigWigsMessages
    local p = P("BigWigsMessages")
    if m and m.msgframe and p and p.scale then m.msgframe:SetScale(p.scale) end
  end

  BW.PROFILES = {
    { key = "default", label = "Default",
      tip = "BigWigs as it ships: its own bar size, flashes, messages and warning sign, every plugin on, and the bars and messages back in their starting spots.",
      apply = function()
        for _, g in ipairs({ "BigWigsBars", "BigWigsMessages", "BigWigsWarningSign", "BigWigsBossBlock" }) do
          local m = _G[g]
          if m and m.db and m.db.profile and m.defaultDB then
            for k in pairs(m.db.profile) do m.db.profile[k] = nil end
            for k, v in pairs(m.defaultDB) do m.db.profile[k] = v end
          end
        end
        Mods(CORE, nil)
        local bw = _G.BigWigs
        if _G.BigWigsBars and _G.BigWigsBars.ResetAnchor then pcall(_G.BigWigsBars.ResetAnchor, _G.BigWigsBars) end
        if _G.BigWigsMessages and _G.BigWigsMessages.ResetAnchor then pcall(_G.BigWigsMessages.ResetAnchor, _G.BigWigsMessages) end
        Rescale()
        if bw then bw:Print("UpsiUI: Default profile.") end
      end },
    { key = "healer", label = "Healer",
      tip = "BigWigs' own healer set-up: slim bars, no screen flashes or jumping bars, tank and healing cooldowns kept, raid chat spam and the request buttons hidden, damage-dealer tools (threat, tranq, mage tools) off. It moves the bars to BigWigs' healer spot.",
      apply = function() local bw = _G.BigWigs if bw and bw.OptimizeHealerProfile then bw:OptimizeHealerProfile() end end },
    { key = "tank", label = "Tank",
      tip = "Big, easy-to-catch timers: urgent bars grow, jump to their own spot and flash; a big, solid warning sign; threat and target monitor on so you see who is pulling; tank cooldowns (Shield Wall, Last Stand, Challenging Shout) announced.",
      apply = function()
        Set("BigWigsBars", { scale = 1.0, emphasize = true, emphasizeMove = true, emphasizeFlash = true, emphasizeScale = 1.3 })
        Set("BigWigsWarningSign", { scale = 1.0, alpha = 1.0 })
        Set("BigWigsMessages", { scale = 1.1, usecolors = true })
        Set("BigWigsCommonAuras", { shieldwall = true, laststand = true, challengingshout = true, challengingroar = true, lifegivinggem = true })
        Mods({ "Threat", "Target Monitor" }, { "MageTools", "Tranq", "Zombie Food" })
        Mods(CORE, nil)
        Rescale()
      end },
    { key = "dps", label = "Damage dealer",
      tip = "Compact bars with the urgent ones growing but not flashing, threat on so you can stop before you pull, range and proximity checks on for spread-out fights, the warning sign a little smaller.",
      apply = function()
        Set("BigWigsBars", { scale = .9, emphasize = true, emphasizeMove = true, emphasizeFlash = false, emphasizeScale = 1.15 })
        Set("BigWigsWarningSign", { scale = .8, alpha = .85 })
        Set("BigWigsMessages", { scale = 1.0, usecolors = true })
        Mods({ "Threat", "Range", "Proximity" }, { "RaidOfficer", "Combat Announcement" })
        Mods(CORE, nil)
        Rescale()
      end },
    { key = "leader", label = "Raid leader",
      tip = "Everything on: big bars and messages, flashes, raid officer tools, combat announcements, resist checks, target monitor and threat, so you see what the whole raid needs to hear.",
      apply = function()
        Set("BigWigsBars", { scale = 1.0, emphasize = true, emphasizeMove = true, emphasizeFlash = true, emphasizeScale = 1.2 })
        Set("BigWigsWarningSign", { scale = 1.0, alpha = 1.0 })
        Set("BigWigsMessages", { scale = 1.1, usecolors = true })
        Mods(NOISE, { "Zombie Food" })
        Mods(CORE, nil)
        Rescale()
      end },
    { key = "quiet", label = "Quiet",
      tip = "The least on your screen: small bars that never flash or jump, smaller messages, a faint warning sign, raid chat spam hidden and the extra plugins off. Boss timers and warnings still show.",
      apply = function()
        Set("BigWigsBars", { scale = .8, emphasize = true, emphasizeMove = false, emphasizeFlash = false, emphasizeScale = 1.05 })
        Set("BigWigsWarningSign", { scale = .6, alpha = .6 })
        Set("BigWigsMessages", { scale = .8, usecolors = true })
        Set("BigWigsBossBlock", { hideraidchat = true, hideraidwarnchat = true, hideraidwarn = true, hideraidsay = true, hidetells = true })
        Mods(nil, NOISE)
        Rescale()
      end },
  }
  function BW.Apply(key)
    if not BW.Here() then return end
    local bw = _G.BigWigs
    if bw.IsActive and not bw:IsActive() and bw.ToggleActive then bw:ToggleActive(true) end
    for _, pr in ipairs(BW.PROFILES) do
      if pr.key == key then
        local fine, err = pcall(pr.apply)
        if not fine then DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r: BigWigs profile failed: " .. tostring(err)) return end
        S().profile = key
        if key ~= "healer" and key ~= "default" then
          DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r: BigWigs set up for |cffffd100" .. pr.label .. "|r. Test bars shows the result.")
        end
      end
    end
  end

  -- BigWigs' module named like its plugin (Bars, Messages ...)
  function BW.Event(evt)
    if BW.Here() and _G.BigWigs.TriggerEvent then pcall(_G.BigWigs.TriggerEvent, _G.BigWigs, evt) end
  end

  -- ---------------------------------------------------------------- raid tools: real switches + a Test each
  -- (5 Dec 2026, user: "make sure all of these work ... i cant see the world marks option when i tick it ... bring up
  -- the UI they need in test") Outside a raid BigWigs puts itself on standby and marks EVERY plugin off, and in a raid
  -- it turns them all on again, so "is the module active" said nothing and its switch did nothing that lasts. Each
  -- tool's switch is now its own BigWigs setting (Areas draw, Raid icons place, Proximity disabled, Respawn bars,
  -- Boss records enable, World markers place). Pull timer's "enable" is read nowhere in BigWigs, and Resist check and
  -- Range have no switch of their own: those three get only the Test. A Test wakes BigWigs (as its own Test does) and
  -- shows that tool's window, bar or circle.
  local function DB(g) local m = _G[g] return m and m.db and m.db.profile end
  local function Say(text)
    if DEFAULT_CHAT_FRAME then DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r BigWigs: " .. text) end
  end
  BW.Say = Say

  -- after sec seconds, fn (one shared timer frame)
  local waits = {}
  local waiter = CreateFrame("Frame")
  waiter:Hide()
  waiter:SetScript("OnUpdate", function()
    local now = GetTime()
    local left = 0
    for key, w in pairs(waits) do
      if now >= w.at then waits[key] = nil pcall(w.fn) else left = left + 1 end
    end
    if left == 0 then this:Hide() end
  end)
  function BW.After(key, sec, fn)
    waits[key] = { at = GetTime() + sec, fn = fn }
    waiter:Show()
  end
  function BW.Cancel(key) waits[key] = nil end

  -- BigWigs on (not standby) and module m on
  function BW.Wake(m)
    local bw = _G.BigWigs
    if not bw then return false end
    if bw.IsActive and bw.ToggleActive then
      local ok, on = pcall(bw.IsActive, bw)
      if ok and not on then pcall(bw.ToggleActive, bw, true) end
    end
    if m and bw.IsModuleActive and bw.ToggleModuleActive then
      local ok, on = pcall(bw.IsModuleActive, bw, m)
      if ok and not on then pcall(bw.ToggleModuleActive, bw, m, true) end
    end
    return true
  end

  local function Grouped()
    -- (the real roster: the demo answers these with its pretend raid inside pfUI's environment)
    local raid, party = _G.GetNumRaidMembers, _G.GetNumPartyMembers
    return (raid and raid() or 0) > 0 or (party and party() or 0) > 0
  end
  local function DrawDll()
    return type(_G.DP_SpawnModel) == "function" and type(_G.DP_ShapeModelPath) == "function"
  end
  local function MarkerDll()
    return type(_G.WorldMarker) == "function" and type(_G.ClearWorldMarker) == "function"
  end
  local function MayMark()
    if type(_G.CanSetWorldMarker) == "function" then
      local ok, r = pcall(_G.CanSetWorldMarker)
      return ok and r and r ~= 0
    end
    return (_G.IsRaidLeader and _G.IsRaidLeader()) or (_G.IsRaidOfficer and _G.IsRaidOfficer()) or (_G.IsPartyLeader and _G.IsPartyLeader())
  end
  BW.Grouped, BW.DrawDll, BW.MarkerDll, BW.MayMark = Grouped, DrawDll, MarkerDll, MayMark

  -- the orange test circle around you (Raid visuals), whatever its switch says
  function BW.Circle(key, sec, r, g, b)
    local m = _G.BigWigsAreas
    if not (m and DrawDll()) then return false end
    BW.Wake(m)
    local p = DB("BigWigsAreas")
    local was = p and p.draw
    if p then p.draw = true end
    local ok, id = pcall(m.Draw, m, m, key, "player", { shape = "circle", radius = 10, r = r or 1, g = g or .5, b = b or 0 }, sec)
    if p then p.draw = was end
    return ok and id and true or false
  end

  -- the raid icon on you for sec seconds
  local iconOnMe
  function BW.MarkMe(sec)
    local p = DB("BigWigsRaidIcon")
    local m = _G.BigWigsRaidIcon
    local n = m and m.icontonumber and p and m.icontonumber[p.icon] or 8
    if not SetRaidTarget then return false end
    local ok = pcall(SetRaidTarget, "player", n)
    if not ok then return false end
    iconOnMe = true
    BW.After("markme", sec, function() if iconOnMe then iconOnMe = nil pcall(SetRaidTarget, "player", 0) end end)
    return _G.GetRaidTargetIndex and _G.GetRaidTargetIndex("player") == n
  end
  function BW.UnmarkMe()
    BW.Cancel("markme")
    if iconOnMe then iconOnMe = nil pcall(SetRaidTarget, "player", 0) end
  end

  -- the respawn bar, as BigWigs draws it after a pack dies
  function BW.RespawnBar(name, sec)
    local m = _G.BigWigsRespawnTimers
    if not m then return end
    BW.Wake(m)
    pcall(m.TriggerEvent, m, "BigWigs_StartBar", m, "Respawn: " .. name .. " 1", sec, "Interface\\Icons\\INV_Misc_Head_Dragon_01")
  end

  local RANGE_CVARS = { "CombatLogRangeParty", "CombatLogRangePartyPet", "CombatLogRangeFriendlyPlayers",
    "CombatLogRangeFriendlyPlayersPets", "CombatLogRangeHostilePlayers", "CombatLogRangeHostilePlayersPets",
    "CombatLogRangeCreature", "CombatDeathLogRange" }
  function BW.RangeLow()
    local low
    for _, cv in ipairs(RANGE_CVARS) do
      local v = tonumber(GetCVar and GetCVar(cv) or 200) or 200
      if v < 200 and (not low or v < low) then low = v end
    end
    return low
  end

  BW.TOOLS = {
    { g = "BigWigsAreas", icon = "Spell_Fire_SelfDestruct", title = "Raid visuals",
      text = "Danger areas drawn on the ground: fire, cones, bomb circles.",
      get = function() local p = DB("BigWigsAreas") return p and p.draw end,
      set = function(v)
        local p = DB("BigWigsAreas")
        if p then p.draw = v end
        -- (10 Dec 2026, Rcee: crashes at Firemaw with these on) off takes away what is drawn now too, as BigWigs' own switch does
        local m = _G.BigWigsAreas
        if not v and m and m.RemoveAll then pcall(m.RemoveAll, m) end
      end,
      need = function() if not DrawDll() then return "Needs the DucielPerf DLL" end end,
      test = function()
        if not DrawDll() then Say("Raid visuals need the |cffffd100DucielPerf|r DLL (see the top of this page). Nothing can be drawn without it.") return end
        if BW.Circle("pfuitest", 6) then
          Say("a 10-yard orange circle on the ground around you for 6 s - that is how a danger area looks.")
        else
          Say("DucielPerf is there but could not draw the test circle (look around you: it may need a moment).")
        end
        local p = DB("BigWigsAreas")
        if p and not p.draw then Say("the switch is |cffff5555off|r: boss fights will draw nothing until you turn it on.") end
      end },
    { g = "BigWigsResistCheck", icon = "Spell_Frost_WizardMark", title = "Resist check",
      text = "Everyone's resistance in one list. Test asks for fire.",
      test = function()
        local m = _G.BigWigsResistCheck
        BW.Wake(m)
        m.queryRunning = nil
        local ok, err = pcall(m.QueryResistance, m, 2)
        if not ok then Say("Resist check failed: " .. tostring(err)) return end
        Say("the Resist check window is open (right-click it for another school or to close it). "
          .. (Grouped() and "Everyone with BigWigs answers within 5 s." or "Alone it lists only you; in a raid everyone with BigWigs answers within 5 s."))
      end },
    { g = "BigWigsPulltimer", icon = "INV_Misc_PocketWatch_01", title = "Pull timer",
      text = "A countdown bar before the pull. /pull 10 (leader).",
      test = function()
        local m = _G.BigWigsPulltimer
        BW.Wake(m)
        local ok, err = pcall(m.BigWigs_Pulltimer, m, 10, (_G.UnitName("player")))
        if not ok then Say("Pull timer failed: " .. tostring(err)) return end
        Say("a 10 s pull bar and countdown, for you only. For the whole raid the leader or an assist types |cffffd100/pull 10|r.")
      end },
    { g = "BigWigsRaidIcon", icon = "INV_Misc_Gem_Variety_02", title = "Raid icons",
      text = "Marks the player a boss picks (bombs, curses) by itself.",
      get = function() local p = DB("BigWigsRaidIcon") return p and p.place end,
      set = function(v) local p = DB("BigWigsRaidIcon") if p then p.place = v end end,
      test = function()
        local p = DB("BigWigsRaidIcon")
        if BW.MarkMe(6) then
          Say("your icon (" .. tostring(p and p.icon or "skull") .. ") is on you for 6 s: look at your player frame and over your head.")
        else
          Say("the game did not let you mark (in a group only the leader or an assist may). BigWigs marks only when you may, too.")
        end
        if p and not p.place then Say("the switch is |cffff5555off|r: bosses will not mark anyone for you.") end
      end },
    { g = "BigWigsProximity", icon = "Ability_Hunter_SniperShot", title = "Proximity",
      text = "Who stands too close to you when the fight wants you spread.",
      get = function() local p = DB("BigWigsProximity") return p and not p.disabled end,
      set = function(v)
        local p = DB("BigWigsProximity")
        if not p then return end
        p.disabled = (not v) and true or nil
        local m = _G.BigWigsProximity
        if not v and m and m.CloseProximity then pcall(m.CloseProximity, m) end
      end,
      test = function()
        local m = _G.BigWigsProximity
        local p = DB("BigWigsProximity")
        BW.Wake(m)
        local was = p and p.disabled
        if p then p.disabled = nil end
        local ok, err = pcall(m.OpenProximity, m)
        if p then p.disabled = was end
        if not ok then Say("Proximity failed: " .. tostring(err)) return end
        BW.After("proximity", 12, function() pcall(m.CloseProximity, m) end)
        Say("the Proximity window is open for 12 s (drag it to move it). It lists the group members standing close to you.")
        if was then Say("the switch is |cffff5555off|r: boss fights will not open it.") end
      end },
    { g = "BigWigsRange", icon = "Ability_Rogue_Sprint", title = "Combat log range",
      text = "How far away BigWigs hears fights. Best at 200 yards.",
      need = function() local low = BW.RangeLow() if low then return "Now " .. low .. " yd: Test sets 200" end end,
      test = function()
        local low = BW.RangeLow()
        if low then
          for _, cv in ipairs(RANGE_CVARS) do pcall(SetCVar, cv, 200) end
          Say("combat log range was " .. low .. " yards; now 200 everywhere, so BigWigs hears every fight in the room.")
        else
          Say("combat log range is 200 yards everywhere already: BigWigs hears every fight in the room.")
        end
      end },
    { g = "BigWigsRespawnTimers", icon = "Spell_Holy_Resurrection", title = "Respawn timers",
      text = "Bars (and warnings) until a trash pack comes back.",
      get = function() local p = DB("BigWigsRespawnTimers") return p and p.bars end,
      set = function(v) local p = DB("BigWigsRespawnTimers") if p then p.bars = v p.messages = v end end,
      test = function()
        BW.RespawnBar("Test pack", 15)
        Say("a 15 s respawn bar, as after a pack in Molten Core dies.")
        local p = DB("BigWigsRespawnTimers")
        if p and not p.bars then Say("the switch is |cffff5555off|r (BigWigs ships it off): raids will show no respawn bars.") end
      end },
    { g = "BigWigsBossRecords", icon = "INV_Misc_Book_11", title = "Boss records",
      text = "Your fastest kills and how long each fight took.",
      get = function() local p = DB("BigWigsBossRecords") return p and p.enable end,
      set = function(v) local p = DB("BigWigsBossRecords") if p then p.enable = v end end,
      test = function()
        local m = _G.BigWigsBossRecords
        local p = DB("BigWigsBossRecords") or {}
        local list = {}
        for k, v in pairs(p) do
          if type(v) == "table" and tonumber(v[1]) and tonumber(v[2]) then table.insert(list, { k, v }) end
        end
        table.sort(list, function(a, b) return a[1] < b[1] end)
        if table.getn(list) == 0 then
          Say("no boss kills recorded yet. Each kill prints its time in chat, with your best and how many kills.")
          return
        end
        Say("your boss records (" .. table.getn(list) .. "):")
        for _, e in ipairs(list) do
          local v = e[2]
          local best = m and m.FormatTime and m:FormatTime(v[2]) or (math.floor(v[2]) .. "s")
          local last = v[3] and m and m.FormatTime and m:FormatTime(v[3]) or "?"
          DEFAULT_CHAT_FRAME:AddMessage("   |cffffd100" .. e[1] .. "|r  best " .. best .. ", last " .. last .. ", " .. v[1] .. " kill" .. (v[1] == 1 and "" or "s"))
        end
      end },
    { g = "BigWigsWorldMarkers", icon = "Ability_Hunter_MarkedForDeath", title = "World markers",
      text = "Bosses put coloured markers on the ground (leader or assist).",
      get = function() local p = DB("BigWigsWorldMarkers") return p and p.place end,
      set = function(v) local p = DB("BigWigsWorldMarkers") if p then p.place = v end end,
      need = function()
        if not MarkerDll() then return "Needs DucielPerf (world markers on)" end
        if not Grouped() then return "Works in a group, as leader or assist" end
      end,
      test = function()
        if not MarkerDll() then
          Say("World markers come from the |cffffd100DucielPerf|r DLL (its world markers part). Install it (top of this page) and turn its world markers on.")
          return
        end
        if not Grouped() then
          Say("world markers only work in a group, for the leader or an assist (the DLL checks). Invite someone and press Test again: a blue square under you for 5 s. "
            .. "Bosses place them only when the switch is on and you lead (or assist, with 'Who places markers' = assist).")
          return
        end
        if not MayMark() then Say("you are not the leader or an assist: only they may place world markers.") return end
        local m = _G.BigWigsWorldMarkers
        BW.Wake(m)
        local ok, err = pcall(m.Test, m)
        if not ok then Say("World markers failed: " .. tostring(err)) return end
        Say("a blue square under you for 5 s, shown to the whole group.")
      end },
    -- (5 Dec 2026, user: "shouldn't it have one like we have in weird utils") the same bar, here too
    { g = "BigWigsWorldMarkers", icon = "Ability_Hunter_MarkedForDeath", title = "World marker bar",
      text = "A movable bar of the five markers: click = on you, right-click then the ground, Shift = remove.",
      get = function() return C.weirdutils and C.weirdutils.bar == "1" end,
      set = function(v)
        C.weirdutils = C.weirdutils or {}
        C.weirdutils.bar = v and "1" or "0"
        if pfUI.markbar then pfUI.markbar.Apply() end
      end,
      need = function() if not MarkerDll() then return "Needs DucielPerf (world markers on)" end end,
      test = function()
        if not MarkerDll() then Say("the bar needs world markers from the |cffffd100DucielPerf|r DLL.") return end
        C.weirdutils = C.weirdutils or {}
        C.weirdutils.bar = "1"
        if pfUI.markbar then pfUI.markbar.Apply() end
        Say("the marker bar is on (drag it to move it; lock it in Quality of Life). Markers need you to lead or assist.")
      end },
  }

  -- ---------------------------------------------------------------- the demo runs the raid tools too
  -- (5 Dec 2026, user: "our demo should run everything also") modules\demo.lua calls BW.Demo at each phase of its raid
  -- and dungeon: pull bar before trash, BigWigs' own test fight (bars, messages, warning sign, proximity) on the boss
  -- with the orange danger circle and your raid icon, respawn bars after trash, a boss time after a kill, the resist
  -- window once. Nothing goes to other players. BW.DemoStop puts BigWigs back as it was (standby again if it was).
  local demo = {}
  local function Test() return _G.BigWigsTest end
  local function StopTestFight()
    local t = Test()
    if t and t.testRunning and t.BigWigs_StopTest then pcall(t.BigWigs_StopTest, t) end
  end
  function BW.Demo(ph, kind, bossName)
    if not BW.Here() then return end
    if kind ~= "raid" and kind ~= "dungeon" and kind ~= "showcase" then return end
    local bw = _G.BigWigs
    if not demo.on then
      demo.on = true
      local ok, act = pcall(bw.IsActive, bw)
      demo.wasActive = ok and act
      BW.Wake()
      -- (once per demo: the resist window, with you in it)
      local rc = _G.BigWigsResistCheck
      if rc and rc.QueryResistance then BW.Wake(rc) rc.queryRunning = nil pcall(rc.QueryResistance, rc, 2) end
    end
    if ph == "trash" then
      local pt = _G.BigWigsPulltimer
      if pt then BW.Wake(pt) pcall(pt.BigWigs_Pulltimer, pt, 3, "UpsiUI demo") end
    elseif ph == "boss" then
      local t = Test()
      if t and not t.testRunning then BW.Wake(t) pcall(t.BigWigs_StartTest, t) end
      BW.After("demoCircle", 4, function() if demo.on then BW.Circle("pfuidemo", 8) end end)
      BW.After("demoMark", 2, function() if demo.on then BW.MarkMe(10) end end)
      local wm = _G.BigWigsWorldMarkers
      if wm and wm.CanPlace and MarkerDll() and Grouped() and MayMark() then
        local ok, can = pcall(wm.CanPlace, wm)
        if ok and can then pcall(wm.PlaceTimed, wm, "pfuidemo", 8, 1, "player") end
      end
    elseif ph == "ended" then
      StopTestFight()
      if demo.lastPhase == "boss" then
        local p = DB("BigWigsBossRecords")
        if bossName and (not p or p.enable) then
          Say("|cffffd100" .. bossName .. "|r down in " .. math.random(1, 3) .. "min " .. math.random(0, 59) .. "s (demo - not saved to your records).")
        end
      elseif demo.lastPhase == "trash" and kind ~= "dungeon" then
        BW.RespawnBar("Demo pack", 30)
      end
    end
    if ph ~= "ended" then demo.lastPhase = ph end
  end
  function BW.DemoStop()
    if not demo.on then return end
    demo.on = nil
    demo.lastPhase = nil
    BW.Cancel("demoCircle")
    BW.Cancel("demoMark")
    StopTestFight()
    BW.UnmarkMe()
    local m = _G.BigWigsProximity
    if m and m.CloseProximity then pcall(m.CloseProximity, m) end
    local pt = _G.BigWigsPulltimer
    if pt and pt.BigWigs_StopPulltimer then pcall(pt.BigWigs_StopPulltimer, pt) end
    local a = _G.BigWigsAreas
    if a and a.RemoveDrawn then pcall(a.RemoveDrawn, a, a, "pfuidemo") end
    local ok, tab = pcall(AceLibrary, "Tablet-2.0")
    if ok and tab and tab.IsRegistered and tab:IsRegistered("BigWigs_ResistCheck") and not tab:IsAttached("BigWigs_ResistCheck") then
      pcall(tab.Attach, tab, "BigWigs_ResistCheck")
    end
    -- (BigWigs was on standby before the demo and you are still not in a raid: standby again)
    local bw = _G.BigWigs
    if not demo.wasActive and bw and bw.ToggleActive and (_G.GetNumRaidMembers and _G.GetNumRaidMembers() or 0) == 0 then
      pcall(bw.ToggleActive, bw, false)
    end
  end

  -- (23 Dec 2026, user: "none of the layouts changed my ... bigwigs") a layout can bring places and sizes for BigWigs'
  -- timers, big timers, messages and warning picture: C.bigwigs.place = { Bars = { its own settings }, ... }. Put in once
  -- per layout, so what you drag after that stays (Keep saves it with the layout); a layout without: yours come back.
  BW.PLACED = { Bars = { "posx", "posy", "emphasizePosX", "emphasizePosY", "width", "height", "scale", "emphasizeScale" },
    Messages = { "posx", "posy", "scale" }, WarningSign = { "posx", "posy", "scale" } }
  local function Read()
    local out = {}
    for name, keys in pairs(BW.PLACED) do
      local pr = P("BigWigs" .. name)
      if pr then
        out[name] = {}
        for _, k in ipairs(keys) do out[name][k] = pr[k] end
      end
    end
    return out
  end
  local function Move(f, x, y)
    if not f or not x or not y then return end
    local s = f:GetEffectiveScale()
    if not s or s <= 0 then return end
    f:ClearAllPoints()
    f:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x / s, y / s)
  end
  local function Put(t)
    for name, keys in pairs(BW.PLACED) do
      local m = _G["BigWigs" .. name]
      local pr = P("BigWigs" .. name)
      if pr and t[name] then
        for _, k in ipairs(keys) do pr[k] = t[name][k] end
        local fr = m.frames
        if fr then
          if name == "Bars" then
            if fr.anchor and not pr.posx and m.ResetAnchor then pcall(m.ResetAnchor, m, "normal") else Move(fr.anchor, pr.posx, pr.posy) end
            if fr.emphasizeAnchor and not pr.emphasizePosX and m.ResetAnchor then pcall(m.ResetAnchor, m, "emphasize")
            else Move(fr.emphasizeAnchor, pr.emphasizePosX, pr.emphasizePosY) end
          else
            local back = m.ResetPosition or m.ResetAnchor
            if fr.anchor and not pr.posx and back then pcall(back, m) else Move(fr.anchor, pr.posx, pr.posy) end
            local show = name == "Messages" and m.msgframe or fr.sign
            if show and pr.scale then show:SetScale(pr.scale) end
          end
        end
      end
    end
  end
  function BW.Place()
    local st = C.layouts
    if type(st) ~= "table" or not P("BigWigsBars") then return end
    local want = S().place
    if type(want) ~= "table" then
      if type(st.bwown) == "table" then Put(st.bwown) end
      st.bwown, st.bwat = nil, nil
      return
    end
    if st.bwat == st.current then return end
    if type(st.bwown) ~= "table" then st.bwown = Read() end
    Put(want)
    st.bwat = st.current
  end
  function BW.Keep()
    local st = C.layouts
    if type(st) ~= "table" or st.bwat ~= st.current or type(S().place) ~= "table" or not P("BigWigsBars") then return end
    S().place = Read()
  end

  local f = CreateFrame("Frame")
  f:RegisterEvent("PLAYER_ENTERING_WORLD")
  f:RegisterEvent("ADDON_LOADED")
  f:SetScript("OnEvent", function()
    if event == "ADDON_LOADED" and arg1 ~= "BigWigs" then return end
    BW.Hook()
    if event == "PLAYER_ENTERING_WORLD" then pcall(BW.Place) end
  end)
  BW.Hook()
end)
