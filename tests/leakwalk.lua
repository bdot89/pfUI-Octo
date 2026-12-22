-- PFUI_FRAMEPROF=leak (22 Dec 2026, user: "FIND ANY OTHER LEAKS"): a long evening in a few seconds. Fight after fight with
-- a new enemy each 10 seconds, new people, new chatters, new loot; then every table the add-on can reach is counted, a
-- few times over. A table that is bigger at every count, by as much as at the one before, only ever grows: a leak.
-- Uses raidprof.lua's pretend fight (octo_mix). PFUI_LEAK_MINUTES: play between two counts (4).
local MIX = octo_mix
local MIN = tonumber(os.getenv("PFUI_LEAK_MINUTES")) or 4
local ROUNDS, FPS = 5, 5
local WMETA = getmetatable(Mock.frames[1])
local SKIP = { _parent = true, _kids = true, points = true, events = true, lines = true }

local bytes
local function Count()
  bytes = {}
  collectgarbage("collect") collectgarbage("collect")
  local seen, out = {}, {}
  for _, v in ipairs({ _G, Mock, string, table, math, os, io, debug, coroutine, package, octo_mix, octo_known or {} }) do seen[v] = true end
  local queue, path, n, i = {}, {}, 0, 1
  local function Push(v, p)
    local t = type(v)
    if (t == "table" or t == "function") and not seen[v] then seen[v] = true n = n + 1 queue[n], path[n] = v, p end
  end
  Push(pfUI, "pfUI")
  for _, k in ipairs({ "pfUI_config", "pfUI_cache", "pfUI_init", "pfUI_playerDB", "OctoRankDB", "WhoDidIt" }) do Push(rawget(_G, k), k) end
  for idx, f in ipairs(Mock.frames) do
    local what = type(f.name) == "string" and f.name or nil
    if not what then
      local fn = f.scripts.OnUpdate or f.scripts.OnEvent
      what = fn and string.gsub(debug.getinfo(fn, "S").short_src, "^.*/", "") .. ":" .. debug.getinfo(fn, "S").linedefined or "frame"
    end
    Push(f, what)
    if f.scripts then for _, fn in pairs(f.scripts) do Push(fn, what) end end
  end
  for k, v in pairs(_G) do if k ~= "octo_mix" then Push(v, "_G." .. tostring(k)) end end
  while i <= n do
    local v, p = queue[i], path[i]
    if type(v) == "table" then
      local c = 0
      local widget = getmetatable(v) == WMETA
      for k, x in pairs(v) do
        c = c + 1
        if not (widget and SKIP[k]) then
          Push(x, string.len(p) < 110 and (p .. "." .. tostring(k)) or p)
          Push(k, p .. ".<key>")
        end
      end
      out[v] = { p = p, c = c }
      -- (what it weighs, added up by the first two names of its path)
      local _, _, top = string.find(p, "^([^%.]+%.?[^%.]*%.?[^%.]*)")
      top = string.gsub(top or p, "%d+", "#")
      bytes[top] = (bytes[top] or 0) + 40 + 40 * c
    else
      local info = debug.getinfo(v, "S")
      local at = string.gsub(info.short_src or "", "^.*/", "")
      for u = 1, 255 do
        local name, x = debug.getupvalue(v, u)
        if not name then break end
        Push(x, at .. ">" .. name)
      end
      local ok, env = pcall(getfenv, v)
      if ok then Push(env, "env") end
    end
    i = i + 1
  end
  return out, collectgarbage("count"), n
end

local nth = 0
local function Letters(i) local s = "" repeat s = string.char(97 + math.mod(i, 26)) .. s i = math.floor(i / 26) until i == 0 return s end
local fight, boss, guid, folk = 0
local function NewFight()
  if guid then
    Mock.units[guid] = nil
    local function Fighting(v) Mock.units.player.combat = v for i = 1, 40 do Mock.units["raid" .. i].combat = v end end
    Fighting(false)
    pcall(Mock.Fire, "PLAYER_REGEN_ENABLED")
    for _ = 1, 24 do
      Mock.now, Mock.clock = Mock.now + .5, Mock.clock + .5
      for _, f in ipairs(Mock.frames) do
        if f.scripts.OnUpdate and f:IsVisible() then pcall(Mock.Run, f, "OnUpdate", .5) end
      end
    end
    Fighting(true)
  end
  fight = fight + 1
  boss, guid, folk = "Mob" .. Letters(fight), string.format("0xF1300%011X", 100000 + fight), Letters(math.floor(fight / 6))
  Mock.Enemy(guid, boss, "WARRIOR", 5, 5, { npc = true, combat = true, level = 60, hp = 90 })
  Mock.target = guid
  Mock.units.mouseover = Mock.Enemy("0x00000000" .. string.format("%08X", 5000 + fight), "Passer" .. Letters(fight), "MAGE", 5, 5, {})
  for i = 1, 40 do Mock.units["raid" .. i .. "target"] = Mock.units[guid] Mock.units["raid" .. i].name = "Raider" .. Letters(i) .. folk end
  pcall(Mock.Fire, "RAID_ROSTER_UPDATE")
  pcall(Mock.Fire, "PLAYER_TARGET_CHANGED")
  pcall(Mock.Fire, "PLAYER_REGEN_DISABLED")
  pcall(Mock.Fire, "UPDATE_MOUSEOVER_UNIT")
  pcall(Mock.Fire, "NAME_PLATE_UNIT_ADDED", guid)
  pcall(Mock.Fire, "CHAT_MSG_SAY", "hello " .. fight, "Talker" .. Letters(fight))
  pcall(Mock.Fire, "CHAT_MSG_CHANNEL", "LFM number " .. fight, "Seller" .. Letters(fight), "", "4. LookingForGroup", "", "", 0, 4, "LookingForGroup")
  pcall(Mock.Fire, "CHAT_MSG_WHISPER", "psst " .. fight, "Friend" .. Letters(fight))
  pcall(Mock.Fire, "CHAT_MSG_LOOT", "You receive loot: |cffffffff|Hitem:" .. (2000 + fight) .. ":0:0:0|h[Thing " .. fight .. "]|h|r.")
  pcall(Mock.Fire, "CHAT_MSG_COMBAT_HOSTILE_DEATH", boss .. " dies.")
