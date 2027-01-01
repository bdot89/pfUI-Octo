-- pfUI Octo: the BigWigs pages (modules/bigwigs-options.lua) drawn from a BigWigs-shaped options tree, run by tests\run.lua
local ok = octo_ok
local O = pfUI.octoui and pfUI.octoui.Options
ok(O and O.BUILD and O.BUILD.bigwigs and O.BUILD.bigwigsboss and O.BUILD.bigwigsextra, "BigWigs pages registered")
if not (O and O.BUILD and O.BUILD.bigwigs) then return end

-- without BigWigs: the pages still build
for _, k in ipairs({ "bigwigs", "bigwigsboss", "bigwigsextra" }) do
  O.pages[k] = nil
  local fine = pcall(O.Page, O, k)
  ok(fine, "the " .. k .. " page builds without BigWigs")
end

-- a small BigWigs: Ace2-style tree with method-name and function get / set, a hidden entry and a passValue
local keepBW, keepAce = rawget(_G, "BigWigs"), rawget(_G, "AceLibrary")
local db = { r = .9, names = "Bob", scale = 1, texture = "BantoBar", sound = true, boss = true }
local Bars = { db = db }
function Bars:GetOpt(key) return self.db[key] end
function Bars:SetOpt(key, v) self.db[key] = v end
local loaded = 0
local BigWigs = { cmdtable = { type = "group", args = {
  boss = { type = "group", order = 1, name = "Bosses", args = {
    mc = { type = "group", name = "Molten Core", args = {
      rag = { type = "group", name = "Ragnaros", args = {
        boss = { type = "toggle", name = "Boss warnings", get = function() return db.boss end, set = function(v) db.boss = v end },
      } },
      loadmodules = { type = "execute", name = "Load modules", func = function() loaded = loaded + 1 end },
    } },
  } },
  plugin = { type = "group", order = 2, name = "Plugins", args = {
    bars = { type = "group", name = "Bars", handler = Bars, args = {
      scale = { type = "range", name = "Bar scale", min = .5, max = 2, step = .1, get = "GetOpt", set = "SetOpt", passValue = "scale" },
      texture = { type = "text", name = "Bar texture", validate = { "BantoBar", "Smooth" }, get = "GetOpt", set = "SetOpt", passValue = "texture" },
      title = { type = "header", name = "Colours", order = 1 },
      gap = { type = "header", name = " ", order = 2 },
      tint = { type = "color", name = "Bar colour", hasAlpha = true, get = function() return db.r, .5, .25, .8 end, set = function(r, g, b, a) db.r, db.a = r, a end },
      tint4 = { type = "color", name = "Color 4", hidden = function() return true end, get = function() return 1, 1, 1 end, set = function() end },
      tint5 = { type = "color", name = "Secret colour", hidden = true, get = function() return 1, 1, 1 end, set = function() end },
      names = { type = "text", name = "Ignore list", usage = "player1, player2", get = function() return db.names end, set = function(v) db.names = v end },
      order = { type = "text", name = "Global", usage = "<seconds> <bar text>", get = false, set = function(v) db.timer = v end },
      secret = { type = "toggle", name = "Hidden thing", hidden = true, get = function() return true end, set = function() end },
    } },
    sounds = { type = "group", name = "Sounds", args = {
      sound = { type = "toggle", name = "Play sounds", get = function() return db.sound end, set = function(v) db.sound = v end },
    } },
  } },
  extra = { type = "group", order = 3, name = "Extras", args = {} },
  test = { type = "execute", name = "Test", order = 6, func = function() end },
} } }
_G.BigWigs = BigWigs
_G.AceLibrary = function() error("no lib in the test") end

local function Labels(key)
  O.pages[key] = nil
  local fine, err = pcall(O.Page, O, key)
  ok(fine, "the " .. key .. " page builds from BigWigs' tree" .. (fine and "" or (": " .. tostring(err))))
  local seen = {}
  local p = O.pages[key]
  for _, e in ipairs(pfUI.octoui.W.index) do if e.page == p and e.label then seen[e.label] = e end end
  return seen, p
end

