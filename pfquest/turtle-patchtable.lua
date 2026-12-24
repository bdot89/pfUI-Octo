if pfQuestOctoSkip then return end -- pfUI Octo: the standalone pfQuest is loaded
local pfQuestCompat = pfQuestCompat -- pfUI Octo: kept even if the global goes
-- Detect a typo from old clients and re-apply the typo to the zones table
-- This is a workaround which is required until all clients are updated
for id, name in pairs({GetMapZones(2)}) do
  if name == "Northwind " then
    pfDB["zones"]["enUS"][5581] = "Northwind "
  end
end

-- Update bitmasks to include custom races
if pfDB.bitraces then
  pfDB.bitraces[256] = "Goblin"
  pfDB.bitraces[512] = "BloodElf"
end

-- Use turtle-wow database url
pfQuest.dburl = "https://database.turtle-wow.org/?quest="

-- Disable Minimap in custom dungeon maps
function pfMap:HasMinimap(map_id)
  -- disable dungeon minimap
  local has_minimap = not IsInInstance()

  -- enable dungeon minimap if continent is less then 3 (e.g AV)
  if IsInInstance() and GetCurrentMapContinent() < 3 then
    has_minimap = true
  end

  return has_minimap
end

local function strsplit(delimiter, subject)
  if not subject then return nil end
  local delimiter, fields = delimiter or ":", {}
  local pattern = string.format("([^%s]+)", delimiter)
  string.gsub(subject, pattern, function(c) fields[table.getn(fields)+1] = c end)
  return unpack(fields)
end

-- Complete quest id including all pre quests
local function complete(history, qid)
  -- ignore empty or broken questid
  if not qid or not tonumber(qid) then return end

  -- mark quest as complete
  local time = pfQuest_history[qid] and pfQuest_history[qid][1] or 0
  local level = pfQuest_history[qid] and pfQuest_history[qid][2] or 0
  history[qid] = { time, level }

  -- complete all quests that are closed by the selcted one
  local close = pfDB["quests"]["data"][qid] and pfDB["quests"]["data"][qid]["close"]
  if close then
    for _, qid in pairs(close) do
      if not history[qid] then complete(history, qid) end
    end
  end

  -- make sure all prequests are marked as done aswell
  local prequests = pfDB["quests"]["data"][qid] and pfDB["quests"]["data"][qid]["pre"]
  if prequests then
    for _, qid in pairs(prequests) do
      if not history[qid] then complete(history, qid) end
    end
  end
end

-- Temporary workaround for a faction group translation error

-- Add function to query for quest completion
local query = CreateFrame("Frame")
query:Hide()

query:SetScript("OnEvent", function()
  if arg1 == "TWQUEST" then
    for _, qid in pairs({strsplit(" ", arg2)}) do
      complete(this.history, tonumber(qid))
    end
  end
end)

query:SetScript("OnShow", function()
  this.history = {}
  this.time = GetTime()
  this:RegisterEvent("CHAT_MSG_ADDON")
  SendChatMessage(".queststatus", "GUILD")
end)

query:SetScript("OnHide", function()
  this:UnregisterEvent("CHAT_MSG_ADDON")

  local count = 0
  for qid in pairs(this.history) do count = count + 1 end

  DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffQuest|r: A total of " .. count .. " quests have been marked as completed.")

  pfQuest_history = this.history
  this.history = nil

  pfQuest:ResetAll()
end)

query:SetScript("OnUpdate", function()
  if GetTime() > this.time + 3 then this:Hide() end
end)

function pfDatabase:QueryServer()
  DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffQuest|r: Receiving quest data from server...")
  query:Show()
end

-- Automatically clear quest cache if new turtle quests have been found
local updatecheck = CreateFrame("Frame")
updatecheck:RegisterEvent("PLAYER_ENTERING_WORLD")
updatecheck:SetScript("OnEvent", function()
  this:UnregisterAllEvents()
  -- check if the last count differs to the current amount of quests
  local count = pfQuestPack.QuestCount()
  if pfQuest_turtlecount ~= count then
    -- remove quest cache to force reinitialisation of all quests.
    pfQuest:Debug("New quests found. Reloading |cff33ffccCache|r")
    pfQuest_questcache = {}
  end

  -- write current count to the saved variable
  pfQuest_turtlecount = count
end)

local RANK_INFO = {
  ["1"] = { text = "Elite",      r = 1, g = 0.5,  b = 0 },
  ["2"] = { text = "Rare Elite", r = 1, g = 0.42, b = 0.71 },
  ["3"] = { text = "Boss",       r = 1, g = 0,    b = 0 },
  ["4"] = { text = "Rare",       r = 1, g = 1,    b = 0 },
}