end
local function Fix(v)
  if type(v) ~= "string" then return v end
  if string.find(v, "^0xF13") then return guid end
  return (string.gsub(string.gsub(v, "Onyxia", boss), "(Raider%a+)", "%1"))
end
local due, count = {}, 0
for m = 1, table.getn(MIX) do due[m] = 0 end
local function Play(secs)
  for fr = 1, secs * FPS do
    if math.mod(fr, 10 * FPS) == 1 then NewFight() end
    Mock.now, Mock.clock = Mock.now + 1 / FPS, Mock.clock + 1 / FPS
    for m, e in ipairs(MIX) do
      -- (a tenth of the fight's events: names and enemies matter here, not the crowd)
      due[m] = due[m] + e[1] / FPS / 10
      while due[m] >= 1 do
        due[m] = due[m] - 1
        count = count + 1
        local a1, a2, a3, a4, a5 = e[3](count)
        pcall(Mock.Fire, e[2], Fix(a1), Fix(a2), Fix(a3), Fix(a4), a5)
      end
    end
    for _, f in ipairs(Mock.frames) do
      if f.scripts.OnUpdate and f:IsVisible() then pcall(Mock.Run, f, "OnUpdate", 1 / FPS) end
    end
  end
end
Play(60)
local snaps, kbs, weigh = {}, {}, {}
for r = 1, ROUNDS do
  if r > 1 then Play(MIN * 60) end
  local n
  snaps[r], kbs[r], n = Count()
  weigh[r] = bytes
  print(string.format("LEAK count %d: %.0f KB kept, %d tables and functions, %d fights, %d frames", r, kbs[r], n, fight, table.getn(Mock.frames)))
end
-- (what the pretend game itself keeps, so it is not taken for the add-on's)
do
  local size = {}
  local function Weigh(v, seen, deep)
    if type(v) == "string" then return string.len(v) + 24 end
    if type(v) ~= "table" or seen[v] or deep > 6 then return 0 end
    seen[v] = true
    local n = 40
    for k, x in pairs(v) do n = n + 40 + Weigh(x, seen, deep + 1) end
    return n
  end
  for _, f in ipairs(Mock.frames) do
    for k in pairs(SKIP) do if type(rawget(f, k)) == "table" and k ~= "_parent" then size[k] = (size[k] or 0) + Weigh(rawget(f, k), { [f] = true }, 5) end end
  end
  for k, v in pairs(Mock) do if type(v) == "table" and k ~= "frames" and k ~= "units" then size["Mock." .. k] = Weigh(v, {}, 0) end end
  for k, v in pairs(size) do if v > 500000 then print(string.format("LEAK (pretend game) %8.0f KB  %s", v / 1024, k)) end end
  print("LEAK (pretend game) frames made: " .. table.getn(Mock.frames))
end
local heavy = {}
for k, v in pairs(weigh[ROUNDS]) do
  local mid = weigh[math.floor(ROUNDS / 2) + 1][k] or 0
  if v - mid > 2048 then table.insert(heavy, { k = k, a = weigh[1][k] or 0, m = mid, b = v }) end
end
table.sort(heavy, function(a, b) return a.b - a.m > b.b - b.m end)
for i = 1, math.min(25, table.getn(heavy)) do
  local h = heavy[i]
  print(string.format("LEAK KB %7.1f -> %7.1f -> %7.1f  %s", h.a / 1024, h.m / 1024, h.b / 1024, h.k))
end
local bad = {}
for t, last in pairs(snaps[ROUNDS]) do
  local grew, first = true, snaps[1][t]
  local step = {}
  for r = 2, ROUNDS do
    local a, b = snaps[r - 1][t], snaps[r][t]
    if not (a and b and b.c > a.c) then grew = false break end
    step[r - 1] = b.c - a.c
  end
  if grew then table.insert(bad, { p = last.p, from = first.c, to = last.c, step = step }) end
end
table.sort(bad, function(a, b) return a.to - a.from > b.to - b.from end)
print("LEAK tables that only ever grew: " .. table.getn(bad))
for i = 1, math.min(60, table.getn(bad)) do
  local b = bad[i]
  print(string.format("LEAK %6d -> %6d  (+%s)  %s", b.from, b.to, table.concat(b.step, " +"), b.p))
end
