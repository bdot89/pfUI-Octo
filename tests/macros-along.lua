-- pfUI Octo: your macros come along when a new layout goes on (24 Dec 2026), and nameplates in a crowd; run by tests\run.lua
local ok = octo_ok
local RL, L, SC, CDM = pfUI.readylayouts, pfUI.layouts, pfUI.sharedscreens or pfUI.screens, pfUI.cdm
local C = pfUI_config
local function Copy(t) if type(t) ~= "table" then return t end local o = {} for k, v in pairs(t) do o[k] = Copy(v) end return o end
ok(RL and RL.Macros and SC and SC.OwnMacros and SC.PutMacros, "macros along: loaded")
if not RL or not RL.Macros or not SC or not SC.OwnMacros then return end

local names = { "GetMacroInfo", "GetMacroIndexByName", "HasAction", "GetActionText" }
local real = {}
for _, k in ipairs(names) do real[k] = rawget(_G, k) end
local MACROS = { { "Trinket", "Interface\\Icons\\T", "/use Trinket" }, { "Burst", "Interface\\Icons\\B", "/cast Fear" }, { "Side", "Interface\\Icons\\S", "/wave" } }
_G.GetMacroInfo = function(i) local m = MACROS[i] if m then return m[1], m[2], m[3] end end
_G.GetMacroIndexByName = function(n) for i, m in ipairs(MACROS) do if m[1] == n then return i end end return 0 end
local slots = { [40] = "Side", [100] = "Side" }
_G.HasAction = function(s) return slots[s] and 1 or nil end
_G.GetActionText = function(s) return slots[s] end
for _, k in ipairs(names) do pfUI.env[k] = nil end

local was = { bars = Copy(C.cdm.bars), b4 = C.bars.bar4.enable, b9 = C.bars.bar9.enable }
for i = table.getn(C.cdm.bars), 1, -1 do table.remove(C.cdm.bars, i) end
table.insert(C.cdm.bars, { name = "Mine", click = "1", lclick = "use", spells = { { name = "Burst", kind = "macro" }, { name = "Fireball", kind = "spell" },
  { name = "Trinket", kind = "macro" }, { name = "Deleted", kind = "macro" } } })
C.bars.bar4.enable, C.bars.bar9.enable = "1", "0"
Mock.now = Mock.now + 5
local on, list = RL.Macros(C)
ok(on["4"] and not on["9"] and not on["1"], "the action bars with a macro on them are found, only those that are on")
ok(table.getn(list) == 2 and list[1].e.name == "Burst" and list[2].e.name == "Trinket", "the macros on the cooldown rows, a deleted one not")

-- in every layout, on every screen: a bar for them, a row for them, nothing on top of anything
local n, bad = 0, {}
local function Look(sp)
  for _, scr in ipairs({ { 1920, 1080 }, { 2560, 1600 }, { 3440, 1440 }, { 1366, 768 } }) do
    local plan = RL.Plan(sp, scr[1], scr[2], nil, true)
    n = n + 1
    local at = tostring(sp.name) .. " " .. scr[1]
    if not plan.bar4 then table.insert(bad, at .. ": no fourth bar") end
    if not plan.macros or plan.macros.n ~= 2 then table.insert(bad, at .. ": no macro row") end
    for i, a in ipairs(plan) do
      if a.x1 < 0 or a.y1 < 0 or a.x2 > scr[1] or a.y2 > scr[2] then table.insert(bad, at .. ": " .. a.id .. " off the screen") end
      for j = i + 1, table.getn(plan) do
        local c = plan[j]
        if a.x1 < c.x2 and c.x1 < a.x2 and a.y1 < c.y2 and c.y1 < a.y2 then table.insert(bad, at .. ": " .. a.id .. " over " .. c.id) end
      end
    end
  end
end
local all = {}
for _, set in ipairs({ RL.SPECS, RL.GROUPS }) do for _, l in pairs(set) do for _, sp in ipairs(l) do table.insert(all, set == RL.GROUPS and RL.ForMe(sp) or sp) end end end
for _, sp in ipairs(all) do Look(sp) end
for i = 1, math.min(12, table.getn(bad)) do print("   " .. bad[i]) end
ok(n >= 200 and table.getn(bad) == 0, "macros have a place in every ready-made layout, over nothing else (" .. n .. " looked at, " .. table.getn(bad) .. " bad)")

