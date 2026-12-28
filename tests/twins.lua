-- UpsiUI: the two "Create Firestone" of OctoWoW (28 Dec 2026, Morlitanan), run by tests\run.lua.
local ok = octo_ok
local L = pfUI.layouts
local TW = L and L.twins
ok(TW and TW.Put, "the twin spells are in the layouts module")
if not TW then return end
local names = { "HasAction", "GetActionInfo", "GetActionText", "GetSpellName", "PickupSpell", "PlaceAction", "PickupAction", "ClearCursor", "CursorHasItem", "CursorHasSpell",
  "FindSpellBookSlotByID", "UnitClass", "GetTime", "GetContainerNumSlots", "GetContainerItemLink", "PickupContainerItem", "hooksecurefunc", "event", "arg1", "this" }
local keep = {}
for _, k in ipairs(names) do keep[k] = rawget(_G, k) end
local km, kept = pfUI.keymap and pfUI.keymap.ActionSpell, pfUI_cache.twins
pfUI_cache.twins = nil
local OFF, BUFF = 17951, 51692
local book = { { "Shadow Bolt", 686 }, { "Create Firestone", OFF }, { "Create Firestone", BUFF } }
local bar, cursor, now, bag = {}, nil, 1000, {}
_G.HasAction = function(s) return bar[s] ~= nil end
_G.GetActionInfo = function(s) if bar[s] then return bar[s][1], bar[s][2] end end
_G.GetActionText = function() end
_G.GetSpellName = function(i) if book[i] then return book[i][1], "" end end
_G.PickupSpell = function(i) cursor = { "spell", book[i][2] } end
-- (as the game: the event comes before the call is over)
local Fire
_G.PlaceAction = function(s) local old = bar[s] bar[s] = cursor cursor = old Fire("ACTIONBAR_SLOT_CHANGED", s) end
_G.PickupAction = function(s) cursor = bar[s] bar[s] = nil Fire("ACTIONBAR_SLOT_CHANGED", s) end
_G.ClearCursor = function() cursor = nil end
_G.CursorHasItem = function() return cursor and cursor[1] == "item" end
_G.CursorHasSpell = function() return cursor and cursor[1] == "spell" end
_G.FindSpellBookSlotByID = function(id) for i, b in ipairs(book) do if b[2] == id then return i, "spell" end end end
_G.GetTime = function() return now end
_G.GetContainerNumSlots = function(b) return b == 0 and 16 or 0 end
_G.GetContainerItemLink = function(b, s) return bag[s] and "|Hitem:" .. bag[s] .. ":0:0:0|h[Firestone]|h" end
_G.PickupContainerItem = function(b, s) cursor = { "item", bag[s] } end
if pfUI.keymap then pfUI.keymap.ActionSpell = function(s) if bar[s] then return bar[s][1] == "item" and "Firestone" or "Create Firestone" end end end

-- one login: a frame of its own; the hooks go away with the functions at the end
local f, evs, up
local real = TW.f
local hook = function(n, fn) local o = _G[n] _G[n] = function(a, b) o(a, b) fn(a, b) end end
local clean = { PickupSpell = _G.PickupSpell, PickupAction = _G.PickupAction, PickupContainerItem = _G.PickupContainerItem }
Fire = function(ev, a)
  if not evs or not evs[ev] then return end
  local x, y, z = _G.this, _G.event, _G.arg1
  _G.this, _G.event, _G.arg1 = f, ev, a TW.Event()
  _G.this, _G.event, _G.arg1 = x, y, z
end
local function Run(sec) now = now + sec if up then _G.this = f up() end end
local realhook = getfenv(TW.Event).hooksecurefunc
local function Login(class)
  for n, fn in pairs(clean) do _G[n] = fn end
  evs, up = { PLAYER_ENTERING_WORLD = true }, nil
  f = { RegisterEvent = function(_, e) evs[e] = true end, UnregisterEvent = function(_, e) evs[e] = nil end, SetScript = function(_, _, fn) up = fn end }
  TW.f, TW.tries, TW.hand, TW.mine, TW.waiting, TW.on = f, {}, -99, {}, nil, nil
  _G.UnitClass = function() return class, class end
  Fire("PLAYER_ENTERING_WORLD")
  Run(5)
end
local function IndexOf(id) for i, b in ipairs(book) do if b[2] == id then return i end end end
-- you: take it, move the mouse, drop it, put away what was there
local function You(slot, id, item)
  now = now + 40
  if item then bag[9] = id _G.PickupContainerItem(0, 9) bag[9] = nil else _G.PickupSpell(IndexOf(id), "spell") end
  now = now + .8
  _G.PlaceAction(slot)
  now = now + .1
  cursor = nil
  Run(1)
end
-- another add-on loads its saved bars: by name, all in one moment
local function Load(slot, id) _G.PickupSpell(IndexOf(id), "spell") _G.PlaceAction(slot) _G.ClearCursor() end
_G.hooksecurefunc = hook
getfenv(TW.Event).hooksecurefunc = hook

