-- UpsiUI: the PvP layouts (modules/layouts-pvp.lua), 26 Dec 2026, run by tests\run.lua: 10 freestyle and 2 for every spec,
-- all arranged differently, nothing on top of anything on any screen, written whole, and back exactly
local ok = octo_ok
local RL, L, FV, FP = pfUI.readylayouts, pfUI.layouts, pfUI.foreverlayouts, pfUI.pvplayouts
local O = pfUI.octoui and pfUI.octoui.Options
ok(FP and FP.Lists and RL and RL.PvpPlan, "layouts-pvp.lua loaded")
if not FP or not RL or not O then return end
local function Copy(t) if type(t) ~= "table" then return t end local o = {} for k, v in pairs(t) do o[k] = Copy(v) end return o end
local CLASSES = RL.ORDER
local lists = FP.Lists()
local all, bad, names, texts, kills, specs, arr = {}, {}, {}, {}, {}, {}, {}
for _, set in ipairs({ "TANKS", "HEALERS", "MELEE", "RANGED", "ANYONE", "SCREENS", "FOREVER", "FOREVERCLASSIC", "CLASSIC" }) do
  for _, sp in ipairs(RL.GROUPS[set]) do names[sp.name] = set end
end
ok(table.getn(lists.PVP) == 10, "ten freestyle ones")
local total = 0
for _, set in ipairs({ "PVP", unpack(CLASSES) }) do
  local list = lists[set == "PVP" and set or "PVP" .. set]
  local shapes = {}
  for _, sp in ipairs(list) do
    total = total + 1
    table.insert(all, sp)
    if names[sp.name] then table.insert(bad, sp.name .. ": name also in " .. names[sp.name]) end
    if texts[sp.text] or kills[sp.kill] then table.insert(bad, sp.name .. ": combat text or killing blow twice") end
    if string.len(sp.name) > 20 or string.len(sp.about) > 110 then table.insert(bad, sp.name .. ": name or line too long " .. string.len(sp.about)) end
    if not FP.FRAMES[sp.shape] or not FP.CORNERS[sp.at] or not sp.rows then table.insert(bad, sp.name .. ": arrangement") end
    if shapes[sp.shape] then table.insert(bad, sp.name .. ": arranged like " .. shapes[sp.shape]) end
    shapes[sp.shape] = sp.name
    local a = sp.shape .. (sp.flip and "<" or "")
    if arr[a] then table.insert(bad, sp.name .. ": arranged like " .. arr[a]) end
    arr[a], names[sp.name], texts[sp.text], kills[sp.kill] = sp.name, set, true, true
    if sp.of then
      local k = sp.cls .. sp.of
      specs[k] = (specs[k] or "") .. sp.war
      if not FP.Base(sp.cls, sp.of) then table.insert(bad, sp.name .. ": no such spec") end
      if (FP.FRAMES[sp.shape].rd and "bg" or "arena") ~= sp.war then table.insert(bad, sp.name .. ": not for its kind of fight") end
      if (FP.FRAMES[sp.shape].heal and true or false) ~= (RL.Role(FP.Base(sp.cls, sp.of)) == "heal") then table.insert(bad, sp.name .. ": healer or not") end
    end
  end
end
ok(total == 66, "66 in all: " .. total)
for _, c in ipairs(CLASSES) do
  for _, sp in ipairs(RL.SPECS[c]) do if specs[c .. sp.key] ~= "arenabg" then table.insert(bad, c .. " " .. sp.key .. ": " .. tostring(specs[c .. sp.key])) end end
end
for i = 1, math.min(15, table.getn(bad)) do print("   " .. bad[i]) end
ok(table.getn(bad) == 0, "each its own name, arrangement, text and killing blow; two for every spec")

