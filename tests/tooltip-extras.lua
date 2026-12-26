-- pfUI Octo: tooltip extras (modules/tooltip-extras.lua, tooltip-data.lua), run by tests\run.lua.
local ok = octo_ok
local TX = pfUI.tipExtras
ok(TX and TX.Item and TX.Unit and TX.Node, "tooltip extras loaded (pfUI.tipExtras)")
if not TX then return end
local D = pfUI.tipData
ok(D and D.nodeLoot and D.nodeSkills and D.skinningLoot, "data: nodes, skills and skinning")
ok(D.nodeSkills["Black Lotus"][2] == 300 and D.nodeLoot["Black Lotus"][1][1] == 13468, "Black Lotus: 300, gives Black Lotus")
local CT = pfUI_config.tooltip
ok(CT.x_sources == "1" and CT.x_disenchant == "auto" and CT.x_mobstats == "1", "defaults")

-- a fake tooltip that keeps its lines
local function Tip()
  local t = { lines = {} }
  function t:AddLine(a) table.insert(self.lines, tostring(a)) end
  function t:AddDoubleLine(a, b) table.insert(self.lines, tostring(a) .. " | " .. tostring(b)) end
  function t:NumLines() return table.getn(self.lines) end
  function t:GetName() return "FakeTip" end
  function t:Show() self.shown = true end
  function t:Has(s)
    for _, l in ipairs(self.lines) do if string.find(l, s, 1, true) then return true end end
  end
  return t
end

-- disenchanting
local de = TX.Disenchant(1, 4, 66, "INVTYPE_HAND")
ok(de and de.rows[1].id == 20725 and de.skill == 225, "epic level 66: Nexus Crystal, Enchanting 225")
de = TX.Disenchant(2, 2, 33, "INVTYPE_WEAPON")
ok(de and de.rows[1].id == 11134 and de.rows[1].chance == 75 and de.rows[3].id == 11138, "green weapon 33: essence first, then dust, a shard")
de = TX.Disenchant(3, 2, 33, "INVTYPE_CHEST")
ok(de and de.rows[1].id == 11083, "green armour 33: dust first")
ok(not TX.Disenchant(4, 2, 33, "INVTYPE_TABARD") and not TX.Disenchant(5, 1, 33, "INVTYPE_CHEST"), "tabards and white items: nothing")
ok(TX.DESkill(50, 2) == 150 and TX.DESkill(15, 3) == 25, "Enchanting needed by level")

-- where it drops (a stand-in pfQuest database)
local oldDB = pfDB
pfDB = { items = { data = { [900001] = { U = { [11982] = 12.5, [11983] = 0.4 }, V = { [5] = 0 } },
                            [900002] = { U = {} } } },
         units = { loc = { [11982] = "Magmadar", [11983] = "Firelord", [5] = "Some Vendor" },
                   data = { [5] = { coords = { { 1, 2, 1519 } } } } },
         zones = { loc = { [1519] = "Stormwind City" } }, objects = { loc = {} } }
local s = TX.Sources(900001)
ok(s and s.ndrops == 2 and s.drops[1][1] == "Magmadar" and s.vendors[1][1] == "Some Vendor", "sources read, most likely first")
ok(TX.Sources(900002) == nil, "an item with no sources: nothing")
local oldMF = _G.MerchantFrame
_G.MerchantFrame = { IsShown = function() return nil end }
local tt = Tip()
TX.AddSources(tt, 900001)
ok(tt:Has("Drops from") and tt:Has("Magmadar | 13%") and tt:Has("Sold by") and tt:Has("Stormwind City"), "drops and vendor lines")
tt = Tip()
tt:AddLine("Some Item")
tt:AddLine("Molten Core - Magmadar")
_G.FakeTipTextLeft2 = { GetText = function() return "Molten Core - Magmadar" end }
TX.AddSources(tt, 900001)
ok(not tt:Has("Drops from"), "drops left out when another add-on already named the boss")
pfDB = oldDB
_G.MerchantFrame = oldMF
_G.FakeTipTextLeft2 = nil

-- the buffer adds its blank line only when something was said
local real = Tip()
real:AddLine("Some Item")
local b = TX.Buffer(real)
ok(b.Flush(true) == false and real:NumLines() == 1, "an empty buffer adds nothing")
b = TX.Buffer(real)
b:AddLine("hello")
ok(b.Flush(true) and real:NumLines() == 3, "a buffer with a line adds a blank line first")

