-- pfUI Octo: the loot keys, one click and master looting (modules/autoloot.lua, 10 Dec 2026), run by tests\run.lua
-- after tests\autoloot.lua. A small made-up client and server: one loot request at a time (a second one is refused,
-- as the real client does), an answer after the latency, ClassicAPI's silent walk, master loot rules.
local ok = octo_ok
local AL = pfUI.autoloot
if not AL or not AL.Key then ok(false, "Auto Loot has the loot key (AL.Key)") return end
local S, st = pfUI_config.autoloot, AL.state
ok(S.key == "1" and S.click == "1" and S.mlleave == "4" and S.mlopen ~= nil and S.closewin == nil, "new settings have defaults, closewin is gone")

local saved, names = {}, { "C_Loot", "GetUnitSpeed", "UnitIsDeadOrGhost", "UnitAffectingCombat", "GetNetStats", "GetLootMethod",
  "GetLootThreshold", "GetNumRaidMembers", "GetNumPartyMembers", "UnitIsUnit", "GetNumLootItems", "LootSlot", "LootSlotIsCoin",
  "GetLootSlotInfo", "GetLootSlotLink", "GiveMasterLoot", "GetMasterLootCandidate", "CloseLoot", "LootAllCorpses", "WhoDidIt",
  "GetContainerNumSlots", "GetContainerItemLink", "UnitExists", "UnitIsDead", "UnitGUID", "C_UnitAuras", "event", "arg1", "GetItemInfo" }
for _, k in ipairs(names) do saved[k] = rawget(_G, k) end
local set = {}
for k, v in pairs(S) do set[k] = v end
local LF = pfUI.lootfilter
local lfActive, slotBoP, lfLeaves = LF.Active, AL.SlotBoP, LF.Leaves
LF.Leaves = nil -- (LF.Active alone decides in the tests below)

local LAT = .2
local looks = 0
local mute, freeing = 0, nil
local now, corpses, held, answer, open, scan, log, master, speed, combat, bag, drop
local function Fire(e, a)
  _G.event, _G.arg1 = e, a
  AL.driver:GetScript("OnEvent")()
end
local function Near()
  local out = {}
  for _, c in ipairs(corpses) do if (c.n > 0 or c.others) and not c.far then table.insert(out, { guid = c.guid }) end end
  return out
end
local function Find(g) for _, c in ipairs(corpses) do if c.guid == g then return c end end end
local function Count(c)
  c.n = 0
  for _, it in ipairs(c.items) do if not it.gone then c.n = c.n + 1 end end
end
local function Corpse(guid, ...)
  local c = { guid = guid, items = { ... } }
  Count(c)
  table.insert(corpses, c)
end
local function Coin() return { coin = true } end
local function Item(id, q, bop) return { id = id, q = q, bop = bop } end
local HEX = { [0] = "9d9d9d", "ffffff", "1eff00", "0070dd", "a335ee" }
local function Link(it) return "|cff" .. HEX[it.q] .. "|Hitem:" .. it.id .. ":0:0:0|h[Item" .. it.id .. "]|h|r" end
local function Over(it) return master and it.q and it.q >= _G.GetLootThreshold() end
-- the server: at or over the threshold only GiveMasterLoot works
local function Take(c, it, how)
  if it.gone then return end
  if Over(it) and how ~= "give" then return end
  it.gone = true
  table.insert(log, (it.coin and "coin" or it.id) .. (how == "give" and "g" or ""))
  Count(c)
end
local function World(o)
  now, corpses, held, answer, open, scan, log = 1000, {}, nil, nil, nil, nil, {}
  master, speed, combat, bag, drop = o and o.master, 0, false, 10, 0
  mute, freeing = 0, nil
  Mock.now = now
  Fire("PLAYER_LEAVING_WORLD") Fire("PLAYER_ENTERING_WORLD")
  st.manual, st.settleUntil, st.stopAt, st.want, st.due = false, 0, nil, nil, nil
  st.runs, st.nextAt, st.recordUntil = 0, 0, 0
end
local function StartScan(take, max)
  if scan then return false end
  looks = looks + 1
  -- as ClassicAPI does: the corpse the game has just asked for itself is taken for the walk's own, its window is hidden
  if held then held, answer = nil, nil end
  local list = {}
  for _, c in ipairs(corpses) do if (c.n > 0 or c.others) and not c.far and (not max or table.getn(list) < max) then table.insert(list, c) end end
  scan = { list = list, take = take, at = now, res = {} }
  return true
end
_G.C_Loot = {
  GetNearbyLootableUnits = Near,
  IsScanInProgress = function() return scan ~= nil end,
  GetLastScanResults = function() return st.testres end,
  LootAllCorpses = function(max) return StartScan(true, max) end,
  ScanNearbyLoot = function() return StartScan(false) end,
  LootUnit = function(g)
    if held or scan or speed > 0 then return end
    if open then _G.CloseLoot() end
    if drop > 0 then drop = drop - 1 return end -- the client swallowed it
    looks = looks + 1
    held, answer = g, now + LAT
    if mute > 0 then mute, answer = mute - 1, nil end -- the server never answers: held for good
  end,
  -- as ClassicAPI does: with its window open the item is taken at once; else the corpse is asked for, and a request
  -- that goes unanswered is let go after a while
  LootUnitItem = function(g, id)
    if not (open and open.guid == g) then
      if freeing then return false end
      if not held then _G.C_Loot.LootUnit(g) end
      if held ~= g then return false end
      freeing = { guid = g, at = now + 1 }
      return true
    end
    local c = Find(g)
    for _, it in ipairs(c.items) do if it.id == id and not it.gone then Take(c, it) return true end end
    return false
  end,
}
_G.GetUnitSpeed = function() return speed end
_G.UnitIsDeadOrGhost = function() return false end
_G.UnitAffectingCombat = function() return combat end
_G.GetNetStats = function() return 0, 0, 100, 100 end
_G.GetNumRaidMembers = function() return master and 10 or 0 end
_G.GetNumPartyMembers = function() return 0 end
_G.GetLootMethod = function() if not master then return "freeforall" end return "master", master == "me" and 0 or nil, master == "me" and 3 or 5 end
_G.GetLootThreshold = function() return 2 end
_G.UnitIsUnit = function(a, b) return a == "raid3" and b == "player" end
_G.GetItemInfo = function() end
_G.GetNumLootItems = function() return open and table.getn(open.items) or 0 end
_G.LootSlotIsCoin = function(i) return open and open.items[i] and open.items[i].coin and not open.items[i].gone end
_G.GetLootSlotInfo = function(i)
  local it = open and open.items[i]
  if it and not it.gone then return "tex", "name", 1, it.q or 0 end
