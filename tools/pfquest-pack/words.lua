-- UpsiUI (24 Dec 2026): makes the quest texts small. Bits of text that come up often ("you have ", " the ", "Bring ")
-- get a number: one byte for the `ones` most useful, two bytes for `twos` more. Which bits: neighbouring letters are
-- joined again and again where that happens most (byte pair encoding), then every text is written the shortest way with
-- the bits found and the least useful bits are dropped, a few times over.
--
-- W.Build(texts, ones, twos) -> one, two (lists of the bits), out (per text a list of numbers: n > 0 = plain byte n,
-- -i = bit i of one, -(ones + i) = bit i of two)
local W = {}
local byte, char, sub, floor = string.byte, string.char, string.sub, math.floor

-- candidates: join the most frequent pairs until there are `want` bits
local function Join(texts, want, say)
  local t, n = {}, 0
  for _, s in ipairs(texts) do
    for i = 1, string.len(s) do n = n + 1 t[n] = byte(s, i) end
    n = n + 1 t[n] = 0
  end
  local str, len = {}, {}
  for i = 1, 255 do str[i], len[i] = char(i), 1 end
  local m = 255
  while m - 255 < want do
    local count, keys, k = {}, {}, 0
    local a = t[1]
    for i = 2, n do
      local b = t[i]
      if a ~= 0 and b ~= 0 and len[a] + len[b] <= 28 then
        local key = a * 65536 + b
        local c = count[key]
        if c then count[key] = c + 1 else count[key] = 1 k = k + 1 keys[k] = key end
      end
      a = b
    end
    local floorcount = 5
    local best, nb = {}, 0
    for i = 1, k do if count[keys[i]] >= floorcount then nb = nb + 1 best[nb] = keys[i] end end
    table.sort(best, function(x, y) if count[x] ~= count[y] then return count[x] > count[y] end return x < y end)
    -- the best ones that do not share a letter, a twelfth of what there is at a time
    local batch, used, first, to, got = floor((m - 255) / 12) + 1, {}, {}, {}, 0
    for i = 1, nb do
      if got >= batch or m - 255 >= want then break end
      local x = floor(best[i] / 65536)
      local y = best[i] - x * 65536
      if not used[x] and not used[y] then
        used[x], used[y] = true, true
        m = m + 1
        str[m], len[m] = str[x] .. str[y], len[x] + len[y]
        first[x], to[x] = y, m
        got = got + 1
      end
    end
    if got == 0 then break end
    local w, i = 0, 1
    while i <= n do
      local x = t[i]
      w = w + 1
      if first[x] and t[i + 1] == first[x] then t[w] = to[x] i = i + 2 else t[w] = x i = i + 1 end
    end
    for j = w + 1, n do t[j] = nil end
    n = w
  end
  local out, seen = {}, {}
  for i = 256, m do if not seen[str[i]] then seen[str[i]] = true table.insert(out, str[i]) end end
  if say then say(string.format("  %d candidates, joined to %d numbers", table.getn(out), n)) end
  return out
end

-- a tree of the bits: node[byte] = next node, node.bit = its number
local function Tree(bits)
  local root = {}
  for i, s in ipairs(bits) do
    local node = root
    for j = 1, string.len(s) do
      local b = byte(s, j)
      local next = node[b]
      if not next then next = {} node[b] = next end
      node = next
    end
    node.bit = i
  end
  return root
end

-- the shortest way to write text s: cost[i] = bytes bit i takes. Adds up use[i], returns the bytes (and the numbers)
local function Write(s, root, cost, use, want)
  local n = string.len(s)
  local best, from, by = { [n + 1] = 0 }, {}, {}
  for i = n, 1, -1 do
    local b = byte(s, i)
    local c, f, k = best[i + 1] + 1, i + 1, 0
    local node, j = root, i
    while true do
      node = node[b]
      if not node then break end
      j = j + 1
      local bit = node.bit
      if bit then
        local d = best[j] + cost[bit]
        if d < c or (d == c and j > f) then c, f, k = d, j, bit end
      end
      if j > n then break end
      b = byte(s, j)
    end
    best[i], from[i], by[i] = c, f, k
  end
  local out, m, i = want and {} or nil, 0, 1
  while i <= n do
    local k = by[i]
    if k > 0 and use then use[k] = use[k] + 1 end
    if out then m = m + 1 out[m] = k > 0 and -k or byte(s, i) end
    i = from[i]
  end
  return best[1], out
end

-- the texts written with bits that are known already
function W.Code(texts, one, two)
  local bits, cost = {}, {}
  for _, s in ipairs(one) do table.insert(bits, s) table.insert(cost, 1) end
  for _, s in ipairs(two) do table.insert(bits, s) table.insert(cost, 2) end
  local root, out, bytes = Tree(bits), {}, 0
  for i, s in ipairs(texts) do
    local c
    c, out[i] = Write(s, root, cost, nil, true)
    bytes = bytes + c
  end
  return out, bytes
end

function W.Build(texts, ones, twos, say)
  local bits = Join(texts, (ones + twos) * 2, say)
  local cost = {}
  for i in ipairs(bits) do cost[i] = 2 end
  local total = ones + twos
  local round = 0
  while true do
    round = round + 1
    local n = table.getn(bits)
    local root, use, bytes = Tree(bits), {}, 0
    for i = 1, n do use[i] = 0 end
    for _, s in ipairs(texts) do bytes = bytes + Write(s, root, cost, use) end
    -- worth of a bit: what it saves against writing it with the others, less its place in the list
    local worth, order = {}, {}
    for i, s in ipairs(bits) do
      -- (its own text without it: taken out of the tree for a moment)
      local node = root
      for j = 1, string.len(s) do node = node[byte(s, j)] end
      node.bit = nil
      local alone = Write(s, root, cost)
      node.bit = i
      worth[i] = use[i] * (alone - cost[i]) - (cost[i] == 2 and string.len(s) or 0)
      order[i] = i
    end
    table.sort(order, function(a, b) if worth[a] ~= worth[b] then return worth[a] > worth[b] end return a < b end)
    if say then say(string.format("  round %d: %d bits, %d bytes", round, n, bytes)) end
    if n <= total and round > 6 then
      -- the last word: the best in one byte, the others in two
      break
    end
    -- the next round: the least useful ones go
    local keep = math.max(total, floor(n * .82))
    if keep > n then keep = n end
    local nextbits, gain = {}, {}
    for i = 1, keep do
      local k = order[i]
      if worth[k] > 0 or i <= ones then table.insert(nextbits, bits[k]) table.insert(gain, use[k]) end
    end
    -- one byte for those used most
    local byuse = {}
    for i in ipairs(nextbits) do byuse[i] = i end
    table.sort(byuse, function(a, b) if gain[a] ~= gain[b] then return gain[a] > gain[b] end return a < b end)
    bits, cost = {}, {}
    for i, k in ipairs(byuse) do bits[i], cost[i] = nextbits[k], i <= ones and 1 or 2 end
  end
  local one, two = {}, {}
  for i, s in ipairs(bits) do if i <= ones then one[i] = s else two[i - ones] = s end end
  local out, bytes = W.Code(texts, one, two)
  return one, two, out, bytes
end

return W
