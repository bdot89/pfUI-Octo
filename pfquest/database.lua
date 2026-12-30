if pfQuestOctoSkip then return end -- pfUI Octo: the standalone pfQuest is loaded
local pfQuestCompat = pfQuestCompat -- pfUI Octo: kept even if the global goes
-- multi api compat
local compat = pfQuestCompat

-- Performance: cache frequently-used globals
local pairs, ipairs, next = pairs, ipairs, next
local strfind, strlower, strlen = strfind, strlower, strlen
local format = string.format
local min, max, abs = math.min, math.max, math.abs
local strbyte = string.byte
local floor, ceil = floor or math.floor, ceil or math.ceil
local band = bit.band
local getn, insert, concat = table.getn, table.insert, table.concat
local tonumber, type = tonumber, type
local unpack = unpack
local GetTime = GetTime
local UnitLevel, UnitRace, UnitClass = UnitLevel, UnitRace, UnitClass
local UnitFactionGroup, UnitName, UnitSex = UnitFactionGroup, UnitName, UnitSex

-- Ensure pfQuestConfig.path exists (fallback if config.lua failed to set it)
if not pfQuestConfig then
  pfQuestConfig = CreateFrame("Frame", "pfQuestConfig", UIParent)
  pfQuestConfig:Hide()
end
if not pfQuestConfig.path then
  pfQuestConfig.path = "Interface\\AddOns\\pfQuest"
end

-- the data come packed (db\pack.lua): Pack finds names and walks through them, items[id] and the others make a record
-- when it is asked for
local Pack = pfQuestPack
local items, units, objects, quests = pfDB["items"]["data"], pfDB["units"]["data"], pfDB["objects"]["data"], pfDB["quests"]["data"]
local zones, refloot, areatrigger = pfDB["zones"]["data"], pfDB["refloot"]["data"], pfDB["areatrigger"]["data"]
local itemreq = pfDB["quests-itemreq"]["data"]
local professions = pfDB["professions"]["enUS"]
pfDB["professions"]["loc"] = professions
pfDB.locales = { ["enUS"] = "English" }

pfDatabase = { icons = {} }

-- The place of a cluster pin: the spot with the most others less than 5 away. at = x and y of every spot, one after the
-- other. (24 Dec 2026: only the spots in the squares around are looked at. Each was compared with every other one, which
-- took half a second for a cloth donation; the answer is the same.)
local cache, cache_count, CLUSTER_CACHE_MAX = {}, 0, 200
local function getcluster(at, name)
  local size = getn(at)
  local key = name .. ":" .. size
  local known = cache[key]
  if not known then
    -- evict cache if too large
    if cache_count >= CLUSTER_CACHE_MAX then cache, cache_count = {}, 0 end
    local squares = {}
    for i = 1, size, 2 do
      local square = floor(at[i] / 5) * 1000 + floor(at[i + 1] / 5)
      local list = squares[square]
      if not list then list = {} squares[square] = list end
      insert(list, i)
    end
    local best, most = 1, 0
    for i = 1, size, 2 do
      local x, y, near = at[i], at[i + 1], 0
      local xmin, xmax, ymin, ymax = x - 5, x + 5, y - 5, y + 5
      local square = floor(x / 5) * 1000 + floor(y / 5)
      for column = square - 1000, square + 1000, 1000 do
        for cell = column - 1, column + 1 do
          local list = squares[cell]
          if list then
            for n = 1, getn(list) do
              local other = list[n]
              local ox, oy = at[other], at[other + 1]
              if ox > xmin and ox < xmax and oy > ymin and oy < ymax then near = near + 1 end
            end
          end
        end
      end
      if near > most then best, most = i, near end
    end
    known = { at[best] + 0.001, at[best + 1] + 0.001, size / 2 }
    cache[key] = known
    cache_count = cache_count + 1
  end
  return known[1], known[2], known[3]
end

-- The Levenshtein distance of two texts as far as it is below the limit ("limit" = that or more). Based on
-- https://gist.github.com/Badgerati/3261142; only the cells near the diagonal are worked out: further off than the limit
-- nothing can get below it.
local above, row = {}, {}
local function lev(str1, str2, limit)
  if str1 == str2 then return 0 end
  local len1, len2, wide = strlen(str1), strlen(str2), ceil(limit) - 1
  if abs(len1 - len2) >= limit then return limit end
  for j = 0, wide + 1 do above[j] = j end
  for i = 1, len1 do
    local from, to = max(i - wide, 1), min(i + wide, len2)
    local byte, best = strbyte(str1, i), limit
    row[from - 1] = from == 1 and i or limit
    for j = from, to do
      local cost = above[j - 1]
      if byte ~= strbyte(str2, j) then cost = cost + 1 end
      if above[j] + 1 < cost then cost = above[j] + 1 end
      if row[j - 1] + 1 < cost then cost = row[j - 1] + 1 end
      row[j] = cost
      if cost < best then best = cost end
    end
    row[to + 1] = limit
    if best >= limit then return limit end
    above, row = row, above
  end
  return min(above[len2], limit)
end

-- track all previous meta selections on login
pfDatabase.tracking = CreateFrame("Frame", "pfDatabaseMetaTracking", UIParent)
pfDatabase.tracking:RegisterEvent("PLAYER_ENTERING_WORLD")
pfDatabase.tracking:SetScript("OnEvent", function()
  -- break on empty config
  if not pfQuest_track then
    return
  end

  -- enable all tracked
  for name, data in pairs(pfQuest_track) do
    pfDatabase:SearchMetaRelation(data[1], data[2])
  end

  -- remove events
  this:UnregisterAllEvents()
end)

-- track questitems to maintain object requirements
pfDatabase.itemlist = CreateFrame("Frame", "pfDatabaseQuestItemTracker", UIParent)
pfDatabase.itemlist.update = 0
pfDatabase.itemlist.db = {}
pfDatabase.itemlist.db_tmp = {}
pfDatabase.itemlist.registry = {}

-- the names of everything in the bags and worn
local function ReadBags(db)
  for bag = 4, 0, -1 do
    for slot = 1, GetContainerNumSlots(bag) do
      local link = GetContainerItemLink(bag, slot)
      local _, _, parse = strfind((link or ""), "(%d+):")
      if parse then
        local item = GetItemInfo(parse)
        if item then
          db[item] = true
        end
      end
    end
  end

  for i = 1, 19 do
    local link = GetInventoryItemLink("player", i)
    if link then
      local _, _, link = strfind(link, "(item:%d+:%d+:%d+:%d+)")
      local item = GetItemInfo(link)
      if item then
        db[item] = true
      end
    end
  end
end

pfDatabase.TrackQuestItemDependency = function(self, item, qid)
  -- (24 Dec 2026) the bags are read while a quest waits for something in them, not at every change of a bag: the first
  -- one reads them now, SearchQuestID asks right away
  if not next(self.itemlist.registry) then
    self.itemlist.db = {}
    ReadBags(self.itemlist.db)
  end
  self.itemlist.registry[item] = qid
  -- only set the deadline if a scan isn't already pending
  if not self.itemlist.pending then
    self.itemlist.update = GetTime() + 0.5
    self.itemlist.pending = true
    self.itemlist:Show()
  end
end

pfDatabase.itemlist:Hide()
pfDatabase.itemlist:RegisterEvent("BAG_UPDATE")
pfDatabase.itemlist:SetScript("OnEvent", function()
  -- only set the deadline on the first event in a burst
  if not this.pending and next(this.registry) then
    this.update = GetTime() + 0.5
    this.pending = true
    this:Show()
  end
end)

pfDatabase.itemlist:SetScript("OnUpdate", function()
  if GetTime() < this.update then
    return
  end

  -- clear pending flag so the next BAG_UPDATE burst can schedule a new scan
  this.pending = false

  -- remove obsolete registry entries
  for item, qid in pairs(this.registry) do
    if not pfQuest.questlog[qid] then
      this.registry[item] = nil
    end
  end

  -- swap db and db_tmp: db_tmp becomes the new db, old db becomes previous
  local previous = this.db
  this.db = this.db_tmp
  this.db_tmp = previous

  -- clear the new db in-place (avoids table allocation)
  for k in pairs(this.db) do
    this.db[k] = nil
  end

  ReadBags(this.db)

  -- find new items
  for item in pairs(this.db) do
    if not previous[item] and this.registry[item] then
      pfQuest.questlog[this.registry[item]] = nil
      pfQuest:UpdateQuestlog()
    end
  end

  -- find removed items
  for item in pairs(previous) do
    if not this.db[item] and this.registry[item] then
      pfQuest.questlog[this.registry[item]] = nil
      pfQuest:UpdateQuestlog()
    end
  end

  this:Hide()
end)

-- (others ask for it: the data are there, in the only language they come in)
pfDatabase.localized = true
-- which quests have their pins on the map, and how those look (SearchQuests)
pfDatabase.lastQuestGiversSet = {}

-- Reusable parse_obj table (cleared and reused each SearchQuestID call)
local parse_obj = { ["U"] = {}, ["O"] = {}, ["I"] = {} }
local function clear_parse_obj()
  for k in pairs(parse_obj["U"]) do
    parse_obj["U"][k] = nil
  end
  for k in pairs(parse_obj["O"]) do
    parse_obj["O"][k] = nil
  end
  for k in pairs(parse_obj["I"]) do
    parse_obj["I"][k] = nil
  end
end

-- factionMap for GetRaceMaskByID (avoid recreation per call)
local factionMap = { ["A"] = 77, ["H"] = 178, ["AH"] = 255, ["HA"] = 255 }

