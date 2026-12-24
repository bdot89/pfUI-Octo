-- pfUI Octo (4 Dec 2026, "could we save mem anywhere else look deep"): PFUI_MEMWALK=1 - after login (as in game: the
-- unused languages already dropped, options pages not built), every table, string and function reachable from each
-- owner is counted once, by the first owner that reaches it, with an estimate of its size in Lua 5.0 terms:
-- table 40 B + 16 B per array slot + 40 B per hash entry, string 24 B + its length, closure 40 B + 8 B per upvalue.
-- Owners: pfQuest's tables, the language tables, each pfUI.<key>, each pfUI module's frames and locals (through the
-- frames' scripts and upvalues), then every other global. Prints the biggest owners, and inside the biggest the
-- biggest keys.
-- PFUI_MEMWALK=world: after PLAYER_ENTERING_WORLD and a minute and a half of standing still too (24 Dec 2026: what is only
-- unpacked in the world was never counted before - the guilds' raid times). PFUI_SAVES gives it a real save.
if os.getenv("PFUI_MEMWALK") == "world" then
  rawset(_G, "VIEWABLE_ACTION_BAR_PAGES", { 1, 1, 1, 1, 1, 1 })
  collectgarbage("collect") collectgarbage("collect")
  local kb = collectgarbage("count")
  local t0 = os.clock()
  local good, err = pcall(Mock.Fire, "PLAYER_ENTERING_WORLD")
  local t1 = os.clock()
  local slow = {}
  for i = 1, 90 do
    local c = os.clock()
    pcall(Mock.Tick, 1, 1)
    c = (os.clock() - c) * 1000
    if c > 15 then table.insert(slow, string.format("%d s: %.0f ms", i, c)) end
  end
  collectgarbage("collect") collectgarbage("collect")
  print(string.format("MEMWALK-WORLD entering the world %.0f ms (%s), %.1f MB more kept after 90 s; slow seconds: %s", (t1 - t0) * 1000,
    good and "ok" or tostring(err), (collectgarbage("count") - kb) / 1024, table.concat(slow, ", ")))
end
local seen = {}
local WMETA = getmetatable(Mock.New("Frame"))
local MOCKFIELD = {}
for _, k in ipairs({ "_disabled", "_level", "_movable", "_parent", "_scale", "_strata", "alpha", "barColor", "barTex", "checked",
  "color", "events", "font", "fontstring", "h", "kind", "lines", "max", "owner", "point", "points", "shown", "text", "texture",
  "thumb", "value", "vscroll", "w", "model", "name", "scripts", "_kids" }) do MOCKFIELD[k] = true end
local function Size(root, depthCap)
  local bytes, tables, strings = 0, 0, 0
  local stack, n = { root }, 1
  while n > 0 do
    local v = stack[n]
    stack[n] = nil
    n = n - 1
    local t = type(v)
    if (t == "table" or t == "function" or t == "string") and not seen[v] then
      seen[v] = true
      if t == "string" then
        bytes = bytes + 24 + string.len(v)
        strings = strings + 1
      elseif t == "table" then
        tables = tables + 1
        local arr, hash = 0, 0
        local alen = table.getn(v)
        local widget = getmetatable(v) == WMETA
        for k, x in pairs(v) do
          if widget and MOCKFIELD[k] then
            -- the test mock's own bookkeeping (the game keeps it in C): only the scripts are followed
            if k == "scripts" then for _, fn in pairs(x) do n = n + 1 stack[n] = fn end end
          else
          if type(k) == "number" and k >= 1 and k <= alen and math.floor(k) == k then arr = arr + 1 else hash = hash + 1 end
          n = n + 1 stack[n] = k
          n = n + 1 stack[n] = x
          end
        end
        bytes = bytes + 40 + arr * 16 + hash * 40
        local mt = getmetatable(v)
        if type(mt) == "table" and not widget then n = n + 1 stack[n] = mt end
      else
        local nups = 0
        for i = 1, 255 do
          local name, up = debug.getupvalue(v, i)
          if not name then break end
          nups = nups + 1
          n = n + 1 stack[n] = up
        end
        bytes = bytes + 40 + 8 * nups
      end
    end
  end
  return bytes, tables, strings
end

-- never counted (shared, or the test's own)
for _, v in ipairs({ _G, pfUI, pfUI.env, Mock, string, table, math, os, io, debug, coroutine }) do if v then seen[v] = true end end
local G = getfenv(0)

local rows = {}
local function Root(name, v)
  if v == nil then return end
  local b, t, s = Size(v)
  if b > 0 then table.insert(rows, { name = name, b = b, t = t, s = s }) end
end

-- pfQuest first: its parts one by one
if type(pfDB) == "table" then
  for k, v in pairs(pfDB) do
    if type(v) == "table" then
      for k2, v2 in pairs(v) do Root("pfDB." .. tostring(k) .. "." .. tostring(k2), v2) end
    end
    Root("pfDB." .. tostring(k), v)
  end
end
Root("pfQuestOctoRaw", rawget(G, "pfQuestOctoRaw"))
Root("pfUI_translation", rawget(G, "pfUI_translation"))
Root("pfUI_locale", rawget(G, "pfUI_locale"))
-- saved variables
for _, k in ipairs({ "pfUI_config", "pfUI_cache", "pfUI_init", "pfUI_profiles", "pfUI_playerDB", "pfUI_addon_profiles" }) do
  Root(k, rawget(G, k))
end
-- pfUI's own keys
local keys = {}
for k in pairs(pfUI) do table.insert(keys, k) end
table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
for _, k in ipairs(keys) do Root("pfUI." .. tostring(k), pfUI[k]) end
-- every other global (frames named pf..., OctoRank, scrm...)
local gk = {}
for k in pairs(G) do table.insert(gk, k) end
table.sort(gk, function(a, b) return tostring(a) < tostring(b) end)
for _, k in ipairs(gk) do Root(tostring(k), rawget(G, k)) end
-- what only the environment holds (pfUI.api copies, module globals)
if pfUI.env then
  local ek = {}
  for k in pairs(pfUI.env) do table.insert(ek, k) end
  table.sort(ek, function(a, b) return tostring(a) < tostring(b) end)
  for _, k in ipairs(ek) do Root("env." .. tostring(k), pfUI.env[k]) end
end

table.sort(rows, function(a, b) return a.b > b.b end)
local total = 0
for _, r in ipairs(rows) do total = total + r.b end
print(string.format("MEMWALK total %.1f MB estimated (Lua 5.0 sizes), %d owners", total / 1048576, table.getn(rows)))
for i = 1, math.min(tonumber(os.getenv("PFUI_MEMWALK_N") or "") or 60, table.getn(rows)) do
  local r = rows[i]
  print(string.format("MEMWALK %8.0f KB  %7d tables %7d strings  %s", r.b / 1024, r.t, r.s, r.name))
end

-- PFUI_MEMWALK_IN=<owner key of pfUI>: what is inside one owner, by the way it is reached (breadth first, so each thing
-- is counted on its shortest way), summed over the first steps of that way
do
  local want = os.getenv("PFUI_MEMWALK_IN")
  if want then
    local been, from, step = {}, {}, {}
    for _, v in ipairs({ _G, pfUI, pfUI.env, Mock, string, table, math, os, io, debug, coroutine }) do if v then been[v] = true end end
    -- (PFUI_MEMWALK_ALONE=1: only what this one holds itself; every other pfUI.<key> is not gone into)
    local alone = os.getenv("PFUI_MEMWALK_ALONE")
    if alone then for k, v in pairs(pfUI) do if k ~= want and type(v) == "table" then been[v] = true end end end
    for k, v in pairs(pfUI) do if not alone and tostring(k) < want and (type(v) == "table" or type(v) == "function") then
      -- (what the owners before it hold is theirs)
      local st, m = { v }, 1
      while m > 0 do
        local x = st[m] st[m] = nil m = m - 1
        if (type(x) == "table" or type(x) == "function") and not been[x] then
          been[x] = true
          if type(x) == "table" then
            for a, b in pairs(x) do m = m + 1 st[m] = a m = m + 1 st[m] = b end
          else
            for i = 1, 255 do local n, u = debug.getupvalue(x, i) if not n then break end m = m + 1 st[m] = u end
          end
        end
      end
    end end
    local q, head, tail, sum = { pfUI[want] }, 1, 1, {}
    been[pfUI[want]] = true
    from[1] = want
    local DEEP = tonumber(os.getenv("PFUI_MEMWALK_DEEP") or "") or 4
    step[1] = 0
    while head <= tail do
      local x, path, d = q[head], from[head], step[head]
      q[head] = nil
      head = head + 1
      local bytes = 40
      local function Go(k, v)
        if type(v) == "string" then
          if not been[v] then been[v] = true bytes = bytes + 24 + string.len(v) end
        elseif (type(v) == "table" or type(v) == "function") and not been[v] then
          been[v] = true
          tail = tail + 1
          q[tail] = v
          step[tail] = d + 1
          from[tail] = d < DEEP and (path .. " > " .. string.sub(tostring(type(k) == "number" and "#" or type(k) == "table" and "(table)" or k), 1, 34)) or path
        end
      end
      if type(x) == "table" then
        local widget = getmetatable(x) == WMETA
        for k, v in pairs(x) do
          if widget and (MOCKFIELD[k] or alone and k == "octoJob") then
            if k == "scripts" then for n, fn in pairs(v) do Go(n, fn) end end
          else bytes = bytes + 40 Go("key", k) Go(k, v) end
        end
      else
        for i = 1, 255 do local n, u = debug.getupvalue(x, i) if not n then break end bytes = bytes + 8 Go("^" .. n, u) end
      end
      local r = sum[path] or { 0, 0 }
      sum[path] = r
      r[1], r[2] = r[1] + bytes, r[2] + 1
    end
    local list = {}
    for p, r in pairs(sum) do table.insert(list, { p, r[1], r[2] }) end
    table.sort(list, function(a, b) return a[2] > b[2] end)
    for i = 1, math.min(70, table.getn(list)) do print(string.format("MEMWALK-IN %7.0f KB %7d  %s", list[i][2] / 1024, list[i][3], list[i][1])) end
  end
end