local seen = Labels("bigwigs")
ok(seen["Bar scale"] and seen["Bar texture"] and seen["Play sounds"], "every plugin setting shows (slider, list, switch)")
ok(not seen["Hidden thing"], "hidden settings stay hidden")
-- (1 Jan 2027, user: "Big wigs also needs implementing") colours and typed settings
ok(seen["Bar colour"] and seen["Color 4"] and not seen["Secret colour"], "BigWigs' colours show, one for good hidden does not")
ok(seen["Ignore list"] and seen["Global"], "typed settings show")
if pfUI.bigwigs.Colour then
  local r, g, b, a = pfUI.bigwigs.Colour(BigWigs.cmdtable.args.plugin.args.bars.args.tint.get)
  ok(r == .9 and g == .5 and b == .25 and a == .8, "a colour is read with all four numbers")
  pfUI.bigwigs.Colour(BigWigs.cmdtable.args.plugin.args.bars.args.tint.set, nil, nil, .1, .2, .3, .4)
  ok(db.r == .1 and db.a == .4, "and written")
end

seen = Labels("bigwigsboss")
ok(seen["Boss warnings"], "a raid's boss settings show")

-- profiles: each one runs on a BigWigs with plugins and module switches, and is remembered
local active = { Threat = false, Bars = true }
function BigWigs:HasModule(n) return active[n] ~= nil end
function BigWigs:IsModuleActive(n) return active[n] end
function BigWigs:ToggleModuleActive(n, on) active[n] = on end
function BigWigs:IsActive() return true end
function BigWigs:Print() end
local healed = false
function BigWigs:OptimizeHealerProfile() healed = true end
_G.BigWigsBars = { db = { profile = { scale = 1 } }, defaultDB = { scale = 1, texture = "BantoBar" } }
_G.BigWigsWarningSign = { db = { profile = {} }, defaultDB = { scale = .8 } }
local BWm = pfUI.bigwigs
ok(BWm.PROFILES and table.getn(BWm.PROFILES) >= 6, "six BigWigs profiles")
for _, pr in ipairs(BWm.PROFILES) do
  ok(pr.tip and string.len(pr.tip) > 40, "the " .. pr.label .. " profile explains itself on hover")
  BWm.Apply(pr.key)
  ok(pfUI_config.bigwigs.profile == pr.key, "the " .. pr.label .. " profile applies")
end
ok(healed, "Healer runs BigWigs' own healer set-up")
BWm.Apply("tank")
ok(_G.BigWigsBars.db.profile.emphasizeFlash == true and active.Threat == true, "Tank: flashing urgent bars and threat on")
BWm.Apply("quiet")
ok(_G.BigWigsBars.db.profile.emphasizeFlash == false and active.Threat == false, "Quiet: no flashes, extras off")
BWm.Apply("default")
ok(_G.BigWigsBars.db.profile.scale == 1 and _G.BigWigsBars.db.profile.emphasizeFlash == nil, "Default puts BigWigs' own values back")
_G.BigWigsBars, _G.BigWigsWarningSign = nil, nil
pfUI_config.bigwigs.profile = ""