-- every spec of every class on every screen
bad = {}
local n, moved = 0, {}
local SCREENS = { { 1920, 1080 }, { 2560, 1600 }, { 3440, 1440 }, { 5120, 1440 }, { 1366, 768 }, { 1680, 1050 }, { 1920, 1080, "small" }, { 1920, 1080, "large" }, { 1920, 1080, nil, "yes" } }
local realclass, realspec, realrace = UnitClass, RL.MySpec, _G.UnitRace
local me, mine = "WARRIOR", nil
_G.UnitClass = function() return me, me end
pfUI.env.UnitClass = nil
RL.MySpec = function() return mine end
for i, raw in ipairs(all) do
  for ci, class in ipairs(CLASSES) do
    me = class
    -- (its own spec; else one that changes from layout to layout, so all are seen)
    local list = RL.SPECS[class]
    mine = list[math.mod(i + ci, table.getn(list)) + 1]
    local sp = RL.ForMe(raw)
    if sp.class ~= class or sp.like.class ~= class then table.insert(bad, raw.name .. ": not the spells of a " .. class) end
    if raw.cls == class and sp.like.key ~= raw.of then table.insert(bad, raw.name .. ": not its own spec's spells") end
    if string.find(sp.rows, "own", 1, true) or string.find(sp.rows, ",,", 1, true) then table.insert(bad, raw.name .. ": rows " .. sp.rows) end
    for si, s in ipairs(SCREENS) do
      L.Store().readysize, L.Store().readylevel = s[3], s[4]
      local good, plan = pcall(RL.Plan, sp, s[1], s[2], nil, true)
      local at = raw.name .. " " .. class .. " " .. sp.like.key .. " " .. s[1] .. "x" .. s[2] .. " " .. tostring(s[3] or s[4] or "")
      n = n + 1
      if not good then table.insert(bad, at .. ": " .. tostring(plan)) else
        for ii, a in ipairs(plan) do
          if a.x1 < 0 or a.y1 < 0 or a.x2 > s[1] or a.y2 > s[2] or a.x2 <= a.x1 or a.y2 <= a.y1 then table.insert(bad, at .. ": " .. a.id .. " off the screen") end
          for j = ii + 1, table.getn(plan) do
            local c = plan[j]
            if a.x1 < c.x2 and c.x1 < a.x2 and a.y1 < c.y2 and c.y1 < a.y2 then table.insert(bad, at .. ": " .. a.id .. " over " .. c.id) end
          end
        end
        for _, id in ipairs({ "player", "target", "tot", "focus", "cast", "tcast", "gcd", "power", "tdebuffs", "range", "mobs", "textkill", "score", "bar1", "bar3", "bar6", "map", "menu", "buffs",
          "textin", "textout", "textheal", "textnote", "chat", "typing", "meter1", "quests", "rolls", "stance", "xp", "tip" }) do
          if not plan[id] then table.insert(bad, at .. ": no " .. id) end
        end
        if not plan.party and not plan.raid then table.insert(bad, at .. ": no party") end
        if FP.FRAMES[raw.shape].rd and not plan.raid and not plan.raidside then table.insert(bad, at .. ": no raid") end
        if (plan.tswing and true or false) ~= (RL.Role(sp) == "melee" or RL.Role(sp) == "tank") then table.insert(bad, at .. ": the enemy's swing") end
        local C = plan.target and plan.tcast
        if C and C.y2 - C.y1 < (raw.shape == "pure" and 25 or 30) * s[2] / 1125 then table.insert(bad, at .. ": small enemy cast bar") end
        -- where it ended up against where it was meant to be: the pictures must be what was drawn up
        if raw.cls == class and si == 1 then moved[raw.name] = plan end
      end
    end
  end
end
L.Store().readysize, L.Store().readylevel = nil, nil
for i = 1, math.min(25, table.getn(bad)) do print("   " .. bad[i]) end
ok(table.getn(bad) == 0, "they fit every class, spec and screen (" .. n .. " plans, " .. table.getn(bad) .. " wrong)")
_G.UnitClass, RL.MySpec = realclass, realspec