local function AddRankLine(tooltip, spawnid, spawntype)
  -- Unit and object IDs share the same number space. Looking up an object ID
  -- in the unit table can therefore show an unrelated creature rank.
  if not spawnid or spawntype ~= pfQuest_Loc["Unit"] then return end

  local _, _, rank = pfQuestPack.About("units", spawnid)
  local info = rank and RANK_INFO[tostring(rank)]
  if not info then return end

  tooltip:AddDoubleLine((pfQuest_Loc["Rank"] or "Rank") .. ":", info.text, .8, .8, .8, info.r, info.g, info.b)
end

-- A single map pin can represent several creatures at the same coordinate.
-- Keep the pin compact, but make every represented creature visible in its
-- tooltip so players know the location is shared rather than incomplete.
local function AddSharedSpawnLine(tooltip, sharedspawns, primary)
  if not sharedspawns then return end

  local names = {}
  for name in pairs(sharedspawns) do
    if name and name ~= primary then
      table.insert(names, name)
    end
  end
  if table.getn(names) == 0 then return end

  table.sort(names)
  tooltip:AddLine("Shared with: " .. table.concat(names, ", "), .7, .7, .7, true)
end

-- ---- the tooltip of a pin
local function AddConfiguredClickModifier(text, tooltip)
  if pfQuest_config["continentClickThrough"] == "1" and tooltip == WorldMapTooltip then
    text = string.gsub(text, "<Shift>%-Click", "<Ctrl>%-<Shift>%-Click")
    text = string.gsub(text, "Remove Nodes", "Hide Nodes")
    text = string.gsub(text, "<Alt>%-Click", "<Ctrl>%-<Alt>%-Click")
    text = string.gsub(text, "Alt%-Click", "Ctrl%-Alt%-Click")
    text = string.gsub(text, "^Click", "<Ctrl>%-Click")
  end
  return text
end

local function AddWorldMapHideHint(tooltip)
  if pfQuest_config["continentClickThrough"] == "1" and tooltip == WorldMapTooltip then
    tooltip:AddLine(pfQuest_Loc["<Ctrl>-<Shift>-Click To Hide Nodes"], .6, .6, .6)
  end
end

