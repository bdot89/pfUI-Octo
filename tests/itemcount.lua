-- UpsiUI: how many you have, on item tooltips (modules/tooltip.lua; 30 Dec 2026, LockStar), run by tests\run.lua
local ok = octo_ok
local Add = pfUI.tooltipCount
ok(type(Add) == "function", "item counts on tooltips loaded")
if not Add then return end
local realm, me = GetRealmName() or "?", UnitName("player")
local keep, item = pfUI_cache.altitems, rawget(_G, "C_Item")
local total, carried = 20, 0
_G.C_Item = { GetItemCount = function(_, bank) return bank and total or carried end }
local function Lines()
  local out = {}
  Add({ AddLine = function() end, Show = function() end, AddDoubleLine = function(_, l, r)
    table.insert(out, l .. " " .. string.gsub(string.gsub(r, "|c%x%x%x%x%x%x%x%x", ""), "|r", ""))
  end }, 22524)
  return out
end
pfUI_cache.altitems = { [realm] = { [me] = { bags = {}, bank = {} }, Noctisidus = { class = "HUNTER", bags = {}, bank = { [22524] = 15 } } } }
local l = Lines()
ok(table.getn(l) == 3 and string.find(l[1], me .. ": 20", 1, true) and string.find(l[1], "Bank", 1, true) and string.find(l[2], "Noctisidus: 15", 1, true)
  and string.find(l[3], ": 35", 1, true), "your own bank under your name, theirs under theirs, then all: " .. table.concat(l, " / "))
pfUI_cache.altitems[realm].Noctisidus = nil
l = Lines()
ok(table.getn(l) == 1 and l[1] == "Bank: 20", "nobody else has it: as before (" .. table.concat(l, " / ") .. ")")
total = 0
pfUI_cache.altitems[realm].Noctisidus = { bags = { [22524] = 4 }, bank = {} }
l = Lines()
ok(table.getn(l) == 1 and string.find(l[1], "Noctisidus: 4", 1, true), "only another character has it: one line")
pfUI_cache.altitems, _G.C_Item = keep, item