local bitraces = {
  [1] = "Human",
  [2] = "Orc",
  [4] = "Dwarf",
  [8] = "NightElf",
  [16] = "Scourge",
  [32] = "Tauren",
  [64] = "Gnome",
  [128] = "Troll",
}

-- append with playable races by expansion
if pfQuestCompat.client > 11200 then
  bitraces[512] = "BloodElf"
  bitraces[1024] = "Draenei"
end

-- make it public for extensions
pfDB.bitraces = bitraces

local bitclasses = {
  [1] = "WARRIOR",
  [2] = "PALADIN",
  [4] = "HUNTER",
  [8] = "ROGUE",
  [16] = "PRIEST",
  [32] = "DEATHKNIGHT",
  [64] = "SHAMAN",
  [128] = "MAGE",
  [256] = "WARLOCK",
  [1024] = "DRUID",
}

-- make it public for extensions
pfDB.bitclasses = bitclasses

function pfDatabase:IsFriendly(id)
  local _, fac = Pack.About("units", id)
  local side = UnitFactionGroup("player")
  side = side == "Horde" and "H" or side == "Alliance" and "A"
  return fac and side and strfind(fac, side) and true or false
end

-- Who drops, holds or gives an item, by name: { { name, level, chance }, ... }, the best chance first
function pfDatabase:GetItemSources(id)
  local item, list, known = items[id], {}, {}
  local function Add(kind, source, chance)
    local name = pfDB[kind]["loc"][source]
    if not name then return end
    if not known[name] then
      known[name] = { name = name, level = kind == "objects" and "Object" or Pack.About("units", source) or "?", chance = chance }
      insert(list, known[name])
    elseif chance > known[name].chance then
      known[name].chance = chance
    end
  end
  local function AddAll(from, chance)
    for source, own in pairs(from and from["U"] or {}) do Add("units", source, chance or own) end
    for source, own in pairs(from and from["O"] or {}) do Add("objects", source, chance or own) end
  end
  AddAll(item)
  for ref, chance in pairs(item and item["R"] or {}) do AddAll(refloot[ref], chance) end
  table.sort(list, function(a, b)
    if a.chance ~= b.chance then return a.chance > b.chance end
    return a.name < b.name
  end)
  return list
end

-- What a pin asks you to do: the text for its kind and what goes into it
local SAYS = {
  ["NPC_START"] = { "Speak with |cff33ffcc%s|r to obtain |cffffcc00[!]|cff33ffcc %s|r", "spawn", "quest" },
  ["OBJECT_START"] = { "Interact with |cff33ffcc%s|r to obtain |cffffcc00[!]|cff33ffcc %s|r", "spawn", "quest" },
  ["ITEM_START"] = { "Loot |cff33ffcc[%s]|r%s to obtain |cff66ff66[!]|cff33ffcc %s|r", "spawn", "from", "quest" },
  ["NPC_END"] = { "Speak with |cff33ffcc%s|r to complete |cffffcc00[?]|cff33ffcc %s|r", "spawn", "quest" },
  ["OBJECT_END"] = { "Interact with |cff33ffcc%s|r to complete |cffffcc00[?]|cff33ffcc %s|r", "spawn", "quest" },
  ["UNIT_OBJECTIVE"] = { "Kill |cff33ffcc%s|r", "spawn" },
  ["UNIT_OBJECTIVE_ITEMREQ"] = { "Use |cff33ffcc%s|r on |cff33ffcc%s|r", "itemreq", "spawn" },
  ["OBJECT_OBJECTIVE"] = { "Interact with |cff33ffcc%s|r", "spawn" },
  ["OBJECT_OBJECTIVE_ITEMREQ"] = { "Use |cff33ffcc%s|r at |cff33ffcc%s|r", "itemreq", "spawn" },
  ["ITEM_OBJECTIVE_LOOT"] = { "Loot |cff33ffcc[%s]|r from |cff33ffcc%s|r", "item", "spawn" },
  ["ITEM_OBJECTIVE_USE"] = { "Loot and/or Use |cff33ffcc[%s]|r from |cff33ffcc%s|r", "item", "spawn" },
  ["AREATRIGGER_OBJECTIVE"] = { "Explore |cff33ffcc%s|r", "spawn" },
  ["ZONE_OBJECTIVE"] = { "Use Quest Item at |cff33ffcc%s|r", "spawn" },
}

-- (only the arrow asks, for the pin it points at: the text is not kept with every pin)
function pfDatabase:BuildQuestDescription(meta)
  local says = meta.title and meta.quest and SAYS[meta.QTYPE or ""]
  if not says then return end
  local text, words = pfQuest_Loc[says[1]], {}
  for i = 2, getn(says) do
    local word = meta[says[i]]
    -- (a pin holds a list of its items)
    if type(word) == "table" then word = word[1] end
    words[i - 1] = word or UNKNOWN
  end
  if meta.QTYPE == "UNIT_OBJECTIVE" then
    local talk = pfDB.quests.talkObjectives[meta.questid]
    if talk and talk[meta.spawnid] or pfDatabase:IsFriendly(meta.spawnid) then
      text = pfQuest_Loc["Talk to |cff33ffcc%s|r"]
    end
  elseif meta.QTYPE == "ITEM_START" then
    -- the three best places to get it from
    local from = pfDatabase:GetItemSources(meta.spawnid)
    local count = getn(from)
    for i = 1, count do from[i] = from[i].name end
    words[2] = count > 0 and " from |cff33ffcc" .. concat(from, ", ", 1, min(count, 3))
      .. (count > 3 and " (+" .. (count - 3) .. " more)" or "") .. "|r" or ""
  end
  return format(text, words[1], words[2], words[3])
end

-- ShowExtendedTooltip
-- Draws quest informations into a tooltip
local MAX_TOOLTIP_DESCRIPTION = 500
local function GetTooltipDescription(text)
  local formatted = pfDatabase:FormatQuestText(text)
  if strlen(formatted) <= MAX_TOOLTIP_DESCRIPTION then
    return formatted
  end

  -- Extended descriptions are useful context, but a few custom quests contain
  -- several full paragraphs. Keep tooltips readable without hiding objectives.
  -- (UpsiUI: translated first, a cut text has no translation)
  return (pfUI and pfUI.lang and pfUI.lang.Cut or strsub)(formatted, MAX_TOOLTIP_DESCRIPTION) .. "..."
end

function pfDatabase:ShowExtendedTooltip(id, tooltip, parent, anchor, offx, offy)
  local tooltip = tooltip or GameTooltip
  local parent = parent or this
  local anchor = anchor or "ANCHOR_LEFT"

  tooltip:SetOwner(parent, anchor, offx, offy)

  local locales = pfDB["quests"]["loc"][id]
  local data = pfDB["quests"]["data"][id]

  if locales then
    tooltip:SetText((locales["T"] or UNKNOWN), 0.3, 1, 0.8)
    tooltip:AddLine(" ")
  else
    tooltip:SetText(UNKNOWN, 0.3, 1, 0.8)
  end

  if data then
    -- scan for active quests
    local queststate = pfQuest_history[id] and 2 or 0
    queststate = pfQuest.questlog[id] and 1 or queststate

    if queststate == 0 then
      tooltip:AddLine(pfQuest_Loc["You don't have this quest."] .. "\n\n", 1, 0.5, 0.5)
    elseif queststate == 1 then
      tooltip:AddLine(pfQuest_Loc["You are on this quest."] .. "\n\n", 1, 1, 0.5)
    elseif queststate == 2 then
      tooltip:AddLine(pfQuest_Loc["You already did this quest."] .. "\n\n", 0.5, 1, 0.5)
    end

    -- quest start
    if data["start"] then
      for key, db in pairs({ ["U"] = "units", ["O"] = "objects", ["I"] = "items" }) do
        if data["start"][key] then
          local entries = ""
          for _, id in pairs(data["start"][key]) do
            entries = entries .. (entries == "" and "" or ", ") .. (pfDB[db]["loc"][id] or UNKNOWN)
          end

          tooltip:AddDoubleLine(pfQuest_Loc["Quest Start"] .. ":", entries, 1, 1, 1, 1, 1, 0.8)
        end
      end
    end

    -- quest end
    if data["end"] then
      for key, db in pairs({ ["U"] = "units", ["O"] = "objects" }) do
        if data["end"][key] then
          local entries = ""
          for _, id in ipairs(data["end"][key]) do
            entries = entries .. (entries == "" and "" or ", ") .. (pfDB[db]["loc"][id] or UNKNOWN)
          end

          tooltip:AddDoubleLine(pfQuest_Loc["Quest End"] .. ":", entries, 1, 1, 1, 1, 1, 0.8)
        end
      end
    end
  end

  if locales then
    -- obectives
    if locales["O"] and locales["O"] ~= "" then
      tooltip:AddLine(" ")
      tooltip:AddLine(pfDatabase:FormatQuestText(locales["O"]), 1, 1, 1, true)
    end

    -- details
    if locales["D"] and locales["D"] ~= "" then
      tooltip:AddLine(" ")
      tooltip:AddLine(GetTooltipDescription(locales["D"]), 0.6, 0.6, 0.6, true)
    end
  end

  -- add levels
  if data then
    if data["lvl"] or data["min"] then
      tooltip:AddLine(" ")
    end
    if data["lvl"] then
      local questlevel = tonumber(data["lvl"])
      local color = pfQuestCompat.GetDifficultyColor(questlevel)
      tooltip:AddLine("|cffffffff" .. pfQuest_Loc["Quest Level"] .. ": |r" .. questlevel, color.r, color.g, color.b)
    end
    if data["min"] then
      local questlevel = tonumber(data["min"])
      local color = pfQuestCompat.GetDifficultyColor(questlevel)
      tooltip:AddLine("|cffffffff" .. pfQuest_Loc["Required Level"] .. ": |r" .. questlevel, color.r, color.g, color.b)
    end
  end

  tooltip:Show()
