-- UpsiUI (24 Dec 2026): packs pfQuest's database (tools\pfquest-src: the Turtle files and every fix-up in, by
-- state.lua) into the few texts pfquest\db\pack.lua reads: pack-names, pack-items, pack-places, pack-quests, pack-texts.
-- The format is described in pack.lua. Every single record is read back and compared with the original; one difference
-- and nothing is written.
--
--   LuaHost.exe tools/pfquest-pack/build.lua        (from the pfUI folder; tools\Sync-pfQuest.ps1 does it)
--   DIR = the pfUI folder (default "."), OUT = where the files go (default pfquest/db)
local getenv = os.getenv
local DIR = getenv("DIR") or "."
local OUT = getenv("OUT") or (DIR .. "/pfquest/db")
local HERE = DIR .. "/tools/pfquest-pack/"
local floor, sub, len, byte, char, rep = math.floor, string.sub, string.len, string.byte, string.char, string.rep
local insert, concat, getn, sort = table.insert, table.concat, table.getn, table.sort
local clock = os.clock()
local function Say(f, a, b, c) io.write(string.format(f, a, b, c) .. "\n") io.flush() end

local db, marked = dofile(HERE .. "state.lua").State(DIR)
Say("the database: %.1f s", os.clock() - clock)

-- the reader, on empty tables: its letters are used here, and it checks the result at the end
local function Reader()
  local keep = { rawget(_G, "pfDB"), rawget(_G, "pfQuestPack"), rawget(_G, "pfQuestOctoSkip") }
  _G.pfQuestOctoSkip = nil
  dofile(DIR .. "/pfquest/db/init.lua")
  dofile(DIR .. "/pfquest/db/pack.lua")
  local game, P = pfDB, pfQuestPack
  return game, P, function() _G.pfDB, _G.pfQuestPack, _G.pfQuestOctoSkip = keep[1], keep[2], keep[3] end
end
local _, L, Back = Reader()
Back()
local D, KEY, NKEY = L.D, L.KEY, L.NKEY

-- ---------------------------------------------------------------- numbers
local function mod(a, b) return a - floor(a / b) * b end
local function Two(n) assert(n >= 0 and n < 24649, "two digits: " .. n) return D[floor(n / 157)] .. D[mod(n, 157)] end
local function Three(n)
  assert(n >= 0 and n < 3869893, "three digits: " .. n)
  local a = floor(n / 24649)
  return D[a] .. Two(n - a * 24649)
end
local function Small(n)
  assert(n >= 0 and n < 120 + 37 * 157, "small: " .. n)
  if n < 120 then return D[n] end
  n = n - 120
  return D[120 + floor(n / 157)] .. D[mod(n, 157)]
end
local function Id(n)
  assert(n >= 0 and n < 2 * 3869893 and n == floor(n), "id: " .. n)
  if n < 23550 then return Two(n) end
  if n < 23550 + 5 * 24649 then
    n = n - 23550
    local a = floor(n / 24649)
    return D[150 + a] .. Two(n - a * 24649)
  end
  if n < 3869893 then return D[155] .. Three(n) end
  return D[156] .. Three(n - 3869893)
end
-- the way from the last id to the next one
local function Step(d)
  local e = d - 1
  assert(e >= 0, "ids go up")
  if e < 118 then return D[e] end
  if e < 5142 then e = e - 118 return D[118 + floor(e / 157)] .. D[mod(e, 157)] end
  if e < 5142 + 6 * 24649 then
    e = e - 5142
    local a = floor(e / 24649)
    return D[150 + a] .. Two(e - a * 24649)
  end
  return D[156] .. Three(e)
end
-- a number as the game writes it (shortest text that reads back as the same number)
local function Text(v)
  for p = 1, 17 do
    local s = string.format("%." .. p .. "g", v)
    if tonumber(s) == v then
      s = string.gsub(s, "^0%.", ".")
      s = string.gsub(s, "^%-0%.", "-.")
      if string.find(s, "e") then s = string.format("%.0f", v) end
      assert(tonumber(s) == v, "number " .. v)
      return s
    end
  end
end

-- things numbered by how often they come up, the most used first
local function Ranked(count, first)
  local list, rank = {}, {}
  for k in pairs(count) do insert(list, k) end
  sort(list, function(a, b) if count[a] ~= count[b] then return count[a] > count[b] end return a < b end)
  for i, k in ipairs(list) do rank[k] = i - 1 + (first or 0) end
  return list, rank
end
local function Count(t, k) t[k] = (t[k] or 0) + 1 end
local function Ids(t)
  local list = {}
  for id in pairs(t) do insert(list, id) end
  sort(list)
  return list
end
-- records -> blocks of 64 ids
local function Blocks(records, make)
  local out = {}
  for _, id in ipairs(Ids(records)) do
    local b = floor(id / 64)
    local s = make(records[id], id)
    for i = 1, len(s) do assert(L.V[byte(s, i)], "not a digit") end
    out[b] = out[b] or {}
    insert(out[b], KEY[id - b * 64] .. s)
  end
  for b, t in pairs(out) do out[b] = concat(t) end
  return out
