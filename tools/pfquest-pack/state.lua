-- UpsiUI (24 Dec 2026): the quest database as pfQuest + pfQuest-turtle have it in memory once every file has run: the
-- data, the Turtle data over it, and all fix-ups (feature-compat.lua, overwrites.lua, turtle-overwrites.lua). Used by
-- build.lua (writes the packed files) and by tests\pfquest-pack.lua (compares the packed files with this).
--
-- Until now the fix-ups ran in the game. Since 29 Nov 2026 (one text per record) the ones for items, NPCs and objects
-- further down in turtle-overwrites.lua found no "data-turtle" table there and did nothing, or edited a record that was
-- made again a moment later. Here they run on real tables, in pfQuest's own order, so every one of them counts.
--
-- State(dir) -> pfDB. dir = the pfUI folder.
local M = {}

local function Read(path)
  local f = assert(io.open(path, "rb"))
  local s = f:read("*a")
  f:close()
  return s
end

function M.State(dir)
  local S = dofile(dir .. "/tools/pfquest-pack/split.lua")
  local D = dir .. "/tools/pfquest-src/"
  local keep, keepSkip = rawget(_G, "pfDB"), rawget(_G, "pfQuestOctoSkip")
  _G.pfQuestOctoSkip = nil
  local function Run(path) assert(loadstring(Read(path), "@" .. path))() end
  Run(dir .. "/pfquest/db/init.lua")
  local db = pfDB
  local function Load(file)
    for _, e in ipairs(S.ReadFile(file)) do
      db[e.kind] = db[e.kind] or {}
      db[e.kind][e.key] = e.data
    end
  end
  -- pfQuest's own data
  for _, k in ipairs({ "items", "units", "objects", "refloot", "quests", "quests-itemreq", "zones", "areatrigger" }) do Load(D .. k .. ".lua") end
  for _, k in ipairs({ "items", "units", "objects", "quests", "zones", "professions" }) do Load(D .. "enUS/" .. k .. ".lua") end
  Run(D .. "minimap.lua")
  Run(D .. "meta.lua")
  -- the Turtle quests go over pfQuest's before overwrites.lua (as in the built-in copy since 5 Dec 2026: its three
  -- quest fix-ups count for the Turtle records too)
  Load(D .. "quests-turtle.lua")
  local q = db.quests
  for id, v in pairs(q["data-turtle"]) do
    if v == "_" then q.data[id] = nil else q.data[id] = v end
  end
  for id, v in pairs(q["data-turtle"]) do if v == "_" then q["data-turtle"][id] = nil end end
  Run(D .. "overwrites.lua")
  -- the Turtle data
  for _, k in ipairs({ "items", "units", "objects", "refloot", "quests-itemreq", "zones", "areatrigger" }) do Load(D .. k .. "-turtle.lua") end
  for _, k in ipairs({ "items", "units", "objects", "quests", "zones", "professions" }) do Load(D .. "enUS/" .. k .. "-turtle.lua") end
  Run(D .. "patches-turtle.lua")
  Run(D .. "feature-compat.lua")
  Run(D .. "minimap-turtle.lua")
  Run(D .. "meta-turtle.lua")
  Run(D .. "turtle-overwrites.lua")

  -- turtle-patchtable.lua: the Turtle data over pfQuest's, "_" removes a record
  local function Patch(base, diff)
    for k, v in pairs(diff) do
      if type(v) == "string" and v == "_" then base[k] = nil else base[k] = v end
    end
  end
  for _, kind in ipairs({ "items", "quests", "quests-itemreq", "objects", "units", "zones", "professions", "areatrigger", "refloot" }) do
    local t = db[kind]
    if t["data-turtle"] then Patch(t.data, t["data-turtle"]) t["data-turtle"] = nil end
    if t.enUS and t["enUS-turtle"] then Patch(t.enUS, t["enUS-turtle"]) t["enUS-turtle"] = nil end
  end
  Patch(db.minimap, db["minimap-turtle"]) db["minimap-turtle"] = nil
  Patch(db.meta, db["meta-turtle"]) db["meta-turtle"] = nil
  dofile(dir .. "/tools/pfquest-pack/octo.lua")(db)

  -- pfQuest-turtle: its importer took some reference-loot pools for items (their ids overlap real items), so an item can
  -- have an exact copy of its pool's sources, which makes impossible drops (Lost Soul from Onyxian Drake). Those are
  -- marked, and the readers leave them out.
  local function SameSources(first, second)
    if not first or not second or not next(first) then return false end
    for id in pairs(first) do if not second[id] then return false end end
    for id in pairs(second) do if not first[id] then return false end end
    return true
  end
  local function IsToken(item, reference)
    local any = false
    for _, kind in ipairs({ "U", "O" }) do
      if item[kind] or reference[kind] then
        if not SameSources(item[kind], reference[kind]) then return false end
        any = true
      end
    end
    return any
  end
  local marked = 0
  for id, reference in pairs(db.refloot.data) do
    local item = db.items.data[id]
    if item and IsToken(item, reference) then item["reference-token"] = true marked = marked + 1 end
  end
  _G.pfDB, _G.pfQuestOctoSkip = keep, keepSkip
  return db, marked
end

return M