Login("PRIEST")
ok(not up and not next(evs) and not TW.on, "other classes: nothing listens")
bar[5] = { "spell", OFF }
Login("WARLOCK")
ok(evs.ACTIONBAR_SLOT_CHANGED and not evs.BAG_UPDATE and not up, "a warlock's bars are watched, nothing runs every frame")
You(5, BUFF)
ok(bar[5][2] == BUFF and not up, "the off-hand one was there, you put the buff one on it: it stays (2.1.4 took it back)")
bar[5] = { "spell", OFF }
Login("WARLOCK")
ok(bar[5][2] == BUFF and not cursor, "swapped at login: the buff one is back, nothing left on the cursor")
now = now + 40
bar[5] = { "spell", OFF } Fire("ACTIONBAR_SLOT_CHANGED", 5) Run(1)
ok(bar[5][2] == BUFF, "swapped later without you: back too")
now = now + 40
bar[5] = nil Fire("ACTIONBAR_SLOT_CHANGED", 5) bar[5] = { "spell", OFF } Fire("ACTIONBAR_SLOT_CHANGED", 5) Run(1)
ok(bar[5][2] == BUFF, "empty for a moment, then the other one: back too")
You(5, BUFF)
now = now + 3
Load(5, OFF) Run(1)
ok(bar[5][2] == BUFF and not cursor, "an add-on's saved bars bring the off-hand one a moment after you: the buff one is back")
_G.PickupAction(5) _G.ClearCursor() Load(5, OFF) Run(1)
ok(bar[5][2] == BUFF, "...also when it empties the button first")
now = now + 40
Load(5, OFF) cursor = { "spell", 686 } Run(1)
ok(bar[5][2] == OFF and cursor and up, "you hold something on the mouse: it waits")
cursor = nil Run(1.5)
ok(bar[5][2] == BUFF and not up, "...and does it when your hand is free")
You(5, OFF)
ok(bar[5][2] == OFF, "you want the off-hand one: it stays")
Login("WARLOCK")
ok(bar[5][2] == OFF, "...after a login too")
now = now + 40
Load(5, BUFF) L.Mine(5) Run(1)
ok(bar[5][2] == BUFF, "picked in the key map: that counts as you")
You(5, 686)
bar[5] = { "spell", OFF }
Login("WARLOCK")
ok(bar[5][2] == OFF, "another spell was there: nothing is put back")
-- no lookup by number: SuperWoW's third answer, then the names are tried
_G.FindSpellBookSlotByID = nil
You(5, BUFF)
bar[5] = { "spell", OFF }
Login("WARLOCK")
ok(bar[5][2] == BUFF, "without the lookup: found by trying both of that name")
local plain, picks = _G.GetSpellName, 0
_G.GetSpellName = function(i) if book[i] then return book[i][1], "", book[i][2] end end
bar[5] = { "spell", OFF }
clean.PickupSpell = function(i) picks = picks + 1 cursor = { "spell", book[i][2] } end
Login("WARLOCK")
ok(bar[5][2] == BUFF and picks == 1, "with SuperWoW: the right one at the first try")
_G.GetSpellName = plain
-- never for ever
TW.tries = {}
for _ = 1, 20 do now = now + 40 bar[5] = { "spell", OFF } Fire("ACTIONBAR_SLOT_CHANGED", 5) Run(1) end
ok(TW.tries[5] == 5 and not up, "it gives up after five times")
-- the items, also called the same; the right one is not made yet
bar[5] = nil
You(6, 51932, true)
bar[6], bag[1] = { "item", 13699 }, 13699
Login("WARLOCK")
ok(bar[6][2] == 13699 and evs.BAG_UPDATE, "the item: not in your bags yet, it waits")
bag[2] = 51932
now = now + 10
Fire("BAG_UPDATE")
ok(bar[6][2] == 51932 and not evs.BAG_UPDATE, "...and goes on the bar when you have made it, then the waiting ends")
-- a layout with its own spells tells the two apart, and is right from then on
for k in pairs(bar) do bar[k] = nil end
now = now + 40
bar[5] = { "spell", BUFF }
local saved = L.ReadSlot(5)
bar[5] = { "spell", OFF }
ok(L.PutSlot(5, saved) and bar[5][2] == BUFF, "a layout's own spells: the right Firestone comes back")
You(5, OFF)
now = now + 40
L.WriteBars({ ["5"] = saved })
Run(2)
bar[5] = { "spell", OFF }
Login("WARLOCK")
ok(bar[5][2] == BUFF, "...and that one is remembered, not the one of the layout before")

TW.f, TW.tries, TW.hand, TW.mine, TW.waiting, TW.on = real, {}, -99, {}, nil, nil
for _, k in ipairs(names) do _G[k] = keep[k] end
getfenv(TW.Event).hooksecurefunc = realhook
if pfUI.keymap then pfUI.keymap.ActionSpell = km end
pfUI_cache.twins = kept