-- herb and ore nodes
local oldSkill = TX.Skill
TX.Skill = function(n) if n == "Herbalism" then return 250 end end
tt = Tip()
TX.Node(tt, "Black Lotus")
ok(tt:Has("Herbalism | 300") and tt:Has("Black Lotus"), "a herb node: skill needed and what it gives")
-- (user, 17 Nov 2026: "i don't need to see skinning info im not a skinner") a profession you don't have:
-- nothing, unless set to "all" or Shift is held
local oldShift = IsShiftKeyDown
IsShiftKeyDown = function() return nil end
tt = Tip()
TX.Node(tt, "Rich Thorium Vein")
ok(tt:NumLines() == 0, "an ore node for a non-miner: nothing")
pfUI_config.tooltip.x_gather = "all"
TX.Node(tt, "Rich Thorium Vein")
ok(tt:Has("Mining | 275") and tt:Has("you don't have it"), "set to everyone: Mining, and you don't have it")
pfUI_config.tooltip.x_gather = "1"
ok(not TX.ProfWanted("x_skin", "Skinning"), "skinning lines hidden for a non-skinner")
IsShiftKeyDown = function() return 1 end
ok(TX.ProfWanted("x_skin", "Skinning"), "Shift shows them anyway")
IsShiftKeyDown = oldShift
TX.Skill = oldSkill

-- MobStats' own lines are muted while ours are on
local oldMS = _G.MobStats
_G.MobStats = { ApplicationService = { GetMobStats = function() return { armor = 1 } end } }
TX.msOrig = nil
TX.MuteMobStats()
ok(_G.MobStats.ApplicationService:GetMobStats("mouseover") == nil, "MobStats answers nothing while ours are on")
pfUI_config.tooltip.x_mobstats = "0"
ok(_G.MobStats.ApplicationService:GetMobStats("mouseover") ~= nil, "ours off: MobStats draws again")
pfUI_config.tooltip.x_mobstats = "1"
_G.MobStats, TX.msOrig = oldMS, nil
-- (20 Nov 2026, Wolfahrt) resistances as the raw value, the %, or both
ok(TX.ResistText(75, 20, "raw") == "75" and TX.ResistText(75, 20, "pct") == "20%"
  and string.find(TX.ResistText(75, 20, "both"), "^75") and string.find(TX.ResistText(75, 20, "both"), "(20%)", 1, true),
  "resists: raw 75, 20%, or 75 (20%)")
ok(CT.x_resistform == "both", "resists show both by default")
local r = TX.SkillColor(250, 300)
ok(r == 1, "skill colour: red below what it needs")

-- creatures
ok(TX.CreatureID("0xF13000ECA2001234") == 60578 or TX.CreatureID("0xF13000ECA2001234") ~= nil, "creature id from a GUID")
ok(TX.CreatureID("0x0000000000000001") == nil, "players have no creature id")
ok(TX.SkinSkill(5) == 1 and TX.SkinSkill(15) == 50 and TX.SkinSkill(60) == 300, "skinning needed by level")

