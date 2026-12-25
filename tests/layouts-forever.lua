-- pfUI Octo: the Forever, Forever Classic and Classic layouts (modules/layouts-forever.lua), 24 Dec 2026, run by
-- tests\run.lua: they fit every screen, are written whole, change looks and places only, and go back exactly
local ok = octo_ok
local RL, L, FV = pfUI.readylayouts, pfUI.layouts, pfUI.foreverlayouts
local O = pfUI.octoui and pfUI.octoui.Options
ok(FV and FV.LIST and RL and RL.ForeverPlan, "layouts-forever.lua loaded")
if not FV or not RL or not O then return end
local function Copy(t) if type(t) ~= "table" then return t end local o = {} for k, v in pairs(t) do o[k] = Copy(v) end return o end
if pfUI.gryphons and pfUI.gryphons.MergeTextures then pfUI.gryphons.MergeTextures() end
local COUNT = { FOREVER = 18, FOREVERCLASSIC = 6, CLASSIC = 12 }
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
        for _, id in ipairs({ "player", "target", "tot", "cast", "tcast", "bar1", "bar3", "bar5", "bar6", "xp", "map", "menu", "buffs", "main", "power",
          "textin", "textout", "textheal", "textnote", "bwbars", "bwtext", "chat", "meter1", "quests", "rolls" }) do
          if not plan[id] then table.insert(bad, at .. ": no " .. id) end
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
    for name, a in pairs(pos) do assert(a.anchor and a.xpos and a.ypos, name) end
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
for _, pick in ipairs({ { "FOREVER", 1 }, { "FOREVER", 7 }, { "FOREVER", 15 }, { "FOREVERCLASSIC", 6 }, { "CLASSIC", 1 }, { "CLASSIC", 10 } }) do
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
