-- UpsiUI: movement speed in the unit tooltip (modules/tooltip.lua SP, 25 Dec 2026, 0edon), run by tests\tooltip-extras.lua
local ok = octo_ok
local SP, CT = pfUI.tooltip and pfUI.tooltip.speed, pfUI_config.tooltip
ok(SP and SP.Add and SP.Read, "the speed line is there")
if not SP then return end
local keep = { GetUnitSpeed = rawget(_G, "GetUnitSpeed"), GameTooltip = GameTooltip, UnitExists = UnitExists, UnitName = UnitName, set = CT.u_speed }
local lines, now, run, there, who = {}, 0, 7, true, "Rexxar"
_G.UnitExists = function() return there end
_G.UnitName = function() return who end
_G.GetUnitSpeed = function() return now, run, 0, 4.7 end
local tip = GameTooltip
local add, num = tip.AddLine, tip.NumLines
tip.AddLine = function(_, t) table.insert(lines, t) end
tip.NumLines = function() return 3 end
local oldline = rawget(_G, "GameTooltipTextLeft3")
local shown
_G.GameTooltipTextLeft3 = { GetText = function() return shown end, SetText = function(_, t) shown = t end }
local function Tick() _G.this, _G.arg1 = SP, .25 SP:GetScript("OnUpdate")() end
local function Over() lines = {} SP.Add("mouseover") shown = lines[1] end

CT.u_speed = "0"
Over()
ok(not lines[1] and not SP:IsShown(), "off: no line, nothing runs")
CT.u_speed = "1"
Over()
ok(string.find(lines[1] or "", "999999100%", 1, true) and SP:IsShown(), "standing: run speed in grey: " .. tostring(lines[1]))
now = 11.2
Tick()
ok(string.find(shown, "66ff66160%", 1, true), "rides off under the mouse: 160%, green: " .. shown)
now = 2.5
Tick()
ok(string.find(shown, "ffb04036%", 1, true), "walks: 36%")
now = 7
Tick()
ok(string.find(shown, "ffffff100%", 1, true), "runs: 100%, white")
shown = "Sentinel Belt" now = 14
Tick()
ok(shown == "Sentinel Belt" and not SP:IsShown(), "another tooltip in the window is left alone")
Over() there = false now = 7
Tick()
ok(string.find(shown, "200%", 1, true) and not SP:IsShown(), "the mouse has left: the line stays, nothing runs")
there = true Over() who = "Misha"
Tick()
ok(not SP:IsShown(), "another unit under the mouse: stops")
now, run = 0, 0
Over()
ok(not lines[1], "a totem, no speed at all: no line")
_G.GetUnitSpeed = function() error("no such unit") end
Over()
ok(not lines[1], "the DLL refuses: no line, no error")
_G.GetUnitSpeed = nil
Over()
ok(not lines[1] and not SP:IsShown(), "without ClassicAPI: no line")

tip.AddLine, tip.NumLines, _G.GameTooltipTextLeft3 = add, num, oldline
_G.GetUnitSpeed, _G.UnitExists, _G.UnitName, CT.u_speed = keep.GetUnitSpeed, keep.UnitExists, keep.UnitName, keep.set
SP:Hide()
