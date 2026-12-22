-- The savings of 21 Dec 2026 ("super optimize"): the same answers, asked for less often.
local ok = octo_ok
local M, AB = pfUI.meters, pfUI.barsOcto

-- meters: endings in brackets are still read, plain lines skip the search for them
if M and M.Read then
  local r = M.Read("CHAT_MSG_COMBAT_SELF_HITS", "You hit Hogger for 45.")
  ok(r and r.amt == 45 and not r.glancing, "a plain hit reads")
  r = M.Read("CHAT_MSG_COMBAT_SELF_HITS", "You hit Hogger for 45. (glancing)")
  ok(r and r.amt == 45 and r.glancing, "a glancing hit reads as one")
  r = M.Read("CHAT_MSG_COMBAT_CREATURE_VS_SELF_HITS", "Hogger hits you for 45. (5 absorbed)")
  ok(r and r.amt == 45 and r.src == "Hogger", "an absorbed part is cut off the line")
end

-- plates: a hit that is no crit is not read a second time
local Fx = pfUI.platesFx or (pfUI.plates and pfUI.plates.Fx)
if Fx and Fx.CritTarget and M and M.Read then
  local real, reads = M.Read, 0
  M.Read = function(e, m) reads = reads + 1 return real(e, m) end
  ok(Fx.CritTarget("CHAT_MSG_COMBAT_SELF_HITS", "You hit Hogger for 45.") == nil and reads == 0, "a plain hit costs no second read")
  ok(Fx.CritTarget("CHAT_MSG_COMBAT_SELF_HITS", "You crit Hogger for 90.") == "Hogger" and reads == 1, "a melee crit names its target")
  ok(Fx.CritTarget("CHAT_MSG_SPELL_SELF_DAMAGE", "Your Fireball crits Hogger for 500 Fire damage.") == "Hogger", "a spell crit too")
  M.Read = real
else
  ok(false, "plate effects found")
end

-- incoming heals: nothing on the way costs one question
do
  local P = pfUI.api.libpredict
  local keep = UnitIsDeadOrGhost
  local asked, keepN = 0, UnitName
  _G.UnitName = function(u) return u and "Nobodyhere" end
  _G.UnitIsDeadOrGhost = function(u) asked = asked + 1 return keep(u) end
  ok(P:UnitGetIncomingHeals("player") == 0 and asked == 0, "no heal on the way: no more is asked")
  ok(P:UnitGetIncomingHeals(nil) == 0 and P:UnitHasIncomingResurrection(nil) == nil, "no unit is no error")
  _G.UnitIsDeadOrGhost = keep
  _G.UnitName = keepN
end

-- button glows: only the buttons that can light up are asked between the full rounds
ok(AB and AB.CanGlow, "bars found")
do
  local bar = pfUI.bars and pfUI.bars[1]
  local b = bar and bar[1]
  local every
  for _, f in ipairs(Mock.frames) do
    if f.octoEvery and f.events and f.events.PLAYER_AURAS_CHANGED and f.scripts.OnEvent then
      local i = debug.getinfo(f.octoEvery, "S")
      if string.find(i.short_src, "actionbar-octo", 1, true) then every = f end
    end
  end
  ok(b and every, "a button and the glow watch")
  local usable, asked = nil, 0
  local keepU, keepS, tex = _G.IsUsableAction, b.IsShown, b.texture
  _G.IsUsableAction = function(id) if id == b.id then asked = asked + 1 return usable end end
  local barShown = bar.IsShown
  bar.IsShown = function() return true end
  b.IsShown = function() return true end
  b.texture = "Interface\\Icons\\Ability_MeleeDamage"
  local function Round(dt)
    Mock.now, Mock.clock = Mock.now + (dt or .25), Mock.clock + (dt or .25)
    every.octoEvery()
  end
  AB.GlowSoon()
  Round() Round(1) Round(2.1)
  asked = 0
  Round()
  ok(asked == 1 and not (b.octoGlow and b.octoGlow:IsShown()), "Overpower not usable: asked once a round, no glow")
  usable = 1
  Round()
  ok(b.octoGlow and b.octoGlow:IsShown(), "usable: it glows on the next round")
  usable = nil
  Round()
  ok(not b.octoGlow:IsShown(), "and stops when it is not")
  -- another spell on the button: nothing to ask
  b.texture = "Interface\\Icons\\Spell_Fire_Fireball"
  AB.GlowSoon()
  Round()
  Round(3)
  asked = 0
  Round()
  ok(asked == 0, "a spell that never lights up is not asked for")
  _G.IsUsableAction, b.texture, b.IsShown, bar.IsShown = keepU, tex, nil, nil
  if rawget(b, "IsShown") == nil and not b.IsShown then b.IsShown, bar.IsShown = keepS, barShown end
  AB.GlowSoon()
