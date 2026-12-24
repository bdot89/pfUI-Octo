-- pfUI Octo: the memory map in the performance window (24 Dec 2026, Lobo), run by tests\run.lua
local ok = octo_ok
local PW = pfUI.perf and pfUI.perf.win
if not (PW and PW.MapList) then ok(false, "the memory map is loaded") return end
local keep = { a = PW.addons, m = PW.mode, s = PW.sort, o = PW.offset, on = PW.on, g = rawget(_G, "gcinfo"), u = rawget(_G, "GetAddOnMemoryUsage"),
  shown = PW.frame and PW.frame:IsShown(), step = PW.StepAddons, at = PW.mapAt }
PW.StepAddons = function() end
_G.GetAddOnMemoryUsage = function() return 0 end
_G.gcinfo = function() return 100000 end

PW.addons = { pfUI = { mem = 60000 }, BigWigs = { mem = 20000 }, Bagshui = { mem = 9000 }, Tiny = { mem = 100 }, Tiny2 = { mem = 50 }, Off = { mem = 0 } }
local list, total = PW.MapList()
ok(total == 100000 and list[1].name == "pfUI" and list[2].name == "BigWigs" and list[3].rest and list[3].kb == 10850, "biggest first, and what no add-on holds")
ok(table.getn(list) == 5 and list[5].name == "2 small add-ons" and list[5].kb == 150, "tiny add-ons share one block")

-- every block inside the field, none over another, each as big as its share
local function Check(l, w, h, what)
  PW.Squarify(l, w, h)
  local sum, bad = 0, nil
  for _, e in ipairs(l) do sum = sum + e.kb end
  for i, e in ipairs(l) do
    if e.x < -.01 or e.y < -.01 or e.x + e.w > w + .01 or e.y + e.h > h + .01 then bad = "outside " .. i end
    if math.abs(e.w * e.h - w * h * e.kb / sum) > 1 then bad = "wrong size " .. i end
    for j = i + 1, table.getn(l) do
      local o = l[j]
      if e.x + .01 < o.x + o.w and o.x + .01 < e.x + e.w and e.y + .01 < o.y + o.h and o.y + .01 < e.y + e.h then bad = i .. " over " .. j end
    end
  end
  ok(not bad, "map " .. what .. ": every block in its place (" .. tostring(bad) .. ")")
end
Check(list, 664, 336, "of five")
local many = {}
for i = 1, 32 do many[i] = { name = "a" .. i, kb = 90000 / (i * i) } end
Check(many, 664, 336, "of 32")
Check({ { name = "one", kb = 5 } }, 664, 336, "of one")
PW.Squarify({}, 664, 336)

-- the window: the map in place of the list, and back
PW.Toggle(true)
PW.Show("map")
local f = PW.frame
ok(f.map:IsShown() and not f.rows[1]:IsShown() and not f.heads[1]:IsShown() and not f.scan:IsShown() and f.clean:IsShown(), "the map takes the list's place")
local up = 0
for _, b in ipairs(f.map.blocks) do if b:IsShown() then up = up + 1 end end
ok(up == 5 and f.map.blocks[1].e.name == "pfUI" and not f.map.empty:IsShown(), "a block each (" .. up .. ")")
_G.this = f.map.blocks[5]
local fine, err = pcall(f.map.blocks[5]:GetScript("OnEnter"))
_G.this = f.map.blocks[1]
local fine2, err2 = pcall(f.map.blocks[1]:GetScript("OnEnter"))
ok(fine and fine2, "pointing at a block (" .. tostring(err or err2) .. ")")
PW.addons = { pfUI = { mem = 99900 } }
PW.Refresh()
ok(f.map.blocks[1]:IsShown() and not f.map.blocks[2]:IsShown(), "fewer add-ons: the other blocks go")
f.map.blocks[1]:GetScript("OnClick")()
ok(PW.mode == "addons" and PW.sort == "mem" and f.rows[1]:IsShown() and f.heads[1]:IsShown() and not f.map:IsShown() and not f.clean:IsShown(), "a click: the list, by memory")
_G.GetAddOnMemoryUsage = false
PW.Show("map")
ok(f.map.empty:IsShown() and not f.map.blocks[1]:IsShown(), "without ClassicAPI: says so, no error")
_G.SlashCmdList.PFPERF("map")
ok(PW.mode == "map" and f:IsShown(), "/pfperf map")

-- a picture of it (tests\windowshot.lua)
if Mock.Shot and os.getenv("PFUI_SHOT") then
  _G.GetAddOnMemoryUsage = function() return 0 end
  _G.gcinfo = function() return 171000 end
  PW.addons = {}
  for name, mb in pairs({ pfUI = 96, BigWigs = 21, Bagshui = 9.5, DmorphOcto = 7.2, aux = 6.1, WhoDidIt = 4.4, OctoBG = 3.1, EPLTowers = 1.4,
    SuperCleveRoidMacros = 2.6, Chronicle = 1.9, KillShot = .7, OctoPace = .1, HoryTalents = .5, EGM = .3 }) do PW.addons[name] = { mem = mb * 1024 } end
  PW.note = nil
  PW.Refresh()
  f:ClearAllPoints()
  f:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 40, -40)
  Mock.Shot("memorymap", f)
end

_G.this = nil
rawset(_G, "gcinfo", keep.g)
rawset(_G, "GetAddOnMemoryUsage", keep.u)
PW.StepAddons, PW.addons, PW.mapAt = keep.step, keep.a, keep.at
PW.Show("scripts")
PW.mode, PW.sort, PW.offset, PW.on = keep.m, keep.s, keep.o, keep.on
if not keep.shown then f:Hide() end
