-- pfUI Octo combat text: the detailed tests that came with the engine from
-- OctoBG (its tests\run.lua, 19 Oct 2026), run by tests\run.lua after the
-- basic ones. Nampower events drive it as in game; the mock gives nameplates
-- (Mock.Plate) and units (Mock.Enemy).
local ok = octo_ok
local B = pfUI.sctB
local CT = B.SCT

-- (20 Nov 2026, Lobo: no Overpower / Revenge text) nampower's auto attack events are switched on by combat text itself
do
  local cv, set = {}, {}
  local g, s = _G.GetCVar, _G.SetCVar
  _G.GetCVar = function(k) if string.find(k, "^NP_") then return cv[k] or "0" end return g(k) end
  _G.SetCVar = function(k, v) if string.find(k, "^NP_") then cv[k] = v set[k] = true return end return s(k, v) end
  B:Fire("PLAYER_ENTERING_WORLD")
  _G.GetCVar, _G.SetCVar = g, s
  ok(set.NP_EnableAutoAttackEvents and cv.NP_EnableAutoAttackEvents == "1",
    "combat text switches nampower's auto attack events on (dodges and parries: Overpower, Revenge, Riposte)")
end

-- start from the default settings (earlier tests changed some)
local function Wipe(t) for k in pairs(t) do t[k] = nil end end
local function Fill(dst, src)
  for k, v in pairs(src) do
    if type(v) == "table" then
      if type(dst[k]) ~= "table" then dst[k] = {} end
      Fill(dst[k], v)
    elseif dst[k] == nil then
      dst[k] = v
    end
  end
end
Wipe(B.db.sct)
Fill(B.db.sct, B.DEFAULTS.sct)
Mock.party, Mock.raid = 0, 0
Mock.target = nil
-- a unit OctoBG's tests made earlier (a healer by GUID below)
Mock.Enemy("0x00000000000000A1", "Rogueone", "ROGUE", 1, 1)

-- events and the clock reach only the combat text (the rest of pfUI needs
-- more of the client than the mock has)
local function Fire(ev, a1, a2, a3, a4, a5, a6, a7, a8, a9)
  B.Dispatch(ev, a1, a2, a3, a4, a5, a6, a7, a8, a9)
end
local function Tick(seconds, dt)
  dt = dt or 0.05
  local t = 0
  while t < seconds do
    Mock.now = Mock.now + dt
    Mock.clock = Mock.clock + dt
    for _, f in ipairs({ pfSCTCore, pfCombatTextContainer }) do
      if f and f.scripts.OnUpdate then Mock.Run(f, "OnUpdate", dt) end
    end
    t = t + dt
  end
end

local CT = B.SCT
local ME = "0x0000000000000001"
local FOE = "0x00000000000000C1"
Mock.Enemy(FOE, "Punchbag", "WARRIOR", 15, 0)
CT:Clear()
local function LiveText(match)
  for i = 1, CT.nlive do
    local o = CT.live[i]
    if string.find(o.fs.text or "", match, 1, true) then return o end
  end
  return nil
end
ok(CT.panels.inc and CT.panels.note, "combat text areas built")

-- your melee crit on an enemy with a nameplate: rises from the plate
local plate = Mock.Plate(FOE)
Mock.target = FOE
Fire("AUTO_ATTACK_SELF", ME, FOE, 512, 0x80, 1, 1, 0, 0, 0)
local o = LiveText("512")
ok(o and o.plate == plate, "your melee rises from the enemy's nameplate")
ok(o and o.crit, "melee crit flagged (hitInfo 0x80)")
-- no plate: the fallback area
local FOE2 = "0x00000000000000C2"
Mock.Enemy(FOE2, "Noplate", "MAGE", 20, 5)
Fire("AUTO_ATTACK_SELF", ME, FOE2, 333, 0, 1, 1, 0, 0, 0)
o = LiveText("333")
ok(o and not o.plate and o.areaKey == "out", "no plate: falls back to Outgoing")
-- a dodge on your swing: miss text and the Overpower reactive (the book knows it)
Fire("SPELLS_CHANGED")
Fire("AUTO_ATTACK_SELF", ME, FOE, 0, 0, 2, 1, 0, 0, 0)
ok(LiveText("Dodge"), "your dodged swing shows Dodge")
ok(LiveText("Overpower!"), "Overpower alert after a dodge")
-- (20 Nov 2026, Javelin: Kill Command "should pop in yellow on me when procs but it just doesnt") procs the log
-- cannot see: the moment a known reactive spell can be cast, it is said - once - as a crit, in gold by default
do
  local EV = CT.EV
  table.insert(Mock.book, { "Kill Command", 0 })
  Fire("SPELLS_CHANGED")
  local can = {}
  local keepCS = rawget(_G, "C_Spell")
  rawset(_G, "C_Spell", { IsSpellUsable = function(name) return can[name] or false end })
  EV.WatchUsable()
  ok(EV.known["Kill Command"] and not LiveText("Kill Command!"), "Kill Command known, nothing while it cannot be cast")
  can["Kill Command"] = true
  EV.WatchUsable()
  local kc = LiveText("Kill Command!")
  ok(kc, "Kill Command! the moment it can be cast (no bar needed)")
  local e = B.DEFAULTS.sct.events.reactive
  ok(e and e.crit == true and e.r == 1 and e.g == 0.82, "reactive alerts pop as crits, gold by default")
  EV.low["rKill Command"] = 0
  EV.WatchUsable()
  local n = 0
  for _, o2 in ipairs(CT.live or {}) do if o2.fs and o2.fs.text == "Kill Command!" then n = n + 1 end end
  ok(n <= 1, "still usable: said once, not every check (" .. n .. ")")
  rawset(_G, "C_Spell", keepCS)
  table.remove(Mock.book)
  Fire("SPELLS_CHANGED")
end

-- spells on screen with merging
B.db.sct.events.outSpell.area = "out"
Fire("SPELL_DAMAGE_EVENT_SELF", FOE, ME, 133, 400, "0,0,0", 0, 2, "0,0,0,0")
Fire("SPELL_DAMAGE_EVENT_SELF", FOE2, ME, 133, 450, "0,0,50", 2, 2, "0,0,0,0")
ok(not LiveText("850"), "merge waits for the window")
Tick(0.6)
ok(LiveText("850 x2"), "two hits merged into one text (" .. tostring(LiveText("x2") and LiveText("x2").fs.text) .. ")")
-- a DoT tick (aura type 3)
B.db.sct.events.outDot.area = "out"
B.db.sct.merge = false
Fire("SPELL_DAMAGE_EVENT_SELF", FOE, ME, 172, 77, "0,0,0", 0, 5, "0,0,0,3")
ok(LiveText("77"), "damage over time tick")
-- (23 Nov 2026, Javelin: "auto shot with ranged show yellow text ... even tho its set to white") Auto Shot comes as a
-- spell hit (id 75): it is "Your melee and Auto Shot", in that message's colour
do
  local m = B.db.sct.events.outMelee
  local keep = { m.area, m.r, m.g, m.b }
  m.area, m.r, m.g, m.b = "out", 1, 1, 1
  Fire("SPELL_DAMAGE_EVENT_SELF", FOE, ME, 75, 321, "0,0,0", 0, 1, "0,0,0,0")
  local o = LiveText("321")
  local r, g, b
  if o and o.fs and o.fs.color then r, g, b = o.fs.color[1], o.fs.color[2], o.fs.color[3] end
  ok(o and r == 1 and g == 1 and b == 1, "Auto Shot shows in Your melee and Auto Shot's white (" .. tostring(r) .. ","
    .. tostring(g) .. "," .. tostring(b) .. ")")
  Fire("SPELL_DAMAGE_EVENT_SELF", FOE, ME, 5019, 87, "0,0,0", 0, 1, "0,0,0,0")
  ok(LiveText("87"), "a wand shot too")
  m.area, m.r, m.g, m.b = keep[1], keep[2], keep[3], keep[4]
end

-- incoming
Fire("AUTO_ATTACK_OTHER", FOE, ME, 300, 0, 1, 1, 20, 0, 0)
o = LiveText("-300")
ok(o and o.areaKey == "inc", "melee hit on you in Incoming")
ok(o and string.find(o.fs.text, "blocked", 1, true), "blocked amount shown")
Fire("AUTO_ATTACK_OTHER", FOE, ME, 0, 0, 3, 1, 0, 0, 0)
ok(LiveText("Parry"), "your parry shows")
ok(LiveText("Revenge!"), "Revenge alert after your parry")
Fire("SPELL_MISS_OTHER", FOE, ME, 116, 2)
ok(LiveText("Resist"), "resisted spell on you")
Fire("SPELL_DAMAGE_EVENT_OTHER", ME, FOE, 116, 640, "0,0,0", 2, 4, "0,0,0,0")
ok(LiveText("-640"), "spell crit on you")
-- (Lobo, 17 Nov 2026) your totems' damage: the events name the totem as the caster
do
  local TOTEM, OTHER = "0x00000000000000E1", "0x00000000000000E2"
  local oldGTI = GetTotemInfo
  GetTotemInfo = function(slot) if slot == 1 then return 1, "Searing Totem", 0, 55 end end
  B.Tracker.units[TOTEM] = { name = "Searing Totem VI" }
  B.Tracker.units[OTHER] = { name = "Magma Totem IV" }
  Fire("SPELL_DAMAGE_EVENT_OTHER", FOE, TOTEM, 10438, 731, "0,0,0", 0, 4, "0,0,0,0")
  local t = LiveText("731")
  ok(t ~= nil, "your Searing Totem's hit shows")
  Fire("SPELL_DAMAGE_EVENT_OTHER", FOE, OTHER, 10587, 422, "0,0,0", 0, 4, "0,0,0,0")
  ok(not LiveText("422"), "a totem you do not have out (another shaman's) shows nothing")
  B.db.sct.events.outTotem.on = false
  Fire("SPELL_DAMAGE_EVENT_OTHER", FOE, TOTEM, 10438, 733, "0,0,0", 0, 4, "0,0,0,0")
  ok(not LiveText("733"), "totem damage switched off shows nothing")
  B.db.sct.events.outTotem.on = true
  GetTotemInfo = oldGTI
