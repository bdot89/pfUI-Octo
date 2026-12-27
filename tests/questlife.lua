-- UpsiUI (24 Dec 2026): the quest part (pfquest\) at work, in a small made-up client of its own. Run by tests\run.ps1:
--   ..\DmorphOcto\tools\LuaHost\bin\LuaHost.exe tests\questlife.lua        (SEED, STEPS: another life, a longer one)
-- A character takes quests, makes progress, hands in, abandons and levels; after every step the map must show exactly
-- what it shows when everything is thrown away and made again. Then the quests OctoWoW changed or added, the rare things.
dofile("tests/mock.lua")
strfind, strlower, strupper, strsub, strlen, strrep = string.find, string.lower, string.upper, string.sub, string.len, string.rep
format, gsub, strbyte, strchar = string.format, string.gsub, string.byte, string.char
tinsert, tremove, getn, sort = table.insert, table.remove, table.getn, table.sort
floor, ceil, abs, min, max, mod, sqrt = math.floor, math.ceil, math.abs, math.min, math.max, math.mod, math.sqrt
UpsiUI_Skip = nil pfQuestOctoSkip = false
UpsiUI_Folder = "pfUI" pfUI_DIR = "Interface\\AddOns\\pfUI\\"
pfUI = nil
function GetBuildInfo() return "1.12.1", "5875", "Sep 19 2006", 11200 end
function GetLocale() return "enUS" end
function UnitName() return "Tester" end function GetRealmName() return "OctoWoW" end
WHO = { level = 30, class = "WARRIOR", race = "Human", side = "Alliance", skills = {} }
function UnitLevel() return WHO.level end function UnitClass() return WHO.class, WHO.class end function UnitRace() return WHO.race, WHO.race end
function UnitFactionGroup() return WHO.side end
function GetNumSkillLines() return table.getn(WHO.skills) end
function GetSkillLineInfo(i) local s = WHO.skills[i] if not s then return end return s[1], nil, nil, s[2] end
function GetRealZoneText() return "Deadmines" end
function pfQuestOctoMeta(a, f) return "8.0.51" end
SlashCmdList = SlashCmdList or {}
UIParent = rawget(_G, "UIParent") or Mock.New("Frame", "UIParent")
function TEXT(t) return t end
UISpecialFrames = {} UIMenus = {}
function pfQuestOctoModel() return "" end
local nop = function() end
local NOT = { UnitXP = 1, C_Timer = 1, SUPERWOW_VERSION = 1, SpellInfo = 1, GetUnitGUID = 1, pfUI = 1 }
setmetatable(_G, { __index = function(t, k)
  if type(k) ~= "string" or NOT[k] then return nil end
  if string.find(k, "^C_") then return nil end
  if string.find(k, "^[A-Z][A-Z0-9_]+$") then
    if string.find(k, "VERSION") then return nil end
    local v = k if string.find(k, "NUM") or string.find(k, "MAX") then v = 2 end rawset(t, k, v) return v end
  if not string.find(k, "^[A-Z][a-z]") then return nil end
  local w = Mock.New("Frame", k) rawset(t, k, w) return w
end })
getmetatable(Mock.New("Frame")).__call = function() return nil end
LOG, NOW = {}, 100
function UnitSex() return 2 end
function GetNumQuestLogEntries() return table.getn(LOG), table.getn(LOG) end
function GetQuestLogTitle(i) local q = LOG[i] if q then return q.title, q.lvl, nil, nil, nil, q.complete end end
function GetNumQuestLeaderBoards(i) local q = LOG[i or SEL or 0] return q and table.getn(q.lines) or 0 end
function GetQuestLogLeaderBoard(n, i) local q = LOG[i or SEL or 0] local l = q and q.lines[n] if l then return l[1], l[2], l[3] end end
function SelectQuestLogEntry(i) SEL = i end function GetQuestLogSelection() return SEL or 0 end
function GetQuestLogQuestText() local q = LOG[SEL or 0] if q then return q.D, q.O end return "", "" end
function GetTime() return NOW end function time() return 1000 end function IsQuestWatched() return nil end function GetQuestLink(i) local q = LOG[i] return q and "|cffffff00|Hquest:" .. q.id .. ":" .. (q.lvl or 0) .. "|h[" .. q.title .. "]|h|r" end
 function GetNumPartyMembers() return 0 end function GetNumRaidMembers() return 0 end