end

-- GetPlayerSkill
-- Returns false if the player doesn't have the required skill, or their rank if they do
function pfDatabase:GetPlayerSkill(skill)
  if not professions[skill] then
    return false
  end

  for i = 0, GetNumSkillLines() do
    local skillName, _, _, skillRank = GetSkillLineInfo(i)
    if skillName == professions[skill] then
      return skillRank
    end
  end

  return false
end

-- GetBitByRace
-- Returns bit of the current race
function pfDatabase:GetBitByRace(model)
  -- Turtle WoW's High Elf client token is not part of the original 1.12
  -- race list.  It uses the same bit as the Turtle database's High Elf
  -- quest entries (512); without this, High-Elf-only starter quests are
  -- treated as unavailable and their map pins are filtered out.
  if model == "HighElf" or model == "High Elf" then
    return 512
  end
  if model == "Goblin" then
    return 256
  end

  -- scan for regular bitmasks
  for bit, v in pairs(bitraces) do
    if model == v then
      return bit
    end
  end

  -- return alliance/horde racemask as fallback for unknown races
  return UnitFactionGroup("player") == "Alliance" and 77 or 178
end

-- GetBitByClass
-- Returns bit of the current class
function pfDatabase:GetBitByClass(class)
  for bit, v in pairs(bitclasses) do
    if class == v then
      return bit
    end
  end
end

-- GetHexDifficultyColor
-- Returns a string with the difficulty color of the given level
function pfDatabase:GetHexDifficultyColor(level, force)
  if force and UnitLevel("player") < level then
    return "|cffff5555"
  else
    local c = pfQuestCompat.GetDifficultyColor(level)
    return string.format("|cff%02x%02x%02x", c.r * 255, c.g * 255, c.b * 255)
  end
end

-- GetRaceMaskByID
-- The races a quest is for; without any of its own, the side of whoever starts it
function pfDatabase:GetRaceMaskByID(id, db)
  local quest = db == "quests" and quests[id]
  local mask = quest and quest["race"] or 0
  if mask == 0 and quest and quest["start"] then
    for _, kind in ipairs({ "units", "objects" }) do
      for _, starter in ipairs(quest["start"][kind == "units" and "U" or "O"] or {}) do
        local _, fac = Pack.About(kind, starter)
        mask = factionMap[fac or ""] or mask
      end
    end
  end
  return mask
end

-- GetIDByName
-- Finds every id with this name: exactly, with partial = "LOWER" whatever the capitals, with true every name it is a
-- part of. server = only what /db scan found on this server. Returns { [id] = name }
function pfDatabase:GetIDByName(name, db, partial, server)
  if not pfDB[db] then
    return nil
  end
  local ret = {}
  if not name then return ret end

  if partial then
    local lname = strlower(name)
    for id, found in pairs(Pack.Search(db, lname)) do
      if partial == true or strlower(found) == lname then ret[id] = found end
    end
  else
    for _, id in ipairs(Pack.Ids(db, name) or {}) do ret[id] = name end
  end

  if server then
    for id in pairs(ret) do
      if not pfQuest_server[db] or not pfQuest_server[db][id] then ret[id] = nil end
    end
  end
  return ret
end

-- GetBestMap
-- Scans a map table for all spawns
-- Returns the map with most spawns
function pfDatabase:GetBestMap(maps)
  local bestmap, bestscore = nil, 0

  -- calculate best map results
  for map, count in pairs(maps or {}) do
    local preferOutdoor = count == bestscore and pfMap and pfMap.IsZoneMapID
      and pfMap:IsZoneMapID(map) and (not bestmap or not pfMap:IsZoneMapID(bestmap))
    if count > bestscore or (count == 0 and bestscore == 0) or preferOutdoor then
      bestscore = count
      bestmap = map
    end
  end

  return bestmap or nil, bestscore or nil
end

-- SearchAreaTriggerID
-- Scans for all mobs with a specified ID
-- Adds map nodes for each and returns its map table
function pfDatabase:SearchAreaTriggerID(id, meta, maps, prio)
  if not areatrigger[id] or not areatrigger[id]["coords"] then
    return maps
  end

  local maps = maps or {}
  local prio = prio or 1

  for _, data in pairs(areatrigger[id]["coords"]) do
    local x, y, zone = unpack(data)

    if zone and zone > 0 then
      -- add all gathered data
      meta = meta or {}
      meta["spawn"] = pfQuest_Loc["Exploration Mark"]
      meta["spawnid"] = id
      meta["item"] = nil

      meta["title"] = meta["quest"] or meta["item"] or meta["spawn"]
      meta["zone"] = zone
      meta["x"] = x
      meta["y"] = y

      meta["level"] = pfQuest_Loc["N/A"]
      meta["spawntype"] = pfQuest_Loc["Trigger"]
      meta["respawn"] = pfQuest_Loc["N/A"]

      maps[zone] = maps[zone] and maps[zone] + prio or prio
      pfMap:AddNode(meta)
    end
  end

  return maps
end

-- A pin at every place of a unit or object. All the pins that say the same share one table (24 Dec 2026: a quest with
-- 200 wolves kept 200 copies), one for each respawn time.
local function AddPlaces(coords, meta, maps, prio)
  local shared = {}
  for _, data in ipairs(coords) do
    local zone, respawn = data[3], data[4] or 0

    if zone > 0 then
      meta["x"], meta["y"], meta["zone"] = data[1], data[2], zone
      -- Summoned creatures can have a location without a respawn timer.
      if not shared[respawn] then
        meta["respawn"] = respawn > 0 and SecondsToTime(respawn) or pfQuest_Loc["N/A"]
      end

      maps[zone] = (maps[zone] or 0) + prio
      shared[respawn] = pfMap:AddNode(meta, shared[respawn]) or shared[respawn]
    end
  end
  return maps
end

-- SearchMobID
-- Scans for all mobs with a specified ID
-- Adds map nodes for each and returns its map table
function pfDatabase:SearchMobID(id, meta, maps, prio)
  local unit = units[id]
  if not unit then
    return maps
  end

  meta = meta or {}
  meta["spawn"] = pfDB.units.loc[id]
  meta["spawnid"] = id
  meta["title"] = meta["quest"] or meta["item"] or meta["spawn"]
  meta["spawntype"] = pfQuest_Loc["Unit"]
  -- (put back afterwards: an object after it shows no level of its own)
  local level = meta["level"]
  meta["level"] = unit["lvl"] or UNKNOWN
  maps = AddPlaces(unit["coords"], meta, maps or {}, prio or 1)
  meta["level"] = level
  return maps
end

-- Search MetaRelation
-- Scans for all entries within the specified meta name
-- Adds map nodes for each and returns its map table
-- query = { relation-name, relation-min, relation-max }
local alias = {
  ["flightmaster"] = "flight",
  ["taxi"] = "flight",
  ["flights"] = "flight",
  ["raremobs"] = "rares",
}

local skill = {
  ["herbs"] = true,
  ["mines"] = true,
  ["rares"] = true,
  ["chests"] = true,
}
pfDatabase.metaSkillRelations = skill
pfDatabase.metaAutoSkills = pfDatabase.metaAutoSkills or { mines = 186, herbs = 182 }

function pfDatabase:SearchMetaRelation(query, meta, show)
  local maps = {}

  -- abort on invalid queries
  if not query.name then
    return
  end

  -- convert track name aliases
  local track = alias[query.name] or query.name

  if pfDB["meta"] and pfDB["meta"][track] then
    -- check which faction should be searched
    local faction = query.faction and string.lower(query.faction)
      or (UnitFactionGroup("player") and string.lower(UnitFactionGroup("player")))
    faction = faction == "horde" and "H" or faction == "alliance" and "A" or ""

    -- iterate over all tracking entries
    for entry, value in pairs(pfDB["meta"][track]) do
      if skill[track] and tonumber(query.min) and tonumber(value) < tonumber(query.min) then
        -- required skill is lower than the queried one
      elseif skill[track] and tonumber(query.max) and tonumber(value) > tonumber(query.max) then
        -- required skill is lower than the queried one
      elseif not skill[track] and not string.find(value, faction) then
        -- faction is different from the queried one
      else
        local prev_icon = meta.icon
        local prev_level = meta.level
        local object = pfDB["objects"]["loc"][math.abs(entry)]
        local unit = pfDB["units"]["loc"][entry]

        -- set node as tracking result
        meta.tracking = true
        local skillCaption = pfDatabase.metaSkillCaptions and pfDatabase.metaSkillCaptions[track]
        if skillCaption then
          meta.level = string.format("%s [%s]", value, skillCaption)
        end

        -- handle custom tracking icons
        if pfQuest_config.trackingicons == "0" then
          meta.icon = nil
        elseif entry < 0 and object and pfDatabase.icons[object] then
          meta.icon = pfDatabase.icons[object]
        elseif entry > 0 and unit and pfDatabase.icons[unit] then
          meta.icon = pfDatabase.icons[unit]
        end

        -- set custom fade range for skill-trackables
        if meta.icon and skill[track] then
          meta.fade_range = 85
        elseif meta.icon then
          meta.fade_range = 10
        else
          meta.fade_range = nil
        end

        if entry < 0 then
          pfDatabase:SearchObjectID(math.abs(entry), meta, maps)
        else
          pfDatabase:SearchMobID(entry, meta, maps)
        end

        -- reset meta table
        meta.icon = prev_icon
        meta.level = prev_level
        meta.tracking = false
      end
    end
  end

  return maps
