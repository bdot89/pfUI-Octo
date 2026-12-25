-- (25 Dec 2026) what the game says somebody wears is not always what they wear (api.lua, WrongItem), and the equipment slot our own
-- GetItemInfo used to leave out. Run by tests\run.lua, whose ok() it uses.
local ok = octo_ok
local env = pfUI:GetEnvironment()
local keep = {}
for _, n in ipairs({ "GetItemInfo", "GetInventoryItemLink", "UnitIsUnit", "BCS", "GetContainerNumSlots", "GetContainerItemInfo", "GetContainerItemLink",
  "PickupContainerItem", "CursorHasItem", "ClearCursor", "PutItemInBag", "PutItemInBackpack", "ContainerIDToInventoryID" }) do keep[n] = rawget(_G, n) or false end
local ITEMS = {
  [1003139] = { "Touch of Chaos", "Weapon", "Wands", "INVTYPE_RANGEDRIGHT" }, [1000161] = { "Netherwind Pants", "Armor", "Cloth", "INVTYPE_LEGS" },
  [952953] = { "Worn Shortsword", "Weapon", "Swords", "INVTYPE_WEAPONMAINHAND" }, [14046] = { "Runecloth Bag", "Container", "Bag", "INVTYPE_BAG" },
  [2589] = { "Linen Cloth", "Trade Goods", "Trade Goods", "" },
}
_G.GetItemInfo = function(id)
  local _, _, n = string.find(tostring(id), "(%d+)")
  local i = ITEMS[tonumber(n)]
  if i then return i[1], "item:" .. n .. ":0:0:0", 4, 60, i[2], i[3], 1, i[4], "pic" end
end
local _, _, _, level, min, _, _, _, equip, pic = env.GetItemInfo(1000161)
ok(level == nil and min == 60 and equip == "INVTYPE_LEGS" and pic == "pic", "our GetItemInfo passes the slot and the picture on (" .. tostring(equip) .. ")")
local W = pfUI.api.WrongItem
ok(W("item:1003139:0:0:0", 7) == "realm" and not W("item:1000161:0:0:0", 7) and W("item:952953:0:0:0", 16) == "look" and not W("item:14046:0:0:0", 7),
  "a wand on the legs is another realm's, a DMorph look is a look, the rest is left alone")

-- the tooltip
do
  local tip, lt = _G.GameTooltip, pfUI.api.libtooltip
  local st, al, sh = rawget(tip, "SetText"), rawget(tip, "AddLine"), rawget(tip, "Show")
  local lines, link = {}, nil
  tip.SetText = function(_, t) lines = { t } end
  tip.AddLine = function(_, t) table.insert(lines, t) end
  tip.Show = function() end
  _G.BCS = { EnchantName = function(id) return id == 2583 and "Defense +7" end }
  _G.UnitIsUnit = function(a, b) return a == b end
  _G.GetInventoryItemLink = function() return link end
  link = "|cffa335ee|Hitem:1003139:2583:0:0|h[Touch of Chaos]|h|r"
  local has = tip:SetInventoryItem("target", 7)
  local all = table.concat(lines, "\n")
  ok(has and lines[1] == "Unknown item" and lines[2] == "Defense +7" and string.find(all, "another realm", 1, true) and not string.find(all, "Touch of Chaos", 1, true),
    "tooltip: says it is unknown and why, keeps the enchant")
  ok(lt:GetItemID() == nil, "...and gives no price or disenchanting for the wrong item")
  lines = {}
  tip:SetInventoryItem("player", 7)
  ok(string.find(table.concat(lines, "\n"), "another realm", 1, true) and lines[1] ~= "Unknown item", "your own keeps its tooltip, with the note under it")
  link, lines = "|cffffffff|Hitem:952953:0:0:0|h[Worn Shortsword]|h|r", {}
  tip:SetInventoryItem("target", 16)
  ok(string.find(table.concat(lines, "\n"), "DMorph look", 1, true) and lt:GetItemID() == nil, "a DMorph look is called one")
  link, lines = "|cffa335ee|Hitem:1000161:0:0:0|h[Netherwind Pants]|h|r", {}
  tip:SetInventoryItem("target", 7)
  ok(table.getn(lines) == 0 and lt:GetItemID() == 1000161, "the right item: nothing added")
  lt.itemLink, lt.itemID = nil, nil
  tip.SetText, tip.AddLine, tip.Show = st, al, sh
end

-- a new bag dropped on a bag that still holds something: that one is emptied first, then they change places
do
  local BO = pfUI.bagsOcto
  local bags, held, worn = { [0] = { 14046, false, false }, [1] = { 2589, false } }, nil, nil
  _G.GetContainerNumSlots = function(b) return bags[b] and table.getn(bags[b]) or 0 end
  _G.GetContainerItemInfo = function(b, s)
    local id = bags[b] and bags[b][s]
    if id then return "pic", 1, (held and held[1] == b and held[2] == s) and 1 or nil end
  end
  _G.GetContainerItemLink = function(b, s) local id = bags[b] and bags[b][s] if id then return "|Hitem:" .. id .. ":0:0:0|h[x]|h" end end
  _G.ContainerIDToInventoryID = function(b) return 19 + b end
  _G.CursorHasItem = function() return held ~= nil end
  _G.ClearCursor = function() held = nil end
  _G.PickupContainerItem = function(b, s)
    if held then bags[b][s], bags[held[1]][held[2]], held = bags[held[1]][held[2]], bags[b][s], nil
    elseif bags[b][s] then held = { b, s } end
  end
  _G.PutItemInBackpack = function() end
  _G.PutItemInBag = function(inv) worn = { inv, bags[held[1]][held[2]], bags[1][1] } held = nil end
  local b = BO.BagButton(UIParent, 1)
  held = { 0, 1 }
  local was, wasArg = _G.this, _G.arg1
  _G.this = b
  b:GetScript("OnReceiveDrag")()
  ok(not worn, "a new bag on a full one: not just put inside")
  _G.this, _G.arg1 = BO.empty, .2
  for _ = 1, 8 do if BO.empty:IsShown() then BO.empty:GetScript("OnUpdate")() end end
  _G.this, _G.arg1 = was, wasArg
  ok(worn and worn[1] == 20 and worn[2] == 14046 and worn[3] == false, "...the old one is emptied and the new one takes its place")
  ok(bags[0][2] == 2589, "...and what was in it is in the backpack")
end
for n, f in pairs(keep) do _G[n] = f or nil end
