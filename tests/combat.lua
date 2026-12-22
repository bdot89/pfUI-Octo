-- pfUI Octo: the savings that keep a raid fight smooth stay in place (22 Dec 2026, user: "COMBAT NEEDS TO BE SUPER
-- SMOOTH"), run by tests\run.lua. What a fight costs is measured by tests\raidprof.lua (PFUI_FRAMEPROF=raid).
local ok = octo_ok
local uf = pfUI.uf

-- a raid frame with nothing to do is out at once; an event brings it back
do
  local asked = 0
  local health = UnitHealth
  _G.UnitHealth = function(u) asked = asked + 1 return health(u) end
  local f = uf.raid and uf.raid[1]
  ok(f and f.octoIdle ~= false, "a raid frame to look at")
  if f then
    local was = { f.label, f.id, f.octoIdle, f.update_full, f.update_aura, f.update_base, f.update_indicators, f.update_portrait, f.update_pvp }
    f.label, f.id = "raid", 1
    f.update_full, f.update_aura, f.update_base, f.update_indicators, f.update_portrait, f.update_pvp = nil, nil, nil, nil, nil, nil
    f.octoIdle = Mock.now + 5
    _G.this, _G.arg1 = f, .02
    asked = 0
    uf.OnUpdate()
    ok(asked == 0 and f.octoIdle == Mock.now + 5, "a raid frame with nothing waiting asks the game nothing")
    -- a roster change: so many full redraws per drawn frame, not all forty
    local drawn, refresh = 0, uf.RefreshUnit
    uf.RefreshUnit = function() drawn = drawn + 1 end
    local list = {}
    for i = 1, 20 do list[i] = setmetatable({ label = "raid", id = i, update_full = true, octoIdle = Mock.now + 5 }, { __index = f }) end
    Mock.now = Mock.now + .02
    for i = 1, 20 do _G.this = list[i] pcall(uf.OnUpdate) end
    ok(drawn == uf.FULL_PER_FRAME, "a roster change redraws " .. uf.FULL_PER_FRAME .. " raid frames per drawn frame (" .. drawn .. ")")
    local n = 1
    while drawn < 20 and n < 10 do
      Mock.now = Mock.now + .02
      n = n + 1
      for i = 1, 20 do if list[i].update_full then _G.this = list[i] pcall(uf.OnUpdate) end end
    end
    ok(drawn == 20 and n == 4, "and all of them a moment later (" .. drawn .. " in " .. n .. " frames)")
    uf.RefreshUnit = refresh
    f.label, f.id, f.octoIdle, f.update_full, f.update_aura, f.update_base, f.update_indicators, f.update_portrait, f.update_pvp = unpack(was, 1, 9)
  end
  _G.UnitHealth = health
  _G.this, _G.arg1 = nil, nil
end

-- the action bars: a stance change redraws a few buttons per drawn frame, somebody else's gear none
if pfUI.bars and pfUI.bars.ButtonFullUpdate then
  local bars = pfUI.bars
  local full, count = bars.ButtonFullUpdate, 0
  local waiting = function() local n = 0 for _ in pairs(bars.update) do n = n + 1 end return n end
  for id in pairs(bars.update) do bars.update[id] = nil end
  bars.ButtonFullUpdate = function() count = count + 1 end
  local function Fire(e, a) _G.this, _G.event, _G.arg1 = bars, e, a bars:GetScript("OnEvent")() end
  Fire("UNIT_INVENTORY_CHANGED", "raid7")
  ok(waiting() == 0, "another player's gear leaves the action bars alone")
  Fire("PLAYER_ENTER_COMBAT")
  ok(waiting() == 0, "auto attack redraws no whole button")
  Fire("UNIT_INVENTORY_CHANGED", "player")
  ok(waiting() > 40, "your own gear marks them all")
  Mock.now = Mock.now + 5
  _G.this = bars
  pcall(bars:GetScript("OnUpdate"))
  ok(count <= 36, "but they are not all redrawn in one frame (" .. count .. ")")
  for i = 1, 20 do Mock.now = Mock.now + .02 _G.this = bars pcall(bars:GetScript("OnUpdate")) end
  ok(waiting() == 0, "and all of them are done a moment later (" .. waiting() .. " left)")
  bars.ButtonFullUpdate = full
  _G.this, _G.event, _G.arg1 = nil, nil, nil
end

-- the combat log: the templates a line can match are picked by the words in it, and the answer is the same as before
local M = pfUI.meters
if M and M.SpecsFor then
  local list = M.SpecsFor("CHAT_MSG_SPELL_FRIENDLYPLAYER_DAMAGE")
  ok(list.nn and list.nn > 0, "the fixed words of the templates are known")
  local every = true
  for i = 1, list.n do if list[i].needle == nil then every = false end end
  ok(every, "for every template")
end

-- the threat window's order: the walk gives what sorting gave
if M and M.SteadyOrder then
  local keep = M.threatOrder
  M.threatOrder = {}
  local a = { { name = "A", perc = 50 }, { name = "B", perc = 90 }, { name = "C", perc = 70 } }
  local o = M.SteadyOrder(a, 100)
  ok(o[1].name == "B" and o[2].name == "C" and o[3].name == "A", "a new list is highest first")
  a[1].perc = 71
  o = M.SteadyOrder(a, 100)
  ok(o[2].name == "C", "a hair above changes no places")
  a[1].perc = 95
  o = M.SteadyOrder(a, 100)
  ok(o[1].name == "A" and o[2].name == "B" and o[3].name == "C", "well above goes all the way up")
  M.threatOrder = keep
end

-- memory: the vendor prices are one text, answered like a table; the options' sidebar is not built at login
do
  local list = pfUI.PackedList(":1=2,3:40=5,60:41=7,0:1000=11,12")
  ok(list[1] == "2,3" and list[41] == "7,0" and list[1000] == "11,12" and not list[2] and not list[4] and not list["x"], "packed prices are found, others are not")
  ok(rawget(list, 41) == "7,0", "and remembered")
  local many, last = {}, nil
  for i = 1, 3000 do many[i] = ":" .. (i * 3) .. "=" .. i .. "," .. (i + 1) end
  list = pfUI.PackedList(table.concat(many))
  local good = true
  for i = 1, 9100 do
    local want = math.mod(i, 3) == 0 and i <= 9000 and (i / 3) .. "," .. (i / 3 + 1) or nil
    if (list[i] or nil) ~= want then good, last = false, i end
  end
  ok(good, "every one of 3,000 packed prices, and none between them (" .. tostring(last) .. ")")
end

-- pfUI's own category list never shows behind an options page (22 Dec 2026: seen in a picture)
do
  local g = pfUI.gui
  local was = g:IsShown()
  g:Show()
  local seen
  for _, cat in ipairs(g.frames.order or {}) do
    local name = cat.text and cat.text:GetText()
    if cat:IsVisible() then seen = (seen and seen .. ", " or "") .. tostring(name) end
  end
  ok(not seen, "the old category list stays out of sight (" .. tostring(seen) .. ")")
  if not was then g:Hide() end
end