end

-- Search TrackMeta
-- Scans for all entries within the specified list
-- Adds map nodes for each, saves it to the persistent
-- tracking variable per character and returns a map table
function pfDatabase:TrackMeta(list, state)
  local list = alias[list] and alias[list] or list
  local identifier = "TRACK_" .. string.upper(list)

  local meta = {
    ["addon"] = identifier,
    ["icon"] = (pfDatabase.metaTrackingIcons and pfDatabase.metaTrackingIcons[list])
      or (pfQuestConfig.path .. "\\img\\tracking\\" .. list),
  }

  local query = {
    name = list,
  }

  local maps = nil

  -- hide previous tracks
  pfQuest_track[list] = nil
  pfMap:DeleteNode(identifier)
  pfMap:UpdateNodes()

  -- break here if nothing should be tracked
  if not state then
    return
  end

  -- add extended state values to query
  -- this is used for min/max values
  if type(state) == "table" then
    for k, v in pairs(state) do
      query[k] = v
    end
  end

  -- save and perform the actual meta tracking
  pfQuest_track[list] = { query, meta }
  local maps = pfDatabase:SearchMetaRelation(query, meta)

  -- remove invalid results
  if not maps then
    pfQuest_track[list] = nil
  end

  -- return map results
  return maps
end

-- SearchMob
-- Scans for all mobs with a specified name
-- Adds map nodes for each and returns its map table
function pfDatabase:SearchMob(mob, meta, partial)
  local maps = {}

  for id in pairs(pfDatabase:GetIDByName(mob, "units", partial)) do
    if units[id] and units[id]["coords"] then
      maps = pfDatabase:SearchMobID(id, meta, maps)
    end
  end

  return maps
end

-- SearchZoneID
-- Scans for all zones with a specific ID
-- Add nodes to the center of that location
function pfDatabase:SearchZoneID(id, meta, maps, prio)
  if not zones[id] then
    return maps
  end

  local maps = maps or {}
  local prio = prio or 1

  local zone, width, height, x, y, ex, ey = unpack(zones[id])

  if zone > 0 then
    maps[zone] = maps[zone] and maps[zone] + prio or prio

    meta = meta or {}
    meta["spawn"] = pfDB.zones.loc[id] or UNKNOWN
    meta["spawnid"] = id

    meta["title"] = meta["quest"] or meta["item"] or meta["spawn"]
    meta["zone"] = zone
    meta["level"] = "N/A"
    meta["spawntype"] = pfQuest_Loc["Area/Zone"]
    meta["respawn"] = "N/A"
    meta["x"] = x
    meta["y"] = y

    pfMap:AddNode(meta)
    return maps
  end

  return maps
end

function pfDatabase:SearchObjectSkill(id)
  if not id or not tonumber(id) then
    return
  end
  local skill, caption = nil, nil

  if pfDB["meta"]["herbs"][-id] then
    skill = pfDB["meta"]["herbs"][-id]
    caption = pfQuest_Loc["Herbalism"]
  elseif pfDB["meta"]["mines"][-id] then
    skill = pfDB["meta"]["mines"][-id]
    caption = pfQuest_Loc["Mining"]
  end

  return skill, caption
end

-- Scans for all objects with a specified ID
-- Adds map nodes for each and returns its map table
function pfDatabase:SearchObjectID(id, meta, maps, prio)
  local object = objects[id]
  if not object then
    return maps
  end

  local skill, caption = pfDatabase:SearchObjectSkill(id)
  meta = meta or {}
  meta["spawn"] = pfDB.objects.loc[id]
  meta["spawnid"] = id
  meta["title"] = meta["quest"] or meta["item"] or meta["spawn"]
  meta["spawntype"] = pfQuest_Loc["Object"]
  local level = meta["level"]
  if skill then meta["level"] = format("%s [%s]", skill, caption) end
  maps = AddPlaces(object["coords"], meta, maps or {}, prio or 1)
  meta["level"] = level
  return maps
end

-- SearchObject
-- Scans for all objects with a specified name
-- Adds map nodes for each and returns its map table
function pfDatabase:SearchObject(obj, meta, partial)
  local maps = {}

  for id in pairs(pfDatabase:GetIDByName(obj, "objects", partial)) do
    if objects[id] and objects[id]["coords"] then
      maps = pfDatabase:SearchObjectID(id, meta, maps)
    end
  end

  return maps
end

-- SearchItemID
-- Scans for all items with a specified ID
-- Adds map nodes for each drop and vendor
-- Returns its map table
function pfDatabase:SearchItemID(id, meta, maps, allowedTypes)
  if not items[id] then
    return maps
  end

  local maps = maps or {}
  local meta = meta or {}

  meta["itemid"] = id
  meta["item"] = pfDB.items.loc[id]

  local minChance = tonumber(pfQuest_config.mindropchance)
  if not minChance then
    minChance = 0
  end

  -- search unit drops
  if items[id]["U"] and ((not allowedTypes) or allowedTypes["U"]) then
    for unit, chance in pairs(items[id]["U"]) do
      if chance >= minChance then
        meta["texture"] = nil
        meta["droprate"] = chance
        meta["sellcount"] = nil
        maps = pfDatabase:SearchMobID(unit, meta, maps)
      end
    end
  end

  -- search object loot (veins, chests, ..)
  if items[id]["O"] and ((not allowedTypes) or allowedTypes["O"]) then
    for object, chance in pairs(items[id]["O"]) do
      if chance >= minChance and chance > 0 then
        meta["texture"] = nil
        meta["droprate"] = chance
        meta["sellcount"] = nil
        maps = pfDatabase:SearchObjectID(object, meta, maps)
      end
    end
  end

  -- search reference loot (objects, creatures)
  if items[id]["R"] then
    for ref, chance in pairs(items[id]["R"]) do
      if chance >= minChance and refloot[ref] then
        -- ref creatures
        if refloot[ref]["U"] and ((not allowedTypes) or allowedTypes["U"]) then
          for unit in pairs(refloot[ref]["U"]) do
            meta["texture"] = nil
            meta["droprate"] = chance
            meta["sellcount"] = nil
            maps = pfDatabase:SearchMobID(unit, meta, maps)
          end
        end

        -- ref objects
        if refloot[ref]["O"] and ((not allowedTypes) or allowedTypes["O"]) then
          for object in pairs(refloot[ref]["O"]) do
            meta["texture"] = nil
            meta["droprate"] = chance
            meta["sellcount"] = nil
            maps = pfDatabase:SearchObjectID(object, meta, maps)
          end
        end
      end
    end
  end

  -- search vendor goods
  if items[id]["V"] and ((not allowedTypes) or allowedTypes["V"]) then
    for unit, chance in pairs(items[id]["V"]) do
      meta["texture"] = pfQuestConfig.path .. "\\img\\icon_vendor"
      meta["droprate"] = nil
      meta["sellcount"] = chance
      maps = pfDatabase:SearchMobID(unit, meta, maps)
    end
  end

  return maps
end

-- SearchItem
-- Scans for all items with a specified name
-- Adds map nodes for each drop and vendor
-- Returns its map table
function pfDatabase:SearchItem(item, meta, partial)
  local maps = {}
  local bestmap, bestscore = nil, 0

  for id in pairs(pfDatabase:GetIDByName(item, "items", partial)) do
    maps = pfDatabase:SearchItemID(id, meta, maps)
  end

  return maps
end

-- SearchVendor
-- Scans for all items with a specified name
-- Adds map nodes for each vendor
-- Returns its map table
function pfDatabase:SearchVendor(item, meta, partial)
  local maps = {}
  local meta = meta or {}
  local bestmap, bestscore = nil, 0

  for id in pairs(pfDatabase:GetIDByName(item, "items", partial)) do
    meta["itemid"] = id
    meta["item"] = pfDB.items.loc[id]

    -- search vendor goods
    if items[id] and items[id]["V"] then
      for unit, chance in pairs(items[id]["V"]) do
        meta["texture"] = pfQuestConfig.path .. "\\img\\icon_vendor"
        meta["droprate"] = nil
        meta["sellcount"] = chance
        maps = pfDatabase:SearchMobID(unit, meta, maps)
      end
    end
  end

  return maps
end

-- ---- items that start a quest
-- the grey level: a quest this low gives nothing any more
function pfDatabase:GetGrayLevel(level)
  if level <= 5 then return 0 end
  if level <= 49 then return level - floor(level / 10) - 5 end
  if level == 50 then return 40 end
  if level <= 59 then return level - floor(level / 5) - 1 end
  return level - 9
end

-- How the pin of a quest giver looks: its icon, its colour and what it lies on. (One table each for all pins: the map
-- takes another table for a changed pin.)
local BLACK, RED, WHITE, BLUE = { 0, 0, 0 }, { 1, 0.6, 0.6 }, { 1, 1, 1 }, { 0.2, 0.8, 1 }
local OFFER, OFFER_PLAIN = pfQuestConfig.path .. "\\img\\available_c", pfQuestConfig.path .. "\\img\\available"
local LOOK = {
  now = { OFFER, BLACK, 3 },
  later = { OFFER_PLAIN, RED, 2 },
  grey = { OFFER_PLAIN, WHITE, 2 },
  event = { OFFER_PLAIN, BLUE, 2 },
  item = { OFFER_PLAIN, nil, 4 },
}
local function GiverLook(level, lvl, min, event, again)
  if event or again then return LOOK.event end
  if lvl and lvl + 10 < level then return LOOK.grey end
  if min and min > level then return LOOK.later end
  return LOOK.now
