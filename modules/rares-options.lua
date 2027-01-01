if UpsiUI_Skip then return end pfUI:RegisterModule("rares-options", "vanilla:tbc", function ()
  -- pfUI Octo :: the Rare Tracker page (1 Jan 2027, modules/rares.lua), a tab under Quality of Life. Full control over
  -- the near-rare alert, the auto raid-marker, the map pins + pfQuest arrow, and kill/respawn tracking. (Discord - Fqte:
  -- "Auto marker that targets rare mobs ... a voice alert", "Kill/spawn tracking ... farm"; user: "full UI control ... all options".)
  local OU = pfUI.octoui
  local W = OU and OU.W
  local O = OU and OU.Options
  local R = pfUI.rares
  if not W or not O or not O.AddPage or not R then return end

  local function G() return C.rares end
  local function Live() end -- the tracker reads its settings live, so no reload is needed
  local function Chk(p, label, desc, key) return O.PfChk(p, label, desc, G, key, Live) end
  local function Sld(p, label, desc, min, max, step, key, fmt) return O.PfSld(p, label, desc, min, max, step, G, key, nil, fmt) end
  local function Drop(p, label, desc, options, key)
    return W.Dropdown(p, label, desc, options, function() return G()[key] end, function(v) G()[key] = v end)
  end
  local function Secs(v) return math.floor(v + .5) .. " s" end

  local SOUNDOPTS = {}
  for i = 1, table.getn(R.SOUNDS) do SOUNDOPTS[i] = { key = R.SOUNDS[i].key, label = R.SOUNDS[i].label } end
  local MARKERS = {
    { key = "1", label = "Star" }, { key = "2", label = "Circle" }, { key = "3", label = "Diamond" }, { key = "4", label = "Triangle" },
    { key = "5", label = "Moon" }, { key = "6", label = "Square" }, { key = "7", label = "Cross" }, { key = "8", label = "Skull" },
  }

  local function Build(p)
    W.Heading(p, "Rare tracker", { on = O.KeySwitch(G, "enable", "The rare tracker on or off. Off stops the scan and clears any rare pins.", R.Switched),
      about = "Finds rare mobs near you and helps you farm them. It reads UpsiQuest's own rare list - every rare on the "
        .. "realm, with its spawn spots and respawn time - so there is nothing to set up. When a rare's nameplate is in "
        .. "range it warns you; it can put a raid marker on it, show its spots on the map with UpsiQuest's arrow pointing "
        .. "the way, and remember when you killed it so it can count down the respawn. /rares" })

    W.Card(p, "Warn me", { icon = "Interface\\Icons\\INV_Misc_Head_Dragon_01", tip = "What happens when a rare comes into range." })
    Chk(p, "Warn when a rare is near", "A message on screen and in chat the moment a rare's nameplate is in range.", "alert")
    Chk(p, "Play a sound", "Play a sound with the warning.", "sound")
    Drop(p, "Alert sound", "Which sound to play.", SOUNDOPTS, "soundid")
    W.Buttons(p, { { "Play the sound", function() R.Sound() end, 130, "Hear the chosen alert sound now." } })
    Chk(p, "Put a raid marker on it", "When you are in a group and the rare is your target, mark it so the group can see it. It never moves a marker you set yourself.", "marker")
    Drop(p, "Which marker", "The raid icon to use.", MARKERS, "markicon")
    Sld(p, "Seconds between warnings", "How long to wait before warning about the same rare again.", 10, 300, 5, "alertgap", Secs)

    W.Card(p, "Map and arrow", { icon = "Interface\\Icons\\INV_Misc_Map_01", tip = "Show a rare's spots on the world map and minimap, and point UpsiQuest's arrow at the nearest. The arrow needs UpsiQuest's own arrow turned on." })
    Chk(p, "Point me to a rare when it is near", "When a rare comes into range, put its spots on the map and aim the arrow at it.", "autopin")
    W.Buttons(p, {
      { "Arrow to the next one", function() R.ShowDue() end, 150, "Point the arrow at the tracked rare that is due back soonest. Also /rares due." },
      { "Clear rare pins", function() R.Unpin() end, 130, "Take the rare spots and arrow off the map. Also /rares clean." },
    })

    W.Card(p, "Tracking", { icon = "Interface\\Icons\\INV_Misc_PocketWatch_01", tip = "Remember when rares die so you know when to come back." })
    Chk(p, "Count down the respawn", "When you kill a rare, remember it and count down until it is back. Shown in the list.", "killtrack")
    W.Buttons(p, { { "Open the rare list", function() R.Toggle("list") end, 150, "List the rares you are tracking with their respawn countdowns. Also /rares." } })

    W.Card(p, "Share with the realm", { icon = "Interface\\Icons\\INV_Misc_Spyglass_02", tip = "Pool sightings and kills with everyone on the realm, and the roaming bots, so the list and map show when a rare was last killed and when it is due - live, not just your own. Needs Data sharing turned on." })
    Chk(p, "Share rare timers with the realm", "Report the rares you see and kill, and show everyone's live timers in the list. Needs Data sharing turned on (the button below); nothing is shared without it.", "share")
    W.Buttons(p, { { "Open Data sharing", function() O:Open("octoshare") end, 150, "Data sharing must be on for realm rare timers - it is how the realm bot is reached." } })

    W.Card(p, "What counts", { icon = "Interface\\Icons\\Ability_Hunter_SniperShot", tip = "Which rares to bother with." })
    Chk(p, "Also warn for rare-elites", "Rare-elites as well as ordinary rares. Off = ordinary rares only.", "elites")
    Chk(p, "Only this zone's rares", "Only warn and track rares that belong to the zone you are in. Off = any rare near you.", "zoneonly")
  end

  O:AddPage("Rare Tracker", "rares", "Rare tracker", Build)
end)