end

-- ---------------------------------------------------------------- items and reference loot
local PART = { "U", "O", "R", "V" }
local chances = {}
for _, kind in ipairs({ "items", "refloot" }) do
  for _, r in pairs(db[kind].data) do
    for _, part in ipairs(PART) do for _, c in pairs(r[part] or {}) do Count(chances, Text(c)) end end
  end
end
local chancelist, chance = Ranked(chances)
local function Drops(map)
  local ids = Ids(map)
  local n = getn(ids)
  assert(n > 0, "an empty list")
  -- each its own chance
  local t = { n <= 40 and D[69 + n] or D[111] .. Two(n) }
  for i, id in ipairs(ids) do insert(t, (i == 1 and Id(id) or Step(id - ids[i - 1])) .. Small(chance[Text(map[id])])) end
  local own = concat(t)
  -- one list for each chance
  local groups = {}
  for _, id in ipairs(ids) do
    local c = chance[Text(map[id])]
    groups[c] = groups[c] or {}
    insert(groups[c], id)
  end
  local list = Ids(groups)
  local function Chain(g)
    local s = { Id(g[1]) }
    for i = 2, getn(g) do insert(s, Step(g[i] - g[i - 1])) end
    return concat(s)
  end
  if getn(list) == 1 then
    return (n <= 70 and D[n - 1] or D[110] .. Two(n)) .. Small(list[1]) .. Chain(ids)
  end
  t = { getn(list) <= 43 and D[111 + getn(list)] or D[155] .. Two(getn(list)) }
  for _, c in ipairs(list) do insert(t, Small(c) .. Small(getn(groups[c]) - 1) .. Chain(groups[c])) end
  local grouped = concat(t)
  if len(grouped) < len(own) then return grouped end
  return own
end
local function Loot(kind)
  local first = {}
  return Blocks(db[kind].data, function(r, id)
    local flags, s, bit = 0, "", 1
    for _, part in ipairs(PART) do
      if r[part] then
        flags = flags + bit
        local one = Drops(r[part])
        local before = first[part .. one]
        if before and len(Id(before)) + 1 < len(one) then one = D[156] .. Id(before)
        elseif not before then first[part .. one] = id end
        s = s .. one
      end
      bit = bit * 2
    end
    for k in pairs(r) do assert(k == "U" or k == "O" or k == "R" or k == "V" or k == "reference-token", "unknown key " .. k) end
    if r["reference-token"] then flags = flags + 16 end
    return D[flags] .. s
  end)
end
local data = {}
data.items, data.refloot = Loot("items"), Loot("refloot")
local width = 7
local ctext = {}
for i, c in ipairs(chancelist) do assert(len(c) <= width, "chance " .. c) ctext[i] = c .. rep(" ", width - len(c)) end
ctext = concat(ctext)

-- ---------------------------------------------------------------- places
local SPAWNED = { "units", "objects", "areatrigger" }
local FAC = { A = 1, H = 2, AH = 3 }
local function What(r)
  if not (r.lvl or r.fac or r.rnk) then return "" end
  local rnk = r.rnk
  if rnk == nil then rnk = 0
  elseif type(rnk) == "number" then rnk = rnk + 11
  else assert(string.find(rnk, "^%d$"), "rank " .. rnk) rnk = rnk + 1 end
  assert(not r.fac or FAC[r.fac], "side " .. tostring(r.fac))
  local lvl = r.lvl or ""
  if type(lvl) == "number" then lvl = "#" .. lvl else assert(r.lvl == nil or (lvl ~= "" and not string.find(lvl, "[%s#]")), "level") end
  return D[rnk * 4 + (r.fac and FAC[r.fac] or 0)] .. lvl
end
local whats, spots, times = {}, {}, {}
for _, kind in ipairs(SPAWNED) do
  for _, r in pairs(db[kind].data) do
    local w = What(r)
    if w ~= "" then Count(whats, w) end
    local last
    for _, c in ipairs(r.coords) do
      local k = c[3] .. ":" .. (c[4] or "-")
      if k ~= last then Count(spots, k) last = k end
      if c[4] then Count(times, c[4]) end
    end
  end
end
local whatlist, what = Ranked(whats, 1)
local spotlist, spot = Ranked(spots)
local timelist, time = Ranked(times, 1)
local WHATWIDTH = 0
for _, w in ipairs(whatlist) do if len(w) > WHATWIDTH then WHATWIDTH = len(w) end end
local wtext = { rep(" ", WHATWIDTH) }
for _, w in ipairs(whatlist) do insert(wtext, w .. rep(" ", WHATWIDTH - len(w))) end
wtext = concat(wtext)
local ttext = {}
for i, t in ipairs(timelist) do local s = Text(t) assert(len(s) <= 9) ttext[i] = s .. rep(" ", 9 - len(s)) end
ttext = concat(ttext)
local stext = {}
for i, k in ipairs(spotlist) do
  local _, _, zone, t = string.find(k, "^(%d+):(.*)$")
  stext[i] = Two(tonumber(zone)) .. Two(t == "-" and 0 or time[tonumber(t)])
