-- pfUI Octo: talent planner (modules/talentplan.lua, 4 Dec 2026), run by tests\run.lua:
-- octowow.st's talent code both ways, pasted links, the plan kept valid, learning one confirmed point at a time.
local ok = octo_ok
local C = pfUI_config
local TP = pfUI.talentplan
ok(TP and TP.Decode and TP.Encode and TP.Parse and TP.Next and TP.Pump, "talent planner loaded (pfUI.talentplan)")
if not TP then return end
ok(pfUI.gear and pfUI.gear.specs and pfUI.gear.specs.plan == TP and pfUI.gear.specs.Busy, "part of the talent spec changer")
local O = pfUI.octoui and pfUI.octoui.Options
ok(O and O.BUILD and O.BUILD.talentplan, "ItemRack > Talent planner page registered")
ok(pfUI_config.gear.planauto ~= nil and pfUI_config.gear.planask == "1", "defaults (planauto through UpdateConfigOptIn)")
local marked
for _, it in ipairs(pfUI.octonew.LIST) do if it.page == "talentplan" then marked = true end end
ok(marked, "NEW mark on the page")

-- the code: 3 bits a place, trailing A cut (worked by hand from the site's encoder)
local e = TP.Empty()
e[0] = 5
ok(TP.EncodeTree(e) == "o", "5 points in place 0 -> \"o\" (got " .. tostring(TP.EncodeTree(e)) .. ")")
ok(TP.EncodeTree(TP.Empty()) == "", "an empty tree is empty")
local t = TP.DecodeTree("o")
ok(t and t[0] == 5 and t[1] == 0 and t[27] == 0, "\"o\" -> 5 points in place 0")
-- every place, every value, both ways
local all = { TP.Empty(), TP.Empty(), TP.Empty() }
for p = 0, 27 do all[1][p] = math.mod(p, 6) all[2][p] = math.mod(p * 7, 8) all[3][p] = (p == 27) and 3 or 0 end
local back = TP.Decode(TP.Encode(all))
local same = back ~= nil
for tr = 1, 3 do for p = 0, 27 do if not back or back[tr][p] ~= all[tr][p] then same = false end end end
ok(same, "encode -> decode gives the same 84 places back (incl. the last 4 bits)")
ok(TP.Decode("abc") == nil and TP.Decode("a*b-c-d") == nil, "a broken code is refused")
-- the older one-piece code ending in "="
local _, _, whyNot = nil, nil, nil
local old = TP.Decode("oAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=")
ok(old and old[1][0] == 5 and old[2][0] == 0, "the older code ending in = reads too")

-- pasted links
local code, class = TP.Parse("  https://octowow.st/talents/warrior/?points=o-o-  ")
ok(code == "o-o-" and class == "warrior", "a link: code and class (got " .. tostring(code) .. ", " .. tostring(class) .. ")")
code = TP.Parse("https://octowow.st/talents/en/mage?foo=1&points=o%2Do%2D")
ok(code == "o-o-", "escaped dashes, a locale part and other fields")
local c2, _, why = TP.Parse("https://octowow.st/talents/rogue/")
ok(c2 == nil and why and string.find(why, "points"), "a link with no points says so")
ok(TP.Parse("hello there") == nil, "random text refused")
ok(TP.Parse("o-o-") == "o-o-", "the bare code")
ok(TP.Link("o--", "druid") == "https://octowow.st/talents/druid/?points=o--", "copy link")

-- a fake class: tree 1 has A (tier 1, col 1, 5 ranks), B (tier 2, col 2, 1 rank, needs A), C (tier 1, col 2, 3 ranks)
local talents = {
  [1] = { { "A", 1, 1, 5 }, { "B", 2, 2, 1, req = { 1, 1 } }, { "C", 1, 2, 3 } },
  [2] = { { "D", 1, 1, 5 } },
  [3] = { { "E", 1, 4, 2 } },
}
local rank = { [1] = { 0, 0, 0 }, [2] = { 0 }, [3] = { 0 } }
local points, sent, now, take = 0, {}, 100, true
local keep = {}
local function Stub(n, fn) keep[n] = { rawget(_G, n), rawget(pfUI.env, n) } _G[n] = fn pfUI.env[n] = fn end
Stub("GetNumTalents", function(tab) return table.getn(talents[tab]) end)
Stub("GetTalentInfo", function(tab, i)
  local d = talents[tab][i]
  local meets = true
  if d.req then meets = rank[tab][d.req[2] == 1 and 1 or 3] >= 5 end
  return d[1], "icon" .. d[1], d[2], d[3], rank[tab][i], d[4], nil, meets
end)
Stub("GetTalentPrereqs", function(tab, i) local d = talents[tab][i] if d.req then return d.req[1], d.req[2], 1 end end)
Stub("GetTalentTabInfo", function(tab)
  local n = 0
  for _, r in ipairs(rank[tab]) do n = n + r end
  return "Tree" .. tab, "tex", n, "bg"
end)
Stub("UnitCharacterPoints", function() return points end)
Stub("LearnTalent", function(tab, i)
  table.insert(sent, tab .. ":" .. i)
  if take then rank[tab][i] = rank[tab][i] + 1 points = points - 1 end
end)
Stub("GetTime", function() return now end)
Stub("UnitAffectingCombat", function() return nil end)
Stub("UnitClass", function() return "Warrior", "WARRIOR" end)

local g = TP.Grid(1)
ok(g[0] and g[0].name == "A" and g[5] and g[5].name == "B" and g[5].req == 0 and g[1].name == "C", "the client's talents by tier / column")

-- the plan stays one the game allows
local key = "main"
C.gear.plan = ""
ok(TP.Change(key, 1, 5, 1) == false, "B can't be planned before A is full")
for _ = 1, 5 do TP.Change(key, 1, 0, 1) end
ok(TP.Change(key, 1, 5, 1) == true, "B after 5 in A")
ok(TP.Change(key, 1, 0, -1) == false, "A can't drop under B's need")
ok(TP.Change(key, 1, 0, 1) == false, "no rank over the talent's")
local plain = { TP.Empty(), TP.Empty(), TP.Empty() }
ok(TP.Needs(plain, g, 1, 5) and TP.Needs(plain, g, 1, 0) == nil, "Needs: B locked in an empty plan, A open")
ok(TP.Needs(TP.Trees(key), g, 1, 5) == nil, "Needs reads the plan, not your talents: B open after 5 planned in A")
ok(TP.Change(key, 2, 0, 9) == true and TP.Trees(key)[2][0] == 5, "shift-click: all ranks")
local a, b, c = TP.Split(TP.Trees(key))
ok(a == 6 and b == 5 and c == 0, "plan 6/5/0 (got " .. a .. "/" .. b .. "/" .. c .. ")")

-- importing: the class must match, ranks fitted to the server's talents
ok(TP.Import(key, "https://octowow.st/talents/mage/?points=o--") == nil, "a mage build refused for a warrior")
local heavy = { TP.Empty(), TP.Empty(), TP.Empty() }
heavy[1][0] = 7 heavy[1][3] = 2 heavy[3][3] = 1
ok(TP.Import(key, "https://octowow.st/talents/warrior/?points=" .. TP.Encode(heavy)) == true, "a warrior build imported")
local tr = TP.Trees(key)
ok(tr[1][0] == 5 and tr[1][3] == 0 and tr[3][3] == 1, "ranks cut to the talent's max, places with no talent dropped")

-- learning: one point at a time, each seen before the next, main tree first
C.gear.plan = ""
for _ = 1, 5 do TP.Change(key, 1, 0, 1) end
TP.Change(key, 1, 5, 1)
TP.Change(key, 3, 3, 2)
points = 4
TP.Start(key, true)
for _ = 1, 10 do TP.Pump() end
ok(table.concat(sent, ",") == "1:1,1:1,1:1,1:1" and rank[1][1] == 4 and TP.run == nil, "4 points into A, then stop (sent " .. table.concat(sent, ",") .. ")")
points = 3
sent = {}
TP.Start(key, true)
for _ = 1, 10 do TP.Pump() end
ok(table.concat(sent, ",") == "1:1,1:2,3:1", "A's last rank, then B, then the other tree (sent " .. table.concat(sent, ",") .. ")")
-- a point the game does not take is never sent twice
rank[3][1] = 1
points = 1
take = false
sent = {}
TP.Start(key, true)
for _ = 1, 5 do TP.Pump() end
ok(table.getn(sent) == 1, "waiting for the rank: sent once")
now = now + 10
TP.Pump()
ok(table.getn(sent) == 1 and TP.run == nil, "gave up after the wait, nothing resent")
take = true

-- by itself: only with the option on, asks first for many points
local asked
Stub("CreateQuestionDialog", function(text, yes) asked = text end)
rank = { [1] = { 0, 0, 0 }, [2] = { 0 }, [3] = { 0 } }
points, sent = 8, {}
C.gear.planauto = "0"
TP.Check()
ok(table.getn(sent) == 0, "off: nothing learned")
C.gear.planauto = "1"
C.gear.planask = "1"
TP.declined = nil
TP.Check()
ok(table.getn(sent) == 0 and asked and string.find(asked, "8 talent points"), "8 free points: asks first")
C.gear.planask = "0"
TP.Check()
for _ = 1, 10 do TP.Pump() end
ok(table.getn(sent) == 8, "then learns them (sent " .. table.getn(sent) .. ")")
C.gear.planauto, C.gear.planask, C.gear.plan = "0", "1", ""

-- the device window: switched on again once, and a failure leaves the device's own menu
local GS = pfUI.gear.specs
ok(C.gear.specwinOn2 == "1" and C.gear.specwindow == "1", "the specs window is on at the device (user: old screen MUST STOP)")
ok(GS.frame and GS.frame.guide, "the specs window has the planner guide")
local said
Stub("GetGossipOptions", function() error("boom") end)
local keepMsg = DEFAULT_CHAT_FRAME.AddMessage
DEFAULT_CHAT_FRAME.AddMessage = function(_, m) said = m end
local gok = pcall(GS.OnGossip)
DEFAULT_CHAT_FRAME.AddMessage = keepMsg
ok(gok and said and string.find(said, "own menu"), "a failing specs window falls back to the device's own menu")

-- the window builds and paints
local okOpen, err = pcall(TP.Open)
ok(okOpen, "planner window opens (" .. tostring(err) .. ")")
if TP.frame then TP.frame:Hide() end

for n, v in pairs(keep) do _G[n] = v[1] pfUI.env[n] = v[2] end
