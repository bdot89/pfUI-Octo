-- pfUI Octo (29 Nov 2026, user: pfQuest's database kept the game near the 1.12 client's Lua memory limit - 204 MB in
-- use, "not enough memory" crashes): pfQuest's four big lookup tables - items, units, objects, refloot - are turned
-- into compact text, one string per record, that pfquest\db\lazy.lua makes into a table only when pfQuest asks for
-- that record. They are only ever read by id (never walked through), so nothing in pfQuest changes.
--
-- What the game did at load is done here instead, once:
--   * the base data + the "-turtle" data merged (turtle-patchtable.lua's patchtable; "_" removes a record)
--   * turtle-overwrites.lua's "items" and "units/npcs" fix-ups (they edit the -turtle data before the merge)
--   * turtle-patchtable.lua's "reference-token" mark on items that copy a reference-loot pool
--
-- Run from the pfUI folder: ..\DmorphOcto\tools\LuaHost\bin\LuaHost.exe tools\pfquest-lazy\build.lua
-- (tools\pfquest-lazy\Build.ps1 does that). Writes pfquest\db\lazy-items.lua, lazy-units.lua, lazy-objects.lua,
-- lazy-refloot.lua. The source files (items.lua, items-turtle.lua...) stay in pfquest\db but are no longer loaded.
local S = dofile("tools/pfquest-lazy/split.lua")
local D = "pfquest/db/"
local KINDS = { "items", "units", "objects", "refloot" }

-- ------------------------------------------------------------------ read
pfDB = {}
for _, kind in ipairs(KINDS) do
  pfDB[kind] = {}
  for _, f in ipairs({ D .. kind .. ".lua", D .. kind .. "-turtle.lua" }) do
    for _, e in ipairs(S.ReadFile(f)) do
      pfDB[e.kind] = pfDB[e.kind] or {}
      pfDB[e.kind][e.key] = e.data
    end
  end
  assert(pfDB[kind]["data"] and pfDB[kind]["data-turtle"], kind .. ": data or data-turtle missing")
end

-- ------------------------------------------------------------------ turtle-overwrites.lua: its items + units blocks
local function ReadAll(path)
  local f = assert(io.open(path, "rb"))
  local s = f:read("*a")
  f:close()
  return s
end
local ow = ReadAll("pfquest/turtle-overwrites.lua")
local function Block(from, to)
  local a = assert(string.find(ow, from, 1, true), "turtle-overwrites.lua: no '" .. from .. "'")
  local b = assert(string.find(ow, to, a, true), "turtle-overwrites.lua: no '" .. to .. "'")
  return string.sub(ow, a, b - 1)
end
-- the runtime guard (pfquest\turtle-overwrites.lua skips these blocks when the lazy data is loaded) is stripped here
local function Run(code, name)
  code = string.gsub(code, "if not pfDB%.octoLazy then", "do")
  assert(loadstring(code, name))()
end
Run(Block("if not pfDB.octoLazy then -- items", "do -- item use requirements"), "overwrites items")
Run(Block("if not pfDB.octoLazy then -- units/npcs", "do -- quests"), "overwrites units")

-- ------------------------------------------------------------------ the merge (turtle-patchtable.lua's patchtable)
for _, kind in ipairs(KINDS) do
  local base = pfDB[kind]["data"]
  for k, v in pairs(pfDB[kind]["data-turtle"]) do
    if type(v) == "string" and v == "_" then base[k] = nil else base[k] = v end
  end
end

-- ------------------------------------------------------------------ the reference-token mark (turtle-patchtable.lua)
local pt = ReadAll("pfquest/turtle-patchtable.lua")
local a = assert(string.find(pt, "local function SameSourceSet", 1, true))
local b = assert(string.find(pt, "for id, reference in pairs(pfDB[\"refloot\"][\"data\"]) do", a, true))
local helpers = string.sub(pt, a, b - 1) .. "\nreturn IsReferenceToken"
local IsReferenceToken = assert(loadstring(helpers, "patchtable helpers"))()
local marked = 0
for id, reference in pairs(pfDB["refloot"]["data"]) do
  local item = pfDB["items"]["data"][id]
  if item and IsReferenceToken(item, reference) then item["reference-token"] = true marked = marked + 1 end
end

-- ------------------------------------------------------------------ write
local RESERVED = {}
for w in string.gfind("and break do else elseif end false for function if in local nil not or repeat return then true until while", "%a+") do RESERVED[w] = true end

local function Num(n)
  if n == math.floor(n) and math.abs(n) < 2^53 then return string.format("%d", n) end
  return string.format("%.14g", n)
end
local Ser
local function Key(k)
  if type(k) == "number" then return "[" .. Num(k) .. "]=" end
  if string.find(k, "^[%a_][%w_]*$") and not RESERVED[k] then return k .. "=" end
  return "[" .. string.format("%q", k) .. "]="
end
function Ser(v)
  local t = type(v)
  if t == "number" then return Num(v) end
  if t == "string" then return string.format("%q", v) end
  if t == "boolean" then return v and "true" or "false" end
  assert(t == "table", "cannot write a " .. t)
  -- the array part 1..n first, then the other keys in a fixed order
  local parts, n = {}, 0
  while v[n + 1] ~= nil do n = n + 1 table.insert(parts, Ser(v[n])) end
  local keys = {}
  for k in pairs(v) do
    if not (type(k) == "number" and k >= 1 and k <= n and k == math.floor(k)) then table.insert(keys, k) end
  end
  table.sort(keys, function(x, y)
    if type(x) == type(y) then return x < y end
    return type(x) == "number"
  end)
  for _, k in ipairs(keys) do table.insert(parts, Key(k) .. Ser(v[k])) end
  return "{" .. table.concat(parts, ",") .. "}"
end
-- a record as a long string [[...]]. The game's Lua 5.0 has no [=[ ]=] levels and NESTS [[ inside [[...]], so a text
-- holding [[ or ]] (or ending in ]) is written as a quoted string instead.
local function Long(s)
  if string.find(s, "[[", 1, true) or string.find(s, "]]", 1, true) or string.sub(s, -1) == "]" then
    return string.format("%q", s)
  end
  return "[[" .. s .. "]]"
end

local PER = 4000   -- records per function: the 5.0 limit is 262143 constants a function, 2 per record here
for _, kind in ipairs(KINDS) do
  local ids = {}
  for id in pairs(pfDB[kind]["data"]) do table.insert(ids, id) end
  table.sort(ids)
  local out = {}
  table.insert(out, "if pfQuestOctoSkip then return end -- pfUI Octo: the standalone pfQuest is loaded\n")
  table.insert(out, "-- GENERATED by tools\\pfquest-lazy\\build.lua from " .. kind .. ".lua + " .. kind .. "-turtle.lua"
    .. " (merged, Turtle fix-ups applied). Do not edit: edit the sources and run the build.\n")
  table.insert(out, "-- One text per record, made into a table only when pfQuest asks for it (pfquest\\db\\lazy.lua).\n")
  table.insert(out, "local R = pfQuestOctoRaw[\"" .. kind .. "\"]\n")
  local bytes = 0
  for i = 1, table.getn(ids), PER do
    table.insert(out, "do local function f(R)\n")
    for j = i, math.min(i + PER - 1, table.getn(ids)) do
      local id = ids[j]
      local text = Ser(pfDB[kind]["data"][id])
      -- check it reads back the same
      local back = assert(loadstring("return " .. text))()
      assert(Ser(back) == text, kind .. " " .. id .. ": does not read back")
      bytes = bytes + string.len(text)
      table.insert(out, "R[" .. Num(id) .. "]=" .. Long(text) .. "\n")
    end
    table.insert(out, "end f(R) end\n")
  end
  local f = assert(io.open(D .. "lazy-" .. kind .. ".lua", "wb"))
  f:write(table.concat(out))
  f:close()
  print(string.format("%-8s %6d records, %5.1f MB of text", kind, table.getn(ids), bytes / 1048576))
end
print("reference-token items: " .. marked)
