-- A 40-player boss fight, everything pfUI does in it (22 Dec 2026, user: "FIND ALL ISSUES LIKE THIS ANY UNWANTED LOADS
-- DURING COMBAT!!! COMBAT NEEDS TO BE SUPER SMOOTH!"). PFUI_FRAMEPROF=raid (run.lua): about 480 events a second, spread
-- over 60 frames, every visible OnUpdate on every frame. Per script and per event handler, per second of the fight: Lua
-- instructions, calls into the game and KB of garbage, worst first. PFUI_RAIDPROF_WHO=<part of "name where event">: the
-- lines of it that call the game. PFUI_RAIDPROF_ADDS=100: that many adds with a nameplate each, AoEd down and replaced
-- all the time (24 Dec 2026, user: "a big AoE fight ... 100 adds getting aoed"). PFUI_RAIDPROF_DLL=1: ClassicAPI's combat log feeds the meters instead of the text.
-- PFUI_RAIDPROF_OPEN=1 (24 Dec 2026, user: "1000 adds ... data and plate changes and debuff data. 3 bosses to track and 2 40man raids in
-- open world"): two more bosses, a second raid of 40 enemy players with plates, debuffs on the adds coming and going, casts on them.
-- PFUI_RAIDPROF_SECS: how long (1 for 1000 adds: a minute or so)
local SECS = tonumber(os.getenv("PFUI_RAIDPROF_SECS") or "") or 3
-- PFUI_RAIDPROF_FPS=17: the frame rate the fight runs at (the messages a second stay the same)
local FPS = tonumber(os.getenv("PFUI_RAIDPROF_FPS") or "") or 60
local OPEN = os.getenv("PFUI_RAIDPROF_OPEN")
local Count = octo_count
local BOSS = "0xF130000000000001"
local CLASSES = { "WARRIOR", "PRIEST", "MAGE", "ROGUE", "DRUID", "HUNTER", "WARLOCK", "PALADIN" }
Mock.Enemy(BOSS, "Onyxia", "WARRIOR", 5, 5, { npc = true, combat = true, classification = "worldboss", level = -1, hp = 90 })
for i = 1, 40 do
  local e = Mock.Enemy("raid" .. i, "Raider" .. string.char(64 + math.mod(i - 1, 26) + 1) .. (i > 26 and "x" or ""), CLASSES[math.mod(i - 1, 8) + 1], i, 3,
    { faction = Mock.faction, combat = true, hp = 60 + i })
  if i < 5 then Mock.units["party" .. i] = e end
  Mock.units["raid" .. i .. "target"] = Mock.units[BOSS]
end
Mock.units.targettarget = Mock.units.raid1
Mock.units.player = { name = "Tester", combat = true, guid = "0x0000000000000001", near = true, faction = Mock.faction, class = "WARRIOR", hp = 90, level = 60 }
Mock.raid, Mock.party, Mock.target = 40, 4, BOSS
UnitInRaid = function(u) return 1 end
pfUI.env.UnitInRaid = nil
GetRaidRosterInfo = function(i)
  local e = Mock.units["raid" .. i]
  if e then return e.name, 0, math.floor((i - 1) / 5) + 1, 60, e.class, e.class, "Onyxia's Lair", 1, nil end
end
-- (answers the pretend client lacks: without them some scripts stop half way and run again on every frame)
CURRENT_ACTIONBAR_PAGE = 1
GetBonusBarOffset = function() return 0 end
GetContainerNumSlots = function() return 16 end
GetNumSpellTabs = function() return 0 end
GetNetStats = function() return 1, 1, 50 end
GetFramerate = function() return FPS end
GetPVPSessionStats = function() return 0, 0 end
GetPVPYesterdayStats = function() return 0, 0, 0 end
GetPVPLastWeekStats = function() return 0, 0, 0, 0 end
GetPVPThisWeekStats = function() return 0, 0 end
local stops = collectgarbage
collectgarbage = function(a, b) if a == nil or type(a) == "number" then return end return stops(a, b) end
UnitIsVisible = function() return 1 end
UnitIsConnected = function() return 1 end
CheckInteractDistance = function() return 1 end
IsUsableAction = function() return 1, nil end
HasAction = function(i) return i and i < 49 end
GetActionTexture = function(i) if i and i < 49 then return "Interface\\Icons\\Spell" .. i end end
GetActionCooldown = function() return 0, 0, 1 end
IsCurrentAction = function() end
IsAutoRepeatAction = function() end
IsActionInRange = function() return 1 end
ActionHasRange = function() return 1 end
pcall(Mock.Fire, "RAID_ROSTER_UPDATE")
pcall(Mock.Fire, "PLAYER_TARGET_CHANGED")
pcall(Mock.Fire, "PLAYER_REGEN_DISABLED")
-- (in the game a field a frame does not have costs nothing; here it runs a function. The names of the methods in use
-- are learnt while the fight warms up, then a plain list of them answers)
local fmeta = getmetatable(Mock.frames[1])
local slow, known = fmeta.__index, {}
fmeta.__index = function(w, k) local v = slow(w, k) if v ~= nil then known[k] = v end return v end
for _, k in ipairs({ "GetModel", "SetModel", "ClearModel", "SetUnit", "SetCamera" }) do local _ = Mock.frames[1][k] end
GetActionCooldown = function() return 0, 0, 1 end
-- (24 Dec 2026) the adds: the game's plate, its bar, name and level, and a unit SuperWoW's GUID finds
local ADDS = tonumber(os.getenv("PFUI_RAIDPROF_ADDS") or "") or 0
local adds, DEBUFFS = {}, { { "Interface\\Icons\\Spell_Shadow_AbominationExplosion", 1, "Curse", 172 }, { "Interface\\Icons\\Spell_Frost_IceStorm", 1, "Magic", 10 },
  { "Interface\\Icons\\Ability_Warrior_Sunder", 5, nil, 7386 }, { "Interface\\Icons\\Spell_Fire_SelfDestruct", 1, "Magic", 2120 } }
if ADDS > 0 then
  if pfUI.nameplates.UpdateConfig then pfUI_config.nameplates.showhostile = "1" end
  local function Name(i) return OPEN and ({ "Risen Whelp", "Bone Servant", "Dark Acolyte", "Plague Rat", "Frost Shade" })[math.mod(i, 5) + 1] or "Risen Whelp" end
  -- (the last ones: the other raid's players, then the two other bosses)
  local total = ADDS + (OPEN and 42 or 0)
  for i = 1, total do
    local g = string.format("0xF1300000000A%04X", i)
    local foe, boss = i > ADDS and i <= ADDS + 40, i > ADDS + 40
    if foe then g = string.format("0x000000000B00%04X", i) end
    local e = Mock.Enemy(g, foe and ("Rival" .. string.char(65 + math.mod(i, 26)) .. string.char(97 + math.floor((i - ADDS) / 26))) or boss and ("Azuregos" .. string.rep("s", i - ADDS - 41)) or Name(i),
      foe and CLASSES[math.mod(i, 8) + 1] or "WARRIOR", 5, 5, { npc = not foe, player = foe, combat = true, classification = boss and "worldboss" or "normal", level = boss and -1 or 60, hp = 100, debuffs = {} })
    for d = 1, math.mod(i, 5) do e.debuffs[d] = DEBUFFS[d] end
    Mock.units[g .. "target"] = Mock.units.raid1
    local game = Mock.Plate(g)
    local hb = CreateFrame("StatusBar", nil, game)
    CreateFrame("StatusBar", nil, game)
    hb:SetMinMaxValues(0, 100)
    hb.value = 100
    hb:SetStatusBarColor(1, 0, 0, 1)
    local regions = {}
    for _, k in ipairs(pfUI.env.NAMEPLATE_OBJECTORDER) do
      local text = k == "name" or k == "level"
      local o = text and game:CreateFontString(nil, "OVERLAY") or game:CreateTexture(nil, "OVERLAY")
      o.GetObjectType = function() return text and "FontString" or "Texture" end
      o.GetTextColor = function() return 1, 1, 1 end
      if k == "border" then o.texture = "Interface\\Tooltips\\Nameplate-Border" end
      if k == "levelicon" or k == "glow" or k == "raidicon" then o.shown = false end
      o.text = k == "name" and e.name or k == "level" and "60" or nil
      table.insert(regions, o)
    end
    game.GetRegions = function() return unpack(regions) end
    game.GetObjectType = function() return pfUI.env.NAMEPLATE_FRAMETYPE end
    game.alpha = .95
    table.insert(adds, { game = game, hb = hb, e = e, guid = g, foe = foe, boss = boss })
  end
end
pcall(Mock.Tick, 3, 1 / 30)
if ADDS > 0 then
  local n = 0
  for _, a in ipairs(adds) do if a.game.nameplate then n = n + 1 end end
  print("RAIDPROF adds: " .. n .. " of " .. table.getn(adds) .. " have an UpsiUI nameplate")
end
-- PFUI_RAIDPROF_SET=1: every call that makes the client lay out, write or draw something, by script, and how many of them
-- set what was there already
local SET, sets, setKey = os.getenv("PFUI_RAIDPROF_SET"), {}, nil
local SETTERS = { "SetText", "SetFormattedText", "SetTextColor", "SetFont", "SetPoint", "ClearAllPoints", "SetAllPoints", "SetWidth", "SetHeight", "SetScale", "SetAlpha", "SetTexture", "SetTexCoord",
  "SetVertexColor", "SetStatusBarColor", "SetStatusBarTexture", "SetValue", "SetMinMaxValues", "SetBackdrop", "SetBackdropColor", "SetBackdropBorderColor", "SetFrameLevel",
  "SetFrameStrata", "SetParent", "Show", "Hide", "EnableMouse", "SetSequence", "SetModelScale", "SetUnit", "AddMessage" }
local function Quick()
  if SET then
    for _, k in ipairs(SETTERS) do
      local fn = known[k]
      if fn then
        local last = setmetatable({}, { __mode = "k" })
        known[k] = function(w, a, b, c, d, e, g, h, i)
          if setKey then
            local key = setKey .. "  " .. k
            local r = sets[key]
            if not r then r = { 0, 0 } sets[key] = r end
            r[1] = r[1] + 1
            local now = tostring(a) .. tostring(b) .. tostring(c) .. tostring(d) .. tostring(e)
            if k == "Show" and w.shown or k == "Hide" and not w.shown or k ~= "Show" and k ~= "Hide" and last[w] == now then r[2] = r[2] + 1 end
            last[w] = now
            if k == "ClearAllPoints" then last[w] = nil end
          end
          return fn(w, a, b, c, d, e, g, h, i)
        end
      end
    end
  end
  fmeta.__index = known
end

local function R(i) return Mock.units["raid" .. (math.mod(i * 7, 40) + 1)].name end
local SPELLS = { "Fireball", "Shadow Bolt", "Sinister Strike", "Frostbolt", "Mind Blast", "Aimed Shot" }
local HEALS = { "Flash Heal", "Healing Touch", "Greater Heal", "Flash of Light" }
local function Sp(i) return SPELLS[math.mod(i, 6) + 1] end
local TEXT = not os.getenv("PFUI_RAIDPROF_DLL")
-- { how many a second, event, args(i) }
local MIX = {
  { 3, "CHAT_MSG_COMBAT_SELF_HITS", function(i) return "You hit Onyxia for " .. (40 + math.mod(i, 90)) .. "." end },
  { 3, "CHAT_MSG_SPELL_SELF_DAMAGE", function(i) return "Your " .. Sp(i) .. " hits Onyxia for " .. (300 + math.mod(i * 13, 400)) .. "." end },
  { 45, "CHAT_MSG_COMBAT_FRIENDLYPLAYER_HITS", function(i) return R(i) .. " hits Onyxia for " .. (100 + math.mod(i * 13, 400)) .. "." end },
  { 10, "CHAT_MSG_COMBAT_FRIENDLYPLAYER_MISSES", function(i) return R(i) .. " attacks. Onyxia dodges." end },
  { 35, "CHAT_MSG_SPELL_FRIENDLYPLAYER_DAMAGE", function(i) return R(i) .. "'s " .. Sp(i) .. " hits Onyxia for " .. (300 + math.mod(i * 13, 900)) .. "." end },
  { 8, "CHAT_MSG_SPELL_PARTY_DAMAGE", function(i) return R(i) .. "'s " .. Sp(i) .. " crits Onyxia for " .. (300 + math.mod(i * 13, 900)) .. "." end },
  { 40, "CHAT_MSG_SPELL_PERIODIC_CREATURE_DAMAGE", function(i) return "Onyxia suffers " .. (90 + math.mod(i, 60)) .. " Shadow damage from " .. R(i) .. "'s Corruption." end },
  { 25, "CHAT_MSG_SPELL_FRIENDLYPLAYER_BUFF", function(i) return R(i) .. "'s " .. HEALS[math.mod(i, 4) + 1] .. " heals " .. R(i + 3) .. " for " .. (900 + math.mod(i * 7, 900)) .. "." end },
  { 20, "CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_BUFFS", function(i) return R(i) .. " gains " .. (90 + math.mod(i, 60)) .. " health from " .. R(i + 5) .. "'s Renew." end },
  { 10, "CHAT_MSG_SPELL_AURA_GONE_OTHER", function(i) return "Renew fades from " .. R(i) .. "." end },
  { 10, "CHAT_MSG_COMBAT_CREATURE_VS_PARTY_HITS", function(i) return "Onyxia hits " .. R(i) .. " for " .. (900 + math.mod(i * 7, 900)) .. "." end },
  { 2, "CHAT_MSG_COMBAT_CREATURE_VS_SELF_HITS", function(i) return "Onyxia hits you for " .. (900 + math.mod(i * 7, 900)) .. "." end },
  { 60, "UNIT_HEALTH", function(i) return "raid" .. (math.mod(i * 7, 40) + 1) end },
  { 60, "UNIT_MANA", function(i) return "raid" .. (math.mod(i * 3, 40) + 1) end },
  { 40, "UNIT_AURA", function(i) return "raid" .. (math.mod(i * 11, 40) + 1) end },
  { 10, "UNIT_HEALTH", function() return "target" end },
  { 10, "UNIT_AURA", function() return "target" end },
  { 3, "UNIT_AURA", function() return "player" end },
  { 3, "UNIT_HEALTH", function() return "player" end },
  { 5, "UNIT_MANA", function() return "player" end },
  { 10, "UNIT_COMBAT", function(i) return "target", "WOUND", "", 45 + math.mod(i, 40), 1 end },
  { 40, "UNIT_CASTEVENT", function(i) return "raid" .. (math.mod(i * 7, 40) + 1), BOSS, math.mod(i, 2) == 0 and "START" or "CAST", 100 + math.mod(i, 6), 2000 end },
  { 6, "ACTIONBAR_UPDATE_USABLE", function() end },
  { 4, "ACTIONBAR_UPDATE_COOLDOWN", function() end },
  { 4, "SPELL_UPDATE_COOLDOWN", function() end },
  { 4, "ACTIONBAR_UPDATE_STATE", function() end },
  { 1, "ACTIONBAR_SLOT_CHANGED", function(i) return math.mod(i, 12) + 1 end },
  { 2, "BAG_UPDATE", function(i) return 0 end },
  { 2, "UPDATE_MOUSEOVER_UNIT", function() end },
  { 1, "PLAYER_TARGET_CHANGED", function() end },
  { 2, "CHAT_MSG_ADDON", function(i) return "TWT", "x", "RAID", R(i) end },
}
if ADDS > 0 then
  -- (AoE: one spell is a line for every add it hits, all in one frame)
  for _, e in ipairs({
    { ADDS * 3, "CHAT_MSG_SPELL_FRIENDLYPLAYER_DAMAGE", function(i) return R(math.floor(i / 10)) .. "'s Blizzard hits Risen Whelp for " .. (100 + math.mod(i * 13, 300)) .. "." end },
    { ADDS * .5, "CHAT_MSG_SPELL_PERIODIC_CREATURE_DAMAGE", function(i) return "Risen Whelp suffers " .. (90 + math.mod(i, 60)) .. " Shadow damage from " .. R(i) .. "'s Corruption." end },
    { ADDS * .2, "CHAT_MSG_SPELL_AURA_GONE_OTHER", function(i) return "Blizzard fades from Risen Whelp." end },
    { ADDS * .2, "CHAT_MSG_COMBAT_CREATURE_VS_PARTY_HITS", function(i) return "Risen Whelp hits " .. R(i) .. " for " .. (90 + math.mod(i * 7, 90)) .. "." end },
    { ADDS / 25, "CHAT_MSG_COMBAT_HOSTILE_DEATH", function(i) return "Risen Whelp dies." end },
  }) do table.insert(MIX, e) end
end
-- PFUI_RAIDPROF_REAL=1: the message rates of the first real fight with 100 adds (24 Dec 2026)
if os.getenv("PFUI_RAIDPROF_REAL") then
  for _, e in ipairs({
    { 500, "UNIT_AURA", function(i) return "raid" .. (math.mod(i * 11, 40) + 1) end },
    { 400, "UNIT_AURA", function(i) return adds[1] and adds[math.mod(i * 11, ADDS) + 1].guid or "target" end },
    { 45, "UNIT_AURA", function() return "player" end },
    { 1300, "CHAT_MSG_SPELL_PERIODIC_CREATURE_DAMAGE", function(i) return "Risen Whelp suffers " .. (90 + math.mod(i, 60)) .. " Fire damage from " .. R(i) .. "'s Flamestrike." end },
    { 350, "UNIT_CASTEVENT", function(i) return "raid" .. (math.mod(i * 7, 40) + 1), adds[1] and adds[math.mod(i * 17, ADDS) + 1].guid or BOSS, "CAST", 133, 0 end },
    { 30, "UPDATE_MOUSEOVER_UNIT", function() end },
    { 300, "UNIT_HEALTH", function(i) return "raid" .. (math.mod(i * 7, 40) + 1) end },
    { 200, "UNIT_MANA", function(i) return "raid" .. (math.mod(i * 3, 40) + 1) end },
    { 1000, "UNIT_COMBAT", function(i) return adds[1] and adds[math.mod(i * 13, ADDS) + 1].guid or "target", "WOUND", "", 45 + math.mod(i, 40), 1 end },
    { 900, "CHAT_MSG_SPELL_FRIENDLYPLAYER_DAMAGE", function(i) return R(math.floor(i / 10)) .. "'s Blizzard hits Risen Whelp for " .. (100 + math.mod(i * 13, 300)) .. "." end },
  }) do table.insert(MIX, e) end
end
if OPEN then
  -- the other raid's fight in your log, casts with their targets (SuperWoW), three bosses taking turns as your target
  local function Foe(i) return adds[ADDS + math.mod(i * 7, 40) + 1] end
  local EVERY, seen = {}, {}
  for _, t in ipairs({ "debuffs", "spells" }) do
    for name in pairs(pfUI.env.L[t] or {}) do if type(name) == "string" and not seen[name] then seen[name] = true table.insert(EVERY, name) end end
  end
  table.sort(EVERY)
  print("RAIDPROF spells: " .. table.getn(EVERY) .. " different ones")
  local bosses, spells = { BOSS, adds[ADDS + 41].guid, adds[ADDS + 42].guid }, { 172, 10, 7386, 2120, 133, 980 }
  for _, e in ipairs({
    { 60, "CHAT_MSG_SPELL_HOSTILEPLAYER_DAMAGE", function(i) return Foe(i).e.name .. "'s " .. Sp(i) .. " hits " .. (math.mod(i, 2) == 0 and "Azuregos" or R(i)) .. " for " .. (300 + math.mod(i * 13, 900)) .. "." end },
    { 60, "CHAT_MSG_COMBAT_HOSTILEPLAYER_HITS", function(i) return Foe(i).e.name .. " hits " .. (math.mod(i, 2) == 0 and "Azuregoss" or R(i)) .. " for " .. (100 + math.mod(i * 13, 400)) .. "." end },
    { 30, "CHAT_MSG_SPELL_HOSTILEPLAYER_BUFF", function(i) return Foe(i).e.name .. "'s Flash Heal heals " .. Foe(i + 3).e.name .. " for " .. (900 + math.mod(i * 7, 900)) .. "." end },
    { 40, "CHAT_MSG_SPELL_PERIODIC_HOSTILEPLAYER_DAMAGE", function(i) return Foe(i).e.name .. " suffers " .. (90 + math.mod(i, 60)) .. " Shadow damage from " .. R(i) .. "'s Corruption." end },
    { 30, "CHAT_MSG_SPELL_FRIENDLYPLAYER_DAMAGE", function(i) return R(i) .. "'s " .. Sp(i) .. " hits Azuregos for " .. (300 + math.mod(i * 13, 900)) .. "." end },
    { 30, "CHAT_MSG_SPELL_FRIENDLYPLAYER_DAMAGE", function(i) return R(i) .. "'s " .. Sp(i) .. " hits Azuregoss for " .. (300 + math.mod(i * 13, 900)) .. "." end },
    { ADDS * .1, "CHAT_MSG_SPELL_PERIODIC_CREATURE_DAMAGE", function(i) return adds[math.mod(i * 13, ADDS) + 1].e.name .. " is afflicted by Corruption." end },
    { 80, "UNIT_CASTEVENT", function(i) return "raid" .. (math.mod(i * 7, 40) + 1), adds[math.mod(i * 17, ADDS) + 1].guid, "CAST", spells[math.mod(i, 6) + 1], 0 end },
    { 80, "UNIT_CASTEVENT", function(i) return Foe(i).guid, "raid" .. (math.mod(i, 40) + 1), math.mod(i, 2) == 0 and "START" or "CAST", spells[math.mod(i, 6) + 1], 2000 end },
    { ADDS * .3, "UNIT_AURA", function(i) return adds[math.mod(i * 11, ADDS) + 1].guid end },
    { 2, "PLAYER_TARGET_CHANGED", function(i) Mock.target = bosses[math.mod(i, 3) + 1] end },
    -- 20 tanks taunting off each other: the boss (and every add) turns to another one, the server's threat list each time
    { 8, "UNIT_CASTEVENT", function(i)
      local u = "raid" .. (math.mod(i * 7, 20) + 1)
      for _, b in ipairs(bosses) do Mock.units[b .. "target"] = Mock.units[u] end
      for k = 1, 40 do local a = adds[math.mod(i * 40 + k, ADDS) + 1] Mock.units[a.guid .. "target"] = Mock.units[u] end
      Mock.units.targettarget = Mock.units[u]
      return u, bosses[math.mod(i, 3) + 1], "CAST", 355, 0
    end },
    { 40, "CHAT_MSG_ADDON", function(i)
      local s = {}
      for k = 1, 20 do
        local m = math.mod(i + k, 20) + 1
        s[k] = Mock.units["raid" .. m].name .. ":" .. (k == 1 and 1 or 0) .. ":" .. (90000 + i * 10 - k * 700) .. ":" .. (101 - k) .. ":1"
      end
      return "TWT", "TWTv4=" .. table.concat(s, ";") .. ";", "RAID", R(i)
    end },
    -- every spell pfUI knows, cast by anybody on anything, again and again
    { 300, "CHAT_MSG_SPELL_FRIENDLYPLAYER_DAMAGE", function(i) return R(i) .. "'s " .. EVERY[math.mod(i, table.getn(EVERY)) + 1] .. " hits " .. adds[math.mod(i * 13, ADDS) + 1].e.name .. " for " .. (100 + math.mod(i * 17, 900)) .. "." end },
    { 60, "CHAT_MSG_SPELL_FRIENDLYPLAYER_BUFF", function(i) return R(i) .. " begins to cast " .. EVERY[math.mod(i * 3, table.getn(EVERY)) + 1] .. "." end },
    { 60, "CHAT_MSG_SPELL_PERIODIC_CREATURE_DAMAGE", function(i) return adds[math.mod(i * 13, ADDS) + 1].e.name .. " is afflicted by " .. EVERY[math.mod(i * 5, table.getn(EVERY)) + 1] .. "." end },
    { 60, "CHAT_MSG_SPELL_HOSTILEPLAYER_BUFF", function(i) return Foe(i).e.name .. " begins to cast " .. EVERY[math.mod(i * 7, table.getn(EVERY)) + 1] .. "." end },
    { 60, "UNIT_CASTEVENT", function(i) return "raid" .. (math.mod(i * 7, 40) + 1), adds[math.mod(i * 19, ADDS) + 1].guid, "CAST", 1 + math.mod(i * 97, 26000), 0 end },
  }) do table.insert(MIX, e) end
end
if not TEXT then
  table.insert(MIX, { os.getenv("PFUI_RAIDPROF_REAL") and 2400 or 300, "COMBAT_LOG_EVENT_UNFILTERED", function() end })
  local n = 0
  CombatLogGetCurrentEventInfo = function()
    n = n + 1
    local k, amt = math.mod(n, 6), 300 + math.mod(n * 13, 900)
    if k < 2 then return 0, "SWING_DAMAGE", false, "g" .. R(n), R(n), 0x514, 0, BOSS, "Onyxia", 0xa48, 0, amt, 0, 1, 0, 0, 0, k == 1 end
    if k == 2 then return 0, "SPELL_DAMAGE", false, "g" .. R(n), R(n), 0x514, 0, BOSS, "Onyxia", 0xa48, 0, 133, Sp(n), 4, amt, 0, 4 end
    if k == 3 then return 0, "SPELL_PERIODIC_DAMAGE", false, "g" .. R(n), R(n), 0x514, 0, BOSS, "Onyxia", 0xa48, 0, 172, "Corruption", 32, amt, 0, 32 end
    if k == 4 then return 0, "SPELL_HEAL", false, "g" .. R(n), R(n), 0x514, 0, "g" .. R(n + 3), R(n + 3), 0x514, 0, 2061, "Flash Heal", 2, amt, 0 end
    return 0, "SPELL_CAST_SUCCESS", false, "g" .. R(n), R(n), 0x514, 0, BOSS, "Onyxia", 0xa48, 0, 133, Sp(n), 4
  end
  if pfUI.meters.ClogApply then pfUI.meters.ClogApply() end
end
if os.getenv("PFUI_FRAMEPROF") == "leak" then
  octo_mix = MIX
  collectgarbage = stops
  fmeta.__index = slow
  return dofile("tests/leakwalk.lua")
end
-- PFUI_RAIDPROF_KB=1: the garbage alone (the counting makes garbage of its own)
local KB = os.getenv("PFUI_RAIDPROF_KB")
local part
local opsAt = {}
local rows, total, fails = {}, { ops = 0, calls = 0, kb = 0 }, {}
local peak, frames = {}, 0
local WHO, lines = os.getenv("PFUI_RAIDPROF_WHO"), {}
local tops = {}
local function Run(key, fn)
  local r = rows[key]
  if not r then r = { key = key, ops = 0, calls = 0, kb = 0, n = 0, top = 0 } rows[key] = r end
  octo_lines = WHO and string.find(key, WHO, 1, true) and lines or nil
  octo_ops = WHO and WHO ~= " " and octo_lines and opsAt or nil
  local good, err
  local m0 = collectgarbage("count")
  local ops, calls = 0, 0
  setKey = SET and key or nil
  if KB or SET then good, err = pcall(fn) else ops, calls = Count(function() good, err = pcall(fn) end) end
  local kb = collectgarbage("count") - m0
  octo_lines, octo_ops, setKey = nil, nil, nil
  if not good and not fails[key] then fails[key] = tostring(err) end
  r.ops, r.calls, r.kb, r.n = r.ops + ops, r.calls + calls, r.kb + math.max(0, kb), r.n + 1
  local cost = ops + calls * 20
  if part then part[key] = (part[key] or 0) + cost end
  if cost > r.top then r.top = cost end
  return cost
end
local where = {}
local function Where(f, fn, what)
  if not where[fn] then local i = debug.getinfo(fn, "S") where[fn] = string.gsub(i.short_src, "^%./", "") .. ":" .. i.linedefined end
  local at = where[fn]
  if f.octoEvery and what == "OnUpdate" then
    local i = debug.getinfo(f.octoEvery, "S")
    at = "every " .. string.gsub(i.short_src, "^%./", "") .. ":" .. i.linedefined
  end
  local name = f.name or "?"
  name = string.gsub(name, "^(pfRaid)%d+$", "%1*")
  name = string.gsub(name, "^(pfGroup)%d+$", "%1*")
  return name .. "  " .. at .. "  " .. what
end
if SET then KB = "1" end
stops("collect")
stops("stop")
-- PFUI_RAIDPROF_IN=meters.threat (with KB): the garbage of each function of that pfUI table, what it calls included
local INSIDE, inside = os.getenv("PFUI_RAIDPROF_IN"), {}
if INSIDE then
  local t = pfUI
  for part in string.gfind(INSIDE, "[^%.]+") do t = t[part] end
  for k, fn in pairs(t) do
    if type(fn) == "function" then
      local e = { k = k, kb = 0, n = 0 }
      table.insert(inside, e)
      t[k] = function(a, b, c, d, f, g2, h)
        local m = collectgarbage("count")
        local r1, r2, r3, r4, r5 = fn(a, b, c, d, f, g2, h)
        e.kb, e.n = e.kb + collectgarbage("count") - m, e.n + 1
        return r1, r2, r3, r4, r5
      end
    end
  end
end
-- (who listens is looked up once a frame: with 1000 plates there are 80 000 frames)
local heard, heardAt = {}, nil
local function Listeners(ev, fr)
  if heardAt ~= fr then heardAt, heard = fr, {} end
  if not next(heard) then
    for _, f in ipairs(Mock.frames) do
      if next(f.events) and f.scripts.OnEvent then for e in pairs(f.events) do heard[e] = heard[e] or {} table.insert(heard[e], f) end end
    end
    heard[0] = {}
  end
  return heard[ev] or heard[0]
end
local due, count = {}, 0
for m = 1, table.getn(MIX) do due[m] = 1 end
local FR = FPS * SECS
-- (half a second not measured: caches fill, and every method name is seen once)
local MEASURE
local realCount = Count
-- PFUI_RAIDPROF_MS=1 (with KB): real time instead, the text searches inside the engine included (the counting cannot see those)
local MS, ms, clockAt = os.getenv("PFUI_RAIDPROF_MS"), {}, nil
if MS then
  local run = Run
  Run = function(key, fn)
    local t = os.clock()
    local c = run(key, fn)
    ms[key] = (ms[key] or 0) + os.clock() - t
    return c
  end
end
Count = function(run) if MEASURE then return realCount(run) end run() return 0, 0 end
-- PFUI_RAIDPROF_LINES=1: the garbage of every single line (own work only, calls into other lines count there)
local BYLINE, lineKB = os.getenv("PFUI_RAIDPROF_LINES"), {}
for fr = -29, FR do
  if fr == 1 and BYLINE then
    local last, mem
    local info, cg = debug.getinfo, stops
    debug.sethook(function(_, line)
      local m = cg("count")
      if last then lineKB[last] = (lineKB[last] or 0) + m - mem end
      local i = info(2, "S")
      last = i.short_src .. ":" .. line
      mem = cg("count")
    end, "l")
  end
  if fr == 1 then
    MEASURE = true
    ms, clockAt = {}, os.clock()
    Quick()
    for k in pairs(rows) do rows[k] = nil end
    for k in pairs(fails) do fails[k] = nil end
  end
  Mock.now, Mock.clock = Mock.now + 1 / FPS, Mock.clock + 1 / FPS
  local cost = 0
  part = {}
  for m, e in ipairs(MIX) do
    if TEXT or not string.find(e[2], "^CHAT_MSG_[CS][OP]") or true then
      due[m] = due[m] + e[1] / FPS
      while due[m] >= 1 do
        due[m] = due[m] - 1
        count = count + 1
        local a1, a2, a3, a4, a5 = e[3](count)
        for _, f in ipairs(Listeners(e[2], fr)) do
          local fn = f.events[e[2]] and f.scripts.OnEvent
          if fn then
            cost = cost + Run(Where(f, fn, e[2]), function()
              this, event, arg1, arg2, arg3, arg4, arg5 = f, e[2], a1, a2, a3, a4, a5
              fn()
            end)
            this, event, arg1, arg2, arg3, arg4, arg5 = nil, nil, nil, nil, nil, nil, nil
          end
        end
      end
    end
  end
  -- (the adds: AoE lands ten times a second on a third of them; a dead one's plate goes and comes back as a new add)
  local EV = FPS < 30 and 1 or 6
  if ADDS > 0 and math.mod(fr + 30, EV) == 0 then
    local step = math.mod((fr + 30) / EV, 3)
    for i, a in ipairs(adds) do
      if math.mod(i, 3) == step then
        cost = cost + Run("game: an add's health drops", function()
          a.e.hp = a.e.hp - 1 - math.mod(i, 3)
          -- (its debuffs change too: one more, one stack more, or all gone)
          if OPEN then
            local d = math.mod(fr + i, 6)
            for k = 1, 4 do a.e.debuffs[k] = k <= d and DEBUFFS[math.mod(k + i, 4) + 1] or nil end
          end
          if a.e.hp <= 0 then
            a.game:Hide()
            a.e.hp = 100
            a.hb:SetValue(100)
            a.game:Show()
          else a.hb:SetValue(a.e.hp) end
        end)
      end
    end
  end
  -- (the parts on the shared clock, each on its own; the clock itself is counted with none of them due)
  local now = Mock.now
  for _, j in ipairs(pfUI.api.libclient.jobs) do
    local f = j.frame
    if f.octoJob == j then
      j.dueAt = j.dueAt or now + j.secs * math.random()
      if j.dueAt <= now then
        j.dueAt = now + j.secs
        if f:IsVisible() then
          local dt = now - (j.ranAt or now)
          j.ranAt = now
          cost = cost + Run(Where(f, f.octoEvery, "OnUpdate"), function() Mock.Run(f, "OnUpdate", dt) end)
        end
      end
    end
  end
  for _, f in ipairs(Mock.frames) do
    local fn = f.scripts.OnUpdate
    if fn and f ~= pfUI.api.libclient.clock and f:IsVisible() then
      cost = cost + Run(Where(f, fn, "OnUpdate"), function() Mock.Run(f, "OnUpdate", 1 / FPS) end)
    end
  end
  if MEASURE then
    peak[fr] = cost
    table.insert(tops, { fr = fr, cost = cost, part = part })
  end
  if collectgarbage("count") > 900000 then stops("collect") stops("stop") end
end
if SET then
  local l, n, same = {}, 0, 0
  for k, r in pairs(sets) do if r[1] / SECS >= 5 then table.insert(l, { k, r[1], r[2] }) end n, same = n + r[1], same + r[2] end
  table.sort(l, function(a, b) return a[2] > b[2] end)
  print(string.format("RAIDPROF-S %.0f a second (%.0f a frame), %.0f of them set what was there", n / SECS, n / FR, same / SECS))
  for i = 1, 60 do if l[i] then print(string.format("RAIDPROF-S %7.0f a second, %6.0f the same  %s", l[i][2] / SECS, l[i][3] / SECS, l[i][1])) end end
end
if MS then
  print(string.format("RAIDPROF-MS %.0f ms for %.1f s of fight", (os.clock() - clockAt) * 1000, SECS))
  local l = {}
  for k, v in pairs(ms) do table.insert(l, { k, v }) end
  table.sort(l, function(a, b) return a[2] > b[2] end)
  for i = 1, 14 do if l[i] then print(string.format("RAIDPROF-MS %7.0f ms a second  %s", l[i][2] * 1000 / SECS, l[i][1])) end end
end
-- the moments: one event, then a third of a second of frames (what it leaves for later is in there): the longest frame
-- (not in the 1000-add fight: 840 frames more)
if not KB and not OPEN and FPS == 60 then
  local ONCE = { { "PLAYER_REGEN_ENABLED" }, { "PLAYER_REGEN_DISABLED" }, { "PLAYER_TARGET_CHANGED" }, { "PLAYER_AURAS_CHANGED" },
    { "UNIT_INVENTORY_CHANGED", "player" }, { "BAG_UPDATE", 0 }, { "RAID_ROSTER_UPDATE" }, { "PARTY_MEMBERS_CHANGED" }, { "UNIT_PET", "player" },
    { "SPELLCAST_START", "Fireball", 2500 }, { "SPELLCAST_STOP" }, { "ACTIONBAR_SLOT_CHANGED", 3 }, { "ACTIONBAR_SLOT_CHANGED", 0 }, { "ACTIONBAR_PAGE_CHANGED" },
    { "UPDATE_BONUS_ACTIONBAR" }, { "UPDATE_SHAPESHIFT_FORMS" }, { "PLAYER_COMBO_POINTS" }, { "UPDATE_INVENTORY_ALERTS" },
    { "PLAYER_XP_UPDATE" }, { "CHAT_MSG_LOOT", "You receive loot: |cffffffff|Hitem:6948:0:0:0|h[Hearthstone]|h|r." }, { "RAID_TARGET_UPDATE" },
    { "CHAT_MSG_COMBAT_HOSTILE_DEATH", "Onyxia dies." }, { "CHAT_MSG_COMBAT_FRIENDLY_DEATH", "RaiderB dies." }, { "UPDATE_FACTION" }, { "PLAYER_DEAD" },
    { "PLAYER_FLAGS_CHANGED", "raid1" }, { "SPELL_UPDATE_COOLDOWN" }, { "UPDATE_BINDINGS" }, { "SKILL_LINES_CHANGED" }, { "QUEST_LOG_UPDATE" },
    { "CHAT_MSG_RAID", "hello", "RaiderB" }, { "CHAT_MSG_MONSTER_YELL", "How fortuitous", "Onyxia" }, { "ZONE_CHANGED" }, { "ZONE_CHANGED_INDOORS" },
    { "MINIMAP_ZONE_CHANGED" }, { "UNIT_PORTRAIT_UPDATE", "raid3" }, { "UNIT_MODEL_CHANGED", "raid3" }, { "UNIT_FACTION", "raid3" }, { "CURSOR_UPDATE" }, { "" } }
  local savedRows, usual = rows, nil
  local out = {}
  for _, o in ipairs(ONCE) do
    rows, part = {}, {}
    local worst, worstPart = 0, {}
    for fr = 0, 20 do
      Mock.now, Mock.clock = Mock.now + 1 / 60, Mock.clock + 1 / 60
      part = {}
      local cost = 0
      if fr == 0 then
        for _, f in ipairs(Mock.frames) do
          local fn = f.events[o[1]] and f.scripts.OnEvent
          if fn then
            cost = cost + Run(Where(f, fn, o[1]), function()
              this, event, arg1, arg2, arg3, arg4, arg5 = f, o[1], o[2], o[3], o[4], nil, nil
              fn()
            end)
            this, event, arg1, arg2, arg3, arg4, arg5 = nil, nil, nil, nil, nil, nil, nil
          end
        end
      end
      for _, f in ipairs(Mock.frames) do
        local fn = f.scripts.OnUpdate
        if fn and f:IsVisible() then cost = cost + Run(Where(f, fn, "OnUpdate"), function() Mock.Run(f, "OnUpdate", 1 / 60) end) end
      end
      if cost > worst then worst, worstPart = cost, part end
    end
    if collectgarbage("count") > 900000 then stops("collect") stops("stop") end
    table.insert(out, { o[1] .. " " .. tostring(o[2] or ""), worst, worstPart })
  end
  rows = savedRows
  table.sort(out, function(a, b) return a[2] > b[2] end)
  for _, o in ipairs(out) do
    local p, s = {}, ""
    for k, c in pairs(o[3]) do table.insert(p, { k, c }) end
    table.sort(p, function(a, b) return a[2] > b[2] end)
    for j = 1, 3 do if p[j] then s = s .. string.format("  | %.0fk %s", p[j][2] / 1000, string.gsub(p[j][1], "  ", " ")) end end
    print(string.format("RAIDPROF-1 %5.0fk %s%s", o[2] / 1000, o[1], s))
  end
end
if BYLINE then
  debug.sethook()
  local l, sum = {}, 0
  for k, v in pairs(lineKB) do table.insert(l, { k, v }) sum = sum + v end
  table.sort(l, function(a, b) return a[2] > b[2] end)
  print(string.format("RAIDPROF-A %.0f KB a second", sum / SECS))
  for i = 1, 70 do if l[i] then print(string.format("RAIDPROF-A %7.1f  %s", l[i][2] / SECS, l[i][1])) end end
end
table.sort(inside, function(a, b) return a.kb > b.kb end)
for i = 1, math.min(25, table.getn(inside)) do
  local e = inside[i]
  if e.kb > 1 then print(string.format("RAIDPROF-IN %8.1f KB %6.0f calls a second  %s", e.kb / SECS, e.n / SECS, e.k)) end
end
local list = {}
for _, r in pairs(rows) do
  table.insert(list, r)
  total.ops, total.calls, total.kb = total.ops + r.ops, total.calls + r.calls, total.kb + r.kb
end
table.sort(peak)
print(string.format("RAIDPROF a second of a 40-player fight: %.0fk instructions, %.0f game calls, %.0f KB garbage; frame: usual %.1fk, worst %.1fk",
  total.ops / SECS / 1000, total.calls / SECS, total.kb / SECS, peak[math.floor(FR / 2)] / 1000, peak[FR] / 1000))
table.sort(list, function(a, b) return a.ops + a.calls * 20 > b.ops + b.calls * 20 end)
for i = 1, math.min(60, table.getn(list)) do
  local r = list[i]
  print(string.format("RAIDPROF %8.1fk %7.0f calls %7.1f KB %6.0f runs  worst %6.1fk  %s", r.ops / SECS / 1000, r.calls / SECS, r.kb / SECS, r.n / SECS, r.top / 1000, r.key))
end
table.sort(list, function(a, b) return a.kb > b.kb end)
for i = 1, 25 do
  local r = list[i]
  if r then print(string.format("RAIDPROF-G %7.1f KB %6.0f runs  %s", r.kb / SECS, r.n / SECS, r.key)) end
end
table.sort(list, function(a, b) return a.top > b.top end)
for i = 1, 20 do
  local r = list[i]
  if r then print(string.format("RAIDPROF-W worst run %7.1fk  %6.1f runs a second  %s", r.top / 1000, r.n / SECS, r.key)) end
end
for at, n in pairs(lines) do if n / SECS >= 5 then print(string.format("RAIDPROF-L %6.0f  %s", n / SECS, at)) end end
-- (instructions by line, with a WHO)
local byFn = {}
for at, n in pairs(opsAt) do if n / SECS >= 200 then print(string.format("RAIDPROF-O %7.0f  %s", n / SECS, at)) end end
for k, e in pairs(fails) do print("RAIDPROF-ERR " .. k .. ": " .. string.sub(e, 1, 160)) end
-- the slowest frames and what was in them
table.sort(tops, function(a, b) return a.cost > b.cost end)
for i = 1, 8 do
  local t, p = tops[i], {}
  for k, c in pairs(t.part) do table.insert(p, { k, c }) end
  table.sort(p, function(a, b) return a[2] > b[2] end)
  local s = ""
  for j = 1, 6 do if p[j] then s = s .. string.format("\n      %6.0fk %s", p[j][2] / 1000, p[j][1]) end end
  print(string.format("RAIDPROF-F frame %d: %.0fk", t.fr, t.cost / 1000) .. s)
end
local cur = pfUI.meters and pfUI.meters.current
local dmg, who = 0, 0
for _, a in pairs(cur and cur.actors or {}) do dmg, who = dmg + a.damage, who + 1 end
print("RAIDPROF meters: " .. who .. " people, " .. dmg .. " damage")