-- (5 Dec 2026, user: "make sure all of these work ... bring up the UI they need in test") the raid tools: BigWigs
-- on standby (as outside a raid), plugins shaped like Hapto's BigWigs 2.0.7; every switch flips the plugin's own
-- setting, every Test wakes BigWigs and calls the plugin's own window / bar / circle, the chat says what happened
do
  local calls = {}
  local function Hit(name) calls[name] = (calls[name] or 0) + 1 end
  local standby = true
  function BigWigs:IsActive() return not standby end
  function BigWigs:ToggleActive(on) standby = not on Hit("wake") end
  local function Plug(g, profile, extra)
    local m = { db = { profile = profile } }
    for k, v in pairs(extra or {}) do m[k] = v end
    m.TriggerEvent = function(self, ev, a, b, c) Hit(ev) end
    _G[g] = m
    active[g] = true
    return m
  end
  -- (modules are looked up by table too)
  local IsMA = BigWigs.IsModuleActive
  function BigWigs:IsModuleActive(n) if type(n) == "table" then return not standby end return IsMA(self, n) end
  function BigWigs:ToggleModuleActive(n, on) if type(n) ~= "table" then active[n] = on end end
  Plug("BigWigsAreas", { draw = false }, { Draw = function(self, owner, key, who, spec, dur)
    if self.db.profile.draw then Hit("circle") return 1 end end, RemoveDrawn = function() Hit("undraw") end })
  Plug("BigWigsResistCheck", { threshold = 222 }, { QueryResistance = function(self, t) Hit("resist" .. t) end })
  Plug("BigWigsPulltimer", { enable = true }, { BigWigs_Pulltimer = function(self, d, who) Hit("pull" .. d) end,
    BigWigs_StopPulltimer = function() Hit("pullstop") end })
  Plug("BigWigsRaidIcon", { place = true, icon = "skull" }, { icontonumber = { skull = 8, star = 1 } })
  Plug("BigWigsProximity", { disabled = nil }, { OpenProximity = function(self)
    if self.db.profile.disabled then return end Hit("proxopen") end, CloseProximity = function() Hit("proxclose") end })
  Plug("BigWigsRange", {})
  Plug("BigWigsRespawnTimers", { bars = false, messages = false })
  Plug("BigWigsBossRecords", { enable = true, Ragnaros = { 3, 125, 140 } }, { FormatTime = function(self, t) return t .. "s" end })
  Plug("BigWigsWorldMarkers", { place = true, placer = "leader" }, { Test = function() Hit("marker") end,
    CanPlace = function() return true end, PlaceTimed = function() Hit("markerdemo") end })
  Plug("BigWigsTest", {}, { BigWigs_StartTest = function(self) self.testRunning = true Hit("testfight") end,
    BigWigs_StopTest = function(self) self.testRunning = false Hit("testend") end })

  local said = {}
  local keepChat = _G.DEFAULT_CHAT_FRAME
  _G.DEFAULT_CHAT_FRAME = { AddMessage = function(_, t) table.insert(said, tostring(t)) end }
  local function Said(pat) for _, t in ipairs(said) do if string.find(t, pat) then return true end end end
  local keep = {}
  for _, n in ipairs({ "DP_SpawnModel", "DP_ShapeModelPath", "WorldMarker", "ClearWorldMarker", "CanSetWorldMarker",
    "SetRaidTarget", "GetRaidTargetIndex", "GetNumRaidMembers", "GetNumPartyMembers", "GetCVar", "SetCVar" }) do keep[n] = rawget(_G, n) end
  local cvars = { CombatLogRangeCreature = "50" }
  _G.GetCVar = function(n) return cvars[n] or "200" end
  _G.SetCVar = function(n, v) cvars[n] = tostring(v) end
  local mark = 0
  _G.SetRaidTarget = function(u, n) mark = n end
  _G.GetRaidTargetIndex = function() return mark end
  _G.GetNumRaidMembers = function() return 0 end
  _G.GetNumPartyMembers = function() return 0 end
  _G.DP_SpawnModel, _G.DP_ShapeModelPath, _G.WorldMarker, _G.ClearWorldMarker, _G.CanSetWorldMarker = nil, nil, nil, nil, nil

  local T = {}
  for _, t in ipairs(BWm.TOOLS or {}) do T[t.title] = t end
  ok(table.getn(BWm.TOOLS or {}) == 10, "ten raid tools (with the marker bar)")
  for _, t in ipairs(BWm.TOOLS or {}) do
    ok(type(t.test) == "function", t.title .. " has a Test")
    ok(t.icon ~= "INV_Misc_Flag_01", t.title .. ": an icon the 1.12 client has")
  end
  ok(not T["Pull timer"].get and not T["Resist check"].get and not T["Combat log range"].get,
    "Pull timer, Resist check and Combat log range have no switch (BigWigs has none that does anything)")

  -- the switches are the plugins' own settings, and they last (not the standby state)
  local p = _G.BigWigsAreas.db.profile
  T["Raid visuals"].set(true) ok(p.draw == true and T["Raid visuals"].get(), "Raid visuals' switch = Areas draw")
  do
    local gone
    _G.BigWigsAreas.RemoveAll = function() gone = true end
    T["Raid visuals"].set(false) ok(p.draw == false and gone, "Raid visuals off: what is on the ground goes at once")
    T["Raid visuals"].set(true)
  end
  T["Proximity"].set(false) ok(_G.BigWigsProximity.db.profile.disabled == true and not T["Proximity"].get() and calls.proxclose,
    "Proximity off = its disabled setting, window closed")
  T["Proximity"].set(true) ok(_G.BigWigsProximity.db.profile.disabled == nil and T["Proximity"].get(), "Proximity on again")
  T["Respawn timers"].set(true) ok(_G.BigWigsRespawnTimers.db.profile.bars and _G.BigWigsRespawnTimers.db.profile.messages,
    "Respawn timers on = bars and warnings")
  T["Raid icons"].set(false) ok(_G.BigWigsRaidIcon.db.profile.place == false, "Raid icons' switch = place")
  T["Raid icons"].set(true)
  T["World markers"].set(false) ok(_G.BigWigsWorldMarkers.db.profile.place == false, "World markers' switch = place")
  T["World markers"].set(true)
  T["Boss records"].set(false) ok(_G.BigWigsBossRecords.db.profile.enable == false, "Boss records' switch = enable")
  T["Boss records"].set(true)

  -- tests without the DLLs and alone: they say what is missing, nothing breaks
  ok(T["Raid visuals"].need() and T["World markers"].need(), "without DucielPerf both say what they need")
  T["Raid visuals"].test() ok(Said("DucielPerf") and not calls.circle, "Raid visuals Test without the DLL: says DucielPerf")
  T["World markers"].test() ok(Said("DucielPerf") and not calls.marker, "World markers Test without the DLL: says DucielPerf")
  -- with the DLLs
  _G.DP_SpawnModel, _G.DP_ShapeModelPath = function() end, function() end
  _G.WorldMarker, _G.ClearWorldMarker, _G.CanSetWorldMarker = function() end, function() end, function() return 1 end
  p.draw = false
  said = {}
  T["Raid visuals"].test()
  ok(calls.circle == 1 and p.draw == false and Said("orange circle") and Said("off"),
    "Raid visuals Test draws the circle even with the switch off (and says it is off), switch left as it was")
  ok(calls.wake, "a Test wakes BigWigs from standby")
  said = {}
  T["World markers"].test()
  ok(not calls.marker and Said("only work in a group") and T["World markers"].need(),
    "World markers Test alone: explains leader / assist in a group (the user's 'I can't see it')")
  _G.GetNumPartyMembers = function() return 2 end
  T["World markers"].test()
  ok(calls.marker == 1 and not T["World markers"].need(), "World markers Test in a group as leader: places the test marker")
  _G.GetNumPartyMembers = function() return 0 end

  said = {}
  T["Resist check"].test() ok(calls.resist2 == 1 and Said("Resist check window"), "Resist check Test opens its window (fire)")
  T["Pull timer"].test() ok(calls.pull10 == 1 and Said("/pull 10"), "Pull timer Test: a 10 s bar for you, says /pull for the raid")
  T["Raid icons"].test() ok(mark == 8 and Said("skull"), "Raid icons Test puts your icon (skull) on you")
  T["Proximity"].test() ok(calls.proxopen == 1 and Said("Proximity window"), "Proximity Test opens the window")
  _G.BigWigsProximity.db.profile.disabled = true
  T["Proximity"].test() ok(calls.proxopen == 2 and _G.BigWigsProximity.db.profile.disabled == true,
    "Proximity Test opens it even when switched off, setting kept")
  _G.BigWigsProximity.db.profile.disabled = nil
  ok(T["Combat log range"].need(), "Combat log range below 200 shows on the tile")
  T["Combat log range"].test() ok(cvars.CombatLogRangeCreature == "200" and not T["Combat log range"].need(),
    "Combat log range Test sets 200 yards")
  T["Respawn timers"].test() ok(calls.BigWigs_StartBar == 1, "Respawn timers Test starts a respawn bar")
  said = {}
  T["Boss records"].test() ok(Said("Ragnaros") and Said("best 125s") and Said("3 kills"), "Boss records Test lists your records")

  -- the main page's tiles build with the tools (Test buttons, switches)
  O.pages.bigwigs = nil
  local fine, err = pcall(O.Page, O, "bigwigs")
  ok(fine, "the BigWigs page builds with the raid tools" .. (fine and "" or (": " .. tostring(err))))

  -- the demo runs them: pull bar on trash, BigWigs' test fight on the boss, a respawn bar after trash, all stopped after
  calls = {}
  standby = true
  BWm.Demo("trash", "raid")
  ok(calls.pull3 == 1 and calls.resist2 == 1, "demo trash: a 3 s pull bar and the resist window once")
  BWm.Demo("ended", "raid", "Molten Giant")
  ok(calls.BigWigs_StartBar == 1, "demo after trash: a respawn bar")
  BWm.Demo("rest", "raid")
  BWm.Demo("boss", "raid", "Lucifron")
  ok(calls.testfight == 1, "demo boss: BigWigs' own test fight (bars, messages, warning sign, proximity)")
  said = {}
  BWm.Demo("ended", "raid", "Lucifron")
  ok(calls.testend == 1 and Said("Lucifron") and Said("not saved"), "demo kill: test fight stopped, a boss time (not saved)")
  BWm.Demo("trash", "pvp")
  ok(calls.pull3 == 1, "the PvP demo leaves BigWigs alone")
  BWm.DemoStop()
  ok(calls.pullstop and calls.proxclose and standby, "demo stop: bars, proximity cleaned up, BigWigs back on standby")

  for n, v in pairs(keep) do _G[n] = v end
  _G.DEFAULT_CHAT_FRAME = keepChat
  for _, g in ipairs({ "BigWigsAreas", "BigWigsResistCheck", "BigWigsPulltimer", "BigWigsRaidIcon", "BigWigsProximity",
    "BigWigsRange", "BigWigsRespawnTimers", "BigWigsBossRecords", "BigWigsWorldMarkers", "BigWigsTest" }) do _G[g] = nil end
  BWm.Cancel("markme")