end
stext = concat(stext)

local function Places(coords)
  local n = getn(coords)
  local out, i = {}, 1
  while i <= n do
    -- the run: same zone and respawn time, cut where the number of digits after the dot changes
    local c = coords[i]
    local k = c[3] .. ":" .. (c[4] or "-")
    local function Fine(c)
      local f = 1
      for a = 1, 2 do
        local _, _, d = string.find(Text(c[a]), "%.(%d+)$")
        if d and len(d) > f then f = len(d) end
        assert(c[a] >= 0 and c[a] <= 100, "a place off the map")
      end
      assert(f <= 3, "too many digits")
      return f
    end
    local j, f = i, Fine(c)
    while j < n and coords[j + 1][3] .. ":" .. (coords[j + 1][4] or "-") == k do
      -- a finer place among coarse ones is cheaper inside the run than a run of its own
      local g = Fine(coords[j + 1])
      if g > 2 or f > 2 then if g ~= f then break end end
      if g > f then f = g end
      j = j + 1
    end
    -- (a long run of tenths with a few hundredths: cut it where that saves)
    local count = j - i + 1
    if f == 2 then
      local m = i
      while m <= j and Fine(coords[m]) == 1 do m = m + 1 end
      if m > i + 3 then j, f = m - 1, 1
      else
        -- the last fine one within the next few
        local lastfine, gap = m, 0
        for x = m, j do if Fine(coords[x]) == 2 then lastfine, gap = x, 0 else gap = gap + 1 if gap > 3 then break end end end
        j = lastfine
      end
      count = j - i + 1
    end
    insert(out, Small(spot[k]))
    if f == 1 and count <= 78 then insert(out, D[count - 1])
    elseif f == 2 and count <= 78 then insert(out, D[count + 77])
    else insert(out, D[156] .. D[f] .. Two(count)) end
    for x = i, j do
      local a, b = coords[x][1], coords[x][2]
      if f == 1 then insert(out, Three(floor(a * 10 + .5) * 1001 + floor(b * 10 + .5)))
      elseif f == 2 then insert(out, Two(floor(a * 100 + .5)) .. Two(floor(b * 100 + .5)))
      else insert(out, Three(floor(a * 1000 + .5)) .. Three(floor(b * 1000 + .5))) end
    end
    i = j + 1
  end
  return concat(out)
end
for _, kind in ipairs(SPAWNED) do
  data[kind] = Blocks(db[kind].data, function(r)
    for k in pairs(r) do assert(k == "coords" or k == "lvl" or k == "fac" or k == "rnk", "unknown key " .. k) end
    local w = What(r)
    return Small(w == "" and 0 or what[w]) .. Places(r.coords)
  end)
end

-- ---------------------------------------------------------------- quests
local LISTS = { { "pre" }, { "preall" }, { "close" }, { "start", "U" }, { "start", "O" }, { "start", "I" }, { "end", "U" }, { "end", "O" }, { "end", "A" },
  { "obj", "U" }, { "obj", "O" }, { "obj", "I" }, { "obj", "IR" }, { "obj", "A" } }
local KNOWN = { lvl = 1, min = 1, race = 1, class = 1, skill = 1, event = 1, ["repeatable"] = 1, pre = 1, preall = 1, close = 1, start = 1, ["end"] = 1, obj = 1 }
-- the profession and rank some quests ask for (questProfessionRequirements), numbered
local needs, needtext, needcount = {}, {}, 0
for _, id in ipairs(Ids(db.questProfessionRequirements)) do
  local r = db.questProfessionRequirements[id]
  assert(getn(r) == 2 and db.quests.data[id], "profession need of quest " .. id)
  local k = Two(r[1]) .. Two(r[2])
  if not needs[k] then
    needcount = needcount + 1
    needs[k], needtext[needcount] = needcount, k
  end
end
assert(needcount < 157)
local function Need(id)
  local r = db.questProfessionRequirements[id]
  return r and needs[Two(r[1]) .. Two(r[2])] or 0
end
-- pfQuest's lists of quests that shut each other out, and of those that need all earlier ones: the records say it too
for id, group in pairs(db.quests.exclusive) do
  local mine = {}
  for _, other in ipairs(db.quests.data[id].close or {}) do mine[other] = true end
  for _, other in ipairs(group) do assert(mine[other], "quest " .. id .. " does not say that it shuts out " .. other) mine[other] = nil end
  assert(not next(mine), "quest " .. id .. " shuts out more than its group")
end
for id, all in pairs(db.quests.preall) do
  local mine = db.quests.data[id].preall
  assert(mine and getn(mine) == getn(all), "quest " .. id .. " does not say what it needs")
  for i, other in ipairs(all) do assert(mine[i] == other) end
