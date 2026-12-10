pfUI:RegisterModule("home-options", "vanilla:tbc", function ()
  -- pfUI Octo :: the Home page (10 Dec 2026): what the Home button on the header bar opens, and the first page the
  -- window shows. Tiles to the things people look for most, and the Christmas lights. No sidebar row (O.TOPENTRY).
  local B = pfUI.octoui
  local W = B and B.W
  local O = B and B.Options
  local X = pfUI.xmas
  if not W or not O or not O.AddPage then return end
  local IC = "Interface\\Icons\\"

  -- (looked up when clicked: a section switched off has no page)
  local function Go(section) return function() O:OpenGroup(section) end end

  local function Build(p)
    W.Heading(p, "Home", { about = "The quickest way to everything. The buttons along the top and bottom work on every page." })
    -- (10 Dec 2026) old DLLs: a red card before everything else (dll-check.lua)
    if pfUI.dllcheck then pfUI.dllcheck.Card(p) end
    W.Card(p, "Set up your screen", { icon = IC .. "INV_Misc_Map_01" })
    W.Tiles(p, {
      { "Move Frames", "Drag every frame", IC .. "Ability_Rogue_Sprint", function() O.MoveFrames() end, "save" },
      { "UI layouts", "Normal, Raid, PvP", IC .. "INV_Misc_Map_01", Go("UI layouts"), "save" },
      { "Unit Frames", "You, target, party", IC .. "INV_Misc_Head_Human_01", Go("Unit Frames"), "save" },
      { "Action Bars", "Bars and buttons", IC .. "Ability_DualWield", Go("Action Bars"), "save" },
    })
    W.Tiles(p, {
      { "Nameplates", "Plates over heads", IC .. "Ability_Hunter_SniperShot", Go("Nameplates"), "save" },
      { "Chat & Panels", "Chat and its bars", IC .. "INV_Scroll_03", Go("Chat & Panels"), "save" },
      { "Minimap & Buffs", "Map, buffs, icons", IC .. "INV_Misc_Map_01", Go("Minimap & Buffs"), "save" },
      { "Run setup again", "Profile and layout", IC .. "INV_Misc_Gear_01", function() O.RunInstall() end, "save" },
    })
    W.Card(p, "Play", { icon = IC .. "INV_Sword_04" })
    W.Tiles(p, {
      { "Leaderboards", "Every realm's best", IC .. "INV_Misc_Head_Dragon_01", function() O.ShowBoards() end, "danger" },
      { "OctoRanks", "Your runs, timed", IC .. "INV_Misc_PocketWatch_01", Go("OctoRanks"), "danger" },
      { "OctoLoot", "What drops where", IC .. "INV_Misc_Bag_10_Blue", function() O.ShowLoot() end, "danger" },
      { "Meters", "Damage and threat", IC .. "Ability_Marksmanship", Go("Meters"), "danger" },
    })
    if X then
      W.Card(p, "Christmas lights", { icon = IC .. "INV_Misc_Gem_Variety_01", tip = "The lights round this window." })
      W.Dropdown(p, "Twinkle", "How the lights round the window flash.", {
        { key = "slow", label = "Slow" }, { key = "faster", label = "Faster" }, { key = "steady", label = "Always lit" },
        { key = "off", label = "Off" },
      }, function() return C.art.xmaslights end, function(v) C.art.xmaslights = v X.PaintLights() end)
      W.Dropdown(p, "Light colours", "Warm gold like the picture, or red, green, gold and blue.", {
        { key = "warm", label = "Warm gold" }, { key = "party", label = "Red, green, gold, blue" },
      }, function() return C.art.xmascolor end, function(v) C.art.xmascolor = v X.PaintLights() end)
    end
  end
  O:AddPage("Home", "home", "Home", Build)
  O.first = "o:home"
end)
