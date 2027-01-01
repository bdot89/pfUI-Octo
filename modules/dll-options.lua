if UpsiUI_Skip then return end pfUI:RegisterModule("dll-options", "vanilla", function ()
  -- UpsiUI :: the DLL pages in Quality of Life (1 Jan 2027, user: "add full support in our QoL section for all dlls and
  -- what they can do superwow classic api etc all in our style sliders and tabs ... colour options for stuff we can
  -- change"). The pages: DLLs (all of them at a glance), SuperWoW, ClassicAPI, Targeting, Gamepad, Rings & dots; nampower
  -- (perf-options.lua) and UnitXP (unitxp.lua) stand beside them. DucielPerf, WeirdUtils and BigWigs keep their own pages.
  -- A DLL's settings are game CVars: the game keeps them (Config.wtf), they are no part of our profiles. Read when a page
  -- is drawn, written when you change one: nothing runs while this window is shut. GetCVar raises an error for a CVar that
  -- is not there and SetCVar for a value out of range: always through pcall, and a setting your DLL lacks has no row.
  -- No option twice: what another page sets already (nameplate distance, auto loot, healing numbers, cast on key down,
  -- ClassicAPI's meter, minimap tracking) is not here. Names and defaults: ClassicAPI docs\api\CVars.md, SuperWoW's wiki.
  local OU = pfUI.octoui
  local W = OU and OU.W
  local O = OU and OU.Options
  if not W or not O or not O.AddPage then return end
  local X = {}
  pfUI.dlloptions = X
  local ICO = "Interface\\Icons\\"

  local function Get(cv)
    local ok, v = pcall(GetCVar, cv)
    if ok then return v end
    return nil
  end
  local function Set(cv, v) return (pcall(SetCVar, cv, tostring(v))) end
  local function Has(cv) return Get(cv) ~= nil end
  X.Get, X.Set, X.Has = Get, Set, Has
  local function Fn(name) return type(_G[name]) == "function" end
  function X.SuperWoW() return _G.SUPERWOW_VERSION ~= nil or Has("NameplateMotion") end
  function X.ClassicAPI() return _G.C_UnitAuras ~= nil or Has("SoftTargetEnemy") end
  local function Nampower() return pfUI.nampowerOptions and pfUI.nampowerOptions.Loaded() end
  local function UnitXP() return pfUI.unitxp and pfUI.unitxp.Ready() end
  local function Duciel() return pfUI.perf and pfUI.perf.HasDuciel and pfUI.perf.HasDuciel() end

  -- ---------------------------------------------------------------- how a number reads
  local F = {
    pct = function(v) return math.floor(v * 100 + .5) .. "%" end,
    yd = function(v) return math.floor(v + .5) .. " yd" end,
    yd1 = function(v) return string.format("%.1f yd", v) end,
    px = function(v) return math.floor(v + .5) .. " px" end,
    deg = function(v) return math.floor(v + .5) .. "\194\176" end,
    rad = function(v) return math.floor(v * 180 / math.pi + .5) .. "\194\176" end,
    x = function(v) return string.format("%.1fx", v) end,
    ms = function(v) return math.floor(v + .5) .. " ms" end,
    sec = function(v) return string.format("%.1f s", v) end,
    min = function(v) return math.floor(v / 60 + .5) .. " min" end,
    fps = function(v) return math.floor(v + .5) .. " fps" end,
    n = function(v) return tostring(math.floor(v + .5)) end,
  }

  -- ---------------------------------------------------------------- the settings
  -- a card: { title, icon, tip, rows, note = ..., buttons = function }
  -- a row: { cvar, label, tip, default }                                 a switch
  --        { cvar, label, tip, default, min, max, step, F.* }            a slider
  --        { cvar, label, tip, default, { { value, label }, ... } }      a list
  -- get / set = functions instead of the plain CVar; show = function: false leaves the row out
  local function Reload() pfUI.gui.settingChanged = true end

  -- the nameplates' own "Overlap - no jumping" and these two do one job: whatever is picked last counts
  local function NoOverlap()
    if C.nameplates["overlap"] == "1" then
      C.nameplates["overlap"] = "0"
      pfUI_cache.platemotion = nil
      if pfUI.nameplates and pfUI.nameplates.UpdateConfig then pcall(pfUI.nameplates.UpdateConfig, pfUI.nameplates) end
    end
  end
  local function Bit(i)
    local api = _G.C_CVar
    if not (api and api.GetCVarBitfield) then return end
    local ok, v = pcall(api.GetCVarBitfield, "nameplateStackingTypes", i)
    return ok and v and true or false
  end
  local function SetBit(i, on)
    if on then NoOverlap() end
    if _G.C_CVar and _G.C_CVar.SetCVarBitfield then pcall(_G.C_CVar.SetCVarBitfield, "nameplateStackingTypes", i, on and true or false) end
  end
  -- SuperWoW's bubbles: nampower has the same settings under its own names, and those are on its page
  local function NoNampowerBubbles() return Get("NP_ChatBubbleDistance") == nil end
  X.bubbles = NoNampowerBubbles

  X.SUPER = {
    { "Camera and target", "Spell_Nature_Sight", "What you see, and what your clicks hit.", {
      { "FoV", "Field of view", "How wide the camera sees. 90 is the game's own. Takes a reload.", "1.57", .8, 2.6, .05, F.rad,
        set = function(v) Set("FoV", string.format("%.2f", v)) Reload() end },
      { "SelectionCircleStyle", "Target circle", "The circle on the ground under your target. The full circles need SuperWoW's own picture pack: "
        .. "if the circle is gone, pick one of the other two.", "1",
        { { "1", "The game's own" }, { "4", "The game's own, turned with it" }, { "2", "Full circle" }, { "3", "Full circle with an arrow" } } },
      { "LootSparkle", "Sparkles on loot", "Things you can loot sparkle.", "0" },
      { "Clickthrough", "Click through empty corpses", "A corpse with nothing left to loot no longer gets in the way of the one under it.", "0",
        show = function() return Fn("Clickthrough") end,
        get = function() return C.superwow.clickthrough end,
        set = function(v) C.superwow.clickthrough = v pfUI.Clickthrough(v == "1") end },
    } },
    { "Nameplates make room", "Spell_Shadow_Teleport", "How nameplates move when they would cover each other.", {
      { "NameplateMotion", "Movement", "Overlap is the same as \"Overlap - no jumping\" on the Nameplates page.", "1",
        { { "0", "Overlap" }, { "1", "The game's own" }, { "2", "Smart" }, { "3", "Compact" } },
        set = function(v)
          if v == "0" then
            C.nameplates["overlap"] = "1"
            if pfUI.nameplates and pfUI.nameplates.UpdateConfig then pcall(pfUI.nameplates.UpdateConfig, pfUI.nameplates) end
          else NoOverlap() end
          Set("NameplateMotion", v)
        end },
    } },
    { "Speech bubbles", "INV_Misc_Note_01", "Bubbles over heads, for more kinds of chat.", {
      { "ChatBubblesCreatures", "Bubbles for creatures", "What creatures and bosses say.", "0" },
      { "ChatBubbleRange", "Bubble distance", "How far away bubbles are still drawn.", "60", 10, 200, 5, F.yd, show = NoNampowerBubbles },
      { "ChatBubblesWhisper", "Bubbles for whispers", nil, "0", show = NoNampowerBubbles },
      { "ChatBubblesRaid", "Bubbles for raid chat", nil, "0", show = NoNampowerBubbles },
      { "ChatBubblesBattleground", "Bubbles for battleground chat", nil, "0", show = NoNampowerBubbles },
    }, buttons = function(p)
      if not NoNampowerBubbles() then
        W.Buttons(p, { { "More bubbles", function() O:Open("stnampower") end, 150, "Whispers, raid, battlegrounds and the distance: nampower sets those, on its page." } })
      end
    end },
    { "Sound", "INV_Misc_Drum_01", nil, {
      { "BackgroundSound", "Sound in the background", "The game keeps its sound while another window is in front.", "0" },
      { "UncapSounds", "More sounds at once", "64 sounds at the same time instead of 12. In very busy fights it can crash the game on some computers.", "0",
        set = function(v)
          Set("UncapSounds", v)
          local n = v == "1" and "64" or "12"
          Set("SoundSoftwareChannels", n)
          Set("SoundMaxHardwareChannels", n)
        end },
      { "InterfaceVolume", "Window and button sounds", "How loud the sounds of windows and buttons are.", "1", 0, 1, .05, F.pct },
    } },
  }

  -- any of the action camera's effects needs the character off the middle
  local function Act(cv)
    return function(v)
      Set(cv, v)
      if (tonumber(v) or 0) ~= 0 then Set("CameraKeepCharacterCentered", "0") end
      O:Refresh()
    end
  end
  X.CAPI = {
    { "Calm camera", "Spell_Nature_Sleep", "For anyone who gets dizzy.", {
      { "CameraKeepCharacterCentered", "Keep my character in the middle", "On switches off most of the action camera below.", "1" },
      { "CameraReduceUnexpectedMovement", "No camera moves of its own", "The camera moves only when you move it. Also stops \"Over the shoulder\".", "0" },
      { "cameraZSmooth", "Soft up and down", "Jumps and stairs shake the camera less. Needs \"No camera moves of its own\".", "1",
        { { "0", "Off" }, { "1", "While I move" }, { "2", "Always" } } },
      { "cameraIndirectVisibility", "Look round things in the way", "The camera looks for a clear view past a pillar or a tree instead of jumping close.", "0" },
      { "cameraIndirectOffset", "How far to look round", nil, "6", 1, 15, .5, F.yd1 },
      { "ShakeStrengthUI", "Shaking windows", "How strongly windows may shake. 0 = never.", "1", 0, 1, .05, F.pct },
    } },
    { "Action camera", "Ability_Hunter_EagleEye", "A camera that plays along. Each one works by itself.", {
      { "test_cameraOverShoulder", "Over the shoulder", "Your character stands to the side. Left of 0 = the other shoulder.", "0", -5, 5, .25, F.yd1,
        set = Act("test_cameraOverShoulder") },
      { "test_cameraDynamicPitch", "Lower your character", "More of the way ahead on the screen, less of the ground behind you.", "0", set = Act("test_cameraDynamicPitch") },
      { "test_cameraHeadMovementStrength", "Move with the head", "The camera follows your character's head a little. 0 = off.", "0", 0, 2, .1, F.pct,
        set = Act("test_cameraHeadMovementStrength") },
      { "test_cameraTargetFocusEnemyEnable", "Turn to my enemy", "The camera turns towards the enemy you have targeted.", "0", set = Act("test_cameraTargetFocusEnemyEnable") },
      { "test_cameraTargetFocusEnemyStrengthYaw", "To my enemy: sideways", "How far it turns.", ".5", 0, 1, .05, F.pct },
      { "test_cameraTargetFocusEnemyStrengthPitch", "To my enemy: up and down", "How far it tilts.", ".4", 0, 1, .05, F.pct },
      { "test_cameraTargetFocusInteractEnable", "Turn to who I talk to", "The camera turns towards the person whose window is open.", "0" },
      { "test_cameraTargetFocusInteractStrengthYaw", "To who I talk to: sideways", "How far it turns.", "1", 0, 1, .05, F.pct },
      { "test_cameraTargetFocusInteractStrengthPitch", "To who I talk to: up and down", "How far it tilts.", ".75", 0, 1, .05, F.pct },
    } },
    { "Camera that follows", "Ability_Tracking", "Where the camera turns by itself while you run.", {
      { "CameraFollowTarget", "Follow my target", "The camera turns to your target instead of where you run. UnitXP has its own (\"Turn to my target\"): this one switches that off.", "0",
        set = function(v)
          Set("CameraFollowTarget", v)
          if v == "1" and UnitXP() then pfUI.unitxp.Set("CameraFollowTarget", "0") end
        end },
      { "CameraFollowTargetCombat", "Only in combat", "Following your target only while you fight.", "1" },
      { "CameraFollowTargetPvp", "Also in PvP", "Following your target in PvP too.", "0" },
      { "CameraFollowOnStick", "Pulled along", "The camera trails behind you as if on a stick.", "0" },
      { "CameraFollowYawSpeed", "Turning speed", "0 = it does not turn sideways by itself.", "1", 0, 5, .1, F.x },
      { "CameraFollowPitchSpeed", "Tilting speed", "0 = it does not tilt by itself.", "1", 0, 5, .1, F.x },
      { "CameraFollowPitchStrength", "Tilt on slopes", "How much hills tilt the camera.", ".7", 0, 1, .05, F.pct },
      { "CameraFollowPitchOffset", "Look down by", "The angle it settles at.", "15", 0, 60, 1, F.deg },
      { "CameraFollowPitchDeadZone", "Leave small tilts alone", "Tilts smaller than this stay as they are.", "5", 0, 45, 1, F.deg },
      { "CameraFollowSnapCharacterAngle", "Turn me to the camera", "Past this angle your character turns to where the camera looks when you move. 0 = never.", "45", 0, 180, 5, F.deg },
    } },
    { "Which nameplates there are", "Spell_Nature_StoneClawTotem", "A nameplate switched off here is never made, so it costs nothing.", {
      { "nameplateShowEnemyPets", "Enemy pets", nil, "1" },
      { "nameplateShowEnemyGuardians", "Enemy guardians", "Creatures a player called that act by themselves.", "1" },
      { "nameplateShowEnemyTotems", "Enemy totems", nil, "1" },
      { "nameplateShowFriendlyPlayerPets", "Friendly pets", nil, "1" },
      { "nameplateShowFriendlyPlayerGuardians", "Friendly guardians", nil, "1" },
      { "nameplateShowFriendlyPlayerTotems", "Friendly totems", nil, "0" },
      { "nameplateUseClassColorForFriendlyPlayerUnitNames", "Friends' names in class colours", "For the game's own nameplates. UpsiUI's have this on the Nameplates page.", "0" },
    } },
    { "Room between nameplates", "Spell_Shadow_Teleport", "Nameplates that move apart. \"Overlap - no jumping\" on the Nameplates page switches this off.", {
      { "nameplateStackingTypes", "Enemies make room", "Enemy nameplates never cover each other.", nil,
        show = function() return Bit(1) ~= nil end, get = function() return Bit(1) and "1" or "0" end, set = function(v) SetBit(1, v == "1") end },
      { "nameplateStackingTypes", "Friends make room", "Friendly nameplates never cover each other.", nil,
        show = function() return Bit(2) ~= nil end, get = function() return Bit(2) and "1" or "0" end, set = function(v) SetBit(2, v == "1") end },
      { "nameplateOverlapH", "Room sideways", "Smaller = closer together.", ".8", .2, 2, .05, F.pct },
      { "nameplateOverlapV", "Room up and down", "Smaller = closer together.", "1.1", .2, 2, .05, F.pct },
    } },
    { "Less clicking", "Spell_Holy_BlessingOfAgility", "The game does it for you when a spell or action needs it.", {
      { "autoDismount", "Get off the mount", "When you cast or attack. Never on a flight path.", "0" },
      { "autoStand", "Stand up", "When you cast while you sit.", "0" },
      { "autoUnshift", "Leave the form", "When a spell cannot be cast in your form.", "0" },
      { "spellClampingEnable", "Ground spells never too far", "A ground spell cast at your cursor lands at the farthest spot in reach instead of failing.", "1" },
    } },
    { "Cursor, tooltips and numbers", "INV_Misc_QuestionMark", nil, {
      { "expandedCursors", "Cursor shows what it is", "An anvil for repairs, ! and ? for quests, a hook for your bobber.", "0" },
      { "dontShowEquipmentSetsOnItems", "No set names on items", "Leaves out the tooltip line with the equipment sets an item is in.", "0" },
      { "breakUpLargeNumbers", "Commas in big numbers", "1,234,567 instead of 1234567.", "1" },
    } },
    { "Frame rate", "INV_Misc_PocketWatch_01", nil, {
      { "maxFPSLoading", "On the loading screen", "Lower = the computer draws less and loads faster.", "10", 10, 100, 5, F.fps },
      { "useMaxFPS", "Cap the frames", "A cap a little under your screen's Hz keeps the computer cool.", "0", show = function() return not UnitXP() end },
      { "maxFPS", "Most frames a second", nil, "120", 10, 300, 5, F.fps, show = function() return not UnitXP() end },
      { "useMaxFPSBk", "Cap in the background", "While another window is in front.", "0", show = function() return not UnitXP() end },
      { "maxFPSBk", "Most in the background", nil, "30", 10, 120, 5, F.fps, show = function() return not UnitXP() end },
    }, buttons = function(p)
      if UnitXP() then W.Buttons(p, { { "Frame rate cap", function() O:Open("stunitxp") end, 150, "The cap itself is on the UnitXP page." } }) end
    end },
    { "ClassicAPI's combat log", "INV_Misc_Note_02", "What ClassicAPI writes and keeps while combat logging is on.", {
      { "advancedCombatLogging", "Write the details", "Health, power and place with each line. Bigger files.", "0" },
      { "advancedCombatLoggingMovement", "Write movement too", "Everyone's steps in a second file. Much bigger files.", "0" },
      { "combatLogRetentionTime", "Keep in memory", "How long old lines stay. Longer = more memory.", "300", 60, 1800, 60, F.min },
    } },
  }

  local WHEN = { { "0", "Off" }, { "1", "With a gamepad" }, { "2", "With keyboard and mouse" }, { "3", "Always" } }
  local ARC = { { "0", "Straight ahead" }, { "1", "In front of the camera" }, { "2", "Anywhere on the screen" } }
  X.TARGET = {
    { "The Tab key", "Ability_Hunter_SniperShot", "Who Tab picks, and in which order.", {
      { "TargetNearestUseNew", "Smarter Tab", "Picks by who matters most, not only by who is nearest. The rules below need it.", "0" },
      { "TargetPriorityCombatLock", "While you fight", nil, "1",
        { { "0", "Everyone alike" }, { "1", "Enemies in combat first" }, { "2", "Only who attacks me" } } },
      { "TargetPriorityPvp", "In PvP", "In duels, free-for-all areas and battlegrounds.", "1",
        { { "0", "Everyone alike" }, { "1", "Players and bosses first" }, { "2", "All PvP targets first" }, { "3", "Only players first" } } },
      { "TargetPriorityPvpLock", "Nothing but PvP targets", "With \"All PvP targets first\": Tab skips everything else in PvP.", "0" },
      { "TargetPriorityAllowAnyOnScreen", "When nobody fits", nil, "0",
        { { "0", "Pick nobody" }, { "1", "Also who is not fighting" }, { "2", "Also who is too far or behind me" } } },
      { "TargetPriorityContinueFromManualTarget", "Go on from who I clicked", "Off: Tab starts again from the best one.", "1" },
      { "TargetPriorityCombatLockContextualRelaxation", "Look at who is in front", "Enemies out of combat are left out only while one in combat is in front of you.", "1" },
      { "targetNearestDistance", "Reach in front", nil, "41", 10, 41, 1, F.yd },
      { "targetNearestDistanceRadius", "Reach behind", "How near somebody behind you must be.", "10", 0, 41, 1, F.yd },
      { "TargetPriorityAutoTargetIgnoreWindow", "Forget the game's pick for", "So long a target the game picked does not count as your last one.", "500", 0, 3000, 100, F.ms },
    } },
    { "Targets the game picks", "Ability_Warrior_Challange", nil, {
      { "TargetEnemyAttacker", "Target who attacks me", "When you have no target.", "1" },
      { "TargetAutoEnemy", "Target who my spell hits", "With action targeting: the enemy your spell landed on becomes your target.", "1" },
      { "TargetAutoFriend", "Target who I heal", "The same for friends.", "0" },
      { "TargetAutoLock", "Keep targets the game picked", "Off: they change as easily as action targets.", "1" },
      { "stopAutoAttackOnTargetChange", "Stop attacking on a new target", "Off: your attack moves on to the new target.", "0" },
    } },
    { "Action targeting", "Ability_Marksmanship", "Look at somebody and your spells go there, no click needed.", {
      { "SoftTargetEnemy", "Enemies", nil, "1", WHEN },
      { "SoftTargetFriend", "Friends", nil, "0", WHEN },
      { "SoftTargetInteract", "People and things to use", "For the Interact key.", "1", WHEN },
      { "SoftTargetForce", "Make it my target", "With no target of your own, the one you look at becomes it.", "1",
        { { "0", "Never" }, { "1", "Enemies" }, { "2", "Friends" } } },
      { "SoftTargetWithLocked", "While I have a target", nil, "1",
        { { "0", "No action targeting" }, { "1", "Look for others too" }, { "2", "Also who I am attacking" } } },
      { "SoftTargetMatchLocked", "My own target counts first", nil, "1",
        { { "0", "No" }, { "1", "Yes" }, { "2", "Also targets from my spells" } } },
      { "SoftTargetEnemyArc", "Enemies: where", nil, "2", ARC },
      { "SoftTargetFriendArc", "Friends: where", nil, "2", ARC },
      { "SoftTargetInteractArc", "Things to use: where", nil, "0", ARC },
      { "SoftTargetEnemyRange", "Enemies: how far", "0 = off.", "45", 0, 60, 1, F.yd },
      { "SoftTargetFriendRange", "Friends: how far", "0 = off.", "45", 0, 60, 1, F.yd },
      { "SoftTargetInteractRange", "Things to use: how far", nil, "10", 0, 30, 1, F.yd },
      { "SoftTargetInteractRangeIsHard", "Strict distance", "Things past it do not count, even if you could use them already.", "0" },
    } },
    { "What you see of it", "INV_Misc_Eye_01", "How action targeting shows who it picked.", {
      { "SoftTargetIconEnemy", "Mark on enemies", nil, "0" },
      { "SoftTargetIconFriend", "Mark on friends", nil, "0" },
      { "SoftTargetIconInteract", "Mark on things to use", nil, "1" },
      { "SoftTargetLowPriorityIcons", "Always a mark", "Also where the game shows something else already.", "0" },
      { "SoftTargetNameplateSize", "Mark size on nameplates", "0 = no mark.", "19", 0, 60, 1, F.px },
      { "SoftTargetWorldtextSize", "Mark size without a nameplate", nil, "32", 0, 80, 1, F.px },
      { "SoftTargetNameplateEnemy", "Nameplate for the enemy", "Shows it even while enemy nameplates are off.", "0" },
      { "SoftTargetNameplateFriend", "Nameplate for the friend", "Shows it even while friendly nameplates are off.", "0" },
      { "SoftTargetNameplateInteract", "Nameplate for people to use", nil, "0" },
      { "SoftTargetTooltipEnemy", "Tooltip for the enemy", nil, "0" },
      { "SoftTargetTooltipFriend", "Tooltip for the friend", nil, "0" },
      { "SoftTargetTooltipInteract", "Tooltip for things to use", nil, "0" },
      { "SoftTargetTooltipLocked", "Tooltip for my target", nil, "0" },
      { "SoftTargetTooltipDurationMs", "Tooltip stays for", "0 = until you look away.", "2000", 0, 10000, 250, F.ms },
    } },
  }

  local PAD = { { "none", "None" }, { "PADLTRIGGER", "Left trigger" }, { "PADRTRIGGER", "Right trigger" }, { "PADLSHOULDER", "Left shoulder" },
    { "PADRSHOULDER", "Right shoulder" }, { "PADLSTICK", "Press left stick" }, { "PADRSTICK", "Press right stick" },
    { "PAD1", "Bottom button" }, { "PAD2", "Right button" }, { "PAD3", "Left button" }, { "PAD4", "Top button" } }
  X.PAD = {
    { "Gamepad", "INV_Gizmo_02", "Play with a controller, or on a Steam Deck.", {
      { "GamePadEnable", "Use a gamepad", nil, "0" },
      { "GamePadAnalogMovement", "Run where the stick points", "Off: eight directions, as with the keyboard.", "0" },
      { "GamePadRunThreshold", "Walk until", "Push the stick further than this to run.", ".5", 0, 1, .05, F.pct },
      { "GamePadTurnWithCamera", "Turn with the camera", nil, "1", { { "0", "Never" }, { "1", "While I move or fight" }, { "2", "Always" } } },
      { "GamePadTankTurnSpeed", "Turn on the spot", "The stick turns you instead of moving you sideways. 0 = off.", "0", 0, 3, .1, F.x },
      { "GamePadVibrationStrength", "Rumble", nil, "1", 0, 1, .05, F.pct },
      { "GamePadFactionColor", "Light in my faction's colour", nil, "1" },
    } },
    { "Buttons", "INV_Misc_Key_01", "Buttons that act as a key or a mouse button.", {
      { "GamePadEmulateShift", "Shift", nil, "PADLTRIGGER", PAD },
      { "GamePadEmulateCtrl", "Ctrl", nil, "PADLSHOULDER", PAD },
      { "GamePadEmulateAlt", "Alt", nil, "none", PAD },
      { "GamePadCursorLeftClick", "Left click", "While the stick moves the cursor.", "PADRTRIGGER", PAD },
      { "GamePadCursorRightClick", "Right click", "While the stick moves the cursor.", "PADRSHOULDER", PAD },
      { "GamePadEmulateTapWindowMs", "A short press counts up to", "Shift, Ctrl and Alt buttons let go sooner than this act as a button of their own.", "350", 0, 1000, 50, F.ms },
    } },
    { "Camera stick", "Ability_Hunter_EagleEye", nil, {
      { "GamePadCameraYawSpeed", "Sideways speed", nil, "1", .1, 5, .1, F.x },
      { "GamePadCameraPitchSpeed", "Up and down speed", nil, "1", .1, 5, .1, F.x },
    } },
    { "Cursor", "INV_Misc_Spyglass_02", "The cursor, moved with the stick.", {
      { "GamePadCursorAutoEnable", "By itself in windows", "The cursor comes when a window needs it.", "1" },
      { "GamePadCursorOnLogin", "On the login screen", nil, "1" },
      { "GamePadCursorForTargeting", "For ground spells", nil, "1", { { "0", "Off" }, { "1", "On" }, { "2", "Start at my target" } } },
      { "GamePadCursorAutoDisableJump", "Jumping ends it", nil, "1" },
      { "GamePadCursorSpeedStart", "Speed at the start", nil, ".1", .05, 2, .05, F.x },
      { "GamePadCursorSpeedAccel", "Gets faster by", nil, "2", 0, 10, .1, F.x },
      { "GamePadCursorSpeedMax", "Top speed", nil, "1", .1, 5, .1, F.x },
      { "CursorCenteredYPos", "Height of the aim point", "While the cursor is hidden: 0% is the bottom of the screen, 100% the top.", ".6", 0, 1, .05, F.pct },
    } },
    { "Touchpad", "INV_Misc_Gem_Pearl_04", "For controllers with one.", {
      { "GamePadTouchCursorEnable", "Moves the cursor", nil, "1" },
      { "GamePadTouchCursorSpeed", "Speed", nil, "1", 0, 10, .1, F.x },
      { "GamePadTouchTapOnlyClick", "Only a tap clicks", "Off: pressing it down clicks too.", "1" },
      { "GamePadTouchTapRightClick", "A tap is a right click", nil, "0" },
      { "GamePadTouchTapMaxMs", "A tap is shorter than", nil, "200", 50, 1000, 25, F.ms },
    } },
  }

  -- ---------------------------------------------------------------- drawing them
  local function There(r)
    if r.show and not r.show() then return false end
    return r.get ~= nil or Has(r[1])
  end
  local function Read(r) if r.get then return r.get() end return Get(r[1]) end
  local function Write(r, v) if r.set then r.set(v) else Set(r[1], v) end end
  local function Same(a, b)
    local x, y = tonumber(a), tonumber(b)
    if x and y then return math.abs(x - y) < .006 end
    return string.lower(tostring(a)) == string.lower(tostring(b))
  end
  function X.Defaults(cards)
    for _, c in ipairs(cards) do
      for _, r in ipairs(c[4]) do if r[4] and There(r) and not Same(Read(r), r[4]) then Write(r, r[4]) end end
    end
  end
  function X.Changed(cards)
    local n = 0
    for _, c in ipairs(cards) do
      for _, r in ipairs(c[4]) do if r[4] and There(r) and not Same(Read(r), r[4]) then n = n + 1 end end
    end
    return n
  end
  local function Row(p, r)
    if type(r[5]) == "table" then
      local opts, lower = {}, {}
      for _, o in ipairs(r[5]) do
        table.insert(opts, { key = o[1], label = o[2] })
        lower[string.lower(o[1])] = o[1]
      end
      W.Dropdown(p, r[2], r[3], opts, function()
        local v = tostring(Read(r) or r[4])
        if v == "" then v = "none" end
        return lower[string.lower(v)] or v
      end, function(v) Write(r, v) end)
    elseif r[5] then
      local step = r[7]
      local form = step >= 1 and "%.0f" or step >= .1 and "%.1f" or "%.2f"
      if step == .25 then form = "%.2f" end
      W.Slider(p, r[2], r[3], r[5], r[6], step, function() return tonumber(Read(r)) or tonumber(r[4]) end,
        function(v) Write(r, string.format(form, v)) end, r[8])
    else
      W.Check(p, r[2], r[3], function() return (tonumber(Read(r)) or 0) ~= 0 end, function(v) Write(r, v and "1" or "0") end)
    end
  end
  local function Cards(p, cards, key)
    W.Live(p, function()
      local n = X.Changed(cards)
      if n == 0 then return "|cff999999Everything here is as the game comes.|r" end
      return "|cffffd24dChanged on this page: " .. n .. "|r"
    end, 1)
    W.Buttons(p, { { "Back to normal", function() X.Defaults(cards) O:Rebuild(key) end, 150, "Every setting on this page as the DLL comes.", role = "danger" } })
    for _, c in ipairs(cards) do
      local any = false
      for _, r in ipairs(c[4]) do if There(r) then any = true end end
      if any then
        W.Card(p, c[1], { icon = ICO .. c[2], tip = c[3] })
        for _, r in ipairs(c[4]) do if There(r) then Row(p, r) end end
        if c.buttons then c.buttons(p) end
      end
    end
    W.Note(p, "The game keeps these for you. Profiles and layouts don't change them.")
  end
  local function Get_It(p, name)
    W.Card(p, name .. " is not in your game", { icon = ICO .. "INV_Misc_QuestionMark" })
    W.Note(p, "It is optional: UpsiUI works without it.", 10)
    W.Note(p, pfUI.dllcheck and pfUI.dllcheck.HowTo() or "Get it with the Octo Installer.", 10)
  end

  -- ---------------------------------------------------------------- the pages
  X.LIST = {
    { "SuperWoW", "Camera, target circle, bubbles, sound", "Spell_Nature_Sight", "dllsuper", X.SuperWoW },
    { "ClassicAPI", "Camera, nameplates, less clicking", "INV_Misc_Gear_01", "dllcapi", X.ClassicAPI },
    { "Targeting", "ClassicAPI: Tab and action targeting", "Ability_Hunter_SniperShot", "dlltarget", X.ClassicAPI },
    { "Gamepad", "ClassicAPI: play with a controller", "INV_Gizmo_02", "dllpad", X.ClassicAPI },
    { "nampower", "Spell queue and safety", "Spell_Holy_BorrowedTime", "stnampower", Nampower },
    { "UnitXP", "Camera, weather, frame rate, combat text", "Ability_Hunter_MarkedForDeath", "stunitxp", UnitXP },
    { "Rings & dots", "Coloured rings on the ground, minimap dots", "Spell_Fire_SelfDestruct", "dllrings",
      function() return pfUI.groundring.Can() or pfUI.mapdots.Can() end },
    { "DucielPerf", "Speed, loading and crash fixes", "INV_Misc_PocketWatch_01", "stdperf", Duciel },
    { "WeirdUtils", "World markers, tracking, cursor size", "INV_Gizmo_01", "weirdutils",
      function() return pfUI.weirdutils and pfUI.weirdutils.Loaded() end },
    { "BigWigs", "Boss timers, raid visuals and their colours", "INV_Misc_Head_Dragon_01", "bigwigs",
      function() return pfUI.bigwigs and pfUI.bigwigs.Here() end },
    { "Chat translator", "Russian, Chinese and more in your chat", "INV_Misc_Note_01", "chtranslate" },
    { "Graphics", "DXVK version, memory and raid graphics", "INV_Misc_Gem_Variety_02", "stperf" },
  }
  O:AddPage("DLLs", "dlls", "DLLs", function(p)
    W.Heading(p, "DLLs", { about = "Small files beside the game that give it new abilities. Each one has its own page here with everything "
      .. "it can do. All of them are optional, and every setting starts as the game comes." })
    W.Card(p, "Pick one", { icon = ICO .. "INV_Misc_Gear_01", tip = "A grey line under a name means it is not in your game." })
    local row = {}
    local function Flush() if table.getn(row) > 0 then W.Tiles(p, row, 3) row = {} end end
    for _, d in ipairs(X.LIST) do
      local key = d[4]
      if O.BUILD[key] then
        local here = true
        if d[5] then
          local ok, r = pcall(d[5])
          here = ok and r and true or false
        end
        table.insert(row, { d[1], here and d[2] or "|cff808080Not in your game|r", ICO .. d[3], function() O:Open(key) end, "open" })
        if table.getn(row) == 3 then Flush() end
      end
    end
    Flush()
    W.Card(p, "Versions", { icon = ICO .. "INV_Misc_Book_09", tip = "Old ones are a common cause of crashes." })
    W.Buttons(p, {
      { "Check my versions", function() O:Open("stdlls") end, 170, "Which ones you have, and whether they are up to date." },
      _G.SlashCmdList and _G.SlashCmdList["OCTOPACE"] and { "OctoPace", function() _G.SlashCmdList["OCTOPACE"]("") end, 120, "Its own window: walk slower in steps, for filming. Also /pace." } or nil,
    })
  end)

  O:AddPage("DLLs", "dllsuper", "SuperWoW", function(p)
    W.Heading(p, "SuperWoW", { about = "Everything SuperWoW lets you set. What UpsiUI uses it for (focus, casts of everyone around you) works by itself." })
    if not X.SuperWoW() then Get_It(p, "SuperWoW") return end
    Cards(p, X.SUPER, "dllsuper")
    W.Buttons(p, {
      { "Nameplate distance", function() O:Open("nptarget") end, 160, "How far away nameplates show: the Nameplates page." },
      { "Healing numbers", function() O:Open("ctgeneral") end, 160, "SuperWoW's healing numbers: Combat Text, \"The game's own numbers\"." },
      { "Auto loot", function() O:Open("autoloot") end, 120, "The Auto Loot page." },
    })
  end)

  O:AddPage("DLLs", "dllcapi", "ClassicAPI", function(p)
    W.Heading(p, "ClassicAPI", { about = "Camera, nameplates and small helpers from ClassicAPI. Targeting and gamepads have pages of their own." })
    if not X.ClassicAPI() then Get_It(p, "ClassicAPI") return end
    Cards(p, X.CAPI, "dllcapi")
    W.Buttons(p, {
      { "Look of nameplates", function() O:Open("npgeneral") end, 160, "Size, colours and how see-through they are: the Nameplates page." },
      { "ClassicAPI's meter", function() O:Open("mtdata") end, 160, "Its damage meter: the Meters page." },
      { "Behind my character", function() if _G.CenterCamera then pcall(_G.CenterCamera) end end, 170, "Turns the camera back behind your character." },
    })
  end)

  O:AddPage("DLLs", "dlltarget", "Targeting", function(p)
    W.Heading(p, "Targeting", { about = "Who the Tab key picks, and action targeting: look at somebody and your spells go there. From ClassicAPI." })
    if not X.ClassicAPI() then Get_It(p, "ClassicAPI") return end
    Cards(p, X.TARGET, "dlltarget")
  end)

  O:AddPage("DLLs", "dllpad", "Gamepad", function(p)
    W.Heading(p, "Gamepad", { about = "Play with a controller. From ClassicAPI; your buttons are in the game's Key Bindings menu like any key." })
    if not X.ClassicAPI() then Get_It(p, "ClassicAPI") return end
    Cards(p, X.PAD, "dllpad")
  end)

  -- ---------------------------------------------------------------- rings and dots (our own settings, modules\dll-extras.lua)
  local R, D = pfUI.groundring, pfUI.mapdots
  O:AddPage("DLLs", "dllrings", "Rings & dots", function(p)
    W.Heading(p, "Rings & dots", { about = "Coloured rings on the ground under your target and round you (DucielPerf), and coloured dots on the "
      .. "minimap (VanillaHelpers). All of it is off until you pick it." })
    local function G() return C.groundring end
    local function M() return C.mapdots end
    local function Chk(label, desc, key) return O.PfChk(p, label, desc, G, key, R.Apply) end
    local function Sld(label, desc, min, max, step, key, fmt) return O.PfSld(p, label, desc, min, max, step, G, key, R.Apply, fmt) end
    local function Drop(label, desc, opts, grp, key, after)
      return W.Dropdown(p, label, desc, opts, function() return grp()[key] end, function(v) grp()[key] = v after() end)
    end
    local LOOK = { { key = "line", label = "Line" }, { key = "dash", label = "Dashes" }, { key = "stripe", label = "Stripes" } }
    local function Ring(kind, modes)
      Drop("Colour", nil, modes, G, kind .. "_colormode", R.Apply)
      W.Color(p, "My own colour", "Counts when \"My own colour\" is picked.", function() return R.Col(G()[kind .. "_color"]) end, function(r, g, b, a)
        G()[kind .. "_color"] = string.format("%.2f,%.2f,%.2f,%.2f", r, g, b, a or 1)
        R.Apply()
      end, function() return pfUI.ConfigDefault(G(), kind .. "_color") end)
      Drop("Style", nil, LOOK, G, kind .. "_look", R.Apply)
      Sld("Line strength", nil, 0, 1, .05, kind .. "_edge", F.pct)
      Sld("Fill", "How strongly the inside is coloured. 0 = only the line.", 0, 1, .05, kind .. "_fill", F.pct)
      Chk("Only in combat", nil, kind .. "_combat")
    end
    if not R.Can() then
      W.Card(p, "The rings need DucielPerf", { icon = ICO .. "INV_Misc_QuestionMark" })
      W.Note(p, pfUI.dllcheck and pfUI.dllcheck.HowTo() or "Get it with the Octo Installer.", 10)
    end
    W.Card(p, "Ring under your target", { icon = ICO .. "Ability_Hunter_SniperShot", tip = "Lies on the ground and follows your target.",
      on = { function() return G().target == "1" end, function(v) G().target = v and "1" or "0" R.Apply() end, "The ring under your target on or off." } })
    Drop("For", nil, { { key = "all", label = "Everyone" }, { key = "enemy", label = "Only enemies" }, { key = "friend", label = "Only friends" } }, G, "target_who", R.Apply)
    Sld("Size", "From the middle to the line.", 1, 10, .5, "target_radius", F.yd1)
    Ring("target", { { key = "side", label = "Enemy, neutral or friend" }, { key = "class", label = "Class colour for players" }, { key = "custom", label = "My own colour" } })
    W.Card(p, "Ring round you", { icon = ICO .. "Spell_Nature_WispSplode", tip = "Shows a distance: 5 for melee, 8 or 10 to stand apart, 30 for most spells.",
      on = { function() return G().me == "1" end, function(v) G().me = v and "1" or "0" R.Apply() end, "The ring round you on or off." } })
    Sld("Distance", "From you to the line.", 2, 45, 1, "me_radius", F.yd)
    Ring("me", { { key = "class", label = "Class colour" }, { key = "custom", label = "My own colour" } })
    W.Buttons(p, { { "Show both for 10 seconds", function()
      if not R.Try(10) then DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r: the rings need DucielPerf.") end
    end, 200, "Also while they are off. The one under your target needs a target." } })

    if not D.Can() then
      W.Card(p, "The dots need VanillaHelpers", { icon = ICO .. "INV_Misc_QuestionMark" })
      W.Note(p, pfUI.dllcheck and pfUI.dllcheck.HowTo() or "Get it with the Octo Installer.", 10)
    end
    local colours = {}
    for _, c in ipairs(D.COLOURS) do table.insert(colours, { key = c[1], label = c[2] }) end
    local function With(first)
      local t = {}
      for _, o in ipairs(first) do table.insert(t, o) end
      for _, o in ipairs(colours) do table.insert(t, o) end
      return t
    end
    W.Card(p, "Your group on the minimap", { icon = ICO .. "Spell_Holy_PrayerOfSpirit", tip = "Coloured dots for the people in your party or raid. They change once somebody has been near you." })
    Drop("Dots", nil, With({ { key = "off", label = "The game's own" }, { key = "class", label = "Class colours" } }), M, "group", D.Apply)
    O.PfSld(p, "Dot size", nil, .5, 2, .1, M, "groupscale", D.Apply, F.x)
    W.Card(p, "People and things on the minimap", { icon = ICO .. "INV_Misc_Map_01", tip = "A dot in a colour you pick for everything of that kind near you." })
    if D.Taken() then
      W.Note(p, "WeirdUtils shows these with pictures already: its page sets them.")
      W.Buttons(p, { { "Minimap tracking", function() O:Open("weirdutils") end, 170, "The WeirdUtils page." } })
    else
      for _, k in ipairs(D.KINDS) do Drop(k[3], nil, With({ { key = "off", label = "Off" } }), M, k[1], D.Apply) end
      O.PfSld(p, "Size of these dots", nil, .5, 2, .1, M, "scale", D.Apply, F.x)
    end
  end)

  -- ---------------------------------------------------------------- where they stand
  -- one tab in Quality of Life opens a row of tabs of its own (octo-options.lua O:LayoutTabs): these pages share a room,
  -- a door shows in both
  O.TABROOM = O.TABROOM or {}
  for _, key in ipairs({ "dlls", "dllsuper", "dllcapi", "dlltarget", "dllpad", "dllrings", "stnampower", "stunitxp" }) do O.TABROOM["o:" .. key] = "dlls" end
  O.TABDOOR = { ["o:dlls"] = true, ["o:qolgeneral"] = true }

  O.SECTIONS.dllsuper = { { "See and hear", { "Camera and target", "Nameplates make room", "Sound" } }, { "Bubbles", { "Speech bubbles" } } }
  O.SECTIONS.dllcapi = { { "Camera", { "Calm camera", "Action camera", "Camera that follows" } },
    { "Nameplates", { "Which nameplates there are", "Room between nameplates" } },
    { "Helpers", { "Less clicking", "Cursor, tooltips and numbers", "Frame rate" } }, { "Combat log", { "ClassicAPI's combat log" } } }
  O.SECTIONS.dlltarget = { { "Tab key", { "The Tab key", "Targets the game picks" } }, { "Action targeting", { "Action targeting", "What you see of it" } } }
  O.SECTIONS.dllpad = { { "Gamepad", { "Gamepad", "Buttons" } }, { "Camera and cursor", { "Camera stick", "Cursor", "Touchpad" } } }
  O.SECTIONS.dllrings = { { "Rings on the ground", { "The rings *", "Ring *" } }, { "Minimap dots", { "The dots *", "Your group *", "People and things *" } } }

  W.GUIDE.dlls = { "Every DLL UpsiUI works with, one page each.", "See what your game can do, and set it here.", "Click one to open its page." }
  W.GUIDE.dllsuper = { "SuperWoW's own settings.", "A wider view, more bubbles, sound in the background.", "Change one and look at the game behind this window." }
  W.GUIDE.dllcapi = { "ClassicAPI's camera, nameplates and helpers.", "A calmer or livelier camera, and fewer clicks.", "Pick a tab, then change one thing at a time." }
  W.GUIDE.dlltarget = { "How targets are picked.", "Tab finds the right enemy, or you target by looking.", "Switch on Smarter Tab first, then pick its rules." }
  W.GUIDE.dllpad = { "Playing with a controller.", "For the couch or a Steam Deck.", "Switch the gamepad on, then set its buttons." }
  W.GUIDE.dllrings = { "Rings on the ground and dots on the minimap.", "Find your target, your distance and your group at a glance.", "Switch one on, then pick its colour." }
end)