end
local function KindOf(id, q)
  for k in pairs(q) do assert(KNOWN[k], "unknown quest key " .. k) end
  local again = (db.quests["repeatable"][id] and 1 or 0) + (q["repeatable"] and 2 or 0)
  return D[q.lvl or 0] .. D[q.min or 0] .. Two(q.race or 0) .. Two(q.class or 0) .. Two(q.skill or 0) .. Two(q.event or 0) .. D[again] .. D[Need(id)]
end
local function ShapeOf(q)
  local s = ""
  for f, l in ipairs(LISTS) do
    local list = q[l[1]]
    if l[2] then list = list and list[l[2]] end
    if list then
      local n = getn(list)
      assert(n < 157, "a list of " .. n) -- (a few are empty)
      for k in pairs(list) do assert(type(k) == "number" and k >= 1 and k <= n) end
      s = s .. D[f - 1] .. D[n]
    end
  end
  for _, k in ipairs({ "start", "end", "obj" }) do
    if q[k] then
      for a in pairs(q[k]) do
        local known
        for _, l in ipairs(LISTS) do if l[1] == k and l[2] == a then known = true end end
        assert(known, "unknown " .. k .. "." .. a)
      end
    end
  end
  if q.obj and not next(q.obj) then s = s .. D[14] .. D[0] end
  assert(not q.start or next(q.start)) assert(not q["end"] or next(q["end"]))
  return s
end
local kinds, shapes = {}, {}
for id, q in pairs(db.quests.data) do Count(kinds, KindOf(id, q)) Count(shapes, ShapeOf(q)) end
local kindlist, kind = Ranked(kinds)
local shapelist, shape = Ranked(shapes)
-- the quests of each kind: first those anybody can have, then those that ask for other quests
local free, linked, itemstart = {}, {}, {}
data.quests = Blocks(db.quests.data, function(q, id)
  local k = kind[KindOf(id, q)]
  local to = (q.pre or q.preall or q.close) and linked or free
  to[k] = to[k] or {}
  insert(to[k], Three(id))
  if q.start and q.start.I then insert(itemstart, Three(id)) end
  local s = { Small(k), Small(shape[ShapeOf(q)]) }
  for _, l in ipairs(LISTS) do
    local list = q[l[1]]
    if l[2] then list = list and list[l[2]] end
    for _, v in ipairs(list or {}) do insert(s, Id(v)) end
  end
  return concat(s)
end)
for id in pairs(db.quests["repeatable"]) do if not db.quests.data[id] then Say("  repeatable quest %s has no data: left out", id) end end
local ktext, kids = {}, {}
for i, k in ipairs(kindlist) do
  local a, b = free[i - 1] or {}, linked[i - 1] or {}
  ktext[i] = k .. Two(getn(a)) .. Two(getn(b))
  kids[i] = concat(a) .. concat(b)
end

-- ---------------------------------------------------------------- the small ones
data.zones = Blocks(db.zones.data, function(z)
  assert(getn(z) == 5)
  local s = Two(z[1])
  for i = 2, 5 do
    local v = floor(z[i] * 100 + .5)
    assert(tonumber(string.format("%.2f", v / 100)) == z[i], "zone size " .. z[i])
    s = s .. Two(v + 5000)
  end
  return s
end)
data["quests-itemreq"] = {}
for _, id in ipairs(Ids(db["quests-itemreq"].data)) do
  local r, t = db["quests-itemreq"].data[id], {}
  for _, k in ipairs(Ids(r)) do
    local v = r[k]
    insert(t, "[" .. k .. "]=" .. (type(v) == "number" and Text(v) or "'" .. v .. "'"))
  end
  local b = floor(id / 64)
  data["quests-itemreq"][b] = (data["quests-itemreq"][b] or "") .. KEY[id - b * 64] .. concat(t, ",")
end
local meta = {}
for name, list in pairs(db.meta) do
  local minus, by = nil, {}
  for id, v in pairs(list) do
    assert(minus == nil or minus == (id < 0), "a list with both") minus = id < 0
    v = type(v) == "number" and "#" .. Text(v) or v
    by[v] = by[v] or {}
    insert(by[v], minus and -id or id)
  end
  local t, values = { minus and "-" or "+" }, {}
  for v in pairs(by) do insert(values, v) end
  sort(values)
  for _, v in ipairs(values) do
    sort(by[v])
    insert(t, v .. KEY[0])
    for _, id in ipairs(by[v]) do insert(t, Id(id)) end
    insert(t, KEY[0])
  end
  meta[name] = concat(t)
end

