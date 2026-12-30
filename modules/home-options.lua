if UpsiUI_Skip then return end pfUI:RegisterModule("home-options", "vanilla:tbc", function ()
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
    local N = pfUI.octonew
    if N and N.SetCalm then
      W.Card(p, "Easy on the eyes", { icon = IC .. "Spell_Nature_Sleep" })
      W.Check(p, "No flashing or moving", "One click for a calm window: no NEW marks, no moving glows, twinkling lights or "
        .. "flames in the options. Click again and it is all back. (/upsinew still lists what is new.)",
        N.Calm, N.SetCalm)
    end
    -- (15 Dec 2026, user: "where are the minimal elvui settings ... make this fucking obvious") the quick picks first:
    -- every extra part (pfUI.PARTS) off, the recommended few, or all of them; then a reload
    if pfUI.PARTS then
      local function Pick(kind, label)
        return function()
          CreateQuestionDialog(label .. ": " .. (kind == "none" and "only the core UI - every extra off"
            or kind == "rec" and "the core UI and the recommended extras" or "every extra on") .. ". Reload now?", function()
            for _, part in ipairs(pfUI.PARTS) do
              pfUI.SetPart(part, kind == "all" or (kind == "rec" and part.rec and true or false))
            end
            ReloadUI()
          end)
        end
      end
      W.Card(p, "Quick setup", { icon = IC .. "INV_Misc_Gear_01",
        tip = "Too much on screen? Pick how much of UpsiUI you want. The core UI (frames, bars, chat, bags, map) always stays." })
      W.Tiles(p, {
        { "Minimal", "Core UI only", IC .. "INV_Misc_Note_01", Pick("none", "Minimal"), "save" },
        { "Recommended", "Core + the useful few", IC .. "INV_Misc_Book_09", Pick("rec", "Recommended"), "save" },
        { "Everything", "Every extra on", IC .. "INV_Misc_Bag_08", Pick("all", "Everything"), "save" },
        { "Pick parts", "One by one", IC .. "INV_Misc_Gear_08", function() O.PickParts() end, "save" },
      })
      -- (21 Dec 2026, user: "simple and clean on the whole") the game screen itself, in one click and back
      local FF = pfUI.framefade
      if FF and C.framefade then
        W.Check(p, "Clean screen while idle", "Your player frame, action bars, buffs, meters and panels fade away while "
          .. "you are at full health, out of combat and have no target, and come back at once when anything happens or "
          .. "the mouse is on them. Chat and minimap stay. What fades, and when: Quality of Life > Frame fade.",
          function() return C.framefade.enable == "1" end,
          FF.Clean)
      end
      -- (20 Dec 2026, Morlitanan) as close to the original pfUI as ours gets
      W.Buttons(p, {
        { "Like the original pfUI", function()
          CreateQuestionDialog("Like the original pfUI: its own nameplates, bags, tooltips and windows, and every extra off. "
            .. "Your layout, bars and frames stay. Your settings of now are kept as the profile \"Before original look\". Reload now?", function()
            pfUI.KeepCopy("Before original look")
            pfUI.KeepOriginal()
            -- (our look went over their nameplate sizes at the first start: pfUI's own sizes again, if never changed)
            local P = pfUI.plates
            if P and P.CurrentLook and P.CurrentLook() == "plater" then P.ApplyPreset("pfui") end
            ReloadUI()
          end)
        end, 190, "UpsiUI's own nameplates, bags, tooltips and windows, and every extra off, so your own Outfitter, aux and "
          .. "threat meter can do their jobs. Your layout stays." },
      })
    end
    if pfUI.tutorial then
      W.Card(p, "First steps", { icon = IC .. "INV_Misc_Book_09" })
      W.Buttons(p, { { "Show me the basics", function() pfUI.tutorial.Start() end, 150,
        "Five short steps: open the options, move a frame, right-click a preview, add an extra, and where to get help." } })
    end
    W.Card(p, "Set up your screen", { icon = IC .. "INV_Misc_Map_01" })
    W.Tiles(p, {
      { "Move Frames", "Drag every frame", IC .. "Ability_Rogue_Sprint", function() O.MoveFrames() end, "save" },
      { "Layouts & Art", "Finished screens, themes", IC .. "INV_Misc_Map_01", Go("Layouts & Art"), "save" },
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
      W.Card(p, "Christmas lights", { icon = IC .. "INV_Misc_Gem_Variety_01", tip = "The lights round this window, with the Christmas skin." })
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