function GetCVar() return "0" end function GetMapContinents() return "Kalimdor", "Eastern Kingdoms" end function GetMapZones() return end
function GetCurrentMapContinent() return 0 end function GetCurrentMapZone() return 0 end function GetPlayerMapPosition() return 0, 0 end
function GetNumTrackingTypes() return 0 end function GetTrackingTexture() end function GetContainerNumSlots() return 0 end function GetInventoryItemLink() end
function IsAddOnLoaded() return nil end function GetItemInfo() end
NUM_CHAT_WINDOWS = 7
local function load50(path)
  local h = assert(io.open(path, "rb")) local s = h:read("*a") h:close()
  if not string.find(path, "/db/") then
    s = string.gsub(s, "\\(.)", function(c) if string.find(c, "^[abfnrtv\\\"'%d\r\n%[%]]$") then return "\\" .. c end return c end)
    s = string.gsub(s, "(function[^\n%(]*%([^\n%)]*%.%.%.%))", "%1 local arg = { n = select('#', ...), ... }")
    s = string.gsub(s, "for%s+([%w_,%s]+)%s+in%s+([%w_%.%[%]]+)%s+do", "for %1 in pairs(%2) do")
  end
  return loadstring(s, "@" .. path)
end

local FAILED = {}
for line in io.lines("pfquest/pfquest.xml") do
  local _, _, f = string.find(line, 'Script file="([^"]+)"')
  if f and f ~= "guard.lua" and f ~= "restore.lua" and f ~= "gcmid.lua" and not string.find(line, "<!%-%-") then
    local fn, e = load50("pfquest/" .. string.gsub(f, "\\", "/"))
    if not fn then print("compile", f, e) table.insert(FAILED, f) else
      local ok, err = pcall(fn)
      if not ok then print("load", f, err) table.insert(FAILED, f) end
    end
  end
end

local checks, fails = 0, 0
local function ok(c, what) checks = checks + 1 if not c then fails = fails + 1 print("FAIL: " .. what) end end
ok(table.getn(FAILED) == 0, "every file of the quest part loads: " .. table.concat(FAILED, ", "))

QUEST_MONSTERS_KILLED, QUEST_OBJECTS_FOUND = "%s slain: %d/%d", "%s: %d/%d"
pfQuestCompat.GetDifficultyColor = function() return { r = 1, g = 1, b = 1 } end
-- the settings window is not made at login, only when it opens
ok(not pfQuestConfig.built, "the settings window waits for its first opening")
pfQuestConfig:LoadConfig()
pfQuest_config.welcome, pfQuest_config.trackingmethod = "1", 1
pfQuest_config.allquestgivers, pfQuest_config.currentquestgivers = "1", "1"
pfQuest_history = {}
WHO = { level = 24, class = "MAGE", race = "Human", side = "Alliance", skills = { { "Herbalism", 100 } } }

local number = tonumber(os.getenv("SEED") or 21) * 7919 + 13
local function Any(n)
  number = math.mod(number * 16807, 2147483647)
  return math.mod(math.floor(number / 7), n) + 1
end
Any(3) Any(3)
pfQuest.tracker = nil
local searched, search = 0, pfDatabase.SearchQuestID
function pfDatabase:SearchQuestID(id, meta, maps) searched = searched + 1 return search(self, id, meta, maps) end
local tick = pfQuest:GetScript("OnUpdate")
local function Run()
  for _ = 1, 120 do
    NOW = NOW + .06
    _G.this, _G.arg1 = pfQuest, .06
    tick()
  end
end
local function Tell(e, a)
  _G.event, _G.arg1, _G.this = e, a, pfQuest
  pfQuest:GetScript("OnEvent")()
end
-- every pin as a line (of several quests with one name on one spot any may be the one shown)
local function Pins()
  local out = {}
  for map, spots in pairs(pfMap.nodes.PFQUEST or {}) do
    for spot, node in pairs(spots) do
      for title, m in pairs(node) do
        local line = map .. " " .. spot .. " " .. title .. " " .. tostring(m.cluster)
        if table.getn(pfQuestPack.Ids("quests", title) or {}) == 1 then
          line = line .. " " .. tostring(m.qlogid) .. " " .. tostring(m.texture) .. " " .. tostring(m.layer) .. " "
            .. (m.vertex and table.concat(m.vertex, ",") or "") .. " " .. (m.cluster and "" or tostring(m.spawn)) .. " " .. table.concat(m.item, ",")
        end
        out[line] = true
      end
    end
  end
  return out
