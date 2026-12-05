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
local db = { scale = 1, texture = "BantoBar", sound = true, boss = true }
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

O.pages.bigwigs, O.pages.bigwigsboss = nil, nil
_G.BigWigs, _G.AceLibrary = keepBW, keepAce

-- (5 Dec 2026) up to date or update: the version compare
local BWv = pfUI.bigwigs
ok(BWv.Older("2.0.5", "2.0.7") and not BWv.Older("2.0.7", "2.0.7") and not BWv.Older("2.1", "2.0.7") and BWv.Older("2.0", "2.0.7"),
  "BigWigs versions compare (older / same / newer)")
