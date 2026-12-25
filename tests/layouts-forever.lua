-- pfUI Octo: the Forever, Forever Classic and Classic layouts (modules/layouts-forever.lua), 24 Dec 2026, run by
-- tests\run.lua: they fit every screen, are written whole, change looks and places only, and go back exactly
local ok = octo_ok
local RL, L, FV = pfUI.readylayouts, pfUI.layouts, pfUI.foreverlayouts
local O = pfUI.octoui and pfUI.octoui.Options
ok(FV and FV.LIST and RL and RL.ForeverPlan, "layouts-forever.lua loaded")
if not FV or not RL or not O then return end
local function Copy(t) if type(t) ~= "table" then return t end local o = {} for k, v in pairs(t) do o[k] = Copy(v) end return o end
if pfUI.gryphons and pfUI.gryphons.MergeTextures then pfUI.gryphons.MergeTextures() end
local COUNT = { FOREVER = 18, FOREVERCLASSIC = 6, CLASSIC = 8 }
local CLASSES = { "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID" }

local all, bad, texts, names, sigs, maps = {}, {}, {}, {}, {}, {}
local forclass = {}
for _, set in ipairs(FV.SETS) do
  ok(table.getn(FV.LIST[set]) == COUNT[set], set .. ": " .. table.getn(FV.LIST[set]) .. " layouts")
  for _, sp in ipairs(FV.LIST[set]) do
    table.insert(all, sp)
    if sp.cls then forclass[sp.cls] = true end
    if texts[sp.text] or names[sp.name] then table.insert(bad, sp.name .. ": combat text or name twice") end
    if string.len(sp.name) > 20 or string.len(sp.about) > 100 then table.insert(bad, sp.name .. ": name or line too long") end
    if not sp.look then table.insert(bad, sp.name .. ": no look") end
    if sp.look and sp.look.ends and not pfUI.gryphons.Art(sp.look.ends) then table.insert(bad, sp.name .. ": no picture " .. sp.look.ends) end
    texts[sp.text], names[sp.name] = true, true
  end
end
for _, c in ipairs(CLASSES) do ok(forclass[c], "a Forever layout for " .. c) end

