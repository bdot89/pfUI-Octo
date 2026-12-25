-- pfUI Octo: ready-made layouts (modules/layouts-ready.lua), the power bar (modules/powerbar.lua) and rows of an exact
-- width (cdm.lua bar.fit), 22 Dec 2026, run by tests\run.lua
local ok = octo_ok
local RL, L, PB, CDM = pfUI.readylayouts, pfUI.layouts, pfUI.powerbar, pfUI.cdm
local O = pfUI.octoui and pfUI.octoui.Options
ok(RL and RL.Plan and RL.Apply, "layouts-ready.lua loaded")
ok(PB and PB.Draw and PB.Apply, "powerbar.lua loaded")
if not RL or not PB or not O then return end
local function Copy(t) if type(t) ~= "table" then return t end local o = {} for k, v in pairs(t) do o[k] = Copy(v) end return o end

-- every class, every talent tree; no two alike
local n, seen, bad = 0, {}, {}
local screens = { { 1920, 1080 }, { 2560, 1440 }, { 3840, 2160 }, { 3440, 1440 }, { 1680, 1050 }, { 1366, 768 } }
for _, class in ipairs({ "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID" }) do
  local trees = {}
  ok(RL.SPECS[class], "layouts for " .. class)
  for _, sp in ipairs(RL.SPECS[class] or {}) do
    n = n + 1
    trees[sp.tab] = true
    local who = class .. " " .. sp.name
    if string.len(sp.name) > 12 and string.len(sp.name .. " (ready)") > 22 then table.insert(bad, who .. ": name too long") end
    local sig = {}
    for _, b in ipairs(RL.Plan(sp, 1920, 1080)) do table.insert(sig, b.id .. ":" .. b.x1 .. "," .. b.y1 .. "," .. b.x2 .. "," .. b.y2) end
    sig = table.concat(sig, " ")
    if seen[sig] then table.insert(bad, who .. " looks like " .. seen[sig]) end
    seen[sig] = who
    for size = 1, 4 do
     L.Store().readysize = ({ "small", nil, "large" })[size]
     L.Store().readylevel = size == 4 and "yes" or nil
     for _, scr in ipairs(screens) do
      for _, known in ipairs({ false, function() return false end, function(x) return math.mod(string.len(x), 2) == 0 end }) do
        local plan = RL.Plan(sp, scr[1], scr[2], known or nil, true)
        local at = who .. " " .. scr[1] .. "x" .. scr[2]
        for i, a in ipairs(plan) do
          if a.x1 < 0 or a.y1 < 0 or a.x2 > scr[1] or a.y2 > scr[2] or a.x2 <= a.x1 or a.y2 <= a.y1 then
            table.insert(bad, at .. ": " .. a.id .. " off the screen")
          end
          for j = i + 1, table.getn(plan) do
            local c = plan[j]
            if a.x1 < c.x2 and c.x1 < a.x2 and a.y1 < c.y2 and c.y1 < a.y2 then
              table.insert(bad, at .. ": " .. a.id .. " over " .. c.id)
            end
          end
        end
        for _, id in ipairs({ "player", "target", "tot", "cast", "tcast", "bar1", "xp", "map" }) do
          if not plan[id] then table.insert(bad, at .. ": no " .. id) end
        end
        -- (user, 2560 x 1600: buttons of 97 pixels) spells no bigger than a 1/25 of the screen's height, unless asked for
        if plan.bar1.y2 ~= scr[2] and not (plan.bar5 and plan.bar5.y2 == scr[2]) then table.insert(bad, at .. ": a gap under the buttons") end
        if size < 3 and plan.chat and scr[1] / scr[2] > 1.5 and (plan.chat.y2 ~= scr[2] or plan.chat.x1 ~= 0) then table.insert(bad, at .. ": a gap under the chat") end
        local m = plan.main
        if m and size < 3 and (m.up and m.x2 - m.x1 or m.y2 - m.y1) > scr[2] / 25 then table.insert(bad, at .. ": big spell buttons") end
      end
     end
    end
    L.Store().readysize, L.Store().readylevel = nil, nil
  end
  ok(trees[1] and trees[2] and trees[3], class .. ": all three trees")
end
ok(n == 28, "28 layouts (feral has a cat and a bear one)")
for i = 1, math.min(12, table.getn(bad)) do print("   " .. bad[i]) end
ok(table.getn(bad) == 0, "ready-made layouts: nothing overlaps or leaves the screen, none looks like another (" .. table.getn(bad) .. ")")

