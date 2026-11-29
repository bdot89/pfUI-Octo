-- pfUI Octo: OctoShare characters (modules/octoshare-alts.lua, emp's design, 29 Nov 2026), run by tests\run.lua.
local ok = octo_ok
local OS = pfUI.octoshare
local A = OS and OS.alts
ok(A and A.Check and A.Entries and A.Parts, "OctoShare characters loaded (pfUI.octoshare.alts)")
if not A then return end

local keep = {}
for _, k in ipairs({ "UnitName", "UnitLevel", "UnitClass", "UnitFactionGroup", "IsInGuild", "GetGuildInfo", "GetRealmName",
  "ImportFile", "ExportFile" }) do keep[k] = rawget(_G, k) end
local me = "Mainone"
_G.UnitName = function() return me end
_G.UnitLevel = function() return 60 end
_G.UnitClass = function() return "Warrior", "WARRIOR" end
_G.UnitFactionGroup = function() return "Horde" end
_G.IsInGuild = function() return 1 end
_G.GetGuildInfo = function() return "ERROR", "Member", 3 end
_G.GetRealmName = function() return "Y'Shaarj" end
_G.ImportFile, _G.ExportFile = nil, nil
pfUI_cache = pfUI_cache or {}
pfUI_cache.octoalts = nil

ok(A.On(), "on by default (no switch touched)")
ok(A.Note() and A.DB().chars.Mainone and A.DB().chars.Mainone.f == "H", "this character is noted with its faction")
me = "Altone"
A.Note()
local e = A.Entries()
ok(table.getn(e) == 1 and string.find(e[1], "^Mainone%.H%.60%.WARRIOR%.ERROR%.a$"), "the alt lists the main, source a (" .. tostring(e[1]) .. ")")

-- what goes to the bot
local sent = {}
local realBot, realEnabled, realMaster = OS.EmitBot, OS.Enabled, OS.Master
OS.EmitBot = function(kind, payload) table.insert(sent, kind .. "^" .. payload) end
OS.Enabled = function() return true end
OS.Master = function() return "Errorgchat" end
ok(A.Report() == 1 and string.find(sent[1], "^al%^%d+%^1%^1%^Mainone%.H"), "one part sent (" .. tostring(sent[1]) .. ")")
sent = {}
ok(A.Report() == nil and table.getn(sent) == 0, "an unchanged list is not sent again")
A.SetSkip(true)
ok(table.getn(sent) == 1 and string.find(sent[1], "%^%-$"), "left out: the earlier list is withdrawn with '-'")
A.SetSkip(false)

-- long lists are split under the room the bot route leaves
local many = {}
for i = 1, 20 do table.insert(many, "Character" .. i .. ".A.60.PRIEST.Some Long Guild Name.p") end
local parts = A.Parts(many)
local fits = true
for _, p in ipairs(parts) do if string.len(p) > A.PART then fits = false end end
ok(table.getn(parts) > 1 and fits, "a long list is split into parts of at most " .. A.PART .. " (" .. table.getn(parts) .. " parts)")

OS.EmitBot, OS.Enabled, OS.Master = realBot, realEnabled, realMaster
pfUI_cache.octoalts = nil
for k, v in pairs(keep) do _G[k] = v end
