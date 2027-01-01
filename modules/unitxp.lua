if UpsiUI_Skip then return end pfUI:RegisterModule("unitxp", "vanilla", function ()
  -- pfUI Octo :: UnitXP_SP3 v92+ on a page of ours (10 Dec 2026, user: "I want to replace our UNITXP with this version
  -- ... make it work amazing in our pfUI"). brues-code's v93 keeps every setting as a game CVar (UXP_...), so this
  -- page reads and writes those; its own window (/unitxp, skinned in thirdparty-vanilla.lua) shows the same values.
  -- v90 and older have no such CVars: the page then says how to update. SetCVar refuses a value out of range, GetCVar
  -- raises an error for a CVar that is not there: both go through pcall.
  local UX = {}
  pfUI.unitxp = UX

  -- the game's own UnitXP returns experience for anything: only UnitXP_SP3 knows "coffTimeDateStamp" (a build time)
  function UX.Here()
    if type(_G.UnitXP) ~= "function" then return false end
    local ok, t = pcall(_G.UnitXP, "version", "coffTimeDateStamp")
    return ok and (tonumber(t) or 0) > 1000000000
  end
  -- "93"; "old" = from before it told its version (v90 and older); nil = a home-made build, or not here
  function UX.Version()
    if not UX.Here() then return nil end
    local ok, tag = pcall(_G.UnitXP, "version", "tag")
    if not ok or type(tag) ~= "string" then return "old" end
    local _, _, n = string.find(tag, "^v(%d[%d%.]*)$")
    return n
  end
  function UX.Get(name)
    local ok, v = pcall(GetCVar, "UXP_" .. name)
    if ok and v ~= nil then return v end
    return nil -- (said out loud: tonumber(UX.Get(x)) with no value at all is an error)
  end
  -- are its settings there (v92 and newer)
  function UX.Ready() return UX.Here() and tonumber(UX.Get("FPSCap")) ~= nil end
  -- its add-on keeps these three switches to itself and reads them again only when its window or one of its boxes is
  -- used: let one of its boxes do that
  local CACHED = { CombatText = true, NotifyFlash = true, NotifySound = true }
  function UX.Set(name, v)
    if UX.Get(name) == nil then return false end
    local ok = pcall(SetCVar, "UXP_" .. name, tostring(v))
    local box = CACHED[name] and _G["xpsp3_editBox_FPScap"]
    local fn = box and box.GetScript and box:GetScript("OnEditFocusLost")
    if fn then
      local was = _G.this
      _G.this = box
      pcall(fn)
      _G.this = was
    end
    return ok
  end

  local B = pfUI.octoui
  local W = B and B.W
  local O = B and B.Options
  if not (W and O and O.AddPage) then return end

  local function Chk(p, label, desc, name)
    W.Check(p, label, desc, function() return UX.Get(name) == "1" end, function(v) UX.Set(name, v and "1" or "0") end)
  end
  local function Sld(p, label, desc, name, min, max, step, form, zero)
    W.Slider(p, label, desc, min, max, step, function() return tonumber(UX.Get(name)) or min end,
      function(v) UX.Set(name, string.format(form, v)) end,
      function(v)
        if zero and v < step / 2 then return zero end
        return string.format(form, v)
      end)
  end

  O:AddPage("DLLs", "stunitxp", "UnitXP", function(p)
    W.Heading(p, "UnitXP", { about = "Camera, nameplates, weather, targeting keys and a frame rate cap, from UnitXP_SP3." })
    if not UX.Ready() then
      W.Card(p, "UnitXP_SP3 v93 is needed for this page")
      if UX.Here() then W.Note(p, "You have an older UnitXP_SP3. Range and line of sight work with it; these settings came with v92.", 10, true)
      else W.Note(p, "UnitXP_SP3 is not in your game. It is optional: UpsiUI uses it for exact range and line of sight.", 10, true) end
      W.Note(p, pfUI.dllcheck and pfUI.dllcheck.HowTo() or "Get it with the Octo Installer.", 10)
      return
    end
    W.Card(p, "Frame rate")
    Sld(p, "FPS cap", "The most frames a second while you play. 0 = no cap. A cap a little under your screen's Hz keeps the "
      .. "game cooler and quieter.", "FPSCap", 0, 500, 5, "%.0f", "Off")
    Sld(p, "FPS cap in the background", "The same while another window is in front. 0 = no cap.", "BackgroundFPSCap", 0, 500, 5, "%.0f", "Off")
    W.Card(p, "Camera")
    Chk(p, "Smooth camera", "The camera eases into zoom, height and turns. Off: it moves there at once.", "CameraOrganicSmooth")
    Chk(p, "Same height in every form", "The camera keeps its height when you shapeshift.", "CameraPinHeight")
    Chk(p, "Turn to my target", "The camera turns to your target while it is in sight and less than 50 yards away.", "CameraFollowTarget")
    Sld(p, "Camera height", "Raise or lower the camera.", "CameraVerticalDisplacement", -1, 4, .05, "%.2f")
    Sld(p, "Camera side", "Move the camera to the left or right of your character.", "CameraHorizontalDisplacement", -4, 4, .05, "%.2f")
    Sld(p, "Camera tilt", "Tilt the camera down.", "CameraPitch", 0, .3, .005, "%.3f")
    W.Buttons(p, { { "Camera back to normal", function()
      for _, n in ipairs({ "CameraVerticalDisplacement", "CameraHorizontalDisplacement", "CameraPitch" }) do UX.Set(n, "0") end
      if O.Refresh then O:Refresh() end
    end, 170, "Height, side and tilt back to 0." } })
    W.Card(p, "Which nameplates show")
    Chk(p, "Not through walls", "A nameplate also needs a line of sight from the camera.", "ModernNameplateDistance")
    Chk(p, "Only my target's", "While you have a target, only its nameplate shows.", "PrioritizeTargetNameplate")
    Chk(p, "Only marked enemies", "While enemies have raid marks, only their nameplates show.", "PrioritizeMarkedNameplate")
    Chk(p, "Only units in a fight", "Only units in combat, damaged or flagged for PvP show a nameplate.", "NameplateCombatFilter")
    Chk(p, "Hide critters", "A critter shows a nameplate only while it is in combat.", "HideCritterNameplate")
    Chk(p, "Fights near me through walls", "Nameplates of units in combat near you show, also through walls.", "ShowInCombatNameplatesNearPlayer")
    W.Card(p, "Weather")
    Chk(p, "No rain", "Stops rain and its sound. Rain can cost a lot of frames.", "WeatherNoRain")
    Chk(p, "No snow", "Stops snow.", "WeatherNoSnow")
    Chk(p, "No sandstorms", "Stops sandstorms and their sound.", "WeatherNoSandstorm")
    W.Card(p, "Targeting keys", { tip = "Set the keys in the game's Key Bindings menu, under UnitXP SP3 Targeting Functions." })
    Chk(p, "Only enemies in combat", "While you fight, the keys pick a creature only when it fights too. Players always count.", "TargetInCombatFilter")
    Sld(p, "Reach in yards", "How far the targeting keys look.", "TargetFarRange", 25, 61, 1, "%.0f")
    Sld(p, "Narrower cone", "2 = everything the camera sees. Higher = only what is nearer to the middle of the screen.", "TargetRangeCone", 2, 100, .2, "%.1f")
    W.Note(p, "Keys for: nearest enemy, farthest enemy in combat, most health, world boss, next / previous enemy, melee first, "
      .. "and next / previous raid mark. They are in the game's Key Bindings menu.")
    W.Card(p, "While the game is in the background")
    Chk(p, "Flash the taskbar", "When a fight starts, a whisper, ready check, trade or invite comes, or a battleground is ready.", "NotifyFlash")
    Chk(p, "Play the Windows sound", "The same moments, with a sound.", "NotifySound")
    W.Card(p, "UnitXP's combat text")
    Chk(p, "UnitXP's combat text", "UnitXP draws the floating numbers with a Windows font. Use either this or UpsiUI's Combat Text, "
      .. "not both. Needs the DirectX End-User Runtime (d3dx9_43.dll).", "CombatText")
    Chk(p, "Numbers in the spell's colour", "Fire orange, frost blue ... Also for the game's own numbers.", "CombatTextSchoolColors")
    Chk(p, "Spell icons beside the numbers", "Needs UnitXP's combat text.", "CombatTextSpellIcons")
    Sld(p, "Number size", "Needs UnitXP's combat text.", "CombatTextFontSize", 10, 100, 1, "%.0f")
    Sld(p, "How high they start", "Needs UnitXP's combat text.", "CombatTextHeight", 0, 256, 4, "%.0f")
    if UX.Get("CombatTextFont") then
      W.Edit(p, "Font", "The name of a Windows font, such as Arial. Needs UnitXP's combat text.", function() return UX.Get("CombatTextFont") end,
        function(v) if v and v ~= "" then UX.Set("CombatTextFont", string.sub(v, 1, 64)) end end)
    end
    Chk(p, "Crits like the game's", "They pop up big and shrink. The three below set how.", "WowStyleCrit")
    Sld(p, "Crit: biggest", "In percent of the number size.", "CritPeakScale", 100, 500, 5, "%.0f")
    Sld(p, "Crit: size after that", "In percent of the number size.", "CritEndScale", 50, 300, 5, "%.0f")
    Sld(p, "Crit: time to pop up", "In thousandths of a second.", "CritPopUpTime", 10, 1000, 10, "%.0f")
    W.Card(p, "Behind your target", { tip = "What counts as standing behind somebody." })
    W.Slider(p, "How far round", "The angle behind somebody you must be in, for macros and add-ons that ask UnitXP. 90 as it comes.", 0, 180, 1,
      function() return (tonumber(UX.Get("BehindThreshold")) or 0) * 180 / math.pi end,
      function(v) UX.Set("BehindThreshold", string.format("%.5f", math.min(v * math.pi / 180, 3.14159))) end,
      function(v) return math.floor(v + .5) .. "\194\176" end)
    W.Card(p, "The rest")
    Chk(p, "Hide the experience text", "The purple text when you get experience.", "HideEXPText")
    Chk(p, "Screenshots as PNG", "Bigger files, no quality lost. Off: JPEG.", "PerfectScreenshot")
    if type(_G.SlashCmdList) == "table" and _G.SlashCmdList["UNITXP"] then
      W.Buttons(p, { { "UnitXP's own window", function() _G.SlashCmdList["UNITXP"]("") end, 170,
        "Its own settings window, with the minimap button. Also /unitxp." } })
    end
  end)
end)