-- ---------------------------------------------------------------- names
local names, art = {}, {}
for _, kind in ipairs({ "items", "units", "objects", "quests", "zones" }) do
  names[kind] = {}
  local before, block = "", nil
  for _, id in ipairs(Ids(db[kind].enUS)) do
    local s = db[kind].enUS[id]
    if type(s) == "table" then s = s.T end
    assert(type(s) == "string" and s ~= "", "a name")
    if kind == "objects" and id >= 2000281 then
      -- decorations: thousands of names that begin alike
      local b = floor(id / 64)
      if b ~= block then block, before = b, "" art[b] = "" end
      local same = 0
      while same < 156 and same < len(s) and byte(s, same + 1) == byte(before, same + 1) do same = same + 1 end
      art[b] = art[b] .. KEY[id - b * 64] .. D[same] .. sub(s, same + 1)
      assert(not string.find(s, "[\170-\193\196-\225\227-\236]"), "a letter that is a key: " .. s)
      before = s
    else
      local b = floor(id / 128)
      assert(not string.find(s, "[\001-\004\129-\146\148-\152\154-\225\227-\255]"), "a letter that is a key: " .. s)
      names[kind][b] = (names[kind][b] or "") .. NKEY[id - b * 128] .. s
    end
  end
end

-- ---------------------------------------------------------------- quest texts
local LEADS = 80
local first = 256 - LEADS
local ones, twos = 131 - LEADS, LEADS * 221
local plain = {}
for letter, sign in pairs(L.odd) do plain[sign] = letter end
local ids, texts = Ids(db.quests.enUS), {}
for _, id in ipairs(ids) do
  local t = db.quests.enUS[id]
  for k in pairs(t) do assert(k == "T" or k == "O" or k == "D", "unknown text " .. k) end
  if t.O or t.D then
    assert(t.O, "a story without a goal")
    local s = t.O .. (t.D and "|" .. t.D or "")
    assert(not string.find(t.O .. (t.D or ""), "[&+=@%[%]%^`{|}~%z\001-\031]"), "a letter that is a code, quest " .. id)
    s = string.gsub(s, "\226\128.", function(x) return assert(plain[x], "an unknown sign") end)
    s = string.gsub(s, "[\194\195].", function(x) return assert(plain[x], "an unknown sign") end)
    assert(not string.find(s, "[\127-\255]"), "an unknown sign, quest " .. id)
    insert(texts, s)
    ids[s] = ids[s] or {}
    insert(ids[s], id)
  end
end
-- which bits of text get a number: those of the file made last time (they fit new quests as well), so this takes a
-- second. WORDS=new looks for the best ones again (about a minute).
local W = dofile(HERE .. "words.lua")
Say("records packed: %.1f s", os.clock() - clock)
local one, two, coded
do
  local last = getenv("WORDS") or (DIR .. "/pfquest/db/pack-texts.lua")
  local f = last ~= "new" and io.open(last, "rb")
  if f then
    local s = f:read("*a")
    f:close()
    local keep, old = rawget(_G, "pfQuestPack"), {}
    _G.pfQuestPack = old
    assert(loadstring(s, "the last texts"))()
    _G.pfQuestPack = keep
    if old.leads == LEADS then
      local function Cut(text, of)
        local list, at = {}, 0
        for l, n in ipairs(of) do for i = 1, n do insert(list, sub(text, at + 1, at + l)) at = at + l end end
        return list
      end
      one, two = Cut(old.one, old.oneof), Cut(old.two, old.twoof)
    end
  end
  if one then coded = W.Code(texts, one, two)
  else one, two, coded = W.Build(texts, ones, twos, getenv("VERBOSE") and print) end
end
-- both lists with the shortest first
local function Sorted(list, base)
  local order, of, place = {}, {}, {}
  for i in ipairs(list) do order[i] = i end
  sort(order, function(a, b) if len(list[a]) ~= len(list[b]) then return len(list[a]) < len(list[b]) end return list[a] < list[b] end)
  local t = {}
  for i, k in ipairs(order) do
    t[i] = list[k]
    place[k + base] = i - 1
    local l = len(list[k])
    for x = getn(of) + 1, l do of[x] = 0 end
    of[l] = of[l] + 1
  end
  return concat(t), of, place
end
local otext, oneof, oneplace = Sorted(one, 0)
local twtext, twoof, twoplace = Sorted(two, getn(one))
local ONE, SECOND = { [0] = char(123), char(125), char(126) }, {}
for b = 128, first - 1 do ONE[b - 125] = char(b) end
do
  local n = 0
  for b = 32, 255 do if b ~= 34 and b ~= 92 and b ~= 127 then SECOND[n] = char(b) n = n + 1 end end
end
local ptexts = {}
do
  local by = {}
  for i, s in ipairs(texts) do
    local t = {}
    for _, c in ipairs(coded[i]) do
      if c > 0 then insert(t, char(c))
      elseif oneplace[-c] then insert(t, ONE[oneplace[-c]])
      else
        local n = twoplace[-c]
        insert(t, char(first + floor(n / 221)) .. SECOND[mod(n, 221)])
      end
    end
    local id = table.remove(ids[s], 1)
    by[id] = concat(t)
  end
  for _, id in ipairs(Ids(by)) do
    local b = floor(id / 16)
    ptexts[b] = (ptexts[b] or "") .. sub(L.tkeys, id - b * 16 + 1, id - b * 16 + 1) .. by[id]
  end
end
Say("texts packed: %.1f s", os.clock() - clock)