-- every class, screen, button size: nothing on top of anything, nothing off the screen
local n = 0
local SCREENS = { { 1920, 1080 }, { 2560, 1600 }, { 3440, 1440 }, { 5120, 1440 }, { 1366, 768 }, { 1680, 1050 }, { 1920, 1080, "small" }, { 1920, 1080, "large" }, { 1920, 1080, nil, "yes" } }
local real = RL.ForMe
for _, sp in ipairs(all) do
  for _, class in ipairs(CLASSES) do
    local sc = {}
    for k, v in pairs(sp) do sc[k] = v end
    sc.class = class
    local like = RL.SPECS[class][1]
    sc.main, sc.util, sc.save, sc.track, sc.rows = like.main, like.util, like.save, like.track, string.gsub(sp.rows, "own,", (class == "ROGUE" and "combo,swing," or class == "HUNTER" and "shot," or ""))
    for _, s in ipairs(SCREENS) do
      L.Store().readysize, L.Store().readylevel = s[3], s[4]
      local good, plan = pcall(RL.Plan, sc, s[1], s[2], nil, true)
      local at = sp.name .. " " .. class .. " " .. s[1] .. "x" .. s[2] .. " " .. tostring(s[3] or s[4] or "")
      n = n + 1
      if not good then table.insert(bad, at .. ": " .. tostring(plan)) else
        for i, a in ipairs(plan) do
          if a.x1 < 0 or a.y1 < 0 or a.x2 > s[1] or a.y2 > s[2] or a.x2 <= a.x1 or a.y2 <= a.y1 then table.insert(bad, at .. ": " .. a.id .. " off the screen") end
          for j = i + 1, table.getn(plan) do
            local c = plan[j]
            if a.x1 < c.x2 and c.x1 < a.x2 and a.y1 < c.y2 and c.y1 < a.y2 then table.insert(bad, at .. ": " .. a.id .. " over " .. c.id) end
          end
        end
        -- (the game's: its target hangs on its frame, experience and menu are part of its bar)
        local bars = sp.game and string.find(sp.game, "actionbars", 1, true)
        for _, id in ipairs({ "tot", "xp", "menu" }) do
          if not plan[id] and not (id == "tot" and sp.game or id ~= "tot" and bars) then table.insert(bad, at .. ": no " .. id) end
        end
        for _, id in ipairs({ "player", "target", "cast", "tcast", "bar1", "bar3", "bar5", "bar6", "map", "buffs", "main",
          "textin", "textout", "textheal", "textnote", "bwbars", "bwtext", "chat", "meter1", "quests", "rolls" }) do
          if not plan[id] then table.insert(bad, at .. ": no " .. id) end
        end
        -- (the game's frame has your mana already: no second bar; one block of spells, all icons one size)
        if (plan.power and true or false) == (sp.game and true or false) then table.insert(bad, at .. ": mana bar") end
        if sp.game then
          local size
          for _, id in ipairs({ "main", "util", "save" }) do
            local b = plan[id]
            if b then
              if size and size ~= b.y2 - b.y1 then table.insert(bad, at .. ": icons of two sizes") end
              size = b.y2 - b.y1
              if b.n * size > b.x2 - b.x1 then table.insert(bad, at .. ": " .. id .. " wider than the block") end
            end
          end
          if (plan.dock and true or false) ~= (bars and true or false) then table.insert(bad, at .. ": the small buttons' place") end
          if bars and (plan.bar3.x1 < 3 or plan.bar3.x2 > s[1] - 3) then table.insert(bad, at .. ": the side bar touches the edge") end
        end
        if sp.pl[2] == sp.tg[2] and sp.pl[3] == sp.tg[3] and not s[3] and not s[4] and plan.player.y1 ~= plan.target.y1 then
          table.insert(bad, at .. ": you and your target are not level")
        end
        if class == "MAGE" and s[1] == 1920 and not s[3] and not s[4] then
          local m, c, q, p = plan.map, plan.chat, plan.meter1, plan.player
          local sig = m.x1 .. "," .. m.y1 .. " " .. c.x1 .. "," .. c.y1 .. " " .. q.x1 .. "," .. q.y1 .. " " .. p.x1 .. "," .. p.y1
          if sigs[sig] then table.insert(bad, sp.name .. " is arranged like " .. sigs[sig]) end
          sigs[sig] = sp.name
        end
      end
    end
  end
end
L.Store().readysize, L.Store().readylevel = nil, nil
for i = 1, math.min(15, table.getn(bad)) do print("   " .. bad[i]) end
ok(table.getn(bad) == 0, "they fit every class and screen (" .. n .. " plans, " .. table.getn(bad) .. " wrong)")

-- what each of them writes: only settings that exist, and never one that is not looks
local C = pfUI_config
-- (as a player has it: click casting, gear, totems, a filter)
local s = L.Store()
local home = s.current
local realscreen, realreload = RL.Screen, RL.Reload
RL.Screen = function() return 1920, 1080, .7 end
RL.Reload = function() end
local FORBID = { "clickcast", "gear", "autoloot", "vendor", "bagsort", "keymap", "gearsets", "macro", "questing", "lazy", "adverts", "chatfilter" }
local function Walk(a, b, path, out)
  for k, v in pairs(b) do
    local was
    if type(a) == "table" then was = a[k] end
    if type(v) == "table" then Walk(was, v, path .. k .. "/", out)
    elseif was ~= v then table.insert(out, { path .. k, was, v }) end
  end
end
local gone, strange, broke, groups = {}, {}, {}, {}
for _, raw in ipairs(all) do
  local sp = RL.ForMe(raw)
  local cfg, pos = Copy(C), {}
  cfg.disabled = cfg.disabled or {}
  local base = Copy(cfg)
  local good, err = pcall(function()
    local plan = RL.Plan(sp, 1920, 1080, nil, true)
    RL.Write(cfg, pos, sp, plan, 768 / 1080 / .7, 1920)
    RL.WriteAround(cfg, pos, sp, plan, 768 / 1080 / .7, 1920, 1080)
    for name, a in pairs(pos) do assert(a.anchor and a.xpos and a.ypos or string.find(name, "^MultiBarBottom") and a.scale and not a.xpos, name) end
    if sp.game then
      for _, name in ipairs({ "PlayerFrame", "TargetFrame", "PartyMemberFrame1", "PartyMemberFrame4", "MinimapCluster", "BuffFrame", "TemporaryEnchantFrame", "CastingBarFrame" }) do
        assert(pos[name] and pos[name].scale > .3 and pos[name].scale < 3, name)
      end
      assert((pos.MainMenuBar and pos.MultiBarRight and true or false) == (string.find(sp.game, "actionbars", 1, true) and true or false), "the game's bars")
      assert(cfg.unitframes.player.o_bz ~= "1", "no copy of the game's frame")
    end
    assert(pos.pfPlayer and pos.pfTarget and pos.pfActionBarMain and pos.pfMinimap and pos.pfPanelMicroButton, "a place missing")
    assert(pos.ZoneTextFrame and pos.WorldStateCaptureBar1 and pos.SubZoneTextFrame, "Move anything frames")
    for _, u in ipairs({ "player", "target" }) do
      assert(tonumber(cfg.unitframes[u].height) > 5 and tonumber(cfg.unitframes[u].width) > 15 and tonumber(cfg.unitframes[u].pheight) > 1, u .. " size")
    end
    if sp.look.ring then assert(cfg.unitframes.player.o_bz == "1" and cfg.unitframes.player.portrait ~= "off", "the round portrait") end
    assert(cfg.mapstyle.shape == sp.look.shape, "map shape")
    -- the module a player has on stays on
    for m, v in pairs(cfg.disabled) do assert(v ~= "1" or base.disabled[m] == "1" or m == "swing" or m == "combopoints", "switched off: " .. m) end
  end)
  if not good then table.insert(broke, sp.name .. ": " .. tostring(err)) end
  local out = {}
  Walk(base, cfg, "", out)
  for _, d in ipairs(out) do
    local _, _, g = string.find(d[1], "^([^/]+)")
    groups[g] = (groups[g] or 0) + 1
    for _, f in ipairs(FORBID) do if string.find(string.lower(d[1]), f, 1, true) then table.insert(strange, sp.name .. ": " .. d[1]) end end
    -- a setting whose kind changed, or a file that is not there
    if d[2] ~= nil and type(d[2]) ~= type(d[3]) then table.insert(strange, sp.name .. ": " .. d[1] .. " is a " .. type(d[3])) end
  end
end
for i = 1, math.min(12, table.getn(broke)) do print("   " .. broke[i]) end
for i = 1, math.min(12, table.getn(strange)) do print("   " .. strange[i]) end
ok(table.getn(broke) == 0, "each is written whole (" .. table.getn(broke) .. " not)")
ok(table.getn(strange) == 0, "looks and places only (" .. table.getn(strange) .. " others)")
local list = {}
for g in pairs(groups) do table.insert(list, g) end
table.sort(list)
print("   parts they write: " .. table.concat(list, " "))
ok(not FV.Set(C, "unitframes/player/clickcast", "x") and not FV.Set(C, "nothere/at/all", "1"), "a look cannot write click casting or make a new setting")

-- on and back: everything as it was; what a player set up himself stays while it is on
local keepcfg, keeppos, keeplay = L.CfgCopy(), Copy(C.position), Copy(C.layouts)
local MINE = { "clickcast", "gear", "totems", "octototems", "rinse", "dots", "keymap", "lazy" }
local function Snap() local o = {} for _, k in ipairs(MINE) do o[k] = Copy(C[k]) end return o end
local before, mine, lost = L.CfgCopy(), Snap(), {}
for _, pick in ipairs({ { "FOREVER", 1 }, { "FOREVER", 7 }, { "FOREVER", 15 }, { "FOREVERCLASSIC", 6 }, { "CLASSIC", 1 }, { "CLASSIC", 8 } }) do
  local sp = RL.ForMe(FV.LIST[pick[1]][pick[2]])
  s.byzone.world = home
  local on = RL.Apply(sp)
  if not on or RL.Now() ~= sp.key then table.insert(lost, sp.name .. " did not go on") end
  local now = Snap()
  for _, k in ipairs(MINE) do
    local o = {}
    Walk(mine[k] or {}, now[k] or {}, k .. "/", o)
    for _, d in ipairs(o) do
      -- (size and arrangement of a timer row belong to the layout)
      if k == "clickcast" or k == "gear" or k == "keymap" or k == "lazy" then table.insert(lost, sp.name .. " changed " .. d[1]) end
    end
  end
  if not (RL.Back() and s.current == home) then table.insert(lost, sp.name .. ": no way back") end
  local o = {}
  Walk(before, L.CfgCopy(), "", o)
  for _, d in ipairs(o) do
    -- (a spell row gets its missing settings the first time it is drawn)
    if not (d[2] == nil and string.find(d[1], "^cdm/bars/")) then table.insert(lost, sp.name .. " left " .. d[1] .. " " .. tostring(d[2]) .. " -> " .. tostring(d[3])) end
  end
end
for i = 1, math.min(12, table.getn(lost)) do print("   " .. lost[i]) end
ok(table.getn(lost) == 0, "on and back: your own setup exactly as it was")

-- the game's own frames (25 Dec 2026): on with the layout, your own choice exactly back after it, however it is left
local BZ = pfUI.blizz
local realset, realextra = BZ.Set, BZ.Extra
local bars
BZ.Set = function(id, which) C.blizz[id] = which == "blizz" and "1" or "0" BZ.state[id] = which return true end
BZ.Extra = function(m) bars = (m[1] and 1 or 0) .. (m[2] and 1 or 0) .. (m[3] and 1 or 0) .. (m[4] and 1 or 0) end
local realtoggles, realtot = GetActionBarToggles, SHOW_TARGET_OF_TARGET
_G.GetActionBarToggles = function() return 1, nil, 1, nil end
_G.SHOW_TARGET_OF_TARGET = "0"
local keepblizz = Copy(C.blizz)
local function Now()
  local o = ""
  for _, id in ipairs(RL.GAMEPARTS) do o = o .. (C.blizz[id] == "1" and 1 or 0) end
  return o
end
local function Mine(v) for i, id in ipairs(RL.GAMEPARTS) do C.blizz[id] = string.sub(v, i, i) BZ.state[id] = C.blizz[id] == "1" and "blizz" or "octo" end end
local CL, FC, FO = RL.ForMe(FV.LIST.CLASSIC[1]), RL.ForMe(FV.LIST.FOREVERCLASSIC[1]), RL.ForMe(FV.LIST.FOREVER[1])
for _, own in ipairs({ "00000", "01000", "10111", "00100" }) do
  Mine(own)
  C.blizz.chat = "0"
  RL.Apply(CL)
  ok(Now() == "11111" and bars and string.sub(bars, 1, 3) == "111" and SHOW_TARGET_OF_TARGET == "1", own .. ": a Classic layout is all the game's " .. Now() .. " " .. tostring(bars))
  ok(BZ.Keep("raid") and BZ.Keep("casttarget") and not BZ.Keep("player") and not BZ.Keep("castplayer"), "raid frames and the target's cast bar stay")
  ok(C.position.MainMenuBar and C.position.PlayerFrame.scale > .5, "and has its places")
  RL.Apply(FC)
  ok(Now() == "11011", own .. ": to a Forever Classic: our buttons " .. Now())
  RL.Apply(FO)
  ok(Now() == own and SHOW_TARGET_OF_TARGET == "0", own .. ": to a Forever one: yours again " .. Now())
  RL.Apply(CL)
  ok(Now() == "11111", "and the Classic one again")
  bars = nil
  RL.Back()
  ok(Now() == own and SHOW_TARGET_OF_TARGET == "0" and not s.ready.bzown, own .. ": back, yours exactly " .. Now())
  if string.sub(own, 3, 3) == "1" then ok(bars == "1010", "with the extra bars you had: " .. tostring(bars)) end
  ok(not BZ.Keep("raid") and not BZ.WantBars(), "nothing of it left")
  -- a zone puts it on and takes it off
  local name = RL.NameOf(CL)
  L.Switch(name)
  ok(Now() == "11111", "a zone puts it on")
  -- what you switch yourself while it is on stays with it, and only with it
  BZ.Set("minimap", "octo")
  L.Switch(home)
  ok(Now() == own, "and off again " .. Now())
  L.Switch(name)
  ok(Now() == "11101", "your change to it is kept " .. Now())
  L.Switch(home)
  -- it fails on the way
  local realwrite = RL.WriteAround
  RL.WriteAround = function() error("test") end
  RL.Apply(CL, true)
  RL.WriteAround = realwrite
  ok(Now() == own and s.current == home and SHOW_TARGET_OF_TARGET == "0", own .. ": it fails: yours stays " .. Now())
  for i = table.getn(s.list), 1, -1 do local n = s.list[i] if s.ready.made[n] then L.Delete(n) end end
  RL.Store()
  ok(next(s.ready.bz or {}) == nil, "deleted: nothing kept of it")
end
-- put on when it was still our copy of the look: made anew
Mine("00000")
RL.Apply(CL)
s.ready.bz = nil s.ready.bzown = nil
L.Switch(home)
Mine("00000")
RL.Apply(CL)
ok(Now() == "11111", "one from before is arranged anew on the game's frames")
RL.Back()
for i = table.getn(s.list), 1, -1 do local n = s.list[i] if s.ready.made[n] then L.Delete(n) end end
BZ.Set, BZ.Extra = realset, realextra
_G.GetActionBarToggles, _G.SHOW_TARGET_OF_TARGET = realtoggles, realtot
for k in pairs(C.blizz) do C.blizz[k] = nil end
for k, v in pairs(keepblizz) do C.blizz[k] = v end
for id in pairs(BZ.state) do BZ.state[id] = C.blizz[id] == "1" and "blizz" or "octo" end

-- click casting on the game's frames
do
  local uf, had, cast = C.unitframes, C.unitframes.player.clickcast, nil
  local shift, plain, realcast, realtarget = uf.clickcast_shift, uf.clickcast, CastSpellByName, TargetUnit
  uf.player.clickcast, uf.clickcast_shift, uf.clickcast = "1", "Renew", ""
  _G.CastSpellByName = function(n) cast = n end
  _G.TargetUnit = function() end
  local s1, s2 = IsShiftKeyDown, SpellIsTargeting
  _G.SpellIsTargeting = function() end
  ok(not BZ.ClickCast("player", "player", "LeftButton") and not cast, "a plain click is the game's")
  _G.IsShiftKeyDown = function() return 1 end
  local before = this
  ok(BZ.ClickCast("player", "player", "LeftButton") and cast == "Renew" and this == before, "shift-click casts on the game's frame: " .. tostring(cast))
  uf.player.clickcast, cast = "0", nil
  ok(not BZ.ClickCast("player", "player", "LeftButton") and not cast, "off: nothing")
  _G.IsShiftKeyDown, _G.SpellIsTargeting, _G.CastSpellByName, _G.TargetUnit = s1, s2, realcast, realtarget
  uf.player.clickcast, uf.clickcast_shift, uf.clickcast = had, shift, plain
end
C.position = keeppos
pfUI_config.position = keeppos
L.ApplyCfg(keepcfg)
C.layouts = keeplay
RL.Screen, RL.Reload = realscreen, realreload

-- the pages
for _, e in ipairs({ { "foreverlayouts", "FOREVER" }, { "foreverclassic", "FOREVERCLASSIC" }, { "classiclayouts", "CLASSIC" } }) do
  local good, err = pcall(function() O:Open(e[1]) end)
  local st = FV.pages[e[2]]
  ok(good and st and table.getn(st.tiles) == COUNT[e[2]], "page " .. e[1] .. " " .. tostring(err))
  local f = CreateFrame("Frame", nil, UIParent)
  local miss = {}
  for _, raw in ipairs(FV.LIST[e[2]]) do
    local g1, e1 = pcall(RL.Paint, f, RL.ForMe(raw), 600, 338, nil, true)
    local g2, e2 = pcall(RL.Paint, f, RL.ForMe(raw), 190, 107)
    if not g1 or not g2 then table.insert(miss, raw.name .. ": " .. tostring(e1 or e2)) end
  end
  for _, m in ipairs(miss) do print("   " .. m) end
  ok(table.getn(miss) == 0, "every picture of " .. e[1] .. " is drawn, big and small")
end
