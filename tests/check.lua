-- /pfui check (29 Nov 2026, Wolfahrt): the report runs without errors and says what a player needs to paste.
-- Run by tests\run.lua.
local ok = octo_ok
ok(type(pfUIOctoCheck) == "function", "pfUIOctoCheck exists")
if type(pfUIOctoCheck) ~= "function" then return end

local cfg = pfUI_config.autoloot
local keepEnable = cfg and cfg.enable
local good, lines = pcall(pfUIOctoCheck)
ok(good and type(lines) == "table" and table.getn(lines) >= 5, "the report runs (" .. tostring(good and table.getn(lines) or lines) .. ")")
if good and type(lines) == "table" then
  local all = table.concat(lines, "\n")
  ok(string.find(all, "UpsiUI check", 1, true), "it names itself and the version")
  ok(string.find(all, "DLLs: ClassicAPI", 1, true), "it lists the DLLs")
  ok(string.find(all, "UpsiQuest: ", 1, true), "it says which quest helper runs")
  ok(string.find(all, "Auto Loot: module", 1, true), "it says how Auto Loot stands")
  ok(not string.find(all, "|c", 1, true), "plain text, fit to paste")
end
if cfg then
  cfg.enable = "0"
  local _, l2 = pcall(pfUIOctoCheck)
  ok(type(l2) == "table" and string.find(table.concat(l2, "\n"), "switch OFF", 1, true), "Auto Loot switched off is spelled out")
  cfg.enable = keepEnable
end
-- the slash command answers too (prints, no error)
local good2, err = pcall(SlashCmdList.PFUI, "check")
ok(good2, "/pfui check runs: " .. tostring(err))