-- ---------------------------------------------------------------- write
local HEAD = "if pfQuestOctoSkip then return end -- UpsiUI: made by tools\\pfquest-pack\\build.lua, read by pack.lua\nlocal P = pfQuestPack\n"
local function Quote(s)
  assert(not string.find(s, "[\r\n%z\026]"), "a line end in a text")
  s = string.gsub(s, "\\", "\\\\")
  s = string.gsub(s, '"', '\\"')
  return '"' .. s .. '"'
end
local function Store(t)
  local out = {}
  for _, b in ipairs(Ids(t)) do insert(out, "[" .. b .. "]=" .. Quote(t[b])) end
  return "{\n" .. concat(out, ",\n") .. "}\n"
end
local function Plain(v)
  if type(v) == "number" then return Text(v) end
  if type(v) == "boolean" then return tostring(v) end
  if type(v) == "string" then return Quote(v) end
  local out, n = {}, 0
  while v[n + 1] ~= nil do n = n + 1 insert(out, Plain(v[n])) end
  local numbers, strings = {}, {}
  for k in pairs(v) do
    if type(k) == "number" then if k < 1 or k > n then insert(numbers, k) end else insert(strings, k) end
  end
  sort(numbers) sort(strings)
  for _, k in ipairs(numbers) do insert(out, "[" .. k .. "]=" .. Plain(v[k])) end
  for _, k in ipairs(strings) do insert(out, "[" .. Quote(k) .. "]=" .. Plain(v[k])) end
  return "{" .. concat(out, ",") .. "}"
end
local files = {}
files["pack-names.lua"] = HEAD .. "local N = P.names\n"
for _, kind in ipairs({ "items", "units", "objects", "quests", "zones" }) do files["pack-names.lua"] = files["pack-names.lua"] .. "N." .. kind .. " = " .. Store(names[kind]) end
files["pack-names.lua"] = files["pack-names.lua"] .. "P.art = " .. Store(art) .. 'pfDB["professions"]["enUS"] = ' .. Plain(db.professions.enUS) .. "\n"
-- which units drop something: one bit for each, seven in a letter
local looted = {}
do
  local has, top = {}, 0
  local function Add(from, chance) for unit, own in pairs(from or {}) do if (chance or own) > 0 then has[unit] = true if unit > top then top = unit end end end end
  for _, item in pairs(db.items.data) do
    if not item["reference-token"] then
      Add(item.U)
      for ref, chance in pairs(item.R or {}) do if db.refloot.data[ref] then Add(db.refloot.data[ref].U, chance) end end
    end
  end
  for at = 0, floor(top / 7) do
    local v = 0
    for bit = 6, 0, -1 do v = v * 2 + (has[at * 7 + bit] and 1 or 0) end
    insert(looted, D[v])
  end
end
files["pack-items.lua"] = HEAD .. "P.looted = " .. Quote(concat(looted)) .. "\nP.chance = "
 .. Quote(ctext) .. "\nP.data.items = " .. Store(data.items) .. "P.data.refloot = " .. Store(data.refloot)
files["pack-places.lua"] = HEAD .. "P.whatwidth = " .. WHATWIDTH .. "\nP.what = " .. Quote(wtext) .. "\nP.spot = " .. Quote(stext) .. "\nP.respawn = " .. Quote(ttext)
  .. "\nP.data.units = " .. Store(data.units) .. "P.data.objects = " .. Store(data.objects) .. "P.data.areatrigger = " .. Store(data.areatrigger)
  .. "P.data.zones = " .. Store(data.zones)
do
  local t = {}
  for _, name in ipairs({ "auctioneer", "banker", "battlemaster", "chests", "fish", "flight", "herbs", "innkeeper", "mailbox", "meetingstone", "mines", "rares", "repair",
    "spirithealer", "stablemaster", "trees", "vendor" }) do
    insert(t, "  " .. name .. " = " .. Quote(meta[name]))
    meta[name] = nil
  end
  assert(not next(meta), "a new list: " .. tostring(next(meta)))
  files["pack-places.lua"] = files["pack-places.lua"] .. "P.meta = {\n" .. concat(t, ",\n") .. "}\n" .. 'pfDB["minimap"] = ' .. Plain(db.minimap) .. "\n"
end
files["pack-quests.lua"] = HEAD .. "P.kinds = " .. Quote(concat(ktext)) .. "\nP.kindids = " .. Quote(concat(kids)) .. "\nP.needs = " .. Quote(concat(needtext))
  .. "\nP.itemstart = " .. Quote(concat(itemstart)) .. "\nP.shapes = " .. Plain(shapelist)
  .. "\nP.data.quests = " .. Store(data.quests) .. 'P.data["quests-itemreq"] = ' .. Store(data["quests-itemreq"])
for _, k in ipairs({ "requireClientCompletion", "talkObjectives" }) do
  files["pack-quests.lua"] = files["pack-quests.lua"] .. 'pfDB["quests"]["' .. k .. '"] = ' .. Plain(db.quests[k]) .. "\n"
