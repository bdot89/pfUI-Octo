-- saved lists that sleep as text (env/tables.lua, 22 Dec 2026)
local ok = octo_ok
local t = { 1, 2.5, "a;b{c}d%41\"\\\n|cffff0000x|r", { n1 = true, n2 = false, deep = { -0.0123456789012345, 1e15, "" } }, [10] = "ten", ["k;{}%"] = 1797188993, [2.5] = "half" }
local p = pfUI.SleepPack(t)
ok(p and pfUI.Asleep(p), "a list goes to sleep")
local w = pfUI.SleepWake(p)
ok(w[3] == t[3] and w[4].n2 == false and w[4].deep[1] == t[4].deep[1] and w[4].deep[3] == "" and w["k;{}%"] == 1797188993 and w[2.5] == "half", "and wakes exactly as it was")
ok(not string.find(table.concat(p), "[\"\\%c]"), "nothing the saved file has to escape")
ok(pfUI.SleepWake(t) == t and pfUI.SleepWake(nil) == nil, "a list that is awake is handed back untouched")
ok(pfUI.SleepPack({ f = function() end }) == nil and pfUI.SleepPack({ 0 / 0 }) == nil and pfUI.SleepPack(p) == nil, "what cannot be kept exactly is left alone")
local e = pfUI.SleepPack({})
ok(e and next(pfUI.SleepWake(e)) == nil, "an empty list")
-- a profile: saved, asleep, loaded
local keep = pfUI_profiles
pfUI_profiles = { Mine = { chat = { left = { width = "380" } } }, Slim = { a = "1" } }
pfUI.SleepAll()
ok(pfUI.Asleep(pfUI_profiles.Mine) and not pfUI.Asleep(pfUI_profiles.Slim), "your own profile sleeps, UpsiUI's own stay")
ok(pfUI.Profile("Mine").chat.left.width == "380" and pfUI.Profile("none") == nil, "and is whole when it is loaded")
pfUI_profiles = keep
-- gathering spots
local GF = pfUI.gather
if GF and GF.ZoneOf then
  local was = pfUI_cache.gathernodes
  local z = { nodes = {}, samples = {} }
  for i = 1, 30 do z.nodes[i] = { "Peacebloom", "Herbalism", i * 30, i } end
  pfUI_cache.gathernodes = { ["1:5"] = z }
  local n0, z0 = GF.Count()
  pfUI.SleepAll()
  ok(pfUI.Asleep(pfUI_cache.gathernodes["1:5"]), "a zone's spots sleep")
  local n1, z1 = GF.Count()
  ok(n0 == 30 and n1 == n0 and z1 == z0 and pfUI.Asleep(pfUI_cache.gathernodes["1:5"]), "counted without waking them")
  ok(GF.Remember("1:5", "Peacebloom", "Herbalism", 30, 1) == false and table.getn(GF.ZoneOf("1:5").nodes) == 30, "woken when you are there, none twice")
  pfUI_cache.gathernodes = was
end