end
_G.GetLootSlotLink = function(i) local it = open and open.items[i] if it and it.id and not it.gone then return Link(it) end end
_G.LootSlot = function(i) if open then Take(open, open.items[i]) end end
_G.GiveMasterLoot = function(i, c) if open and c == 4 then Take(open, open.items[i], "give") bag = bag - 1 end end
_G.GetMasterLootCandidate = function(c) if c == 4 then return (UnitName("player")) end return c < 8 and "Raider" .. c or nil end
_G.CloseLoot = function()
  -- (with no window open a held request stays held)
  if open then held, answer, open = nil, nil, nil Fire("LOOT_CLOSED") end
end
_G.GetContainerNumSlots = function(b) return b == 0 and 16 or 0 end
_G.GetContainerItemLink = function(b, s) return s > bag and "item" or nil end
AL.SlotBoP = function(i) return open and open.items[i] and open.items[i].bop and true or false end
LF.Active = function() return false end

-- .05 s at a time, as the game's OnUpdate does
local function Run(sec, moving)
  local stop = now + sec
  while now < stop - .001 do
    now = now + .05
    Mock.now = now
    if scan and now >= scan.at + LAT then
      local c = table.remove(scan.list, 1)
      if c then
        local e = { guid = c.guid, coin = 0, items = {} }
        for _, it in ipairs(c.items) do
          if not it.gone then
            if it.coin then e.coin = 50 else table.insert(e.items, { itemID = it.id, count = 1, link = not it.unseen and Link(it) or nil }) end
          end
        end
        table.insert(scan.res, e)
        if scan.take then for _, it in ipairs(c.items) do Take(c, it) end end
        scan.at = now
      end
      if not scan.list[1] then
        st.testres = scan.res
        scan = nil
        Fire("LOOT_SCAN_COMPLETED")
      end
    end
    if freeing and (open or now >= freeing.at) then
      if not open and held == freeing.guid and not answer then held = nil end
      freeing = nil
    end
    if held and answer and now >= answer then
      open, answer = Find(held), nil
      held = nil
      Fire("LOOT_OPENED")
    end
    AL.Step(now, moving or false)
  end
end
-- a right-click on a corpse: the client asks, when it can
local function Click(g, dead)
  _G.UnitIsDead = function() return dead and true or false end
  _G.UnitExists = function() return true end
  _G.C_UnitAuras = rawget(_G, "C_UnitAuras") or {}
  _G.UnitGUID = function() return g end
  local lib = pfUI.api.libclient
  local real = lib.GUID
  lib.GUID = function() return g end
  Fire("GLOBAL_MOUSE_DOWN", "RightButton") Fire("GLOBAL_MOUSE_UP", "RightButton")
  lib.GUID = real
  if not (Find(g) and Find(g).far) then _G.C_Loot.LootUnit(g) end
end
local function Log() return table.concat(log, " ") end

-- ------------------------------------------------------------------ the key
for k, v in pairs({ enable = "0", key = "1", click = "1", mlleave = "4", mlopen = "0", combat = "1", death = "1", stop = "1", chat = "0" }) do S[k] = v end
local dll, api = 0, _G.C_Loot.LootAllCorpses
_G.LootAllCorpses = function() dll = dll + 1 end
World()
ok(_G.LootAllCorpses == AL.GlobalKey and _G.C_Loot.LootAllCorpses == AL.CapiKey, "the DLLs' loot functions are taken over at login")
AL.Hook()
ok(AL.origGlobal ~= AL.GlobalKey and AL.origCapi == api, "...once")
Corpse("0xA", Coin(), Item(1, 1)) Corpse("0xB", Item(2, 0), Item(3, 4))
_G.LootAllCorpses()
Run(2)
ok(Log() == "coin 1 2 3" and dll == 0 and not open, "key, Auto Loot off, alone: every corpse looted (" .. Log() .. ")")
World() Corpse("0xA", Item(1, 1)) Corpse("0xB", Item(2, 1))
_G.LootAllCorpses(1) Run(2)
ok(Log() == "1", "the Loot Corpse key: one corpse")
World() Corpse("0xA", Item(1, 1))
speed = 7 _G.LootAllCorpses() Run(1, true)
ok(Log() == "", "key while running: nothing yet")
speed = 0 Run(1)
ok(Log() == "1", "...and looted when you stop")
World() Corpse("0xA", Item(1, 1))
speed = 7 _G.LootAllCorpses() Run(7, true) speed = 0 Run(1)
ok(Log() == "", "...but not seconds later")
World() combat = true Corpse("0xA", Item(1, 1)) S.combat = "0" _G.C_Loot.LootAllCorpses() Run(1)
ok(Log() == "1", "ClassicAPI's loot key too, also in combat")
S.combat = "1"
World() S.key = "0" _G.LootAllCorpses() S.key = "1"
ok(dll == 1, "switched off: the DLL's own function runs")
do
  local c = _G.C_Loot
  _G.C_Loot = nil
  _G.LootAllCorpses()
  ok(dll == 2, "without ClassicAPI: the DLL's own function runs")
  _G.C_Loot = c