end
files["pack-texts.lua"] = HEAD .. "P.leads = " .. LEADS .. "\nP.oneof = " .. Plain(oneof) .. "\nP.twoof = " .. Plain(twoof) .. "\nP.one = " .. Quote(otext) .. "\nP.two = " .. Quote(twtext)
  .. "\nP.texts = " .. Store(ptexts)
for k in pairs(db.quests) do
  assert(k == "data" or k == "enUS" or k == "patch" or k == "repeatable" or k == "requireClientCompletion" or k == "talkObjectives" or k == "preall" or k == "exclusive", "new quest table " .. k)
end

-- ---------------------------------------------------------------- read it all back
local game, P, Done = Reader()
for _, name in ipairs({ "names", "items", "places", "quests", "texts" }) do assert(loadstring(files["pack-" .. name .. ".lua"], "pack-" .. name))() end
local checked, wrong = 0, 0
local function Same(a, b, path)
  if type(a) ~= type(b) then return path .. ": " .. type(a) .. " / " .. type(b) end
  if type(a) ~= "table" then if a ~= b then return path .. ": " .. tostring(a) .. " / " .. tostring(b) end return end
  for k, v in pairs(a) do local e = Same(v, b[k], path .. "." .. tostring(k)) if e then return e end end
  for k in pairs(b) do if a[k] == nil then return path .. "." .. tostring(k) .. ": nil / " .. tostring(b[k]) end end
end
local function Check(a, b, path)
  checked = checked + 1
  local e = Same(a, b, path)
  if e then wrong = wrong + 1 if wrong < 20 then Say("DIFFERENT " .. e) end end
end
for _, k in ipairs({ "items", "refloot", "units", "objects", "areatrigger", "quests", "zones", "quests-itemreq" }) do
  local max = 0
  for id, r in pairs(db[k].data) do Check(r, game[k].data[id], k .. "." .. id) if id > max then max = id end end
  for id = 0, max + 70 do if db[k].data[id] == nil and id < 200000 and game[k].data[id] ~= nil then Check(nil, game[k].data[id], k .. "." .. id) end end
end
for _, k in ipairs({ "items", "units", "objects", "zones" }) do
  for id, s in pairs(db[k].enUS) do Check(s, game[k].enUS[id], k .. " name " .. id) end
  local n = 0
  P.Each(k, function(id, s) n = n + 1 if db[k].enUS[id] ~= s then Check(db[k].enUS[id], s, k .. " walked " .. id) end end)
  local m = 0
  for _ in pairs(db[k].enUS) do m = m + 1 end
  Check(m, n, k .. " names walked")
end
for id, t in pairs(db.quests.enUS) do
  local r = game.quests.enUS[id]
  Check(t, { T = r.T, O = r.O, D = r.D }, "quest text " .. id)