end
local function Lines(id, done)
  local l, obj = {}, pfDB.quests.data[id].obj or {}
  local function Add(kind, db, form, what)
    for _, u in pairs(obj[kind] or {}) do
      local name = pfDB[db].loc[u]
      if name then
        table.insert(l, { string.format(form, name, done > 2 and 5 or done, 5), what, done > 2 and 1 or nil })
        done = math.max(done - 1, 0)
      end
    end
  end
  Add("U", "units", QUEST_MONSTERS_KILLED, "monster")
  Add("I", "items", QUEST_OBJECTS_FOUND, "item")
  return l
end

Tell("PLAYER_ENTERING_WORLD") Tell("QUEST_LOG_UPDATE") Run()
local steps = tonumber(os.getenv("STEPS") or 30)
for step = 1, steps do
  local what, did = Any(6), nil
  local size = table.getn(LOG)
  if what <= 3 and size < 20 or size == 0 then
    local ids = {}
    for key in pairs(pfDatabase.lastQuestGiversSet) do table.insert(ids, math.abs(key)) end
    table.sort(ids)
    local id = ids[Any(table.getn(ids))]
    local t = pfDB.quests.loc[id]
    table.insert(LOG, Any(size + 1), { id = id, title = t.T, lvl = pfDB.quests.data[id].lvl, D = pfDatabase:FormatQuestText(t.D or ""),
      O = pfDatabase:FormatQuestText(t.O or ""), lines = Lines(id, 0), k = 0 })
    did = "takes " .. id
  elseif what == 4 then
    local e = LOG[Any(size)]
    e.k = e.k + 1
    e.lines = Lines(e.id, e.k)
    if e.k > 4 then e.complete = 1 end
    did = "progress in " .. e.id
  elseif what == 5 then
    did = "hands in " .. table.remove(LOG, Any(size)).id
  elseif Any(3) == 1 then
    WHO.level = math.min(60, WHO.level + 1)
    did = "level " .. WHO.level
    Tell("PLAYER_LEVEL_UP")
  else
    local e = table.remove(LOG, Any(size))
    pfQuest.abandon = e.title
    did = "abandons " .. e.id
  end
  SEL = 0
  Tell("QUEST_LOG_UPDATE") Run()
  local now = Pins()
  pfQuest:ResetAll() Run()
  local fresh, wrong, first = Pins(), 0, nil
  for line in pairs(now) do if not fresh[line] then wrong, first = wrong + 1, "too much: " .. line end end
  for line in pairs(fresh) do if not now[line] then wrong, first = wrong + 1, "missing: " .. line end end
  ok(wrong == 0, "step " .. step .. " (" .. did .. "): " .. wrong .. " pins differ, " .. tostring(first))
end

-- (27 Dec 2026, Morlitanan: "Now there are only dots") the sword and the bag where a quest's creatures and items are, drawn over
-- the dots, on every way the map is filled; gone only with their own setting
do
  local keepLog, keepGet, keepTracker, keepMode, keepShown = LOG, pfMap.GetMapID, pfQuest.tracker, pfQuest_config.trackingmethod, WorldMapFrame:IsShown()
  pfQuest.tracker = { Reset = nop, ButtonAdd = nop, RegisterQuestPoint = nop, DoLayout = nop, ButtonDelete = nop }
  local function Icons(id, map, mode, off)
    pfQuest_config.trackingmethod, pfQuest_config.showcluster = mode, off and "0" or "1"
    LOG = { { id = id, title = pfDB.quests.loc[id].T, lvl = pfDB.quests.data[id].lvl, lines = Lines(id, 0) } }
    pfMap.GetMapID = function() return map end
    pfMap.playerMapID = map
    pfQuest:ResetAll() Run()
    WorldMapFrame:Show()
    pcall(pfMap.UpdateNodes, pfMap)
    local fine, err = pcall(pfMap.UpdateNodes, pfMap)
    local out, dots = {}, 0
    for _, p in pairs(pfMap.pins) do
      if p:IsShown() and p.cluster then
        local _, _, kind = string.find(p.tex:GetTexture() or "", "cluster_(%a+)$")
        out[kind or "?"] = p
      elseif p:IsShown() and not p.texture then dots = dots + 1 end
    end
    WorldMapFrame:Hide()
    return out, dots, fine and "" or tostring(err)
  end
  for _, mode in ipairs({ 1, 5 }) do
    local mob, dots, err = Icons(12, 40, mode)
    ok(mob.mob and dots > 50 and mob.mob.layer >= 9, "kill quest: a sword over its " .. dots .. " dots (tracking " .. mode .. ") " .. err)
    local item, dots2 = Icons(60, 12, mode)
    ok(item.item and dots2 > 50 and item.item.layer >= 9, "collect quest: a bag over its " .. dots2 .. " dots (tracking " .. mode .. ")")
  end
  local none, dots = Icons(12, 40, 1, true)
  ok(not next(none) and dots > 50, "the setting off: only the dots")
  pfQuest_config.showcluster = "1"
  LOG, pfMap.GetMapID, pfQuest.tracker, pfQuest_config.trackingmethod = keepLog, keepGet, keepTracker, keepMode
  pfMap.playerMapID = nil
  if keepShown then WorldMapFrame:Show() end
