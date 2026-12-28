-- pfUI Octo: tracking buff filter + consolidated buffs + grow direction (modules/buff.lua,
-- pfUI.api.PlayerBuffIndex; 27 Nov 2026), run by tests\run.lua.
local ok = octo_ok
local keep = {}
for _, k in ipairs({ "GetPlayerBuff", "GetPlayerBuffTexture", "GetPlayerBuffTimeLeft", "GetTrackingTexture",
  "PLAYER_BUFF_START_ID", "GetWeaponEnchantInfo", "GetPlayerBuffApplications" }) do keep[k] = rawget(_G, k) end

local DRAGON = "Interface\\Icons\\INV_Misc_Head_Dragon_01"
-- slot k (1-based) = { texture, time left }
local buffs = {}
_G.PLAYER_BUFF_START_ID = -1
_G.GetPlayerBuff = function(i) if buffs[i + 1] then return i, 0 end return -1 end
_G.GetPlayerBuffTexture = function(i) return buffs[i + 1] and buffs[i + 1][1] end
_G.GetPlayerBuffTimeLeft = function(i) return buffs[i + 1] and buffs[i + 1][2] or 0 end
_G.GetPlayerBuffApplications = function() return 1 end
_G.GetTrackingTexture = function() return DRAGON end
_G.GetWeaponEnchantInfo = function() return nil end

local B = pfUI_config.buffs
local old = {}
for _, k in ipairs({ "hidetracking", "consolidate", "consmin", "consnotimer", "buffs", "buffgrow", "rowgrow" }) do old[k] = B[k] end

-- (Javelin: Track Dragonkin hid the Onyxia / Nefarian buff, same icon)
B.hidetracking = "1"
buffs = { { "Interface\\Icons\\Spell_Holy_WordFortitude", 1500 }, { DRAGON, 7000 }, { DRAGON, 0 }, { "Interface\\Icons\\Spell_Nature_Regeneration", 600 } }
local PBI = pfUI.api.PlayerBuffIndex
ok(PBI(1, "HELPFUL") == 1 and PBI(2, "HELPFUL") == 2 and PBI(3, "HELPFUL") == 4,
  "tracking hidden: the dragon head buff with a timer stays, the timeless tracking one goes")
buffs = { { DRAGON, 7000 }, { "Interface\\Icons\\Spell_Holy_WordFortitude", 1500 } }
ok(PBI(1, "HELPFUL") == 1 and PBI(2, "HELPFUL") == 2, "Onyxia buff alone, tracking something else: both shown")

-- hidden buffs (22 Dec 2026: Defensive State on every hit; the real troll Berserking stays)
do
  local ids = { 100, 5302, 24948, 23303, 26635 }
  local nm = { [100] = "Mark of the Wild", [5302] = "Defensive State", [24948] = "Defensive State 2", [23303] = "Berserking", [26635] = "Berserking" }
  local gid, si = rawget(_G, "GetPlayerBuffID"), rawget(_G, "SpellInfo")
  local oh, os = B.hidden, B.hideserver
  local asked = 0
  _G.GetPlayerBuffID = function(i) asked = asked + 1 return ids[i + 1] end
  _G.SpellInfo = function(id) return nm[id] end
  B.hidetracking = "0"
  buffs = { { "a", 900 }, { "b", 8 }, { "b", 8 }, { "c", 8 }, { "c", 10 } }
  B.hidden, B.hideserver = "", "0"
  ok(PBI(1, "HELPFUL") == 1 and PBI(5, "HELPFUL") == 5 and asked == 0, "nothing hidden: every buff, and nothing extra is asked")
  B.hideserver = "1"
  ok(PBI(1, "HELPFUL") == 1 and PBI(2, "HELPFUL") == 5 and PBI(3, "HELPFUL") == 6,
    "the server's inner buffs are gone, the troll's own Berserking stays")
  asked = 0
  for i = 1, 32 do PBI(i, "HELPFUL") end
  ok(asked <= 5, "a pass over the bar asks each buff once (" .. asked .. ")")
  do
    local id2, nm2 = ids[2], nm[51475]
    ids[2], nm[51475] = 51475, "Enlighten Dummy"
    ok(PBI(1, "HELPFUL") == 1 and PBI(2, "HELPFUL") == 5, "a priest's Enlighten Dummy is one of them")
    ids[2], nm[51475] = id2, nm2
  end
  B.hideserver, B.hidden = "0", " mark of the wild #Defensive State"
  ok(PBI(1, "HELPFUL") == 3 and PBI(2, "HELPFUL") == 4 and PBI(3, "HELPFUL") == 5, "names on the list are hidden, the whole name counts")
  ids[1] = 50000 - 65536
  nm[50000] = "Mark of the Wild"
  ok(PBI(1, "HELPFUL") == 3, "a large spell id given as a negative number is known")
  if pfUI.buff and pfUI.buff.HideBuff then
    B.hidden, B.hideserver = "", "0"
    local btn = pfUI.buff.buffs.buttons[1]
    local ctrl = rawget(_G, "IsControlKeyDown")
    local cancel, cancelled = rawget(_G, "CancelPlayerBuff"), 0
    _G.CancelPlayerBuff = function() cancelled = cancelled + 1 end
    _G.IsControlKeyDown = function() return true end
    pfUI.buff:GetScript("OnEvent")()
    local was = _G.this
    _G.this = btn
    btn:GetScript("OnClick")()
    ok(B.hidden == "Mark of the Wild" and cancelled == 0 and btn.bid == 1, "Ctrl + right-click hides the buff at once and does not cancel it (" .. tostring(B.hidden) .. ", " .. tostring(btn.bid) .. ")")
    btn:GetScript("OnClick")()
    ok(B.hideserver == "1" and B.hidden == "Mark of the Wild" and btn.bid == 4, "on an inner buff it hides those, not the name")
    _G.IsControlKeyDown = function() return nil end
    btn:GetScript("OnClick")()
    ok(cancelled == 1, "a plain right-click still cancels")
    _G.this = was
    _G.IsControlKeyDown, _G.CancelPlayerBuff = ctrl, cancel
  end
  B.hidden, B.hideserver = oh, os
  _G.GetPlayerBuffID, _G.SpellInfo = gid, si
