if UpsiUI_Skip then return end pfUI:RegisterModule("addoncompat", function ()
  -- save addon decissions across logins
  pfUI_init.addons = pfUI_init.addons or {}

  -- used as a dummy for an always matching dependency
  local always = function()
    return true
  end

  -- The first entry of the conflict tables contain a function
  -- that is used as a dependency checker. For example, to make sure
  -- we don't deactivate snowfall when actionbars aren't in use.
  -- The second entry is a function that runs specific code. This
  -- can be used to enable a specific option when the addon gets disabled.

  local hardconflict = {
    ["ClassicSnowFall"] = {
      function() return pfUI.bars end, -- dependency
      function() pfUI_config.bars.keydown = "1" end, -- option
    },
  }

  local softconflict = {
    ["MinimapButtonFrame"] = { always, function() pfUI_config.abuttons.enable = "1" end },
    ["MBB"] = { always, function() pfUI_config.abuttons.enable = "1" end },
    ["SellValue"] = { always },
    ["EquipCompare"] = { always },
    ["EQCompare"] = { always },
    ["OmniCC"] = { always },
    ["ShaguBoP"] = { always },
    ["ShaguCombat"] = { always },
    ["ShaguCopy"] = { always },
    ["ShaguError"] = { always },
    ["ShaguMount"] = { always },
    ["ShaguPlates"] = { always },
    ["ShaguTooltips"] = { always },
    ["ShaguValue"] = { always },
    ["ShaguTweaks"] = { always },
    ["ColorGuildFrame-1.0"] = { always },
    ["ColorSocialFrame"] = { always },
    ["DebuffTimers"] = { always },
    ["EquipColor"] = { always },
    ["FocusFrame"] = { always },
    ["GrayAutoSell"] = { always },
    ["QuickBind"] = { always },
    ["SmallerRollFrames"] = { always },
    ["EzDismount"] = { always },
    ["AddOnOrganizer"] = { always },
    ["Prat"] = { always },
  }

  -- pfUI Octo (11 Nov 2026, user: "an alert if people have anything enabled outside our addon that is already
  -- inbuilt into our addon"). Key = the add-on's name made plain (Plain: lower case, letters and digits only,
  -- a download's "-master" / "-main" dropped), so "pfQuest-master" and "pfquest" are the same add-on.
  -- [3] = what of ours does the same, for the question. Only asked while that part of pfUI Octo is in use.
  local function has(path)
    return function()
      local t = pfUI
      for part in string.gfind(path, "[^%.]+") do
        if type(t) ~= "table" then return false end
        t = t[part]
      end
      return t ~= nil
    end
  end
  -- (20 Dec 2026) our bags window only counts while it is the one in use
  local function ourbags() return pfUI.bagsOcto and C.bagsocto and C.bagsocto.enable == "1" and true or false end
  -- (22 Dec 2026, Big Ouwl: "We need to add Bagshui support in PFUI") Bagshui stays if you want it: the question at login
  -- asks which bags to use, and only the other ones are switched off (BG.Pick). pfUI_init.bagshui = its bags are off for
  -- Bagshui's sake: once Bagshui is gone they are offered back. octo-blizzard.lua and tooltip.lua ask BG.On().
  local BG = {}
  pfUI.bagshui = BG
  function BG.On() return type(_G.Bagshui) == "table" and type(_G.Bagshui.prototypes) == "table" end
  -- both would show: pfUI's own bags run, and are not switched to Blizzard's
  function BG.Clash()
    return pfUI.bag and not (C.disabled and C.disabled.bags == "1") and not (C.blizz and C.blizz.bags == "1") and true or false
  end
  function BG.Pick(name, id, which)
    if which == "bagshui" then
      C.disabled.bags = "1"
      pfUI_init.bagshui = true
    else
      DisableAddOn(id)
    end
  end
  local octoconflict = {
    ["pfquest"] = { always, nil, "pfQuest (built in; UpsiUI's copy stays off while this one is on)" },
    ["shagudps"] = { has("meters"), nil, "Meters (damage, healing and more)" },
    ["twthreat"] = { has("meters"), nil, "Threat meter and threat label" },
    ["sct"] = { has("sct"), nil, "Combat Text" },
    ["sctd"] = { has("sct"), nil, "Combat Text (your damage on enemies)" },
    ["bagnon"] = { ourbags, nil, "Bags (one window for all bags)" },
    ["bagshui"] = { BG.Clash, nil, "Bags and bag categories", pick = BG.Pick },
    ["itemrack"] = { has("gear"), nil, "Gear sets" },
    ["outfitter"] = { has("gear"), nil, "Gear sets" },
    ["closetgnome"] = { has("gear"), nil, "Gear sets" },
    ["trinketmenu"] = { has("gear"), nil, "Gear: trinket bar and trinket queue" },
    ["weaponswingtimer"] = { has("swing"), nil, "Swing Timer" },
    ["spswingtimer"] = { has("swing"), nil, "Swing Timer" },
    ["cursive"] = { has("dots"), nil, "OctoDoTs (Cursive built in)" },
    ["cursiveraid"] = { has("dots"), nil, "OctoDoTs (Cursive Raid built in)" },
    ["brainwasherpro"] = { has("gear.specs"), nil, "Gear: talent specs at the Brainwashing Device" },
    ["bettercharacterstats"] = { always, nil, "Character stats in the character window" },
    ["evenbettercharacterstats"] = { always, nil, "Character stats in the character window" },
    ["pfuicustommedia"] = { always, nil, "Bar textures, fonts and gryphon pictures (pfUI-CustomMedia is built in)" },
    -- (23 Nov 2026, Wolfahrt still ran aux, Bagshui, TurtleMail and swing timers next to ours) the rest of the About
    -- page's "Built in" list. SuperCleveRoidMacros is not here: thirdparty-vanilla's pfUI.scrm.Login hands over itself.
    ["aux"] = { has("auction"), nil, "Auctions (search, deals, selling, ledger, shopping lists)" },
    ["auxaddon"] = { has("auction"), nil, "Auctions (search, deals, selling, ledger, shopping lists)" },
    ["auctionator"] = { has("auction"), nil, "Auctions (search, deals, selling, ledger, shopping lists)" },
    ["turtlemail"] = { has("mail"), nil, "Mail (collect all, send many items at once)" },
    ["mail"] = { has("mail"), nil, "Mail (collect all, send many items at once)" },
    ["octomail"] = { has("mail"), nil, "Mail (collect all, send many items at once)" },
    ["postal"] = { has("mail"), nil, "Mail (collect all, send many items at once)" },
    ["ctmailmod"] = { has("mail"), nil, "Mail (collect all, send many items at once)" },
    ["lazypig"] = { has("octolazy"), nil, "OctoLazy (LazyPig built in)" },
    ["dpsmate"] = { has("meters"), nil, "Meters (damage, healing and more)" },
    ["details"] = { has("meters"), nil, "Meters (damage, healing and more)" },
    ["klhthreatmeter"] = { has("meters"), nil, "Threat meter and threat label" },
    ["mikscrollingbattletext"] = { has("sct"), nil, "Combat Text" },
    ["onebag"] = { ourbags, nil, "Bags (one window for all bags)" },
    ["onebag3"] = { ourbags, nil, "Bags (one window for all bags)" },
    ["swingtimer"] = { has("swing"), nil, "Swing Timer" },
    ["consumesmanager"] = { has("consumes"), nil, "Consumables tracker" },
    ["consumetracker"] = { has("consumes"), nil, "Consumables tracker" },
  }

  -- (15 Nov 2026, Barbeque_Squirrel: turning pfQuest off also turned off add-ons that need it, such as an
  -- OctoWoW quest / drop database, so mob drops left the map.) The add-ons that cannot run without <name>, and those
  -- that need them in turn.
  -- (29 Dec 2026, vibraloop: 90 MB of pfQuest beside UpsiUI, and sure it was ours) pfQuest was not asked about at all when
  -- something needed it, and pfQuest-turtle always does: nobody ever heard that two were installed. Asked once now, and
  -- the question names what goes with it.
  local function NeededBy(name)
    local out, seen = {}, { [string.lower(name)] = true }
    if not GetAddOnDependencies then return out end
    local more = true
    while more do
      more = false
      for i = 1, GetNumAddOns() do
        local n, _, _, enabled = GetAddOnInfo(i)
        if n and enabled and enabled ~= 0 and not seen[string.lower(n)] then
          for _, d in pairs({ GetAddOnDependencies(i) }) do
            if type(d) == "string" and seen[string.lower(d)] and not seen[string.lower(n)] then
              seen[string.lower(n)] = true
              table.insert(out, n)
              more = true
            end
          end
        end
      end
    end
    return out
  end
  octoconflict["pfquest"][1] = function() return not (C.questing and C.questing.pfquest == "0") end

  local function Plain(name)
    local n = string.lower(name or "")
    n = string.gsub(n, "[^%w]", "")
    n = string.gsub(n, "master$", "")
    n = string.gsub(n, "main$", "")
    return n
  end

  local require_reload
  local queue_soft = {}
  local queue_hard = {}
  local reason = {}

  -- scan through all addons
  -- (pfUI Octo: run when the queue starts, so every module has started and the [1] checks can see it)
  local function Scan(again)
    local bagshui
    for i=1, GetNumAddOns() do
      local name, title, notes, enabled = GetAddOnInfo(i)
      local octo = name and octoconflict[Plain(name)]
      if enabled and name and Plain(name) == "bagshui" then bagshui = true end
      if again and octo then pfUI_init.addons[name] = nil end
      if enabled and not pfUI_init.addons[name] then
        if hardconflict[name] and hardconflict[name][1]() then
          queue_hard[name] = i
        end

        if softconflict[name] and softconflict[name][1]() then
          queue_soft[name] = i
        elseif octo and octo[1]() then
          queue_soft[name] = i
          reason[name] = octo
        end
      end
    end
    -- pfUI's bags are off and Bagshui runs (its own question switches them off too): remembered; Bagshui gone: ask
    local off = C.disabled and C.disabled.bags == "1"
    if off and bagshui then pfUI_init.bagshui = true end
    BG.back = off and not bagshui and pfUI_init.bagshui or nil
    if not off then pfUI_init.bagshui = nil end
  end

  local function RunQueue()
    -- run through hardlist
    local name, id = next(queue_hard)
    if name and id then
      -- disable addon
      DisableAddOn(id)

      -- trigger action if availabe
      if hardconflict[name][2] then
        hardconflict[name][2]()
      end

      -- ask for reload
      CreateQuestionDialog(
        string.format(T["The addon \"|cff33ffcc%s|r\" doesn't work with UpsiUI and has been disabled."], name) .. "\n"
        .. T["Do you want to reload the UI now?"],
        {T["Yes"], function()
          ReloadUI()
        end},
        {T["No"], function()
          queue_hard[name] = nil
        end},
        nil, RunQueue)
      return
    end

    -- run through softlist
    local name, id = next(queue_soft)
    if name and id then
      local octo = reason[name]
      if octo and octo.pick then
        CreateQuestionDialog(
          string.format(T["You have \"|cff33ffcc%s|r\". Which bags do you want to use?"], name) .. "\n"
          .. T["The other ones are switched off."],
          {name, function()
            queue_soft[name] = nil
            octo.pick(name, id, "bagshui")
            require_reload = true
          end},
          {"UpsiUI", function()
            queue_soft[name] = nil
            octo.pick(name, id, "octo")
            require_reload = true
          end},
          nil, RunQueue)
        return
      end
      local text
      local needs = octo and NeededBy(name) or {}
      if octo then
        text = string.format(T["\"|cff33ffcc%s|r\" is already built into UpsiUI:"], name) .. "\n|cffffd100"
          .. T[octo[3]] .. "|r\n\n" .. T["Running both can show things twice or make them fight."] .. "\n"
          .. (needs[1] and (T["These add-ons need it and are switched off with it:"] .. "\n|cffffffff" .. table.concat(needs, ", ") .. "|r\n") or "")
          .. T["Do you want to disable the addon?"]
      else
        text = string.format(T["Every feature that \"|cff33ffcc%s|r\" offers is already built into UpsiUI."], name) .. "\n"
          .. T["Do you want to disable the addon?"]
      end
      CreateQuestionDialog(text,
        {T["Yes"], function()
          queue_soft[name] = nil

          -- trigger action if availabe
          local entry = softconflict[name] or octo
          if entry and entry[2] then
            entry[2]()
          end

          DisableAddOn(id)
          for _, n in ipairs(needs) do DisableAddOn(n) end
          require_reload = true
        end},
        {T["No"], function()
          queue_soft[name] = nil

          -- cache value to not ask again
          pfUI_init.addons[name] = true
        end},
        nil, RunQueue)
      return
    end

    -- Bagshui is gone: pfUI's bags back?
    if BG.back then
      CreateQuestionDialog(
        T["Bagshui is switched off. Do you want UpsiUI's bags back?"],
        {T["Yes"], function()
          BG.back, pfUI_init.bagshui = nil, nil
          C.disabled.bags = "0"
          require_reload = true
        end},
        {T["No"], function()
          BG.back, pfUI_init.bagshui = nil, nil
        end},
        nil, RunQueue)
      return
    end

    -- in case of changes, ask for reload
    if require_reload then
      require_reload = nil
      CreateQuestionDialog(
        T["The addon selection has changed."] .. "\n"
        .. T["Do you want to reload the UI now?"],
        {T["Yes"], function()
          ReloadUI()
        end},
        {T["No"], function() end},
        nil)
    end
  end

  -- pfUI Octo: the list, and asking again about the ones answered "No" before (Quality of Life page)
  pfUI.addoncompat = {
    Plain = Plain,
    NeededBy = NeededBy,
    octo = octoconflict,
    -- the switched-on add-ons that pfUI Octo already does: { { name, what }, ... }
    Doubled = function()
      local found = {}
      for i=1, GetNumAddOns() do
        local name, _, _, enabled = GetAddOnInfo(i)
        local octo = name and octoconflict[Plain(name)]
        if enabled and octo and octo[1]() then table.insert(found, { name, octo[3] }) end
      end
      return found
    end,
    Check = function()
      Scan(true)
      if next(queue_soft) or next(queue_hard) or BG.back then RunQueue() return true end
      return false
    end,
  }

  -- run the addonconflict queue when firstrun is ready
  local delay = CreateFrame("Frame")
  pfUI.api.libclient.Every(delay, .1, function()
    -- throttle to to one query per .1 second
    if ( this.tick or 1) > GetTime() then return else this.tick = GetTime() + .1 end

    -- make sure the firstrun dialog has finished
    if pfUI.firstrun and pfUI.firstrun.steps then
      for _, step in pairs(pfUI.firstrun.steps) do
        if not pfUI_init[step.name] then return end
      end
    end

    Scan()
    RunQueue()
    pfUI.api.libclient.Stop(this)
  end)

  -- ---------------------------------------------------------------- ProcDoc (22 Dec 2026)
  -- (Morlitanan: "every targetting or any action I do, even mining or smelting forces procdoc to think Lacerate spell is
  -- ready") ProcDoc takes the first button with the spell's icon and asks IsUsableAction. For a macro with that icon the
  -- game always says yes, and ProcDoc's alert, gone after its 4 seconds, comes back at every button event. While
  -- ProcDoc's own handler runs it gets the spell's answer instead: can the SPELL be cast now, off its cooldown, and only
  -- for as long as its window lasts. Everything else, and every other add-on, asks the game as before.
  local PD = {}
  pfUI.procdocfix = PD
  local _, class = UnitClass("player")
  -- icon -> spell, seconds its window lasts (nil: as long as it can be cast)
  PD.SPELLS = ({
    HUNTER = { spell_lacerate_1c = { "Lacerate", 4 }, inv_misc_food_66 = { "Baited Shot", 4 } },
    ROGUE = { ability_warrior_challange = { "Riposte", 5 }, ability_rogue_surpriseattack = { "Surprise Attack", 5 } },
    WARRIOR = { ability_meleedamage = { "Overpower", 5 }, inv_sword_48 = { "Execute" },
      ability_warrior_riposte = { "Counterattack", 5 }, ability_warrior_revenge = { "Revenge", 5 } },
    MAGE = { inv_enchant_essencemysticallarge = { "Arcane Surge", 4 } },
    PALADIN = { ability_thunderclap = { "Hammer of Wrath" } },
  })[class] or {}
  PD.since = {}

  local function BookIndex(name)
    if not PD.book then
      PD.book = {}
      for i = 1, 400 do
        local n = GetSpellName(i, BOOKTYPE_SPELL or "spell")
        if not n then break end
        PD.book[n] = i
      end
    end
    return PD.book[name]
  end

  -- can the spell be cast? true / false
  function PD.Can(slot, name)
    local i = BookIndex(name)
    if not i then return false end
    local start, dur = GetSpellCooldown(i, BOOKTYPE_SPELL or "spell")
    if start and start > 0 and (dur or 0) > 1.5 then return false end
    local cs = _G.C_Spell
    if type(cs) == "table" and type(cs.IsSpellUsable) == "function" then
      local good, usable = pcall(cs.IsSpellUsable, name)
      if good and usable ~= nil then return usable and usable ~= 0 and true or false end
    end
    -- without ClassicAPI: a button with the spell itself, never a macro
    local tex = GetActionTexture(slot)
    for s = 1, 120 do
      if HasAction(s) and not GetActionText(s) and GetActionTexture(s) == tex then
        local usable = PD.game(s)
        return usable and usable ~= 0 and true or false
      end
    end
    return false
  end

  function PD.Answer(slot)
    local tex = GetActionTexture(slot)
    local _, _, icon = string.find(string.lower(tex or ""), "([^\\]+)$")
    local e = icon and PD.SPELLS[icon]
    if not e then return PD.game(slot) end
    if not PD.Can(slot, e[1]) then
      PD.since[e[1]] = nil
      return nil
    end
    local now = GetTime()
    PD.since[e[1]] = PD.since[e[1]] or now
    if e[2] and now - PD.since[e[1]] >= e[2] then return nil end
    return 1
  end

  function PD.Hook()
    local f = _G.ProcDocActionFrame
    if PD.done or not f or not f.GetScript or not next(PD.SPELLS) then return end
    local theirs = f:GetScript("OnEvent")
    if not theirs then return end
    PD.done = true
    f:SetScript("OnEvent", function()
      local game = _G.IsUsableAction
      PD.game = game
      _G.IsUsableAction = PD.Answer
      local good, err = pcall(theirs)
      _G.IsUsableAction = game
      if not good then error(err, 0) end
    end)
    local book = CreateFrame("Frame")
    book:RegisterEvent("SPELLS_CHANGED")
    book:RegisterEvent("LEARNED_SPELL_IN_TAB")
    book:SetScript("OnEvent", function() PD.book = nil end)
  end
  HookAddonOrVariable("ProcDoc", PD.Hook)

  -- ---------------------------------------------------------------- ShaguScan (28 Dec 2026)
  -- (Keenhoof's raid log: 20 - 32 ms gone twice a second, more the longer the raid went on) ShaguScan notes every unit it
  -- ever meets in ShaguScan.core.guids and never takes one out: twice a second each of its windows asks its filters about
  -- all of them, also about the hundreds that are long gone. A unit the game has not known for two minutes goes out of
  -- the list. ShaguScan shows only units that are there, and notes one again as soon as it hears of it.
  local SS = { EVERY = 10, GONE = 120, since = {} }
  pfUI.shaguscanfix = SS
  function SS.Sweep()
    local core = _G.ShaguScan and _G.ShaguScan.core
    local guids = core and core.guids
    if type(guids) ~= "table" then return end
    local now, since = GetTime(), SS.since
    for guid in pairs(guids) do
      if UnitExists(guid) then
        since[guid] = nil
      elseif not since[guid] then
        since[guid] = now
      elseif now - since[guid] >= SS.GONE then
        guids[guid], since[guid] = nil, nil
      end
    end
  end
  function SS.Hook()
    -- (without SuperWoW ShaguScan switches itself off)
    if SS.frame or not _G.ShaguScan or _G.ShaguScan.disabled then return end
    SS.frame = CreateFrame("Frame")
    pfUI.api.libclient.Every(SS.frame, SS.EVERY, SS.Sweep)
  end
  HookAddonOrVariable("ShaguScan", SS.Hook)
end)