end

-- a quest nobody has written down, one whose number OctoWoW uses again, and progress that moves no pin
local function Has(title, spawn)
  for _, spots in pairs(pfMap.nodes.PFQUEST or {}) do
    for _, node in pairs(spots) do if node[title] and node[title].spawn == spawn then return true end end
  end
end
LOG = {
  { id = 99123, title = "A Brand New Quest", lvl = 60, lines = { { "Snowball slain: 0/1", "monster" }, { "Talk to someone", "event" } } },
  { id = 41956, title = "Bounty: Head of Highlord Bolvar Fordragon", lvl = 60, lines = { { "Head of Bolvar Fordragon: 0/1", "item" } } },
  { id = 6, title = pfDB.quests.loc[6].T, lvl = 5, lines = { { "Garrick's Head: 0/1", "item" } } },
}
pfQuest:ResetAll() Run()
ok(Has("A Brand New Quest", "Snowball"), "a quest the database does not know: its creature is on the map")
ok(Has(LOG[2].title, "Highlord Bolvar Fordragon") and Has(LOG[2].title, "Overlord Runthak"), "OctoWoW's bounty 41956: target and hand-in")
LOG[1].lines[1] = { "Snowball slain: 1/1", "monster", 1 }
Tell("QUEST_LOG_UPDATE") Run()
ok(not Has("A Brand New Quest", "Snowball"), "...and it goes when that is done")
LOG[1] = { id = 99124, title = "Another New One", lvl = 60, lines = { { "Snowball slain: 0/5", "monster" } } }
Tell("QUEST_LOG_UPDATE") Run()
searched = 0
LOG[1].lines[1] = { "Snowball slain: 1/5", "monster" }
Tell("QUEST_LOG_UPDATE") Run()
ok(searched == 0, "progress that moves no pin makes none again (" .. searched .. ")")
ok(pfQuest.questlog["Another New One"] and string.find(pfQuest.questlog["Another New One"].state, "1/5", 1, true), "...but it is noted")

-- (25 Dec 2026, Antimuggles: "database.lua:1915: attempt to index global 'record'" in every frame) a client that gives no quest link: the
-- quest is worked out from its name, level and text, which only runs when several quests share the name
do
  local link, was, log = GetQuestLink, pfQuest_questcache, LOG
  GetQuestLink = function() end
  pfQuest_questcache = {}
  local names, asked, right, broke = {}, 0, 0, nil
  for id, q in pairs({ [65] = 1, [132] = 1, [135] = 1, [141] = 1, [142] = 1, [155] = 1, [166] = 1 }) do -- The Defias Brotherhood
    local l, d = pfDB.quests.loc[id], pfDB.quests.data[id]
    if l and d then
      asked = asked + 1
      names[l.T] = true
      LOG = { { id = id, title = l.T, lvl = d.lvl, lines = {}, D = pfDatabase:FormatQuestText(l.D or ""), O = pfDatabase:FormatQuestText(l.O or "") } }
      local fine, got = pcall(pfDatabase.GetQuestIDs, pfDatabase, 1)
      if not fine then broke = got elseif got and got[1] == id then right = right + 1 end
    end
  end
  ok(asked > 3 and names["The Defias Brotherhood"], "several quests share one name (" .. asked .. ")")
  ok(not broke, "...asking which one it is gives no error " .. tostring(broke or ""))
  ok(right == asked, "...and each is recognised by its text (" .. right .. " of " .. asked .. ")")
  GetQuestLink, pfQuest_questcache, LOG = link, was, log