end
World() _G.LootAllCorpses()
ok(not st.walking and not st.want and st.runs == 0, "nothing there: no pass")
-- a big pile takes longer than any timer
World() for i = 1, 60 do Corpse("0xP" .. i, Item(i, 1)) end
_G.LootAllCorpses() Run(8)
ok(st.walking, "60 corpses: still the same pass after 8 s")
Run(10)
ok(table.getn(log) == 60 and not st.walking, "...and all of them looted")
-- a window that is open
World() Corpse("0xA", Item(1, 1)) Corpse("0xB", Item(2, 1))
Click("0xA") Run(.5)
ok(open and open.guid == "0xA" and st.manual, "a corpse you opened")
_G.LootAllCorpses() Run(1.5)
ok(Log() == "1 2" and not open, "key with a window open: it is emptied, then the rest")

-- the loot filter decides for the key too
LF.Active = function() return true end
local keep = LF.Keep
LF.Keep = function(it) if it.id == 7 then return false, "grey" end if it.id == 8 then return true, "Quest items" end return true end
World() Corpse("0xA", Coin(), Item(7, 0)) Corpse("0xB", Item(7, 0)) Corpse("0xC", Item(7, 0), Item(5, 1), Item(8, 1, true))
_G.LootAllCorpses() Run(4)
table.sort(log, function(a, b) return tostring(a) < tostring(b) end)
ok(Log() == "5 8 coin", "key with the loot filter: coins, the cloth, the quest item that binds; greys stay (" .. Log() .. ")")
ok(not open and not st.walking, "...and no window stays")
LF.Active, LF.Keep = function() return false end, keep

-- ------------------------------------------------------------- master looter
World({ master = "me" })
ok(AL.IAmMaster() and AL.Threshold() == 2, "you are the master looter (raid)")
Corpse("0xA", Coin(), Item(1, 1), Item(40, 4, true)) Corpse("0xB", Item(2, 1)) Corpse("0xC", Item(41, 3), Item(42, 4, true)) Corpse("0xD", Item(43, 2))
_G.LootAllCorpses() Run(3)
ok(open and open.guid == "0xA" and Log() == "coin 1 2", "key as master looter: trash taken, the first corpse to hand out stays open (" .. Log() .. ")")
Run(5)
ok(open and open.guid == "0xA", "...for as long as you need")
_G.LootAllCorpses() Run(1)
ok(open and open.guid == "0xC" and Log() == "coin 1 2 41g", "the key again: the next one; what doesn't bind is yours")
_G.CloseLoot() Run(2)
ok(not open and Log() == "coin 1 2 41g 43g" and not st.hand, "closed by hand: on to the last, which needs nothing more (" .. Log() .. ")")
-- giving out the last item closes it
World({ master = "me" }) Corpse("0xA", Item(40, 4, true)) Corpse("0xB", Item(42, 4, true))
_G.LootAllCorpses() Run(2)
Take(open, open.items[1], "give") Run(1.5)
ok(open and open.guid == "0xB", "an emptied window closes itself and the next opens")
-- bags full
World({ master = "me" }) bag = 0 Corpse("0xA", Item(41, 3)) _G.LootAllCorpses() Run(2)
ok(open and Log() == "", "bags full: nothing is given to you, the window stays")
-- an item the client has never seen
World({ master = "me" }) Corpse("0xA", Item(41, 3)) corpses[1].items[1].unseen = true _G.LootAllCorpses() Run(2)
ok(Log() == "41g", "an item the client has never seen is looked at")
S.mlleave = "all"
World({ master = "me" }) Corpse("0xA", Item(41, 3)) _G.LootAllCorpses() Run(2)
ok(open and Log() == "", "leave everything: you hand it out")
-- which quality stays (41 blue, 43 green, 44 epic; none of them binds)
local thr = 2
_G.GetLootThreshold = function() return thr end
for _, t in ipairs({ { "4", 2, "1 41g 43g" }, { "3", 2, "1 43g" }, { "0", 2, "1 41g 43g 44g" }, { "all", 2, "1" }, { "3", 4, "1 43" }, { "4", 4, "1 41 43" } }) do
  for _, auto in ipairs({ false, true }) do
    S.mlleave, thr, S.enable = t[1], t[2], auto and "1" or "0"
    World({ master = "me" })
    Corpse("0xA", Item(1, 1), Item(44, 4)) Corpse("0xB", Item(41, 3)) Corpse("0xC", Item(43, 2))
    if auto then AL.Want("death", .1) Run(5) else
      _G.LootAllCorpses() Run(3)
      for i = 1, 3 do if open then _G.LootAllCorpses() Run(2) end end
    end
    table.sort(log, function(a, b) return tostring(a) < tostring(b) end)
    ok(Log() == t[3], "leave " .. t[1] .. ", threshold " .. t[2] .. (auto and ", automatic" or ", key") .. ": " .. Log())
    if auto then ok(not open and not st.hand, "...and no window is left open") end
  end
