-- (20 Dec 2026, Morlitanan: coming from the original pfUI "action bars are literally the only thing that was kept")
local ok = octo_ok
local keep = { c = pfUI_config, i = pfUI_init, p = pfUI_profiles }
local env = pfUI.env
local function Use(c, i) _G.pfUI_config, _G.pfUI_init = c, i end

Use({ global = { font_size = "14" }, unitframes = { player = { width = "222" } }, panel = { micro = { enable = "0" } },
  tooltip = { position = "bottom" }, appearance = { border = { default = "3" } } }, { init = true, finalize = true })
_G.pfUI_profiles = {}
ok(pfUI.FromOriginal() == true, "settings of the original pfUI are known as such")
pfUI.KeepCopy("My old pfUI")
pfUI:LoadConfig()
ok(not pfUI.FromOriginal(), "once ours has loaded them they are ours: asked only once")
pfUI.KeepOriginal()
local c = pfUI_config
ok(c.global.font_size == "14" and c.unitframes.player.width == "222" and c.tooltip.position == "bottom" and c.appearance.border.default == "3",
  "their text size, frame size, tooltip place and borders are untouched")
ok(c.plates.firstlook == "1", "and our nameplate look is not put over their sizes")
local on = {}
for _, p in ipairs(pfUI.PARTS) do if pfUI.PartOn(p) then table.insert(on, p[1]) end end
ok(table.getn(on) == 0, "every extra is off (" .. table.concat(on, ", ") .. ")")
ok(c.plates.enable == "0" and c.bagsocto.enable == "0" and c.appearance.charlook == "0" and c.charframe.prof == "0"
  and c.tooltip.x_mobstats == "0" and c.unitframes.target.o_elite == "none" and c.range.enable == "0",
  "UpsiUI's own nameplates, bags, windows, tooltip and target frame")
ok(pfUI_profiles["My old pfUI"] and pfUI_profiles["My old pfUI"].meters == nil and pfUI_profiles["My old pfUI"].global.font_size == "14",
  "their old settings are kept as a profile")
-- not for anyone else
Use({}, {})
ok(not pfUI.FromOriginal(), "a new character: not from the original")
Use({ global = {}, unitframes = {} }, { wizardv2 = true })
ok(not pfUI.FromOriginal(), "an Octo user who loaded an old profile: not from the original")
Use({ global = {}, unitframes = {}, meters = {} }, {})
ok(not pfUI.FromOriginal(), "an early Octo user: not from the original")
_G.pfUI_config, _G.pfUI_init, _G.pfUI_profiles = keep.c, keep.i, keep.p
env.C = keep.c
ok(not pfUI.fromOriginal, "the new character of this test run was not taken for one from the original")
