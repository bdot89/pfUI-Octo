-- pfUI Octo (20 Dec 2026): the smaller save file (octo-layouts.lua L.Pack / L.Cfg / L.PutCfg) and only the language in
-- use compiled (pfUI.lua pfUI_LangFile / pfUI.LoadLanguage). Run by tests\run.lua.
local ok = octo_ok
local L = pfUI.layouts
ok(L and L.Pack and L.Cfg and L.PutCfg, "layouts are kept as differences")
if not (L and L.Pack) then return end
local function Copy(t) if type(t) ~= "table" then return t end local o = {} for k, v in pairs(t) do o[k] = Copy(v) end return o end
local a = { global = { x = "1", y = "2" }, list = { "a", "b", "c" }, only = { deep = { "q" } }, flat = "1", empty = {}, was = "text" }
local b = { global = { x = "1", y = "9", z = { "new" } }, list = { "a" }, flat = "2", empty = { k = "1" }, was = { t = "1" }, extra = {} }
local c = Copy(a) c.only = {} c.empty = "0" c.global = "none"
local s = { current = "A", list = { "A", "B", "C" }, saved = { A = { cfg = Copy(a), gear = "g" }, B = { cfg = Copy(b) }, C = { cfg = Copy(c) }, D = { pos = {} } } }
L.Pack(s)
ok(s.base and not s.saved.A.cfg and s.saved.A.d and not s.saved.B.cfg and s.saved.A.gear == "g", "old full copies are packed")
ok(L.Same(L.Cfg(s, s.saved.A), a) and L.Same(L.Cfg(s, s.saved.B), b) and L.Same(L.Cfg(s, s.saved.C), c), "and read back exactly: changed, new, emptied and missing settings")
ok(L.Cfg(s, s.saved.D) == nil, "a layout saved without settings stays without")
local s2 = Copy(s)
L.Pack(s2)
ok(L.Same(s, s2), "packing twice changes nothing")
L.Cfg(s, s.saved.B).global.y = "touched"
ok(L.Same(L.Cfg(s, s.saved.B), b) and L.Same(L.Cfg(s, s.saved.A), a), "a copy read back can be changed without touching the save")
local drift = L.DRIFT
L.DRIFT = 2
local far = Copy(b) far.p1, far.p2, far.p3 = "1", "2", "3"
L.PutCfg(s, s.saved.B, far)
ok(L.Same(s.base, far) and L.Same(L.Cfg(s, s.saved.A), a) and L.Same(L.Cfg(s, s.saved.B), far) and L.Same(L.Cfg(s, s.saved.C), c), "far from the shared copy: a new one is taken, every layout stays the same")
L.DRIFT = drift

-- languages: the text waits, and only the asked one runs
local was = pfUI_translation.ruRU
pfUI_LangFile("xxXX", "text", "pfUI_translation.xxXX = { hi = 'da' }")
pfUI_LangFile("yyYY", "text", "pfUI_translation.yyYY = { hi = 'ne' }")
ok(pfUI_translation.xxXX == nil, "a language file is not run while the game loads")
pfUI.LoadLanguage("xxXX")
ok(pfUI_translation.xxXX and pfUI_translation.xxXX.hi == "da" and pfUI_translation.yyYY == nil, "only the language in use is run")
pfUI.LoadLanguage("yyYY")
ok(pfUI_translation.yyYY == nil, "the others are let go")
pfUI_translation.xxXX = nil

-- PFUI_REALSAVE=<a COPY of SavedVariables\pfUI.lua>;<a character's>: every layout before = after, and the sizes
local real = os.getenv("PFUI_REALSAVE")
if real then
  local function Size(t)
    local n = 0
    for k, v in pairs(t) do n = n + string.len(tostring(k)) + 10 + (type(v) == "table" and Size(v) or string.len(tostring(v))) end
    return n
  end
  for path in string.gfind(real, "[^;]+") do
    local env, fn = {}, loadfile(path)
    setfenv(fn, env) fn()
    local stores = {}
    for n, p in pairs(env.pfUI_profiles or {}) do if type(p) == "table" and p.layouts then stores["profile " .. n] = p end end
    if env.pfUI_config and env.pfUI_config.layouts then stores["character"] = env.pfUI_config end
    for n, p in pairs(stores) do
      local full, before, cnt = Copy(p.layouts), Size(p), 0
      local t = os.clock()
      L.Pack(p.layouts)
      t = os.clock() - t
      for name, sv in pairs(full.saved or {}) do
        if sv.cfg then cnt = cnt + 1 ok(p.layouts.saved[name].d and L.Same(sv.cfg, L.Cfg(p.layouts, p.layouts.saved[name])), "real save: " .. n .. " / " .. name) end
      end
      print(string.format("REALSAVE %-22s %d layouts  %5.0f -> %4.0f KB  (%.0f ms once)", n, cnt, before / 1024, Size(p) / 1024, t * 1000))
    end
  end
end