end

O.pages.bigwigs, O.pages.bigwigsboss = nil, nil
_G.BigWigs, _G.AceLibrary = keepBW, keepAce

-- (5 Dec 2026) up to date or update: the version compare
local BWv = pfUI.bigwigs
ok(BWv.Older("2.0.5", "2.0.7") and not BWv.Older("2.0.7", "2.0.7") and not BWv.Older("2.1", "2.0.7") and BWv.Older("2.0", "2.0.7"),
  "BigWigs versions compare (older / same / newer)")

-- (5 Dec 2026, user: "it wont let me change to weird utils in the drop downs") the merge choice sticks even when
-- DucielPerf does not take the setting, and the page then says to untick it in DucielPerf's own window
do
  local WU = pfUI.weirdutils
  local PF = pfUI.perf
  local keepSet, keepGet = PF and PF.DucielSet, PF and PF.DucielGet
  if WU and WU.Choose and PF then
    PF.DucielSet = function() end            -- DucielPerf ignores it
    PF.DucielGet = function() return 1 end   -- and keeps its own switch on
    WU.Choose("worldmarkers", "WeirdUtils")
    ok(WU.Chosen("worldmarkers") == "WeirdUtils", "merge: choosing WeirdUtils sticks")
    ok(WU.DucielIgnored("worldmarkers"), "merge: DucielPerf still holding it is noticed")
    WU.Choose("worldmarkers", "DucielPerf")
    ok(WU.Chosen("worldmarkers") == "DucielPerf" and not WU.DucielIgnored("worldmarkers"), "merge: back to DucielPerf")
    PF.DucielSet, PF.DucielGet = keepSet, keepGet
    if type(_G.pfUI_config) == "table" and _G.pfUI_config.weirdutils then _G.pfUI_config.weirdutils.own_worldmarkers = nil end
  end
  local MB = pfUI.markbar
  ok(MB and MB.Reset and MB.OnScreen and MB.Why and _G.SlashCmdList.PFMARKBAR, "marker bar: reset, on-screen check, why and /pfmarkbar exist")
end