end
thr, S.mlleave, S.enable = 2, "4", "0"
-- WhoDidIt hands out
_G.WhoDidIt = { AutoML = { On = function() return true end } }
World({ master = "me" }) Corpse("0xA", Item(41, 3)) _G.LootAllCorpses() Run(2)
ok(open and Log() == "", "WhoDidIt's auto master looting on: nothing given here")
_G.WhoDidIt = nil
-- by itself
S.enable = "1"
World({ master = "me" }) Corpse("0xA", Item(1, 1), Item(40, 4, true))
AL.Want("death", .1) Run(3)
ok(not open and Log() == "1", "automatic, opening off: no window pops up")
local runs = st.runs
AL.Want("stop", .1) Run(1)
ok(st.runs == runs, "...and the same corpse isn't asked about at every stop")
S.mlopen = "1"
World({ master = "me" }) combat = true Corpse("0xA", Item(1, 1), Item(40, 4, true))
AL.Want("death", .1) Run(3)
ok(not open and Log() == "1", "opening on, in a fight: not now")
combat = false Fire("PLAYER_REGEN_ENABLED") Run(3)
ok(open and open.guid == "0xA", "...the fight is over: it opens")
_G.CloseLoot() AL.Want("stop", .1) Run(2)
ok(not open, "closed: it doesn't come back by itself")
_G.LootAllCorpses() Run(2)
ok(open, "...but with the key")
S.mlopen = "0"
-- someone else
World({ master = "other" }) Corpse("0xA", Coin(), Item(1, 1), Item(40, 4))
_G.LootAllCorpses() Run(3)
ok(Log() == "coin 1" and not open and not st.hand, "someone else is master looter: yours taken, no window (" .. Log() .. ")")

-- ---------------------------------------------------------------- one click
for _, who in ipairs({ "me", "other" }) do
  for _, t in ipairs({ 0, .05, .1, .2, .3, .5, .8, 1.2 }) do
    World({ master = who })
    for i = 1, 4 do Corpse("0xT" .. i, Item(i, 1)) end
    Corpse("0xA", Item(40, 4, true))
    AL.Want("stop", .05) Run(.1 + t)
    Click("0xA")
    Run(3)
    ok(open and open.guid == "0xA" and st.manual, "one click " .. t .. " s into a pass opens the corpse (master looter: " .. who .. ")")
    Run(5)
    ok(open ~= nil, "...and it stays open")
  end
end
World({ master = "me" }) Corpse("0xA", Item(40, 4, true)) drop = 2
Click("0xA") Run(3)
ok(open, "a click the game lost twice: asked again")
World({ master = "me" }) Corpse("0xA", Item(40, 4, true)) Corpse("0xB", Item(42, 4, true))
Click("0xA") Run(1) Click("0xB") Run(2)
ok(open and open.guid == "0xB", "from one open corpse to the next")
_G.CloseLoot() Run(3)
ok(not open, "closed: it stays closed")
-- a corpse a few steps away: the game walks you there and asks by itself; a pass must not come in between
for _, filter in ipairs({ false, true }) do
  LF.Active = function() return filter end
  LF.Keep = function() return not filter, "grey" end
  for _, lag in ipairs({ 0, .1, .15 }) do
    World({ master = "other" })
    Corpse("0xA", Item(7, 0), Item(40, 4))
    corpses[1].far = true
    Click("0xA", true)
    speed = 7 Run(1, true)
    ok(st.click and st.click.far, "a corpse out of reach: the click is remembered on the way")
    corpses[1].far, speed = nil, 0
    Run(lag) _G.C_Loot.LootUnit("0xA") Run(2)
    ok(open and open.guid == "0xA" and st.manual, "walked up to a corpse: its window opens and stays (filter " .. tostring(filter) .. ", " .. lag .. " s)")
    _G.CloseLoot()
  end
end
World({ master = "other" }) Corpse("0xA", Item(1, 1)) corpses[1].far = true
Click("0xA", true) speed = 7 Run(1, true) speed = 0 Run(2)
ok(not st.click, "you stopped somewhere else: the click is forgotten")
World({ master = "other" }) Click("0xZ") ok(not st.click, "a living mob out of reach: not remembered")
-- a corpse whose loot is someone else's stays lootable: not knelt at again at every stop
LF.Active = function() return true end
World({ master = "other" }) Corpse("0xA") corpses[1].others = true
AL.Want("stop", .05) Run(1)
do
  local n = looks
  for i = 1, 4 do AL.Want("stop", .05) Run(2) end
  ok(n > 0 and looks == n, "a corpse with nothing for you is looked at once, not at every stop")