end
Fire("SPELL_HEAL_ON_SELF", ME, "0x00000000000000D1", 2061, 1300, 1, 0)
ok(LiveText("+1300"), "heal on you")
-- (25 Nov 2026, mechanism: Bloodrage's 1 rage a second showed as "10") nampower gives rage in tenths
Fire("SPELL_ENERGIZE_ON_SELF", ME, ME, 29131, 1, 200, 0)
ok(LiveText("+20 Rage") and not LiveText("+200"), "rage gain: 200 tenths = 20 rage")
Fire("SPELL_ENERGIZE_ON_SELF", ME, ME, 29131, 1, 10, 1)
ok(LiveText("+1 Rage") and not LiveText("+10 Rage"), "Bloodrage's tick: 1 rage, not 10")
Fire("ENVIRONMENTAL_DMG_SELF", ME, 2, 220, 0, 0)
ok(LiveText("Falling"), "falling damage")
-- auras and procs
B.db.sct.procs = "Spell16870"
Fire("BUFF_ADDED_SELF", ME, 3, 16870, 1, 60, 2, 0)
ok(LiveText("Spell16870!"), "proc alert for a listed buff")
Fire("BUFF_ADDED_SELF", ME, 4, 1243, 1, 60, 3, 0)
ok(LiveText("[Spell1243]"), "buff gained")
Fire("DEBUFF_ADDED_SELF", ME, 1, 12826, 1, 60, 32, 0)
ok(LiveText("[Spell12826]"), "debuff on you")
-- (user, 26 Oct 2026: "[Inner Fire (30)]" twice) the same aura news twice
-- shows once; charges going down show nothing
local function LiveCount(match)
  local n = 0
  for i = 1, CT.nlive do
    if string.find(CT.live[i].fs.text or "", match, 1, true) then n = n + 1 end
  end
  return n
end
Fire("BUFF_ADDED_SELF", ME, 5, 588, 30, 60, 4, 2)
Fire("BUFF_ADDED_SELF", ME, 5, 588, 30, 60, 4, 2)
ok(LiveCount("[Spell588 (30)]") == 1, "the same stacks news twice: one text (" .. LiveCount("[Spell588 (30)]") .. ")")
Fire("BUFF_ADDED_SELF", ME, 5, 588, 29, 60, 4, 2)
ok(LiveCount("[Spell588 (29)]") == 0, "a charge used up: no text")
-- low health, combo points, interrupt
Mock.playerHp = 30
Fire("UNIT_HEALTH", "player")
ok(LiveText("Low Health!"), "low health warning")
Mock.playerHp = 100
Mock.cp = 5
Fire("PLAYER_COMBO_POINTS")
B.db.sct.events.combo.on = true
Mock.cp = 0
Fire("PLAYER_COMBO_POINTS")
Mock.cp = 5
Fire("PLAYER_COMBO_POINTS")
ok(LiveText("Finish It!"), "five combo points")
Fire("SPELLCAST_INTERRUPTED")
ok(LiveText("Interrupted!"), "your cast interrupted")
-- chat lines from the client's own formats
Fire("CHAT_MSG_COMBAT_HONOR_GAIN", "Punchbag dies, honorable kill Rank: Sergeant (Estimated Honor Points: 198)")
ok(LiveText("+198 Honor"), "honor gain")
Fire("CHAT_MSG_COMBAT_FACTION_CHANGE", "Your Warsong Outriders reputation has increased by 35.")
ok(LiveText("35 Warsong Outriders"), "reputation gain")
Fire("CHAT_MSG_SKILL", "Your skill in Swords has increased to 287.")
ok(LiveText("Swords: 287"), "skill gain")
B.db.sct.killStyle = "line"
Fire("CHAT_MSG_COMBAT_HOSTILE_DEATH", "You have slain Punchbag!")
ok(LiveText("Killing Blow! Punchbag") and not LiveText("Killing Blow! Punchbag").crit, "killing blow as a line: a normal one, not big")
B.db.sct.events.loot.on, B.db.sct.events.money.on, B.db.sct.events.xp.on = true, true, true
Fire("CHAT_MSG_LOOT", "You receive loot: |cff1eff00|Hitem:2589:0:0:0|h[Linen Cloth]|h|rx3.")
ok(LiveText("+Linen Cloth x3"), "loot with count")
Fire("CHAT_MSG_MONEY", "You loot 1 Gold, 5 Silver")
ok(LiveText("+1 Gold, 5 Silver"), "money")
Fire("CHAT_MSG_COMBAT_XP_GAIN", "Defias Thug dies, you gain 120 experience.")
ok(LiveText("+120 XP"), "experience")
Fire("CHAT_MSG_SPELL_SELF_BUFF", "You gain 1 extra attack through Sword Specialization.")
ok(LiveText("Extra Attack!"), "extra attack")
Fire("CHAT_MSG_SPELL_SELF_DAMAGE", "You interrupt Punchbag's Frostbolt.")
ok(LiveText("Interrupted Punchbag: Frostbolt"), "your interrupt")
-- cooldown ready
Mock.cdStart = GetTime()
Mock.book[4][2] = 2
B.db.sct.cdReadyMin = 2
Fire("SPELL_UPDATE_COOLDOWN")
Tick(0.5)
Tick(2)
ok(LiveText("Recklessness ready!"), "cooldown ready")
-- OctoBG's alerts arrive through CT:Notify (OctoBG's SCTLink.lua)
B.db.sct.events.obgCd.on = true
CT:Notify("obgCd", "Punchbag: Ice Block")
ok(LiveText("Punchbag: Ice Block"), "OctoBG's enemy cooldown alert as combat text")
-- every movement and crit style, in an area and on the plate
for i = 1, table.getn(CT.MOVES) do
  B.db.sct.areas.extra.enabled = true
  B.db.sct.areas.extra.anim = CT.MOVES[i].key
  B.db.sct.plates.hit = CT.MOVES[i].key
  CT:Show("m" .. i, 1, 1, 1, "extra", {})
  CT:Show("p" .. i, 1, 1, 1, "plate", { guid = FOE, target = true })
  Tick(0.1)
end
for i = 1, table.getn(CT.CRITS) do
  B.db.sct.areas.extra.crit = CT.CRITS[i].key
  B.db.sct.plates.crit = CT.CRITS[i].key
  CT:Show("c" .. i, 1, 0, 0, "extra", { crit = true })
  CT:Show("pc" .. i, 1, 0, 0, "plate", { crit = true, guid = FOE, target = false, kind = "crit" })
end
-- (16 Nov 2026) every movement under every feel, and every crit entrance, give real numbers all the way
do
  local bad
  local o = { H = 180, W = 140, s = 1, d = 1, r1 = .3, r2 = .6, r3 = .9, spr = 6, size = 20, slot = 1 }
  for _, m in ipairs(CT.MOVES) do
    local f = CT.MOVE[m.key]
    for _, feel in ipairs(CT.FEELS) do
      for step = 0, 20 do
        local t = CT.Ease(feel.key, step / 20)
        if f then
          local x, y = f(o, t)
          if type(x) ~= "number" or type(y) ~= "number" or x ~= x or y ~= y or math.abs(x) > 2000 or math.abs(y) > 2000 then
            bad = m.key .. "/" .. feel.key
          end
        end
        if t < -0.01 or t > 1.01 then bad = "ease " .. feel.key end
      end
    end
  end
  for _, c in ipairs(CT.CRITS) do
    for step = 0, 30 do
      local sc, dx = CT.Entrance(c.key, step / 20)
      if type(sc) ~= "number" or sc <= 0 or sc > 3 or math.abs(dx) > 20 then bad = "entrance " .. c.key end
    end
  end
  ok(not bad, "every movement, feel and crit entrance stays sane" .. (bad and (": " .. bad) or ""))
  ok(table.getn(CT.MOVES) >= 29 and table.getn(CT.CRITS) >= 13 and table.getn(CT.FEELS) == 4,
    "new movements, entrances and feels listed: " .. table.getn(CT.MOVES) .. " / " .. table.getn(CT.CRITS))
  -- a feel reaches the text, and the guid lookup on plates is spaced out
  local X = B.db.sct.areas.extra
  CT:Clear()
  X.enabled, X.anim, X.feel = true, "float", "snappy"
  CT:Show("felt", 1, 1, 1, "extra", {})
  ok(LiveText("felt") and LiveText("felt").feel == "snappy", "an area's feel goes on its texts")
  X.feel = "steady"
  -- every look applies and is then recognised as the look in use
  local wrong
  for _, l in ipairs(CT.LOOKS or {}) do
    CT.ApplyLook(l[1])
    if CT.CurrentLook() ~= l[1] then wrong = l[1] end
  end
  ok(CT.LOOKS and table.getn(CT.LOOKS) >= 11 and not wrong, "every look applies and is recognised" .. (wrong and (": " .. wrong) or ""))
  CT.ApplyLook("octo")
  CT:Clear()
