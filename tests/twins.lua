-- UpsiUI: the two "Create Firestone" of OctoWoW (28 Dec 2026, Morlitanan), run by tests\run.lua.
local ok = octo_ok
local L = pfUI.layouts
local TW = L and L.twins
ok(TW and TW.Put, "the twin spells are in the layouts module")
if not TW then return end
local names = { "HasAction", "GetActionInfo", "GetActionText", "GetSpellName", "PickupSpell", "PlaceAction", "PickupAction", "ClearCursor", "CursorHasItem", "CursorHasSpell",
  "FindSpellBookSlotByID", "UnitClass", "GetTime", "GetContainerNumSlots", "GetContainerItemLink", "PickupContainerItem", "event", "arg1", "this" }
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
_G.PlaceAction = function(s) local old = bar[s] bar[s] = cursor cursor = old end
_G.PickupAction = function(s) cursor = bar[s] bar[s] = nil end
_G.ClearCursor = function() cursor = nil end
_G.CursorHasItem = function() return cursor and cursor[1] == "item" end
_G.CursorHasSpell = function() return cursor and cursor[1] == "spell" end
_G.FindSpellBookSlotByID = function(id) for i, b in ipairs(book) do if b[2] == id then return i, "spell" end end end
_G.GetTime = function() return now end
_G.GetContainerNumSlots = function(b) return b == 0 and 16 or 0 end
_G.GetContainerItemLink = function(b, s) return bag[s] and "|Hitem:" .. bag[s] .. ":0:0:0|h[Firestone]|h" end
_G.PickupContainerItem = function(b, s) cursor = { "item", bag[s] } end
if pfUI.keymap then pfUI.keymap.ActionSpell = function(s) if bar[s] then return bar[s][1] == "item" and "Firestone" or "Create Firestone" end end end

-- one login: a frame of its own (the hooks of the real one stay out of the other tests)
local f, real, evs, up
local function Fire(ev, a) _G.this, _G.event, _G.arg1 = f, ev, a TW.Event() end
local function Login(class)
  evs, up = { PLAYER_ENTERING_WORLD = true }, nil
  f = { RegisterEvent = function(_, e) evs[e] = true end, UnregisterEvent = function(_, e) evs[e] = nil end, SetScript = function(_, _, fn) up = fn end }
  TW.f, TW.tries, TW.placed, TW.own = f, {}, -9, -9
  _G.UnitClass = function() return class, class end
  Fire("PLAYER_ENTERING_WORLD")
  now = now + 5
  if up then _G.this = f up() end
end
local function You(slot, what) now = now + 10 cursor = what _G.PlaceAction(slot) cursor = nil Fire("ACTIONBAR_SLOT_CHANGED", slot) end
real = TW.f

Login("PRIEST")
ok(not up and not evs.ACTIONBAR_SLOT_CHANGED and not next(evs), "other classes: nothing listens")
bar[5] = { "spell", OFF }
Login("WARLOCK")
ok(evs.ACTIONBAR_SLOT_CHANGED and not evs.BAG_UPDATE and not up, "a warlock's bars are watched, nothing runs every frame")
You(5, { "spell", BUFF })
ok(bar[5][2] == BUFF, "you put the buff one on the bar")
bar[5] = { "spell", OFF }
Login("WARLOCK")
ok(bar[5][2] == BUFF and not cursor, "swapped at login: the buff one is back, nothing left on the cursor")
now = now + 10
bar[5] = { "spell", OFF } Fire("ACTIONBAR_SLOT_CHANGED", 5)
ok(bar[5][2] == BUFF, "swapped later without you: back too")
now = now + 10
bar[5] = nil Fire("ACTIONBAR_SLOT_CHANGED", 5) bar[5] = { "spell", OFF } Fire("ACTIONBAR_SLOT_CHANGED", 5)
ok(bar[5][2] == BUFF, "empty for a moment, then the other one: back too")
You(5, { "spell", OFF })
ok(bar[5][2] == OFF, "you want the off-hand one: it stays")
Login("WARLOCK")
ok(bar[5][2] == OFF, "...after a login too")
You(5, { "spell", 686 })
bar[5] = { "spell", OFF }
Login("WARLOCK")
ok(bar[5][2] == OFF, "another spell was there: nothing is put back")
-- no lookup by number: the names are tried
_G.FindSpellBookSlotByID = nil
You(5, { "spell", BUFF })
bar[5] = { "spell", OFF }
Login("WARLOCK")
ok(bar[5][2] == BUFF, "without the lookup: found by trying both of that name")
-- never for ever
for _ = 1, 20 do now = now + 10 bar[5] = { "spell", OFF } Fire("ACTIONBAR_SLOT_CHANGED", 5) end
ok(TW.tries[5] == 5, "it gives up after five times")
-- the items, also called the same; the right one is not made yet
bar[5] = nil
You(6, { "item", 51932 })
bar[6], bag[1] = { "item", 13699 }, 13699
Login("WARLOCK")
ok(bar[6][2] == 13699 and evs.BAG_UPDATE, "the item: not in your bags yet, it waits")
bag[2] = 51932
now = now + 10
Fire("BAG_UPDATE")
ok(bar[6][2] == 51932 and not evs.BAG_UPDATE, "...and goes on the bar when you have made it, then the waiting ends")
-- a layout with its own spells tells the two apart
bar = { [5] = { "spell", BUFF } }
local saved = L.ReadSlot(5)
bar[5] = { "spell", OFF }
ok(L.PutSlot(5, saved) and bar[5][2] == BUFF, "a layout's own spells: the right Firestone comes back")

TW.f, TW.tries, TW.placed, TW.own = real, {}, -9, -9
for _, k in ipairs(names) do _G[k] = keep[k] end
if pfUI.keymap then pfUI.keymap.ActionSpell = km end
pfUI_cache.twins = kept