end
-- (10 Dec 2026) the loot filter's pass: one look at each corpse, no scan before it, and you always come first
do
  local scans = 0
  local sc = _G.C_Loot.ScanNearbyLoot
  _G.C_Loot.ScanNearbyLoot = function() scans = scans + 1 return sc() end
  LF.Keep = function(it) if it.id == 7 then return false, "grey" end return true end
  World({ master = "other" })
  for i = 1, 5 do Corpse("0xT" .. i, Coin(), Item(i, 1), Item(7, 0)) end
  looks = 0
  AL.Want("death", .1) Run(4)
  ok(looks == 5 and scans == 0 and table.getn(log) == 10, "filter: each corpse opened once, no scan first (" .. looks .. " looks, " .. Log() .. ")")
  -- clicked at any moment of the pass, whichever corpse: it ends open, and stays
  for t = 0, 24 do
    for _, g in ipairs({ "0xT1", "0xT3", "0xT5" }) do
      World({ master = "other" })
      for i = 1, 5 do Corpse("0xT" .. i, Item(i, 1), Item(40, 4)) end
      AL.Want("stop", .05) Run(.1 + t * .05)
      Click(g) Run(3)
      if not (open and open.guid == g and st.manual) then ok(false, "filter: " .. g .. " clicked " .. t * .05 .. " s into a pass opens") end
      _G.CloseLoot()
    end
  end
  ok(true, "filter: a corpse clicked at any moment of a pass opens")
  -- a cast begun during the pass is not broken by the next corpse
  World({ master = "other" }) for i = 1, 5 do Corpse("0xT" .. i, Item(i, 1)) end
  AL.Want("death", .05) Run(.2) Fire("SPELLCAST_START") Run(.4)
  local n = looks
  Run(2)
  ok(looks == n, "a cast begun during a pass: no corpse is asked for meanwhile")
  Fire("SPELLCAST_STOP") Run(4)
  ok(table.getn(log) == 5, "...and the rest after it (" .. Log() .. ")")
  -- the server never answers: looting is not stuck for good
  World({ master = "other" }) Corpse("0xA", Item(1, 1)) Corpse("0xB", Item(2, 1)) mute = 1
  AL.Want("death", .05) Run(16)
  ok(table.getn(log) == 2 and not held, "an unanswered request is let go and the corpse tried again (" .. Log() .. ")")
  World({ master = "other" }) Corpse("0xA", Item(40, 4)) mute = 1
  Click("0xA") Run(6)
  ok(open and open.guid == "0xA", "your click the server never answered: it opens in the end")
  -- a corpse that becomes lootable while you stand there, with no event
  World({ master = "other" }) Corpse("0xA", Item(1, 1)) Run(2)
  ok(Log() == "1", "a corpse nobody told us about is found by itself")
  World({ master = "other" }) bag = 10 Corpse("0xA", Item(1, 1)) drop = 99 looks = 0 Run(60)
  ok(st.tried["0xa"].n <= 3, "...and not asked for for ever (" .. st.tried["0xa"].n .. ")")
  ok(not AL.Unseen(), "no window of ours about")
  local tr = pfUI_cache and pfUI_cache.loottrace
  ok(type(tr) == "table" and table.getn(tr) > 10 and table.getn(tr) <= 300, "the last steps are written down")
  _G.C_Loot.ScanNearbyLoot = sc
  LF.Keep = function() return false, "grey" end
