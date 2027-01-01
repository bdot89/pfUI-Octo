-- part of tools\BigWigsTexts.pl: loads every file of BigWigs with stand-ins and writes each name, description and choice its
-- options would show. BWT_DIR\list.txt -> BWT_DIR\all.tsv (kind, file, English)
local BWD = os.getenv("BWT_DIR")
local out, seen, errs = {}, {}, {}
local function Put(kind, s, f)
  if type(s) ~= "string" then return end
  if not string.find(s, "%a%a") or seen[s] then return end
  seen[s] = true
  table.insert(out, { kind, s, f })
end
local function Lim(fn, ...)
  debug.sethook(function() error("too long") end, "", 3000000)
  local r = { pcall(fn, ...) }
  debug.sethook()
  return unpack(r)
end
local any
any = setmetatable({}, { __index = function() return any end, __call = function() return any end, __concat = function(a, b) return (type(a)=="string" and a or "?") .. (type(b)=="string" and b or "?") end,
  __lt = function() return false end, __le = function() return true end, __add = function() return 1 end, __sub = function() return 1 end, __mul = function() return 1 end, __div = function() return 1 end, __unm = function() return 1 end })
local locales = {}
local function Locale(name)
  name = tostring(name)
  if locales[name] then return locales[name] end
  local tr = {}
  local L = {}
  setmetatable(L, { __index = function(_, k) return tr[k] or k end })
  rawset(L, "_tr", tr)
  local function Reg(_, loc, fn) if loc == "enUS" then local ok, t = pcall(fn) if ok and type(t) == "table" then for k, v in pairs(t) do tr[k] = v == true and k or v end end end end
  rawset(L, "RegisterTranslations", Reg) rawset(L, "HasTranslation", function(_, k) return tr[k] ~= nil end)
  rawset(L, "GetTranslation", function(_, k) return tr[k] or k end)
  locales[name] = L
  return L
end
local function Names() -- Babble
  return setmetatable({}, { __index = function(_, k) if k == "HasTranslation" or k == "HasReverseTranslation" then return function() return true end end if k == "GetReverseTranslation" or k == "GetTranslation" then return function(_, x) return x end end return k end })
end
local mods = {}
local function Module(name)
  local m = { _name = name, db = { profile = {} } }
  mods[name] = m
  return setmetatable(m, { __index = function(_, k) if k == "consoleOptions" or k == "toggleoptions" or k == "consoleCmd" or k == "external" then return nil end if k == "translatedName" then return name end return function() return any end end })
end
AceLibrary = function(n)
  if string.find(n, "AceLocale") then return { new = function(_, x) return Locale(x) end } end
  if string.find(n, "Babble") then return Names() end
  return any
end
local BigWigs = setmetatable({ }, { __index = function(_, k) return function() return any end end })
BigWigs.NewModule = function(_, n) local m = Module(n) return m end
BigWigs.ModuleDeclaration = function(_, boss, zone) return Module(boss), Locale("BigWigs" .. boss) end
_G.BigWigs = BigWigs
local G = _G
local FILE
local function Str(v, h) if type(v) == "function" then local ok, r = Lim(v) v = ok and r or nil end return v end
local function Walk(n, path)
  if type(n) ~= "table" or n == any then return end
  Put("name", Str(n.name), path) Put("desc", Str(n.desc), path) Put("usage", n.usage, path)
  if type(n.validate) == "table" and n.validate ~= any then
    if table.getn(n.validate) > 0 then for _, v in ipairs(n.validate) do Put("list", v, path) end
    else for _, v in pairs(n.validate) do Put("list", v, path) end end
  end
  if type(n.args) == "table" and n.args ~= any then for _, a in pairs(n.args) do Walk(a, path) end end
end
local env = setmetatable({ L = nil }, { __index = function(t, k) local v = rawget(G, k) if v ~= nil then return v end return any end, __newindex = function(t, k, v) rawset(t, k, v) end })
local n = 0
local list = io.open(BWD .. "/list.txt")
for f in list:lines() do
  f = string.gsub(f, "%s+$", "")
  FILE = f
  local fn, e = loadfile(f)
  if not fn then table.insert(errs, f .. " LOAD " .. tostring(e))
  else
    n = n + 1
    setfenv(fn, env)
    local ok, err = Lim(fn)
    if not ok then table.insert(errs, f .. ": " .. tostring(err)) end
  end
  for name, m in pairs(mods) do
    if rawget(m, "OnInitialize") and not rawget(m, "consoleOptions") then Lim(m.OnInitialize, m) end
    local raid = string.find(f, "/Raids/") or string.find(f, "/Battlegrounds/")
    local tag = (raid and "R " or "P ") .. string.gsub(f, "^.*/BigWigs/", "")
    local co = rawget(m, "consoleOptions")
    if co then Walk(co, tag) end
    if raid and locales["BigWigs" .. name] then
      Put("boss", name, tag)
      local tr = rawget(locales["BigWigs" .. name], "_tr")
      for k, v in pairs(tr) do if type(k) == "string" and type(v) == "string" and (string.find(k, "_name$") or string.find(k, "_desc$")) then Put(string.find(k, "_name$") and "name" or "desc", v, tag) end
        if type(k) == "string" and string.find(k, "_validate$") and type(v) == "table" then for _, x in pairs(v) do Put("list", x, tag) end end end
    end
  end
  mods = {}
end
local o = io.open(BWD .. "/all.tsv", "w")
for _, e in ipairs(out) do o:write(e[1], "\t", e[3] or "", "\t", (string.gsub(string.gsub(e[2], "\\", "\\\\"), "\n", "\\n")), "\n") end
o:close()
-- (the few that need more of the game than the stand-ins: the script reads their texts as written)
o = io.open(BWD .. "/errs.txt", "w")
for _, e in ipairs(errs) do o:write((string.gsub(e, "%.lua.*$", ".lua")), "\n") end
o:close()