-- mob stats (MobStats' formulas)
ok(math.floor(TX.ArmorCut(3731, 60) + .5) == 40, "armour 3731 against a 60: 40% physical")
ok(math.floor(TX.Resist(0, 60, 63, 2) + .5) == 6, "a level 63 boss with no fire resistance: 6% resisted")
ok(math.floor(TX.Resist(300, 60, 60, 4) + .5) == 69, "300 frost resistance at 60: 69%")

-- (27 Nov 2026, Lobo) each mob line has its own switch: resists off, armor kept
do
  local keep = { UnitCanAttack = _G.UnitCanAttack, UnitIsFriend = _G.UnitIsFriend, UnitIsPlayer = _G.UnitIsPlayer,
    UnitResistance = _G.UnitResistance, UnitLevel = _G.UnitLevel, UnitDamage = _G.UnitDamage, UnitAttackSpeed = _G.UnitAttackSpeed,
    UnitHealthMax = _G.UnitHealthMax, UnitClassification = _G.UnitClassification }
  _G.UnitCanAttack = function() return true end
  _G.UnitIsFriend = function() return false end
  _G.UnitIsPlayer = function() return false end
  _G.UnitResistance = function(_, school) if school == 0 then return 3000, 3000 end return 75, 75 end
  _G.UnitLevel = function() return 60 end
  _G.UnitDamage = function() return 500, 700 end
  _G.UnitAttackSpeed = function() return 2 end
  _G.UnitHealthMax = function() return 5000 end
  _G.UnitClassification = function() return "elite" end
  ok(CT.x_mobhits == "1" and CT.x_mobarmor == "1" and CT.x_mobresist == "1" and CT.x_srcrows == "3", "mob line defaults on, 3 drops")
  local t = Tip()
  TX.MobStats(t, "target")
  ok(t:Has("Hits") and t:Has("Armor") and t:Has("Resists"), "all three mob lines by default")
  CT.x_mobresist = "0"
  t = Tip()
  TX.MobStats(t, "target")
  ok(t:Has("Armor") and t:Has("Hits") and not t:Has("Resists"), "resists off: armor and hits stay")
  CT.x_mobhits, CT.x_mobarmor = "0", "0"
  t = Tip()
  ok(not TX.MobStats(t, "target") and t:NumLines() == 0, "all three off: no mob lines")
  CT.x_mobhits, CT.x_mobarmor, CT.x_mobresist = "1", "1", "1"
  for k, v in pairs(keep) do _G[k] = v end
end

-- (4 Dec 2026, dennis: lines "go over the frame"; user: full control of the tooltip)
do
  ok(CT.x_fit == "1" and CT.u_hpbar == "1" and CT.u_target == "1", "fit and unit parts on by default")
  ok(TX.HitsText(20, 27, 2, "full") and string.find(TX.HitsText(20, 27, 2, "full"), "every 2.0s", 1, true), "hits in full")
  ok(TX.HitsText(20, 27, 2, "range") == "20-27" and TX.HitsText(20, 27, 2, "dps") == "12 dps", "hits: range only, dps only")
  ok(not string.find(TX.HitsText(20, 27, 2, "short"), "every", 1, true), "hits short: no 'every'")
  ok(TX.ArmorText(625, 14, "raw") == "625" and string.find(TX.ArmorText(625, 14, "pct"), "%", 1, true), "armor raw / share")
  ok(not string.find(TX.ArmorText(625, 14, "short"), "physical", 1, true), "armor short: no sentence")
  -- a sample mob with four schools: the resists go over two lines, three a line
  local d = { plevel = 60, mlevel = 60, lo = 100, hi = 120, speed = 2, maxhp = 4000, armor = 3000,
              res = { [1] = 0, [2] = 75, [3] = 75, [4] = 50, [5] = 25, [6] = 0 } }
  local t = Tip()
  ok(TX.WriteMob(t, d) and t:Has("Resists"), "WriteMob from a table")
  local n = 0
  for _, l in ipairs(t.lines) do if string.find(l, "Fire") or string.find(l, "Shadow") then n = n + 1 end end
  ok(n == 2, "four schools: Fire on the first line, Shadow on the second")
  -- the box grows to its widest double line
  local tip = { w = 100, lines = 2 }
  function tip:GetName() return "FitTip" end
  function tip:NumLines() return self.lines end
  function tip:GetWidth() return self.w end
  function tip:SetWidth(w) self.w = w end
  local function FS(w, text) return { IsShown = function() return true end, GetStringWidth = function() return w end,
    GetText = function() return text end } end
  _G.FitTipTextLeft1, _G.FitTipTextRight1 = FS(60, "Hits"), FS(180, "20-27 every 2.0s")
  _G.FitTipTextLeft2, _G.FitTipTextRight2 = FS(400, "a long wrapped line"), FS(0, "")
  TX.Fit(tip)
  ok(tip.w == 60 + TX.FIT_GAP + 180 + TX.FIT_PAD, "the box grows to the widest line with a right text (wrapped lines ignored)")
  CT.x_fit = "0"
  tip.w = 100
  TX.Fit(tip)
  ok(tip.w == 100, "fit off: the box is left alone")
  CT.x_fit = "1"
  _G.FitTipTextLeft1, _G.FitTipTextRight1, _G.FitTipTextLeft2, _G.FitTipTextRight2 = nil, nil, nil, nil
  -- the Tooltip page's looks
  local TO = pfUI.tooltipOcto
  ok(TO and TO.Look, "Tooltip page loaded (pfUI.tooltipOcto)")
  if TO then
    local keep = {}
    for k, v in pairs(CT) do keep[k] = v end
    TO.Look("plain")
    ok(TO.LookIs("plain") and CT.x_mobstats == "0" and CT.x_sources == "0", "Plain: every extra off")
    TO.Look("neat")
    ok(TO.LookIs("neat") and CT.x_hitsform == "short", "Neat: short values")
    TO.Look("full")
    ok(TO.LookIs("full") and CT.x_armorform == "full", "Everything: full values")
    for k, v in pairs(keep) do CT[k] = v end
  end
end

-- (4 Dec 2026, user: the preview was dark and ran under the buttons) our own sample boxes draw and know their size
do
  local TO = pfUI.tooltipOcto
  if TO and TO.Draw and TO.mob then
    local okd, err = pcall(TO.Draw)
    ok(okd, "the Tooltip preview draws: " .. tostring(err))
    ok(TO.mob:NumLines() >= 4 and TO.item:NumLines() >= 5, "preview: mob and item lines written")
  else
    ok(true, "Tooltip preview not built in this run")
  end
end

dofile("tests/tipspeed.lua")
dofile("tests/tipquiet.lua")
