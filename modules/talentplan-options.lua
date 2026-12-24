if UpsiUI_Skip then return end pfUI:RegisterModule("talentplan-options", "vanilla", function ()
  -- pfUI Octo :: the Talent planner page, next to Talent specs (ItemRack section). See talentplan.lua.
  local TP = pfUI.talentplan
  local OU = pfUI.octoui
  local W = OU and OU.W
  local O = OU and OU.Options
  if not TP or not W or not O or not O.AddPage then return end

  local function Status()
    local key = TP.ActiveKey()
    local trees = TP.Trees(key)
    if not trees then
      return "|cff999999No plan yet.|r Open the planner, click talents or paste a link from octowow.st/talents."
    end
    local a, b, c = TP.Split(trees)
    local miss = TP.Missing(trees)
    return "Learned now: |cff55ff77" .. TP.Name(key) .. "|r  |cff4dd9ff" .. a .. "/" .. b .. "/" .. c .. "|r"
      .. (miss > 0 and ("  -  " .. miss .. " planned points still to learn") or "  -  all learned")
  end

  local function Build(p)
    W.Heading(p, "Talent planner", {
      about = "Plan your talents ahead and UpsiUI learns them for you: as you level, and after a spec switch or a "
        .. "reset at the Goblin Brainwashing Device. Each of your talent specs keeps its own plan; the main plan is "
        .. "used while no spec with a plan is on. Paste a link (or code) from the OctoWoW talent calculator at "
        .. "octowow.st/talents and it becomes the plan; Copy link gives your plan back as a link. /plan opens it, "
        .. "/plan <link> pastes into the plan learned now, /plan learn spends your free points." })
    W.Live(p, Status)
    W.Buttons(p, {
      { "Open the planner", function() TP.Open() end, 140, "The three trees: click to plan, paste or copy a build.", role = "go" },
      { "Learn now", function() TP.Start(nil, true) end, 100, "Spend your free points on the plan learned now.", role = "go" },
      { "Talent specs", function() if pfUI.gear and pfUI.gear.specs then pfUI.gear.specs.Open() end end, 110,
        "Your specs: gear set, UI layout and spells for each.", role = "open" },
    })
    W.Card(p, "Learning", { icon = "Interface\\Icons\\INV_Misc_Book_11", tip = "When your planned talents are learned." })
    W.Check(p, "Learn planned talents by itself", "Free talent points go into the plan learned now, one by one, "
      .. "once you are out of combat. Default: on for new characters.",
      function() return C.gear.planauto == "1" end, function(v) C.gear.planauto = v and "1" or "0" if v then TP.Check() end end)
    W.Check(p, "Ask before spending many points", "More than 5 free points at once (after a talent reset): asks first.",
      function() return C.gear.planask ~= "0" end, function(v) C.gear.planask = v and "1" or "0" end)
    W.Check(p, "Say what was learned", "A line in chat with the talents learned.",
      function() return C.gear.plantell ~= "0" end, function(v) C.gear.plantell = v and "1" or "0" end)
    W.Card(p, "Paste a build", { icon = "Interface\\Icons\\INV_Letter_15", tip = "From octowow.st/talents." })
    W.Edit(p, "Link or code", "Paste the link of a build from the OctoWoW talent calculator (its Share button), or "
      .. "just the code after points=. It goes into the plan learned now.",
      function() return "" end, function(v)
        local ok, why = TP.Import(TP.ActiveKey(), v)
        if not ok then TP.Say("could not use that: " .. tostring(why) .. ".") end
      end, 360)
  end
  O:AddPage("ItemRack", "talentplan", "Talent planner", Build)
end)