end
-- (16 Nov 2026, user: "clear if we have name plate or scrolling enabled or a mixture") the three setups
do
  local keep = {}
  for k, v in pairs(B.db.sct.events) do keep[k] = v.area end
  local ok3 = CT.SetSetup and CT.Setup and CT.Usage
  ok(ok3, "setups: CT.Setup / SetSetup / Usage")
  if ok3 then
    CT.SetSetup("screen")
    local u = CT.Usage()
    ok(CT.Setup() == "screen" and not u.plate and u.out and u.out.n >= 6, "Scrolling on screen: nothing on plates, your damage in Outgoing")
    CT.SetSetup("mix")
    u = CT.Usage()
    ok(CT.Setup() == "mix" and u.plate and B.db.sct.events.outHeal.area == "out", "Mix: damage on plates, heals on screen")
    CT.SetSetup("plates")
    ok(CT.Setup() == "plates" and B.db.sct.events.outHeal.area == "plate" and B.db.sct.events.inMelee.area == "inc",
      "On nameplates: damage and heals on plates, damage taken stays on screen")
    B.db.sct.events.lowHp.area = "plate"
    ok(CT.Setup() == "own", "a message moved by hand: your own mix")
    B.db.sct.areas.out.enabled = false
    CT.SetSetup("screen")
    ok(B.db.sct.events.lowHp.area == "note" and B.db.sct.areas.out.enabled, "back to screen: stray plate messages go home, a used area is switched on")
  end
  for k, a in pairs(keep) do B.db.sct.events[k].area = a end
end
-- (22 Dec 2026, user: "2 options. OVER NAMEPLATES / SCROLLING AREAS") the choice moves your damage and brings it back
do
  local ev, keep = B.db.sct.events, {}
  for k, v in pairs(ev) do keep[k] = v.area end
  CT.SetSetup("plates")
  local own = CT:NewArea()
  ev.outDot.area = own
  CT.SetWhere(false)
  ok(not CT.OnPlates() and ev.outMelee.area == "out" and ev.outHeal.area == "out" and ev.outDot.area == own and ev.inMelee.area == keep.inMelee,
    "Scrolling areas: nothing of yours on plates, your own area and damage taken stay")
  CT.SetWhere(true)
  ok(CT.OnPlates() and ev.outMelee.area == "plate" and ev.outHeal.area == "plate", "Over nameplates: damage back on plates, heals too when they were")
  CT.SetWhere(false)
  ok(ev.outDot.area == own and ev.outMelee.area == "out", "and each message comes back to the area it had")
  CT:RemoveArea(own)
  for k, a in pairs(keep) do ev[k].area = a end
  B.db.sct.was = nil
end
-- (user, 26 Oct 2026: "give crits options for movement same as hits") a crit's
-- entrance and movement are two settings; old settings keep their look
do
  local X = B.db.sct.areas.extra
  CT:Clear()
  X.anim, X.crit, X.critPath, X.critOwn = "vertical", "pow", nil, nil
  CT:Show("old", 1, 0, 0, "extra", { crit = true })
  ok(LiveText("old") and LiveText("old").move == "pin", "an old Pow crit still stays in place")
  X.critPath = "fountain"
  CT:Show("own", 1, 0, 0, "extra", { crit = true })
  local o = LiveText("own")
  ok(o and o.move == "fountain" and o.critStyle == "pow", "a Pow crit can move: slams in, then flies like a fountain")
  X.critPath = "same"
  CT:Show("same", 1, 0, 0, "extra", { crit = true })
  ok(LiveText("same") and LiveText("same").move == "vertical", "crits can move the same as the hits")
  X.critOwn, X.critTime, X.critHeight = true, 5, 333
  CT:Show("long", 1, 0, 0, "extra", { crit = true })
  o = LiveText("long")
  ok(o and o.H == 333 and o.dur > X.time, "crits have their own time and travel")
  X.critOwn, X.critPath = nil, nil
  local P = B.db.sct.plates
  local savedMove, savedCrit = P.critMove, P.crit
  P.crit, P.critMove, P.critPath = "flash", "rainfall", nil
  CT:Show("pold", 1, 0, 0, "plate", { crit = true, guid = FOE, target = true, kind = "crit" })
  ok(LiveText("pold") and LiveText("pold").move == "rainfall", "an old nameplate crit movement still applies")
  P.critPath = "still"
  CT:Show("pstill", 1, 0, 0, "plate", { crit = true, guid = FOE, target = true, kind = "crit" })
  ok(LiveText("pstill") and LiveText("pstill").move == "pin", "nameplate crits can stay in place with any entrance")
  P.critPath, P.critMove, P.crit = nil, savedMove, savedCrit
  CT:Clear()
end
-- (user, 26 Oct 2026: "horizontal choice should show left and right ... vertical up and down ... diagonal")
do
  local X = B.db.sct.areas.extra
  local function Keys(move, t, crit)
    local s = {}
    for _, c in ipairs(CT.AimControls(move, t, crit)) do table.insert(s, c.key) end
    return table.concat(s, ",")
  end
  ok(Keys("horizontal", {}) == "lean,side", "horizontal offers its height and side (" .. Keys("horizontal", {}) .. ")")
  ok(Keys("vertical", {}) == "dir,lean", "vertical offers up / down and straight / diagonal")
  ok(Keys("vertical", { lean = "side" }) == "dir,lean,side,leanAmt", "a diagonal to the side adds Side and Angle")
  ok(Keys("vertical", { lean = "left" }) == "dir,lean,leanAmt", "a diagonal left adds Angle only")
  ok(Keys("fireworks", {}) == "", "fireworks have nothing to turn")
  ok(Keys("horizontal", { lean = "rise" }, true) == "critLean,critSide,critLeanAmt", "crit choices use the crit keys")
  CT:Clear()
  X.anim, X.dir, X.lean, X.leanAmt, X.side = "vertical", "up", "right", 1, "alt"
  CT:Show("lean", 1, 1, 1, "extra", {})
  local o = LiveText("lean")
  Tick(0.5)
  local x, y = CT.Bend(o, CT.MOVE.vertical(o, 0.5))
  ok(o.lean == 1 and x > 0 and math.abs(x - y) < 0.01, "vertical leans right at 45 degrees")
  X.anim, X.lean, X.side = "horizontal", "level", "left"
  CT:Show("lvl", 1, 1, 1, "extra", {})
  o = LiveText("lvl")
  x, y = CT.Bend(o, CT.MOVE.horizontal(o, 0.5))
  ok(o.flat and y == 0 and x < 0, "horizontal can go level, always left")
  X.lean = "fall"
  CT:Show("fall", 1, 1, 1, "extra", {})
  o = LiveText("fall")
  x, y = CT.Bend(o, CT.MOVE.horizontal(o, 0.5))
  ok(y < 0, "horizontal can fall diagonally")
  X.dir, X.anim = "alt", "vertical"
  CT:Show("a1", 1, 1, 1, "extra", {})
  CT:Show("a2", 1, 1, 1, "extra", {})
  ok(LiveText("a1").d == -LiveText("a2").d, "up and down taking turns")
  X.side = "random"
  CT:Show("r", 1, 1, 1, "extra", {})
  ok(LiveText("r").s == 1 or LiveText("r").s == -1, "random side")
  -- a crit with its own movement turns its own way; the hits keep theirs
  X.anim, X.dir, X.lean, X.side, X.leanAmt = "vertical", "up", nil, "alt", nil
  X.critPath, X.critDir = "vertical", "down"
  CT:Show("cdown", 1, 0, 0, "extra", { crit = true })
  CT:Show("hup", 1, 1, 1, "extra", {})
  ok(LiveText("cdown").d == -1 and LiveText("hup").d == 1, "crits can go down while hits go up")
  X.critPath, X.critDir = nil, nil
  CT:Clear()
end
for _, d in ipairs({ "down", "up" }) do
  B.db.sct.areas.extra.dir = d
  for _, s in ipairs({ "alt", "dmgLeft", "dmgRight", "left", "right" }) do
    B.db.sct.areas.extra.side = s
    B.db.sct.areas.extra.anim = "sprinkler"
    CT:Show("s", 1, 1, 1, "extra", { heal = true })
  end
end
Tick(4)
ok(CT.nlive == 0 or CT.nlive < 10, "texts expire (" .. CT.nlive .. " left)")
-- a burst never exceeds the limit
for i = 1, 150 do CT:Show(tostring(i), 1, 1, 1, "inc", {}) end
ok(CT.nlive <= 90, "at most 90 texts on screen")
CT:Clear()
-- the plate goes away mid-animation: its texts end
CT:Show("bye", 1, 1, 1, "plate", { guid = FOE, target = true })
plate.shown = false
Tick(0.1)
ok(not LiveText("bye"), "text ends when its nameplate hides")
-- test mode: rounds on every nameplate for a minute
CT:Clear()
plate.shown = true
CT:TestMode(true)
ok(CT:Testing(), "combat text test mode on")
Tick(0.9)
local onPlate = false
for i = 1, CT.nlive do if CT.live[i].plate == plate then onPlate = true end end
ok(onPlate and CT.nlive >= 2, "test mode puts text on the nameplate and in the areas (" .. CT.nlive .. ")")
CT:TestMode(false)
ok(not CT:Testing(), "test mode off")
CT:Clear()
CT:TestPlates()
ok(LiveText("2468") and LiveText("+850"), "test on nameplates")
CT:Clear()
SlashCmdList.PFUI("sct test")
ok(CT:Testing(), "/pfui sct test")
Tick(61)
ok(not CT:Testing(), "test mode ends after a minute")
CT:Clear()
-- previews, commands
CT:Preview("normal")
CT:Preview("crit")
CT:Preview("plate")
SlashCmdList.PFUISCTDISPLAY("'Heal Me' 10 0 0")
ok(LiveText("Heal Me"), "/sctdisplay")
CT:GameNumbers("dmg", false)
ok(Mock.cvars.CombatDamage == "0", "game damage numbers off")
Tick(5)