end

-- (22 Dec 2026, Morlitanan: one new buff filled the whole row) a buff gained after the last look: once, not in every empty place
do
  local oh, sw, bs = B.hidden, B.separateweapons, B.buffs
  B.hidetracking, B.hidden, B.buffs = "0", "Something Else", "1"
  local gid, si = rawget(_G, "GetPlayerBuffID"), rawget(_G, "SpellInfo")
  _G.GetPlayerBuffID = function(i) return 500 + i end
  _G.SpellInfo = function(id) return "Buff " .. id end
  local run = pfUI.buff:GetScript("OnEvent")
  local function Count()
    local n = 0
    for i = 1, 32 do if pfUI.buff.buffs.buttons[i]:IsShown() then n = n + 1 end end
    return n
  end
  for _, sep in ipairs({ "0", "1" }) do
    B.separateweapons = sep
    buffs = { { "a", 900 }, { "b", 900 }, { "c", 900 } }
    run()
    table.insert(buffs, { "quel", 3 })
    run()
    ok(Count() == 4, "a new buff shows once (weapon buffs apart: " .. sep .. ", " .. Count() .. " icons)")
    table.remove(buffs)
    run()
    ok(Count() == 3, "and goes again (" .. Count() .. ")")
  end
  -- even a list read a moment too early never puts a buff in an empty place
  PBI(1, "HELPFUL")
  table.insert(buffs, { "quel", 3 })
  ok(PBI(2, "HELPFUL") == 2 and PBI(5, "HELPFUL") > 4, "an empty place stays empty")
  B.hidden, B.separateweapons, B.buffs = oh, sw, bs
  _G.GetPlayerBuffID, _G.SpellInfo = gid, si
end

-- consolidation: long buffs into the box
if pfUI.buff and pfUI.buff.GetScript and pfUI.buff:GetScript("OnEvent") then
  B.hidetracking = "0"
  B.buffs = "1"
  B.consolidate = "1"
  B.consmin = "10"
  B.consnotimer = "1"
  buffs = { { "a", 1800 }, { "b", 30 }, { "c", 0 }, { "d", 300 } }
  local okr, err = pcall(pfUI.buff:GetScript("OnEvent"))
  ok(okr, "buff refresh runs with consolidation: " .. tostring(err))
  local m, c = pfUI.buff.mainList, pfUI.buff.consList
  ok(table.getn(c) == 2 and c[1] == 1 and c[2] == 3 and table.getn(m) == 2 and m[1] == 2 and m[2] == 4,
    "30 min and timeless buffs go into the box, short ones stay in the row")
  ok(pfUI.buff.consOn and pfUI.buff.buffs.buttons[1].bid == -1 and pfUI.buff.buffs.buttons[2].bid == 1,
    "the box takes the first place, the row shows the short buffs after it")
  B.consolidate = "0"
  pcall(pfUI.buff:GetScript("OnEvent"))
  ok(not pfUI.buff.consOn and pfUI.buff.buffs.buttons[1].bid == 0, "off: every buff back in the row")

  -- grow direction: rows to the right, stacked up
  B.buffgrow, B.rowgrow = "right", "up"
  local okc, errc = pcall(pfUI.buff.UpdateConfig, pfUI.buff)
  ok(okc, "buff layout with right / up: " .. tostring(errc))
  local b2 = pfUI.buff.buffs.buttons[2]
  local pt = b2.GetPoint and b2:GetPoint(1)
  ok(pt == nil or pt == "BOTTOMLEFT", "right / up buffs hang on the frame's bottom left (" .. tostring(pt) .. ")")
end

for k, v in pairs(old) do B[k] = v end
for k, v in pairs(keep) do _G[k] = v end
if pfUI.buff and pfUI.buff.UpdateConfig then pcall(pfUI.buff.UpdateConfig, pfUI.buff) end