end

-- unit frames: a scan that answers for all frames, and a direct call that asks the game itself
do
  local f = pfUI.uf.player
  if f and f.UpdateVisibility then
    f:UpdateVisibility()
    ok(f.octoUnitStr == "player", "the frame's unit name is kept")
    local l, i = f.label, f.id
    f.label, f.id = "party", 2
    f:UpdateVisibility()
    ok(f.octoUnitStr == "party2", "and changes with its unit")
    f.label, f.id = l, i
    f:UpdateVisibility()
  end
end

-- a macro glows for the spell it casts, and only while that is usable (the client calls every macro usable)
do
  local kT, kC, kU, kM, kI, kR = rawget(_G, "GetActionText"), rawget(_G, "C_Spell"), rawget(_G, "C_UnitAuras"), rawget(_G, "GetMacroInfo"), rawget(_G, "GetMacroIndexByName"), rawget(_G, "CleveRoids")
  local kA = rawget(_G, "GetActionInfo")
  local body, usable = "#showtooltip\n/cast [stance:1,harm] Overpower(Rank 2); Slam", nil
  _G.CleveRoids, _G.GetActionInfo = nil, function() return nil end
  _G.GetActionText = function(s) if s == 77 then return "Op" end return kT and kT(s) end
  _G.GetMacroIndexByName = function() return 4 end
  _G.GetMacroInfo = function() return "Op", "x", body end
  ok(AB.MacroSpell(77) == "Overpower", "the macro's spell: " .. tostring(AB.MacroSpell(77)))
  body = "#showtooltip Arcane Surge\n/cast Frostbolt"
  ok(AB.MacroSpell(77) == "Arcane Surge", "#showtooltip names it first")
  _G.C_UnitAuras, _G.C_Spell = nil, nil
  ok(AB.Usable(77, "a1") == false, "without ClassicAPI a macro does not glow all the time")
  _G.C_UnitAuras, _G.C_Spell = kU or {}, { IsSpellUsable = function(n) return n == "arcane surge" and usable end }
  ok(AB.Usable(77, "a1") == false, "its spell not usable: dark")
  usable = true
  ok(AB.Usable(77, "a1") == true, "its spell usable: it glows")
  _G.GetActionText, _G.C_Spell, _G.C_UnitAuras, _G.GetMacroInfo, _G.GetMacroIndexByName, _G.CleveRoids, _G.GetActionInfo = kT, kC, kU, kM, kI, kR, kA
end

