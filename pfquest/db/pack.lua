if pfQuestOctoSkip then return end -- pfUI Octo: the standalone pfQuest is loaded
-- UpsiUI (24 Dec 2026, user: "make sure its as fast as it can be ... make sure everything is coded as small as it can
-- get"): the quest database, packed. As tables and single texts it was 35 MB of the client's ~256 MB of Lua memory, in
-- 115,000 tables and 99,000 texts that every clean-up of the game's Lua walks over. Now it is a few thousand texts,
-- about 4 MB, and one record becomes a table only while somebody uses it.
--
-- Written by tools\pfquest-pack\build.lua (pack-names.lua ... pack-texts.lua), which also applies everything pfQuest's
-- files did to the data at every login (the Turtle data, all fix-ups) and compares every single record with the
-- original. This file reads it:
--   * pfDB[kind].data[id], pfDB[kind].enUS[id]... work as before. Reading makes the record; it is held weakly: reused
--     while something holds it, gone with the next clean-up otherwise. A record somebody writes stays.
--   * walking them with pairs() finds nothing (or only what was just read): use pfQuestPack.Each / Ids / Search /
--     EachQuest / EachItemStart instead
--
-- A block is one text for 64 ids (names: 128, quest texts: 16): for each of them a key character, then its record. Key
-- characters never occur inside a record, so finding one is a plain search. Records are written in 157 digits.
local strbyte, strsub, strfind, strlower, strlen, gsub, gfind = string.byte, string.sub, string.find, string.lower, string.len, string.gsub, string.gfind
local floor, tonumber, type, setmetatable, rawget, rawset, next, pairs, loadstring = math.floor, tonumber, type, setmetatable, rawget, rawset, next, pairs, loadstring

local P = { db = pfDB }
pfQuestPack = P

-- ---------------------------------------------------------------- the letters
-- the 157 digits and the 64 key characters of the data blocks; names have 128 keys of their own (they are plain text)
local V, D, KEY, NKEY, NIDX, KIDX = {}, {}, {}, {}, {}, {}
do
  local n, k = 0, 0
  for b = 32, 255 do
    if (b >= 170 and b <= 193) or (b >= 196 and b <= 225) or (b >= 227 and b <= 236) then
      KEY[k] = string.char(b)
      KIDX[b] = k
      k = k + 1
    elseif b ~= 34 and b ~= 92 and b ~= 127 then
      D[n] = string.char(b)
      V[b] = n
      n = n + 1
    end
  end
  k = 0
  for b = 1, 255 do
    if b < 5 or (b > 128 and b ~= 147 and b ~= 153 and b ~= 226) then
      NKEY[k] = string.char(b)
      NIDX[b] = k
      k = k + 1
    end
  end
end
local ISKEY, NOKEY = "[\170-\193\196-\225\227-\236]", "[^\170-\193\196-\225\227-\236]"
local ISNAME, NONAME = "[\001-\004\129-\146\148-\152\154-\225\227-\255]", "[^\001-\004\129-\146\148-\152\154-\225\227-\255]"
P.V, P.D, P.KEY, P.NKEY, P.NIDX = V, D, KEY, NKEY, NIDX

-- what the pack-*.lua files fill in: P.names.items[block] = "..." and so on
P.names = { items = {}, units = {}, objects = {}, quests = {}, zones = {} }
P.data = { items = {}, units = {}, objects = {}, refloot = {}, quests = {}, areatrigger = {}, zones = {}, ["quests-itemreq"] = {} }
P.art = {}       -- names of decorations (objects from 2,000,281): each says how much of the one before it shares
P.texts = {}     -- what to do and the story of every quest
P.meta = {}      -- the lists: herbs, mines, vendors ...
P.added = {}     -- names somebody wrote into pfDB (pfQuest's own list of server items)

-- where id's record starts in its block
local function Find(store, id)
  if type(id) ~= "number" then return end
  local b = floor(id / 64)
  local s = store[b]
  if not s then return end
  local k = KEY[id - b * 64]
  if not k then return end
  local _, p = strfind(s, k, 1, true)
  if p then return s, p + 1 end
end
P.Find = Find

-- numbers with a dot are made from text: the game counts with 24 bits only (123 / 10 is 12.3000001907), text is exact
local function Dec(n, places)
  local sign = ""
  if n < 0 then sign, n = "-", -n end
  if places == 1 then
    local w = floor(n / 10)
    return tonumber(sign .. w .. "." .. (n - w * 10))
  elseif places == 2 then
    local w = floor(n / 100)
    local r = n - w * 100
    return tonumber(sign .. w .. (r < 10 and ".0" or ".") .. r)
  end
  local w = floor(n / 1000)
  local r = n - w * 1000
  return tonumber(sign .. w .. (r < 10 and ".00" or r < 100 and ".0" or ".") .. r)
end
local TENTH = setmetatable({}, { __index = function(t, n) local v = Dec(n, 1) rawset(t, n, v) return v end })

-- an entry of a list ordered by use: the first 120 take one digit, the others two
local function Small(s, p)
  local a = V[strbyte(s, p)]
  if a < 120 then return a, p + 1 end
  return 120 + (a - 120) * 157 + V[strbyte(s, p + 1)], p + 2
end
-- an id: 2 to 4 digits
local function Id(s, p)
  local a = V[strbyte(s, p)]
  if a < 150 then return a * 157 + V[strbyte(s, p + 1)], p + 2 end
  local n = V[strbyte(s, p + 1)] * 157 + V[strbyte(s, p + 2)]
  if a < 155 then return 23550 + (a - 150) * 24649 + n, p + 3 end
  n = n * 157 + V[strbyte(s, p + 3)]
  if a == 156 then n = n + 3869893 end
  return n, p + 4
end

-- ---------------------------------------------------------------- a table that reads from the pack
-- (what somebody writes into it stays for good; what is only read may go again)
local function Reader(read)
  local own
  return setmetatable({}, {
    __mode = "v",
    __index = function(t, id)
      local v = own and own[id]
      if v == nil then
        v = read(id)
        if v == nil then return nil end
      end
      rawset(t, id, v)
      return v
    end,
    __newindex = function(t, id, v)
      own = own or {}
      own[id] = v
      rawset(t, id, v)
    end,
  })
end

-- ---------------------------------------------------------------- units, objects, area triggers: what and where
-- P.what = lvl, fac, rnk of every kind of unit, P.whatwidth letters each; P.spot = zone and respawn time; P.respawn =
-- the times as text, 9 letters each
local FAC = { "A", "H", "AH" }
local function What(i)
  local w = P.whatwidth
  local at = i * w
  local c = V[strbyte(P.what, at + 1)]
  local _, _, lvl = strfind(strsub(P.what, at + 2, at + w), "^(%S*)")
  local rnk = floor(c / 4)
  local fac = FAC[c - rnk * 4]
  if rnk == 0 then rnk = nil elseif rnk > 10 then rnk = rnk - 11 else rnk = (rnk - 1) .. "" end
  if lvl == "" then lvl = nil elseif strbyte(lvl) == 35 then lvl = tonumber(strsub(lvl, 2)) end
  return lvl, fac, rnk
end
-- a run of places with the same zone and respawn time: which (its number in P.spot), how many and how fine (1 = tenths,
-- 2 = hundredths, 3 = thousandths of a percent of the map); nil after the last
local function Run(s, p)
  local a = V[strbyte(s, p)]
  if not a then return end
  if a < 120 then p = p + 1 else a = 120 + (a - 120) * 157 + V[strbyte(s, p + 1)] p = p + 2 end
  local count = V[strbyte(s, p)]
  if count < 78 then return a, count + 1, 1, p + 1 end
  if count < 156 then return a, count - 77, 2, p + 1 end
  return a, V[strbyte(s, p + 2)] * 157 + V[strbyte(s, p + 3)], V[strbyte(s, p + 1)], p + 4
end
local function Places(s, p)
  local coords, n = {}, 0
  local spot = P.spot
  while true do
    local a, count, fine, q = Run(s, p)
    if not a then break end
    p = q
    a = a * 4
    local zone = V[strbyte(spot, a + 1)] * 157 + V[strbyte(spot, a + 2)]
    local respawn = V[strbyte(spot, a + 3)] * 157 + V[strbyte(spot, a + 4)]
    if respawn == 0 then respawn = nil else respawn = tonumber(strsub(P.respawn, respawn * 9 - 8, respawn * 9)) end
    if fine == 1 then
      for i = n + 1, n + count do
        local v = V[strbyte(s, p)] * 24649 + V[strbyte(s, p + 1)] * 157 + V[strbyte(s, p + 2)]
        local x = floor(v / 1001)
        coords[i] = { TENTH[x], TENTH[v - x * 1001], zone, respawn }
        p = p + 3
      end
    elseif fine == 2 then
      for i = n + 1, n + count do
        coords[i] = { Dec(V[strbyte(s, p)] * 157 + V[strbyte(s, p + 1)], 2), Dec(V[strbyte(s, p + 2)] * 157 + V[strbyte(s, p + 3)], 2), zone, respawn }
        p = p + 4
      end
    else
      for i = n + 1, n + count do
        coords[i] = { Dec(V[strbyte(s, p)] * 24649 + V[strbyte(s, p + 1)] * 157 + V[strbyte(s, p + 2)], 3),
          Dec(V[strbyte(s, p + 3)] * 24649 + V[strbyte(s, p + 4)] * 157 + V[strbyte(s, p + 5)], 3), zone, respawn }
        p = p + 6
      end
    end
    n = n + count
  end
  return coords
end
local function Spawned(kind)
  return function(id)
    local s, p = Find(P.data[kind], id)
    if not s then return end
    local w
    w, p = Small(s, p)
    if w == 0 then return { coords = Places(s, p) } end
    local lvl, fac, rnk = What(w)
    return { coords = Places(s, p), lvl = lvl, fac = fac, rnk = rnk }
  end
end
-- The same without making the places (a wolf can have hundreds): level, side and rank; false = there is no such one
function P.About(kind, id)
  local s, p = Find(P.data[kind], id)
  if not s then return false end
  local w = Small(s, p)
  if w > 0 then return What(w) end
end
-- in how many places it is
function P.Count(kind, id)
  local s, p = Find(P.data[kind], id)
  if not s then return 0 end
  local n, w, a, count, fine = 0
  w, p = Small(s, p)
  while true do
    a, count, fine, p = Run(s, p)
    if not a then return n end
    n = n + count
    p = p + count * (fine == 3 and 6 or fine + 2)
  end
end

-- ---------------------------------------------------------------- items: who drops, holds or sells them
-- P.chance = every drop chance as text, 7 letters each, the most used first
local CHANCE = {}
local function Chance(i)
  local v = CHANCE[i]
  if not v then
    v = tonumber(strsub(P.chance, i * 7 + 1, i * 7 + 7))
    if i < 120 then CHANCE[i] = v end
  end
  return v
end
-- the id after `last` in a list that only goes up
local function Step(s, p, last)
  local a = V[strbyte(s, p)]
  if a < 118 then return last + a + 1, p + 1 end
  if a < 150 then return last + 119 + (a - 118) * 157 + V[strbyte(s, p + 1)], p + 2 end
  local n = V[strbyte(s, p + 1)] * 157 + V[strbyte(s, p + 2)]
  if a < 156 then return last + 5143 + (a - 150) * 24649 + n, p + 3 end
  return last + 1 + n * 157 + V[strbyte(s, p + 3)], p + 4
end
local PART = { "U", "O", "R", "V" }
local function Drops(s, p, kind, part)
  local h, n, c, id = V[strbyte(s, p)]
  p = p + 1
  if h == 156 then
    -- the same list as another item's
    id, p = Id(s, p)
    return pfDB[kind]["data"][id][part], p
  end
  local map = {}
  if h < 70 or h == 110 then
    -- all with the same chance
    n = h + 1
    if h == 110 then n = V[strbyte(s, p)] * 157 + V[strbyte(s, p + 1)] p = p + 2 end
    c, p = Small(s, p)
    c = Chance(c)
    id, p = Id(s, p)
    map[id] = c
    for i = 2, n do
      id, p = Step(s, p, id)
      map[id] = c
    end
  elseif h < 112 then
    -- each its own chance
    n = h - 69
    if h == 111 then n = V[strbyte(s, p)] * 157 + V[strbyte(s, p + 1)] p = p + 2 end
    for i = 1, n do
      if i == 1 then id, p = Id(s, p) else id, p = Step(s, p, id) end
      c, p = Small(s, p)
      map[id] = Chance(c)
    end
  else
    -- one list for each chance
    local groups = h - 111
    if h == 155 then groups = V[strbyte(s, p)] * 157 + V[strbyte(s, p + 1)] p = p + 2 end
    for g = 1, groups do
      c, p = Small(s, p)
      n, p = Small(s, p)
      c = Chance(c)
      id, p = Id(s, p)
      map[id] = c
      for i = 1, n do
        local a = V[strbyte(s, p)]
        if a < 118 then id = id + a + 1 p = p + 1 else id, p = Step(s, p, id) end
        map[id] = c
      end
    end
  end
  return map, p
end
local function Dropped(kind)
  return function(id)
    local s, p = Find(P.data[kind], id)
    if not s then return end
    local f = V[strbyte(s, p)]
    p = p + 1
    if f == 0 then return {} end
    local r = {}
    if f >= 16 then f = f - 16 r["reference-token"] = true end
    for i = 1, 4 do
      local half = floor(f / 2)
      if f - half * 2 == 1 then r[PART[i]], p = Drops(s, p, kind, PART[i]) end
      f = half
    end
    return r
  end
end

-- What a unit drops: nobody wrote that down, so all items are looked through, some at a time. Returns step(blocks): nil =
-- go on, a list { { item, chance, isRef, sourceCount }, ... } = through, the best chance first.
function P.Drops(unit)
  local blocks, n, at, list = {}, 0, 0, {}
  for b in pairs(P.data.items) do n = n + 1 blocks[n] = b end
  -- the shared lists it is in, and how many others are
  local shared = {}
  local function Count(from) local c = 0 for _ in pairs(from) do c = c + 1 end return c end
  for b, s in pairs(P.data.refloot) do
    for k in gfind(s, ISKEY) do
      local id = b * 64 + KIDX[strbyte(k)]
      local from = pfDB["refloot"]["data"][id]["U"]
      if from and from[unit] then shared[id] = Count(from) end
    end
  end
  return function(count)
    for i = at + 1, math.min(at + count, n) do
      for k in gfind(P.data.items[blocks[i]] or "", ISKEY) do
        local id = blocks[i] * 64 + KIDX[strbyte(k)]
        local item = pfDB["items"]["data"][id]
        if not item["reference-token"] then
          local drop
          if item["U"] and item["U"][unit] then
            drop = { item = id, chance = item["U"][unit], isRef = false, sourceCount = Count(item["U"]) }
          else
            for ref, chance in pairs(item["R"] or {}) do
              if shared[ref] and not drop then drop = { item = id, chance = chance, isRef = true, sourceCount = shared[ref] } end
            end
          end
          if drop then table.insert(list, drop) end
        end
      end
    end
    at = at + count
    if at < n then return end
    table.sort(list, function(a, b) if a.chance ~= b.chance then return a.chance > b.chance end return a.item < b.item end)
    return list
  end
end
-- whether it drops anything at all (P.looted: one bit for each unit, seven in a letter)
function P.HasDrops(unit)
  local at = floor(unit / 7)
  local v = V[strbyte(P.looted, at + 1) or 32]
  for _ = 1, unit - at * 7 do v = floor(v / 2) end
  return v - floor(v / 2) * 2 == 1
end

-- ---------------------------------------------------------------- quests
-- P.kinds = 16 digits for every kind of quest: level, lowest level, races, classes, skill, event, repeatable (1 = in
-- pfQuest's list, 2 = its own record says so), profession need, how many quests anybody can have and how many ask for
-- other quests; P.kindids = their ids (3 digits each), one kind after the other; P.needs = skill and rank; P.shapes =
-- which lists a quest has and how long they are; P.itemstart = the quests that start with an item
local UNDER = { false, false, "U", "O", "I", "U", "O", "A", "U", "O", "I", "IR", "A" }
local function Digits(s, at) return V[strbyte(s, at)] * 157 + V[strbyte(s, at + 1)] end
local function Kind(k, i)
  local a = i * 16
  local lvl, min, race, class = V[strbyte(k, a + 1)], V[strbyte(k, a + 2)], Digits(k, a + 3), Digits(k, a + 5)
  local skill, event, again, need, rank = Digits(k, a + 7), Digits(k, a + 9), V[strbyte(k, a + 11)], V[strbyte(k, a + 12)]
  if need > 0 then need, rank = Digits(P.needs, need * 4 - 3), Digits(P.needs, need * 4 - 1) else need = nil end
  return lvl > 0 and lvl or nil, min > 0 and min or nil, race > 0 and race or nil, class > 0 and class or nil,
    skill > 0 and skill or nil, event > 0 and event or nil, (again == 1 or again == 3) and true or nil, need, rank, again > 1
end
local function Quest(id)
  local s, p = Find(P.data.quests, id)
  if not s then return end
  local kind, shape
  kind, p = Small(s, p)
  shape, p = Small(s, p)
  shape = P.shapes[shape + 1]
  local pre, preall, close, start, finish, obj, v
  for at = 1, strlen(shape), 2 do
    local f, n, list = V[strbyte(shape, at)], V[strbyte(shape, at + 1)], {}
    for i = 1, n do
      v, p = Id(s, p)
      list[i] = v
    end
    if f == 0 then pre = list elseif f == 1 then preall = list elseif f == 2 then close = list
    elseif f < 6 then start = start or {} start[UNDER[f]] = list
    elseif f < 9 then finish = finish or {} finish[UNDER[f]] = list
    else obj = obj or {} if UNDER[f] then obj[UNDER[f]] = list end end
  end
  local lvl, min, race, class, skill, event, _, _, _, own = Kind(P.kinds, kind)
  local q = { lvl = lvl, min = min, race = race, class = class, start = start, ["end"] = finish, obj = obj, pre = pre }
  if skill then q["skill"] = skill end
  if event then q["event"] = event end
  if preall then q["preall"] = preall end
  if close then q["close"] = close end
  if own then q["repeatable"] = true end
  return q
end
-- pfDB.quests.repeatable
local function Again(id)
  local s, p = Find(P.data.quests, id)
  if not s then return end
  local again = V[strbyte(P.kinds, Small(s, p) * 16 + 11)]
  if again == 1 or again == 3 then return true end
end
local function Three(s, at) return V[strbyte(s, at)] * 24649 + V[strbyte(s, at + 1)] * 157 + V[strbyte(s, at + 2)] end
-- Every quest without making its record. Quests of one kind share their level, races, classes and so on, so those are
-- looked at once: who(race, class) and pass(lvl, min, skill, event, again, need, rank) say whether a kind is wanted,
-- then fn(id, asks, lvl, min, event, again) for each of its quests. asks = other quests decide too (P.Open), again = it
-- can be done again, need + rank = the profession it asks for.
function P.EachQuest(who, pass, fn)
  local k, ids, at, mine = P.kinds, P.kindids, 1, {}
  for i = 0, strlen(k) / 16 - 1 do
    local free = Digits(k, i * 16 + 13)
    local all = free + Digits(k, i * 16 + 15)
    local whose = strsub(k, i * 16 + 3, i * 16 + 6)
    if mine[whose] == nil then
      local race, class = Digits(whose, 1), Digits(whose, 3)
      mine[whose] = who(race > 0 and race or nil, class > 0 and class or nil) and true or false
    end
    if mine[whose] then
      local lvl, min, _, _, skill, event, again, need, rank = Kind(k, i)
      if pass(lvl, min, skill, event, again, need, rank) then
        for n = 1, all do fn(Three(ids, at + n * 3 - 3), n > free, lvl, min, event, again) end
      end
    end
    at = at + all * 3
  end
end
function P.QuestCount() return strlen(P.kindids) / 3 end
-- the same for the quests that start with an item: fn(id, lvl, min, race, class, skill, event, again, need, rank)
function P.EachItemStart(fn)
  local ids = P.itemstart
  for at = 1, strlen(ids), 3 do
    local id = Three(ids, at)
    local s, p = Find(P.data.quests, id)
    fn(id, Kind(P.kinds, (Small(s, p))))
  end
end
-- May quest id be offered, as far as other quests go? done = the quests turned in, log = those in the quest log. One of
-- the earlier ones must be done (all of them where the record says so), and none of those that shut it out may be done
-- or in the log. Without a log only "one of the earlier ones" counts.
function P.Open(id, done, log)
  local s, p = Find(P.data.quests, id)
  if not s then return true end
  local shape, other
  shape, p = Small(s, p) -- (its kind)
  shape, p = Small(s, p)
  shape = P.shapes[shape + 1]
  local open = true
  for at = 1, strlen(shape), 2 do
    local f, one, all = V[strbyte(shape, at)], false, true
    if f > 2 then break end
    for i = 1, V[strbyte(shape, at + 1)] do
      other, p = Id(s, p)
      if done[other] then one = true else all = false end
      if f == 2 and log and other ~= id and (done[other] or log[other]) then return false end
    end
    if f == 0 then open = one elseif f == 1 and log then open = all end
  end
  return open
end

-- ---------------------------------------------------------------- names
local function Name(kind, id)
  if type(id) ~= "number" then return end
  local own = P.added[kind]
  if own and own[id] then return own[id] end
  local b = floor(id / 128)
  local s = P.names[kind][b]
  if s then
    local k = NKEY[id - b * 128]
    if not k then return end
    local _, p = strfind(s, k, 1, true)
    if p then
      local e = strfind(s, ISNAME, p + 1)
      return strsub(s, p + 1, e and e - 1 or -1)
    end
  end
  if kind == "objects" then
    b = floor(id / 64)
    s = P.art[b]
    if not s then return end
    local want, name = KEY[id - b * 64], ""
    for k, shared, rest in gfind(s, "(" .. ISKEY .. ")(" .. NOKEY .. ")(" .. NOKEY .. "*)") do
      name = strsub(name, 1, V[strbyte(shared)]) .. rest
      if k == want then return name end
    end
  end
end
P.Name = Name
local function Names(kind)
  return setmetatable({}, {
    __index = function(_, id) return Name(kind, id) end,
    __newindex = function(_, id, name) P.added[kind] = P.added[kind] or {} P.added[kind][id] = name P.Forget() end,
  })
end

local function Blocks(store)
  local list, n = {}, 0
  for b in pairs(store) do n = n + 1 list[n] = b end
  table.sort(list)
  return list, n
end
local function EachArt(fn)
  local list, n = Blocks(P.art)
  for i = 1, n do
    local name = ""
    for k, shared, rest in gfind(P.art[list[i]], "(" .. ISKEY .. ")(" .. NOKEY .. ")(" .. NOKEY .. "*)") do
      name = strsub(name, 1, V[strbyte(shared)]) .. rest
      fn(list[i] * 64 + KIDX[strbyte(k)], name)
    end
  end
end
-- fn(id, name) for every name of a kind (quests: their titles), lowest id first
function P.Each(kind, fn)
  local store, own = P.names[kind], P.added[kind]
  local list, n = Blocks(store)
  for i = 1, n do
    for k, name in gfind(store[list[i]], "(" .. ISNAME .. ")(" .. NONAME .. "*)") do
      local id = list[i] * 128 + NIDX[strbyte(k)]
      if not (own and own[id]) then fn(id, name) end
    end
  end
  if kind == "objects" then EachArt(fn) end
  if own then for id, name in pairs(own) do fn(id, name) end end
end
-- every id with exactly this name, lowest first; nil = none. The last few hundred asked are remembered.
local asked, askedcount = {}, 0
function P.Forget() if askedcount > 0 then asked, askedcount = {}, 0 end end
function P.Ids(kind, name)
  if type(name) ~= "string" or name == "" then return end
  local memo = asked[kind]
  local list = memo and memo[name]
  if list ~= nil then return list or nil end
  if askedcount > 400 then P.Forget() end
  local n, own = 0, P.added[kind]
  list = {}
  for b, s in pairs(P.names[kind]) do
    local p, e = strfind(s, name, 1, true)
    while p do
      -- the whole name: a key before it, the next one or nothing after it
      local k, z = p > 1 and NIDX[strbyte(s, p - 1)], strbyte(s, e + 1)
      if k and (not z or NIDX[z]) then
        local id = b * 128 + k
        -- (a quest that is only a name has been taken out of the game)
        if not (own and own[id]) and (kind ~= "quests" or Find(P.data.quests, id)) then
          n = n + 1
          list[n] = id
        end
      end
      p, e = strfind(s, name, e + 1, true)
    end
  end
  if kind == "objects" and strfind(name, "%.%a%a%a$") then
    EachArt(function(id, art) if art == name then n = n + 1 list[n] = id end end)
  end
  if own then for id, v in pairs(own) do if v == name then n = n + 1 list[n] = id end end end
  if n > 1 then table.sort(list) end
  asked[kind] = asked[kind] or {}
  asked[kind][name] = n > 0 and list or false
  askedcount = askedcount + 1
  return n > 0 and list or nil
end
-- every name with these letters in it: { [id] = name }. low = in small letters
function P.Search(kind, low)
  local out, own = {}, P.added[kind]
  local function Look(id, name) if strfind(strlower(name), low, 1, true) then out[id] = name end end
  for b, s in pairs(P.names[kind]) do
    if strfind(strlower(s), low, 1, true) then
      for k, name in gfind(s, "(" .. ISNAME .. ")(" .. NONAME .. "*)") do
        local id = b * 128 + NIDX[strbyte(k)]
        if not (own and own[id]) then Look(id, name) end
      end
    end
  end
  if kind == "objects" then EachArt(Look) end
  if own then for id, name in pairs(own) do Look(id, name) end end
  return out
end

-- ---------------------------------------------------------------- quest texts
-- Bits of text that come up often have a number: one byte stands for one of P.one, two bytes for one of P.two (the
-- first of the two is one of the last P.leads bytes). Both lists are one text, the shortest bits first; P.oneof and
-- P.twoof say how many there are of each length. A few signs are kept as letters no quest uses (P.odd).
local tkeys, words = "\001\002\003\004\005\006\007\008\014\015\016\017\018\019\020\021"
local ISTEXT = "[\001-\008\014-\021]"
P.tkeys, P.odd = tkeys, { ["&"] = "\226\128\147", ["+"] = "\226\128\148", ["="] = "\226\128\152", ["@"] = "\226\128\156",
  ["["] = "\226\128\157", ["]"] = "\226\128\166", ["^"] = "\194\167", ["`"] = "\195\169" }
-- the bytes of the first kind: { } ~ and 128 up to the leads
local function Words()
  if words then return words end
  local first = 256 - P.leads
  local w = { one = {}, two = {}, leads = "([" .. string.char(first) .. "-\255])(.)", ones = "[{}~\128-" .. string.char(first - 1) .. "]" }
  local function Lengths(of)
    local from, at, n, pos = {}, {}, 0, 0
    for l = 1, table.getn(of) do
      from[l], at[l] = n, pos
      n, pos = n + of[l], pos + of[l] * l
    end
    from[table.getn(of) + 1] = n
    return from, at
  end
  w.from1, w.at1 = Lengths(P.oneof)
  w.from2, w.at2 = Lengths(P.twoof)
  -- a byte's number: as first or only one, and as second one
  w.index, w.second = { [123] = 0, [125] = 1, [126] = 2 }, {}
  for b = 128, first - 1 do w.index[b] = b - 125 end
  for b = first, 255 do w.index[b] = b - first end
  local n = 0
  for b = 32, 255 do if b ~= 34 and b ~= 92 and b ~= 127 then w.second[b] = n n = n + 1 end end
  w.One = function(x)
    local i, l, from = w.index[strbyte(x)], 1, w.from1
    while i >= from[l + 1] do l = l + 1 end
    local at = w.at1[l] + (i - from[l]) * l
    return strsub(P.one, at + 1, at + l)
  end
  w.Two = function(x, y)
    local i, l, from = w.index[strbyte(x)] * 221 + w.second[strbyte(y)], 1, w.from2
    while i >= from[l + 1] do l = l + 1 end
    local at = w.at2[l] + (i - from[l]) * l
    return strsub(P.two, at + 1, at + l)
  end
  w.Odd = function(x) return P.odd[x] end
  words = w
  return w
end
-- what a quest asks for, and its story
function P.Text(id)
  if type(id) ~= "number" then return end
  local b = floor(id / 16)
  local s = P.texts[b]
  if not s then return end
  local k = strsub(tkeys, id - b * 16 + 1, id - b * 16 + 1)
  if k == "" then return end
  local _, p = strfind(s, k, 1, true)
  if not p then return end
  local e, w = strfind(s, ISTEXT, p + 1), Words()
  s = strsub(s, p + 1, e and e - 1 or -1)
  s = gsub(s, w.leads, w.Two)
  s = gsub(s, w.ones, w.One)
  s = gsub(s, "[&+=@%[%]%^`]", w.Odd)
  p = strfind(s, "|", 1, true)
  if p then return strsub(s, 1, p - 1), strsub(s, p + 1) end
  return s
end
-- pfDB.quests.loc[id]: the title at once (most only want that), O and D when somebody asks
local texted = {
  __index = function(t, k)
    if k ~= "O" and k ~= "D" then return nil end
    local o, d = P.Text(rawget(t, "id"))
    if o then rawset(t, "O", o) end
    if d then rawset(t, "D", d) end
    if k == "O" then return o end
    return d
  end,
}
local function Titled(id)
  local title = Name("quests", id)
  if title then return setmetatable({ T = title, id = id }, texted) end
end

-- ---------------------------------------------------------------- the small ones
-- a zone's place on the map it belongs to: { map, width, height, x, y }
local function Zone(id)
  local s, p = Find(P.data.zones, id)
  if not s then return end
  local r = { V[strbyte(s, p)] * 157 + V[strbyte(s, p + 1)] }
  for i = 2, 5 do
    p = p + 2
    r[i] = Dec(V[strbyte(s, p)] * 157 + V[strbyte(s, p + 1)] - 5000, 2)
  end
  return r
end
-- which item is used on what for a quest: written as Lua
local function Written(kind)
  return function(id)
    local s, p = Find(P.data[kind], id)
    if not s then return end
    local e = strfind(s, ISKEY, p)
    return loadstring("return {" .. strsub(s, p, e and e - 1 or -1) .. "}")()
  end
end
-- the lists of herbs, mines, vendors...: { [id] = skill or faction }, objects have a minus
local function List(name)
  local s = P.meta[name]
  if not s then return end
  local out, p = {}, 2
  local minus = strsub(s, 1, 1) == "-"
  while p <= strlen(s) do
    local e = strfind(s, ISKEY, p)
    local value = strsub(s, p, e - 1)
    if strsub(value, 1, 1) == "#" then value = tonumber(strsub(value, 2)) end
    p = e + 1
    while V[strbyte(s, p)] do
      local id
      id, p = Id(s, p)
      out[minus and -id or id] = value
    end
    p = p + 1
  end
  return out
end

-- ---------------------------------------------------------------- into pfQuest's own tables
for _, kind in pairs({ "items", "refloot" }) do pfDB[kind]["data"] = Reader(Dropped(kind)) end
for _, kind in pairs({ "units", "objects", "areatrigger" }) do pfDB[kind]["data"] = Reader(Spawned(kind)) end
for _, kind in pairs({ "items", "units", "objects", "zones" }) do pfDB[kind]["enUS"] = Names(kind) end
pfDB["quests"]["data"] = Reader(Quest)
pfDB["quests"]["enUS"] = Reader(Titled)
-- (pfQuest's name for the language in use: there is only English here)
for _, kind in pairs({ "items", "units", "objects", "zones", "quests" }) do pfDB[kind]["loc"] = pfDB[kind]["enUS"] end
pfDB["quests"]["repeatable"] = setmetatable({}, { __index = function(_, id) return Again(id) end })
pfDB["quests-itemreq"]["data"] = Reader(Written("quests-itemreq"))
pfDB["zones"]["data"] = Reader(Zone)
pfDB["meta"] = Reader(List)
-- (the off switch: modules\questing.lua frees the quest part)
function P.Free(kind)
  if P.data[kind] then P.data[kind] = {} end
  if P.names[kind] then P.names[kind] = {} end
  P.added[kind] = nil
  if kind == "quests" then P.texts, P.kinds, P.kindids, P.itemstart, P.one, P.two = {}, "", "", "", "", "" words = nil end
  P.Forget()
end
