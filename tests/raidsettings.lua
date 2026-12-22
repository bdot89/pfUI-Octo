-- pfUI Octo: Raid Settings! (5 Dec 2026): modules/questing.lua (pfQuest put away in raids, its data freed) and the
-- Settings > Raid Settings! tab (modules/perf-options.lua), run by tests\run.lua
local ok = octo_ok
local Q, PF = pfUI.questing, pfUI.perf
local O = pfUI.octoui and pfUI.octoui.Options
local C = { questing = pfUI_config.questing, perf = pfUI_config.perf }
ok(Q and Q.FreeData and Q.RaidMode and Q.EnterRaid and Q.LeaveRaid and Q.InRaidZone, "questing.lua has the raid parts")
if not Q or not Q.FreeData or not O then return end

-- the tab: registered, gold, first of Settings, builds
ok(O.BUILD and O.BUILD.straid, "Raid Settings! tab registered")
local label
for _, s in ipairs(O.octo) do if s[1] == "Settings" then label = s[2][1] and s[2][1][2] end end
ok(label and string.find(label, pfUI.octoui.W.C.titleHex, 1, true) and string.find(label, "Raid Settings!", 1, true), "first Settings tab is the title-coloured Raid Settings! (" .. tostring(label) .. ")")
local okb, err = pcall(function() O:Page("straid") end)
ok(okb, "Raid Settings! page builds: " .. tostring(err))

-- defaults: on (auto) for a new character, kept off where pfUI was set up already (opt-in rule)
ok(C.questing.raid == "auto" or C.questing.raid == "keep", "questing.raid has a default (" .. tostring(C.questing.raid) .. ")")
ok(C.questing.freeoff == "1" or C.questing.freeoff == "0", "questing.freeoff has a default")

-- the mode
local oldRaid, oldOn = C.questing.raid, C.questing.pfquest
C.questing.raid = "nonsense"
ok(Q.RaidMode() == "keep", "an unknown mode counts as keep")
C.questing.raid = "auto" C.questing.pfquest = "1"
ok(Q.WantRaidOff(), "auto + pfQuest on = put away in raids")
C.questing.pfquest = "0"
ok(not Q.WantRaidOff(), "pfQuest off everywhere = nothing to do in raids")
C.questing.pfquest = "1"

-- IsInInstance: only "raid" counts, errors and a missing call are no raid
local oldII = _G.IsInInstance
_G.IsInInstance = function() return 1, "raid" end
ok(Q.InRaidZone() == true, "a raid instance is a raid")
_G.IsInInstance = function() return 1, "party" end
ok(Q.InRaidZone() == false, "a dungeon is not")
_G.IsInInstance = function() error("not yet") end
ok(Q.InRaidZone() == false, "an error is not a raid")
_G.IsInInstance = nil
ok(Q.InRaidZone() == false, "no IsInInstance is not a raid")

-- FreeData empties quests / units / refloot in place (pfQuest's files hold references), keeps items and objects
local realDB, realRaw, realFreed, realKB = _G.pfDB, _G.pfQuestOctoRaw, Q.freed, Q.freedKB
local questsData = { [1] = { lvl = 10 }, [2] = { lvl = 20 } }
local questsLoc = { [1] = { T = "One" } }
local itemsLoc = { [5] = "Thing" }
_G.pfDB = {
  quests = { data = questsData, loc = questsLoc, enUS = questsLoc },
  units = { data = {}, loc = { [7] = "Mob" } },
  refloot = { data = { [3] = {} } },
  items = { data = { [5] = { V = 1 } }, loc = itemsLoc },
  objects = { data = { [9] = {} }, loc = { [9] = "Peacebloom" } },
  meta = { herbs = { [-9] = 1 } },
}
_G.pfQuestOctoRaw = { units = { [7] = "{ lvl = 1 }" }, refloot = { [3] = "{}" }, items = { [5] = "{}" }, objects = { [9] = "{}" } }
Q.freed = nil
Q.FreeData("test")
ok(next(questsData) == nil and next(questsLoc) == nil, "quests emptied in place (the old references see it empty)")
ok(next(pfDB.units.loc) == nil and next(pfQuestOctoRaw.units) == nil, "mobs emptied, their text records too")
ok(next(pfDB.refloot.data) == nil and next(pfQuestOctoRaw.refloot) == nil, "drop lists emptied")
ok(itemsLoc[5] == "Thing" and pfDB.items.data[5] and pfQuestOctoRaw.items[5], "items kept (Auctions, tooltips, professions)")
ok(pfDB.objects.loc[9] == "Peacebloom" and pfDB.meta.herbs[-9] and pfQuestOctoRaw.objects[9], "objects + meta kept (Gathering)")
ok(Q.freed == "test", "FreeData notes why it ran")
ok(type(Q.freedKB) == "number" and Q.freedKB >= 0, "and how much it freed (" .. tostring(Q.freedKB) .. " KB)")
questsData[1] = { lvl = 1 }
Q.FreeData("again")
ok(questsData[1] ~= nil, "it runs once")
_G.pfDB, _G.pfQuestOctoRaw, Q.freed, Q.freedKB = realDB, realRaw, realFreed, realKB

-- entering a raid: auto = the countdown box, ask = a question; leaving: a question (never as a ghost)
local asked = 0
local oldQD = _G.CreateQuestionDialog
_G.CreateQuestionDialog = function() asked = asked + 1 end
-- the module calls CreateQuestionDialog from pfUI's environment
local env = getfenv and getfenv(Q.EnterRaid)
local oldEnvQD = env and rawget(env, "CreateQuestionDialog")
if env then env.CreateQuestionDialog = _G.CreateQuestionDialog end
C.questing.raid = "auto"
Q.EnterRaid()
ok(Q.cd and Q.cd:IsShown() and Q.cd.left == 5, "auto: the 5 s countdown box shows")
if Q.cd then Q.cd:Hide() end
C.questing.raid = "ask"
Q.EnterRaid()
ok(asked == 1, "ask: a question instead")
local oldDead = _G.UnitIsDeadOrGhost
_G.UnitIsDeadOrGhost = function() return 1 end
Q.LeaveRaid()
ok(asked == 1, "leaving as a ghost (corpse run): no question")
_G.UnitIsDeadOrGhost = function() return nil end
Q.LeaveRaid()
ok(asked == 2, "leaving alive: a question to reload")
_G.UnitIsDeadOrGhost = oldDead
if env then env.CreateQuestionDialog = oldEnvQD end
_G.CreateQuestionDialog = oldQD

-- the recommended button's settings, by hand (as its click does)
C.perf.raidfx, C.perf.raidfxwhere = "0", "off"
C.questing.raid = "keep"
okb, err = pcall(function() O:Rebuild("straid") end)
ok(okb, "the page rebuilds with everything off: " .. tostring(err))

_G.IsInInstance = oldII
C.questing.raid, C.questing.pfquest = oldRaid, oldOn

-- the sidebar: Settings above UI layouts
local first, second
for _, grp in ipairs(O.groups or {}) do
  if not first then first = grp.header.text.text elseif not second then second = grp.header.text.text end
end
-- (10 Dec 2026: Home leads the list without a row; Settings is the first row)
local third = O.groups[3] and O.groups[3].name
ok(first == "Home" and second == "Settings" and third == "Layouts & Art", "Settings sits above Layouts & Art (" .. tostring(second) .. ", " .. tostring(third) .. ")")
