-- XP / reputation bars moved in layout mode (29 Nov 2026, Raymon: "tiny squares ... I cannot make them bigger").
-- Run by tests\run.lua.
local ok = octo_ok
local XB = pfUI.xpbar
ok(XB and XB.UpdateConfig, "xp bar module loaded")
if not (XB and XB.UpdateConfig and _G.pfExperienceBar) then return end

local cfg = C and C.panel and C.panel.xp or pfUI_config.panel.xp
local keep = {}
for k, v in pairs(cfg) do keep[k] = v end
local posKeep = { pfUI_config.position.pfExperienceBar, pfUI_config.position.pfReputationBar }

-- tied to its panel: nothing is changed
pfUI_config.position.pfExperienceBar = nil
cfg.xp_width, cfg.xp_height, cfg.xp_mode = "5", "5", "VERTICAL"
XB:UpdateConfig()
ok(cfg.xp_width == "5" and cfg.xp_height == "5", "on its panel: its 5 x 5 settings are left as they are")

-- moved (a saved place of its own), vertical: the long side takes a real length
pfUI_config.position.pfExperienceBar = { anchor = "CENTER", xpos = 0, ypos = 0 }
XB:UpdateConfig()
ok((tonumber(cfg.xp_height) or 0) >= 40 and cfg.xp_width == "5",
  "moved, vertical: no longer a 5 x 5 square (" .. tostring(cfg.xp_width) .. " x " .. tostring(cfg.xp_height) .. ")")

-- moved, horizontal: the width takes the length
cfg.xp_width, cfg.xp_height, cfg.xp_mode = "5", "5", "HORIZONTAL"
XB:UpdateConfig()
ok((tonumber(cfg.xp_width) or 0) >= 40 and cfg.xp_height == "5",
  "moved, horizontal: as long as before (" .. tostring(cfg.xp_width) .. " x " .. tostring(cfg.xp_height) .. ")")

-- a size the player chose is kept
cfg.xp_width, cfg.xp_height = "300", "12"
XB:UpdateConfig()
ok(cfg.xp_width == "300" and cfg.xp_height == "12", "a size you set yourself is kept")

for k in pairs(cfg) do cfg[k] = keep[k] end
for k, v in pairs(keep) do cfg[k] = v end
pfUI_config.position.pfExperienceBar, pfUI_config.position.pfReputationBar = posKeep[1], posKeep[2]
XB:UpdateConfig()
