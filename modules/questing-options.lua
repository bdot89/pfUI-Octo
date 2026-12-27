if UpsiUI_Skip then return end pfUI:RegisterModule("questing-options", "vanilla:tbc", function ()
  -- pfUI Octo :: the pfQuest section (was Questing) (9 Nov 2026; user: "add a tab at the side for
  -- questing and pfquest should be in there with an option to turn it off any other
  -- questing stuff can be put in here also").
  --   pfQuest        on / off (modules\questing.lua), its windows, and every setting
  --                  of pfQuest's own config window (pfQuest_defconfig) in our look
  --   Quest helpers  quest marks on nameplates and in bags, quest item tooltips
  -- pfQuest reads its settings at login (its own window's button is "Save & Close" =
  -- a reload), so a change here offers the reload when the options close.
  local OU = pfUI.octoui
  local W = OU and OU.W
  local O = OU and OU.Options
  if not W or not O or not O.AddPage then return end
  local Q = pfUI.questing

  local function Reload() if pfUI.gui then pfUI.gui.settingChanged = true end end
  local function Group(a, b) return function() return b and C[a][b] or C[a] end end
  local function Chk(p, label, desc, a, b, key, after)
    if not C[a] or (b and not C[a][b]) then return end
    return O.PfChk(p, label, desc, Group(a, b), key, after or Reload)
  end

  local function State() return Q and Q.State and Q.State() or "none" end
  local STATUS = {
    builtin = "|cff55ff55On|r - the UpsiQuest built into UpsiUI.",
    off = "|cffff5555Off|r - switched off here. Map pins, tracker, /db and the quest log extras are gone until you switch it on.",
    standalone = "|cffffcc00The separate pfQuest add-on is on|r - UpsiUI's copy stands aside. Turn that add-on off at the "
      .. "character screen to use the one built in (the settings below are shared).",
    none = "|cffff5555UpsiQuest did not load.|r",
  }

  -- pfQuest's number settings are text boxes in its window: sliders here
  local NUMBERS = {
    mindropchance = { 0, 100, 1, function(v) return v .. "%" end },
    trackeralpha = { 0, 1, .05 }, trackerfontsize = { 8, 24, 1 },
    worldmaptransp = { 0, 1, .05 }, minimaptransp = { 0, 1, .05 }, nodefade = { 0, 1, .05 },
  }
  local TRACKING = {
    { key = 1, label = "All quests" }, { key = 2, label = "Tracked quests" },
    { key = 3, label = "Only what I pick" }, { key = 4, label = "Hide" },
    -- pfQuest's own "Current Zone Only": map pins and the tracker keep to quests with
    -- something to do in the zone you are in (17 Nov 2026, Lobo: 25 old quests in his tracker)
    { key = 5, label = "Only this zone (map + tracker)" },
  }
  -- (27 Dec 2026, Morlitanan looked for the "sword icon ... or brown bag" on the map: the settings' names do not say it)
  local TIPS = {
    showcluster = "The sword, bag and cog pictures in the middle of where a quest's creatures and items are. Off: only the dots. (Takes a reload.)",
    showclustermini = "The same sword, bag and cog pictures on the minimap. (Takes a reload.)",
  }
  local function PQ() return _G.pfQuest_config or {} end
  local function Pct(v) return math.floor((tonumber(v) or 0) * 100 + .5) .. "%" end

  -- ---------------------------------------------------------------- pfQuest
  local function BuildPfQuest(p)
    W.Heading(p, "UpsiQuest", { about = "Quest objectives, quest givers and hand-ins on the world map and minimap, the "
      .. "quest tracker, routes and the /db database of every mob, object, item and quest. Built into UpsiUI; "
      .. "pfQuest and pfQuest-turtle as the OctoWoW launcher installs them, by Shagu, Rivi and contributors (MIT)." })
    W.Card(p, "UpsiQuest", { icon = "INV_Misc_Book_08" })
    W.Note(p, STATUS[State()] or STATUS.none, 0, true)
    if State() ~= "standalone" then
      W.Check(p, "Use UpsiQuest", "Off puts it away at login: the game's quest log and quest watch work as without it, "
        .. "and its map pins, tracker, minimap button and /db are gone. (Takes a reload.)",
        function() return C.questing.pfquest ~= "0" end,
        function(v)
          C.questing.pfquest = v and "1" or "0"
          Reload()
          DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r: UpsiQuest " .. (v and "on" or "off")
            .. " after a reload - close the options to reload.")
        end)
      -- (5 Dec 2026) switched off, its data can be emptied too; only in raids = the Raid Settings! tab
      W.Check(p, "Off also frees its memory", "With UpsiQuest off, its quest and mob data is emptied too (about 15-25 MB). "
        .. "Gathering, auctions and item names keep working; \"dropped by\" on tooltips and OctoLoot's quest pages go. (Takes a reload.)",
        function() return C.questing.freeoff == "1" end,
        function(v) C.questing.freeoff = v and "1" or "0" Reload() end)
      W.Buttons(p, { { "Only off in raids: Raid Settings!", function()
        local O = pfUI.octoui and pfUI.octoui.Options
        if O and O.Open then O:Open("straid") end
      end, 230, "UpsiQuest put away by itself when you go into a raid, with lighter graphics and the fight settings.", role = "open" } })
    end
    local live = State() == "builtin" or State() == "standalone"
    if live then
      W.Buttons(p, {
        { "Quest database", function() if _G.pfBrowser then _G.pfBrowser:Show() end end, 130,
          "Search every mob, object, item and quest (/db).", role = "open" },
        { "Quest journal", function() if _G.pfJournal then _G.pfJournal:Show() end end, 120,
          "Your quests and what they need.", role = "open" },
        { "UpsiQuest's own window", function() if _G.pfQuestConfig then _G.pfQuestConfig:Show() end end, 150,
          "The same settings in UpsiQuest's own window.", role = "open" },
      })
    end
    local def = _G.pfQuest_defconfig
    if not live or not def then return end

    W.Card(p, "What it shows", { icon = "INV_Misc_Map_01" })
    W.Dropdown(p, "Quests on the map and tracker", "Which quests get their objectives drawn and listed in the "
      .. "quest tracker. \"Only this zone\" keeps both to the zone you are in. (Also in the world map's top right.)", TRACKING,
      function() return tonumber(PQ().trackingmethod) or 1 end,
      function(v)
        PQ().trackingmethod = v
        -- as pfQuest's own world map menu does it: at once, no reload
        local pq = _G.pfQuest
        if not (pq and pq.ResetAll and pcall(pq.ResetAll, pq)) then Reload() end
      end)

    -- the rest straight from pfQuest's own list, its headings as cards
    for _, entry in ipairs(def) do
      local d = entry
      if d.type == "header" then
        W.Card(p, d.text or "")
      elseif d.type == "checkbox" and d.config then
        local key = d.config
        W.Check(p, d.text or key, TIPS[key] or ("UpsiQuest: " .. (d.text or key) .. ". (Takes a reload.)"),
          function() return PQ()[key] == "1" end,
          function(v) PQ()[key] = v and "1" or "0" Reload() end)
      elseif d.type == "text" and d.config and NUMBERS[d.config] then
        local key, n = d.config, NUMBERS[d.config]
        local fmt = n[4] or (n[2] == 1 and Pct or nil)
        W.Slider(p, d.text or key, "UpsiQuest: " .. (d.text or key) .. ". (Takes a reload.)", n[1], n[2], n[3],
          function() return tonumber(PQ()[key]) or tonumber(d.default) or n[1] end,
          function(v) PQ()[key] = tostring(v) Reload() end, fmt)
      elseif d.type == "button" and d.func then
        W.Buttons(p, { { d.text or "?", d.func, 170, "UpsiQuest asks first, then reloads.", role = "danger" } })
      end
    end
  end
  O:AddPage("UpsiQuest", "qstpfquest", "Quests & map", BuildPfQuest)

  -- ---------------------------------------------------------------- Quest helpers
  local function BuildHelpers(p)
    -- (3 Dec 2026, no option twice) every quest helper lives on one page of its own; this page shows the way there
    W.Heading(p, "Quest helpers", { about = "UpsiUI's own quest extras, each on the page it belongs to: quest marks on "
      .. "nameplates, ? and ! marks in bags, and the quest lines in item tooltips." })
    W.Card(p, "Where they are", { icon = "INV_Misc_Note_02" })
    W.Buttons(p, {
      { "Nameplate marks", function() O:Open("npquest") end, 150,
        "Nameplates > Extras: quest marks, quest mob colours, their pictures and size.", role = "open" },
      { "Bag marks", function() O:Open("bagsocto") end, 130, "Bags: the ? and ! marks on quest items.", role = "open" },
      { "Item tooltips", function() O:Open("qolgeneral") end, 130,
        "Quality of Life > Map and tooltips: the quest of a quest item and how many it wants.", role = "open" },
    })
  end
  O:AddPage("UpsiQuest", "qsthelpers", "Quest helpers", BuildHelpers)
end)