-- (22 Dec 2026, user's own: 2560 x 1600 at scale .711, where UIParent:GetWidth() leaves the scale out) the whole screen
do
  local U, keep, cv = UIParent, {}, Mock.cvars.gxResolution
  local pix, real, bd, bt = pfUI.pixel, pfUI.realpixel, pfUI.backdrop, pfUI.backdrop_thin
  for _, k in ipairs({ "GetWidth", "GetHeight", "GetEffectiveScale" }) do keep[k] = rawget(U, k) end
  local cases = { { 2560, 1600, .71111111111111, 768 }, { 2560, 1600, .71111111111111, 1080 }, { 1920, 1080, .71111111111111, 768 }, { 3840, 2160, .64, 768 }, { 3440, 1440, .9, 768 }, { 1366, 768, 1, 768 } }
  for _, c in ipairs(cases) do
    Mock.cvars.gxResolution = c[1] .. "x" .. c[2]
    U.GetHeight = function() return c[4] end
    U.GetWidth = function() return c[4] * c[1] / c[2] end
    U.GetEffectiveScale = function() return c[3] end
    pfUI.realpixel = pfUI.api.ScreenPixel(c[3])
    local w, h = RL.Screen()
    ok(w == c[1] and h == c[2], "the screen is " .. c[1] .. " x " .. c[2] .. " at scale " .. string.format("%.2f", c[3]) .. " (" .. w .. " x " .. h .. ")")
  end
  Mock.cvars.gxResolution = cv
  for _, k in ipairs({ "GetWidth", "GetHeight", "GetEffectiveScale" }) do U[k] = keep[k] end
  pfUI.pixel, pfUI.realpixel, pfUI.backdrop, pfUI.backdrop_thin = pix, real, bd, bt
end
-- every class with every other class's layout: your spells, only rows you have a use for, nothing over anything else
do
  local cls, tal, count, wrong = pfUI.env.UnitClass, pfUI.env.GetTalentTabInfo, 0, {}
  local g1 = _G.UnitClass
  for _, class in ipairs(RL.ORDER) do
    _G.UnitClass = function() return class, class end
    pfUI.env.UnitClass = _G.UnitClass
    for _, from in ipairs(RL.ORDER) do
      for _, raw in ipairs(RL.SPECS[from]) do
        local d = RL.ForMe(raw)
        if from == class then if d ~= raw then table.insert(wrong, "own one changed") end
        else
          count = count + 1
          local at = class .. " with " .. from .. " " .. raw.name
          if d.main ~= d.like.main or d.like.class ~= class or string.len(d.name) > 20 or RL.SpecOf(d.key) ~= d then table.insert(wrong, at .. ": not yours") end
          for no, scr in ipairs({ { 1920, 1080 }, { 2560, 1600 }, { 3440, 1440 }, { 1366, 768 }, { 1920, 1080 }, { 1920, 1080 } }) do
            L.Store().readysize = no == 5 and "small" or no == 6 and "large" or nil
            local plan = RL.Plan(d, scr[1], scr[2], nil, true)
            if plan.combo and class ~= "ROGUE" and class ~= "DRUID" or plan.totems and class ~= "SHAMAN" or (plan.shot or plan.aim) and class ~= "HUNTER" then table.insert(wrong, at .. ": a row of theirs") end
            for i, a in ipairs(plan) do
              if a.x1 < 0 or a.y1 < 0 or a.x2 > scr[1] or a.y2 > scr[2] then table.insert(wrong, at .. " " .. scr[1] .. ": " .. a.id .. " off the screen") end
              for j = i + 1, table.getn(plan) do
                local c = plan[j]
                if a.x1 < c.x2 and c.x1 < a.x2 and a.y1 < c.y2 and c.y1 < a.y2 then table.insert(wrong, at .. " " .. scr[1] .. ": " .. a.id .. " over " .. c.id) end
              end
            end
          end
        end
      end
    end
  end
  L.Store().readysize = nil
  _G.UnitClass, pfUI.env.UnitClass, pfUI.env.GetTalentTabInfo = g1, cls, tal
  for i = 1, math.min(40, table.getn(wrong)) do print("   " .. wrong[i]) end
  ok(count == 28 * 8 and table.getn(wrong) == 0, "every class can use every layout (" .. count .. ", " .. table.getn(wrong) .. " wrong)")
end

-- (23 Dec 2026) the sets for everyone: every class with every one, on every kind of screen; no two alike
do
  local cls, g1, tal, wrong, n, looks, words = pfUI.env.UnitClass, _G.UnitClass, pfUI.env.GetTalentTabInfo, {}, 0, {}, {}
  local role = { TANKS = "tank", HEALERS = "heal", MELEE = "melee" }
  for _, set in ipairs(RL.SETS) do
    ok(table.getn(RL.GROUPS[set]) == 6 and RL.SETNAME[set] and RL.SETTIP[set], "six for " .. set)
    for _, sp in ipairs(RL.GROUPS[set]) do
      if string.len(sp.name) > 20 or string.len(sp.about) > 90 then table.insert(wrong, sp.name .. ": too long") end
      if words[sp.text] or words[sp.name] then table.insert(wrong, sp.name .. ": combat text or name twice") end
      words[sp.text], words[sp.name] = true, true
    end
  end
  for _, list in pairs(RL.TEXT) do for _, t in pairs(list) do if words[t] then table.insert(wrong, "combat text twice: " .. t) end words[t] = true end end
  for _, class in ipairs(RL.ORDER) do
    _G.UnitClass = function() return class, class end
    pfUI.env.UnitClass = _G.UnitClass
    for _, set in ipairs(RL.SETS) do
      for _, raw in ipairs(RL.GROUPS[set]) do
        local d = RL.ForMe(raw)
        n = n + 1
        local who = class .. " " .. set .. " " .. raw.name
        if d.key ~= set .. "." .. raw.key or RL.SpecOf(d.key) ~= d or d.name ~= raw.name or d.like.class ~= class then table.insert(wrong, who .. ": not yours") end
        if role[set] == "tank" and (class == "WARRIOR" or class == "PALADIN" or class == "DRUID") and RL.Role(d) ~= "tank" then table.insert(wrong, who .. ": not the tank spells") end
        for no, scr in ipairs({ { 1920, 1080 }, { 2560, 1600 }, { 3440, 1440 }, { 5120, 1440 }, { 1366, 768 }, { 1680, 1050 }, { 1920, 1080 }, { 1920, 1080 }, { 1920, 1080 } }) do
          L.Store().readysize = no == 7 and "small" or no == 8 and "large" or nil
          L.Store().readylevel = no == 9 and "yes" or nil
          local plan = RL.Plan(d, scr[1], scr[2], nil, true)
          local at = who .. " " .. scr[1] .. " (" .. no .. ")"
          for i, a in ipairs(plan) do
            if a.x1 < 0 or a.y1 < 0 or a.x2 > scr[1] or a.y2 > scr[2] or a.x2 <= a.x1 or a.y2 <= a.y1 then table.insert(wrong, at .. ": " .. a.id .. " off the screen") end
            for j = i + 1, table.getn(plan) do
              local c = plan[j]
              if a.x1 < c.x2 and c.x1 < a.x2 and a.y1 < c.y2 and c.y1 < a.y2 then table.insert(wrong, at .. ": " .. a.id .. " over " .. c.id) end
            end
          end
          for _, id in ipairs({ "player", "target", "tot", "cast", "tcast", "bar1", "xp", "map", "main", "power", "textin", "textout", "textheal", "textnote", "bwbars", "bwtext", "bwbig", "bwsign", "chat", "meter1", "rolls", "quests" }) do
            if not plan[id] then table.insert(wrong, at .. ": no " .. id) end
          end
          if no == 1 then
            for _, id in ipairs({ "tip", "focus", "food", "buffdrop", "flight", "tools", "procs" }) do if not plan[id] then table.insert(wrong, at .. ": no " .. id) end end
            if set == "HEALERS" and not plan.raid and not plan.raidside then table.insert(wrong, at .. ": no raid") end
            if class == "WARRIOR" then
              local t = {}
              for _, b in ipairs(plan) do if RL.PART[b.id] and b.id ~= "map" and b.id ~= "menu" and b.id ~= "buffs" then table.insert(t, b.id .. b.x1 .. "," .. b.y1 .. "," .. b.x2) end end
              t = table.concat(t, " ")
              if looks[t] then table.insert(wrong, who .. " looks like " .. looks[t]) end
              looks[t] = who
              local cfg, pos = Copy(pfUI_config), {}
              cfg.disabled = cfg.disabled or {}
              RL.Write(cfg, pos, d, plan, 768 / 1080 / .7, 1920)
              RL.WriteAround(cfg, pos, d, plan, 768 / 1080 / .7, 1920, 1080)
              for name, a in pairs(pos) do if not (a.anchor and a.xpos and a.ypos) then table.insert(wrong, who .. ": place of " .. name) end end
              if raw.light and (cfg.disabled.art ~= "1" or cfg.sct.maxLive > 22 or cfg.sct.icons or cfg.meters.smooth ~= "0") then table.insert(wrong, who .. ": not light") end
            end
          end
          if no == 4 and raw.pull and plan.map.x2 > 5120 - 900 then table.insert(wrong, at .. ": not pulled in") end
        end
      end
    end
  end
  L.Store().readysize, L.Store().readylevel = nil, nil
  _G.UnitClass, pfUI.env.UnitClass, pfUI.env.GetTalentTabInfo = g1, cls, tal
  for i = 1, math.min(40, table.getn(wrong)) do print("   " .. wrong[i]) end
  ok(n == 36 * 9 and table.getn(wrong) == 0, "36 for everyone fit every class and screen (" .. n .. ", " .. table.getn(wrong) .. " wrong)")
end

-- what each needs: DoTs for DoT specs, no swing timer for casters, group frames for healers
local function Has(class, key, row)
  for _, sp in ipairs(RL.SPECS[class]) do if sp.key == key then return RL.Plan(sp, 1920, 1080)[row] and true or false end end
end
ok(Has("WARLOCK", "affli", "dots") and Has("PRIEST", "shadow", "dots") and Has("DRUID", "cat", "dots") and not Has("WARRIOR", "fury", "dots")
  and not Has("PRIEST", "holy", "dots"), "DoTs only where they matter")
ok(Has("ROGUE", "combat", "combo") and Has("DRUID", "cat", "combo") and not Has("DRUID", "bear", "combo"), "combo points for rogues and cats")
ok(Has("WARRIOR", "arms", "swing") and not Has("MAGE", "fire", "swing") and Has("HUNTER", "mm", "shot"), "swing and shot timers for who swings and shoots")
ok(Has("SHAMAN", "enh", "totems") and Has("PRIEST", "holy", "raid") and Has("DRUID", "resto", "raid") and not Has("DRUID", "balance", "raid"), "totems and group frames")

-- putting every one of them on, and back
local C = pfUI_config
local s = L.Store()
local keep = { cfg = L.CfgCopy(), pos = Copy(C.position), lay = Copy(C.layouts), specs = RL.SPECS }
local reloads = 0
RL.Reload = function() reloads = reloads + 1 end
local home = s.current
local size, bars = C.unitframes.player.width, Copy(C.cdm.bars)
local whole = L.CfgCopy()
local textx, dis = C.sct.areas.inc.x, Copy(C.disabled or {})
local _, class = UnitClass("player")
local realscreen = RL.Screen
ok(not RL.Apply(RL.Mine()[1] or keep.specs.WARRIOR[1]) and reloads == 0, "no screen size yet: nothing is touched")
RL.Screen = function() return 1920, 1080, .7 end
local W, H, p = RL.Screen()
ok(W > 300 and H > 300 and p > 0, "the screen in pixels (" .. W .. " x " .. H .. ", " .. p .. ")")
for cl, list in pairs(keep.specs) do
  for _, sp in ipairs(list) do
    local okw, err = pcall(function()
      local cfg, pos = Copy(pfUI_config), {}
      RL.Write(cfg, pos, sp, RL.Plan(sp, 1920, 1080, nil, true), 768 / 1080 / .7, 1920)
      for name, a in pairs(pos) do assert(a.anchor and a.xpos and a.ypos, name) end
      local plan = RL.Plan(sp, 1920, 1080, nil, true)
      cfg.disabled = cfg.disabled or {}
      RL.WriteAround(cfg, pos, sp, plan, 768 / 1080 / .7, 1920, 1080)
      for name, a in pairs(pos) do assert(a.anchor and a.xpos and a.ypos, name) end
      -- all of it has found a place at 1920 x 1080
      for _, id in ipairs({ "textin", "textout", "textheal", "textnote", "procs", "chat", "meter1", "meter2", "tip", "focus", "quests", "food", "rolls",
        "buffdrop", "flight", "tools" }) do assert(plan[id], "no room for " .. id) end
      assert(plan.raid or (plan.raidside and plan.party), "no room for the group")
      for need, id in pairs({ range = "range", rinse = "cures", moblist = "mobs" }) do assert(not plan.needs[need] or plan[id], "no room for " .. id) end
      -- on when it has a row for it, else not loaded
      assert((cfg.disabled.swing == "1") == not (plan.swing or plan.shot or plan.aim), "swing timer")
      assert((cfg.disabled.octototems == "1") == not plan.totems, "totems")
      assert((cfg.disabled.dots == "1") == not plan.dots, "dots")
      -- combat text stays in its boxes: the engine's areas, in UI units from the middle
      local p1 = 768 / 1080 / .7
      for key, id in pairs({ inc = "textin", out = "textout", heal = "textheal" }) do
        local a, b = cfg.sct.areas[key], plan[id]
        assert(a.enabled and math.abs(a.x - ((b.x1 + b.x2) / 2 - 960) * p1) < 1.5 and math.abs(a.y - (540 - (b.y1 + b.y2) / 2) * p1) < 1.5
          and math.abs(a.width - (b.x2 - b.x1) * p1) < 1.5, "combat text " .. key)
      end
      assert(pos.pfPlayer and pos.pfTarget and pos.pfActionBarMain and pos.pfMinimap)
      assert(tonumber(cfg.unitframes.player.width) > 40 and tonumber(cfg.unitframes.player.height) > 5, "player size")
      local have = {}
      for _, b in ipairs(cfg.cdm.bars) do for _, e in ipairs(b.spells) do assert(not have[e.name], "twice: " .. e.name) have[e.name] = true end end
    end)
    ok(okw, cl .. " " .. sp.name .. " is written: " .. tostring(err))
  end
end
local mine = RL.Mine()
if not mine[1] then RL.SPECS[class or ""] = keep.specs.WARRIOR mine = RL.Mine() end
local one, two = mine[1], mine[2]
s.byzone.world = home
ok(RL.Apply(one) and s.current ~= home and RL.Now() == one.key and reloads == 1, "a click makes the layout and puts it on")
ok(s.byzone.world == s.current, "the open world keeps it")
local first = s.current
ok(C.cdm.bars[1].fit and table.getn(C.cdm.bars[1].spells) > 0, "its spell rows")
C.unitframes.player.width = "123"
ok(RL.Apply(two) and RL.Now() == two.key and L.Has(first), "another spec: the first stays in the list")
ok(RL.Apply(one) and s.current == first and C.unitframes.player.width == "123", "back to the first: what was changed in it is still there")
ok(RL.Apply(one, true) and s.current == first and C.unitframes.player.width ~= "123", "arranged anew on asking")
ok(RL.Back() and s.current == home and s.byzone.world == home, "go back: your own layout")
ok(C.unitframes.player.width == size and L.Same(C.cdm.bars, bars), "exactly as it was, spell rows too")
ok(C.powerbar.enable == "0", "and the power bar off again")
local same = C.sct.areas.inc.x == textx
for k, v in pairs(C.disabled) do if (v == "1") ~= (dis[k] == "1") then same = false print("   " .. k) end end
ok(same, "combat text and switched-off parts as they were")
-- not one setting is different from before, not one is left over
local left = {}
local function Cmp(a, b, path)
  for k, v in pairs(a) do
    if type(v) == "table" and type(b[k]) == "table" then Cmp(v, b[k], path .. "." .. tostring(k))
    elseif type(v) == "table" and not next(v) and b[k] == nil then
    elseif v ~= b[k] then table.insert(left, path .. "." .. tostring(k)) end
  end
end
C.disabled = C.disabled or {}
for k, v in pairs(C.disabled) do if v == "0" and dis[k] == nil then C.disabled[k] = nil end end
Cmp(whole, L.CfgCopy(), "") Cmp(L.CfgCopy(), whole, "")
for i = 1, math.min(10, table.getn(left)) do print("   over: " .. left[i]) end
ok(table.getn(left) == 0, "go back: every setting exactly as before (" .. table.getn(left) .. ")")

-- another button size: the page offers it, the layout is made anew with it
do
  RL.Apply(one)
  RL.Apply(one, true)
  local was = C.cdm.bars[1].size
  ok(RL.Store().btn[s.current] == RL.NORMAL, "it knows its button size")
  s.readysize = "small"
  RL.Resize()
  ok(RL.ask:IsShown() and RL.ask.go.label:GetText() == "Make them small", "picking a size asks at once")
  Mock.Run(RL.ask.go, "OnClick")
  ok(not RL.OtherSize() and not RL.Resize(), "done, and not asked again")
  ok(tonumber(C.cdm.bars[1].size) < tonumber(was) and RL.Store().btn[s.current] == RL.SIZES.small, "smaller buttons (" .. was .. " to " .. C.cdm.bars[1].size .. ")")
  s.readysize = nil
  RL.Back()
  for i = table.getn(s.list), 1, -1 do if string.find(s.list[i], " old", 1, true) then L.Delete(s.list[i]) end end
end
-- leveling or not
do
  local plan = RL.Plan(one, 1920, 1080, nil, true)
  ok(not RL.Leveling() and plan.meter2 and plan.food and plan.tools, "level 60 by itself: all the raid parts")
  RL.Apply(one, true)
  ok(C.panel.xp.xp_always == "0" and not RL.OtherSize(), "no experience bar standing there at 60")
  s.readylevel = "yes"
  local p2 = RL.Plan(one, 1920, 1080, nil, true)
  ok(p2.level and not p2.meter2 and not p2.food and not p2.tools and not p2.raidside and p2.quests.y2 - p2.quests.y1 > plan.quests.y2 - plan.quests.y1
    and p2.xp.y2 - p2.xp.y1 > plan.xp.y2 - plan.xp.y1, "leveling: more quests, a bigger bar, no raid parts")
  RL.Resize()
  ok(RL.ask:IsShown() and RL.ask.go.label:GetText() == "Arrange for leveling", "picking it asks at once")
  Mock.Run(RL.ask.go, "OnClick")
  ok(C.panel.xp.xp_always == "1" and C.panel.xp.xp_text == "1" and C.disabled.raidtools == "1" and C.consumes.bar == "0" and C.meters.windows == "1" and not RL.OtherSize(), "and arranges it")
  local ul, cap = pfUI.env.UnitLevel, rawget(_G, "MAX_PLAYER_LEVEL")
  _G.MAX_PLAYER_LEVEL = 60
  s.readylevel = nil
  pfUI.env.UnitLevel = function() return 23 end
  ok(RL.Leveling() and not RL.OtherSize(), "by itself below 60")
  pfUI.env.UnitLevel = function() return 60 end
  ok(not RL.Leveling() and RL.OtherSize(), "at 60 it offers the other one")
  pfUI.env.UnitLevel, _G.MAX_PLAYER_LEVEL = ul, cap
  RL.Back()
  for i = table.getn(s.list), 1, -1 do if string.find(s.list[i], " old", 1, true) then L.Delete(s.list[i]) end end
end
-- another class's: put on, known again, and back
do
  local other = RL.ForMe(keep.specs[class == "DRUID" and "MAGE" or "DRUID"][3])
  ok(other.from and RL.Apply(other) and RL.Now() == other.key and RL.SpecOf(RL.Now()) == other and s.current == other.name, "another class's layout goes on (" .. tostring(s.current) .. ")")
  ok(RL.Back() and s.current == home, "and back")
  L.Delete(other.name)
end

-- (23 Dec 2026) combat text that was off goes on with a layout and off again with your own; BigWigs' places go along
do
  local CT, BW = pfUI.sct and pfUI.sct.CT, pfUI.bigwigs
  ok(CT and CT.SetEnabled and BW and BW.Place and BW.Keep, "combat text and BigWigs can be placed")
  local keepg, fr = {}, function()
    local f = CreateFrame("Frame", nil, UIParent)
    f:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    return f
  end
  for _, n in ipairs({ "BigWigsBars", "BigWigsMessages", "BigWigsWarningSign" }) do keepg[n] = rawget(_G, n) end
  _G.BigWigsBars = { db = { profile = { posx = 111, posy = 222, scale = 1.5, width = 180 } }, frames = { anchor = fr() } }
  _G.BigWigsMessages = { db = { profile = { posx = 333, posy = 444 } }, frames = { anchor = fr() } }
  _G.BigWigsWarningSign = { db = { profile = { posx = 800, posy = 645 } }, frames = {} }
  local bars, msgs = _G.BigWigsBars.db.profile, _G.BigWigsMessages.db.profile
  local was, wasbl = C.sct.enabled, C.blizz and C.blizz.combattext
  CT:SetEnabled(false)
  RL.Apply(one, true)
  ok(C.sct.enabled and C.blizz.combattext == "0", "combat text is on in a ready-made layout")
  ok(type(C.bigwigs.place) == "table" and C.bigwigs.place.Bars.posx and C.bigwigs.place.WarningSign.scale, "it has places for BigWigs")
  BW.Place()
  ok(bars.posx == C.bigwigs.place.Bars.posx and bars.posx ~= 111 and msgs.posx ~= 333, "BigWigs stands there")
  local first = bars.posx
  bars.posx = 77
  BW.Place()
  ok(bars.posx == 77, "what you drag after that stays")
  L.SaveCurrent()
  RL.Apply(two, true) BW.Place()
  ok(bars.posx ~= 77 and bars.width ~= nil, "another layout: its own places")
  RL.Apply(one) BW.Place()
  ok(bars.posx == 77, "back to the first: where you dragged it (" .. tostring(bars.posx) .. ", " .. first .. ")")
  RL.Back() BW.Place()
  ok(bars.posx == 111 and bars.posy == 222 and bars.scale == 1.5 and bars.width == 180 and msgs.posx == 333 and C.bigwigs.place == nil and C.layouts.bwown == nil, "your own layout: BigWigs as you had it (" .. tostring(bars.posx) .. ")")
  ok(not C.sct.enabled and C.blizz.combattext == "1", "and combat text off again, the game's numbers back")
  -- made by an older version: offered the new one, once
  RL.Apply(one)
  RL.Store().ver[s.current] = nil
  ok(RL.Old(), "a layout from before is noticed")
  RL.Resize()
  ok(RL.ask:IsShown() and RL.ask.go.label:GetText() == "Update it", "and offered the new places")
  do
    local a = RL.ask
    ok(a.edit:GetText() ~= "" and string.find(a.edit:GetText(), "old", 1, true) and a.label:IsShown() and a.label:GetText() == "Save it as", "the copy has a name, and the box says what it is for (" .. tostring(a.edit:GetText()) .. ")")
    ok(a.text:GetWidth() == 430 and a.find:GetWidth() == 430, "long texts have a width: they break the line")
    local label, edit, find = -a.label.point[5], -a.edit.point[5], -a.find.point[5]
    ok(label >= 50 + 28 and edit == label + 20 and find == edit + 38 and a:GetHeight() >= find + 28 + 60, "one under the other, nothing on anything")
    if a:GetScript("OnUpdate") then Mock.Run(a, "OnUpdate") end
    ok(a.edit:GetText() ~= "" and not a:GetScript("OnUpdate"), "the name is put in once more in the next frame, then it rests")
  end
  Mock.Run(RL.ask.no, "OnClick")
  RL.Back() BW.Place()
  s.readytext = "0"
  RL.Apply(one, true)
  ok(not C.sct.enabled, "Combat text too off: it stays switched as it was")
  s.readytext = nil
  RL.Back() BW.Place()
  CT:SetEnabled(was)
  if C.blizz then C.blizz.combattext = wasbl end
  C.sct.gameHad = nil
  L.SaveCurrent()
  for n, v in pairs(keepg) do _G[n] = v end
  for _, n in ipairs({ "BigWigsBars", "BigWigsMessages", "BigWigsWarningSign" }) do if not keepg[n] then _G[n] = nil end end
end

-- the page
ok(O.BUILD.readylayouts and O.BUILD.ufpower, "both pages registered")
local okb, err = pcall(function() O:Page("readylayouts") O:Page("ufpower") end)
ok(okb, "both pages build: " .. tostring(err))
ok(RL.tiles and RL.tiles[1], "pictures on the page")
do
  local okv, errv = pcall(function()
    RL.View("ALL")
    local n = 0
    for _, t in ipairs(RL.grid) do if t:IsShown() then n = n + 1 end end
    assert(n == 28, n .. " of 28")
    assert(not RL.big:IsShown(), "the big one is away")
    Mock.Run(RL.grid[28], "OnClick")
    assert(RL.view == "DRUID" and RL.big:IsShown() and not RL.grid[1]:IsShown() and RL.picked == RL.grid[28].spec.key, "a click opens it big: " .. tostring(RL.view) .. " " .. tostring(RL.picked))
    local made = table.getn(RL.tiles)
    for _, class in ipairs(RL.ORDER) do RL.View(class) end
    assert(table.getn(RL.tiles) == made and made == 4, "the same tiles again (" .. made .. ")")
  end)
  ok(okv, "all classes on the page: " .. tostring(errv))
end

-- (22 Dec 2026) your screen is saved and named before anything changes
local function Click(b) Mock.Run(b, "OnClick") end
local n0 = reloads
RL.Use(one)
ok(RL.ask:IsShown() and s.current == home and reloads == n0, "a click on Use asks first, nothing changes yet")
ok(RL.ask.edit:GetText() == home, "with the name it has now")
Click(RL.ask.no)
ok(not RL.ask:IsShown() and s.current == home and reloads == n0, "Cancel: nothing happened")
RL.Use(one)
RL.ask.edit:SetText("  ")
Click(RL.ask.go)
ok(RL.ask:IsShown() and s.current == home and RL.ask.bad:GetText() ~= "", "no name: it says so and waits")
RL.ask.edit:SetText("My old one")
Click(RL.ask.go)
ok(not RL.ask:IsShown() and L.Has("My old one") and not L.Has(home) and s.saved["My old one"].cfg ~= nil or s.saved["My old one"].pos ~= nil, "saved under the name you gave it")
ok(RL.Now() == one.key and reloads == n0 + 1, "then the layout goes on, one reload")
ok(RL.Store().from == "My old one", "and it knows the way back")
-- a ready-made one keeps being one under another name
local now = s.current
L.Rename(now, "Renamed")
ok(RL.Now() == one.key and RL.NameOf(one) == "Renamed" and RL.Store().screen.Renamed == RL.Size(), "a renamed ready-made layout is still known")
-- another screen: offered to fit, a copy first
ok(not RL.Misfit(), "it fits the screen it was made for")
RL.Screen = function() return 2560, 1440, .7 end
local old, new = RL.Misfit()
ok(old == "1920 x 1080" and new == "2560 x 1440", "another screen is noticed")
C.unitframes.player.width = "123"
RL.Fit()
Click(RL.ask.go)
ok(L.Has("Renamed old") and C.unitframes.player.width ~= "123" and not RL.Misfit(), "fitted, with a copy of it as it was")
RL.Screen = function() return 1920, 1080, .7 end
ok(RL.Back() and s.current == "My old one", "back to your own")
-- anything going wrong on the way: every setting, place and list as before
for _, sp in ipairs({ two, one }) do
  for _, where in ipairs({ "Write", "WriteAround", "Plan" }) do
    for round = 1, 2 do
      -- (round 2: the one that is on, arranged anew)
      if round == 2 then RL.Apply(sp) end
      local cfg0, pos0, cur, n, zone = L.CfgCopy(), Copy(C.position), s.current, table.getn(s.list), s.byzone.world
      local real, r0 = RL[where], reloads
      RL[where] = function(a, b, c, d, e, f, g) if where ~= "Plan" then real(a, b, c, d, e, f, g) end error("broken on purpose") end
      local good = pcall(RL.Apply, sp, true)
      RL[where] = real
      left = {}
      Cmp(cfg0, L.CfgCopy(), "") Cmp(L.CfgCopy(), cfg0, "+") Cmp(pos0, C.position, "pos") Cmp(C.position, pos0, "pos")
      ok(good and table.getn(left) == 0 and s.current == cur and table.getn(s.list) == n and s.byzone.world == zone and reloads == r0,
        sp.name .. " " .. where .. " fails, round " .. round .. ": all as before (" .. table.getn(left) .. " " .. tostring(left[1]) .. ", " .. table.getn(s.list) .. "/" .. n .. ")")
      if round == 2 then RL.Back() end
    end
  end
end
-- the one you came from is deleted: no ghost of it comes back
L.New("Spare")
RL.Apply(one)
local mineown = RL.Store().from
L.Delete(mineown)
ok(not RL.Back() and s.current ~= mineown and not s.saved[mineown], "no way back to a deleted screen")
L.Go("Spare")
left = {}
for k, v in pairs(C.disabled) do if v == "0" and dis[k] == nil then C.disabled[k] = nil end end
Cmp(whole, L.CfgCopy(), "") Cmp(L.CfgCopy(), whole, "")
ok(s.current == "Spare" and table.getn(left) == 0, "a plain switch leaves nothing of the ready-made one behind (" .. table.getn(left) .. " " .. tostring(left[1]) .. ")")

-- your saved screens: a click asks, only its Switch button switches; right-click has everything, delete too
do
  L.New("Asked")
  O:Page("layouts")
  L.PaintTiles()
  local function T(name) for _, t in ipairs(L.tiles) do if t.layout == name then return t end end end
  local function Q() local d = _G["pfQuestionDialog"] return d and d:IsShown() and d or nil end
  local function Press(f, btn) local a = _G.arg1 _G.arg1 = btn Mock.Run(f, "OnClick", btn) _G.arg1 = a end
  local function Line(m, key) for _, e in ipairs({ m:GetChildren() }) do if rawget(e, "key") == key then return e end end end
  local home, n0 = s.current, table.getn(s.list)
  Press(T("Asked"), "LeftButton")
  ok(Q() and s.current == home, "a click only asks")
  Press(Q().no, "LeftButton")
  ok(not Q() and s.current == home, "Cancel: still in the same screen")
  Press(T(home), "LeftButton")
  ok(not Q(), "the one you are in asks nothing")
  Press(T("Asked"), "RightButton")
  local m = T("Asked").menu
  ok(m:IsShown() and Line(m, "switch") and Line(m, "rename") and Line(m, "icon") and Line(m, "color") and Line(m, "delete"), "right-click: every option")
  Press(T("Asked"), "RightButton")
  ok(T("Asked").menu == m, "the menu is made once")
  Press(T(home), "RightButton")
  ok(not Line(T(home).menu, "delete") and not Line(T(home).menu, "switch") and Line(T(home).menu, "rename"), "the one you are in: no delete, no switch")
  T(home).menu:Hide()
  Press(T("Asked"), "LeftButton")
  Press(Q().yes, "LeftButton")
  ok(s.current == "Asked" and not Q(), "Switch switches")
  L.Go(home)
  L.PaintTiles()
  Press(T("Asked"), "RightButton")
  Press(Line(T("Asked").menu, "delete"), "LeftButton")
  ok(Q() and L.Has("Asked"), "Delete asks")
  Press(Q().yes, "LeftButton")
  ok(not L.Has("Asked") and table.getn(s.list) == n0 - 1 and s.current == home, "and deletes only that one")
end

-- a saved screen's picture
local shot = RL.Shot("1920x1080;player,300,600,400,640,0,0;dots,400,600,500,620,8,1;cdm,1,2,3,4,1,3;junk")
ok(shot and table.getn(shot.boxes) == 3 and shot.boxes[1].x1 == 576 and shot.boxes[2].n == 8, "a saved picture is read")
ok(not RL.Shot(nil) and not RL.Shot("x") and not RL.Shot("0x0;player,1,1,2,2,0,0"), "junk is no picture")
local pf = CreateFrame("Frame", nil, UIParent)
local okp, errp = pcall(function()
  RL.Paint(pf, shot, 220, 124)
  RL.Paint(pf, { W = 1920, H = 1080, boxes = {} }, 220, 124)
  for _, sp in pairs(keep.specs) do for _, one2 in ipairs(sp) do RL.Paint(pf, one2, 700, 394, nil, true) RL.Paint(pf, one2, 260, 90) end end
end)
ok(okp, "every picture draws, big and small: " .. tostring(errp))
do
  local odd = {}
  for _, set in ipairs(RL.SETS) do for _, sp in ipairs(RL.GROUPS[set]) do
    local d = RL.ForMe(sp)
    RL.Paint(pf, d, 260, 90)
    for _, b in ipairs(RL.Plan(d, 1920, 1080, nil, true)) do
      if not (RL.QUIET[b.id] or RL.SAMPLE[b.id] or RL.COL[b.id] or b.spells or string.find(b.id, "^bar")) then odd[b.id] = true end
    end
    -- every combat text differs from a class one's where it is seen
  end end
  ok(not next(odd), "no empty boxes in the picture (" .. tostring(next(odd)) .. ")")
end
-- whole pixels, inside the picture, and no new pieces the second time
local used = RL.Paint(pf, one, 700, 394, nil, true)
local bad, made = 0, table.getn(pf.tex)
local px = pfUI.api.ScreenPixel(pf:GetEffectiveScale())
for i = 1, used do
  local t = pf.tex[i]
  local _, _, _, x, y = t:GetPoint(1)
  for _, v in ipairs({ x, y, t:GetWidth(), t:GetHeight() }) do if math.abs(v / px - math.floor(v / px + .5)) > .01 then bad = bad + 1 end end
end
ok(bad == 0, "every edge on a whole pixel (" .. bad .. " of " .. used .. ")")
-- two pieces of one layer never lie over each other: the game picks which is on top
do
  local over, at = 0, {}
  for i = 1, used do
    local t = pf.tex[i]
    local _, _, _, x, y = t:GetPoint(1)
    at[i] = { x, -y, x + t:GetWidth(), -y + t:GetHeight(), t.layer }
    for j = 1, i - 1 do
      local a, b = at[i], at[j]
      if a[5] == b[5] and a[1] < b[3] - .1 and b[1] < a[3] - .1 and a[2] < b[4] - .1 and b[2] < a[4] - .1 then
        over = over + 1
        if over < 6 then print("   " .. a[5] .. " " .. tostring(pf.tex[i]:GetTexture()) .. " over " .. tostring(pf.tex[j]:GetTexture()) .. " at " .. math.floor(a[1]) .. "," .. math.floor(a[2])) end
      end
    end
  end
  ok(over == 0 and at[1][5] == "BACKGROUND", "every piece of the picture is seen (" .. over .. " covered)")
end
RL.Paint(pf, one, 700, 394, nil, true)
ok(table.getn(pf.tex) == made, "drawn again with the same pieces (" .. made .. ")")
RL.ask:Hide()

RL.Reload = nil
RL.Screen = realscreen
RL.SPECS = keep.specs
for k in pairs(C.layouts) do C.layouts[k] = nil end
for k, v in pairs(keep.lay) do C.layouts[k] = v end
L.synced = nil
L.Store()
C.position = keep.pos
L.ApplyCfg(keep.cfg)
s = L.Store()
ok(L.Has(home), "the list as it was")

-- power bar: draws, and hears nothing while off
local f = PB.frame
C.powerbar.enable = "1"
PB.Apply()
ok(f:IsShown(), "power bar on")
C.powerbar.text = "both"
PB.Draw(f, 50, 200, 0)
f.dirty = true
PB.Draw(f, 50, 200, 0)
ok(f.text:GetText() == "50 | 25%", "its text")
C.powerbar.text, C.powerbar.enable = "percent", "0"
PB.Apply()
ok(not f:IsShown(), "power bar off")

-- a row of an exact width
local holder = CreateFrame("Frame", nil, UIParent)
local bar = CDM.NewBar("t")
bar.fit, bar.size, bar.spacing, bar.spells = "100", "40", "0", { { name = "a", kind = "spell" }, { name = "b", kind = "spell" }, { name = "c", kind = "spell" } }
local keepreal = pfUI.realpixel
pfUI.realpixel = 1
local rows = {}
for _, e in ipairs(bar.spells) do table.insert(rows, { e = e, st = { known = true, state = "ready" } }) end
local btn = {}
local okl, errl = pcall(CDM.Layout, holder, btn, bar, rows, 3, function() return CDM.NewButton(holder) end, GetTime())
ok(okl, "a fitted row lays out: " .. tostring(errl))
if okl then
  local sum = 0
  for i = 1, 3 do sum = sum + btn[i]:GetWidth() end
  ok(sum == 100 and holder:GetWidth() == 100, "three icons share 100 pixels to the last one (" .. sum .. ")")
end
pfUI.realpixel = keepreal

-- the screen is never measured with UIParent:GetWidth() / GetHeight() (they leave the UI scale out)
do
  local found, seen = {}, 0
  for line in io.lines("init/modules.xml") do
    local _, _, file = string.find(line, 'file="%.%.\\modules\\([%w%-_]+%.lua)"')
    local h = file and io.open("modules/" .. file, "rb")
    if h then
      seen = seen + 1
      local text = h:read("*a")
      h:close()
      if string.find(text, "UIParent:GetWidth()", 1, true) or string.find(text, "UIParent:GetHeight()", 1, true) then table.insert(found, file) end
    end
  end
  ok(seen > 100 and table.getn(found) == 0, "the screen's size comes from pfUI.api.ScreenSize (" .. seen .. " files, " .. tostring(found[1]) .. ")")
end