end
do
  local n, m = 0, 0
  for id in pairs(db.quests.data) do m = m + 1 Check(db.quests["repeatable"][id] and true or nil, game.quests["repeatable"][id], "repeatable " .. id) end
  -- the short ways to a unit or object: level, side and rank, and in how many places it is
  for _, k in ipairs({ "units", "objects", "areatrigger" }) do
    for id, r in pairs(db[k].data) do
      local lvl, fac, rnk = P.About(k, id)
      Check({ lvl = r.lvl, fac = r.fac, rnk = r.rnk }, { lvl = lvl, fac = fac, rnk = rnk }, k .. " about " .. id)
      Check(getn(r.coords), P.Count(k, id), k .. " places of " .. id)
    end
    Check(false, P.About(k, 99999999), "about nothing")
    Check(0, P.Count(k, 99999999), "places of nothing")
  end
  -- what a unit drops, for a few of them (a boss, a wolf, one with nothing)
  do
    local has = {}
    for _, item in pairs(db.items.data) do
      if not item["reference-token"] then
        for unit, chance in pairs(item.U or {}) do if chance > 0 then has[unit] = true end end
        for ref, chance in pairs(item.R or {}) do if chance > 0 and db.refloot.data[ref] then for unit in pairs(db.refloot.data[ref].U or {}) do has[unit] = true end end end
      end
    end
    for id in pairs(db.units.data) do Check(has[id] or false, P.HasDrops(id), "drops anything " .. id) end
    for _, unit in ipairs({ 11502, 69, 2748, 823 }) do
      local step, list = P.Drops(unit)
      repeat list = step(200) until list
      local got = {}
      for _, drop in ipairs(list) do got[drop.item] = (drop.isRef and "R" or "") .. drop.chance end
      for id, item in pairs(db.items.data) do
        local want
        if not item["reference-token"] then
          if item.U and item.U[unit] then want = "" .. item.U[unit]
          else for ref, chance in pairs(item.R or {}) do if db.refloot.data[ref] and db.refloot.data[ref].U and db.refloot.data[ref].U[unit] then want = got[id] == "R" .. chance and got[id] or want or "R" .. chance end end end
        end
        Check(want, got[id], "drop " .. id .. " of " .. unit)
      end
    end
  end
  -- every quest once, with its own level, races and so on, and whether it asks for other quests
  local seen = {}
  local whose, skill, need, rank = {}
  P.EachQuest(function(race, class) whose[(race or 0) .. ":" .. (class or 0)] = true return true end,
    function(_, _, s, _, _, n1, r1) skill, need, rank = s, n1, r1 return true end,
    function(id, asks, lvl, min, event, again)
      n = n + 1
      local q, r = db.quests.data[id], db.questProfessionRequirements[id] or {}
      Check(true, q ~= nil and not seen[id], "quest walked " .. id)
      seen[id] = true
      Check(true, whose[(q.race or 0) .. ":" .. (q.class or 0)], "quest asked whose " .. id)
      Check(true, db.quests.enUS[id] and db.quests.enUS[id].T and true, "quest without a name " .. id)
      Check({ lvl = q.lvl, min = q.min, skill = q.skill, event = q.event, again = db.quests["repeatable"][id], asks = (q.pre or q.preall or q.close) and true or false, need = r[1], rank = r[2] },
        { lvl = lvl, min = min, skill = skill, event = event, again = again, asks = asks, need = need, rank = rank }, "quest kind " .. id)
    end)
  -- a kind that is not wanted leaves all of its quests out, and only those
  for _, want in ipairs({ { 1, 1 }, { 178, 8 }, { 256, 1024 } }) do
    local bits, got, left = bit.band, {}, 0
    P.EachQuest(function(race, class) return (not race or bits(race, want[1]) == want[1]) and (not class or bits(class, want[2]) == want[2]) end,
      function(lvl) return (lvl or 0) > 20 end, function(id) got[id] = true end)
    for id, q in pairs(db.quests.data) do
      Check((not q.race or bits(q.race, want[1]) == want[1]) and (not q.class or bits(q.class, want[2]) == want[2]) and (q.lvl or 0) > 20 or false, got[id] or false, "quest wanted " .. id)
    end
  end
  Check(m, n, "quests walked")
  n, m = 0, 0
  for id, q in pairs(db.quests.data) do if q.start and q.start.I then m = m + 1 end end
  P.EachItemStart(function(id, lvl, min, race, class, skill, event, again, need, rank)
    n = n + 1
    local q, r = db.quests.data[id], db.questProfessionRequirements[id] or {}
    Check(true, q.start and q.start.I and true, "item start " .. id)
    Check({ q.lvl or 0, q.min or 0, q.race or 0, q.class or 0, q.skill or 0, q.event or 0, db.quests["repeatable"][id] or false, r[1] or 0, r[2] or 0 },
      { lvl or 0, min or 0, race or 0, class or 0, skill or 0, event or 0, again or false, need or 0, rank or 0 }, "item start kind " .. id)
  end)
  Check(m, n, "item starts walked")
  -- may a quest be offered, as far as other quests go: pfQuest's own words against the reader's, for made-up characters
  -- who have done every quest, every 2nd, 3rd ... and have some of them in the log
  for _, step in ipairs({ 0, 1, 2, 3, 5, 7 }) do
    local done, log = {}, {}
    local at = 0
    for _, id in ipairs(Ids(db.quests.data)) do
      at = at + 1
      if step > 0 and at - floor(at / step) * step == 0 then done[id] = { 1, 1 } elseif step > 2 and at - floor(at / 11) * 11 == 0 then log[id] = {} end
    end
    for id, q in pairs(db.quests.data) do
      local function Any(list) for _, other in pairs(list) do if done[other] then return true end end return false end
      local function Pre() if q.pre then return Any(q.pre) end return true end
      local open = Pre()
      if q.preall then open = true for _, other in pairs(q.preall) do if not done[other] then open = false end end end
      for _, other in pairs(q.close or {}) do if other ~= id and (done[other] or log[other]) then open = false end end
      Check(open, P.Open(id, done, log), "open " .. id .. " step " .. step)
      Check(Pre(), P.Open(id, done), "open, earlier ones only " .. id .. " step " .. step)
    end
  end
end
for name, list in pairs(db.meta) do Check(list, game.meta[name], "meta." .. name) end
Check(db.minimap, game.minimap, "minimap")
Check(db.professions.enUS, game.professions.enUS, "professions")
for _, k in ipairs({ "requireClientCompletion", "talkObjectives" }) do Check(db.quests[k], game.quests[k], "quests." .. k) end
Done()
Say("%d records compared, %d different: %.1f s", checked, wrong, os.clock() - clock)
if wrong > 0 then error("the packed database is not the same: nothing written") end
local total = 0
for _, name in ipairs({ "names", "items", "places", "quests", "texts" }) do
  local f = assert(io.open(OUT .. "/pack-" .. name .. ".lua", "wb"))
  f:write(files["pack-" .. name .. ".lua"])
  f:close()
  total = total + len(files["pack-" .. name .. ".lua"])
  Say("  pack-%s.lua %d bytes", name, len(files["pack-" .. name .. ".lua"]))
end
Say("%d bytes, %d reference items marked", total, marked)