-- ---------------------------------------------------------------- on / off, crits, Blizzard numbers, sounds, fonts
CT:SetEnabled(false)
ok(Mock.cvars.CombatDamage == "0", "off: damage numbers you switched off yourself stay off")
CT:SetEnabled(true)
B.db.sct.gameOff = {}
CT:SetEnabled(false)
B.db.sct.gameHad = nil
CT:SetEnabled(false)
ok(not B.db.sct.enabled and Mock.cvars.CombatDamage == "1" and Mock.cvars.PetMeleeDamage == "1", "off: the game's own numbers are back")
CT:Show("nope", 1, 1, 1, "out", {})
ok(not LiveText("nope"), "off: nothing shown")
SlashCmdList.PFUI("sct on")
ok(B.db.sct.enabled and Mock.cvars.CombatDamage == "0", "/pfui sct on: ours again, the game's off")
-- (19 Nov 2026) SuperWoW's HealingText is not saved: back on at a client start, ours puts it off at every login,
-- but a number you switched on yourself on the page stays on
Mock.cvars.HealingText = "1"
CT:KeepGameNumbersOff()
ok(Mock.cvars.HealingText == "0", "heal numbers back on by themselves: off again at login")
CT:GameNumbers("heal", true)
CT:KeepGameNumbersOff()
ok(Mock.cvars.HealingText == "1", "heal numbers you switched on stay on")
CT:GameNumbers("heal", false)
ok(not (B.db.sct.gameWanted or {}).heal, "switched off again: no longer kept on")
-- Blizzard's scrolling text over you (LoadOnDemand): the switch takes it along,
-- and healer GUIDs ("+875 [0x...]") become names even when it loads late
local fctMsgs, fctUpdates = {}, 0
local keepLoad = rawget(_G, "LoadAddOn")
LoadAddOn = function(name)
  if name == "Blizzard_CombatText" then
    CombatText = CreateFrame("Frame")
    CombatText_UpdateDisplayedMessages = function() fctUpdates = fctUpdates + 1 end
    CombatText_AddMessage = function(m) table.insert(fctMsgs, m) end   -- the game's own, unhooked
    Fire("ADDON_LOADED", "Blizzard_CombatText")
  end
end
-- (22 Dec 2026, Discord) off does not switch on what you never had
SHOW_COMBAT_TEXT = "0"
CT:SetEnabled(false)
ok(SHOW_COMBAT_TEXT == "0" and not CombatText, "off: Blizzard's scrolling text stays off when you never had it")
CT:TestMode(true)
ok(B.db.sct.enabled and CT:Testing(), "a test runs while it is off")
CT:TestMode(false)
ok(not B.db.sct.enabled, "and leaves it off")
CT:TestMode(true)
Tick(61)
ok(not CT:Testing() and not B.db.sct.enabled, "off again when the test runs out")
-- the sidebar's switch and the page's are one
do
  local keep = pfUI_config.blizz
  pfUI_config.blizz = {}
  CT:SetEnabled(true)
  ok(pfUI_config.blizz.combattext == "0", "on: the sidebar says on")
  CT:SetEnabled(false)
  ok(pfUI_config.blizz.combattext == "1", "off: the sidebar says off")
  CT:TestMode(true)
  Fire("PLAYER_ENTERING_WORLD")
  ok(pfUI_config.blizz.combattext == "1" and CT:Testing(), "a test does not touch it")
  CT:TestMode(false)
  B.db.sct.enabled = true
  Fire("PLAYER_ENTERING_WORLD")
  ok(not B.db.sct.enabled and pfUI_config.blizz.combattext == "1", "saved as on and off at once (before 1.7.5): off at login")
  pfUI_config.blizz = keep
end
Mock.cvars.CombatDamage = "0"
CT:SetEnabled(true)
CT:SetEnabled(false)
ok(Mock.cvars.CombatDamage == "0", "damage numbers you had off stay off")
-- (27 Dec 2026, Morlitanan) switched off here once, on again in the game's options: it stays on, at a login too, and comes
-- back when ours goes off
do
  CT:GameNumbers("dmg", false)
  Mock.cvars.CombatDamage = "1"
  CT:KeepGameNumbersOff()
  ok(Mock.cvars.CombatDamage == "1", "damage numbers switched on in the game's own options stay on at login")
  CT:SetEnabled(true)
  ok(Mock.cvars.CombatDamage == "0", "ours on: off")
  CT:SetEnabled(false)
  ok(Mock.cvars.CombatDamage == "1", "ours off: back, as they were")
end
-- "Blizzard" picked by hand: the game's text is there, whatever was before; the power sign only takes ours away
do
  local BZ, keep, s1 = pfUI.blizz, pfUI_config.blizz.combattext, SHOW_COMBAT_TEXT
  local function None() Mock.cvars.CombatDamage, SHOW_COMBAT_TEXT = "0", "0" B.db.sct.gameOff = { dmg = true } CT:SetEnabled(true) end
  None()
  BZ.Pick("combattext", "blizz", true)
  ok(not CT.IsOn() and SHOW_COMBAT_TEXT == "0" and Mock.cvars.CombatDamage == "0", "the power sign: ours off, the game's own not asked for")
  None()
  BZ.Pick("combattext", "blizz")
  ok(not CT.IsOn() and SHOW_COMBAT_TEXT == "1" and Mock.cvars.CombatDamage == "1", "Blizzard picked: its scrolling text and damage numbers are on")
  BZ.Pick("combattext", "octo")
  ok(CT.IsOn() and SHOW_COMBAT_TEXT == "0" and Mock.cvars.CombatDamage == "0", "UpsiUI picked: ours, nothing twice")
  CT:SetEnabled(false)
  if BZ.confirm then BZ.confirm.id = nil BZ.confirm:Hide() end
  SHOW_COMBAT_TEXT = s1
end
-- the part "Combat Text" switched off (every part is for a new character): nothing says ON, and switching it on or testing
-- starts it at once
do
  local load, login, Fake = pfUI.LoadModule, pfUI.sct.Login, 0
  local BZ = pfUI.blizz
  local function Off() CT:SetEnabled(false) B.live, CT.entered, pfUI_config.disabled.sct = nil, nil, "1" B.db.sct.enabled = true pfUI_config.blizz.combattext = "0" end
  pfUI.LoadModule = function(self, m) if m == "sct" then Fake = Fake + 1 B.live = true end end
  local begun = 0
  pfUI.sct.Login = function() begun = begun + 1 end
  Off()
  ok(not CT.IsOn() and BZ.Shown("combattext"), "part off: neither the page nor the sidebar says it is on")
  CT:SetEnabled(true)
  ok(CT.IsOn() and Fake == 1 and begun == 1 and CT.entered and pfUI_config.disabled.sct == "0", "ON: it runs at once, and at the next login too")
  Off()
  BZ.Pick("combattext", "octo")
  ok(CT.IsOn() and Fake == 2 and not BZ.Shown("combattext"), "the UpsiUI button does it too")
  Off()
  CT:TestMode(true)
  Tick(0.9)
  ok(CT:Testing() and CT.nlive > 0 and Fake == 3 and pfUI_config.disabled.sct == "1", "a test runs, the part stays off (" .. CT.nlive .. ")")
  CT:TestMode(false)
  ok(not CT.IsOn() and not B.db.sct.enabled, "...and is off again after it")
  pfUI.LoadModule = function() end
  Off()
  CT:TestMode(true)
  ok(not CT:Testing(), "a part that will not start: no test that shows nothing")
  B.live, CT.entered, pfUI_config.disabled.sct = true, true, "0"
  pfUI.LoadModule, pfUI.sct.Login = load, login
  CT:SetEnabled(false)
  CT:Clear()
end
Mock.cvars.CombatDamage = "1"
CT:SetEnabled(true)
CT:GameNumbers("fct", true)
CT:SetEnabled(true)
CT:SetEnabled(false)
ok(SHOW_COMBAT_TEXT == "1" and fctUpdates >= 1, "off: Blizzard's scrolling text back on and updated")
CombatText_AddMessage("+875 [0x00000000000000A1]")
CombatText_AddMessage("+500 [0x00000000000000FF]")
ok(fctMsgs[1] == "+875 [Rogueone]" and fctMsgs[2] == "+500", "healer GUIDs shown as names (" .. tostring(fctMsgs[1]) .. ", " .. tostring(fctMsgs[2]) .. ")")
-- (11 Nov 2026, dennis: "sct-events.lua:1155: stack overflow") another wrapper on top (pfUI's superwow.lua
-- does this), then more ADDON_LOADED: no endless loop, each message goes through once
do
  local ours = CombatText_AddMessage
  CombatText_AddMessage = function(m, a, b, c) return ours(m, a, b, c) end
  for i = 1, 3 do Fire("ADDON_LOADED", "SomeAddon" .. i) end
  local n = table.getn(fctMsgs)
  local okc, err = pcall(CombatText_AddMessage, "+300 [0x00000000000000A1]")
  ok(okc and table.getn(fctMsgs) == n + 1 and fctMsgs[n + 1] == "+300 [Rogueone]",
    "wrapped by another add-on, then add-ons load: one message, no stack overflow (" .. tostring(err or fctMsgs[n + 1]) .. ")")
end
SlashCmdList.PFUI("sct on")
ok(SHOW_COMBAT_TEXT == "0", "on: Blizzard's scrolling text off, so heals don't show twice")
LoadAddOn, CombatText, CombatText_UpdateDisplayedMessages, CombatText_AddMessage, SHOW_COMBAT_TEXT = keepLoad, nil, nil, nil, nil
CT:Clear()
local L = B.db.sct.critLook
L.mark, L.tint, L.glow = "bang", true, true
CT:Show("2468", 1, 1, 1, "out", { crit = true })
local oc = LiveText("2468!")
ok(oc and oc.hasGlow and oc.glow:IsShown(), "crit: marked and flashing")
ok(oc and oc.fs.color and oc.fs.color[1] == L.r and oc.fs.color[2] == L.g, "crit in its own colour")
L.mark, L.tint = "none", false
B.db.sct.style = "blizzard"
B.db.sct.events.outSpell.area = "plate"
Mock.target = FOE
Fire("SPELL_DAMAGE_EVENT_SELF", FOE, ME, 585, 1183, "0,0,0", 2, 1, "0,0,0,0")
local ob = LiveText("1183")
ok(ob and ob.fs.text == "1183" and ob.fs.color[1] == 1 and ob.fs.color[2] == 1 and ob.fs.color[3] == 0,
  "Blizzard numbers: a bare yellow number for a spell (" .. tostring(ob and ob.fs.text) .. ")")
