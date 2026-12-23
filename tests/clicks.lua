-- pfUI Octo: click casting belongs to the character (23 Dec 2026, user: "click casting rules change on profiles switch
-- they should be the same"), run by tests\run.lua.
local ok = octo_ok
local L, S = pfUI.layouts, pfUI.layouts and pfUI.layouts.Store()
if not (L and L.KeepClicks and L.FindClicks) then ok(false, "click casting kept per character") return end
local u = pfUI_config.unitframes
local function Copy(v) return L.Copy(v) end
local keep, keepS = Copy(u), Copy(S)
u.clickcast_shift, u.clickcast2_alt, u.raid.clickcast = "Flash Heal(Rank 7)", "Heal(Rank 2)", "1"
local cfg = L.CfgCopy()
ok(cfg.unitframes and cfg.unitframes.clickcast_shift == nil and cfg.unitframes.raid.clickcast == nil and cfg.unitframes.raid.width == u.raid.width,
  "a saved layout leaves click casting out, and keeps the rest of the frames")
ok(u.clickcast_shift == "Flash Heal(Rank 7)" and u.raid.clickcast == "1", "saving takes nothing away")
-- an old layout with other rules
cfg.unitframes.clickcast_shift, cfg.unitframes.clickcast2_alt, cfg.unitframes.raid.clickcast, cfg.unitframes.raid.width = "Smite", "", "0", "77"
L.ApplyCfg(cfg)
u = pfUI_config.unitframes
ok(u.clickcast_shift == "Flash Heal(Rank 7)" and u.clickcast2_alt == "Heal(Rank 2)" and u.raid.clickcast == "1", "a switch into an older layout keeps your rules")
ok(u.raid.width == "77", "and still brings its sizes")
-- rules only an older layout has: taken over once
for k in pairs(u) do if string.find(k, "^clickcast") then u[k] = "" end end
u.clickcast, u.clickcast2, u.raid.clickcast = "target", "menu", "0"
ok(not L.HasClicks(u), "target and menu are no rules of your own")
local old = L.CfgCopy()
old.unitframes.clickcast_alt, old.unitframes.raid.clickcast = "Renew(Rank 4)", "1"
S.saved.OldHealer = { cfg = old }
table.insert(S.list, "OldHealer")
S.clicks = nil
ok(L.FindClicks() == "OldHealer" and u.clickcast_alt == "Renew(Rank 4)" and u.raid.clickcast == "1", "rules only an older layout has come over")
u.clickcast_alt = ""
ok(not L.FindClicks() and u.clickcast_alt == "", "once: a rule you take away stays away")
-- (in place: the frames hold on to their own part)
local function Back(t, was)
  for k in pairs(t) do if was[k] == nil then t[k] = nil end end
  for k, v in pairs(was) do if type(v) == "table" and type(t[k]) == "table" then Back(t[k], v) else t[k] = v end end
end
Back(u, keep)
for k in pairs(S) do if keepS[k] == nil then S[k] = nil end end
for k, v in pairs(keepS) do S[k] = v end