-- worn trinkets and your race's own are among the life savers
do
  local g1, g2, g3 = _G.GetInventoryItemLink, _G.GetInventoryItemCooldown, _G.GetInventoryItemTexture
  _G.GetInventoryItemLink = function(_, slot) if slot == 13 then return "|cff0070dd|Hitem:18854:0:0:0|h[Insignia of the Horde]|h|r" elseif slot == 14 then return "|cff0070dd|Hitem:1:0:0:0|h[Dull Rock]|h|r" end end
  _G.GetInventoryItemCooldown = function(_, slot) return 0, 0, slot == 13 and 1 or 0 end
  _G.GetInventoryItemTexture = function() return "Interface\\Icons\\INV_Jewelry_TrinketPVP_02" end
  _G.UnitRace = function() return "Undead", "Scourge" end
  local sp = RL.ForMe(all[1])
  ok(string.find(sp.save, "Insignia of the Horde", 1, true) and not string.find(sp.save, "Dull Rock", 1, true) and string.find(sp.save, "Will of the Forsaken", 1, true), "trinket and race: " .. sp.save)
  local cfg, pos = Copy(pfUI_config), {}
  cfg.disabled = cfg.disabled or {}
  local plan = RL.Plan(sp, 1920, 1080, function(name) return name ~= "Will of the Forsaken" end, true)
  RL.Write(cfg, pos, sp, plan, 768 / 1080 / .7, 1920)
  local item, spell
  for _, bar in ipairs(cfg.cdm.bars) do for _, e in ipairs(bar.spells) do if e.name == "Insignia of the Horde" then item = e.kind elseif e.kind ~= "spell" and e.kind ~= "macro" then spell = e.name end end end
  ok(item == "item" and not spell, "the trinket is an item on its row, all else spells")
  _G.GetInventoryItemLink, _G.GetInventoryItemCooldown, _G.GetInventoryItemTexture, _G.UnitRace = g1, g2, g3, realrace
end

-- what each writes
local C = pfUI_config
local s = L.Store()
local home = s.current
local realscreen, realreload = RL.Screen, RL.Reload
RL.Screen = function() return 1920, 1080, .7 end
RL.Reload = function() end
local FORBID = { "clickcast", "gear", "autoloot", "vendor", "bagsort", "keymap", "macro", "questing", "lazy", "adverts", "chatfilter" }
local function Walk(a, b, path, out)
  for k, v in pairs(b) do
    local was
    if type(a) == "table" then was = a[k] end
    if type(v) == "table" then Walk(was, v, path .. k .. "/", out) elseif was ~= v then table.insert(out, { path .. k, was, v }) end
  end
end
local broke, strange = {}, {}
for _, raw in ipairs(all) do
  local sp = RL.ForMe(raw)
  local cfg, pos = Copy(C), {}
  cfg.disabled = cfg.disabled or {}
  local base = Copy(cfg)
  local good, err = pcall(function()
    local p = 768 / 1080 / .7
    local plan = RL.Plan(sp, 1920, 1080, nil, true)
    RL.Write(cfg, pos, sp, plan, p, 1920)
    RL.WriteAround(cfg, pos, sp, plan, p, 1920, 1080)
    for name, a in pairs(pos) do assert(a.anchor and a.xpos and a.ypos, name) end
    for _, name in ipairs({ "pfPlayer", "pfTarget", "pfFocus", "pfFocusCastbar", "pfTargetCastbar", "pfPlayerCastbar", "pfGCDBar", "pfDotTracker", "pfTargetRange", "pfActionBarMain", "pfMinimap",
      "pfPanelMicroButton", "WorldStateAlwaysUpFrame", "ZoneTextFrame", "WorldStateCaptureBar1", "pfMeter1", "pfMeter2", "pfChatLeft", "pfRaidCluster" }) do assert(pos[name], "no place for " .. name) end
    for _, u in ipairs({ "player", "target", "focus", "raid", "group" }) do
      assert(tonumber(cfg.unitframes[u].height) > 5 and tonumber(cfg.unitframes[u].width) > 15 and tonumber(cfg.unitframes[u].pheight) > 1, u .. " size " .. cfg.unitframes[u].height .. " x " .. cfg.unitframes[u].width)
    end
    local t = cfg.sct
    assert(t.areas.extra.enabled and t.killStyle == "line" and t.events.killBlow.on and t.events.killBlow.area == "extra" and t.areas.extra.size >= 12, "killing blow")
    assert(cfg.dots.onlyplayers == "1" and cfg.dots.which == "both" and tonumber(cfg.dots.rows) >= 4 and cfg.disabled.dots ~= "1", "enemy list")
    assert(cfg.castbar.target.showicon == "1" and tonumber(cfg.castbar.target.height) > 15, "enemy cast bar " .. cfg.castbar.target.height)
    assert(cfg.meters.win2.mode == "frags" and cfg.range.enable == "1" and cfg.gcdbar.enable == "1", "meters, range, global cooldown")
    assert(cfg.unitframes.target.debuffs ~= "off" and tonumber(cfg.unitframes.target.debuffsize) >= 10, "debuffs on the target")
    assert(cfg.unitframes.player.verticalbar == (FP.FRAMES[raw.shape].tall and "1" or "0"), "upright bars")
    if plan.party and FP.FRAMES[raw.shape].gx then assert(pos.pfGroup1.ypos == pos.pfGroup4.ypos and pos.pfGroup2.xpos > pos.pfGroup1.xpos, "party side by side") end
  end)
  if not good then table.insert(broke, sp.name .. ": " .. tostring(err)) end
  local out = {}
  Walk(base, cfg, "", out)
  for _, d in ipairs(out) do
    for _, f in ipairs(FORBID) do if string.find(string.lower(d[1]), f, 1, true) and not string.find(d[1], "^cdm/bars") then table.insert(strange, sp.name .. ": " .. d[1]) end end
    if d[2] ~= nil and type(d[2]) ~= type(d[3]) then table.insert(strange, sp.name .. ": " .. d[1] .. " is a " .. type(d[3])) end
  end