local low
for _, sp in ipairs(all) do if sp.bars == "low" then low = sp break end end
local cfg, pos = Copy(C), {}
RL.Write(cfg, pos, low, RL.Plan(low, 1920, 1080, nil, true), 1, 1920)
local row = cfg.cdm.bars[table.getn(cfg.cdm.bars)]
ok(cfg.bars.bar4.enable == "1" and pos.pfActionBarVertical, "the fourth bar stays on, with a place")
ok(row.name == "Macros" and row.spells[1].name == "Burst" and row.spells[2].kind == "macro" and row.click == "1"
  and pos["pfCDM" .. table.getn(cfg.cdm.bars)], "a row of its own for the macros, clicked as before")
ok(C.cdm.bars[1].name == "Mine" and table.getn(C.cdm.bars[1].spells) == 4, "your own rows are not touched")

-- another player's layout: their bars and rows, your macros
cfg, pos = Copy(C), { pfActionBarVertical = { anchor = "RIGHT", xpos = -5, ypos = 7 }, pfCDM1 = { anchor = "TOP", xpos = 1, ypos = -2 } }
local keep = SC.OwnMacros(cfg, pos)
cfg.bars.bar4 = { enable = "0", icon_size = "99" }
cfg.cdm.bars = { { name = "Theirs", spells = { { name = "Frostbolt", kind = "spell" } } } }
for k in pairs(pos) do pos[k] = nil end
SC.PutMacros(cfg, pos, keep)
ok(cfg.bars.bar4.enable == "1" and cfg.bars.bar4.icon_size ~= "99" and pos.pfActionBarVertical.xpos == -5, "a shared layout: your bar with a macro stays where it was")
ok(table.getn(cfg.cdm.bars) == 2 and cfg.cdm.bars[2].spells[2].name == "Trinket" and pos.pfCDM2.ypos == -2, "and your macros after their rows")
SC.PutMacros(cfg, pos, SC.OwnMacros(cfg, pos))
ok(table.getn(cfg.cdm.bars) == 2, "never twice")

for i = table.getn(C.cdm.bars), 1, -1 do table.remove(C.cdm.bars, i) end
slots = {}
Mock.now = Mock.now + 5
local plain = RL.Plan(low, 1920, 1080, nil, true)
ok(not plain.bar4 and not plain.macros, "without macros a layout looks as it was made")
for i, b in ipairs(was.bars) do C.cdm.bars[i] = b end
C.bars.bar4.enable, C.bars.bar9.enable = was.b4, was.b9
for _, k in ipairs(names) do _G[k] = real[k] pfUI.env[k] = nil end

-- ---------------------------------------------------------------- nameplates in a crowd

local NP, P = pfUI.nameplates, pfUI.plates

-- ---------------------------------------------------------------- "afflicted by" lines, cut instead of matched

do
  local LD = pfUI.api.libdebuff
  local same = 0
  local lines = { "Crowd Mob is afflicted by Corruption.", "Crowd Mob is afflicted by Sunder Armor (3).", "A is afflicted by B.",
    "Odd is afflicted by name is afflicted by Rend.", "Crowd Mob is afflicted by ", " is afflicted by Rend.", "Crowd Mob is afflicted by X",
    "Mob suffers 12 Shadow damage from Bob's Corruption." }
  for _, l in ipairs(lines) do
    local a, b = LD.ReadAfflicted(l)
    local c, d = pfUI.api.cmatch(l, pfUI.env.AURAADDEDOTHERHARMFUL or _G.AURAADDEDOTHERHARMFUL)
    if a == c and b == d then same = same + 1 else print("  afflicted: " .. l .. " -> " .. tostring(a) .. "|" .. tostring(b) .. " not " .. tostring(c) .. "|" .. tostring(d)) end
  end
  ok(same == table.getn(lines), "\"afflicted by\" lines: the same names as the pattern (" .. same .. ", " .. tostring(_G.AURAADDEDOTHERHARMFUL) .. ")")
end

