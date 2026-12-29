-- UpsiUI: ShaguScan never forgets a unit (28 Dec 2026, Keenhoof's raid log), modules\addoncompat.lua. Run by tests\run.lua.
local ok = octo_ok
local SS = pfUI.shaguscanfix
ok(SS and SS.Sweep and SS.Hook, "ShaguScan fix loaded")
if not SS then return end
local keep = {}
for _, k in ipairs({ "ShaguScan", "UnitExists", "GetTime" }) do keep[k] = rawget(_G, k) end
local since, frame = SS.since, SS.frame
SS.since, SS.frame = {}, nil
local now, there = 1000, { near = true, back = true, far = true }
_G.GetTime = function() return now end
_G.UnitExists = function(u) return there[u] and 1 or nil, there[u] and u or nil end
_G.ShaguScan = false -- (nil: the test host makes a stand-in)
SS.Hook()
SS.Sweep()
ok(SS.frame == nil, "without ShaguScan nothing runs")
_G.ShaguScan = { disabled = true }
SS.Hook()
ok(SS.frame == nil, "nor when it switched itself off")
local guids = { near = 1, back = 1, far = 1 }
_G.ShaguScan = { core = { guids = guids } }
SS.Hook()
ok(SS.frame and SS.frame.octoJob and SS.frame.octoJob.secs == SS.EVERY, "with it: a look every " .. SS.EVERY .. " s")
there.back, there.far = nil, nil
SS.Sweep()
ok(guids.back and guids.far, "a unit just out of sight stays")
now = now + SS.GONE - 10
there.back = true
SS.Sweep()
there.back = nil
now = now + 10
SS.Sweep()
ok(guids.near and guids.back and not guids.far, "gone for good is out; one that came back starts anew")
ok(SS.since.far == nil and SS.since.back, "and nothing of it is kept")
if SS.frame then pfUI.api.libclient.Stop(SS.frame) end
SS.since, SS.frame = since, frame
for _, k in ipairs({ "ShaguScan", "UnitExists", "GetTime" }) do rawset(_G, k, keep[k]) end