end
local function ItemLook(level, lvl, min, event, again)
  if again then return LOOK.event end
  if min and min > level then return LOOK.later end
  if lvl and lvl <= pfDatabase:GetGrayLevel(level) then return LOOK.grey end
  if event then return LOOK.event end
  return LOOK.item
end

-- Where a quest item comes from: the unit or object that has it and stands in the most places
local function BestSource(item)
  local kind, id, most = nil, nil, 0
  local function Ask(which, from)
    for source in pairs(from or {}) do
      local count = Pack.Count(which, source)
      if count > most or count == most and count > 0 and which == kind and source < id then
        kind, id, most = which, source, count
      end
    end
  end
  Ask("units", item["U"])
  Ask("objects", item["O"])
  for ref in pairs(item["R"] or {}) do
    if refloot[ref] then
      Ask("units", refloot[ref]["U"])
      Ask("objects", refloot[ref]["O"])
    end
  end
  return kind and pfDB[kind]["data"][id]
end

-- One pin in every zone it is found in. (Who drops it and how often is looked up when the mouse is on the pin.)
local function AddItemStart(id, item, meta, maps, look)
  local source = items[item] and BestSource(items[item])
  if not source then return maps end
  local quest, level = quests[id], UnitLevel("player")
  look = look or ItemLook(level, quest["lvl"], quest["min"], quest["event"], pfDB.quests.repeatable[id])
  local name = pfDB["items"]["loc"][item]
  local pin = {
    addon = meta["addon"], quest = meta["quest"], questid = id, title = meta["quest"] or name or UNKNOWN,
    QTYPE = "ITEM_START", texture = look[1], vertex = look[2], layer = look[3],
    spawn = name or UNKNOWN, spawnid = item, item = name, spawntype = "Item Drop",
    level = pfQuest_Loc["N/A"], respawn = pfQuest_Loc["N/A"], qlvl = quest["lvl"], qmin = quest["min"],
  }
  local seen, same = {}, nil
  maps = maps or {}
  for _, data in ipairs(source["coords"]) do
    local zone = data[3]
    if zone > 0 and not seen[zone] then
      seen[zone] = true
      pin.x, pin.y, pin.zone = data[1], data[2], zone
      maps[zone] = (maps[zone] or 0) + 1
      same = pfMap:AddNode(pin, same) or same
    end
  end
  return maps
end

-- What the quest log asks for and the database has not (OctoWoW adds and changes quests all the time, 24 Dec 2026):
-- "Snowball slain: 0/1" names the creature, "Linen Cloth: 2/3" the item. Those are put with the quest's objectives, so a
-- quest nobody has written down yet has its places on the map as well; only who takes it back is not known.
local function WithLogLine(obj, mine, ids, others)
  if not next(ids) and not next(others or ids) then return obj, mine end
  for kind, list in pairs(obj or {}) do
    if kind == "IR" then return obj, mine end
    for _, id in pairs(list) do
      if kind == "O" and others and others[id] or kind == (others and "U" or "I") and ids[id] then return obj, mine end
    end
  end
  if not mine then
    local own = {}
    for kind, list in pairs(obj or {}) do own[kind] = list end
    obj, mine = own, {}
  end
  local function Add(kind, from)
    if not next(from or {}) then return end
    if not mine[kind] then
      mine[kind] = {}
      for _, id in pairs(obj[kind] or {}) do insert(mine[kind], id) end
      obj[kind] = mine[kind]
    end
    for id in pairs(from) do insert(obj[kind], id) end
  end
  Add(others and "U" or "I", ids)
  Add("O", others)
  return obj, mine
end
local function Unknown(qlogid)
  if not qlogid then return end
  local title, level = compat.GetQuestLogTitle(qlogid)
  return title and { title = title, lvl = level, min = level }
end

-- SearchQuestID
-- Scans for all quests with a specified ID
-- Adds map nodes for each objective and involved units
-- Returns its map table
function pfDatabase:SearchQuestID(id, meta, maps)
  local record = quests[id] or Unknown(meta and meta["qlogid"])
  if not record then
    return
  end
  local maps = maps or {}
  local meta = meta or {}

  meta["questid"] = id
  meta["quest"] = pfDB.quests.loc[id] and pfDB.quests.loc[id].T or record.title
  meta["qlvl"] = record["lvl"]
  meta["qmin"] = record["min"]

  -- the map notes this quest's places for the cluster pins while this list is there
  if meta.quest then pfMap.unifiedcache[meta.quest] = {} end

  if pfQuest_config["currentquestgivers"] == "1" then
    -- search quest-starter
    if record["start"] and not meta["qlogid"] then
      -- units
      if record["start"]["U"] then
        for _, unit in pairs(record["start"]["U"]) do
          meta = meta or {}
          meta["QTYPE"] = "NPC_START"
          meta["layer"] = meta["layer"] or 4
          meta["texture"] = pfQuestConfig.path .. "\\img\\available_c"
          maps = pfDatabase:SearchMobID(unit, meta, maps, 0)
        end
      end

      -- objects
      if record["start"]["O"] then
        for _, object in pairs(record["start"]["O"]) do
          meta = meta or {}
          meta["QTYPE"] = "OBJECT_START"
          meta["texture"] = pfQuestConfig.path .. "\\img\\available_c"
          maps = pfDatabase:SearchObjectID(object, meta, maps, 0)
        end
      end
    end

    -- search quest-ender
    if record["end"] then
      -- compute complete state once, outside both ender loops
      local ender_texture
      if meta["qlogid"] then
        -- A quest-log slot can briefly have no objective rows while the game
        -- reindexes it after a turn-in, so do not infer completion from the
        -- live objective count alone. Static quests with no objective table
        -- are genuine talk/report quests and are ready as soon as accepted.
        local _, _, _, _, _, complete = compat.GetQuestLogTitle(meta["qlogid"])
        local ready = complete == true or complete == 1 or (not record["obj"]
          and not (pfDB.quests.requireClientCompletion and pfDB.quests.requireClientCompletion[id]))
        ender_texture = ready and pfQuestConfig.path .. "\\img\\complete_c"
          or pfQuestConfig.path .. "\\img\\complete"
      else
        ender_texture = pfQuestConfig.path .. "\\img\\complete_c"
      end

      -- units
      if record["end"]["U"] then
        for _, unit in pairs(record["end"]["U"]) do
          meta["texture"] = ender_texture
          meta["QTYPE"] = "NPC_END"
          maps = pfDatabase:SearchMobID(unit, meta, maps, 0)
        end
      end

      -- objects
      if record["end"]["O"] then
        for _, object in pairs(record["end"]["O"]) do
          meta["texture"] = ender_texture
          meta["QTYPE"] = "OBJECT_END"
          maps = pfDatabase:SearchObjectID(object, meta, maps, 0)
        end
      end
    end
  end

  -- the items that start it
  if pfQuest_config["currentquestgivers"] == "1" and not meta["qlogid"] and record["start"] then
    for _, item in pairs(record["start"]["I"] or {}) do
      maps = AddItemStart(id, item, meta, maps)
    end
  end

  -- Clear and reuse the module-level parse_obj table
  clear_parse_obj()

  local obj, mine = record["obj"]

  -- If QuestLogID is given, scan and add all finished objectives to blacklist
  if meta["qlogid"] then
    local objectives = GetNumQuestLeaderBoards(meta["qlogid"])
    local _, _, _, _, _, complete = compat.GetQuestLogTitle(meta["qlogid"])
    if complete then
      if meta.quest then pfMap.unifiedcache[meta.quest] = nil end
      return maps
    end

    if objectives then
      for i = 1, objectives, 1 do
        local text, type, done = GetQuestLogLeaderBoard(i, meta["qlogid"])

        local talk = pfDB.quests.talkObjectives and pfDB.quests.talkObjectives[id]
        for unitID, row in pairs(talk or {}) do
          if row == i then parse_obj.U[unitID] = done and "DONE" or "PROG" end
        end

        -- spawn data
        if type == "monster" then
          local i, j, monsterName, objNum, objNeeded = strfind(text, pfUI.api.SanitizePattern(QUEST_MONSTERS_KILLED))
          local monsters, things = pfDatabase:GetIDByName(monsterName, "units"), pfDatabase:GetIDByName(monsterName, "objects")
          if not talk then obj, mine = WithLogLine(obj, mine, monsters, things) end
          for id in pairs(monsters) do
            parse_obj["U"][id] = (objNum + 0 >= objNeeded + 0 or done) and "DONE" or "PROG"
          end

          for id in pairs(things) do
            parse_obj["O"][id] = (objNum + 0 >= objNeeded + 0 or done) and "DONE" or "PROG"
          end
        end

        -- item data
        if type == "item" then
          local i, j, itemName, objNum, objNeeded = strfind(text, pfUI.api.SanitizePattern(QUEST_OBJECTS_FOUND))
          local found = pfDatabase:GetIDByName(itemName, "items")
          obj, mine = WithLogLine(obj, mine, found)
          for id in pairs(found) do
            parse_obj["I"][id] = (objNum + 0 >= objNeeded + 0 or done) and "DONE" or "PROG"
          end
        end
      end
    end
  end

  -- search quest-objectives
  if obj then
    local skip_objects
    local skip_creatures

    -- item requirements
    if obj["IR"] then
      local requirement

      for _, item in pairs(obj["IR"]) do
        if itemreq[item] then
          requirement = pfDB["items"]["loc"][item] or UNKNOWN

          for object, spell in pairs(itemreq[item]) do
            if object < 0 then
              -- gameobject
              meta["texture"] = nil
              meta["layer"] = 2
              meta["QTYPE"] = "OBJECT_OBJECTIVE_ITEMREQ"
              meta.itemreq = requirement

              skip_objects = skip_objects or {}
              skip_objects[math.abs(object)] = true

              pfDatabase:TrackQuestItemDependency(requirement, id)
              if pfDatabase.itemlist.db[requirement] then
                maps = pfDatabase:SearchObjectID(math.abs(object), meta, maps)
              end
            elseif object > 0 then
              -- creature
              meta["texture"] = nil
              meta["layer"] = 2
              meta["QTYPE"] = "UNIT_OBJECTIVE_ITEMREQ"
              meta.itemreq = requirement

              skip_creatures = skip_creatures or {}
              skip_creatures[math.abs(object)] = true

              pfDatabase:TrackQuestItemDependency(requirement, id)
              if pfDatabase.itemlist.db[requirement] then
                maps = pfDatabase:SearchMobID(math.abs(object), meta, maps)
              end
            end
          end
        end
      end
    end

    -- units
    if obj["U"] then
      for _, unit in pairs(obj["U"]) do
        if not parse_obj["U"][unit] or parse_obj["U"][unit] ~= "DONE" then
          if not skip_creatures or not skip_creatures[unit] then
            meta = meta or {}
            meta["texture"] = nil
            meta["QTYPE"] = "UNIT_OBJECTIVE"
            maps = pfDatabase:SearchMobID(unit, meta, maps)
          end
        end
      end
    end

    -- objects
    if obj["O"] then
      for _, object in pairs(obj["O"]) do
        if not parse_obj["O"][object] or parse_obj["O"][object] ~= "DONE" then
          if not skip_objects or not skip_objects[object] then
            meta = meta or {}
            meta["texture"] = nil
            meta["layer"] = 2
            meta["QTYPE"] = "OBJECT_OBJECTIVE"
            maps = pfDatabase:SearchObjectID(object, meta, maps)
          end
        end
      end
    end

    -- items
    if obj["I"] then
      for _, item in pairs(obj["I"]) do
        if not parse_obj["I"][item] or parse_obj["I"][item] ~= "DONE" then
          meta = meta or {}
          meta["texture"] = nil
          meta["layer"] = 2
          if parse_obj["I"][item] then
            meta["QTYPE"] = "ITEM_OBJECTIVE_LOOT"
          else
            meta["QTYPE"] = "ITEM_OBJECTIVE_USE"
          end
          maps = pfDatabase:SearchItemID(item, meta, maps)
        end
      end
    end

    -- areatrigger
    if obj["A"] then
      for _, areatrigger in pairs(obj["A"]) do
        meta = meta or {}
        meta["texture"] = nil
        meta["layer"] = 2
        meta["QTYPE"] = "AREATRIGGER_OBJECTIVE"
        maps = pfDatabase:SearchAreaTriggerID(areatrigger, meta, maps)
      end
    end

    -- zones
    if obj["Z"] then
      for _, zone in pairs(obj["Z"]) do
        meta = meta or {}
        meta["texture"] = nil
        meta["layer"] = 2
        meta["QTYPE"] = "ZONE_OBJECTIVE"
        maps = pfDatabase:SearchZoneID(zone, meta, maps)
      end
    end
  end

  -- prepare unified quest location markers
  local addon = meta["addon"] or "PFDB"
  local quest = meta.quest
  if quest and pfMap.nodes[addon] and pfMap.unifiedcache[quest] then
    for map in pairs(pfMap.nodes[addon]) do
      if pfMap.unifiedcache[quest][map] then
        for hash, data in pairs(pfMap.unifiedcache[quest][map]) do
          meta = data.meta
          meta["title"] = meta["quest"]
          meta["cluster"] = true
          meta["zone"] = map

          local icon = pfQuest_config["clustermono"] == "1" and "_mono" or ""

          if meta.item then
            meta["x"], meta["y"], meta["priority"] = getcluster(data.coords, meta["quest"] .. hash .. map)
            meta["texture"] = pfQuestConfig.path .. "\\img\\cluster_item" .. icon
            pfMap:AddNode(meta)
          elseif meta.spawntype and meta.spawntype == pfQuest_Loc["Unit"] and meta.spawn and not meta.itemreq then
            meta["x"], meta["y"], meta["priority"] = getcluster(data.coords, meta["quest"] .. hash .. map)
            meta["texture"] = pfQuestConfig.path .. "\\img\\cluster_mob" .. icon
            pfMap:AddNode(meta)
          else
            meta["x"], meta["y"], meta["priority"] = getcluster(data.coords, meta["quest"] .. hash .. map)
            meta["texture"] = pfQuestConfig.path .. "\\img\\cluster_misc" .. icon
            pfMap:AddNode(meta)
          end
        end
      end
    end
  end
  -- (the clusters are on the map now, their coordinates are not needed any more)
  if quest then pfMap.unifiedcache[quest] = nil end

  return maps