-- (units and objects share their numbers: an object's pin has nothing to do with the unit of that number)
local function HasLoot(pin)
  return pin.spawnid and pin.spawntype == pfQuest_Loc["Unit"] and pfQuestLoot and pfQuestLoot.HasDrops and pfQuestLoot.ShowPinned
    and pfQuestLoot.HasDrops(pin.spawnid)
end

pfMap.NodeEnter = function()
  if not this or not this.node then return end
  pfMap:BeginNodeTooltip(this)

  -- an item that starts a quest: where it drops instead of a level
  local item
  for _, meta in pairs(this.node) do
    if meta.QTYPE == "ITEM_START" then item = meta break end
  end

  local tooltip = this.worldmap and WorldMapTooltip or GameTooltip
  tooltip:SetOwner(this, "ANCHOR_LEFT")
  this.spawn = this.spawn or UNKNOWN
  tooltip:SetText(this.spawn..(pfQuest_config.showids == "1" and " |cffcccccc("..this.spawnid..")|r" or ""), .3, 1, .8)
  if not item then tooltip:AddDoubleLine(pfQuest_Loc["Level"] .. ":", (this.level or UNKNOWN), .8,.8,.8, 1,1,1) end
  tooltip:AddDoubleLine(pfQuest_Loc["Type"] .. ":", (this.spawntype or UNKNOWN), .8,.8,.8, 1,1,1)
  AddRankLine(tooltip, this.spawnid, this.spawntype)
  AddSharedSpawnLine(tooltip, this.sharedspawns, this.spawn)

  if item then
    tooltip:AddLine(" ")
    tooltip:AddLine("Drops from:", .8,.8,.8)
    local sources = pfDatabase:GetItemSources(item.spawnid)
    local count = table.getn(sources)
    for i = 1, math.min(count, 5) do
      local source = sources[i]
      tooltip:AddLine("  " .. source.name .. " (" .. source.level .. ") - " .. source.chance .. "%", 1,1,1)
    end
    if count > 5 then tooltip:AddLine("  (+" .. (count - 5) .. " more)", .7,.7,.7) end
    tooltip:AddLine(" ")
  else
    tooltip:AddDoubleLine(pfQuest_Loc["Respawn"] .. ":", (this.respawn or UNKNOWN), .8,.8,.8, 1,1,1)
  end

  for title, meta in pairs(this.node) do
    pfMap:ShowTooltip(meta, tooltip)
  end

  if pfQuest_config["tooltiphelp"] == "1" then
    local mark = pfQuest_Loc["Use <Shift>-Click To Mark Quest As Done"]
    local text, shifttext = pfQuest_Loc["Use <Shift>-Click To Remove Nodes"], nil

    if item then
      text = mark
      shifttext = tooltip == GameTooltip and pfQuest_Loc["Hold <Ctrl> To Hide Minimap Nodes"]
    elseif this.cluster then
      text = pfQuest_Loc["Hold <Ctrl> To Hide Cluster"]
    elseif tooltip == GameTooltip then
      shifttext = string.gsub(this.questid and this.texture and this.layer < 5 and mark or text, "^Use ", "")
      text = pfQuest_Loc["Hold <Ctrl> To Hide Minimap Nodes"]
    elseif not this.texture then
      text = pfQuest_Loc["Click Node To Change Color"]
    elseif this.questid and this.texture and this.layer < 5 then
      text = mark
    end

    text = string.gsub(text, "^Use ", "")
    tooltip:AddLine(AddConfiguredClickModifier(text, tooltip), .6, .6, .6)
    if shifttext then tooltip:AddLine(shifttext, .6, .6, .6) end
    AddWorldMapHideHint(tooltip)

    if not item and HasLoot(this) then
      tooltip:AddLine(AddConfiguredClickModifier(pfQuest_Loc["Alt-Click To Show Item Drops"] or "Alt-Click To Show Item Drops", tooltip), .6, .6, .6)
    end

    tooltip:Show()
  end

  pfMap.highlight = pfQuest_config["mouseover"] == "1" and this.title
end

local originalNodeClick = pfMap.NodeClick
pfMap.NodeClick = function()
  if pfQuestLoot then
    pfQuestLoot.lastClickTrace = "map alt=" .. tostring(IsAltKeyDown()) .. " spawn=" .. tostring(this and this.spawnid)
  end
  if IsAltKeyDown() and this.spawnid then
    if HasLoot(this) then
      local ok, err = pcall(pfQuestLoot.ShowPinned, this)
      if not ok then
        DEFAULT_CHAT_FRAME:AddMessage("|cffff0000[UpsiQuest]|r ShowPinned error: " .. tostring(err))
      end
      return
    end
  end

  if originalNodeClick then originalNodeClick() end
end

-- Minimap pins are recycled.  A recycled pin can keep the core click handler
-- that was installed before the Turtle wrapper, which makes Alt-click work on
-- the world map but not on that minimap pin.  Wrap the pin's current handler
-- after every minimap update and retain it for ordinary clicks.
local function MinimapLootNodeClick()
  local altClick = IsAltKeyDown() or this.lootPanelAltMouseDown
  if pfQuestLoot then
    pfQuestLoot.lastClickTrace = "pin alt=" .. tostring(altClick) .. " spawn=" .. tostring(this.spawnid)
    pfQuestLoot.lastClickedNode = this
  end
  this.lootPanelAltMouseDown = nil
  if altClick and this.spawnid then
    if HasLoot(this) then
      local ok, err = pcall(pfQuestLoot.ShowPinned, this)
      if not ok then
        DEFAULT_CHAT_FRAME:AddMessage("|cffff0000[UpsiQuest]|r ShowPinned error: " .. tostring(err))
      end
      return
    end
  end

  if this.lootPanelOriginalClick then
    this.lootPanelOriginalClick()
  end
end

local originalUpdateNode = pfMap.UpdateNode
pfMap.UpdateNode = function(self, frame, node, color, obj, distance)
  originalUpdateNode(self, frame, node, color, obj, distance)

  -- Older clients bind node clicks directly to the pin frame, so wrap every
  -- spawn pin rather than relying on the map-level click callback.
  if frame.spawnid and frame:GetScript("OnClick") ~= MinimapLootNodeClick then
    frame.lootPanelOriginalClick = frame:GetScript("OnClick")
    frame:SetScript("OnClick", MinimapLootNodeClick)
    frame:SetScript("OnMouseDown", function()
      this.lootPanelAltMouseDown = IsAltKeyDown() and true or nil
    end)
  end
end

local function RebindUnitResultTooltips()
  local unitTab = pfBrowser and pfBrowser.tabs and pfBrowser.tabs["units"]
  if not unitTab or not unitTab.buttons then return end

  for _, button in pairs(unitTab.buttons) do
    if not button.rankTooltipHooked then
      local originalOnEnter = button:GetScript("OnEnter")
      button:SetScript("OnEnter", function()
        if originalOnEnter then originalOnEnter() end
        AddRankLine(GameTooltip, this.id, pfQuest_Loc["Unit"])
        GameTooltip:Show()
      end)
      button.rankTooltipHooked = true
    end
  end
end

local rankTooltipRebind = CreateFrame("Frame")
rankTooltipRebind:Hide()
rankTooltipRebind:SetScript("OnUpdate", function()
  this.delay = (this.delay or 0) - arg1
  if this.delay <= 0 then
    this:Hide()
    RebindUnitResultTooltips()
  end
end)

if pfBrowser and pfBrowser.input then
  local previous = pfBrowser.input:GetScript("OnTextChanged")
  pfBrowser.input:SetScript("OnTextChanged", function()
    if previous then previous() end
    rankTooltipRebind.delay = 0.7
    rankTooltipRebind:Show()
  end)
end