end
-- (22 Dec 2026, video + the user's trace) a corpse just emptied is not asked again while the server still shows it lootable
for _, how in ipairs({ "click", "pass" }) do
  LF.Active = function() return true end
  local lfk = LF.Keep
  LF.Keep = function() return true end
  World() Corpse("0xA", Item(1, 1))
  if how == "click" then Click("0xA") else AL.Want("death", .05) end
  Run(.5) corpses[1].others = true -- (the flag has not gone yet)
  if open then _G.CloseLoot() end
  local n = looks
  AL.Want("stop", .05) Run(1)
  ok(Log() == "1" and looks == n, "emptied by a " .. how .. ": not asked again at once (" .. looks - n .. " more)")
  Run(14)
  ok(looks > n, "...still lootable later: looked at again")
  LF.Keep = lfk
end
-- (22 Dec 2026) five mobs in a pile: everything in one
do
  local act, leaves, lfkeep = LF.Active, LF.Leaves, LF.Keep
  LF.Keep = function() return true end
  local shift = _G.IsShiftKeyDown
  local held = false
  _G.IsShiftKeyDown = function() return held end
  local sweeps = 0
  local orig = AL.origCapi
  AL.origCapi = function(m) sweeps = sweeps + 1 return orig(m) end
  LF.Active, LF.Leaves = function() return true end, function() return false end
  local function Pile(o)
    World(o)
    sweeps = 0
    for i = 1, 5 do Corpse("0xF" .. i, Coin(), Item(i, 0)) end
  end
  local function Go(sec) -- with the driver's own OnUpdate, which shuts the window
    for i = 1, sec * 10 do Run(.1) _G.arg1 = .1 AL.driver:GetScript("OnUpdate")() end
    _G.arg1 = nil
  end
  Pile() AL.Want("death", .05) Go(3)
  ok(table.getn(log) == 10 and sweeps == 1, "a death: the pile in one area loot (" .. sweeps .. ", " .. Log() .. ")")
  local keepdeath, keepstop = S.death, S.stop
  S.death, S.stop = "0", "0" -- (nothing else may start a pass)
  Pile() Click("0xF2") Go(3)
  ok(table.getn(log) == 10 and sweeps == 1 and not open, "one click: that corpse and the pile (" .. sweeps .. ", " .. Log() .. ")")
  Pile() held = true Click("0xF2") Go(3)
  ok(open and sweeps == 0, "Shift: only that corpse, its window stays")
  held = false _G.CloseLoot()
  Pile() S.enable = "0" Click("0xF2") Go(3)
  ok(sweeps == 0, "Auto Loot off: a click opens only its corpse")
  _G.CloseLoot() S.enable = "1"
  -- the master looter: the area loot takes the trash, what is to hand out stays
  S.mlopen = "0"
  Pile({ master = "me" }) Corpse("0xG", Item(40, 4, true)) AL.Want("death", .05) Go(3)
  ok(table.getn(log) == 10 and sweeps == 1 and Find("0xG").n == 1, "master looter: the pile in one area loot, the epic stays (" .. Log() .. ")")
  Pile({ master = "me" }) Corpse("0xG", Item(9, 1), Item(40, 4, true)) Click("0xG") Go(2)
  ok(open and open.guid == "0xG" and Log() == "9", "master looter, clicked: the epic waits in its window")
  _G.CloseLoot() Go(3)
  ok(table.getn(log) == 11 and sweeps == 1 and not open and Find("0xG").n == 1, "...closed: the rest in one area loot, it does not open again (" .. Log() .. ")")
  S.death, S.stop = keepdeath, keepstop
  LF.Active, LF.Leaves, LF.Keep, AL.origCapi, _G.IsShiftKeyDown = act, leaves, lfkeep, orig, shift
end
-- (22 Dec 2026) once a session: your rules leave loot
do
  local act, leaves, lfkeep, list = LF.Active, LF.Leaves, LF.Keep, LF.List
  local env = getfenv(AL.LeftBy)
  local ask, unshown = rawget(env, "CreateQuestionDialog"), rawget(_G, "pfQuestionDialog")
  _G.pfQuestionDialog = nil
  local shown, text, yes = 0
  env.CreateQuestionDialog = function(t, y) shown, text, yes = shown + 1, t, y[2] end
  local rule = { on = "1", act = "skip", name = "Grey items" }
  LF.List = function() return { rule } end
  LF.Leaves = function() return rule.on == "1" end
  LF.Active = LF.Leaves
  LF.Keep = function(it) if rule.on == "1" and it.id == 7 then return false, "Grey items" end return true end
  local function Fresh(o) if pfUI_cache then pfUI_cache.lootremind = nil end st.reminded, st.remind = nil, nil World(o) end
  local take, ml, open0 = S.grouptake, S.mlleave, S.mlopen
  S.grouptake, S.mlopen = "all", "0"
  Fresh() Corpse("0xA", Item(1, 1)) AL.Want("death", .05) Run(2)
  ok(shown == 0, "nothing left behind: no reminder")
  Fresh() combat = true Corpse("0xA", Item(1, 1), Item(7, 0)) AL.Want("death", .05) Run(2)
  ok(shown == 0 and st.remind, "a rule left something in a fight: not now")
  combat = false Run(1)
  ok(shown == 1 and string.find(text, "Loot Filter: Grey items", 1, true), "...after it, with the rule's name (" .. tostring(text) .. ")")
  Corpse("0xB", Item(7, 0)) AL.Want("death", .05) Run(2)
  ok(shown == 1, "...and once only")
  Fire("PLAYER_LEAVING_WORLD") st.reminded = nil Fire("PLAYER_ENTERING_WORLD")
  Corpse("0xC", Item(7, 0)) AL.Want("death", .05) Run(3)
  ok(shown == 1, "a /reload is the same session")
  pfUI_cache.lootremind[(UnitName("player"))] = time() - 600
  st.reminded = nil Fire("PLAYER_ENTERING_WORLD") Corpse("0xD", Item(7, 0)) AL.Want("death", .05) Run(3)
  ok(shown == 2, "a new login reminds again")
  yes() Run(3)
  ok(rule.on == "0" and Find("0xD").n == 0, "Switch off: the rule is off and what it left is looted")
  S.remind = "0" rule.on = "1"
  Fresh() Corpse("0xA", Item(7, 0)) AL.Want("death", .05) Run(3)
  ok(shown == 2, "reminder switched off: none")
  S.remind, rule.on = "1", "0"
  -- master looter
  S.mlleave = "4" Fresh({ master = "me" }) Corpse("0xA", Item(1, 1), Item(44, 4)) AL.Want("death", .05) Run(3)
  ok(shown == 2, "master looter, the standard: no reminder")
  S.mlleave = "3" Fresh({ master = "me" }) Corpse("0xA", Item(1, 1), Item(41, 3)) AL.Want("death", .05) Run(3)
  ok(shown == 3 and string.find(text, "blues and epics", 1, true), "master looter who leaves blues too: reminded")
  yes() ok(S.mlleave == "4", "...and back to the standard")
  S.grouptake = "green" Fresh({ master = "other" }) Corpse("0xA", Item(1, 1)) AL.Want("death", .05) Run(3)
  ok(shown == 4 and string.find(text, "greens and better", 1, true), "in a group only greens: reminded")
  S.grouptake, S.mlleave, S.mlopen = take, ml, open0
  env.CreateQuestionDialog = ask
  _G.pfQuestionDialog = unshown
  st.reminded, st.remind = nil, nil
  LF.Active, LF.Leaves, LF.Keep, LF.List = act, leaves, lfkeep, list
end
-- our request got no answer, you clicked another corpse: its window is yours
do
  LF.Active = function() return true end
  local lfk = LF.Keep
  LF.Keep = function() return false, "grey" end
  World({ master = "other" }) Corpse("0xA", Item(7, 0)) mute = 1
  AL.Want("death", .05) Run(.8)
  ok(st.opening == "0xA", "our request waits for an answer")
  Corpse("0xB", Item(8, 0)) Click("0xB")
  open, held, answer = Find("0xB"), nil, nil
  Fire("LOOT_OPENED")
  ok(st.manual and open, "the window of the corpse you clicked meanwhile stays yours")
  Run(2)
  ok(open and open.guid == "0xB", "...and open")
  st.lookedAt = GetTime()
  Fire("UI_ERROR_MESSAGE", "Inventory is full.")
  local tr = pfUI_cache.loottrace
  ok(string.find(tr[table.getn(tr)], "Inventory is full", 1, true), "the server's reason is in the trace")
  _G.CloseLoot()
  LF.Keep = lfk
end
-- the key says what it left
World({ master = "other" }) Corpse("0xA", Item(7, 0), Item(40, 4))
do
  local said
  local say = AL.SayLeft
  AL.SayLeft = function(a, b, c) said = say(a, b, c) return said end
  S.mlopen = "0"
  _G.LootAllCorpses() Run(2)
  AL.SayLeft = say
  ok(said and string.find(said, "1x grey", 1, true) and string.find(said, "1x for the group", 1, true), "the key took nothing: it says why (" .. tostring(said) .. ")")
end
LF.Active, LF.Keep = function() return false end, keep
-- master looter in a fight: not opened and shut again and again
S.mlopen, S.enable = "1", "1"
World({ master = "me" }) combat = true Corpse("0xA", Item(40, 4, true))
AL.Want("death", .1) Run(2)
do
  local n = looks
  for i = 1, 4 do AL.Want("stop", .05) Run(2) end
  ok(looks == n and not open, "in a fight: loot to hand out is left alone")
end
combat = false Fire("PLAYER_REGEN_ENABLED") Run(3)
ok(open and open.guid == "0xA", "...and opened when the fight is over")
S.mlopen = "0"
World({ master = "me" }) Click("0xZ") Run(2)
ok(not open and not st.click, "a corpse with nothing in it, or a living mob: left alone")
World({ master = "me" }) Corpse("0xA", Item(40, 4, true)) drop = 9
Click("0xA") Run(6)
ok(not st.click, "it gives up in the end")
S.enable = "0"
World({ master = "me" }) Corpse("0xA", Item(40, 4, true)) drop = 1
Click("0xA") Run(2)
ok(open, "one click works with Auto Loot off")
S.click = "0"
World({ master = "me" }) Corpse("0xA", Item(40, 4, true)) drop = 1
Click("0xA") Run(2)
ok(not open, "...and not when it is switched off")

-- pfUI's loot window with an item the client has never seen: drawn, then again with its name
do
  -- (the module stops early in the mock without the unit menus)
  local menus = rawget(_G, "UnitPopupMenus")
  _G.UnitPopupMenus = { SELF = {}, PARTY = {}, PLAYER = {}, RAID = {} }
  _G.StaticPopupDialogs = rawget(_G, "StaticPopupDialogs") or {}
  _G.StaticPopupDialogs.CONFIRM_LOOT_DISTRIBUTION = _G.StaticPopupDialogs.CONFIRM_LOOT_DISTRIBUTION or {}
  local ran, why = pcall(pfUI.module.loot)
  ok(ran, "UpsiUI's loot module starts (" .. tostring(why) .. ")")
  _G.UnitPopupMenus = menus
  local L = pfUI.loot
  if L and L.UpdateLootFrame then
    local name, q
    local info = _G.GetLootSlotInfo
    _G.GetNumLootItems = function() return 1 end
    _G.GetLootSlotInfo = function(i) if i == 1 then return "tex", name, 1, q end end
    local good, err = pcall(L.UpdateLootFrame, L)
    ok(good and L.waiting, "loot window: an unseen item is no error and is waited for (" .. tostring(err) .. ")")
    name, q = "Sword", 4
    L.waiting = now - 1
    Mock.now = now
    _G.this = L
    L:GetScript("OnUpdate")()
    ok(not L.waiting and L.slots[1] and L.slots[1].quality == 4, "...then drawn with its name and colour")
    -- no slot at all, right after a corpse that had one: no empty box
    local alpha
    local sa = L.SetAlpha
    L.SetAlpha = function(_, v) alpha = v end
    local gn = _G.GetNumLootItems
    _G.this, _G.event, _G.arg1 = L, "LOOT_OPENED", nil
    L:GetScript("OnEvent")()
    ok(alpha == 1 and L:HasRows(), "a window with a row is seen (" .. tostring(alpha) .. ")")
    _G.GetNumLootItems = function() return 0 end
    _G.this = L
    L:GetScript("OnEvent")()
    ok(alpha == 0 and not L:HasRows(), "a window with nothing in it is not (" .. tostring(alpha) .. ")")
    _G.GetNumLootItems, L.SetAlpha = gn, sa
    _G.GetLootSlotInfo = info
  end
end

-- in a group, take (11 Dec 2026, Big Ouwl)
do
  local keep, party, active, lfkeep = S.grouptake, _G.GetNumPartyMembers, LF.Active, LF.Keep
  local R = pfUI.rules
  local info, match = R.Info, R.Match
  R.Info = function(l, _, _, c) return { link = l } end
  R.Match = function(_, i) return i.link == "quest" end
  LF.Active = function() return false end
  local raid = _G.GetNumRaidMembers
  _G.GetNumRaidMembers = function() return 0 end
  _G.GetNumPartyMembers = function() return 4 end
  local function D(q, link, th, bop) return (AL.Decide({ id = 1, link = link or "x", count = 1, quality = q, bop = bop }, th or 2, false)) end
  S.grouptake = "all"
  ok(not AL.GroupTake() and D(0) and D(1), "group, everything: greys and whites are taken as before")
  S.grouptake = "green"
  ok(AL.ItemMode(), "greens and better: corpse by corpse")
  ok(not D(0) and not D(1) and D(2, nil, 3), "greys and whites stay, greens under the threshold come")
  ok(D(1, "quest") and D(1, "quest", 2, true), "quest items always come, also when they bind")
  ok(not D(3, nil, 3), "over the threshold: still the group's")
  ok(D(nil), "quality not known yet: taken")
  S.grouptake = "coins"
  ok(not D(2, nil, 3) and D(1, "quest", 3), "only coins and quest items")
  LF.Active = function() return true end
  LF.Keep = function() return true, "Cloth" end
  ok(D(1), "a Take rule of the filter goes first")
  LF.Keep = function() return true end
  ok(not D(1), "no rule for it: left")
  LF.Active = function() return false end
  _G.GetNumPartyMembers = function() return 0 end
  ok(D(0) and not AL.GroupTake(), "alone nothing changes")
  S.grouptake, LF.Active, LF.Keep, R.Info, R.Match = keep, active, lfkeep, info, match
  _G.GetNumPartyMembers, _G.GetNumRaidMembers = party, raid
end

-- (18 Dec 2026, Лев: "doesn't take loot (especially quests)")
do
  local R = pfUI.rules
  local link, lfkeep, info, match, party = _G.GetLootSlotLink, LF.Keep, R.Info, R.Match, _G.GetNumPartyMembers
  local shift, count = _G.IsShiftKeyDown, _G.GetNumLootItems
  _G.GetNumLootItems = function() return open and table.getn(open.items) or 0 end
  _G.IsShiftKeyDown = function() return false end
  -- an item the client has never seen: no link until a moment after the first look
  local knownAt
  _G.GetLootSlotLink = function(i)
    local it = open and open.items[i]
    if it and it.unseen then
      knownAt = knownAt or now + .2
      if now < knownAt then return nil end
    end
    return link(i)
  end
  S.enable, S.mlopen = "1", "0"
  LF.Active = function() return true end
  LF.Keep = function(it) if it.id == 7 then return false, "grey" end return true end
  R.Info = function(l) return { link = l } end
  R.Match = function(_, i) return type(i.link) == "string" and string.find(i.link, "item:90:", 1, true) and true or false end
  World() Corpse("0xA", Coin(), Item(90, 1)) corpses[1].items[2].unseen = true
  AL.Want("death", .1) Run(4)
  ok(string.find(Log(), "90", 1, true) and not open, "filter on: a quest item never seen before is taken (" .. Log() .. ")")
  knownAt = nil
  World() Corpse("0xA", Item(90, 1), Item(7, 0)) corpses[1].items[1].unseen = true
  -- (first by an automatic pass: the grey one it leaves does not make it forget the other)
  AL.Want("death", .1) Run(2)
  ok(Log() == "90", "unseen quest item beside a grey one: still taken (" .. Log() .. ")")
  knownAt, S.death = nil, "0"
  World() Corpse("0xA", Item(90, 1), Item(7, 0)) corpses[1].items[1].unseen = true
  Click("0xA") Run(.6)
  _G.arg1 = .1 AL.driver:GetScript("OnUpdate")() Run(.3)
  _G.arg1 = .1 AL.driver:GetScript("OnUpdate")() Run(.3) _G.arg1 = nil
  ok(Log() == "90" and open and not st.veiled, "a window you opened: taken once it has a name, the grey one stays in sight (" .. Log() .. ")")
  S.death = "1"
  _G.CloseLoot()
  -- in a group: a white quest item that binds comes, an epic one (a boss' head) stays
  World() Corpse("0xA", Item(90, 1, true))
  _G.GetNumPartyMembers = function() return 4 end
  AL.Want("death", .1) Run(2)
  ok(Log() == "90", "in a group a quest item that binds is taken (" .. Log() .. ")")
  ok(not (AL.Decide({ id = 90, link = "item:90:", count = 1, quality = 4, bop = true }, 5, false)), "...an epic quest item that binds stays")
  ok((AL.Decide({ id = 7, link = "x", count = 1, quality = 0, quest = true }, 2, false)), "the slot's tooltip says quest item: taken, whatever the filter says")
  _G.GetNumPartyMembers = party
  -- the game's question for what we took: yes; for what you clicked: untouched
  local slots = {}
  local ls = _G.LootSlot
  _G.LootSlot = function(i) table.insert(slots, i) end
  st.bind = { [2] = GetTime() }
  Fire("LOOT_BIND_CONFIRM", 2) Fire("LOOT_BIND_CONFIRM", 3) Fire("LOOT_BIND_CONFIRM", 2)
  ok(table.getn(slots) == 1 and slots[1] == 2, "bind on pickup: yes once to our own, never to yours")
  _G.LootSlot = ls
  _G.GetLootSlotLink, LF.Keep, R.Info, R.Match, _G.IsShiftKeyDown = link, lfkeep, info, match, shift
  _G.GetNumLootItems = count
  LF.Active = function() return false end
end

open, held, scan = nil, nil, nil
Fire("PLAYER_LEAVING_WORLD")
AL.SlotBoP, LF.Active, LF.Leaves = slotBoP, lfActive, lfLeaves
for k in pairs(S) do if set[k] == nil then S[k] = nil end end
for k, v in pairs(set) do S[k] = v end
for _, k in ipairs(names) do _G[k] = saved[k] end
AL.origGlobal, AL.origCapi = nil, nil
st.manual, st.settleUntil, st.want, st.due, st.walking = nil, 0, nil, nil, nil

-- (17 Dec 2026) a window you open that we empty stays invisible; if something stays it shows again
do
  local lf = _G.pfLootFrame or CreateFrame("Frame", "pfLootFrame", UIParent)
  local a = 1
  local oldSet, oldGet = lf.SetAlpha, lf.GetAlpha
  lf.SetAlpha = function(_, v) a = v end
  AL.Veil(true)
  ok(a == 0, "veil hides the loot window")
  local gn, gi = _G.GetNumLootItems, _G.GetLootSlotInfo
  _G.GetNumLootItems = function() return 1 end
  _G.GetLootSlotInfo = function() return "Interface\\Icons\\INV_Ore_Copper_01" end
  ok(AL.LeftInWindow() == 1, "LeftInWindow counts a slot still full")
  AL.OnClosed(GetTime())
  ok(a == 1, "the loot window shows again when it closes")
  _G.GetNumLootItems, _G.GetLootSlotInfo = gn, gi
  lf.SetAlpha, lf.GetAlpha = oldSet, oldGet
end