-- (21 Dec 2026) the calmer options window
do
  local O = pfUI.octoui and pfUI.octoui.Options
  local W = pfUI.octoui and pfUI.octoui.W
  if ok(O and O.frame and W, "the options window is there") ~= false and O and O.frame then
    pfUI.gui:Show()
    -- the power sign: only under the mouse while on, always (red) while off
    local grp
    for _, g in ipairs(O.groups) do if g.name == "Action Bars" then grp = g end end
    local real, alpha = O.PowerOn, nil
    local keepSet = grp.power.dot.SetVertexColor
    grp.power.dot.SetVertexColor = function(_, r, g, b, a) alpha = a end
    O.PowerOn = function() return true end
    O:RowOver(grp, nil) ok(alpha == 0, "a section that is on: no sign")
    O:RowOver(grp, true) ok(alpha == 1, "the mouse on its row: the sign shows")
    O.PowerOn = function() return false end
    O:RowOver(grp, nil) ok(alpha == 1, "a section that is off keeps its red sign")
    O.PowerOn, grp.power.dot.SetVertexColor = real, keepSet
    O:PaintPower()
    -- the Blizzard strip: the first tab, and every tab while something is the game's
    O:Select("o:abgeneral") ok(O.swap:IsShown(), "Action Bars, first tab: the strip")
    O:Select("o:abbuttons") ok(not O.swap:IsShown(), "its other tabs: no strip")
    local BZ = pfUI.blizz
    local isb = BZ.IsBlizz
    BZ.IsBlizz = function() return true end
    O:Select("o:abbars") ok(O.swap:IsShown(), "the game's bars in use: the strip on every tab")
    BZ.IsBlizz = isb
    -- What / Why / How: in the tip, the box only when asked for
    local p = O.pages.abgeneral
    ok(p and p.howLink and p.howLink.guide and p.guide and not p.guide:IsShown(), "How it works holds the three lines, no box")
    W.SetGuides(true) ok(p.guide:IsShown(), "switched on: the box is back")
    W.SetGuides(false) ok(not p.guide:IsShown(), "and gone again")
    -- Settings in Simple: pfUI's old pages are not tabs
    local was = W.IsSimple()
    W.SetSimple(true) O:Select("o:stgeneral")
    local old, n = 0, 0
    for _, b in ipairs(O.groupOf["o:stgeneral"].buttons) do
      if b:IsShown() then n = n + 1 if string.sub(b.key, 1, 2) == "l:" then old = old + 1 end end
    end
    ok(old == 0 and n > 3, "Settings in Simple: " .. n .. " tabs, none of the old pages")
    W.SetSimple(was)
    -- Clean screen while idle
    O:Select("o:home")
    ok(not O.nav["o:home"]:IsShown(), "Home has one page: no tab under its title")
    local F, keep = pfUI_config.framefade, {}
    for k, v in pairs(F) do keep[k] = v end
    ok(F.enable ~= "1", "Clean screen is off until asked for")
    for _, k in ipairs({ "bars", "buffs", "meters", "panels", "chat", "minimap" }) do F["g_" .. k] = "0" end
    pfUI.framefade.Clean(true)
    ok(F.enable == "1" and F.g_bars == "1" and F.g_panels == "1" and F.g_chat == "0" and F.g_minimap == "0", "on: frames, bars, panels; chat and map stay")
    F.g_panels, F.g_buffs, F.g_meters = "0", "0", "0"
    pfUI.framefade.Clean(false) pfUI.framefade.Clean(true)
    ok(F.g_bars == "1" and F.g_panels == "0", "a choice of your own is kept")
    pfUI.framefade.Clean(false)
    ok(F.enable == "0", "and off again")
    for k, v in pairs(keep) do F[k] = v end
    pfUI.gui:Hide()
  end
end