-- ---------------------------------------------------------------- aura lists filled in place (ClassicAPI's buf)

do
  local lc, AU = pfUI.api.libclient, P.Auras
  local had = _G.C_UnitAuras
  local made, bufs = 0, 0
  local src = { HARMFUL = { { spellId = 172, name = "Corruption", icon = "I\\Corr", duration = 18, expirationTime = GetTime() + 9, sourceGUID = "0xME" },
                            { spellId = 853, name = "Hammer of Justice", icon = "I\\Ham", duration = 6, expirationTime = GetTime() + 3 } },
                HELPFUL = { { spellId = 11958, name = "Ice Block", icon = "I\\Ice", duration = 10, expirationTime = GetTime() + 5 } } }
  local function Fill(filter, out)
    local n = 0
    for i, a in ipairs(src[filter]) do
      n = i
      local e = out[i]
      if not e then e = {} out[i] = e made = made + 1 end
      e.spellId, e.name, e.icon, e.duration, e.expirationTime, e.sourceGUID = a.spellId, a.name, a.icon, a.duration, a.expirationTime, a.sourceGUID
    end
    for i = table.getn(out), n + 1, -1 do out[i] = nil end
    return out
  end
  local function New(u, filter, max, rule, dir, buf) if buf then bufs = bufs + 1 end return Fill(filter, buf or {}) end
  local function Old(u, filter) return Fill(filter, {}) end
  local function Zero(u, filter, max, rule, dir, buf) if buf then return buf end return Fill(filter, {}) end
  local function Bad(u, filter, a, b, c, buf) if buf then error("bad argument") end return Fill(filter, {}) end
  local realD, realB, realS, realE = UnitDebuff, UnitBuff, SpellInfo, UnitExists
  UnitDebuff = function(u, i) local a = src.HARMFUL[i] if a then return a.icon, 1, "Magic", a.spellId end end
  UnitBuff = function(u, i) local a = src.HELPFUL[i] if a then return a.icon, 1, a.spellId end end
  SpellInfo = function(id) for _, l in pairs(src) do for _, a in ipairs(l) do if a.spellId == id then return a.name end end end end
  UnitExists = function(u) if u == "player" then return 1, "0xME" end return realE(u) end
  for _, k in ipairs({ "UnitDebuff", "UnitBuff", "SpellInfo", "UnitExists" }) do _G[k] = ({ UnitDebuff = UnitDebuff, UnitBuff = UnitBuff, SpellInfo = SpellInfo, UnitExists = UnitExists })[k] end
  local function Look(get)
    _G.C_UnitAuras = { GetUnitAuras = get }
    pfUI.env.C_UnitAuras = nil
    local o, out = {}, ""
    for pass = 1, 3 do
      out = ""
      for _, e in ipairs(AU.Read(o, "0xF1300000000B0001")) do
        out = out .. e.name .. "," .. tostring(e.kind) .. "," .. tostring(e.mine) .. "," .. string.format("%.1f", (e.ends or 0) - GetTime()) .. "," .. tostring(e.cc and true) .. "," .. tostring(e.important and true) .. ";"
      end
    end
    return out
  end
  local plain = Look(Old)
  ok(string.find(plain, "Corruption,debuff,true,9.0", 1, true) and string.find(plain, "Ice Block,buff,nil,5.0,nil,true", 1, true), "auras read from ClassicAPI (" .. plain .. ")")
  local fresh = Look(New)
  ok(fresh == plain and bufs > 0, "the same auras from lists filled in place")
  ok(Look(Zero) == plain, "a ClassicAPI that hands back an empty list: the plain call stays")
  ok(Look(Bad) == plain, "one that errors on it: the plain call stays")
  Look(New)
  local o = {}
  AU.Read(o, "0xF1300000000B0001")
  made = 0
  for i = 1, 20 do AU.Read(o, "0xF1300000000B0001") end
  ok(made == 0, "twenty more reads make no new aura (" .. made .. ")")
  local keep = src.HARMFUL
  src.HARMFUL = { keep[2] }
  local list = AU.Read(o, "0xF1300000000B0001")
  ok(table.getn(list) == 2 and list[1].name == "Hammer of Justice" and not list[1].mine, "an aura that ran out is gone, nothing left of it in the next (" .. table.getn(list) .. ")")
  src.HARMFUL, src.HELPFUL = {}, {}
  ok(table.getn(AU.Read(o, "0xF1300000000B0001")) == 0, "no auras: an empty list")
  UnitDebuff, UnitBuff, SpellInfo, UnitExists = realD, realB, realS, realE
  _G.UnitDebuff, _G.UnitBuff, _G.SpellInfo, _G.UnitExists = realD, realB, realS, realE
  _G.C_UnitAuras = had
end
ok(P.CrowdFps(30, 30) == 30 and math.abs(P.CrowdFps(100, 30) - 5.4) < .01 and P.CrowdFps(60, 30) == 15 and P.CrowdFps(900, 30) == 3 and P.CrowdFps(100, 5) == 3, "up to 30 plates redraw as set, more take turns, 3 a second at least")
local function Plate(i, hp)
  local e = Mock.Enemy("0xF1300000000B000" .. i, "Crowd Mob", "WARRIOR", 5, 5, { npc = true, combat = true, hp = hp })
  local game = Mock.Plate(e.guid)
  local hb = CreateFrame("StatusBar", nil, game)
  CreateFrame("StatusBar", nil, game)
  hb:SetMinMaxValues(0, 100)
  hb.value = hp
  hb:SetStatusBarColor(1, 0, 0, 1)
  local regions = {}
  for _, k in ipairs(pfUI.env.NAMEPLATE_OBJECTORDER) do
    local text = k == "name" or k == "level"
    local r = text and game:CreateFontString(nil, "OVERLAY") or game:CreateTexture(nil, "OVERLAY")
    r.GetObjectType = function() return text and "FontString" or "Texture" end
    r.GetTextColor = function() return 1, 1, 1 end
    if k == "levelicon" or k == "glow" or k == "raidicon" then r.shown = false end
    r.text = k == "name" and e.name or k == "level" and "60" or nil
    table.insert(regions, r)
  end
  game.GetRegions = function() return unpack(regions) end
  game.alpha = .95
  NP.OnCreate(game)
  return game, hb, game.nameplate
end
local shp, fmt, ex, pct = C.nameplates.showhp, C.nameplates.hptextformat, C.plates.execute, C.plates.executepct
C.nameplates.showhp, C.nameplates.hptextformat, C.plates.execute, C.plates.executepct = "1", "percent", "on", "20"
local game, hb, plate = Plate(1, 90)
local oldCast, oldChannel = pfUI.env.UnitCastingInfo, pfUI.env.UnitChannelInfo
pfUI.env.UnitCastingInfo, pfUI.env.UnitChannelInfo = oldCast or function() end, oldChannel or function() end
local full = 0
local data = NP.OnDataChanged
NP.OnDataChanged = function(a, b) full = full + 1 return data(a, b) end
local crowd = NP.crowd
NP.crowd = true
plate.tick, plate.istarget, plate.cache.mouseover, plate.eventcache = GetTime() + 1, nil, nil, nil
hb:SetValue(55)
ok(full == 0 and plate.health:GetValue() == 55 and plate.health.text:GetText() == "55%", "in a crowd a hit moves the bar and its text at once, nothing else")
hb:SetValue(54)
hb:SetValue(52)
ok(full == 0 and plate.health:GetValue() == 55 and plate.hitDue, "more hits in the same frame are drawn together")
local napping = { P.crowd.sleep, P.crowd.now }
P.crowd.sleep, P.crowd.now, plate.calmAt = true, GetTime(), GetTime() + 5
plate.hitDue = true
Mock.Run(game, "OnUpdate", .02)
ok(full == 0 and plate.health:GetValue() == 52 and plate.health.text:GetText() == "52%" and not plate.hitDue, "then the newest health is drawn, asleep or not")
P.crowd.sleep, P.crowd.now = unpack(napping)
plate.hitAt, plate.calmAt = nil, nil
hb:SetValue(15)
ok(full == 1 and plate.health:GetValue() == 15, "into execute range: the whole plate")
plate.hitAt = nil
hb:SetValue(12)
ok(full == 1 and plate.health.text:GetText() == "12%", "and quick again below it")
plate.hitAt = nil
hb:SetValue(100)
ok(full == 2, "back to full health: the whole plate")
plate.istarget = true
hb:SetValue(70)
ok(full == 3, "your target always redraws whole")
plate.istarget, plate.tick = nil, GetTime() - 1
plate.hitAt = nil
hb:SetValue(60)
ok(full == 3 and plate.health:GetValue() == 60, "a plate whose refresh is due still takes the hit the quick way")
game.nameplate.calmAt = nil
Mock.Run(game, "OnUpdate", .02)
ok(full == 4, "and gets the refresh on its own turn")
NP.crowd = false
plate.tick = GetTime() + 1
hb:SetValue(50)
ok(full == 5, "few plates: every hit redraws whole, as before")
NP.OnDataChanged, NP.crowd = data, crowd
C.nameplates.showhp, C.nameplates.hptextformat, C.plates.execute, C.plates.executepct = shp, fmt, ex, pct
-- (a mob asleep between two redraws: one look a frame; its cast or a new target wakes it)
do
  local was = { P.crowd.sleep, P.crowd.now, P.crowd.up, NP.crowd }
  local ticks, tick = 0, P.Tick
  P.Tick = function(a) ticks = ticks + 1 return tick(a) end
  P.crowd.sleep, P.crowd.now, plate.calmAt, plate.istarget, plate.eventcache = true, GetTime(), GetTime() + 5, nil, nil
  Mock.Run(game, "OnUpdate", .02)
  ok(ticks == 0 and P.crowd.up == was[3] + 1, "asleep: nothing is redrawn, but it still counts as a plate on screen")
  local counter
  for _, f in ipairs(Mock.frames) do if f.events.UNIT_CASTEVENT and f.events.UPDATE_MOUSEOVER_UNIT and f.scripts.OnUpdate and not f.name then counter = f end end
  P.crowd.guids["0xF1cast"] = plate
  local function Fire(ev, a, b, c) this, event, arg1, arg2, arg3 = counter, ev, a, b, c counter.scripts.OnEvent() this, event, arg1, arg2, arg3 = nil, nil, nil, nil, nil end
  Fire("UNIT_CASTEVENT", "0xF1cast", "", "START")
  Mock.Run(game, "OnUpdate", .02)
  ok(ticks == 1, "a mob that starts a cast is redrawn on the next frame")
  Fire("PLAYER_TARGET_CHANGED")
  ok(not P.crowd.sleep and P.crowd.wake > GetTime(), "a new target: every plate looks at itself for a moment")
  P.Tick, P.crowd.guids["0xF1cast"] = tick, nil
  P.crowd.sleep, P.crowd.now, P.crowd.up, NP.crowd = unpack(was)
end
pfUI.env.UnitCastingInfo, pfUI.env.UnitChannelInfo = oldCast, oldChannel
game:Hide()

-- ---------------------------------------------------------------- 1000 adds: fewer searches, the same answers
do
  local M = pfUI.meters
  local events, lines, bad, most = { "CHAT_MSG_SPELL_FRIENDLYPLAYER_DAMAGE", "CHAT_MSG_SPELL_PERIODIC_CREATURE_DAMAGE", "CHAT_MSG_COMBAT_HOSTILEPLAYER_HITS",
    "CHAT_MSG_SPELL_PARTY_BUFF", "CHAT_MSG_SPELL_AURA_GONE_OTHER", "CHAT_MSG_COMBAT_PARTY_MISSES", "CHAT_MSG_SPELL_DAMAGESHIELDS_ON_SELF" }, 0, {}, 0
  for _, ev in ipairs(events) do
    local list = M.SpecsFor(ev)
    local n, all = M.GroupSearches(list)
    most = math.max(most, all > 20 and n / all or 0)
    for _, spec in ipairs(M.specs) do
      local msg = string.gsub(string.gsub(string.gsub(spec.template, "%%%d%$", "%%"), "%%d", "123"), "%%s", "Bone Rat")
      -- every template tried the long way, longest first
      local want
      for i = 1, list.n do if not want and M.cfind(msg, list[i].template) then want = list[i] end end
      local r = M.Read(ev, msg)
      lines = lines + 1
      if (r and r.kind) ~= (want and want[2]) or r and want and (r.how ~= want.how or r.dot ~= want.dot or r.crit ~= want.crit) then table.insert(bad, msg) end
    end
  end
  ok(lines > 300 and not bad[1], "every combat line reads the same as trying all templates (" .. lines .. " lines)" .. (bad[1] and " - " .. table.getn(bad) .. ": " .. bad[1] or ""))
  ok(most > 0 and most < .7, "with fewer searches (" .. math.floor(most * 100) .. "% in a line that has none of the pieces)")
end
do
  local CT = pfUI.sct and pfUI.sct.CT or pfUI.CT
  local D = pfUI.dots
  local kids, seen = {}, {}
  for i = 1, 250 do local n = i kids[i] = { IsVisible = function() return true end, GetName = function() return "0xF1" .. n end } end
  local getn, getc, unit, sw = WorldFrame.GetNumChildren, WorldFrame.GetChildren, D.PlateUnit, D.SuperWoW
  WorldFrame.GetNumChildren, WorldFrame.GetChildren = function() return 250 end, function() return unpack(kids) end
  D.PlateUnit, D.SuperWoW = function(g) seen[g] = (seen[g] or 0) + 1 end, function() return true end
  local steps = 0
  D.plateAt = nil
  repeat D.ScanPlates(100) steps = steps + 1 until not D.plateAt or steps > 9
  local n, twice = 0, false
  for _, c in pairs(seen) do n = n + 1 if c > 1 then twice = true end end
  ok(steps == 3 and n == 250 and not twice, "250 plates looked through in 3 goes, each once (" .. steps .. ", " .. n .. ")")
  WorldFrame.GetNumChildren, WorldFrame.GetChildren, D.PlateUnit, D.SuperWoW = getn, getc, unit, sw
end