end

-- the window of the settings: made once, when it opens
local made, new = 0, CreateFrame
CreateFrame = function(a, b, c, d) made = made + 1 return new(a, b, c, d) end
local fine, err = pcall(function() _G.this = pfQuestConfig pfQuestConfig:GetScript("OnShow")() end)
local first = made
pcall(function() _G.this = pfQuestConfig pfQuestConfig:GetScript("OnShow")() end)
CreateFrame = new
ok(fine and first > 20 and made == first, "the settings window is made once (" .. first .. " frames, then " .. (made - first) .. ") " .. tostring(err or ""))

-- (27 Dec 2026, Morlitanan) "Only this zone": the tracker keeps to your zone, the world map shows any zone you open
do
  local keep = { nodes = pfMap.nodes, mode = pfQuest_config.trackingmethod, id = pfMap.playerMapID, get = pfMap.GetMapID, tracker = pfQuest.tracker,
    log = pfQuest.questlog, shown = WorldMapFrame:IsShown() }
  local function Quest(title, id) return { [title] = { addon = "PFQUEST", questid = id, title = title, spawn = "Someone", item = {}, x = 50, y = 50, texture = "x" } } end
  pfMap.nodes = { PFQUEST = { [12] = { ["50|50"] = Quest("Here", 1) }, [40] = { ["40|40"] = Quest("There", 2), ["45|45"] = Quest("There too", 3) } } }
  local listed, map = {}, 12
  pfQuest.tracker = { Reset = function() listed = {} end, ButtonAdd = function(t) listed[t] = true end, RegisterQuestPoint = nop, DoLayout = nop }
  pfMap.GetMapID = function() return map end
  pfMap.playerMapID = 12
  local function Look(on, mode)
    map, pfQuest_config.trackingmethod = on, mode
    local fine, err = pcall(pfMap.UpdateNodes, pfMap)
    local pins = 0
    for _, p in pairs(pfMap.pins) do if p.node and p:IsShown() then pins = pins + 1 end end
    return pins, fine and "" or tostring(err)
  end
  WorldMapFrame:Show()
  Look(40, 1) -- (the pins are made; the stand-in client shows a new one from the next look on)
  local pins, err = Look(12, 5)
  ok(pins == 1 and listed.Here and not listed.There, "Only this zone, own map: its pin and its quest (" .. pins .. ") " .. err)
  pins, err = Look(40, 5)
  ok(pins == 2, "another zone on the map: its pins are there (" .. pins .. ") " .. err)
  ok(listed.Here and not listed.There, "...and the tracker still lists only the zone you are in")
  pins, err = Look(nil, 5)
  ok(pins == 0 and listed.Here, "a continent: no zone pins, the tracker keeps your zone " .. err)
  WorldMapFrame:Hide()
  Look(40, 5)
  ok(listed.Here and not listed.There, "map closed on another zone: the tracker keeps your zone")
  WorldMapFrame:Show()
  pins = Look(40, 1)
  ok(pins == 2 and listed.There and not listed.Here, "All quests: as before")
  pfMap.nodes, pfQuest_config.trackingmethod, pfMap.playerMapID, pfMap.GetMapID, pfQuest.tracker = keep.nodes, keep.mode, keep.id, keep.get, keep.tracker
  if not keep.shown then WorldMapFrame:Hide() end
end

-- (27 Dec 2026, Lobo) the quest log's Translate and link buttons belong to the log's window, not to the screen over every other
do
  pfQuest_config.questlogbuttons = "1"
  rawset(_G, "EQL3_QuestLogFrame", false) rawset(_G, "ShaguQuest_QuestLogFrame", false)
  local fine, err = pcall(pfQuest.AddQuestLogIntegration, pfQuest)
  local a, b = pfQuest.buttonLanguage, pfQuest.buttonOnline
  ok(a and b and a:GetParent() == QuestLogFrame and b:GetParent() == QuestLogFrame and a:GetFrameStrata() == QuestLogFrame:GetFrameStrata(),
    "the quest log's buttons are in its window " .. (fine and "" or tostring(err)))
end
print(string.format("%d checks, %d failed", checks, fails))
if fails > 0 then os.exit(1) end
