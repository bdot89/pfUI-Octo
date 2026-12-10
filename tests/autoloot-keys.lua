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
  "GetContainerNumSlots", "GetContainerItemLink", "UnitExists", "UnitGUID", "C_UnitAuras", "event", "arg1", "GetItemInfo" }
for _, k in ipairs(names) do saved[k] = rawget(_G, k) end
local set = {}
for k, v in pairs(S) do set[k] = v end
local LF = pfUI.lootfilter
local lfActive, slotBoP = LF.Active, AL.SlotBoP

local LAT = .2
local now, corpses, held, answer, open, scan, log, master, speed, combat, bag, drop
local function Fire(e, a)
  _G.event, _G.arg1 = e, a
  AL.driver:GetScript("OnEvent")()
end
local function Near()
  local out = {}
  for _, c in ipairs(corpses) do if c.n > 0 then table.insert(out, { guid = c.guid }) end end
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
  Mock.now = now
  Fire("PLAYER_LEAVING_WORLD") Fire("PLAYER_ENTERING_WORLD")
  st.manual, st.settleUntil, st.stopAt, st.want, st.due = false, 0, nil, nil, nil
  st.runs, st.nextAt, st.recordUntil = 0, 0, 0
end
local function StartScan(take, max)
  if scan or held then return false end
  local list = {}
  for _, c in ipairs(corpses) do if c.n > 0 and (not max or table.getn(list) < max) then table.insert(list, c) end end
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
    held, answer = g, now + LAT
  end,
  LootUnitItem = function(g, id)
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
  held, answer = nil, nil
  if open then open = nil Fire("LOOT_CLOSED") end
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
    if held and answer and now >= answer then
      open, answer = Find(held), nil
      held = nil
      Fire("LOOT_OPENED")
    end
    AL.Step(now, moving or false)
  end
end
-- a right-click on a corpse: the client asks, when it can
local function Click(g)
  _G.UnitExists = function() return true end
  _G.C_UnitAuras = rawget(_G, "C_UnitAuras") or {}
  _G.UnitGUID = function() return g end
  local lib = pfUI.api.libclient
  local real = lib.GUID
  lib.GUID = function() return g end
  Fire("GLOBAL_MOUSE_DOWN", "RightButton") Fire("GLOBAL_MOUSE_UP", "RightButton")
  lib.GUID = real
  _G.C_Loot.LootUnit(g)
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
  ok(ran, "pfUI's loot module starts (" .. tostring(why) .. ")")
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
    _G.GetLootSlotInfo = info
  end
end

open, held, scan = nil, nil, nil
Fire("PLAYER_LEAVING_WORLD")
AL.SlotBoP, LF.Active = slotBoP, lfActive
for k in pairs(S) do if set[k] == nil then S[k] = nil end end
for k, v in pairs(set) do S[k] = v end
for _, k in ipairs(names) do _G[k] = saved[k] end
AL.origGlobal, AL.origCapi = nil, nil
st.manual, st.settleUntil, st.want, st.due, st.walking = nil, 0, nil, nil, nil