ok(ob and ob.critStyle == "blizzard" and ob.move == "vertical", "Blizzard numbers: the crit pops and moves straight up")
Tick(0.1)
ok(ob and ob.scale and ob.scale > 1, "the pop swells the crit")
B.db.sct.style = "octo"
L.numberOnly = true
Tick(1)
Fire("SPELL_DAMAGE_EVENT_SELF", FOE, ME, 133, 2222, "0,0,0", 2, 2, "0,0,0,0")
ok(LiveText("2222") and LiveText("2222").fs.text == "2222", "crits show only the number")
L.numberOnly = false
CT:Clear()
B.db.sct.events.killBlow.big = true
Fire("CHAT_MSG_COMBAT_HOSTILE_DEATH", "You have slain Punchbag!")
local okb = LiveText("Killing Blow!")
ok(okb and okb.hasGlow, "killing blow is ticked big: flash")
local wasCrit = B.db.sct.events.killBlow.crit
B.db.sct.events.killBlow.big, B.db.sct.events.killBlow.crit = false, false
CT:Clear()
Fire("CHAT_MSG_COMBAT_HOSTILE_DEATH", "You have slain Punchbag!")
ok(LiveText("Killing Blow!") and not LiveText("Killing Blow!").hasGlow, "unticked big and crit: a plain text")
B.db.sct.events.killBlow.crit = wasCrit
CT:Clear()
-- (22 Dec 2026, user: "everyone hates killing blow message") a skull on the hit that killed
do
  local db, EV = B.db.sct, CT.EV
  db.killStyle = "number"
  local keepArea, keepMerge = db.events.outMelee.area, db.merge
  db.events.outMelee.area, db.merge = "out", false
  EV:Fire("outMelee", { amount = 7001, name = "Punchbag" })
  Fire("CHAT_MSG_COMBAT_HOSTILE_DEATH", "You have slain Punchbag!")
  local o = LiveText("7001")
  ok(o and o.kill and o.skull:IsShown() and not LiveText("Killing Blow!"), "the hit, then the kill: a skull on it, no message")
  CT:Clear()
  ok(not o.skull:IsShown(), "the skull goes with its number")
  Fire("CHAT_MSG_COMBAT_HOSTILE_DEATH", "You have slain Punchbag!")
  EV:Fire("outMelee", { amount = 7002, name = "Punchbag" })
  ok(LiveText("7002").kill and not LiveText("Killing Blow!"), "the kill line first, then the hit: the same")
  CT:Clear()
  EV:Fire("outMelee", { amount = 7003, name = "Punchbag" })
  ok(not LiveText("7003").kill, "the next hit has no skull")
  Tick(3)
  CT:Clear()
  Fire("CHAT_MSG_COMBAT_HOSTILE_DEATH", "You have slain Punchbag!")
  ok(not LiveText("Killing Blow!"), "no hit on screen: it waits a moment")
  Tick(.7)
  ok(LiveText("Killing Blow! Punchbag"), "then it is a line in Messages")
  Tick(1)
  -- rewards add up in one line, the same message counts
  db.merge = true
  CT:Clear()
  EV:Fire("honor", { amount = 20 }) EV:Fire("honor", { amount = 32 })
  ok(LiveText("+52 Honor") and CT.nlive == 1, "honor twice: one line with the sum")
  EV:Fire("interrupted", {}) EV:Fire("interrupted", {})
  ok(LiveText("Interrupted! x2") and CT.nlive == 2, "the same message again counts up")
  db.events.outMelee.area, db.merge = keepArea, keepMerge
  CT:Clear()
end
-- sharp letters: whole screen pixels at every step, never stretched, and no calls while nothing changes
do
  local px = CT.Pixel(pfCombatTextContainer)
  local sizes, odd, stretched, moves = {}, nil, 0, 0
  ok(px and px > 0, "a screen pixel's size is known (" .. tostring(px) .. ")")
  CT:Show("8642", 1, 1, 1, "out", { crit = true })
  local o = LiveText("8642")
  o.critStyle = "pow"
  local setf, seth, setp = o.fs.SetFont, o.fs.SetTextHeight, o.fs.SetPoint
  o.fs.SetFont = function(f, a, n, c) sizes[n] = true if math.abs(n / px - math.floor(n / px + .5)) > .001 then odd = n end return setf(f, a, n, c) end
  o.fs.SetTextHeight = function() stretched = stretched + 1 end
  o.fs.SetPoint = function(f, a, b, c, x, y) moves = moves + 1 return setp(f, a, b, c, x, y) end
  local t0 = o.start
  for i = 0, 60 do CT:Step(o, t0 + i * .005) end
  local n = 0
  for _ in pairs(sizes) do n = n + 1 end
  ok(n >= 3 and n <= 16 and not odd, "a slammed-in crit goes through " .. n .. " letter sizes, all whole pixels")
  ok(stretched == 0, "letters are never stretched")
  moves = 0
  for i = 1, 50 do CT:Step(o, t0 + .5 + i * .0001) end
  ok(moves <= 2, "a text that has not reached the next pixel is not moved (" .. moves .. " of 50 frames)")
  o.fs.SetFont, o.fs.SetTextHeight, o.fs.SetPoint = setf, seth, setp
  CT:Clear()
end
-- (23 Dec 2026, J...) mob names switched off stay off at the next login, and names you gave your areas are kept
do
  local db = B.db.sct
  local function Fill(dst, src)
    for k, v in pairs(src) do
      if type(v) == "table" then if type(dst[k]) ~= "table" then dst[k] = {} end Fill(dst[k], v) elseif dst[k] == nil then dst[k] = v end
    end
  end
  ok(B.DEFAULTS.sct.names == false and type(B.DEFAULTS.sct.areaNames) == "table", "mob names start off, area names are their own list")
  for _, v in ipairs({ false, true }) do
    local s = { names = v }
    CT.SortNames(s) Fill(s, B.DEFAULTS.sct)
    ok(s.names == v, "mob names " .. tostring(v) .. ": the same after a login")
  end
  local s = { names = { out = "Mine" } }
  CT.SortNames(s) Fill(s, B.DEFAULTS.sct)
  ok(s.names == false and s.areaNames.out == "Mine", "a list saved by 1.7.3 to 1.7.20 becomes area names, mob names off")
  -- an old layout that still holds the list
  local keep, keepA = db.names, db.areaNames
  local L = pfUI.layouts
  local cfg = L.CfgCopy()
  cfg.sct.names, cfg.sct.areaNames = { inc = "Hurt" }, nil
  db.names = false
  L.ApplyCfg(cfg)
  ok(db.names == false and CT.AREA_LABEL.inc == "Hurt", "nor does a switch to an older layout turn them on (" .. tostring(db.names) .. ", " .. tostring(CT.AREA_LABEL.inc) .. ")")
  CT:RenameArea("inc", "")
  db.names, db.areaNames = keep, keepA
  CT:Order()
end
-- names per area
do
  local db = B.db.sct
  local ka, kn, ks = db.events.outSpell.area, db.names, db.spellNames
  db.events.outSpell.area, db.names, db.spellNames, db.areas.out.names = "out", true, true, nil
  local hit = { amount = 133, spell = "Shoot", name = "Elder Mottled Boar" }
  CT.EV:Fire("outSpell", hit)
  ok(LiveText("Elder Mottled Boar: 133 (Shoot)"), "the name and the spell")
  local line
  for _, l in ipairs(CT.AreaLines({ Refresh = function() end }, "out")) do if l.label == "Mob or player name" then line = l end end
  ok(line and line.on, "the area's menu has the name, ticked")
  line.fn()
  hit.amount = 134
  CT.EV:Fire("outSpell", hit)
  ok(LiveText("134 (Shoot)") and db.names, "unticked: no name here, the others keep theirs")
  db.areas.out.names, db.events.outSpell.area, db.names, db.spellNames = nil, ka, kn, ks
  CT:Clear()
end
-- areas of your own
do
  local db = B.db.sct
  local key = CT:NewArea(100, 50)
  ok(key and db.areas[key] and CT.panels[key] and pfUI.movables[CT.panels[key]:GetName()], "a new area: settings, its box, Move Frames")
  CT:RenameArea(key, " My |crits ")
  ok(CT.AREA_LABEL[key] == "My crits", "it takes a name (" .. tostring(CT.AREA_LABEL[key]) .. ")")
  CT:Send("honor", key)
  CT.EV:Fire("honor", { amount = 77 })
  ok(LiveText("+77 Honor") and LiveText("+77 Honor").areaKey == key, "a message sent there shows there")
  CT:Unsend("honor")
  ok(not db.events.honor.on, "unticked: off")
  CT.EV:Fire("honor", { amount = 78 })
  ok(not LiveText("+78 Honor"), "and it shows nowhere")
  CT:Send("honor", key)
  CT:Send("outSpell", key)
  CT:RemoveArea(key)
  ok(not db.areas[key] and db.events.honor.area == "note" and db.events.outSpell.area == "plate" and not LiveText("+77 Honor")
    and not pfUI.movables[CT.panels[key]:GetName()], "removed: its messages and texts are gone from it")
  CT:Show("lost", 1, 1, 1, key, {})
  ok(LiveText("lost") and LiveText("lost").areaKey == "out", "a message still naming it goes to Outgoing")
  local n = 0
  while CT:NewArea() do n = n + 1 end
  ok(n == CT.MAX_OWN, "up to " .. n .. " areas of your own")
  for i = n, 1, -1 do CT:RemoveArea(db.own[i]) end
  ok(table.getn(db.own) == 0 and not CT:CanRemove("inc") and not CT:CanRemove("note"), "all gone again; the usual three stay")
  local healWas = db.events.inHeal.area
  CT:RemoveArea("heal")
  local has
  for _, k in ipairs(CT.AREA_ORDER) do if k == "heal" then has = true end end
  ok(not has and db.events.inHeal.area == "inc", "Healing can go: heals show in Incoming")
  CT:BringHealing()
  ok(db.events.inHeal.area == "heal" and db.areas.heal.enabled, "and come back")
  db.events.inHeal.area = healWas
  CT:Clear()