-- Window Scale: the window sizes round the knob, which stays under the mouse
do
  local O = pfUI.octoui and pfUI.octoui.Options
  local ws = O and O.winScale
  ok(ws and ws.pad, "the Window Scale slider has its drag pad")
  if ws and ws.pad then
    local win, kc = O.frame, GetCursorPosition
    local keepS, keepA = win:GetScale(), O.ApplyScale
    local mx, calls = 0, {}
    _G.GetCursorPosition = function() return mx, 500 end
    local real = { GetLeft = rawget(ws, "GetLeft"), GetTop = rawget(ws, "GetTop"), GetBottom = rawget(ws, "GetBottom"), GetWidth = rawget(ws, "GetWidth"),
      wl = rawget(win, "GetLeft"), wt = rawget(win, "GetTop"), e1 = rawget(ws, "GetEffectiveScale"), e2 = rawget(win, "GetEffectiveScale") }
    ws.GetLeft, ws.GetTop, ws.GetBottom, ws.GetWidth = function() return 800 end, function() return 908 end, function() return 892 end, function() return 134 end
    win.GetLeft, win.GetTop = function() return 100 end, function() return 1000 end
    ws.GetEffectiveScale, win.GetEffectiveScale = function() return 1 end, function() return 1 end
    ws.loading = true ws:SetMinMaxValues(.4, 1) ws:SetValue(1) ws.loading = nil
    O.ApplyScale = function(_, s, h) table.insert(calls, { s, h }) end
    mx = 800 + 7 + 120 -- on the knob, at the end
    ws.pad.Begin()
    mx = mx - 40 -- a third of the way back
    ws.pad.Move()
    local c = calls[table.getn(calls)]
    ok(c and math.abs(c[1] - .8) < .001, "40 of 120 px back = 80 %: " .. tostring(c and c[1]))
    -- the held point: the knob at 80 % sits 700 + 7 + 80 in the window, and stays at the mouse
    ok(c and math.abs(c[2][1] - mx) < .01 and math.abs(c[2][3] - 787) < .01 and c[2][4] == 100 and c[2][2] == 900, "the knob is held under the mouse")
    mx = 5000
    ws.pad.Move()
    c = calls[table.getn(calls)]
    ok(c[1] == 1 and math.abs(c[2][1] - 927) < .01, "past the end: full size, and the window does not follow the mouse")
    ws.pad.drag = nil
    ws.GetLeft, ws.GetTop, ws.GetBottom, ws.GetWidth, ws.GetEffectiveScale = real.GetLeft, real.GetTop, real.GetBottom, real.GetWidth, real.e1
    win.GetLeft, win.GetTop, win.GetEffectiveScale = real.wl, real.wt, real.e2
    O.ApplyScale, _G.GetCursorPosition = keepA, kc
    ws.loading = true ws:SetValue(keepS or 1) ws.loading = nil
  end
end

-- (22 Dec 2026, Morlitanan) the pet and stance bars took "no mana" over from whichever of your own buttons was looked at
-- before them: the whole pet bar turned blue in a fight although the pet had its focus
do
  local bars = pfUI.bars
  local own = bars and bars[1] and bars[1][1]
  local pet, stance = bars and bars[12] and bars[12][1], bars and bars[11] and bars[11][1]
  ok(own and pet and stance, "own, stance and pet buttons found")
  if own and pet and stance then
    local keepU, keepS, oomOn, events = _G.IsUsableAction, _G.GetShapeshiftFormInfo, pfUI_config.bars.showoom, bars.usableEvents
    local vis, range, thisWas, eventWas = {}, own.outofrange, _G.this, _G.event
    pfUI_config.bars.showoom, bars.usableEvents, own.outofrange = "1", nil, nil
    local noMana = 1
    _G.IsUsableAction = function() return not noMana and 1 or nil, noMana end
    _G.GetShapeshiftFormInfo = function() return "Interface\\Icons\\Ability_Racial_BearForm", "Bear", nil, 1 end
    for _, b in ipairs({ own, pet, stance }) do vis[b] = rawget(b, "IsVisible") or false b.IsVisible = function() return true end end
    -- the game's "something became usable or not", as it comes with every bit of mana
    local function Tick()
      _G.this, _G.event = bars, "ACTIONBAR_UPDATE_USABLE"
      bars:GetScript("OnEvent")()
      Mock.now = Mock.now + 1
      _G.this = bars
      pcall(bars:GetScript("OnUpdate"))
    end
    Tick()
    Tick()
    ok(own.vertexstate == 2, "no mana: your own button turns blue (" .. tostring(own.vertexstate) .. ")")
    ok(pet.vertexstate == 0, "your mana is out: the pet button keeps its colour (" .. tostring(pet.vertexstate) .. ")")
    ok(stance.vertexstate == 0, "and the stance button too (" .. tostring(stance.vertexstate) .. ")")
    noMana = nil
    Tick()
    ok(own.vertexstate == 0 and pet.vertexstate == 0, "mana back: all as normal")
    for b, v in pairs(vis) do rawset(b, "IsVisible", v or nil) end
    _G.IsUsableAction, _G.GetShapeshiftFormInfo, pfUI_config.bars.showoom, bars.usableEvents = keepU, keepS, oomOn, events
    own.outofrange, _G.this, _G.event = range, thisWas, eventWas
  end
end
