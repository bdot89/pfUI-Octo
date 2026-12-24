if UpsiUI_Skip then return end pfUI:RegisterModule("scrm-options", "vanilla", function ()
  -- pfUI Octo :: the SCRM page (4 Dec 2026, user: "make it more obvious SCRM is in the addon give it its own tab and
  -- edit UI with all options call the tab SCRM"). The built-in SuperCleveRoidMacros (scrm\, tools\Sync-SCRM.ps1) had
  -- only its /cleveroid chat commands. Every setting goes through those same commands, so their side effects
  -- (unit streams, refresh cache, overflow frame) stay exactly as SuperCleveRoidMacros does them.
  local OU = pfUI.octoui
  local W = OU and OU.W
  local O = OU and OU.Options
  if not W or not O or not O.AddPage then return end

  local function Ready()
    return type(rawget(_G, "CleveRoids")) == "table" and type(rawget(_G, "CleveRoidMacros")) == "table"
      and type(SlashCmdList["CLEVEROID"]) == "function" and not _G.pfUIOctoSCRMBroken
  end
  local function Cmd(s) if Ready() then SlashCmdList["CLEVEROID"](s) end end
  local function Set() return rawget(_G, "CleveRoidMacros") or {} end

  local function Status()
    if _G.pfUIOctoSCRMSkip then
      return "|cffff6060Off:|r " .. tostring(_G.pfUIOctoSCRMWhy or "it stepped aside")
    elseif _G.pfUIOctoSCRMBroken then
      return "|cffff6060Off:|r it did not load fully this session, so the bars read macros the normal way."
    elseif _G.pfUIOctoSCRMStandalone then
      return "|cffffcc00Your separate " .. tostring(_G.pfUIOctoSCRMStandalone) .. " is running|r - these settings are its own."
    elseif Ready() then
      return "|cff40ff60On|r - built into UpsiUI. Conditionals like [@mouseover,harm] [mod:shift] [nostance] work in every macro."
    end
    return "|cffff6060Not loaded.|r"
  end

  local function Build(p)
    W.Heading(p, "SCRM", { about = "SuperCleveRoidMacros (SCRM) is built into UpsiUI: no separate add-on needed. "
      .. "It gives every macro conditionals - /cast [@mouseover,harm] Frostbolt; [mod:alt] Blink - and commands like "
      .. "/use, /equip, /startattack, /stopattack, /cancelaura, /castpet and /unshift, and shows the right spell, icon, "
      .. "cooldown and range on your action bars. It needs ClassicAPI 1.15.8 or newer; without it, or with a separate "
      .. "SuperCleveRoidMacros switched on, the built-in copy steps aside by itself. Made by DWG, _brain, Torio, yani9o "
      .. "and Avitasia (MIT licence)." })

    W.Live(p, Status)
    if not Ready() then
      W.Note(p, "The settings show here once SCRM is running.")
      return
    end

    W.Card(p, "Updates", { icon = "Interface\\Icons\\INV_Misc_PocketWatch_01", tip = "How often your macro buttons look again." })
    W.Check(p, "Realtime updates", "Look at every macro button many times a second instead of when something changes. Snappier, more CPU. Default: off.",
      function() return Set().realtime == 1 end, function(v) Cmd("realtime " .. (v and 1 or 0)) end)
    W.Slider(p, "Updates per second", "How often the buttons refresh. Default: 5.", 1, 10, 1,
      function() return tonumber(Set().refresh) or 5 end, function(v) Cmd("refresh " .. math.floor(v + .5)) end)
    W.Check(p, "Macro syntax checker", "Warns in chat when a macro has a mistake (a bad conditional, an unknown command). Turning it off takes effect after /reload. Default: on.",
      function() return Set().macrocheck ~= 0 end, function(v) Cmd("macrocheck " .. (v and 1 or 0)) end)
    W.Check(p, "Learning messages", "Tells you in chat when SCRM learns a spell's duration, school or a mob's immunity. Default: off.",
      function() return CleveRoids.debug and true or false end, function(v) Cmd("debug " .. (v and 1 or 0)) end)

    W.Card(p, "Overflow buff frame", { icon = "Interface\\Icons\\Spell_Holy_WordFortitude", tip = "Your buffs past the game's 32." })
    W.Check(p, "Show the overflow buff frame", "A frame for your buffs that do not fit in the game's 32 slots. Default: off.",
      function() return Set().overflowPlayerEnabled and true or false end, function(v) Cmd("overflowframe " .. (v and "on" or "off")) end)
    W.Buttons(p, {
      { "Test frame", function() Cmd("overflowtest") end, nil, "Shows the frame with made-up buffs so you can place it. Click again to stop.", role = "go" },
      { "Reset position", function() Cmd("overflowreset") end, nil, "Puts the overflow frames back where they start.", role = "danger" },
    })

    W.Card(p, "What it has learned", { icon = "Interface\\Icons\\INV_Misc_Book_09", tip = "SCRM learns as you play. Lists go to chat." })
    W.Note(p, "SCRM learns spell durations, spell schools, which mobs are immune to what (fire, stun, fear...) and how long "
      .. "finishers last per combo point. This feeds conditionals like [debuff], [immune] and [cp]. Clear one if it learned something wrong.")
    W.Buttons(p, {
      { "Spell schools", function() Cmd("listschools") end, nil, "Lists them in chat.", role = "open" },
      { "Immunities", function() Cmd("listimmune") end, nil, "Lists them in chat.", role = "open" },
      { "CC immunities", function() Cmd("listccimmune") end, nil, "Lists them in chat.", role = "open" },
      { "Combo durations", function() Cmd("combolearn") end, nil, "Lists them in chat.", role = "open" },
    })
    W.Buttons(p, {
      { "Forget durations", function() Cmd("forget all") end, nil, "Forgets every learned spell duration.", role = "danger" },
      { "Clear schools", function() Cmd("clearschools") end, nil, "Forgets every learned spell school.", role = "danger" },
      { "Clear immunities", function() Cmd("clearimmune") end, nil, "Forgets every learned school immunity.", role = "danger" },
      { "Clear CC immunities", function() Cmd("clearccimmune") end, nil, "Forgets every learned CC immunity.", role = "danger" },
      { "Clear combo data", function() Cmd("comboclear") end, nil, "Clears the combo point tracking.", role = "danger" },
    })

    W.Card(p, "Talents and help", { icon = "Interface\\Icons\\INV_Misc_Note_01", tip = "Checks that print to chat." })
    W.Buttons(p, {
      { "My talents", function() Cmd("talents") end, nil, "Your talent ranks as SCRM sees them.", role = "open" },
      { "Talent tabs", function() Cmd("talenttabs") end, nil, "Talent tab numbers for your class.", role = "open" },
      { "All commands", function() Cmd("") end, nil, "Every /cleveroid command and its current value.", role = "open" },
    })
    W.Note(p, "Commands: /cleveroid (all of them), /cleveroid addimmune \"<NPC>\" <school>, /cleveroid learn <spellID> <seconds>. "
      .. "Example macros: /cast [@mouseover,help][] Flash Heal   -   /cast [mod:shift] Frost Nova; Frostbolt   -   /startattack [harm]")
  end

  O:AddPage("SCRM", "scrmmain", "Settings", Build)
end)