end
-- the move to the new standard, once
do
  local db = B.db.sct
  local keep = {}
  local function Copy(t) local c = {} for k, v in pairs(t) do c[k] = type(v) == "table" and Copy(v) or v end return c end
  local saved = Copy(db)
  local function Reset() for k in pairs(db) do db[k] = nil end for k, v in pairs(Copy(B.DEFAULTS.sct)) do db[k] = v end end
  Reset()
  db.events.killBlow.big, db.events.killBlow.crit = true, true
  CT.Upgrade()
  ok(CT.CurrentLook() == "clean" and not db.events.killBlow.big and not db.critLook.glow, "never changed: Clean, and no big killing blow")
  Reset()
  CT.ApplyLook("msbt")
  CT.Upgrade()
  ok(CT.CurrentLook() == "msbt", "a look you picked stays")
  Reset()
  db.areas.out.size = 26
  CT.Upgrade()
  ok(db.areas.out.size == 26 and db.critLook.glow, "your own mix stays")
  CT.ApplyLook("clean")
  CT.ApplyLook("octo")
  ok(CT.CurrentLook() == "octo" and db.critLook.glow and db.spellNames, "and the old standard is one click away")
  for k in pairs(db) do db[k] = nil end
  for k, v in pairs(saved) do db[k] = v end
  CT:Order()
end
local sBefore = table.getn(Mock.sounds)
CT.PlaySound("gun1")
ok(Mock.sounds[sBefore + 1] == "Sound\\Item\\Weapons\\Gun\\GunFire01.wav", "gunshot sound")
B.db.sct.mySounds[2] = "finishhim.mp3"
CT.PlaySound("my2")
ok(Mock.sounds[sBefore + 2] == pfUI_DIR .. "img\\sct\\sounds\\custom\\finishhim.mp3", "your own sound file")
CT.PlaySound("my3")
ok(table.getn(Mock.sounds) == sBefore + 2, "an empty sound slot plays nothing")
B.db.sct.killSound = "ragslay"
local nSounds = 0
for i = 1, table.getn(CT.SOUNDS) do if CT.SOUNDS[i].key then nSounds = nSounds + 1 end end
ok(nSounds >= 50, nSounds .. " sounds to pick from")

