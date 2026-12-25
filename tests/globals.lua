-- (25 Dec 2026, Antimuggles: "attempt to index global 'record'" in every frame) a local's name used outside its function is a global nobody
-- sets. This reads the compiled code of every file the game loads and lists each such name. LuaJIT (the test host) only.
--   ..\DmorphOcto\tools\LuaHost\bin\LuaHost.exe tests\globals.lua
local ju = require("jit.util")
local KNOWN = {}
-- Lua's and the 1.12 client's own
for n in string.gfind and string.gfind([[abs atan2 ceil cos date debugprofilestop debugstack floor format getglobal getn geterrorhandler
  gsub max min mod modf seterrorhandler sin sqrt strchar strfind strlen strlower strsplit strsub strupper time tinsert tremove
  this event keystate arg autoLoot isPfUI aUF sRaidFrames st_timer st_timerMax st_timerRange st_timerRangeMax xpsp3Frame
  mrpButtonIconFrame mrpDisplayTooltip checkversion clamp rgbhex round wipe strvertical libcast libclient libpredict librange libspell
  setglobal libdebuff libtipscan libtooltip libtotem libunitscan]], "%S+") or string.gmatch("", "x") do KNOWN[n] = true end
-- only ever compared or passed on, so nothing breaks (most are the original pfUI's): do not add one that is indexed or called
for _, n in ipairs({ "c", "ca", "cls", "gender", "id", "lastrank", "meta", "nill", "value", "vslot", "y" }) do KNOWN[n] = true end

-- the two instructions "read a global" and "set a global" have other numbers in every LuaJIT: taken from two small functions
local function Op(src, at) return ju.funcbc(loadstring(src), at) % 2^32 % 256 end
local GET, SET = Op("local a = zzz", 1), Op("zzz = nil", 2)
local gets, sets = {}, {}
local function Scan(fn, file)
  local pc = 1
  while true do
    local ins = ju.funcbc(fn, pc)
    if not ins then break end
    ins = ins % 2^32
    local op = ins % 256
    if op == GET or op == SET then
      local name = ju.funck(fn, -math.floor(ins / 65536) - 1)
      if op == SET then sets[name] = true
      elseif not gets[name] then gets[name] = file .. ":" .. (ju.funcinfo(fn, pc).currentline or 0) end
    end
    pc = pc + 1
  end
  local i = -1
  while true do
    local fine, k = pcall(ju.funck, fn, i)
    if not fine or k == nil then break end
    if type(k) == "proto" then Scan(k, file) end
    i = i - 1
  end
end

-- the files the .toc loads, through its .xml files
local files, seen = {}, {}
local function Read(path) local h = io.open(path, "rb") if not h then return nil end local s = h:read("*a") h:close() return s end
local function Take(path)
  path = string.gsub(path, "\\", "/")
  while string.find(path, "[^/]+/%.%./") do path = string.gsub(path, "[^/]+/%.%./", "", 1) end
  if seen[path] then return end
  seen[path] = true
  if string.find(path, "%.lua$") then table.insert(files, path) return end
  local dir = string.gsub(path, "[^/]*$", "")
  for f in string.gmatch(Read(path) or "", 'file%s*=%s*"([^"]+)"') do
    if string.find(string.lower(f), "%.lua$") or string.find(string.lower(f), "%.xml$") then Take(dir .. f) end
  end
end
for line in string.gmatch(Read("UpsiUI.toc"), "[^\r\n]+") do
  if not string.find(line, "^#") and string.find(line, "%S") then Take((string.gsub(line, "%s+$", ""))) end
end
local read, bad = 0, {}
for _, f in ipairs(files) do
  local s = Read(f)
  if s then
    -- (escapes the game's Lua 5.0 takes and LuaJIT does not)
    s = string.gsub(s, "\\(.)", function(c) if string.find(c, "^[abfnrtvxuz\\\"'%d\r\n]$") then return "\\" .. c end return c end)
    local fn, err = loadstring(s, "@" .. f)
    if fn then read = read + 1 Scan(fn, f) else table.insert(bad, tostring(err)) end
  end
end
local lost = {}
for n, where in pairs(gets) do
  if not sets[n] and not KNOWN[n] and rawget(_G, n) == nil and string.find(n, "^[%l_]") and not string.find(n, "^arg%d+$")
    and not string.find(n, "^pf[A-Z]") then table.insert(lost, n .. " (" .. where .. ")") end
end
table.sort(lost)
local fails = 0
local function ok(c, what) if not c then fails = fails + 1 end print((c and "ok   " or "FAIL: ") .. what) end
ok(read > 200 and table.getn(bad) == 0, read .. " files read " .. table.concat(bad, ", "))
ok(table.getn(lost) == 0, "no name is read that nothing sets: " .. (lost[1] and table.concat(lost, ", ") or "none"))
print("2 checks, " .. fails .. " failed")
if fails > 0 then os.exit(1) end