end

-- SearchQuest
-- Scans for all quests with a specified name
-- Adds map nodes for each objective and involved unit
-- Returns its map table
function pfDatabase:SearchQuest(quest, meta, partial)
  local maps = {}

  for id in pairs(pfDatabase:GetIDByName(quest, "quests", partial)) do
    maps = pfDatabase:SearchQuestID(id, meta, maps)
  end

  return maps
end

-- ---- which quests somebody offers you (24 Dec 2026: Pack says it for whole groups of quests with the same level,
-- races, classes ..., so the 6,700 quests take about as long as a few hundred)

-- Optional introductions stop being offered while their destination is
-- active or completed. Abandonment restores them when no completion is saved.
local INTRODUCES = { [2981] = 2975 }
function pfDatabase:QuestChangesBreadcrumbAvailability(id)
  id = tonumber(id)
  for _, destination in pairs(INTRODUCES) do
    if destination == id then return true end
  end
  return false
end

-- Retain old quest records for lookup/history, but do not advertise offers
-- confirmed absent from the current server.
local NOT_OFFERED = { [6221] = true }

-- the settings that hide quests by name
local HIDES = {
  { "hideChickenQuests", "CLUCK!" },
  { "hideDonationQuests", "A Donation of Wool", "A Donation of Silk", "A Donation of Mageweave", "A Donation of Runecloth", "Additional Runecloth" },
  { "hideFelwoodFlowers", "Corrupted Windblossom", "Corrupted Whipper Root", "Corrupted Songflower", "Corrupted Night Dragon" },
  { "hidePvPQuests", "Warsong", "Arathi", "Alterac", "Battleground", "Call to Skirmish" },
}
local hiddenby = {}
local function HiddenBy(id)
  if hiddenby[id] == nil then
    hiddenby[id] = false
    local title = Pack.Name("quests", id)
    for _, words in ipairs(HIDES) do
      for i = 2, getn(words) do
        if strfind(title, words[i], 1, true) and not strfind(title, "Alteraci Shilling", 1, true) then hiddenby[id] = words[1] end
      end
    end
  end
  return hiddenby[id]
end

-- Who you are and what the settings ask for, read once for each search
local me = { skills = {} }
local COLORS = { gray = 1, green = 2, yellow = 3, orange = 4, red = 5 }
local function ReadPlayer()
  local _, race = UnitRace("player")
  local _, class = UnitClass("player")
  me.level, me.race, me.class = UnitLevel("player"), pfDatabase:GetBitByRace(race), pfDatabase:GetBitByClass(class)
  for skill in pairs(me.skills) do me.skills[skill] = nil end
  for i = 0, GetNumSkillLines() do
    local name, _, _, rank = GetSkillLineInfo(i)
    if name then me.skills[name] = rank end
  end
  local config = pfQuest_config
  local range = config["questpinlevelrange"] or "off"
  -- "all" was the original default while this filter was being introduced.
  me.anylevel = range == "off" or range == "all"
  me.color, me.higher = COLORS[range], config["questpinleveldirection"] == "higher"
  me.max = me.level + (config["showhighlevel"] == "1" and 3 or 0)
  me.low = config["showlowlevel"] == "0" and me.level - 4
  me.events, me.repeats = config["showfestival"] ~= "0", config["showrepeatable"] == "1"
end

-- the client's own quest colours rather than hard-coded level offsets
local function QuestColor(level)
  local color = pfQuestCompat.GetDifficultyColor(level)
  if color.r > .9 then return color.g < .15 and 5 or color.g < .9 and 4 or 3 end
  return color.g > color.r and 2 or 1
end

local function ForMe(race, class)
  return (not race or band(race, me.race) == me.race) and (not class or band(class, me.class) == me.class)
end

local function Wanted(lvl, min, skill, event, again, need, rank)
  if again and not me.repeats or event and not me.events then return false end
  if need or skill then
    local have = me.skills[professions[need or skill] or ""]
    if not have or have < (rank or 1) then return false end
  end
  if me.anylevel then
    if min and min > me.max then return false end
  elseif lvl and me.color then
    local color = QuestColor(lvl)
    if me.higher and color < me.color or not me.higher and color > me.color then return false end
  end
  -- This remains authoritative even while an optional Level Range is active.
  return not (lvl and me.low and lvl < me.low)