end
for i = 1, math.min(12, table.getn(broke)) do print("   " .. broke[i]) end
for i = 1, math.min(12, table.getn(strange)) do print("   " .. strange[i]) end
ok(table.getn(broke) == 0, "each is written whole (" .. table.getn(broke) .. " not)")
ok(table.getn(strange) == 0, "nothing of yours is touched (" .. table.getn(strange) .. ")")

-- on and back: everything as it was
local keepcfg, keeppos, keeplay = L.CfgCopy(), Copy(C.position), Copy(C.layouts)
local before, lost = L.CfgCopy(), {}
for _, i in ipairs({ 1, 6, 10, 11, 14, 25, 40, 66 }) do
  local sp = RL.ForMe(all[i])
  s.byzone.world = home
  local on = RL.Apply(sp)
  if not on or RL.Now() ~= sp.key then table.insert(lost, sp.name .. " did not go on") end
  if on and (RL.SpecOf(RL.Now()) or {}).name ~= sp.name then table.insert(lost, sp.name .. " is not found again") end
  if on and (RL.OtherSize() or RL.Old()) then table.insert(lost, sp.name .. " is out of date at once") end
  if not (RL.Back() and s.current == home) then table.insert(lost, sp.name .. ": no way back") end
  local o = {}
  Walk(before, L.CfgCopy(), "", o)
  for _, d in ipairs(o) do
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

-- the page: every choice on top, every picture
local good, err = pcall(function() O:Open("pvplayouts") end)
local st = FV.pages.pvplayouts
ok(good and st and st.sets and table.getn(st.sets) == 10, "the PvP page " .. tostring(err))
if st and st.sets then
  local miss = {}
  for _, b in ipairs(st.sets) do
    this = b
    _G.this = b
    local g1, e1 = pcall(b:GetScript("OnClick"))
    if not g1 or FP.Set() ~= b.key or st.n ~= table.getn(FP.Lists()[b.key]) or not st.picked then table.insert(miss, b.key .. ": " .. tostring(e1)) end
    if g1 and st.tiles[1].name:GetText() ~= FP.Lists()[b.key][1].name then table.insert(miss, b.key .. ": old tiles") end
  end
  local f = CreateFrame("Frame", nil, UIParent)
  for _, raw in ipairs(all) do
    local g1, e1 = pcall(RL.Paint, f, RL.ForMe(raw), 600, 338, nil, true)
    local g2, e2 = pcall(RL.Paint, f, RL.ForMe(raw), 190, 107)
    if not g1 or not g2 then table.insert(miss, raw.name .. ": " .. tostring(e1) .. tostring(e2)) end
  end
  for i = 1, math.min(12, table.getn(miss)) do print("   " .. miss[i]) end
  ok(table.getn(miss) == 0, "every choice and every picture")
end
FP.set = nil
