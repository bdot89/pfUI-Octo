-- OctoLoot builder (16 Dec 2026, exotico / user: "every single quest"): every quest of pfQuest's database (the copy
-- built into pfUI, Turtle data merged) that belongs to an OctoLoot instance, as Q lines. Run on LuaHost from pfUI:
--   ..\DmorphOcto\tools\LuaHost\bin\LuaHost.exe tools\octoloot\allquests.lua <out.txt>
-- A quest belongs to an instance when something it needs is there: a mob to kill, an item that drops there (from a
-- mob, an object or the instance's own loot lists), an object to use, or its giver / hand-in stands inside.
-- "Inside" = a unit / object with a spawn in one of the instance's zone ids, or a boss of OctoLoot's own lists.
-- Side: pfQuest's race mask (77 / 589 = Alliance races, 178 / 434 = Horde); no mask = both.
-- Rewards stay as Atlas-CFM gave them (octoloot-data.lua Q lines); pfQuest has no reward lists, so new quests have none
-- and the quest guide reads the rest (name, objective, chain) live from pfDB as before.
local out = (arg and arg[1]) or ((os.getenv("OCTOLOOT_WORK") or (os.getenv("TEMP") .. "/octoloot-work")) .. "/allquests.txt")
pfDB = setmetatable({}, { __index = function(t, k) local v = {} rawset(t, k, v) return v end })
local function load(p) local f = assert(loadfile("pfquest/db/" .. p)) f() end
load("merged-quests-data.lua")
-- units / objects / items: pfQuest's lazy texts (Turtle already merged in), one record a text
pfQuestOctoRaw = { items = {}, units = {}, objects = {}, refloot = {} }
load("lazy-units.lua") load("lazy-objects.lua") load("lazy-items.lua")
load("enUS/zones.lua") load("enUS/zones-turtle.lua")
for kind, raw in pairs(pfQuestOctoRaw) do
  local t = {}
  for id, text in pairs(raw) do
    local fn = loadstring("return " .. text)
    local ok, v = pcall(fn or function() end)
    if ok and type(v) == "table" then t[id] = v end
  end
  pfDB[kind]["data"] = t
end
pfUI = {}
local f = assert(loadfile("modules/octoloot-data.lua")) f()
local g = assert(loadfile("modules/octoloot-pages.lua")) g()

local function merged(kind)
  local base, tur = pfDB[kind]["data"] or {}, pfDB[kind]["data-turtle"] or {}
  return function(id) local t = tur[id] if t == "_" then return nil end return t or base[id] end, base, tur
end
local unit, units, unitsT = merged("units")
local object, objects, objectsT = merged("objects")
local item = merged("items")
local quests = pfDB["quests"]["data"]

-- instances: key, name, zone id (I line field 11), bosses' npc ids, every item id their lists name
local inst, order = {}, {}
local cur
local function read(text)
  for line in string.gmatch(text, "[^\n]+") do
    local kind = string.sub(line, 1, 1)
    local fld = {}
    for x in string.gmatch(line .. "^", "([^%^]*)%^") do table.insert(fld, x) end
    if kind == "I" then
      cur = { key = fld[2], name = fld[3], kind = fld[4], zone = tonumber(fld[11]), npc = {}, items = {}, zones = {} }
      inst[cur.key] = cur
      table.insert(order, cur)
    elseif kind == "B" and cur then
      local id = tonumber(fld[5])
      if id and id > 0 and fld[4] ~= "o" then cur.npc[id] = true end
      for id2 in string.gmatch(fld[6] or "", "(%d+)") do cur.items[tonumber(id2)] = true end
    end
  end
end
read(pfUI.octolootData)
read(pfUI.octolootPages)

-- zone ids by name (an instance name names its zones: "Zul'Gurub" = 19 and 1977)
local byName = {}
for _, src in ipairs({ pfDB["zones"]["enUS"] or {}, pfDB["zones"]["enUS-turtle"] or {} }) do
  for id, n in pairs(src) do
    local k = string.lower(n)
    byName[k] = byName[k] or {}
    byName[k][id] = true
  end
end
-- OctoLoot names that are not the zone's name
local ZALIAS = {
  ScarletMonasteryGraveyard = "scarlet monastery", ScarletMonasteryLibrary = "scarlet monastery",
  ScarletMonasteryArmory = "scarlet monastery", ScarletMonasteryCathedral = "scarlet monastery",
  DireMaulEast = "dire maul", DireMaulWest = "dire maul", DireMaulNorth = "dire maul",
  BlackrockSpireLower = "blackrock spire", BlackrockSpireUpper = "blackrock spire",
  TheTempleofAhnQiraj = "ahn'qiraj", TheRuinsofAhnQiraj = "ruins of ahn'qiraj", TheSunkenTemple = "the temple of atal'hakkar",
  ["p-StormpikeFrostwolf"] = "alterac valley", ["p-ArathorDefilers"] = "arathi basin", ["p-SentinelsOutriders"] = "warsong gulch",
}
for _, x in ipairs(order) do
  if x.zone then x.zones[x.zone] = true end
  for _, n in ipairs({ ZALIAS[x.key] or "", string.lower(x.name or "") }) do
    if byName[n] then for id in pairs(byName[n]) do x.zones[id] = true end end
  end
end

-- units / objects with a spawn in an instance zone
local zoneInst = {}
for _, x in ipairs(order) do
  if x.kind == "d" or x.kind == "r" or x.kind == "p" then
    for z in pairs(x.zones) do zoneInst[z] = zoneInst[z] or {} table.insert(zoneInst[z], x) end
  end
end
local function spawnsIn(rec, set)
  if type(rec) ~= "table" or type(rec.coords) ~= "table" then return end
  -- inside ONLY: a Defias that also stands in Westfall makes "kill Defias" a Westfall quest
  for _, c in pairs(rec.coords) do if c[3] and not zoneInst[c[3]] then return end end
  for _, c in pairs(rec.coords) do
    local z = c[3]
    if z and zoneInst[z] then for _, x in ipairs(zoneInst[z]) do set[x] = true end end
  end
end
local unitIn, objIn = {}, {}
local function scan(list, into)
  for id, rec in pairs(list) do
    if rec ~= "_" then
      local s = {}
      spawnsIn(rec, s)
      if next(s) then into[id] = into[id] or {} for x in pairs(s) do into[id][x] = true end end
    end
  end
end
scan(units, unitIn) scan(unitsT, unitIn) scan(objects, objIn) scan(objectsT, objIn)
for _, x in ipairs(order) do
  for id in pairs(x.npc) do unitIn[id] = unitIn[id] or {} unitIn[id][x] = true end
end
-- items: dropped by an inside unit / object, or on an instance's own loot list (bosses only: d / r)
local itemIn = {}
local function addItem(id, x) itemIn[id] = itemIn[id] or {} itemIn[id][x] = true end
for _, x in ipairs(order) do
  if x.kind == "d" or x.kind == "r" then for id in pairs(x.items) do addItem(id, x) end end
end
local function itemPlaces(id)
  local s = {}
  if itemIn[id] then for x in pairs(itemIn[id]) do s[x] = true end end
  local rec = item(id)
  if type(rec) == "table" then
    -- only an item that is got INSIDE: dropping there at 1 % or more, and no outside mob or object drops it as well
    -- (Westfall Stew's murloc eyes drop from the Deadmines' murlocs too, but the quest is a Westfall one)
    local outside = false
    for uid, pct in pairs(rec.U or {}) do if not unitIn[uid] and (tonumber(pct) or 0) >= 1 then outside = true end end
    for oid in pairs(rec.O or {}) do if not objIn[oid] then outside = true end end
    if not outside then
      for uid, pct in pairs(rec.U or {}) do if unitIn[uid] and (tonumber(pct) or 0) >= 1 then for x in pairs(unitIn[uid]) do s[x] = true end end end
      for oid in pairs(rec.O or {}) do if objIn[oid] then for x in pairs(objIn[oid]) do s[x] = true end end end
    end
  end
  return s
end

-- race bits: Alliance 1 human, 4 dwarf, 8 night elf, 64 gnome, 512 high elf; Horde 2 orc, 16 undead, 32 tauren,
-- 128 troll, 256 goblin
local function bit(n, b) return math.floor(n / b) % 2 == 1 end
local function sides(race)
  race = tonumber(race)
  if not race or race == 0 then return "AH" end
  local a = bit(race, 1) or bit(race, 4) or bit(race, 8) or bit(race, 64) or bit(race, 512)
  local h = bit(race, 2) or bit(race, 16) or bit(race, 32) or bit(race, 128) or bit(race, 256)
  return (a and "A" or "") .. (h and "H" or "")
end

local lines, count, per = {}, 0, {}
for qid, q in pairs(quests) do
  if type(q) == "table" then
    local s = {}
    local obj = q.obj or {}
    for _, uid in ipairs(obj.U or {}) do if unitIn[uid] then for x in pairs(unitIn[uid]) do s[x] = true end end end
    for _, oid in ipairs(obj.O or {}) do if objIn[oid] then for x in pairs(objIn[oid]) do s[x] = true end end end
    for _, iid in ipairs(obj.I or {}) do for x in pairs(itemPlaces(iid)) do s[x] = true end end
    for _, k in ipairs({ "start", "end" }) do
      local w = q[k] or {}
      for _, uid in ipairs(w.U or {}) do if unitIn[uid] then for x in pairs(unitIn[uid]) do s[x] = true end end end
      for _, oid in ipairs(w.O or {}) do if objIn[oid] then for x in pairs(objIn[oid]) do s[x] = true end end end
    end
    -- a quest that touches more than 3 instances is a generic one (a world item / rep turn-in): not listed
    local n = 0
    for _ in pairs(s) do n = n + 1 end
    if n > 0 and n <= 3 then
      local sd = sides(q.race)
      for x in pairs(s) do
        for i = 1, string.len(sd) do
          table.insert(lines, { key = x.key, side = string.sub(sd, i, i), id = qid })
          count = count + 1
          per[x.key] = (per[x.key] or 0) + 1
        end
      end
    end
  end
end
table.sort(lines, function(a, b) if a.key ~= b.key then return a.key < b.key end if a.side ~= b.side then return a.side < b.side end return a.id < b.id end)
local fo = assert(io.open(out, "w"))
for _, l in ipairs(lines) do fo:write(l.key, "\t", l.side, "\t", l.id, "\n") end
fo:close()
local keys = {}
for k, n in pairs(per) do table.insert(keys, k .. "=" .. n) end
table.sort(keys)
print(count .. " instance quest lines; " .. table.concat(keys, " "))