end

local function Offered(id, asks, again)
  local log, done = pfQuest.questlog, pfQuest_history
  -- (a repeatable quest is offered again after a prior turn-in)
  if log[id] or NOT_OFFERED[id] or done[id] and not again then return false end
  local to = INTRODUCES[id]
  if to and (log[to] or done[to]) then return false end
  if asks and not Pack.Open(id, done, log) then return false end
  local setting = HiddenBy(id)
  return not setting or pfQuest_config[setting] ~= "1"
end

-- somebody of your side has to take it, or somebody without a side
local function HasEnder(id)
  local enders = quests[id]["end"]
  if not enders or not enders["U"] then return true end
  for _, unit in pairs(enders["U"]) do
    local known, fac = Pack.About("units", unit)
    if known ~= false and not fac or pfDatabase:IsFriendly(unit) then return true end
  end
  return false
end

-- the pins of one quest giver
local function AddGiver(id, look, meta, maps)
  local quest = quests[id]
  meta["quest"], meta["questid"] = Pack.Name("quests", id), id
  meta["qlvl"], meta["qmin"] = quest["lvl"], quest["min"]
  meta["texture"], meta["vertex"], meta["layer"] = look[1], look[2], look[3]
  local side = UnitFactionGroup("player")
  side = side == "Horde" and "H" or side == "Alliance" and "A" or "GM"
  for which, kind in pairs({ U = "units", O = "objects" }) do
    for _, giver in pairs(quest["start"] and quest["start"][which] or {}) do
      local known, fac = Pack.About(kind, giver)
      if known ~= false and (not fac or strfind(fac, side)) then
        meta["QTYPE"] = kind == "units" and "NPC_START" or "OBJECT_START"
        if kind == "units" then maps = pfDatabase:SearchMobID(giver, meta, maps)
        else maps = pfDatabase:SearchObjectID(giver, meta, maps) end
      end
    end
  end
  return maps
end

-- Puts the pins of the quests in the log back that went with others of the same name
function pfDatabase:RestoreActive(title, except)
  local tracking = tonumber(pfQuest_config["trackingmethod"])
  if tracking == 3 or tracking == 4 then return end
  for id, active in pairs(pfQuest.questlog) do
    if id ~= except and active.qlogid and (active.title == title or type(id) == "number" and Pack.Name("quests", id) == title)
      and (tracking ~= 2 or IsQuestWatched(active.qlogid)) then
      self:SearchQuestID(id, { ["addon"] = "PFQUEST", ["qlogid"] = active.qlogid })
    end
  end
end

-- SearchQuests
-- Scans for available quests and adds/removes their pins. Only what changed since the last time is touched:
-- lastQuestGiversSet[id] = how its pins look (-id: the item that starts it), givertitles[id] = its name, giverplaces[id] =
-- the map's list of its places (another list there: the pins went with a quest of the same name). Must be cleared
-- whenever pfMap.nodes["PFQUEST"] is wiped (ResetAll).
local givertitles, giverplaces = {}, {}
function pfDatabase:SearchQuests(meta, maps)
  maps, meta = maps or {}, meta or {}
  local addon, shown, now = meta["addon"] or "PFDB", self.lastQuestGiversSet, {}
  local mine, index = addon == "PFQUEST", pfMap.titleIndex
  ReadPlayer()
  Pack.EachQuest(ForMe, Wanted, function(id, asks, lvl, min, event, again)
    if Offered(id, asks, again) then now[id] = GiverLook(me.level, lvl, min, event, again) end
  end)
  Pack.EachItemStart(function(id, lvl, min, race, class, skill, event, again, need, rank)
    if ForMe(race, class) and Wanted(lvl, min, skill, event, again, need, rank) and Offered(id, true, again) and HasEnder(id) then
      now[-id] = ItemLook(me.level, lvl, min, event, again)
    end
  end)

  -- (/db quests shows them on their own: those that are there already stay as they are)
  local gone
  if mine then
    for key in pairs(shown) do
      if not now[key] then
        local title = givertitles[key]
        shown[key], givertitles[key], giverplaces[key] = nil, nil, nil
        -- (a quest you just took has its own pins by now)
        if title and not pfQuest.questlog[abs(key)] then
          pfMap:DeleteNode(addon, title)
          gone = gone or {}
          gone[title] = true
        end
      end
    end
  end

  for key, look in pairs(now) do
    local id = abs(key)
    local same = shown[key] == look and (not mine or giverplaces[key] == (index[addon] and index[addon][givertitles[key]]))
    if not same and (mine or not shown[key]) then
      meta["quest"] = Pack.Name("quests", id)
      if key > 0 then
        maps = AddGiver(id, look, meta, maps)
      else
        for _, item in pairs(quests[id]["start"]["I"]) do maps = AddItemStart(id, item, meta, maps, look) end
      end
      if mine then
        shown[key], givertitles[key] = look, meta["quest"]
        giverplaces[key] = index[addon] and index[addon][meta["quest"]]
      end
    end
  end

  for title in pairs(gone or {}) do self:RestoreActive(title) end
  return maps
end

-- the pins of this quest are gone: did others of the same name go with them?
function pfDatabase:SharesPins(title, except)
  for key, own in pairs(givertitles) do
    if own == title and abs(key) ~= except and self.lastQuestGiversSet[key] then return true end
  end
  return false
end

-- AddCustomIcon
-- Helper function to add custom tracking node icons
--   id: negative for objects, positive for units
--   img: path to the image that is appended to root
--   root: optional, default: "Interface\\AddOns\\pfQuest"
function pfDatabase:AddCustomIcon(id, img, root)
  if not id or not img then
    return
  end

  root = root and root .. "\\" or pfQuestConfig.path .. "\\"

  local object = pfDB["objects"]["loc"][math.abs(id)]
  local unit = pfDB["units"]["loc"][math.abs(id)]

  if id < 0 and object then
    pfDatabase.icons[object] = root .. img
  elseif id > 0 and unit then
    pfDatabase.icons[unit] = root .. img
  end
end

function pfDatabase:FormatQuestText(questText)
  questText = string.gsub(questText, "$[Nn]", UnitName("player"))
  questText = string.gsub(questText, "$[Cc]", strlower(UnitClass("player")))
  questText = string.gsub(questText, "$[Rr]", strlower(UnitRace("player")))
  questText = string.gsub(questText, "$[Bb]", "\n")
  -- UnitSex("player") returns 2 for male and 3 for female
  -- that's why there is an unused capture group around the $[Gg]
  questText = string.gsub(questText, "($[Gg])([^:]+):([^;]+);", "%" .. UnitSex("player"))
  -- (UpsiUI, 30 Dec 2026) its translation is read when this line is drawn
  if pfUI and pfUI.lang then pfUI.lang.shown = questText end
  return questText
end

-- Remember collapsed quest-log headers before a legacy selection fallback.
-- Selecting a hidden row expands its category on 1.12 clients, and the native
-- UI leaves that category open after the selection is restored.
local function CaptureCollapsedQuestHeaders()
  if not CollapseQuestHeader then return nil end

  local collapsed = {}
  local total = GetNumQuestLogEntries()
  for index = 1, total do
    local title, _, _, isHeader, isCollapsed = compat.GetQuestLogTitle(index)
    if title and isHeader and (isCollapsed == true or isCollapsed == 1) then
      collapsed[title] = true
    end
  end
  return collapsed
end

local function RestoreCollapsedQuestHeaders(collapsed)
  if not collapsed or not CollapseQuestHeader then return end

  -- Work upward: collapsing a header changes the rows after it, but not the
  -- indices of headers above it.
  for index = GetNumQuestLogEntries(), 1, -1 do
    local title, _, _, isHeader, isCollapsed = compat.GetQuestLogTitle(index)
    if title and isHeader and collapsed[title] and not (isCollapsed == true or isCollapsed == 1) then
      CollapseQuestHeader(index)
    end
  end
end

