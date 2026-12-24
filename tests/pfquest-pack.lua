-- UpsiUI (24 Dec 2026): the packed quest database (pfquest\db\pack.lua + pack-*.lua, made by tools\pfquest-pack), run by
-- tests\run.lua. build.lua compares all 456,858 records with pfQuest's own when it packs them; here: the files are
-- there and fit together, and what the add-on asks of them comes back right.
local ok, DIR = octo_ok, octo_dir
local keep = { rawget(_G, "pfDB"), rawget(_G, "pfQuestPack"), rawget(_G, "pfQuestOctoSkip"), rawget(_G, "pfQuestOctoNoData") }
_G.pfDB, _G.pfQuestPack, _G.pfQuestOctoSkip = nil, nil, nil
local function Restore() _G.pfDB, _G.pfQuestPack, _G.pfQuestOctoSkip, _G.pfQuestOctoNoData = keep[1], keep[2], keep[3], keep[4] end
local parts = { "init", "pack", "pack-names", "pack-items", "pack-places", "pack-quests", "pack-texts" }
local size = 0
local fine, err = pcall(function()
  for _, f in ipairs(parts) do
    local h = assert(io.open(DIR .. "/pfquest/db/" .. f .. ".lua", "rb"))
    local s = h:read("*a")
    h:close()
    size = size + string.len(s)
    if f ~= "init" and f ~= "pack" then ok(not string.find(s, "\r", 1, true), f .. ".lua: no carriage returns in it (git -text)") end
    dofile(DIR .. "/pfquest/db/" .. f .. ".lua")
  end
end)
local db, P = rawget(_G, "pfDB"), rawget(_G, "pfQuestPack")
ok(fine and type(db) == "table" and type(P) == "table" and P.db == db, "the packed quest database loads " .. tostring(err or ""))
if not (fine and P) then Restore() return end
ok(size < 4400000, "the database is small on disk (" .. math.floor(size / 1024) .. " KB)")

-- the load list: every packed file once, in order, right after init.lua, and nothing else of db
local h = io.open(DIR .. "/pfquest/pfquest.xml", "rb")
local xml = h:read("*a")
h:close()
local list = {}
for f in string.gfind(xml, 'file="db\\([^"]+)%.lua"') do table.insert(list, f) end
ok(table.concat(list, " ") == table.concat(parts, " "), "pfquest.xml loads the packed files and no other data (" .. table.concat(list, " ") .. ")")

-- records by id
local units, items, objects, quests = db.units.data, db.items.data, db.objects.data, db.quests.data
ok(next(units) == nil and next(quests) == nil, "nobody can walk the whole database by accident")
local u = units[3]
ok(u and u.coords and table.getn(u.coords) == 9, "units[3]: its Turtle record, 9 spots")
ok(units[999999999] == nil and items[-5] == nil and quests[0] == nil, "an unknown id is nil")
ok(units[4880] == nil and units[60443] == nil, "units taken out by the Turtle fix-ups stay out")
ok(items[41695] and items[41695].U and items[41695].U[62490] == 100, "item 41695 drops from unit 62490 (a fix-up)")
local spear = units[62194]
ok(spear and table.getn(spear.coords) == 14 and spear.coords[1][3] == 406, "unit 62194: its 14 hand-placed spots")
-- (corrections the game did not see from 29 Nov to 24 Dec 2026)
ok(items[10691] and items[10691].O and units[62850] and units[62850].coords, "the tide pool vials and Turtle's late corrections are in")

-- quests
ok(P.QuestCount() == 6694, "every quest is there (" .. tostring(P.QuestCount()) .. ")")
local starts, seen = 0, 0
P.EachItemStart(function() starts = starts + 1 end)
ok(starts == 264, "264 quests start with an item (" .. starts .. ")")
local q = quests[176]
local text = db.quests.loc[176]
ok(q and text and text.T and text.O and text.D, "a quest has its record and its texts")

-- names
local id = P.Ids("quests", text.T)
local found
for _, v in ipairs(id or {}) do if v == 176 then found = true end end
ok(found, "a quest is found by its name")
ok(P.Ids("units", "Nobody Of This Name") == nil, "a name nobody has finds nothing")
local hits = P.Search("items", "linen cloth")
local linen
for i, name in pairs(hits) do
  seen = seen + 1
  if i == 2589 then linen = name end
  if not string.find(string.lower(name), "linen cloth", 1, true) then linen = false end
end
ok(linen == "Linen Cloth" and seen > 1, "a part of a name finds everything with it (" .. seen .. ")")
ok(db.items.loc[2589] == "Linen Cloth" and P.Name("items", 2589) == "Linen Cloth", "a name by its id")

-- what a creature drops, in small steps (the loot panel)
ok(P.HasDrops(3) and not P.HasDrops(999999999), "who drops anything is known at once")
local step, drops, n = P.Drops(3), nil, 0
while not drops and n < 1000 do drops, n = step(30), n + 1 end
ok(drops and drops[1] and drops[1].item and n > 1, "a creature's drops come in steps (" .. n .. ")")

-- a raid: half of it can go, the names other parts use stay
P.Free("units") P.Free("quests")
for _, t in ipairs({ units, quests }) do for k in pairs(t) do t[k] = nil end end
ok(units[3] == nil and quests[176] == nil and P.Name("items", 2589) == "Linen Cloth", "units and quests let go, items stay")

-- new files after only a /reload: the client still misses them, the quest part stands aside
_G.pfDB, _G.pfQuestPack, _G.pfQuestOctoSkip, _G.pfQuestOctoNoData = nil, nil, nil, nil
dofile(DIR .. "/pfquest/db/init.lua")
dofile(DIR .. "/pfquest/gcmid.lua")
ok(_G.pfQuestOctoSkip == true and _G.pfQuestOctoNoData == true and _G.pfDB == nil, "packed files missing: the quest part stands aside")
Restore()
