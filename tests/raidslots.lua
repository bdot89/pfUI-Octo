-- pfUI Octo: a raider moved to another group is not shown twice (24 Dec 2026, a player's picture of a raid), run by
-- tests\run.lua. The slots redraw for the roster event first, the sorter hands out the new members after that.
local ok = octo_ok
local uf = pfUI.uf
local raid = uf and uf.raid
if not (raid and raid.built and raid[6] and raid[11]) then ok(false, "raid frames to look at") return end

local keep = {}
for _, k in ipairs({ "UnitInRaid", "GetNumRaidMembers", "GetNumPartyMembers", "GetRaidRosterInfo", "UnitName", "UnitExists", "this", "event", "arg1" }) do
  keep[k] = rawget(_G, k)
end
local slots, was = { 6, 7, 11 }, {}
for _, s in ipairs(slots) do
  local f = raid[s]
  was[s] = { f.label, f.id, f.config.visible }
  f.config.visible = "1"
end

-- group 2: Zool, Dhorian; group 3: Boomfasa
local list = { { "Zool", 2 }, { "Dhorian", 2 }, { "Boomfasa", 3 } }
_G.UnitInRaid = function() return 1 end
_G.GetNumRaidMembers = function() return table.getn(list) end
_G.GetNumPartyMembers = function() return 1 end
_G.GetRaidRosterInfo = function(i) local r = list[i] if r then return r[1], 0, r[2], 60, "Mage", "MAGE" end end
_G.UnitName = function(u)
  local _, _, n = string.find(u or "", "^raid(%d+)$")
  if n then return list[tonumber(n)] and list[tonumber(n)][1] or nil end
  return keep.UnitName(u)
end
_G.UnitExists = function(u)
  if string.find(u or "", "^raid%d+$") then return _G.UnitName(u) and 1 or nil end
  return keep.UnitExists(u)
end

local function Draw()
  Mock.now = Mock.now + .02
  for _, s in ipairs(slots) do
    _G.this, _G.arg1 = raid[s], .02
    if raid[s]:IsShown() then uf.OnUpdate() end
  end
end
local function Sort() _G.this = raid raid:GetScript("OnUpdate")() end
local function Settle() for _ = 1, 8 do Draw() end end
local function Name(s) return raid[s]:IsShown() and raid[s].namecache or nil end

Sort() Settle()
ok(Name(6) == "Zool" and Name(7) == "Dhorian" and Name(11) == "Boomfasa", "three raiders in their slots")

-- Dhorian goes to group 3, Thalyssra joins group 2: every slot hears the event and redraws, then the sorter runs
list = { { "Zool", 2 }, { "Boomfasa", 3 }, { "Dhorian", 3 }, { "Thalyssra", 2 } }
for _, s in ipairs(slots) do _G.this, _G.event, _G.arg1 = raid[s], "RAID_ROSTER_UPDATE", nil uf.OnEvent() end
Draw() Sort() Settle()
ok(raid[7].id == 4 and Name(7) == "Thalyssra", "the slot of a raider who left the group shows the one there now (" .. tostring(Name(7)) .. ")")
ok(Name(11) == "Boomfasa" and Name(6) == "Zool", "and the others are right")

for k in pairs({ UnitInRaid = 1, GetNumRaidMembers = 1, GetNumPartyMembers = 1, GetRaidRosterInfo = 1, UnitName = 1, UnitExists = 1, this = 1, event = 1, arg1 = 1 }) do
  rawset(_G, k, keep[k])
end
for _, s in ipairs(slots) do
  local f = raid[s]
  f.label, f.id, f.config.visible = was[s][1], was[s][2], was[s][3]
  f:UpdateVisibility()
end