-- GetQuestIDs
-- Try to guess the quest ID based on the questlog ID
-- Returns possible quest IDs
function pfDatabase:GetQuestIDs(qid, preserveQuestLogSelection)
  local title, level, _, header = compat.GetQuestLogTitle(qid)
  if header or not title then
    return
  end

  -- Some enhanced 1.12 clients expose GetQuestLinkForLogIndex instead of
  -- GetQuestLink. Both provide the exact ID without selecting the quest-log
  -- row, which avoids a visible hitch on same-name quest chains. Custom
  -- servers can expose an internal ID that differs from the canonical ID in
  -- the database, so only trust it when its title also matches.
  local getQuestLink = GetQuestLink or GetQuestLinkForLogIndex
  if getQuestLink then
    local ok, questLink = pcall(getQuestLink, qid)
    if ok and questLink then
      local _, _, id = strfind(questLink, "|c.*|Hquest:([%d]+):([-]?[%d]+)|h%[(.*)%]|h|r")
      if id then
        id = tonumber(id)
        if quests[id] and pfDB.quests.loc[id].T == title then
          return { [1] = id }
        end
      end
    end
  end

  -- Most quests have a unique localized title. Resolve those directly before
  -- touching the selected quest-log entry. On some heavily hooked 1.12
  -- clients, SelectQuestLogEntry during login/quest acceptance can crash the
  -- native client instead of returning a Lua error. The selection fallback is
  -- only needed when multiple database quests share the same title.
  pfQuest_questcache = pfQuest_questcache or {}
  local titleKey = "title-v2:" .. title .. ":" .. (level or "")
  if pfQuest_questcache[titleKey] and pfQuest_questcache[titleKey][1] then
    return pfQuest_questcache[titleKey]
  end

  local titleCandidates = Pack.Ids("quests", title)
  local exactID = titleCandidates and titleCandidates[1]
  local exactCount = titleCandidates and table.getn(titleCandidates) or 0

  if exactCount == 1 then
    pfQuest_questcache[titleKey] = { exactID }
    return pfQuest_questcache[titleKey]
  end

  -- Background quest-log scans must not select a hidden quest row while the
  -- Quest Log is visible. On legacy 1.12 clients that selection expands the
  -- row's collapsed category. Reuse the active quest mapping when possible;
  -- otherwise let the caller keep its title fallback until a non-UI scan can
  -- resolve the ambiguous title safely.
  if preserveQuestLogSelection then
    local existingID
    for id, data in pairs(pfQuest.questlog or {}) do
      if type(id) == "number" and data and data.title == title then
        if data.qlogid == qid then
          return { [1] = id }
        elseif existingID and existingID ~= id then
          existingID = nil
          break
        else
          existingID = id
        end
      end
    end
    if existingID then return { [1] = existingID } end
    return
  end

  local oldID = GetQuestLogSelection()
  local collapsedHeaders = CaptureCollapsedQuestHeaders()
  SelectQuestLogEntry(qid)
  local text, objective = GetQuestLogQuestText()
  SelectQuestLogEntry(oldID)
  RestoreCollapsedQuestHeaders(collapsedHeaders)
  -- Version this key when resolver rules change so stale same-title matches
  -- do not keep bypassing the improved live-objective disambiguation.
  local identifier = "objective-v4:" .. title .. ":" .. (level or "") .. ":" .. (objective or "") .. ":" .. (text or "")

  -- always make sure the quest-cache exists
  pfQuest_questcache = pfQuest_questcache or {}

  if pfQuest_questcache[identifier] and pfQuest_questcache[identifier][1] then
    return pfQuest_questcache[identifier]
  end

  local _, race = UnitRace("player")
  local prace = pfDatabase:GetBitByRace(race)
  local _, class = UnitClass("player")
  local pclass = pfDatabase:GetBitByClass(class)

  local best = 0
  local results = {}

  -- Several quest chains reuse both title and level (The Defias Brotherhood
  -- is a prominent example).  The description fallback can tie on Turtle's
  -- altered text, so collect actual item objectives from the quest log and
  -- use them as a definitive stage discriminator below.
  local objectiveItems = {}
  local objectiveUnits = {}
  local boardCount = GetNumQuestLeaderBoards(qid) or 0
  for board = 1, boardCount do
    local boardText, boardType = GetQuestLogLeaderBoard(board, qid)
    if boardType == "item" and boardText then
      local _, _, itemName = strfind(boardText, "^(.-):")
      if itemName then
        for itemId in pairs(pfDatabase:GetIDByName(itemName, "items")) do
          objectiveItems[itemId] = true
        end
      end
    elseif boardType == "monster" and boardText then
      local _, _, unitName = strfind(boardText, "^(.-):")
      if unitName then
        for unitId in pairs(pfDatabase:GetIDByName(unitName, "units")) do
          objectiveUnits[unitId] = true
        end
      end
    end
  end

  local tcount = titleCandidates and table.getn(titleCandidates) or 0

  -- no title was found, run levenshtein on titles
  if tcount == 0 and title then
    local tlen = string.len(title)
    local tscore, tbest, ttitle = nil, math.min(tlen / 2, 5), nil
    Pack.Each("quests", function(id, name)
      tscore = lev(name, title, tbest)
      if tscore < tbest and Pack.Ids("quests", name) then
        tbest = tscore
        ttitle = name
      end
    end)

    if not ttitle then
      -- flag quest as unknown and return
      pfQuest_questcache[identifier] = { title }
      return pfQuest_questcache[identifier]
    else
      -- set title to best result
      title = ttitle
      titleCandidates = Pack.Ids("quests", title)
      tcount = titleCandidates and table.getn(titleCandidates) or 0
    end
  end

  for _, id in pairs(titleCandidates or {}) do
    local data = pfDB["quests"]["loc"][id]
    local score = 0

    if quests[id] and data and data.T and data.T == title then
      -- low score for same name
      score = 1

      -- check level and set score
      if quests[id]["lvl"] == level then
        score = score + 8
      end

      -- check race and set score
      if quests[id]["race"] and (bit.band(quests[id]["race"], prace) == prace) then
        score = score + 8
      end

      -- check class and set score
      if quests[id]["class"] and (bit.band(quests[id]["class"], pclass) == pclass) then
        score = score + 8
      end

      -- if multiple quests share the same name, use levenshtein algorithm,
      -- to compare quest text distances in order to estimate the best quest id
      if tcount > 1 then
        -- check objective and calculate score
        score = score + max(24 - lev(pfDatabase:FormatQuestText(data["O"] or ""), objective or "", 24), 0)

        -- check description and calculate score
        score = score + max(24 - lev(pfDatabase:FormatQuestText(data["D"] or ""), text or "", 24), 0)

        -- A matching live item objective distinguishes same-name stages even
        -- when their title, level, and Turtle quest text are otherwise equal.
        if quests[id]["obj"] and quests[id]["obj"]["I"] then
          for _, itemId in pairs(quests[id]["obj"]["I"]) do
            if objectiveItems[itemId] then
              score = score + 64
              break
            end
          end
        end

        -- Same-name kill stages (such as The People's Militia) need the
        -- live target names as well; descriptions alone can be too similar.
        if quests[id]["obj"] and quests[id]["obj"]["U"] then
          for _, unitId in pairs(quests[id]["obj"]["U"]) do
            if objectiveUnits[unitId] then
              score = score + 64
              break
            end
          end
        end
      end

      if score > best then
        best = score
      end
      results[score] = results[score] or {}
      if score > 0 then
        table.insert(results[score], id)
      end
    end
  end

  -- cache for next time
  pfQuest_questcache[identifier] = results[best]
  return results[best]
end

local function LoadCustomData(always)
  -- table.getn doesn't work here :/
  local icount = 0
  for _, _ in pairs(pfQuest_server["items"]) do
    icount = icount + 1
  end

  if icount > 0 or always then
    for id, name in pairs(pfQuest_server["items"]) do
      pfDB["items"]["loc"][id] = name
    end
    DEFAULT_CHAT_FRAME:AddMessage(
      "|cff33b3ffUpsi|cffffffffQuest: |cff33ffcc" .. icount .. "|cffffffff " .. pfQuest_Loc["custom items loaded."]
    )
  end
end

local pfServerScan = CreateFrame("Frame", "pfServerItemScan", UIParent)
pfServerScan:SetWidth(200)
pfServerScan:SetHeight(100)
pfServerScan:SetPoint("TOP", 0, 0)
pfServerScan:Hide()

pfServerScan.scanID = 1
pfServerScan.max = 100000
pfServerScan.perloop = 100

pfServerScan.header = pfServerScan:CreateFontString("Caption", "LOW", "GameFontWhite")
pfServerScan.header:SetFont(STANDARD_TEXT_FONT, 13, "OUTLINE")
pfServerScan.header:SetJustifyH("CENTER")
pfServerScan.header:SetPoint("CENTER", 0, 0)

pfServerScan:RegisterEvent("VARIABLES_LOADED")
pfServerScan:SetScript("OnEvent", function()
  pfQuest_server = pfQuest_server or {}
  pfQuest_server["items"] = pfQuest_server["items"] or {}
  LoadCustomData()
end)

pfServerScan:SetScript("OnHide", function()
  ItemRefTooltip:Show()
  LoadCustomData(true)
end)

pfServerScan:SetScript("OnShow", function()
  this.scanID = 1
  pfQuest_server["items"] = {}
  DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffQuest: " .. pfQuest_Loc["Server scan started..."])
end)

local ignore, custom_id, custom_skip = {}, nil, nil
pfServerScan:SetScript("OnUpdate", function()
  if this.scanID >= this.max then
    this:Hide()
    return
  end

  -- scan X items per update
  for i = this.scanID, this.scanID + this.perloop do
    pfServerScan.header:SetText(
      pfQuest_Loc["Scanning server for items..."] .. " " .. string.format("%.1f", 100 * i / this.max) .. "%"
    )
    local link = "item:" .. i .. ":0:0:0"

    ItemRefTooltip:SetOwner(UIParent, "ANCHOR_PRESERVE")
    ItemRefTooltip:SetHyperlink(link)

    if ItemRefTooltipTextLeft1 and ItemRefTooltipTextLeft1:IsVisible() then
      local name = ItemRefTooltipTextLeft1:GetText()
      ItemRefTooltip:Hide()

      -- skip-wait for item retrieval
      if name == (RETRIEVING_ITEM_INFO or "") then
        if not ignore[i] then
          if custom_id == i and custom_skip >= 3 then
            -- ignore item and proceed
            ignore[i] = true
          elseif custom_id == i then
            -- try again up to 3 times
            custom_skip = custom_skip + 1
            return
          elseif custom_id ~= i then
            -- give it another try
            custom_id = i
            custom_skip = 0
            return
          end
        end
      end

      -- assign item to custom server table
      if not pfDB["items"]["loc"][i] and not ignore[i] then
        pfQuest_server["items"][i] = name
      end
    end
  end

  this.scanID = this.scanID + this.perloop
end)

function pfDatabase:ScanServer()
  pfServerScan:Show()
end
