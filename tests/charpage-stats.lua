-- pfUI Octo: the Stats tab of the character window (modules/charpage-stats.lua) and the pet's mood sign, run by run.lua
local ok = octo_ok
local ST = pfUI.charstatspage
ok(ST and ST.Rows and ST.Attach, "the Stats tab is loaded (pfUI.charstatspage)")
if not ST then return end
local LB = pfUI.boards
local keep = {}
local function Put(k, v) keep[k] = { rawget(_G, k) } rawset(_G, k, v) end

-- the setting: on for a new character, off where pfUI was already set up; its option is on the Honor page
ok(pfUI_config.charframe.stats == "1" or pfUI_config.charframe.stats == "0", "C.charframe.stats has a default")

local wasStats, wasBoards = pfUI_cache.stats, pfUI_cache.boards
pfUI_cache.stats, pfUI_cache.boards = nil, nil
local clock = 1000
Put("GetTime", function() return clock end)
Put("UnitName", function(u) if u == "player" then return "Tester" end return Mock.tgt and Mock.tgt[1] end)
Put("UnitExists", function(u) return u == "player" or (Mock.tgt and 1 or nil) end)
Put("UnitClassification", function() return Mock.tgt and Mock.tgt[3] or "normal" end)
Put("UnitCreatureType", function() return Mock.tgt and Mock.tgt[2] end)
Put("UnitLevel", function(u) if u == "player" then return 27 end return Mock.tgt and Mock.tgt[4] or 20 end)
Put("UnitIsPlayer", function() return Mock.tgt and Mock.tgt[5] or nil end)
Put("UnitFactionGroup", function() return "Alliance" end)
Put("date", os.date)
local where = { nil, "none" }
Put("IsInInstance", function() return where[1], where[2] end)
local zone, cash, party = "Westfall", 500, 0
Put("GetRealZoneText", function() return zone end)
Put("GetMoney", function() return cash end)
Put("GetNumPartyMembers", function() return party end)
Put("GetNumRaidMembers", function() return 0 end)
local winner
Put("GetBattlefieldWinner", function() return winner end)
Put("GetPVPLifetimeStats", function() return 1234, 2, 7 end)
Put("GetPVPRankInfo", function() return "Sergeant", 3 end)
Put("GetNumQuestLogEntries", function() return 14, 11 end)
Put("SELFKILLOTHER", "You have slain %s!")
Put("UNITDIESOTHER", "%s dies.")
Put("VSENVIRONMENTALDAMAGE_FALLING_SELF", "You fall and lose %d health.")
Put("OctoRank", { Data = { DUNGEON_BOSS = { ["Edwin VanCleef"] = true } } })
-- (a direct call of the script: the page's own frame, no other listener)
local function Ev(e, a)
  local h = ST.events:GetScript("OnEvent")
  local e0, a0, t0 = rawget(_G, "event"), rawget(_G, "arg1"), rawget(_G, "this")
  rawset(_G, "event", e) rawset(_G, "arg1", a) rawset(_G, "this", ST.events)
  local good, err = pcall(h)
  rawset(_G, "event", e0) rawset(_G, "arg1", a0) rawset(_G, "this", t0)
  ok(good, e .. " handled" .. (good and "" or (": " .. tostring(err))))
end
local function Val(cat, label)
  for _, r in ipairs(ST.Rows(cat)) do if r[1] == label then return r[2], r[4] end end
end
local attach = ST.Attach
ST.Attach = function() end
Ev("PLAYER_ENTERING_WORLD")
ST.Attach = attach

-- kills: by type, elites, bosses (world, raid, dungeon), other people's kills only for bosses
local function Kill(name, ctype, class, level, mine, player)
  Mock.tgt = { name, ctype, class, level, player }
  Ev("PLAYER_TARGET_CHANGED")
  Ev("CHAT_MSG_COMBAT_HOSTILE_DEATH", mine and ("You have slain " .. name .. "!") or (name .. " dies."))
end
for k in pairs(ST.seen) do ST.seen[k] = nil end
Kill("Elder Mottled Boar", "Beast", "normal", 10, true)
Kill("Elder Mottled Boar", "Beast", "normal", 10, true)
Kill("Defias Bandit", "Humanoid", "normal", 12, true)
Kill("Hogger", "Humanoid", "elite", 11, true)
Kill("Defias Thug", "Humanoid", "normal", 12, false)
Kill("Some Player", "Humanoid", "normal", 20, true, 1)
ok(Val("kills", "Beast") == "2" and Val("kills", "Humanoid") == "2", "kills by type: yours only, no players")
ok(Val("kills", "Elites killed") == "1", "elites")
where = { 1, "party" } zone = "The Deadmines"
Ev("ZONE_CHANGED_NEW_AREA")
Kill("Edwin VanCleef", "Humanoid", "elite", 21, false)
where = { 1, "raid" } zone = "Molten Core"
Ev("ZONE_CHANGED_NEW_AREA")
Kill("Lucifron", "Humanoid", "worldboss", -1, false)
where = { nil, "none" } zone = "Westfall"
ok(Val("instances", "Dungeon bosses killed") == "1" and Val("instances", "Raid bosses killed") == "1"
  and Val("kills", "Bosses killed") == "2" and Val("instances", "Lucifron") == "1", "dungeon and raid bosses, whoever lands the blow")
ok(Val("instances", "Dungeons visited") == "1" and Val("instances", "Raids visited") == "1" and Val("travel", "Zones visited") == "1",
  "places are counted once each")

-- deaths: the last line that hurt you, looked at half a second later
local function Die()
  Ev("PLAYER_DEAD")
  clock = clock + 1
  Mock.Run(ST.later, "OnUpdate", .1)
end
Ev("CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE", "Hogger's Rushing Charge hits you for 40.") Die()
clock = clock + 60
Ev("CHAT_MSG_COMBAT_HOSTILEPLAYER_HITS", "Badguy crits you for 300.")
Ev("CHAT_MSG_COMBAT_HOSTILEPLAYER_HITS", "Badguy hits Someone for 20.") Die()
clock = clock + 60
Ev("CHAT_MSG_COMBAT_SELF_HITS", "You fall and lose 900 health.") Die()
clock = clock + 60 Die()
ok(Val("deaths", "To creatures") == "1" and Val("deaths", "To players") == "1" and Val("deaths", "Falling") == "1"
  and Val("deaths", "Hogger") == "1", "who or what killed you; an unknown death blames nobody")
ok(ST.Killer("You suffer 30 Nature damage from Timmy's Poison.") == "Timmy" and ST.Killer("Rag hits you for 3.") == "Rag", "killer names")

-- money, groups, battlegrounds
cash = 800 Ev("PLAYER_MONEY") cash = 750 Ev("PLAYER_MONEY")
ok(ST.Me().n.earned == 300 and ST.Me().n.spent == 50, "gold earned and spent")
party = 2 Ev("PARTY_MEMBERS_CHANGED") party = 3 Ev("PARTY_MEMBERS_CHANGED") party = 0 Ev("PARTY_MEMBERS_CHANGED")
ok(Val("social", "Groups joined") == "1", "a group counts once")
zone = "Warsong Gulch" winner = 1 Ev("UPDATE_BATTLEFIELD_STATUS") Ev("UPDATE_BATTLEFIELD_STATUS") winner = nil Ev("UPDATE_BATTLEFIELD_STATUS")
winner = 0 Ev("UPDATE_BATTLEFIELD_STATUS") winner = nil Ev("UPDATE_BATTLEFIELD_STATUS")
zone = "Blood Ring" winner = 1 Ev("UPDATE_BATTLEFIELD_STATUS") winner = nil Ev("UPDATE_BATTLEFIELD_STATUS")
ok(Val("pvp", "Played") == "2" and Val("pvp", "Won") == "1" and Val("pvp", "Win rate") == "50%", "battlegrounds once each, arenas not")
ok(Val("pvp", "Honorable kills") == "1,234" and Val("pvp", "Highest rank") == "Sergeant", "honor from the game")

-- OctoBoards' own counts show here, and a hand-in counts for the day
LB.Add("qd", 1) LB.Add("qd", 1) LB.Add("dm", 19335)
ok(Val("quests", "Quests completed") == "2" and Val("quests", "Today") == "2" and Val("quests", "Most in one day") == "2"
  and Val("quests", "In your quest log") == "11", "quests")
ok(Val("summary", "Damage done") == "19,335", "damage from OctoBoards")

-- numbers in words
local plain = function(s) return (string.gsub(string.gsub(s, "|c%x%x%x%x%x%x%x%x", ""), "|r", "")) end
ok(plain(ST.Num(3326, "money")) == "33s 26c" and plain(ST.Num(12345678, "money")) == "1,234g 56s" and plain(ST.Num(5, "money")) == "5c", "money")
ok(ST.Num(90061, "time") == "1d 1h" and ST.Num(3700, "time") == "1h 1m" and ST.Num(1234567) == "1,234,567" and ST.Num(12345678) == "12.3M", "numbers")

-- a name list keeps its cap, dropping the rarest
for i = 1, 70 do ST.Add("killers", "Mob" .. i, 2, 60) end
local n = 0 for _ in pairs(ST.Me().killers) do n = n + 1 end
ok(n == 60, "killer names are capped (" .. n .. ")")

-- skills and reputation; a folded header keeps what was read
local lines = { { "Professions", 1, 1 }, { "Mining", nil, nil, 120, 0, 0, 150 }, { "Secondary Skills", 1, 1 }, { "Cooking", nil, nil, 40, 0, 0, 75 },
  { "Weapon Skills", 1, 1 }, { "Axes", nil, nil, 90, 0, 0, 135 } }
Put("GetNumSkillLines", function() return table.getn(lines) end)
Put("GetSkillLineInfo", function(i) return unpack(lines[i], 1, 7) end)
Put("GetNumFactions", function() return 2 end)
Put("GetFactionInfo", function(i) if i == 1 then return "Alliance", "", 0, 0, 0, 0, nil, nil, 1 end return "Stormwind", "", 8, 0, 1, 1, nil, nil, nil end)
Put("GetNumSpellTabs", function() return 1 end)
Put("GetSpellTabInfo", function() return "ZMounts", "", 0, 4 end)
local asked, said = 0, 0
Put("RequestTimePlayed", function() asked = asked + 1 end)
Put("ChatFrame_DisplayTimePlayed", function() said = said + 1 end)
ST.Read() ST.Read()
ChatFrame_DisplayTimePlayed(1, 1)
Ev("TIME_PLAYED_MSG", 90061)
ok(asked == 1 and said == 0, "time played is asked once, without its chat lines")
ChatFrame_DisplayTimePlayed(1, 1)
ok(said == 1, "a /played of your own still writes in the chat")
ok(plain(Val("skills", "Mining") or "") == "120 / 150" and Val("skills", "Axes") and Val("skills", "Cooking"), "skills")
lines = { { "Professions", 1, nil } }
ST.Read()
ok(Val("skills", "Mining"), "a folded skill list forgets nothing")
ok(Val("character", FACTION_STANDING_LABEL8 or "Exalted") == "1" and Val("summary", "Mounts") == "4", "exalted factions and mounts")
ok(Val("summary", "Time played") == "1d 1h", "time played")

-- the tab in the window
local frames = { "CharacterFrame", "CharacterFrameTab1", "CharacterFrameTab5", "CharacterFrameTab6", "CHARACTERFRAME_SUBFRAMES", "PanelTemplates_SetNumTabs",
  "PanelTemplates_UpdateTabs" }
for _, k in ipairs(frames) do Put(k, nil) end
local cf = CreateFrame("Frame", "CharacterFrame", UIParent)
cf:SetWidth(384) cf:SetHeight(512)
cf.numTabs = 5
local tabs = {}
for i, t in ipairs({ "Character", "Pet", "Reputation", "Skills", "PvP" }) do
  local b = CreateFrame("Button", "CharacterFrameTab" .. i, cf)
  b:SetText(t) b:Show()
  tabs[i] = b
end
rawset(_G, "CharacterFrame", cf)
Put("CHARACTERFRAME_SUBFRAMES", { "PaperDollFrame" })
Put("PanelTemplates_SetNumTabs", function(f, c) f.numTabs = c end)
Put("PanelTemplates_UpdateTabs", function() end)
local wasOn = pfUI_config.charframe.stats
pfUI_config.charframe.stats = "0"
ST.Attach()
ok(not ST.tab and not ST.page, "switched off: nothing is made")
pfUI_config.charframe.stats = "1"
-- OctoWoW's own Stats tab: ours stays away whatever its label says, and /pfstats opens the game's
Put("OctoStatisticsFrame", CreateFrame("Frame", "OctoStatisticsFrame", cf))
local unreg, opened = ST.events.UnregisterAllEvents, nil
local stopped
ST.events.UnregisterAllEvents = function() stopped = true end
ST.Attach()
Put("ToggleCharacter", function(n) opened = n end)
SlashCmdList.PFSTATS("")
ok(not ST.tab and ST.game and stopped and opened == "OctoStatisticsFrame", "the game's own Stats tab wins; /pfstats opens it")
ST.events.UnregisterAllEvents, ST.game = unreg, nil
rawset(_G, "OctoStatisticsFrame", nil)
tabs[5]:SetText("Stats")
ST.Attach()
ok(not ST.tab and ST.other, "another addon's Stats tab: ours stays away")
ST.other = nil
tabs[5]:SetText("PvP")
local good, err = pcall(ST.Attach)
ok(good and ST.tab and ST.page and cf.numTabs == 6 and CHARACTERFRAME_SUBFRAMES[2] == "pfStatsPage", "the tab is added" .. (good and "" or (": " .. tostring(err))))
if ST.page then
  ST.Read = function() end
  ST.page:Show()
  for _, c in ipairs(ST.page.cats) do
    local fine, e = pcall(Mock.Run, c, "OnClick", "LeftButton")
    ok(fine and ST.page.cat == c.key and ST.page.list.rows[1]:IsShown(), "page " .. c.key .. " paints" .. (fine and "" or (": " .. tostring(e))))
  end
  -- a long list scrolls and stops at its end
  Mock.Run(ST.page.cats[5], "OnClick", "LeftButton")
  local long = table.getn(ST.Rows("instances"))
  for i = 1, 30 do ST.Add("bosses", "Boss " .. i, 1, 150) end
  ST.page.cat, ST.page.at = "instances", 999
  ST.Paint()
  ok(ST.page.at == table.getn(ST.Rows("instances")) - 17 and ST.page.list.thumb:IsShown(), "a long list scrolls to its last line, no further")
  -- all six tabs stay inside the window
  local fit, ferr = pcall(ST.FitTabs)
  ok(fit, "the tabs are fitted" .. (fit and "" or (": " .. tostring(ferr))))
  if Mock.Shot then
    -- (a stand-in for the window's panel and its tabs)
    local bg = cf:CreateTexture(nil, "BACKGROUND")
    bg:SetTexture(.07, .08, .09, 1)
    bg:SetPoint("TOPLEFT", cf, "TOPLEFT", 10, -10)
    bg:SetWidth(344) bg:SetHeight(430)
    for i = 1, 6 do
      local t = i < 6 and tabs[i] or ST.tab
      t:ClearAllPoints()
      if i == 1 then t:SetPoint("TOPLEFT", cf, "TOPLEFT", 11, -444) else t:SetPoint("LEFT", i < 6 and tabs[i - 1] or tabs[5], "RIGHT", 5, 0) end
      if i < 6 then pfUI.api.SkinTab(t) end
      t.GetTextWidth = function(s) return string.len(s:GetText()) * 6 end
    end
    ST.FitTabs()
    for i = 1, 30 do ST.Me().bosses["Boss " .. i] = nil end
    ST.page.at = 0
    for _, k in ipairs({ "summary", "kills", "pvp", "character" }) do
      ST.page.cat = k ST.Paint() Mock.Shot("charstats-" .. k, cf)
    end
  end
  pfUI_config.charframe.stats = "0"
  Put("ToggleCharacter", function() end)
  ST.Attach()
  ok(not ST.tab:IsShown(), "switched off again: the tab goes")
end
pfUI_config.charframe.stats = wasOn
for k, v in pairs(keep) do rawset(_G, k, v[1]) end
Mock.tgt = nil
pfUI_cache.stats, pfUI_cache.boards = wasStats, wasBoards

-- the pet's mood sign (22 Dec 2026): a happy pet's too, also where the old default was saved
ok(pfUI_config.unitframes.pet.o_happysad == "0", "the pet's mood shows for a happy pet as standard")
local pet = pfUI_config.unitframes.pet
pet.o_happysad, pet.o_happyonce = "1", nil
pfUI:LoadConfig()
ok(pfUI_config.unitframes.pet.o_happysad == "0", "the old saved \"only when unhappy\" is switched off once")
pfUI_config.unitframes.pet.o_happysad = "1"
pfUI:LoadConfig()
ok(pfUI_config.unitframes.pet.o_happysad == "1", "and stays on for whoever switches it on afterwards")
pfUI_config.unitframes.pet.o_happysad = "0"

dofile("tests/gamestats.lua")   -- the game's own Stats tab in our look