-- ---------------------------------------------------------------- nameplates: merging, stacking, edge
CT:Clear()
plate.shown = true
Mock.target = FOE
Fire("AUTO_ATTACK_SELF", ME, FOE, 300, 0, 1, 1, 0, 0, 0)
Fire("AUTO_ATTACK_SELF", ME, FOE, 200, 0, 1, 1, 0, 0, 0)
ok(LiveText("500 x2") and not LiveText("300"), "the same swing twice on one plate adds up")
Tick(0.5)
Fire("AUTO_ATTACK_SELF", ME, FOE, 111, 0, 1, 1, 0, 0, 0)
ok(LiveText("111") and LiveText("500 x2"), "after the merge window: a new text")
B.db.sct.plates.hit = "vertical"
CT:Clear()
CT:Show("first", 1, 1, 1, "plate", { guid = FOE, target = true })
CT:Show("second", 1, 1, 1, "plate", { guid = FOE, target = true })
local o1, o2 = LiveText("first"), LiveText("second")
ok(o1 and o2 and o1.start < o2.start, "lines on a plate stack instead of overlapping")
-- (1 Nov 2026) two texts at once in one screen area on opposite sides stack too
CT:Clear()
CT:Show("tick one", 0, 1, 0, "healing", {})
local t1 = LiveText("tick one")
if t1 then t1.side = -t1.side end
CT:Show("tick two", 0, 1, 0, "healing", {})
local t2 = LiveText("tick two")
ok(t1 and t2 and t1.lane == t2.lane and t1.start < t2.start, "two texts at once in one area keep a line apart, whatever their side")
-- (22 Dec 2026, user's picture: "300 (Corruption)" on top of a crit) hits and crits in one line never meet
do
  local db = B.db.sct
  local X = db.areas.extra
  local keep, L = {}, {}
  for k, v in pairs(X) do keep[k] = v end
  for k, v in pairs(db.critLook) do L[k] = v end
  X.enabled, X.anim, X.dir, X.feel, X.size, X.crit, X.critPath, X.critOwn = true, "vertical", "up", "steady", 20, "sticky", "same", nil
  X.critScale, X.time, X.height, X.lean = 1.5, 2.4, 180, nil
  db.critLook.hold = 1.25
  CT:Clear()
  local least = 999
  for i = 1, 24 do
    CT:Show("n" .. i, 1, 1, 1, "extra", { crit = math.mod(i, 3) == 0 })
    for t = 1, 3 do
      Tick(.1)
      local list = {}
      for n = 1, CT.nlive do table.insert(list, CT.live[n]) end
      table.sort(list, function(a, b) return a.ly < b.ly end)
      for n = 2, table.getn(list) do
        least = math.min(least, list[n].ly - list[n - 1].ly - (list[n].size + list[n - 1].size) / 2)
      end
    end
  end
  ok(least > -1 and least < 900, "a mix of hits and crits: every line clear of the next (closest gap " .. string.format("%.1f", least) .. ")")
  -- a place's own glow and crit colour
  CT:Clear()
  db.critLook.glow, db.critLook.tint = false, false
  CT:Show("g1", 1, 0, 0, "extra", { crit = true })
  ok(not LiveText("g1").hasGlow, "no glow, as Looks and letters says")
  X.glow, X.glowSize = "crit", 2
  CT:Show("g2", 1, 0, 0, "extra", { crit = true })
  CT:Show("g3", 1, 0, 0, "extra", {})
  ok(LiveText("g2").hasGlow and not LiveText("g3").hasGlow, "Crits only: just the crit glows")
  X.glow = "all"
  CT:Show("g4", 1, 0, 0, "extra", {})
  ok(LiveText("g4").hasGlow, "Every message: a hit glows")
  X.glow, db.critLook.glow = "none", true
  CT:Show("g5", 1, 0, 0, "extra", { crit = true, big = true })
  ok(not LiveText("g5").hasGlow, "No glow: not even a big crit")
  X.critTint, X.critR, X.critG, X.critB = "own", 0, 1, 0
  local r, g = CT.CritColour(X, 1, 0, 0)
  ok(r == 0 and g == 1, "a crit colour of its own")
  X.critTint, db.critLook.tint = "msg", true
  ok(CT.CritColour(X, 1, 0, 0) == 1, "the message's colour, also when all crits have theirs")
  for k in pairs(X) do X[k] = nil end
  for k, v in pairs(keep) do X[k] = v end
  for k, v in pairs(L) do db.critLook[k] = v end
  CT:Clear()
end
-- the notification area: a big crit message (killing blow) and a normal one take lines
do
  local note = B.db.sct.areas.note
  if note and note.anim == "static" then
    CT:Clear()
    CT:Show("xp line", 1, 1, 0, "note", {})
    CT:Show("killing blow", 1, 0, 0, "note", { crit = true, big = true })
    local x, k = LiveText("xp line"), LiveText("killing blow")
    ok(x and k and x.move == "static" and k.move == "static" and x.slot ~= k.slot,
      "a killing blow and an XP line in the notification area take separate lines")
  end
end
-- two areas placed on one spot share the lane (a mana gain and a heal of one tick)
do
  local areas = B.db.sct.areas
  local h, i = areas.heal, areas.inc
  if h and i and h.x and i.x then
    local kx, ky = i.x, i.y
    i.x, i.y = h.x, h.y
    CT:Clear()
    CT:Show("mana tick", 0, 0, 1, "heal", {})
    CT:Show("heal tick", 0, 1, 0, "inc", {})
    local m, hh = LiveText("mana tick"), LiveText("heal tick")
    ok(m and hh and m.lane == hh.lane and m.start < hh.start, "texts from two areas on one spot keep a line apart")
    i.x, i.y = kx, ky
  end
end
B.db.sct.plates.hit = "fountain"
-- a plate at the left edge of the screen: its text stays inside
plate.GetCenter = function() return 2, 300 end
plate.GetTop = function() return 300 end
-- the game's anchoring for CT:Measure's probe (point of the frame it is pinned to; tests\sct-motion.lua has the full one)
-- Like 1.12 it answers from the probe's LAST layout: re-pinned to another frame, the first read is still the old
-- frame's spot (16 Dec 2026, FilotiKilla on 1.4.72: one shared probe made 2+ plates read as off screen).
function CT_TestProbeCenter(self)
  local p = self.point
  local f = p and p[2]
  local fresh
  -- CT_TestUnits: a client that reads every probe in other units than GetWidth (4K, 16 Dec 2026) - corners included
  local k = CT_TestUnits or 1
  if f == pfCombatTextContainer then
    local w, h = f.w or 1024, f.h or 768
    if p[3] == "TOPRIGHT" then fresh = { w * k, h * k } elseif p[3] == "BOTTOMLEFT" then fresh = { (p[4] or 0) * k, (p[5] or 0) * k } end
    if fresh then return fresh[1], fresh[2] end
  elseif f and f.GetCenter then
    local cx, cy = f:GetCenter()
    if cx and p[3] == "TOP" then cy = f.GetTop and f:GetTop() end
    if cx and cy then
      local fs = f.trueScale or (f.GetEffectiveScale and f:GetEffectiveScale()) or 1
      local cs = pfCombatTextContainer.trueScale or 1
      fresh = { cx * fs / cs * k, cy * fs / cs * k }
    end
  end
  local key = tostring(f) .. (p and p[3] or "")
  local out = fresh
  if self.laidKey and self.laidKey ~= key then out = self.laid end
  self.laidKey, self.laid = key, fresh
  if out then return out[1], out[2] end
  return nil
end
CT.OnProbe = function(pr) pr.GetCenter = CT_TestProbeCenter end
for _, pr in pairs(plate.pfctProbes or {}) do CT.OnProbe(pr) end -- made by earlier tests
for _, pr in pairs(pfCombatTextContainer.pfctProbes or {}) do CT.OnProbe(pr) end
plate.GetEffectiveScale = function() return 1 end
pfCombatTextContainer.GetEffectiveScale = function() return 1 end
pfCombatTextContainer.w, pfCombatTextContainer.h = 1024, 768
CT:Show("edge", 1, 1, 1, "plate", { guid = FOE, target = true })
local oe = LiveText("edge")
-- (16 Dec 2026) it stays hung on its plate (moving the whole path in), never placed in screen coordinates
ok(oe and oe.fs.point and oe.fs.point[2] == oe.anchor and oe.anchor ~= pfCombatTextContainer and oe.fs.point[4] >= 8,
  "text of a plate at the screen edge stays on screen (x " .. tostring(oe and oe.fs.point and oe.fs.point[4]) .. ")")
-- (20 Dec 2026, Antimuggles' video) the unit dies: its plate goes in the same frame, the texts stay and finish
do
  CT:Clear()
  local px, py = 400, 300
  plate.GetCenter = function() return px, py end
  plate.GetTop = function() return py end
  local gw = pfCombatTextContainer.GetWidth
  -- (units 0.6 with a width that says otherwise: Antimuggles' "the text shifts to the left" on 1.4.91)
  for _, units in ipairs({ 1, 2, 0.6 }) do
    CT_TestUnits, CT.plateScanAt = units, -10 -- (the plate was hidden just now: look again)
    if units == 0.6 then pfCombatTextContainer.GetWidth = function() return 1024 * 0.6 end end
    CT:Show("last-1", 1, 1, 1, "plate", { guid = FOE, target = true })
    local o = LiveText("last-1")
    local up = o.fs.point[5]
    local vis = plate.IsVisible
    plate.IsVisible = function() return false end
    ok(CT:Step(o, GetTime()) and o.plate.seat and o.fs.point[2] == pfCombatTextContainer and o.fs.point[3] == "BOTTOMLEFT", "plate gone: the number stays up, on the spot its plate had")
    ok(math.abs(o.fs.point[4] - px) < 1 and math.abs(o.fs.point[5] - (py + up)) < 1,
      "at the same place on the screen (" .. tostring(o.fs.point[4]) .. ", " .. tostring(o.fs.point[5]) .. ")")
    CT:Show("killing blow", 1, 1, 1, "plate", { guid = FOE, target = true, crit = true })
    local k = LiveText("killing blow")
    ok(k and k.plate == o.plate and k.lane == o.lane, "the killing blow shows there too, in the same column")
    ok(not CT:Step(o, o.start + o.dur + 1), "and they end in their own time")
    CT.seats[FOE].at = GetTime() - 2
    CT:Clear()
    CT.seats[FOE] = nil
    local fb = B.db.sct.plates.fallback
    B.db.sct.plates.fallback = "out"
    CT:Show("no plate", 1, 1, 1, "plate", { guid = FOE, target = true })
    ok(LiveText("no plate") and not LiveText("no plate").plate, "a unit that never had a plate: the scrolling area, as before")
    B.db.sct.plates.fallback = fb
    plate.IsVisible = vis
    pfCombatTextContainer.GetWidth = gw
    CT:Clear()
  end
  CT_TestUnits = nil
  -- dead in one hit: the plates on screen are noted while you fight
  CT.plateScanAt = -10
  local reg, uac = pfUI.nameplates.registry, _G.UnitAffectingCombat
  pfUI.nameplates.registry = { [plate] = plate }
  _G.UnitAffectingCombat = function() return true end
  CT:NoteSeats()
  ok(CT:LastSeat(FOE) and CT:LastSeat(FOE).x == px, "every plate on screen is noted, for a mob dead in one hit")
  pfUI.nameplates.registry, _G.UnitAffectingCombat = reg, uac
  CT:Clear()
end
plate.GetCenter, plate.GetTop, plate.GetEffectiveScale = nil, nil, nil
CT:Clear()

-- ---------------------------------------------------------------- teammates' damage on nameplates
local MATE = "0x00000000000000F1"
local mate = Mock.Enemy(MATE, "Buddy", "PALADIN", 5, 5, { faction = "Horde" })
Mock.units.party1 = mate
Mock.party = 1
Fire("PARTY_MEMBERS_CHANGED")
ok(CT.EV.team[MATE] and CT.EV.team[MATE].class == "PALADIN", "party member in the teammates list")
Fire("AUTO_ATTACK_OTHER", MATE, FOE, 420, 0, 1, 1, 0, 0, 0)
local om = LiveText("420")
ok(om and om.team and om.plate == plate and om.px == B.db.sct.team.x, "teammate's swing on the enemy's plate, beside yours")
Fire("SPELL_DAMAGE_EVENT_OTHER", FOE, MATE, 20925, 600, "0,0,0", 2, 1, "0,0,0,0")
ok(LiveText("600") and LiveText("600").crit, "teammate's spell crit")
Fire("SPELL_DAMAGE_EVENT_OTHER", FOE, MATE, 172, 77, "0,0,0", 0, 5, "0,0,0,3")
ok(not LiveText("77"), "their damage over time stays hidden by default")
Fire("SPELL_MISS_OTHER", MATE, FOE, 133, 3)
ok(not LiveText("Dodge"), "their misses stay hidden by default")
Fire("AUTO_ATTACK_OTHER", MATE, FOE2, 777, 0, 1, 1, 0, 0, 0)
ok(not LiveText("777"), "teammate's hit on an enemy without a plate: nothing on screen")
local OUTSIDER = "0x00000000000000F2"
Mock.Enemy(OUTSIDER, "Outsider", "MAGE", 6, 6, { faction = "Horde" })
Fire("AUTO_ATTACK_OTHER", OUTSIDER, FOE, 313, 0, 1, 1, 0, 0, 0)
ok(not LiveText("313"), "strangers' hits are not shown")
B.db.sct.team.names = "outsider, someone"
CT.EV:Roster()
Fire("AUTO_ATTACK_OTHER", OUTSIDER, FOE, 314, 0, 1, 1, 0, 0, 0)
ok(LiveText("314"), "a named player's hits are shown")
B.db.sct.team.on = false
Fire("AUTO_ATTACK_OTHER", MATE, FOE, 999, 0, 1, 1, 0, 0, 0)
ok(not LiveText("999"), "teammates switch off")
B.db.sct.team.on, B.db.sct.team.names = true, ""
CT:Clear()


-- spells left out (9 Nov 2026): a hidden spells list, damage procs (not in
-- the spellbook) hidden, the spells seen lately
do
  local EV, db = CT.EV, B.db.sct
  local keepArea, keepMerge = db.events.outSpell.area, db.merge
  db.events.outSpell.area, db.merge = "out", false
  EV.book, EV.bookSize = { ["Shadow Bolt"] = true }, 1
  EV.recent = {}
  CT:Clear()
  EV:Fire("outSpell", { amount = 4101, spell = "Fire Strike" })
  ok(LiveText("4101") and EV.recent[1] and EV.recent[1].name == "Fire Strike" and EV.recent[1].proc,
    "a proc shows by default and is listed as seen lately (a proc)")
  EV.ListSet("hideSpells", "fire strike", true)
  ok(db.hideSpells == "fire strike", "/sct hide adds to the list")
  EV:Fire("outSpell", { amount = 4102, spell = "Fire Strike" })
  ok(not LiveText("4102"), "a hidden spell's numbers are left out (any case)")
  EV:Fire("inSpell", { amount = 4103, spell = "Fire Strike" })
  ok(not LiveText("4103"), "...done to you too")
  EV.ListSet("hideSpells", "Fire Strike", false)
  ok(db.hideSpells == "", "/sct show takes it off")
  db.hideProcs = true
  EV:Fire("outSpell", { amount = 4104, spell = "Lightning Strike" })
  EV:Fire("outSpell", { amount = 4105, spell = "Shadow Bolt" })
  ok(not LiveText("4104") and LiveText("4105"), "procs hidden: a spell not in your spellbook is left out, your own spell is not")
  db.keepProcs = "Lightning Strike"
  EV:Fire("outSpell", { amount = 4106, spell = "Lightning Strike" })
  ok(LiveText("4106"), "a proc kept on purpose still shows")
  EV.bookSize = 0
  db.keepProcs = ""
  EV:Fire("outSpell", { amount = 4107, spell = "Lightning Strike" })
  ok(LiveText("4107"), "spellbook not read yet: nothing counts as a proc")
  ok(not EV.Ignored("buffGain", "Fire Strike") and not EV.Ignored("outMelee", "Lightning Strike"), "buffs and melee are never hidden as procs")
  db.hideProcs, db.events.outSpell.area, db.merge = false, keepArea, keepMerge
  CT:Clear()
end

-- (23 Nov 2026, Javelin: "a specific default button ... set colors manually by a string like #11111") colour pickers:
-- hex box, Default, right-click on a swatch
do
  local W = pfUI.octoui.W
  local r, g, b = W.FromHex("#ff8000")
  ok(r == 1 and math.abs(g - 128 / 255) < 1e-6 and b == 0 and W.FromHex("f80") and not W.FromHex("#12345") and not W.FromHex("zzzzzz"),
    "hex colours read (#rrggbb, #rgb), others refused")
  ok(W.Hex(1, 0.5, 0) == "#ff8000", "and written back (" .. W.Hex(1, 0.5, 0) .. ")")
  local cr, cg, cb, ca = W.ColorOf("0.2,0.4,0.6,0.8")
  ok(cr == 0.2 and cb == 0.6 and ca == 0.8 and not W.ColorOf(nil), "a saved colour string reads as a colour")
  ok(W.pickerStrip and W.pickerStrip.box and W.pickerStrip.def, "every colour picker has the hex box and Default")
  ok(pfUI.ConfigDefault(pfUI_config.appearance.border, "background") == "0,0,0,1",
    "UpsiUI's defaults are known per setting (" .. tostring(pfUI.ConfigDefault(pfUI_config.appearance.border, "background")) .. ")")
  W.PickerDefault("0.1,0.2,0.3,1")
  local d = ColorPickerFrame.octoDefault
  ok(d and d[1] == 0.1 and d[3] == 0.3, "the opener's default goes to the Default button")
  W.PickerDefault(nil)
  ok(ColorPickerFrame.octoDefault == nil, "no default: no button")
  -- (3 Dec 2026) the picker says what it edits, shows Was / Now, palettes and recent colours
  local s = W.pickerStrip
  ok(s.what and s.was and s.now and s.recent and s.Recent and s.Opened, "picker panel has EDITING, Was, Now and Recent")
  W.PickerWhat("Nameplates > Friendly players")
  ok(ColorPickerFrame.octoWhat == "Nameplates > Friendly players", "the opener says what is being edited")
  local where = W.ColorWhere({ title = "Nameplates", cur = { title = "Bar colours" } }, "Friendly players")
  ok(string.find(where, "Nameplates", 1, true) and string.find(where, "Bar colours", 1, true)
    and string.find(where, "Friendly players", 1, true), "EDITING reads page > card > setting (" .. where .. ")")
  local keep = pfUI_cache
  pfUI_cache = {}
  for i = 1, 12 do W.PickerRemember(i / 12, 0, 0) end
  W.PickerRemember(1 / 12, 0, 0)
  local list = pfUI_cache.octopicker.recent
  ok(table.getn(list) == 10 and math.abs(list[1][1] - 1 / 12) < 1e-6 and math.abs(list[2][1] - 1) < 1e-6,
    "Recent keeps the last 10 colours, newest first, no doubles (" .. table.getn(list) .. ")")
  pfUI_cache = keep
end

-- (16 Dec 2026) every movement over time, on a plate and on screen, and every Over plates setting (tests\sct-motion.lua)
dofile("tests/sct-motion.lua")(B, CT, Tick, FOE, plate)
-- crit looks: only Blizzard leaves "Only the number" on
do
  local L = B.db.sct.critLook
  local keep = L.numberOnly
  L.numberOnly = true
  if CT.CritPreset then CT.CritPreset("loud") ok(L.numberOnly == false, "a crit look other than Blizzard turns Only the number off") end
  L.numberOnly = keep
end
-- (17 Dec 2026) layout mode on a combat text area: the wheel scales the text and the area (never the frame), a typed
-- height leaves the width, and the place stays
do
  local f = CT.panels.inc
  local a = CT:AreaDB("inc")
  local ks, kw, kh, kx, ky = a.size, a.width, a.height, a.x, a.y
  a.size, a.width, a.height = 20, 140, 180
  f:ScaleTo(1.5)
  ok(a.size == 30 and a.width == 210 and a.height == 270 and f:GetScale() == 1, "ScaleTo scales the text and area, frame scale stays 1")
  f:SizeTo(nil, 100)
  ok(a.width == 210 and a.height == 100, "SizeTo with a height only keeps the width")
  ok(a.x == kx and a.y == ky, "resizing keeps the area's place")
  a.size, a.width, a.height = ks, kw, kh
  CT:PlaceArea("inc")
end
-- (24 Dec 2026, Lo5t1ncyb3r) Delay my hits: your own hits wait, everything else shows at once; the skull goes with the
-- hit that killed, not with the one before it
do
  local db, EV = B.db.sct, CT.EV
  local keep = { db.hitDelay, db.killStyle, db.merge, db.minDamage, db.critLook.numberOnly }
  local on, area = db.events.outMelee.on, db.events.outMelee.area
  db.killStyle, db.merge, db.minDamage, db.critLook.numberOnly = "number", false, 0, false
  db.events.outMelee.on, db.events.outMelee.area = true, "out"
  local function Hit(n) EV:Fire("outMelee", { amount = n, name = "Punchbag", guid = FOE }) end
  CT:Clear() EV.held, EV.kills, EV.lastOut, EV.nLast = {}, {}, {}, 0
  db.hitDelay = 0
  Hit(7101)
  ok(LiveText("7101"), "delay 0: a hit shows at once")
  db.hitDelay = .4
  Hit(7102)
  EV:Fire("inMelee", { amount = 7103, name = "Punchbag" })
  ok(not LiveText("7102") and LiveText("7103"), "delay .4: your hit waits, a hit on you does not")
  Tick(.2)
  ok(not LiveText("7102"), "still waiting after .2 s")
  EV:Fire("killBlow", { name = "Punchbag" })
  Tick(.3)
  local o, first = LiveText("7102"), LiveText("7101")
  ok(o and o.kill and not (first and first.kill), "it shows after .4 s and carries the skull, the hit before it does not")
  db.minDamage = 9000
  Hit(7104)
  EV:Fire("killBlow", { name = "Punchbag" })
  Tick(.5)
  ok(not LiveText("7104") and LiveText("Killing Blow"), "a killing hit left out by a filter: the killing blow is a line")
  db.minDamage, db.merge = 0, true
  EV:Add("outMelee", { amount = 7105, name = "Punchbag", guid = FOE })
  Tick(db.mergeTime + .12)
  ok(LiveText("7105"), "time spent adding hits up counts towards the delay")
  Hit(7106)
  B:Fire("OBG_ZONE")
  Tick(.6)
  ok(not LiveText("7106") and not EV.held[1], "a loading screen drops what still waits")
  db.hitDelay, db.killStyle, db.merge, db.minDamage, db.critLook.numberOnly = keep[1], keep[2], keep[3], keep[4], keep[5]
  db.events.outMelee.on, db.events.outMelee.area = on, area
  CT:Clear()
end

-- (28 Dec 2026, Eldriq) looted items: their quality's colour, their icon, the lowest quality shown
do
  local EV = CT.EV
  local db = B.db.sct
  local ev = db.events.loot
  local keep = { db.lootColor, db.lootIcon, db.lootMin, db.icons, ev.on, ev.area, rawget(_G, "GetItemInfo") }
  local TEX = "Interface\\Icons\\INV_Test_Loot"
  local show = CT.Show
  CT.Show = function(self, text, r, g, b, where, opts) local o = show(self, text, r, g, b, where, opts) if o then o.shown = { r, g, b } end return o end
  local function Is(o, r, b) return math.abs(o.shown[1] - r) < .01 and math.abs(o.shown[3] - b) < .01 end
  _G.GetItemInfo = function(id) if id == 2589 then return "Linen Cloth", "item:2589", 1, 5, "Trade Goods", "Cloth", 20, "", TEX end end
  ev.on, ev.area, db.icons = true, "note", false
  local function Loot(hex, name, id, tail) Fire("CHAT_MSG_LOOT", "You receive loot: |cff" .. hex .. "|Hitem:" .. id .. ":0:0:0|h[" .. name .. "]|h|r" .. (tail or ".")) end
  CT:Clear()
  db.lootColor, db.lootIcon, db.lootMin = false, false, 0
  Loot("0070dd", "Plain Blue", 2589)
  local o = LiveText("+Plain Blue")
  ok(o and not o.hasIcon and Is(o, ev.r, ev.b), "switched off: looted items look as before")
  CT:Clear()
  db.lootColor, db.lootIcon = true, true
  Loot("0070dd", "Blue Thing", 2589, "x3.")
  o = LiveText("+Blue Thing x3")
  ok(o and Is(o, 0, 221 / 255), "a blue item is blue")
  ok(o and o.hasIcon and o.icon:GetTexture() == TEX, "...with its icon, though spell icons are off")
  Loot("1eff00", "Unknown Green", 99999)
  o = LiveText("+Unknown Green")
  ok(o and not o.hasIcon, "an item the game cannot name yet: no icon, no error")
  CT:Clear()
  db.lootMin = 2
  Loot("9d9d9d", "Grey Thing", 1) Loot("ffffff", "White Thing", 2) Loot("1eff00", "Green Thing", 3) Loot("123456", "Odd Thing", 4)
  ok(not LiveText("Grey Thing") and not LiveText("White Thing"), "below the lowest quality: not shown")
  ok(LiveText("Green Thing") and LiveText("Odd Thing"), "...from it on, and a colour nobody knows: shown")
  CT:Clear()
  db.lootMin = 0
  EV:LootDemo()
  ok(LiveText("Broken Fang") and LiveText("Linen Cloth x3") and LiveText("Feet of the Lynx"), "the options show three samples")
  ev.on = false CT:Clear() EV:LootDemo()
  ok(not LiveText("Broken Fang"), "...none while the message is off")
  CT.Show = show
  db.lootColor, db.lootIcon, db.lootMin, db.icons, ev.on, ev.area, _G.GetItemInfo = keep[1], keep[2], keep[3], keep[4], keep[5], keep[6], keep[7]
  CT:Clear()
end
