-- pfUI Octo: pfQuest's items / units / objects / refloot kept as text and made into tables on demand
-- (pfquest\db\lazy.lua, built by tools\pfquest-lazy\build.lua, 29 Nov 2026), run by tests\run.lua.
local ok, DIR = octo_ok, octo_dir
-- tests\run.lua skips pfquest\ (the old data files broke this Lua's constant limit); the lazy files are loaded here,
-- in pfquest.xml's order, on a fresh pfDB (the game's is put back afterwards)
local keepDB, keepRaw, keepLazy, keepSkip = rawget(_G, "pfDB"), rawget(_G, "pfQuestOctoRaw"), rawget(_G, "pfQuestOctoLazy"), rawget(_G, "pfQuestOctoSkip")
_G.pfQuestOctoSkip = nil
local loaded = pcall(function()
  for _, f in ipairs({ "db/init.lua", "db/lazy.lua", "db/lazy-items.lua", "db/lazy-units.lua", "db/lazy-objects.lua", "db/lazy-refloot.lua" }) do
    dofile(DIR .. "/pfquest/" .. f)
  end
end)
local db = rawget(_G, "pfDB")
ok(loaded and type(db) == "table" and db.octoLazy, "pfQuest's database loads with the lazy tables")
local function Restore() _G.pfDB, _G.pfQuestOctoRaw, _G.pfQuestOctoLazy, _G.pfQuestOctoSkip = keepDB, keepRaw, keepLazy, keepSkip end
if not (loaded and type(db) == "table" and db.octoLazy) then Restore() return end
-- the xml must list them in this order, and no longer the old files
local h = io.open(DIR .. "/pfquest/pfquest.xml", "rb")
local xml = h and h:read("*a") or ""
if h then h:close() end
local a, b = string.find(xml, "db\\init.lua", 1, true), string.find(xml, "db\\lazy.lua", 1, true)
ok(a and b and a < b and string.find(xml, "db\\lazy-refloot.lua", 1, true), "pfquest.xml loads lazy.lua after init.lua, then the four lazy files")
local old = false
for _, k in ipairs({ "items", "units", "objects", "refloot" }) do
  if string.find(xml, '"db\\' .. k .. '.lua"', 1, true) or string.find(xml, '"db\\' .. k .. '-turtle.lua"', 1, true) then old = true end
end
ok(not old, "the old data files are no longer loaded")

local raw = rawget(_G, "pfQuestOctoRaw") or {}
local counts = {}
for _, kind in ipairs({ "items", "units", "objects", "refloot" }) do
  local n = 0
  for _ in pairs(raw[kind] or {}) do n = n + 1 end
  counts[kind] = n
  ok(n > 500, kind .. ": records stored as text (" .. n .. ")")
  ok(db[kind]["data-turtle"] == nil, kind .. ": no separate Turtle copy (merged at build time)")
end

local units, items, objects = db.units.data, db.items.data, db.objects.data
-- a record is made on first read and is the same table while something holds it
local u = units[3]
ok(type(u) == "table" and type(u.coords) == "table" and table.getn(u.coords) == 9, "units[3]: its Turtle record, 9 spots")
ok(units[3] == u, "the same record table while it is held")
ok(units[999999999] == nil and items[-5] == nil, "an unknown id is nil, as before")
-- turtle-overwrites.lua's fix-ups, applied at build time
ok(units[4880] == nil and units[60443] == nil, "units removed by the Turtle fix-ups stay removed")
ok(items[41695] and items[41695].U and items[41695].U[62490] == 100, "item 41695 drops from unit 62490 (overwrites.lua)")
local spear = units[62194]
ok(spear and table.getn(spear.coords) == 14 and spear.coords[1][3] == 406, "unit 62194: its 14 hand-placed spots")
-- the reference-token mark (turtle-patchtable.lua)
local marked = 0
for id in pairs(raw.items) do
  local it = items[id]
  if it and it["reference-token"] then marked = marked + 1 end
end
ok(marked > 0, "reference-token items are marked (" .. marked .. ")")
-- pairs over the stand-in finds nothing (nothing in pfQuest walks these), reading by id works
ok(next(units) == nil, "the stand-in itself holds nothing")
-- every stored text reads back as a table
local bad = 0
for _, kind in ipairs({ "items", "units", "objects", "refloot" }) do
  for id, text in pairs(raw[kind]) do
    local fn = loadstring("return " .. text)
    if not (fn and type(fn()) == "table") then bad = bad + 1 end
  end
end
ok(bad == 0, "every stored record reads back (" .. bad .. " bad)")
ok(objects[next(raw.objects)] ~= nil, "objects read by id")
Restore()
