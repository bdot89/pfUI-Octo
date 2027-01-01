if UpsiUI_Skip then return end -- load pfUI environment
setfenv(1, pfUI:GetEnvironment())

-- octo (23 Nov 2026, Javelin: "a specific default button that sets the specific color back to its default"):
-- every default handed to UpdateConfig is noted, so an options page can put one setting back.
-- pfUI.configDefaults[group].v[entry] / [group].s[subgroup][entry]
pfUI.configDefaults = pfUI.configDefaults or {}
local function NoteDefault(group, subgroup, entry, value)
  if not group or not entry or value == nil or type(value) == "table" then return end
  local d = pfUI.configDefaults[group]
  if not d then d = { v = {}, s = {} } pfUI.configDefaults[group] = d end
  if subgroup then
    d.s[subgroup] = d.s[subgroup] or {}
    if d.s[subgroup][entry] == nil then d.s[subgroup][entry] = value end
  elseif d.v[entry] == nil then
    d.v[entry] = value
  end
end

-- the default of tbl[key], where tbl is one of pfUI_config's groups or subgroups (nil when unknown)
function pfUI.ConfigDefault(tbl, key)
  if type(tbl) ~= "table" or not key or type(pfUI_config) ~= "table" then return nil end
  for g, gt in pairs(pfUI_config) do
    local d = pfUI.configDefaults[g]
    if d and type(gt) == "table" then
      if gt == tbl then return d.v[key] end
      for s, st in pairs(gt) do
        if st == tbl then return d.s[s] and d.s[s][key] end
      end
    end
  end
  return nil
end

function pfUI:UpdateConfig(group, subgroup, entry, value)
  NoteDefault(group, subgroup, entry, value)
  -- create empty config if not existing
  if not pfUI_config then
    _G.pfUI_config = {}
  end

  -- check for missing config groups (Octo: and ones of the wrong type - a
  -- settings file from another pfUI can hold a string where a table goes,
  -- and every module indexing it then errors each frame: user's friend,
  -- 26 Oct 2026, "infinite scrolling of errors ... then it crashes")
  if type(pfUI_config[group]) ~= "table" then
    pfUI_config[group] = {}
  end

  -- update config
  if not subgroup and entry and value and (not pfUI_config[group][entry]
      or (type(value) == "table") ~= (type(pfUI_config[group][entry]) == "table")) then
    pfUI_config[group][entry] = value
  end

  -- check for missing config subgroups
  if subgroup and type(pfUI_config[group][subgroup]) ~= "table" then
    pfUI_config[group][subgroup] = {}
  end

  -- update config in subgroup
  if subgroup and entry and value and (not pfUI_config[group][subgroup][entry]
      or (type(value) == "table") ~= (type(pfUI_config[group][subgroup][entry]) == "table")) then
    pfUI_config[group][subgroup][entry] = value
  end
end

function pfUI:LoadConfig()
  --                MODULE        SUBGROUP       ENTRY               VALUE
  pfUI:UpdateConfig("global",     nil,           "language",         GetLocale())
  pfUI:UpdateConfig("global",     nil,           "langenglish",      "0")
  pfUI:UpdateConfig("global",     nil,           "langgame",         "1")
  pfUI:UpdateConfig("global",     nil,           "langnames",        "1")
  pfUI:UpdateConfig("global",     nil,           "langquests",       "1")
  pfUI:UpdateConfig("global",     nil,           "langaddons",       "1")
  pfUI:UpdateConfig("global",     nil,           "profile",          "default")
  pfUI:UpdateConfig("global",     nil,           "pixelperfect",     "0")
  pfUI:UpdateConfig("global",     nil,           "uiscale",          "")
  pfUI:UpdateConfig("appearance", nil,           "charlook",         "1")
  pfUI:UpdateConfig("appearance", nil,           "charfree",         "0")
  pfUI:UpdateConfig("global",     nil,           "offscreen",        "0")
  pfUI:UpdateConfig("global",     nil,           "updatepopup",      "1")

  pfUI:UpdateConfig("global",     nil,           "font_blizzard",    "0")
  pfUI:UpdateConfig("global",     nil,           "font_default",     pfUI_DIR .. "fonts\\Myriad-Pro.ttf")
  pfUI:UpdateConfig("global",     nil,           "font_size",        "12")
  pfUI:UpdateConfig("global",     nil,           "font_unit",        pfUI_DIR .. "fonts\\BigNoodleTitling.ttf")
  pfUI:UpdateConfig("global",     nil,           "font_unit_size",   "12")
  pfUI:UpdateConfig("global",     nil,           "font_unit_style",  "OUTLINE")
  pfUI:UpdateConfig("global",     nil,           "font_unit_name",   pfUI_DIR .. "fonts\\Myriad-Pro.ttf")
  pfUI:UpdateConfig("global",     nil,           "font_combat",      pfUI_DIR .. "fonts\\Continuum.ttf")

  pfUI:UpdateConfig("global",     nil,           "force_region",     "1")
  pfUI:UpdateConfig("global",     nil,           "errors",           "1")
  pfUI:UpdateConfig("global",     nil,           "errors_limit",     "1")
  pfUI:UpdateConfig("global",     nil,           "errors_hide",      "0")
  pfUI:UpdateConfig("global",     nil,           "hidebuff",         "0")
  pfUI:UpdateConfig("global",     nil,           "hidewbuff",        "0")
  pfUI:UpdateConfig("global",     nil,           "twentyfour",       "1")
  pfUI:UpdateConfig("global",     nil,           "servertime",       "0")
  pfUI:UpdateConfig("global",     nil,           "autosell",         "0")
  pfUI:UpdateConfig("global",     nil,           "autorepair",       "0")
  pfUI:UpdateConfig("global",     nil,           "libhealth",        "1")
  pfUI:UpdateConfig("global",     nil,           "libhealth_hit",    "4")
  pfUI:UpdateConfig("global",     nil,           "libhealth_dmg",    ".05")

  pfUI:UpdateConfig("gui",        nil,           "reloadmarker",     "0")
  pfUI:UpdateConfig("gui",        nil,           "showdisabled",     "0")

  pfUI:UpdateConfig("buffs",      nil,           "buffs",            "1")
  pfUI:UpdateConfig("buffs",      nil,           "debuffs",          "1")
  pfUI:UpdateConfig("buffs",      nil,           "weapons",          "1")
  pfUI:UpdateConfig("buffs",      nil,           "separateweapons",  "0")
  pfUI:UpdateConfig("buffs",      nil,           "size",             "24")
  pfUI:UpdateConfig("buffs",      nil,           "spacing",          "5")
  pfUI:UpdateConfig("buffs",      nil,           "wepbuffrowsize",   "2")
  pfUI:UpdateConfig("buffs",      nil,           "buffrowsize",      "16")
  pfUI:UpdateConfig("buffs",      nil,           "debuffrowsize",    "16")
  pfUI:UpdateConfig("buffs",      nil,           "textinside",       "0")
  pfUI:UpdateConfig("buffs",      nil,           "fontsize",         "-1")
  -- octo (28 Oct 2026; brues-code's fork): a sweep on your buffs, and the sweep's
  -- direction (needs ClassicAPI's cooldown frames) per kind of icon
  pfUI:UpdateConfig("buffs",      nil,           "hidetracking",     "0")
  pfUI:UpdateConfig("buffs",      nil,           "hidden",           "")  -- names of your buffs never shown, # between them
  pfUI:UpdateConfigOptIn("buffs", nil,           "hideserver",       "1", "0")
  pfUI:UpdateConfig("buffs",      nil,           "buffgrow",         "left")
  pfUI:UpdateConfig("buffs",      nil,           "debuffgrow",       "left")
  pfUI:UpdateConfig("buffs",      nil,           "wepgrow",          "left")
  pfUI:UpdateConfig("buffs",      nil,           "rowgrow",          "down")
  pfUI:UpdateConfig("buffs",      nil,           "consolidate",      "0")
  pfUI:UpdateConfig("buffs",      nil,           "consmin",          "10")
  pfUI:UpdateConfig("buffs",      nil,           "consnotimer",      "1")
  pfUI:UpdateConfig("buffs",      nil,           "consrowsize",      "8")
  pfUI:UpdateConfig("buffs",      nil,           "cooldown_anim",    "1")
  pfUI:UpdateConfig("buffs",      nil,           "cooldown_reverse", "1")
  -- (4 Dec 2026) time-left styles (pfUI.api.AuraTimeText); the defaults are the look so far
  pfUI:UpdateConfig("buffs",      nil,           "timefmt",          "pfui")
  pfUI:UpdateConfig("buffs",      nil,           "timecolor",        "pfui")
  pfUI:UpdateConfig("buffs",      nil,           "timecolorc",       "1,1,1,1")
  pfUI:UpdateConfig("buffs",      nil,           "timelong",         "0")
  pfUI:UpdateConfig("buffs",      nil,           "timelow",          "0")
  pfUI:UpdateConfig("buffs",      nil,           "timeblink",        "0")
  pfUI:UpdateConfig("buffs",      nil,           "timeanchor",       "center")
  pfUI:UpdateConfig("buffs",      nil,           "timeoutline",      "OUTLINE")
  pfUI:UpdateConfig("appearance", "bags",        "cooldown_reverse", "0")
  pfUI:UpdateConfig("bars",       nil,           "cooldown_reverse", "0")
  pfUI:UpdateConfig("totems",     nil,           "cooldown_reverse", "1")
  pfUI:UpdateConfig("nameplates", nil,           "debreverse",       "1")

  pfUI:UpdateConfig("buffbar",    "pbuff",       "enable",           "0")
  pfUI:UpdateConfig("buffbar",    "pbuff",       "use_unitfonts",    "0")
  pfUI:UpdateConfig("buffbar",    "pbuff",       "sort",             "asc")
  pfUI:UpdateConfig("buffbar",    "pbuff",       "color",            ".5,.5,.5,1")
  pfUI:UpdateConfig("buffbar",    "pbuff",       "bordercolor",      "0,0,0,0")
  pfUI:UpdateConfig("buffbar",    "pbuff",       "textcolor",        "1,1,1,1")
  pfUI:UpdateConfig("buffbar",    "pbuff",       "dtypebg",          "1")
  pfUI:UpdateConfig("buffbar",    "pbuff",       "dtypeborder",      "0")
  pfUI:UpdateConfig("buffbar",    "pbuff",       "dtypetext",        "0")
  pfUI:UpdateConfig("buffbar",    "pbuff",       "colorstacks",      "0")
  pfUI:UpdateConfig("buffbar",    "pbuff",       "width",            "-1")
  pfUI:UpdateConfig("buffbar",    "pbuff",       "height",           "20")
  pfUI:UpdateConfig("buffbar",    "pbuff",       "filter",           "blacklist")
  pfUI:UpdateConfig("buffbar",    "pbuff",       "threshold",        "120")
  pfUI:UpdateConfig("buffbar",    "pbuff",       "whitelist",        "")
  pfUI:UpdateConfig("buffbar",    "pbuff",       "blacklist",        "")

  pfUI:UpdateConfig("buffbar",    "pdebuff",     "enable",           "0")
  pfUI:UpdateConfig("buffbar",    "pdebuff",     "use_unitfonts",    "0")
  pfUI:UpdateConfig("buffbar",    "pdebuff",     "sort",             "asc")
  pfUI:UpdateConfig("buffbar",    "pdebuff",     "color",            ".8,.4,.4,1")
  pfUI:UpdateConfig("buffbar",    "pdebuff",     "bordercolor",      "0,0,0,0")
  pfUI:UpdateConfig("buffbar",    "pdebuff",     "textcolor",        "1,1,1,1")
  pfUI:UpdateConfig("buffbar",    "pdebuff",     "dtypebg",          "0")
  pfUI:UpdateConfig("buffbar",    "pdebuff",     "dtypeborder",      "1")
  pfUI:UpdateConfig("buffbar",    "pdebuff",     "dtypetext",        "0")
  pfUI:UpdateConfig("buffbar",    "pdebuff",     "colorstacks",      "0")
  pfUI:UpdateConfig("buffbar",    "pdebuff",     "width",            "-1")
  pfUI:UpdateConfig("buffbar",    "pdebuff",     "height",           "20")
  pfUI:UpdateConfig("buffbar",    "pdebuff",     "filter",           "blacklist")
  pfUI:UpdateConfig("buffbar",    "pdebuff",     "threshold",        "120")
  pfUI:UpdateConfig("buffbar",    "pdebuff",     "whitelist",        "")
  pfUI:UpdateConfig("buffbar",    "pdebuff",     "blacklist",        "")

  pfUI:UpdateConfig("buffbar",    "tdebuff",     "enable",           "0")
  pfUI:UpdateConfig("buffbar",    "tdebuff",     "use_unitfonts",    "0")
  pfUI:UpdateConfig("buffbar",    "tdebuff",     "sort",             "asc")
  pfUI:UpdateConfig("buffbar",    "tdebuff",     "color",            ".8,.4,.4,1")
  pfUI:UpdateConfig("buffbar",    "tdebuff",     "bordercolor",      "0,0,0,0")
  pfUI:UpdateConfig("buffbar",    "tdebuff",     "textcolor",        "1,1,1,1")
  pfUI:UpdateConfig("buffbar",    "tdebuff",     "dtypebg",          "0")
  pfUI:UpdateConfig("buffbar",    "tdebuff",     "dtypeborder",      "1")
  pfUI:UpdateConfig("buffbar",    "tdebuff",     "dtypetext",        "0")
  pfUI:UpdateConfig("buffbar",    "tdebuff",     "colorstacks",      "0")
  pfUI:UpdateConfig("buffbar",    "tdebuff",     "width",            "-1")
  pfUI:UpdateConfig("buffbar",    "tdebuff",     "height",           "20")
  pfUI:UpdateConfig("buffbar",    "tdebuff",     "selfdebuff",       "0")
  pfUI:UpdateConfig("buffbar",    "tdebuff",     "filter",           "blacklist")
  pfUI:UpdateConfig("buffbar",    "tdebuff",     "threshold",        "120")
  pfUI:UpdateConfig("buffbar",    "tdebuff",     "whitelist",        "")
  pfUI:UpdateConfig("buffbar",    "tdebuff",     "blacklist",        "")

  -- text (text-engine.lua, 10 Dec 2026): Everything and each place; "" / 0 = as pfUI sets it
  for _, place in ipairs({ "all", "player", "target", "others", "party", "raid", "cast", "nameplates", "bars", "cdm", "cooldowns",
    "buffs", "trackers", "meters", "combat", "chat", "panels", "minimap", "tooltip", "bags", "windows", "game" }) do
    pfUI:UpdateConfig("text", place, "font", "")
    pfUI:UpdateConfig("text", place, "style", "")
    pfUI:UpdateConfig("text", place, "size", "0")
    pfUI:UpdateConfig("text", place, "shade", "")
  end
  pfUI:UpdateConfig("appearance", "border",      "background",       "0,0,0,1")
  pfUI:UpdateConfig("appearance", "border",      "color",            "0.2,0.2,0.2,1")
  pfUI:UpdateConfig("appearance", "border",      "shadow",           "0")
  pfUI:UpdateConfig("appearance", "border",      "shadow_intensity", ".35")
  pfUI:UpdateConfig("appearance", "border",      "pixelperfect",     "1")
  pfUI:UpdateConfig("appearance", "border",      "force_blizz",      "0")
  pfUI:UpdateConfig("appearance", "border",      "hidpi",            "1")
  pfUI:UpdateConfig("appearance", "border",      "default",          "3")
  pfUI:UpdateConfig("appearance", "border",      "nameplates",       "-1")
  pfUI:UpdateConfig("appearance", "border",      "actionbars",       "-1")
  pfUI:UpdateConfig("appearance", "border",      "unitframes",       "-1")
  pfUI:UpdateConfig("appearance", "border",      "panels",           "-1")
  pfUI:UpdateConfig("appearance", "border",      "chat",             "-1")
  pfUI:UpdateConfig("appearance", "border",      "bags",             "-1")
  pfUI:UpdateConfig("meters",     nil,           "enable",           "1")
  pfUI:UpdateConfig("meters",     nil,           "hidden",           "0")
  pfUI:UpdateConfig("meters",     nil,           "togglebtn",        "1")

  pfUI:UpdateConfig("meters",     nil,           "windows",          "2")
  pfUI:UpdateConfig("meters",     nil,           "mode1",            "damage")
  pfUI:UpdateConfig("meters",     nil,           "mode2",            "threat")
  pfUI:UpdateConfig("meters",     nil,           "segment1",         "current")
  pfUI:UpdateConfig("meters",     nil,           "segment2",         "current")
  pfUI:UpdateConfig("meters",     nil,           "width",            "260")
  pfUI:UpdateConfig("meters",     nil,           "height",           "160")
  pfUI:UpdateConfig("meters",     nil,           "barheight",        "16")
  pfUI:UpdateConfig("meters",     nil,           "texture",          pfUI_DIR .. "img\\bar_elvui")
  pfUI:UpdateConfig("meters",     nil,           "background",       "0.06,0.06,0.06,0.75")
  pfUI:UpdateConfig("meters",     nil,           "classcolor",       "1")
  pfUI:UpdateConfig("meters",     nil,           "showrank",         "1")
  pfUI:UpdateConfig("meters",     nil,           "showps",           "1")
  pfUI:UpdateConfig("meters",     nil,           "showpct",          "1")
  pfUI:UpdateConfig("meters",     nil,           "lock1",            "0")
  pfUI:UpdateConfig("meters",     nil,           "lock2",            "0")
  pfUI:UpdateConfig("meters",     nil,           "mergepets",        "1")
  pfUI:UpdateConfig("meters",     nil,           "trackall",         "0")
  pfUI:UpdateConfig("meters",     nil,           "history",          "10")
  pfUI:UpdateConfig("meters",     nil,           "resetask",         "1")
  -- (20 Dec 2026, Lobo lost his Molten Core) fights kept over a relog and /reload; on for everyone, as asked
  pfUI:UpdateConfig("meters",     nil,           "keeplog",          "1")
  pfUI:UpdateConfig("meters",     nil,           "threat",           "1")
  pfUI:UpdateConfig("meters",     nil,           "threatrate",       "0.2")
  -- (15 Dec 2026, Lobo) everyone's threat kept with each fight for the fight report's Threat chart
  pfUI:UpdateConfigOptIn("meters", nil, "threatlog", "1", "0")
  pfUI:UpdateConfig("meters",     nil,           "threatlogkeep",    "10")  -- players kept per sample
  pfUI:UpdateConfig("meters",     nil,           "threatloglines",   "5")   -- lines on the Threat chart
  pfUI:UpdateConfig("meters",     nil,           "threatpull",       "1")
  pfUI:UpdateConfig("meters",     nil,           "avoidenv",         "1")
  pfUI:UpdateConfig("meters",     nil,           "normalok",         "0")
  pfUI:UpdateConfig("meters",     nil,           "refresh",          "0.1")
  pfUI:UpdateConfig("meters",     nil,           "threatwarn",       "90")
  pfUI:UpdateConfig("meters",     nil,           "threatsound",      "1")
  pfUI:UpdateConfig("meters",     nil,           "threatflash",      "1")
  pfUI:UpdateConfig("meters",     nil,           "asked",            "0")
  -- octo: threat label, cap and popups (moved from OctoBG 23 Oct 2026)
  pfUI:UpdateConfig("meters",     nil,           "threatref",        "pull")
  pfUI:UpdateConfig("meters",     nil,           "threatsoundkey",   "RaidWarning")
  pfUI:UpdateConfig("meters",     nil,           "threatpopup",      "THREAT - back off!")
  pfUI:UpdateConfig("meters",     nil,           "threataggro",      "1")
  pfUI:UpdateConfig("meters",     nil,           "tlabel",           "1")
  pfUI:UpdateConfig("meters",     nil,           "tlook",            "words")
  pfUI:UpdateConfig("meters",     nil,           "twhere",           "above")
  pfUI:UpdateConfig("meters",     nil,           "tx",               "0")
  pfUI:UpdateConfig("meters",     nil,           "ty",               "2")
  pfUI:UpdateConfig("meters",     nil,           "tsize",            "13")
  pfUI:UpdateConfig("meters",     nil,           "toutline",         "THICKOUTLINE")
  pfUI:UpdateConfig("meters",     nil,           "tnext",            "1")
  pfUI:UpdateConfig("meters",     nil,           "tnextname",        "1")
  pfUI:UpdateConfig("meters",     nil,           "tnear",            "80")
  pfUI:UpdateConfig("meters",     nil,           "tpredict",         "1")    -- threat on the way + "aggro in x s"
  pfUI:UpdateConfig("meters",     nil,           "tpredsec",         "8")    -- show "aggro in" from this many seconds
  pfUI:UpdateConfig("meters",     nil,           "tpredpopup",       "1")
  pfUI:UpdateConfig("meters",     nil,           "tpredwarn",        "3")    -- popup this many seconds before
  pfUI:UpdateConfig("meters",     nil,           "tpullpct",         "1")    -- threat window: % of each one's pull point
  pfUI:UpdateConfig("meters",     nil,           "tdotrow",          "1")    -- threat window: your DoTs line
  pfUI:UpdateConfig("meters",     nil,           "tnextpull",        "1")    -- threat window: the next to pull line
  pfUI:UpdateConfig("meters",     nil,           "ttps",             "0")    -- threat window: a TPS column
  pfUI:UpdateConfig("meters",     nil,           "ttank",            "auto") -- I am a tank: auto | always | never
  pfUI:UpdateConfig("meters",     nil,           "tclean",           "1")    -- threat window: deep, calm bars
  pfUI:UpdateConfig("meters",     nil,           "theads",           "1")    -- threat window: column headings
  pfUI:UpdateConfig("meters",     nil,           "tfit",             "0")    -- every window: height fits its lines (off: the size you drag)
  pfUI:UpdateConfig("meters",     nil,           "mcols",            "1")    -- every window: neat right-aligned columns
  pfUI:UpdateConfig("meters",     nil,           "mheads",           "1")    -- every other window: column headings
  pfUI:UpdateConfig("meters",     nil,           "smooth",           "1")    -- every window: ClassicAPI's eased bars
  -- threat window's top lines: one ground and fill for all, a mark + number colour per kind (meters-window M.InfoColor)
  pfUI:UpdateConfig("meters",     nil,           "tinfobg",          "0.07,0.08,0.1,0.92")
  pfUI:UpdateConfig("meters",     nil,           "tinfofill",        "0.24,0.27,0.32,1")
  pfUI:UpdateConfig("meters",     nil,           "tcoldots",         "0.72,0.56,1,1")
  pfUI:UpdateConfig("meters",     nil,           "tcolnext",         "1,0.72,0.28,1")
  pfUI:UpdateConfig("meters",     nil,           "tcolsafe",         "0.35,1,0.35,1")
  pfUI:UpdateConfig("meters",     nil,           "tcolnear",         "1,0.82,0.23,1")
  pfUI:UpdateConfig("meters",     nil,           "tcolover",         "1,0.29,0.23,1")
  pfUI:UpdateConfig("meters",     nil,           "tcolaggro",        "1,0.48,0.23,1")
  pfUI:UpdateConfig("meters",     nil,           "timported",        "0")
  -- octo: every meter window has its own settings (meters-window.lua; the
  -- old shared keys above are copied in once, "migrated")
  pfUI:UpdateConfig("meters",     nil,           "migrated",         "0")
  -- octo phase 2: how fights are kept and timed
  pfUI:UpdateConfig("meters",     nil,           "mergetrash",       "1")
  -- (6 Dec 2026, user: DPS carried over pack to pack) seconds without group damage that end a trash fight; on for everyone
  pfUI:UpdateConfig("meters",     nil,           "packgap",          "5")
  pfUI:UpdateConfig("meters",     nil,           "autocurrent",      "1")
  pfUI:UpdateConfig("meters",     nil,           "timemeasure",      "active")
  -- octo nameplates phase 4: animations and rules (plates-fx.lua)
  pfUI:UpdateConfig("plates",     nil,           "animcrit",         "flash") -- (11 Nov 2026: pop / bounce resized plates)
  pfUI:UpdateConfig("plates",     nil,           "animtarget",       "flash")
  -- target glow extras (plates-fx.lua): size %, pulse, bright (additive) glow
  pfUI:UpdateConfig("plates",     nil,           "tglowsize",        "100")
  pfUI:UpdateConfig("plates",     nil,           "tglowpulse",       "0")
  pfUI:UpdateConfig("plates",     nil,           "tglowbright",      "0")
  -- calm plates (not target / casting / moving) redraw this often; 60 = every frame
  pfUI:UpdateConfig("plates",     nil,           "calmfps",          "30")
  -- battleground plate filters (16 Nov 2026, modules/plates.lua P.Filtered)
  pfUI:UpdateConfig("plates",     nil,           "bg_on",            "1")
  pfUI:UpdateConfig("plates",     nil,           "bg_bg",            "1")
  pfUI:UpdateConfig("plates",     nil,           "bg_arena",         "1")
  pfUI:UpdateConfig("plates",     nil,           "bg_world",         "0")
  pfUI:UpdateConfig("plates",     nil,           "bg_avmobs",        "0")  -- mobs keep their plates in Alterac Valley
  pfUI:UpdateConfig("plates",     nil,           "bg_enemynpc",      "1")
  pfUI:UpdateConfig("plates",     nil,           "bg_enemypet",      "1")
  pfUI:UpdateConfig("plates",     nil,           "bg_enemytotem",    "0")
  pfUI:UpdateConfig("plates",     nil,           "bg_friendplayer",  "0")
  pfUI:UpdateConfig("plates",     nil,           "bg_friendnpc",     "1")
  pfUI:UpdateConfig("plates",     nil,           "bg_friendpet",     "1")
  pfUI:UpdateConfig("plates",     nil,           "bg_neutral",       "1")
  pfUI:UpdateConfig("plates",     nil,           "bg_keeptarget",    "1")
  pfUI:UpdateConfig("plates",     nil,           "bg_keepcasting",   "0")
  pfUI:UpdateConfig("plates",     nil,           "bg_keepmark",      "1")
  pfUI:UpdateConfig("plates",     nil,           "bg_nameonly",      "0")
  for i = 1, 6 do
    pfUI:UpdateConfig("plates", "rule" .. i, "on",     "0")
    pfUI:UpdateConfig("plates", "rule" .. i, "when",   "name")
    pfUI:UpdateConfig("plates", "rule" .. i, "value",  "")
    pfUI:UpdateConfig("plates", "rule" .. i, "effect", "color")
    pfUI:UpdateConfig("plates", "rule" .. i, "color",  "1,0.5,0,1")
    pfUI:UpdateConfig("plates", "rule" .. i, "size",   "130")
  end
  -- octo phase 4: numbers, trash, report / tooltip lines
  pfUI:UpdateConfig("meters",     nil,           "numformat",        "short")
  pfUI:UpdateConfig("meters",     nil,           "erasetrash",       "0")
  pfUI:UpdateConfig("meters",     nil,           "reportlines",      "10")
  pfUI:UpdateConfig("meters",     nil,           "tooltip",          "1")
  pfUI:UpdateConfig("meters",     nil,           "tooltiplines",     "8")
  pfUI:UpdateConfig("meters",     nil,           "clog",             "1")
  pfUI:UpdateConfig("meters",     nil,           "snap",             "1")
  pfUI:UpdateConfig("meters",     nil,           "snapgroup",        "0") -- windows snapped together move together (off since 1.1.83)
  pfUI:UpdateConfig("meters",     nil,           "recent",           "")
  -- custom displays: a spell's damage / healing / casts / damage taken, a buff's or debuff's uptime
  for i = 1, 5 do
    pfUI:UpdateConfig("meters", "custom" .. i, "name",  "")
    pfUI:UpdateConfig("meters", "custom" .. i, "kind",  "dmgspell")
    pfUI:UpdateConfig("meters", "custom" .. i, "spell", "")
  end
  for i = 1, 6 do
    pfUI:UpdateConfig("meters", "win" .. i, "status",      "0")
    pfUI:UpdateConfig("meters", "win" .. i, "statusleft",  "time")
    pfUI:UpdateConfig("meters", "win" .. i, "statusmid",   "mine")
    pfUI:UpdateConfig("meters", "win" .. i, "statusright", "clock")
  end
  local meterModes = { "damage", "threat", "heal", "taken", "interrupts", "deaths" }
  for i = 1, 6 do
    local w = "win" .. i
    pfUI:UpdateConfig("meters", w, "mode",        meterModes[i])
    pfUI:UpdateConfig("meters", w, "segment",     "current")
    pfUI:UpdateConfig("meters", w, "width",       "260")
    pfUI:UpdateConfig("meters", w, "height",      "160")
    pfUI:UpdateConfig("meters", w, "lock",        "0")
    pfUI:UpdateConfig("meters", w, "look",        "octo")
    -- window
    pfUI:UpdateConfig("meters", w, "bg",          "0.06,0.06,0.06,0.75")
    pfUI:UpdateConfig("meters", w, "border",      "pfui")
    pfUI:UpdateConfig("meters", w, "bordercolor", "0,0,0,1")
    pfUI:UpdateConfig("meters", w, "alpha",       "1")
    pfUI:UpdateConfig("meters", w, "oocalpha",    "1")
    pfUI:UpdateConfig("meters", w, "autohide",    "never")
    -- title bar
    pfUI:UpdateConfig("meters", w, "title",       "1")
    pfUI:UpdateConfig("meters", w, "titleheight", "18")
    pfUI:UpdateConfig("meters", w, "titlebg",     "0,0,0,0.45")
    pfUI:UpdateConfig("meters", w, "titleaccent", "1")
    pfUI:UpdateConfig("meters", w, "titlecolor",  "1,1,1,1")
    pfUI:UpdateConfig("meters", w, "titlesize",   "12")
    pfUI:UpdateConfig("meters", w, "showseg",     "1")
    pfUI:UpdateConfig("meters", w, "btnmenu",     "1")
    pfUI:UpdateConfig("meters", w, "btnreport",   "1")
    pfUI:UpdateConfig("meters", w, "btnreset",    "1")
    pfUI:UpdateConfig("meters", w, "btnlock",     "1")
    -- bars
    pfUI:UpdateConfig("meters", w, "barheight",   "16")
    pfUI:UpdateConfig("meters", w, "spacing",     "1")
    pfUI:UpdateConfig("meters", w, "texture",     pfUI_DIR .. "img\\bar_elvui")
    pfUI:UpdateConfig("meters", w, "colorby",     "class")
    pfUI:UpdateConfig("meters", w, "barcolor",    "0.6,0.6,0.6,1")
    pfUI:UpdateConfig("meters", w, "baralpha",    "0.85")
    pfUI:UpdateConfig("meters", w, "barbg",       "1,1,1,0.05")
    pfUI:UpdateConfig("meters", w, "grow",        "down")
    pfUI:UpdateConfig("meters", w, "icons",       "class")
    pfUI:UpdateConfig("meters", w, "rank",        "1")
    -- texts
    pfUI:UpdateConfig("meters", w, "font",        "")
    pfUI:UpdateConfig("meters", w, "fontsize",    "11")
    pfUI:UpdateConfig("meters", w, "outline",     "OUTLINE")
    pfUI:UpdateConfig("meters", w, "shadow",      "0")
    pfUI:UpdateConfig("meters", w, "namecolor",   "white")
    pfUI:UpdateConfig("meters", w, "order",       "tps")
    pfUI:UpdateConfig("meters", w, "showps",      "1")
    pfUI:UpdateConfig("meters", w, "showpct",     "1")
    pfUI:UpdateConfig("meters", w, "brackets",    "1")
    -- 25 Oct 2026 (user: "more custom stuff ... font colour changes, icons"): colours of every text,
    -- icon size / side, bar border, your own bar marked, hover colour, title font
    pfUI:UpdateConfig("meters", w, "namecustom",  "1,1,1,1")
    pfUI:UpdateConfig("meters", w, "valuecolor",  "white")
    pfUI:UpdateConfig("meters", w, "valuecustom", "1,1,1,1")
    pfUI:UpdateConfig("meters", w, "subcolor",    "0.67,0.67,0.67,1")
    pfUI:UpdateConfig("meters", w, "rankcolor",   "0.67,0.67,0.67,1")
    pfUI:UpdateConfig("meters", w, "valuesize",   "0")
    pfUI:UpdateConfig("meters", w, "iconside",    "left")
    pfUI:UpdateConfig("meters", w, "iconsize",    "0")
    pfUI:UpdateConfig("meters", w, "barborder",   "0")
    pfUI:UpdateConfig("meters", w, "barbordercolor", "0,0,0,1")
    pfUI:UpdateConfig("meters", w, "selfmark",    "0")
    pfUI:UpdateConfig("meters", w, "selfcolor",   "1,0.82,0.2,1")
    pfUI:UpdateConfig("meters", w, "hovercolor",  "1,1,1,0.12")
    pfUI:UpdateConfig("meters", w, "titlefont",   "")
  end
  -- octo-blizzard.lua: "1" = that section uses Blizzard's own frames
  for _, k in pairs({ "unitframes", "castbar", "actionbars", "minimap", "buffs", "nameplates", "bags", "loot",
                      "combattext", "meters", "chat", "tooltip", "panels" }) do
    pfUI:UpdateConfig("blizz",    nil,           k,                  "0")
  end
  -- octo swing.lua: WeaponSwingTimer's own defaults (sizes, places, colours)
  for _, k in pairs({ { "player", "-200", ".25,.5,1,1" }, { "target", "-230", ".8,.1,.1,1" }, { "ranged", "-260", nil }, { "cast", "-290", nil } }) do
    local bar = k[1]
    pfUI:UpdateConfig("swing",    bar,           "enabled",          "1")
    pfUI:UpdateConfig("swing",    bar,           "width",            "300")
    pfUI:UpdateConfig("swing",    bar,           "height",           "12")
    pfUI:UpdateConfig("swing",    bar,           "fontsize",         (bar == "ranged" or bar == "cast") and "12" or "10")
    pfUI:UpdateConfig("swing",    bar,           "x",                "0")
    pfUI:UpdateConfig("swing",    bar,           "y",                k[2])
    pfUI:UpdateConfig("swing",    bar,           "alpha",            "1")
    pfUI:UpdateConfig("swing",    bar,           "oocalpha",         (bar == "ranged" or bar == "cast") and "0" or ".25")
    pfUI:UpdateConfig("swing",    bar,           "fadeidle",         "0")
    pfUI:UpdateConfig("swing",    bar,           "fill",             "1")
    if k[3] then
      pfUI:UpdateConfig("swing",  bar,           "lefttext",         "1")
      pfUI:UpdateConfig("swing",  bar,           "righttext",        "1")
      pfUI:UpdateConfig("swing",  bar,           "maincolor",        k[3])
      pfUI:UpdateConfig("swing",  bar,           "offcolor",         k[3])
      pfUI:UpdateConfig("swing",  bar,           "textcolor",        "1,1,1,1")
    end
  end
  pfUI:UpdateConfig("swing",      "player",      "offhand",          "1")
  pfUI:UpdateConfig("swing",      "player",      "combined",         "0")
  pfUI:UpdateConfig("swing",      "ranged",      "text",             "1")
  pfUI:UpdateConfig("swing",      "ranged",      "onebar",           "0")
  pfUI:UpdateConfig("swing",      "ranged",      "cooldowncolor",    ".95,.95,.95,1")
  pfUI:UpdateConfig("swing",      "ranged",      "castcolor",        ".8,0,0,1")
  pfUI:UpdateConfig("swing",      nil,           "castswing",        "pause")
  pfUI:UpdateConfig("swing",      "look",        "bar",              "classic")
  pfUI:UpdateConfig("swing",      "look",        "border",           "cdm")
  pfUI:UpdateConfig("swing",      "look",        "spark",            "1")
  pfUI:UpdateConfig("swing",      "look",        "backalpha",        ".5")
  -- (22 Dec 2026, user: "should be full control")
  for _, o in ipairs({ { "shadow", "3" }, { "shadowalpha", ".6" }, { "backcolor", "0,0,0,1" }, { "backtex", "0" }, { "borderown", "0" },
    { "bordercolor", ".9,.75,.3,1" }, { "bordersize", "0" }, { "sparkstyle", "soft" }, { "sparksize", "1" }, { "sparkcolor", "1,1,1,1" },
    { "soon", "0" }, { "sooncolor", "1,.85,.2,1" }, { "font", "" }, { "outline", "OUTLINE" }, { "timefmt", "1" }, { "gap", "4" } }) do
    pfUI:UpdateConfig("swing",    "look",        o[1],               o[2])
  end
  pfUI:UpdateConfigOptIn("swing", "look",        "flash",            "1", "0")
  for _, bar in ipairs({ "player", "target", "ranged", "cast" }) do
    -- (tex / border "" = the shared look)
    for _, o in ipairs({ { "tex", "" }, { "border", "" }, { "icon", "0" }, { "dir", "right" }, { "namepos", "left" }, { "timepos", "right" },
      { "textcolor", "1,1,1,1" }, { "fill", "1" } }) do
      pfUI:UpdateConfig("swing",  bar,           o[1],               o[2])
    end
  end
  pfUI:UpdateConfig("swing",      "player",      "colormode",        "own")
  -- (22 Dec 2026, Discord: "u can't change Swing bar texture": it did change, but the old standard dark blue hid every
  -- texture. Only that exact colour is made brighter, once; a colour of your own stays)
  if pfUI_config.swing.player.maincolor == ".1,.1,.9,1" or pfUI_config.swing.player.maincolor == "0.10,0.10,0.90,1.00" then pfUI_config.swing.player.maincolor = ".25,.5,1,1" end
  if pfUI_config.swing.player.offcolor == ".1,.1,.9,1" or pfUI_config.swing.player.offcolor == "0.10,0.10,0.90,1.00" then pfUI_config.swing.player.offcolor = ".25,.5,1,1" end
  pfUI:UpdateConfig("swing",      "warrior",     "queuecolor",       ".9,.6,.1,1")
  pfUI:UpdateConfig("swing",      "warrior",     "cleavecolor",      ".1,.8,.2,1")
  pfUI:UpdateConfig("swing",      "warrior",     "maulcolor",        ".67,.47,.47,1")
  pfUI:UpdateConfig("swing",      "cast",        "aimed",            "1")
  pfUI:UpdateConfig("swing",      "cast",        "multi",            "1")
  pfUI:UpdateConfig("swing",      "cast",        "text",             "1")
  pfUI:UpdateConfig("swing",      "cast",        "latency",          "0")
  pfUI:UpdateConfig("swing",      "cast",        "clip",             "1")
  pfUI:UpdateConfig("swing",      "cast",        "castcolor",        ".8,.64,0,1")
  pfUI:UpdateConfig("swing",      "cast",        "clipcolor",        "1,0,0,.7")
  pfUI:UpdateConfig("swing",      "cast",        "latencycolor",     "1,0,0,.75")
  pfUI:UpdateConfig("swing",      "warrior",     "slam",             "1")
  pfUI:UpdateConfig("swing",      "warrior",     "slamdelay",        ".1")
  pfUI:UpdateConfig("swing",      "warrior",     "slamcolor",        ".9,.1,0,1")
  pfUI:UpdateConfig("swing",      "warrior",     "slamgcd",          "1")
  pfUI:UpdateConfig("swing",      "warrior",     "gcdcolor",         "1,1,1,1")
  pfUI:UpdateConfig("swing",      "warrior",     "slamonehand",      "0")
  pfUI:UpdateConfig("swing",      "paladin",     "twist",            "0")
  pfUI:UpdateConfig("swing",      "paladin",     "gcd",              "0")
  pfUI:UpdateConfig("swing",      "paladin",     "twistcolor",       "1,.996,.722,1")
  pfUI:UpdateConfig("swing",      "paladin",     "gcdcolor",         "1,0,0,.8")
  pfUI:UpdateConfig("swing",      "paladin",     "offset",           "6")
  -- octo gear.lua / gear-sheet.lua (sets themselves: C.gear.sets, made by the module)
  pfUI:UpdateConfig("gear",       nil,           "button",           "1")
  pfUI:UpdateConfig("gear",       nil,           "size",             "36")
  pfUI:UpdateConfig("gear",       nil,           "showname",         "1")
  pfUI:UpdateConfig("gear",       nil,           "minimap",          "1")
  pfUI:UpdateConfig("gear",       nil,           "mmangle",          "200")
  pfUI:UpdateConfig("gear",       nil,           "tellwait",         "1")
  pfUI:UpdateConfig("gear",       nil,           "combatweapons",    "1")
  pfUI:UpdateConfig("gear",       nil,           "instant",          "1") -- octo: ClassicAPI one-pass swap
  pfUI:UpdateConfig("gear",       nil,           "keytoggle",        "0")
  pfUI:UpdateConfig("gear",       nil,           "allowempty",       "1")
  pfUI:UpdateConfig("gear",       nil,           "wrap",             "6")
  pfUI:UpdateConfig("gear",       nil,           "menuscale",        "1")
  pfUI:UpdateConfig("gear",       nil,           "sheet",            "1")
  pfUI:UpdateConfig("gear",       nil,           "sheetshift",       "0")
  pfUI:UpdateConfig("gear",       nil,           "sheetpanel",       "1")
  pfUI:UpdateConfig("gear",       nil,           "sheetside",        "right")
  pfUI:UpdateConfig("gear",       nil,           "trinketbar",       "0")
  pfUI:UpdateConfig("gear",       nil,           "trinketsize",      "36")
  pfUI:UpdateConfig("gear",       nil,           "trinketvertical",  "0")
  pfUI:UpdateConfig("gear",       nil,           "trinketmenu",      "1")
  pfUI:UpdateConfig("gear",       nil,           "trinketmenuclick", "0")
  pfUI:UpdateConfig("gear",       nil,           "trinketshift",     "0")
  pfUI:UpdateConfig("gear",       nil,           "cdnumbers",        "1")
  pfUI:UpdateConfig("gear",       nil,           "slotbar",          "1")
  pfUI:UpdateConfig("gear",       nil,           "slotlist",         "16,17,18")
  pfUI:UpdateConfig("gear",       nil,           "slotsize",         "36")
  pfUI:UpdateConfig("gear",       nil,           "slotspace",        "4")
  pfUI:UpdateConfig("gear",       nil,           "slotper",          "12")
  pfUI:UpdateConfig("gear",       nil,           "slotvertical",     "0")
  pfUI:UpdateConfig("gear",       nil,           "slotalpha",        "1")
  pfUI:UpdateConfig("gear",       nil,           "slotcombat",       "0")
  pfUI:UpdateConfig("gear",       nil,           "slotmenu",         "hover")
  pfUI:UpdateConfig("gear",       nil,           "slotshift",        "0")
  pfUI:UpdateConfig("gear",       nil,           "slotrightuse",     "0")
  pfUI:UpdateConfig("gear",       nil,           "slotside",         "auto")
  pfUI:UpdateConfig("gear",       nil,           "altslots",         "1")
  pfUI:UpdateConfig("gear",       nil,           "allowhidden",      "1")
  pfUI:UpdateConfig("gear",       nil,           "boundonly",        "0")
  pfUI:UpdateConfig("gear",       nil,           "cd90",             "0")
  pfUI:UpdateConfig("gear",       nil,           "notify",           "1")
  pfUI:UpdateConfig("gear",       nil,           "notify30",         "0")
  pfUI:UpdateConfig("gear",       nil,           "notifychat",       "0")
  pfUI:UpdateConfig("gear",       nil,           "waitdead",         "1")
  pfUI:UpdateConfig("gear",       nil,           "waitcast",         "1")
  pfUI:UpdateConfig("gear",       nil,           "autoswap",         "1")
  pfUI:UpdateConfig("gear",       nil,           "autotell",         "1")
  pfUI:UpdateConfig("gear",       nil,           "bosslevel",        "63") -- gear-events: "Target is a boss" from this level
  pfUI:UpdateConfig("gear",       nil,           "autocombatweapons", "1") -- "0": automatic swaps' weapons wait for combat to end
  pfUI:UpdateConfig("gear",       nil,           "specwindow",       "1")
  pfUI:UpdateConfig("gear",       nil,           "spectell",         "1")
  pfUI:UpdateConfig("gear",       nil,           "specnotice",       "1")
  pfUI:UpdateConfig("gear",       nil,           "specconfirm",      "1")
  -- talent planner (modules/talentplan.lua, 4 Dec 2026): plans are C.gear.plan and C.gear.specs[n].plan
  pfUI:UpdateConfig("gear",       nil,           "plan",             "")
  pfUI:UpdateConfigOptIn("gear",  nil,           "planauto",         "1", "0")
  pfUI:UpdateConfigOptIn("friendgroups", nil,    "enable",           "1", "0")  -- groups in the friends list (socialmod.lua)
  pfUI:UpdateConfigOptIn("bigwigs", nil,         "skin",             "1", "0")
  -- skin any add-on's window (modules/addonskin.lua, 21 Dec 2026): picking a window switches it on
  pfUI:UpdateConfigOptIn("addonskin", nil,       "enable",           "1", "0")
  pfUI:UpdateConfig("addonskin",  nil,           "fonts",            "1")
  pfUI:UpdateConfig("addonskin",  nil,           "list",             "")
  -- dark quest + gossip page (skins/blizzard/gossipquest.lua, 12 Dec 2026)
  pfUI:UpdateConfigOptIn("appearance", nil,      "questdark",        "1", "0")
  -- combat log switch (modules/logsnotice.lua, 5 Dec 2026): mode = keep (leave it alone) | off | raids
  pfUI:UpdateConfig("logs",       nil,           "mode",             "keep")
  pfUI:UpdateConfigOptIn("logs",  nil,           "button",           "1", "0")
  pfUI:UpdateConfig("bigwigs",    nil,           "profile",          "")
  pfUI:UpdateConfig("gear",       nil,           "planask",          "1")
  pfUI:UpdateConfig("gear",       nil,           "plantell",         "1")
  pfUI:UpdateConfig("gear",       nil,           "tooltips",         "1")
  pfUI:UpdateConfig("gear",       nil,           "sheettip",         "1")
  pfUI:UpdateConfig("gear",       nil,           "sheettipscale",    "0.85")
  pfUI:UpdateConfig("gear",       nil,           "tqtell",           "1")
  pfUI:UpdateConfig("mapstyle",   nil,           "shape",            "square")
  pfUI:UpdateConfig("mapstyle",   nil,           "border",           "pfui")
  pfUI:UpdateConfig("mapstyle",   nil,           "outlinecolor",     "0,0,0,1")
  pfUI:UpdateConfig("mapstyle",   nil,           "outlineaccent",    "0")
  pfUI:UpdateConfig("mapstyle",   nil,           "bordercolor",      "black")  -- black | class | accent | custom (outlinecolor)
  pfUI:UpdateConfig("mapstyle",   nil,           "bordersize",       "1")      -- the solid line on the square map, px
  -- the map's own glow (23 Nov 2026, minimap-style.lua map.GLOWS; img\minimap\glow from tools\MakeMinimapGlows.ps1)
  pfUI:UpdateConfig("mapstyle",   nil,           "glow",             "none")   -- none | tight | soft | wide | neon | halo | double | inner
  pfUI:UpdateConfig("mapstyle",   nil,           "glowcolormode",    "custom") -- custom | class | accent | shift | rainbow
  pfUI:UpdateConfig("mapstyle",   nil,           "glowcolor",        "0.45,1,0.5,0.85")
  pfUI:UpdateConfig("mapstyle",   nil,           "glowcolor2",       "0.3,0.6,1,0.85")
  pfUI:UpdateConfig("mapstyle",   nil,           "glowblend",        "ADD")    -- ADD | BLEND (a dark colour = a shadow)
  pfUI:UpdateConfig("mapstyle",   nil,           "glowabove",        "0")      -- over the map (inner glow always is)
  pfUI:UpdateConfig("mapstyle",   nil,           "glowanim",         "none")   -- none | pulse | breathe | heartbeat | flicker | sweep
  pfUI:UpdateConfig("mapstyle",   nil,           "glowspeed",        "3")      -- seconds a cycle (animation and colour change)
  pfUI:UpdateConfig("mapstyle",   nil,           "glowmin",          "35")     -- % brightness at the bottom of a pulse
  pfUI:UpdateConfig("mapstyle",   nil,           "glowwhen",         "always") -- always | combat | ooc
  pfUI:UpdateConfig("mapstyle",   nil,           "glowcombat",       "0")      -- another colour in combat
  pfUI:UpdateConfig("mapstyle",   nil,           "glowcombatcolor",  "1,0.25,0.2,0.9")
  pfUI:UpdateConfig("mapstyle",   nil,           "glowping",         "1")      -- flash when someone pings the map
  for i = 1, 3 do
    pfUI:UpdateConfig("mapstyle", nil,           "art" .. i,         "none")
    pfUI:UpdateConfig("mapstyle", nil,           "art" .. i .. "size",  "140")
    pfUI:UpdateConfig("mapstyle", nil,           "art" .. i .. "color", "1,1,1,0.9")
    pfUI:UpdateConfig("mapstyle", nil,           "art" .. i .. "blend", "ADD")
    pfUI:UpdateConfig("mapstyle", nil,           "art" .. i .. "speed", "0")
    pfUI:UpdateConfig("mapstyle", nil,           "art" .. i .. "above", "1")
  end
  pfUI:UpdateConfig("mapstyle",   nil,           "tracking",         "show")
  pfUI:UpdateConfig("mapstyle",   nil,           "mail",             "show")
  pfUI:UpdateConfig("mapstyle",   nil,           "battlefield",      "show")
  pfUI:UpdateConfig("mapstyle",   nil,           "abutton",          "show")
  pfUI:UpdateConfig("mapstyle",   nil,           "clock",            "hover")
  pfUI:UpdateConfig("mapstyle",   nil,           "clocktime",        "local")
  pfUI:UpdateConfig("mapstyle",   nil,           "clockpos",         "bottom")
  pfUI:UpdateConfig("mapstyle",   nil,           "ping",             "1")
  -- octo (17 Nov 2026): the map's buttons in a bar along one side (minimap-style.lua map.LayoutDock)
  pfUI:UpdateConfig("mapstyle",   nil,           "dock",             "0")      -- 0 | left | right | top | bottom
  pfUI:UpdateConfig("mapstyle",   nil,           "dockbtns",         "tracking,mail,battlefield,zoom,abutton")
  pfUI:UpdateConfig("mapstyle",   nil,           "docksize",         "22")
  pfUI:UpdateConfig("mapstyle",   nil,           "dockgap",          "4")
  pfUI:UpdateConfig("mapstyle",   nil,           "dockdist",         "4")
  pfUI:UpdateConfig("mapstyle",   nil,           "dockalign",        "start")  -- start | center | end
  pfUI:UpdateConfig("mapstyle",   nil,           "dockstrip",        "0")      -- a dark strip behind the boxes
  pfUI:UpdateConfig("mapstyle",   nil,           "dockshow",         "show")   -- show | hover
  pfUI:UpdateConfig("mapstyle",   nil,           "docksplit",        "0")      -- friends, quests, options at the other end
  pfUI:UpdateConfig("mapstyle",   nil,           "zonebox",          "0")      -- a black box behind the zone's name
  pfUI:UpdateConfig("mapstyle",   nil,           "barbox",           "1")      -- the bar under the map has its box
  pfUI:UpdateConfig("mapstyle",   nil,           "autozoom",         "0")
  pfUI:UpdateConfig("mapstyle",   nil,           "alpha",            "1")
  pfUI:UpdateConfig("mapstyle",   nil,           "combatalpha",      "1")
  -- each part's place on the map ("" = pfUI's own) and size in %
  pfUI:UpdateConfig("mapstyle",   nil,           "barwas",           "zone")
  for _, k in pairs({ "zone", "coords", "clock", "ping", "tracking", "mail", "battlefield", "pvp", "abutton", "bar" }) do
    pfUI:UpdateConfig("mapstyle", nil,           k .. "x",           "")
    pfUI:UpdateConfig("mapstyle", nil,           k .. "y",           "")
    pfUI:UpdateConfig("mapstyle", nil,           k .. "pt",          "")
    pfUI:UpdateConfig("mapstyle", nil,           k .. "scale",       "100")
  end
  pfUI:UpdateConfig("unlock",     nil,           "snap",             "1")
  pfUI:UpdateConfig("unlock",     nil,           "gridsize",         "128")
  pfUI:UpdateConfig("unlock",     nil,           "helpseen",         "0")
  pfUI:UpdateConfig("unlock",     "hidden",      nil,                nil) -- octo: frames hidden from layout mode
  pfUI:UpdateConfig("unlock",     nil,           "mirror",           "1") -- octo: mirrored guide lines
  pfUI:UpdateConfig("unlock",     nil,           "layers",           "11111") -- octo (5 Dec 2026): layout mode layers 1-5 shown
  pfUI:UpdateConfig("unlock",     nil,           "reload",           "0") -- octo (13 Dec 2026, JCriterio): reload after moving frames
  pfUI:UpdateConfig("appearance", "accent",      "mode",             "class")
  pfUI:UpdateConfig("appearance", "accent",      "color",            "0.09,0.52,0.82,1")
  pfUI:UpdateConfig("appearance", "cd",          "lowcolor",         "1,.2,.2,1")
  pfUI:UpdateConfig("appearance", "cd",          "normalcolor",      "1,1,1,1")
  pfUI:UpdateConfig("appearance", "cd",          "minutecolor",      ".2,1,1,1")
  pfUI:UpdateConfig("appearance", "cd",          "hourcolor",        ".2,.5,1,1")
  pfUI:UpdateConfig("appearance", "cd",          "daycolor",         ".2,.2,1,1")
  pfUI:UpdateConfig("appearance", "cd",          "threshold",        "2")
  pfUI:UpdateConfig("appearance", "cd",          "font_size",        "12")
  pfUI:UpdateConfig("appearance", "cd",          "font_size_blizz",  "12")
  pfUI:UpdateConfig("appearance", "cd",          "font_size_foreign","12")
  pfUI:UpdateConfig("appearance", "cd",          "debuffs",          "1")
  pfUI:UpdateConfig("appearance", "cd",          "blizzard",         "1")
  pfUI:UpdateConfig("appearance", "cd",          "foreign",          "0")
  pfUI:UpdateConfig("appearance", "cd",          "milliseconds",     "1")
  pfUI:UpdateConfig("appearance", "cd",          "hideanim",         "0")
  pfUI:UpdateConfig("appearance", "cd",          "font",             pfUI_DIR .. "fonts\\BigNoodleTitling.ttf")
  pfUI:UpdateConfig("appearance", "cd",          "dynamicsize",      "1")
  pfUI:UpdateConfig("appearance", "cd",          "format",           "pfui")
  pfUI:UpdateConfig("appearance", "cd",          "pos",              "CENTER")
  pfUI:UpdateConfig("appearance", "cd",          "lowgrow",          "0")
  pfUI:UpdateConfig("appearance", "cd",          "finish",           "none")
  pfUI:UpdateConfig("appearance", "cd",          "finishcolor",      "1,1,1,1")
  pfUI:UpdateConfig("appearance", "cd",          "finishmin",        "3")
  pfUI:UpdateConfig("appearance", "cd",          "finishsound",      "none")
  pfUI:UpdateConfig("appearance", "castbar",     "castbarcolor",     ".7,.7,.9,.8")
  pfUI:UpdateConfig("appearance", "castbar",     "channelcolor",     ".9,.9,.7,.8")
  pfUI:UpdateConfig("appearance", "castbar",     "nointcolor",       ".55,.55,.55,.8")
  pfUI:UpdateConfig("appearance", "castbar",     "texture",          pfUI_DIR .. "img\\bar")
  pfUI:UpdateConfig("appearance", "infight",     "screen",           "0")
  pfUI:UpdateConfig("appearance", "infight",     "aggro",            "0")
  pfUI:UpdateConfig("appearance", "infight",     "health",           "1")
  pfUI:UpdateConfig("appearance", "infight",     "intensity",           "16")
  pfUI:UpdateConfig("appearance", "bags",        "unusable",         "1")
  pfUI:UpdateConfig("appearance", "bags",        "unusable_color",   ".9,.2,.2,1")
  pfUI:UpdateConfig("appearance", "bags",        "borderlimit",      "1")
  pfUI:UpdateConfig("appearance", "bags",        "borderonlygear",   "0")
  pfUI:UpdateConfig("appearance", "bags",        "fulltext",         "1")
  pfUI:UpdateConfig("appearance", "bags",        "movable",          "0")
  pfUI:UpdateConfig("appearance", "bags",        "abovechat",        "0")
  pfUI:UpdateConfig("appearance", "bags",        "hidechat",         "0")
  pfUI:UpdateConfig("appearance", "bags",        "icon_size",        "-1")
  pfUI:UpdateConfig("appearance", "bags",        "bagrowlength",     "10")
  pfUI:UpdateConfig("appearance", "bags",        "bankrowlength",    "10")
  -- custommedia.lua: pfUI-CustomMedia's button backgrounds (7 Nov 2026)
  pfUI:UpdateConfig("custommedia", nil,          "actionbar_texture", "none")
  pfUI:UpdateConfig("custommedia", nil,          "actionbar_color",   "1.00,1.00,1.00,0.50")
  pfUI:UpdateConfig("custommedia", nil,          "bags_texture",      "none")
  pfUI:UpdateConfig("custommedia", nil,          "bags_color",        "1.00,1.00,1.00,0.50")
  -- range.lua: range to the target (6 Nov 2026)
  pfUI:UpdateConfig("range",      nil,           "enable",           "1")
  pfUI:UpdateConfig("range",      nil,           "showfor",          "all")
  pfUI:UpdateConfig("range",      nil,           "self",             "0")
  pfUI:UpdateConfig("range",      nil,           "trend",            "1")
  pfUI:UpdateConfig("range",      nil,           "scale",            "100")
  pfUI:UpdateConfig("range",      nil,           "fontsize",         "16")
  pfUI:UpdateConfig("range",      nil,           "decimals",         "1")
  pfUI:UpdateConfig("range",      nil,           "maxvel",           "15")
  pfUI:UpdateConfig("range",      nil,           "melee",            "5")
  pfUI:UpdateConfig("range",      nil,           "spell",            "30")
  pfUI:UpdateConfig("range",      nil,           "far",              "40")
  pfUI:UpdateConfig("range",      nil,           "c_near",           "0.30,1.00,0.30,1")
  pfUI:UpdateConfig("range",      nil,           "c_mid",            "1.00,0.90,0.20,1")
  pfUI:UpdateConfig("range",      nil,           "c_far",            "1.00,0.55,0.15,1")
  pfUI:UpdateConfig("range",      nil,           "c_out",            "1.00,0.25,0.25,1")
  pfUI:UpdateConfig("range",      nil,           "source",           "edge")
  pfUI:UpdateConfig("range",      nil,           "box",              "1")
  pfUI:UpdateConfig("range",      nil,           "unit",             "1")
  pfUI:UpdateConfig("range",      nil,           "font",             "")
  pfUI:UpdateConfig("range",      nil,           "outline",          "OUTLINE")
  pfUI:UpdateConfig("range",      nil,           "shadow",           "0")
  pfUI:UpdateConfig("range",      nil,           "colormode",        "range")
  pfUI:UpdateConfig("range",      nil,           "textcolor",        "1.00,1.00,1.00,1")
  -- art.lua: raid mark sets and elite crest styles (5 Nov 2026)
  pfUI:UpdateConfig("art",        nil,           "marks",            "pfui")
  pfUI:UpdateConfig("art",        nil,           "elite",            "classic")
  pfUI:UpdateConfig("art",        nil,           "elitesize",        "1")
  -- (6 Dec 2026) the crest colour per unit kind (Art page): "" = elite gold, rare silver, rare elite ice blue, boss red
  for _, kind in ipairs({ "elite", "rare", "rareelite", "boss" }) do
    pfUI:UpdateConfig("art",      nil,           "tier_" .. kind,    "")
  end
  -- (10 Dec 2026) the lights on the options window's Christmas frame (modules/xmas-skin.lua; switches on the Home page)
  pfUI:UpdateConfig("art",        nil,           "xmaslights",       "faster")   -- slow / faster / steady / off
  pfUI:UpdateConfig("art",        nil,           "xmascolor",        "party")   -- warm / party
  -- (18 Nov 2026) Move anything (modules/movers.lua): boxes for the game's / picked frames, Shift-drag game windows
  pfUI:UpdateConfig("movers",     nil,           "show",             "0")
  pfUI:UpdateConfig("movers",     nil,           "windows",          "1")
  pfUI:UpdateConfig("movers",     nil,           "view",             "all")
  pfUI:UpdateConfig("movers",     nil,           "picked",           {})
  pfUI:UpdateConfig("movers",     nil,           "alpha",            {})
  pfUI:UpdateConfig("movers",     nil,           "win",              {})
  -- (16 Nov 2026) performance (modules/perf.lua): clean-up held in fights, raid graphics
  for k, v in pairs({ gc = "1", gcextra = "150", gcafter = "1", gcload = "1", gccap = "1", gcroom = "48", gcmax = "450", gcmig = "0", memwarn = "350", raidfx = "1", raidfxwhere = "raid",
    fxglow = "1", fxweather = "1", fxparticles = "1", fxfoot = "1", fxfarclip = "0", farclip = "350",
    -- (17 Nov 2026) the game's own UI ticker 30 times a second, not every frame
    uitick = "1",
    -- (22 Nov 2026) the game's WorldFrame_OnUpdate without its per-frame popup / breath bar walk while the UI shows
    wftick = "1",
    -- (17 Nov 2026) the small performance HUD (perf-window.lua), off until asked for
    hud = "0",
    -- (20 Nov 2026) monitor Hz (hz = the one picked, "" = not set), ClassicAPI animations at it, G-Sync / FreeSync cap;
    -- Linux (Wine / Proton) mode and its parts
    hz = "", hzanim = "1", vrr = "0", linux = "0", lxfixlag = "1", lxcursor = "1", lxfx = "1",
    -- (5 Dec 2026) the login message when something slows the game (perf-pc.lua): a warning, so on for everyone
    pcalert = "1", dllalert = "1" }) do
    pfUI:UpdateConfig("perf", nil, k, v)
  end
  -- autoloot.lua: automatic area looting with ClassicAPI (4 Nov 2026)
  pfUI:UpdateConfig("autoloot",   nil,           "enable",           "0")
  pfUI:UpdateConfig("autoloot",   nil,           "death",            "1")
  pfUI:UpdateConfig("autoloot",   nil,           "stop",             "1")
  pfUI:UpdateConfig("autoloot",   nil,           "combat",           "1")
  -- (10 Dec 2026) the loot keys, one click, master looting (closewin is gone: it only ever shut your own window).
  -- key and click do nothing until you press / click, so they are on for everyone
  pfUI:UpdateConfig("autoloot",   nil,           "grouptake",        "all") -- all | green | coins
  pfUI:UpdateConfig("autoloot",   nil,           "remind",           "1") -- once a session: your rules left loot behind
  pfUI:UpdateConfig("autoloot",   nil,           "key",              "1")
  pfUI:UpdateConfig("autoloot",   nil,           "click",            "1")
  pfUI:UpdateConfig("autoloot",   nil,           "mlleave",          "4") -- 0 none | 4 epics | 3 blues and epics | all
  pfUI:UpdateConfigOptIn("autoloot", nil, "mlopen", "1", "0")
  pfUI:UpdateConfig("autoloot",   nil,           "deathdist",        "8")
  pfUI:UpdateConfig("autoloot",   nil,           "deathdelay",       "0.25")
  pfUI:UpdateConfig("autoloot",   nil,           "stopdelay",        "0.15")
  pfUI:UpdateConfig("autoloot",   nil,           "log",              "1")
  pfUI:UpdateConfig("autoloot",   nil,           "combine",          "0")
  pfUI:UpdateConfig("autoloot",   nil,           "chat",             "0")
  pfUI:UpdateConfig("autoloot",   nil,           "loginopen",        "0")
  pfUI:UpdateConfig("autoloot",   nil,           "loglock",          "0")
  pfUI:UpdateConfig("autoloot",   nil,           "logw",             "300")
  pfUI:UpdateConfig("autoloot",   nil,           "logh",             "220")
  -- gather.lua: nearest herb and ore nodes with ClassicAPI (9 Nov 2026)
  -- enchant requests from chat (modules/enchantwork.lua, 18 Dec 2026, Bread): off for everyone until switched on
  for k, v in pairs({ enable = "0", general = "1", near = "1", sound = "whisper", nocombat = "1", chat = "0", keep = "3", width = "300",
    text = "Hi! I can do [enchant] for you. Where are you?", textgeneral = "Hi! I'm an enchanter. Which enchant do you need?",
  }) do pfUI:UpdateConfig("enchwork", nil, k, v) end
  pfUI:UpdateConfig("gather",     nil,           "enable",           "0")
  pfUI:UpdateConfig("gather",     nil,           "herbs",            "1")
  pfUI:UpdateConfig("gather",     nil,           "ore",              "1")
  pfUI:UpdateConfig("gather",     nil,           "fish",             "1")
  pfUI:UpdateConfig("gather",     nil,           "chests",           "0")
  pfUI:UpdateConfig("gather",     nil,           "skill",            "1")
  pfUI:UpdateConfig("gather",     nil,           "alert",            "1")
  pfUI:UpdateConfig("gather",     nil,           "sound",            "1")
  pfUI:UpdateConfig("gather",     nil,           "chat",             "0")
  pfUI:UpdateConfig("gather",     nil,           "hideempty",        "1")
  pfUI:UpdateConfig("gather",     nil,           "rows",             "3")
  pfUI:UpdateConfig("gather",     nil,           "width",            "190")
  pfUI:UpdateConfig("gather",     nil,           "rate",             "2")
  pfUI:UpdateConfig("gather",     nil,           "nodes",            "")
  pfUI:UpdateConfig("gather",     nil,           "extra",            "")
  pfUI:UpdateConfig("gather",     nil,           "learned",          "")
  pfUI:UpdateConfig("gather",     nil,           "record",           "1")
  pfUI:UpdateConfig("gather",     nil,           "mappins",          "1")
  pfUI:UpdateConfig("gather",     nil,           "share",            "1")
  pfUI:UpdateConfig("transports", nil,           "share",            "1")
  pfUI:UpdateConfig("gather",     nil,           "pinherbs",         "1")
  pfUI:UpdateConfig("gather",     nil,           "pinore",           "1")
  pfUI:UpdateConfig("gather",     nil,           "pinfish",          "1")
  pfUI:UpdateConfig("gather",     nil,           "mapbutton",        "1")
  pfUI:UpdateConfig("gather",     nil,           "mapbtnpos",        "auto")
  pfUI:UpdateConfig("gather",     nil,           "pinsize",          "12")
  -- bags-octo.lua: Bagnon-style bag and bank windows (25 Oct 2026)
  -- Raid Tools window (modules/raidtools.lua, 8 Nov 2026)
  pfUI:UpdateConfig("raidtools",  nil,           "show",             "lead")
  pfUI:UpdateConfig("raidtools",  nil,           "collapsed",        "0")
  pfUI:UpdateConfig("raidtools",  nil,           "scale",            "1")
  -- auto attack (modules\autoattack.lua; off until switched on, per character)
  pfUI:UpdateConfig("autoattack", nil,           "enable",           "0")
  pfUI:UpdateConfig("autoattack", nil,           "players",          "0")
  pfUI:UpdateConfig("autoattack", nil,           "neutral",          "1")
  pfUI:UpdateConfig("autoattack", nil,           "combatonly",       "0")
  pfUI:UpdateConfig("autoattack", nil,           "skipcc",           "1")
  pfUI:UpdateConfig("autoattack", nil,           "reach",            "5")
  -- consumables tracker (modules/consumes.lua, 11 Nov 2026); lists = per character
  pfUI:UpdateConfig("consumes",   nil,           "lists",            {})
  pfUI:UpdateConfig("consumes",   nil,           "track",            "1")
  pfUI:UpdateConfig("consumes",   nil,           "bar",              "1")
  pfUI:UpdateConfig("consumes",   nil,           "size",             "34")
  pfUI:UpdateConfig("consumes",   nil,           "spacing",          "4")
  pfUI:UpdateConfig("consumes",   nil,           "per",              "10")
  pfUI:UpdateConfig("consumes",   nil,           "vertical",         "0")
  pfUI:UpdateConfig("consumes",   nil,           "alpha",            "1")
  pfUI:UpdateConfig("consumes",   nil,           "show",             "all")
  pfUI:UpdateConfig("consumes",   nil,           "timers",           "1")
  pfUI:UpdateConfig("consumes",   nil,           "counts",           "1")
  pfUI:UpdateConfig("consumes",   nil,           "pulse",            "1")
  pfUI:UpdateConfig("consumes",   nil,           "hidecombat",       "0")
  pfUI:UpdateConfig("consumes",   nil,           "warn",             "5")
  pfUI:UpdateConfig("consumes",   nil,           "warnweapon",       "5")
  pfUI:UpdateConfig("consumes",   nil,           "text",             "1")
  pfUI:UpdateConfig("consumes",   nil,           "chat",             "0")
  pfUI:UpdateConfig("consumes",   nil,           "sound",            "raidwarning")
  pfUI:UpdateConfig("consumes",   nil,           "quiet",            "1")
  pfUI:UpdateConfig("consumes",   nil,           "again",            "0")
  pfUI:UpdateConfig("consumes",   nil,           "learn",            "1")
  pfUI:UpdateConfig("consumes",   nil,           "classicapi",       "1")
  -- cooldown bars (modules/cdm.lua, 15 Nov 2026); bars = per character
  pfUI:UpdateConfig("cdm",        nil,           "bars",             {})
  pfUI:UpdateConfig("cdm",        nil,           "removed",          {})
  pfUI:UpdateConfig("cdm",        nil,           "known",            {})
  pfUI:UpdateConfig("cdm",        nil,           "maxc",             {})
  pfUI:UpdateConfig("cdm",        nil,           "timers",           "1")
  -- OctoProcs (modules/procs.lua, 20 Nov 2026): off / place per proc name, custom = your own
  -- (look per proc name in look / col, else lookall: "auto" = wings at the sides, a crown above, a ring below)
  for k, v in pairs({ size = "56", spread = "150", height = "0", artsize = "1", lookall = "auto", icons = "1", burst = "1",
    speed = "2", pulse = "1", alphamin = ".7", alphamax = "1", sizemin = ".95", sizemax = "1.05", timer = "1", timersize = ".42",
    onetimer = "1", names = "0", edge = "1", edgealpha = ".35", edgesize = "110", sound = "RaidWarning", stacksfrom = "1",
    combatonly = "0" }) do pfUI:UpdateConfig("procs", nil, k, v) end
  for _, k in ipairs({ "off", "place", "custom", "look", "col" }) do pfUI:UpdateConfig("procs", nil, k, {}) end
  pfUI:UpdateConfig("cdm",        nil,           "textsize",         ".36")
  pfUI:UpdateConfig("cdm",        nil,           "zoom",             ".08")
  pfUI:UpdateConfig("cdm",        nil,           "bordercolor",      ".2,.2,.24,1")
  pfUI:UpdateConfig("cdm",        nil,           "activecolor",      ".3,.9,.4,1")
  pfUI:UpdateConfig("cdm",        nil,           "glowcolor",        "1,.82,.2,1")
  -- DoT Tracker (modules/dots.lua, 16 Nov 2026; Cursive-Raid's options, in its tab order)
  for k, v in pairs({
    -- general: display
    healthbar = "1", name = "1", hp = "1", marks = "1", invert = "0", grow = "DOWN", alwaystarget = "1", targettop = "1", lockorder = "1",
    highlight = "1", ccfade = "1", stripes = "1", striperange = "30", title = "0", backdrop = "0", clicks = "1", show = "rows",
    -- general: borders by group (off green red black classcolor), order of the groups
    border_ownclass = "green", border_ownraid = "green", border_otherclass = "off", border_otherraid = "classcolor",
    bordersize = "1", borderalpha = "1",
    order1 = "ownclass", order2 = "ownraid", order3 = "otherclass", order4 = "otherraid", otherside = "none", mineorder = "expire",
    -- general: timers, stacks, armour, sounds
    timers = "1", timercolor = "white", decimals = "3", decimalcolor = "red", warn = "3", stackcolor = "yellow",
    armor = "0", armorcolor = "1", armorshow = "total+removed", armorpos = "center", armoricon = "left", armorsize = "9", armoroffset = "0",
    sound = "0", resist = "1", resistsound = "0",
    -- raid / class
    showmine = "1", showraid = "1", showother = "0", missing = "0", includeown = "0", hide = "",
    -- display
    scale = "1", alpha = "1", fontscale = "1", texture = pfUI_DIR .. "img\\bar_elvui", barcolor = "reaction", color = ".8,.2,.2,1",
    icons = "14", rows = "8", cols = "1", spacing = "3", iconspacing = "1", width = "120", rowh = "18", marksize = "18", iconsize = "18",
    fontsize = "9", namesize = "9", namelen = "0", timersize = "10", timerx = "0", timery = "0", stacksize = "9", stackx = "0", stacky = "0",
    order = "marks", rate = ".2",
    -- filter
    incombat = "1", hostile = "0", onlytarget = "0", attackable = "1", onlyplayers = "0", onlynpcs = "0", withinrange = "1", rangeyards = "120",
    markedonly = "0", mineonly = "0", ignored = "1", regex = "0",
    -- profiles
    profpos = "1", profile = "", preset = "default",
    -- target bar (dots-target.lua, 18 Nov 2026); which = both | target (the target bar alone, mob bars away)
    which = "both",
    tb_on = "0", tb_size = "34", tb_gap = "3", tb_grow = "RIGHT", tb_timer = "1", tb_drain = "1", tb_missing = "1",
    tb_mode = "all", tb_order = "time", tb_combat = "0", tb_warn = "3", tb_alpha = "1", tb_slots = "6",
  }) do pfUI:UpdateConfig("dots", nil, k, v) end
  pfUI:UpdateConfig("dots",       nil,           "raid",             {})
  pfUI:UpdateConfig("dots",       nil,           "raidorder",        {})
  pfUI:UpdateConfig("dots",       nil,           "ignore",           {})
  pfUI:UpdateConfig("dots",       nil,           "tb_list",          {})
  pfUI:UpdateConfig("dots",       nil,           "tb_seen",          {})
  pfUI:UpdateConfig("dots",       nil,           "tb_spell",         {})
  -- OctoRinse (modules/rinse.lua, 17 Nov 2026; UpsiRinse's options)
  for k, v in pairs({
    inraid = "1", indungeon = "1", inbg = "1", inarena = "1", inworld = "1",
    scale = "1", alpha = "1", buttons = "5", width = "210", rowh = "32", spacing = "2", fontsize = "11",
    header = "1", backdrop = "1", flip = "0", lock = "0",
    print = "1", msbt = "1", sound = "1", shadowform = "1", abolish = "1", pets = "0", totems = "1", onlymine = "0",
    seeded = "0", imported = "0", asked = "0", mygroupfirst = "0", headhover = "0",
    -- (20 Nov 2026, user: "our rinse is quite hard to see give it different layout options") look octo | bars |
    -- bright | compact | icons; border px in the school's colour ("" = the look's own); out-of-range opacity; the top
    -- row pulses; range = your cures' range in yards by hand ("" = read from the spell, ClassicAPI first)
    look = "octo", border = "", oor = "0.45", pulse = "1", range = "",
    -- (22 Nov 2026, user: "more bar and layout looks ... less stress") Tiles' icons a row; rows stay put; order inside
    -- the list order | health | time; out of range at the bottom; seconds left on the icons in every look
    columns = "5", sticky = "0", sort = "order", oorlast = "0", showtime = "0",
  }) do pfUI:UpdateConfig("rinse", nil, k, v) end
  for _, k in ipairs({ "skip", "prio", "black", "hide", "priority", "prioclass", "hideclass", "boss", "firstclass", "neverclass", "firstgroup", "nevergroup" }) do
    pfUI:UpdateConfig("rinse", nil, k, {})
  end
  -- Earthen Bulwark bar for tank shamans (modules/bulwark.lua, 18 Nov 2026)
  for k, v in pairs({ enable = "1", show = "auto", attach = "1", attachgap = "5", textmode = "both", text = "1", timer = "1", shieldtag = "1", icon = "1",
    width = "180", height = "14", textsize = "11", alpha = "1", texture = "",
    color = ".72,.52,.28,1", activecolor = "1,.82,.35,1", bgcolor = ".1,.08,.05,.8", timercolor = "1,1,1,.9", textcolor = "1,1,1,1",
  }) do pfUI:UpdateConfig("bulwark", nil, k, v) end
  -- OctoTotems (modules/octototems.lua, 19 Nov 2026; pfUI's own totem bar keeps C.totems)
  for k, v in pairs({ enable = "1", layout = "together", barorder = "fire,earth,water,air", anchor = "active", static = "1", flexdelay = ".6", dock = "1",
    mode_fire = "flex", mode_earth = "flex", mode_water = "flex", mode_air = "flex",
    dir_fire = "up", dir_earth = "up", dir_water = "up", dir_air = "up",
    size = "36", spacing = "3", scale = "1", alpha = "1", timersize = "12", timers = "1", timerbar = "1", cooldown = "1",
    cdtext = "1", activeedge = "1", setmark = "1", elementborder = "1", tooltip = "1", tipside = "right", hideooc = "0",
    rank1mod = "alt", ctrlset = "1", recall = "1", recallremind = "1", range = "20", redrop = "1", refresh = "0",
    queueall = "1", setnotice = "1", warn = "1", warn1 = "10", warn2 = "5", expired = "1", destroyed = "1", rangealert = "1",
    alerttext = "1", alertchat = "0", alertsound = "1", advisor = "1", remindshield = "1", remindimbue = "1",
    remindbutton = "1", remindooc = "0", remindevery = "30", remindsound = "0", shield = "auto", imbue = "auto",
    pvpauto = "1", namesets = "1", healbelow = "90", healcover = "90", cur = "1",
    col_fire = "1,.42,.12,1", col_earth = ".78,.58,.3,1", col_water = ".3,.62,1,1", col_air = ".72,.86,1,1",
  }) do pfUI:UpdateConfig("octototems", nil, k, v) end
  pfUI:UpdateConfigOptIn("octototems", nil, "shieldbtn", "1", "0")
  pfUI:UpdateConfigOptIn("octototems", nil, "imbuebtn", "1", "0")
  for _, k in ipairs({ "order", "hide", "pvp" }) do pfUI:UpdateConfig("octototems", nil, k, {}) end
  pfUI:UpdateConfig("octototems", nil, "sets", {
    { name = "Default", t1 = "Searing Totem", t2 = "Strength of Earth Totem", t3 = "Mana Spring Totem", t4 = "Windfury Totem", order = "2,1,3,4" },
    { name = "Tank", t1 = "Searing Totem", t2 = "Stoneskin Totem", t3 = "Healing Stream Totem", t4 = "Grace of Air Totem", order = "2,4,3,1" },
    { name = "PvP", t1 = "Searing Totem", t2 = "Earthbind Totem", t3 = "Poison Cleansing Totem", t4 = "Grounding Totem", order = "2,4,1,3" },
  })
  -- flight timer (modules/flight.lua, 15 Nov 2026)
  -- (19 Nov 2026) Demo mode (modules/demo.lua): speed, what joins in, a wipe every N bosses (0 = never)
  pfUI:UpdateConfig("demo",       nil,           "speed",            "1")
  pfUI:UpdateConfig("demo",       nil,           "meters",           "1")
  pfUI:UpdateConfig("demo",       nil,           "ctext",            "1")
  pfUI:UpdateConfig("demo",       nil,           "target",           "1")
  pfUI:UpdateConfig("demo",       nil,           "wipes",            "3")
  pfUI:UpdateConfig("demo",       nil,           "warnings",         "1")
  -- world buff drops (modules/worldbuffs.lua, 21 Nov 2026)
  -- world boss timers, shared in your guild only (modules/bosstimers.lua, 23 Dec 2026)
  pfUI:UpdateConfig("bosstimers", nil,           "enable",           "0") -- (off on a new character too, 24 Dec 2026)
  pfUI:UpdateConfig("bosstimers", nil,           "window",           "1")
  pfUI:UpdateConfig("bosstimers", nil,           "tell",             "1")
  -- Molten Core runes (modules/mcrunes.lua, 20 Dec 2026, Divinefail's MCRunes): posts in raid chat, so off for everyone
  for k, v in pairs({ enable = "0", mode = "auto", ask = "0", first = "Rune of Kress" }) do pfUI:UpdateConfig("mcrunes", nil, k, v) end
  pfUI:UpdateConfig("worldbuffs", nil,           "enable",           "1")
  pfUI:UpdateConfig("worldbuffs", nil,           "popup",            "1")
  pfUI:UpdateConfig("worldbuffs", nil,           "sound",            "1")
  pfUI:UpdateConfig("worldbuffs", nil,           "share",            "1")
  -- honor tab + honor records (23 Nov 2026, modules/honor.lua)
  pfUI:UpdateConfig("honor",      nil,           "page",             "1")      -- our page over the game's Honor tab
  pfUI:UpdateConfig("honor",      nil,           "art",              "1")      -- the battle scene, grime and burnt edges
  pfUI:UpdateConfig("honor",      nil,           "artdark",          "0.8")    -- how dark the scene is (0..1)
  pfUI:UpdateConfig("honor",      nil,           "barcolor",         "faction") -- faction | class | accent | custom
  pfUI:UpdateConfig("honor",      nil,           "barcustom",        "0.7,0.1,0.08,1")
  pfUI:UpdateConfig("honor",      nil,           "cap",              "20000")  -- honor a week can hold
  pfUI:UpdateConfig("honor",      nil,           "estimate",         "1")      -- honor still needed for the next rank
  pfUI:UpdateConfig("honor",      nil,           "keepdays",         "60")     -- days of records kept
  pfUI:UpdateConfig("honor",      nil,           "import",           "1")      -- copy HonorSpy's records once
  -- the character window in the same battle look (modules/charframe.lua)
  pfUI:UpdateConfig("charframe",  nil,           "enable",           "1")
  pfUI:UpdateConfig("charframe",  nil,           "dark",             "0.55")   -- how dark the window is under the grime
  pfUI:UpdateConfig("charframe",  nil,           "crest",            "1")      -- faction crest behind your character
  pfUI:UpdateConfig("charframe",  nil,           "badge",            "1")      -- rank badge beside your name
  pfUI:UpdateConfig("charframe",  nil,           "glow",             "1")      -- quality glow round rare+ gear
  pfUI:UpdateConfigOptIn("charframe", nil,       "stats",            "1", "0") -- the Stats tab (charpage-stats.lua)
  pfUI:UpdateConfig("charframe",  nil,           "others",           "1")      -- the same look on spellbook, talents, quests, professions
  pfUI:UpdateConfig("charframe",  nil,           "prof",             "1")      -- the new professions window (professions-octo.lua)
  pfUI:UpdateConfig("charframe",  nil,           "missing",          "1")      -- the Missing recipes button (professions-missing.lua)
  pfUI:UpdateConfig("charframe",  nil,           "profit",           "1")      -- craft cost vs sell price (professions-profit.lua)
  -- Rings on the ground, minimap dots, click through corpses (1 Jan 2027, modules/dll-extras.lua): all off until picked
  pfUI:UpdateConfig("groundring", nil,           "target",           "0")
  pfUI:UpdateConfig("groundring", nil,           "target_who",       "all")     -- all | enemy | friend
  pfUI:UpdateConfig("groundring", nil,           "target_combat",    "0")
  pfUI:UpdateConfig("groundring", nil,           "target_radius",    "2")
  pfUI:UpdateConfig("groundring", nil,           "target_look",      "line")    -- line | dash | stripe
  pfUI:UpdateConfig("groundring", nil,           "target_colormode", "side")    -- side | class | custom
  pfUI:UpdateConfig("groundring", nil,           "target_color",     "1,0.5,0,1")
  pfUI:UpdateConfig("groundring", nil,           "target_fill",      "0.15")
  pfUI:UpdateConfig("groundring", nil,           "target_edge",      "0.9")
  pfUI:UpdateConfig("groundring", nil,           "me",               "0")
  pfUI:UpdateConfig("groundring", nil,           "me_combat",        "0")
  pfUI:UpdateConfig("groundring", nil,           "me_radius",        "10")
  pfUI:UpdateConfig("groundring", nil,           "me_look",          "dash")
  pfUI:UpdateConfig("groundring", nil,           "me_colormode",     "custom")  -- class | custom
  pfUI:UpdateConfig("groundring", nil,           "me_color",         "0.35,0.8,1,1")
  pfUI:UpdateConfig("groundring", nil,           "me_fill",          "0")
  pfUI:UpdateConfig("groundring", nil,           "me_edge",          "0.6")
  pfUI:UpdateConfig("mapdots",    nil,           "group",            "off")     -- off | class | a colour of img\blips
  pfUI:UpdateConfig("mapdots",    nil,           "groupscale",       "1")
  pfUI:UpdateConfig("mapdots",    nil,           "scale",            "1")
  for _, kind in ipairs({ "mailbox", "banker", "auctioneer", "flightmaster", "innkeeper", "repair", "trainer", "vendor", "brainwasher" }) do
    pfUI:UpdateConfig("mapdots",  nil,           kind,               "off")
  end
  pfUI:UpdateConfig("superwow",   nil,           "clickthrough",     "0")
  -- Cursor ring + crosshair (5 Dec 2026, modules/cursor.lua): both off until picked (they draw on the whole screen)
  pfUI:UpdateConfig("cursor",     nil,           "enable",           "0")
  pfUI:UpdateConfig("cursor",     nil,           "size",             "26")     -- outer radius
  pfUI:UpdateConfig("cursor",     nil,           "thick",            "2")      -- 1 thin, 2 normal, 3 thick
  pfUI:UpdateConfig("cursor",     nil,           "colormode",        "class")  -- class | custom
  pfUI:UpdateConfig("cursor",     nil,           "color",            "1,1,1,0.8")
  pfUI:UpdateConfig("cursor",     nil,           "show",             "always") -- always | combat | busy
  pfUI:UpdateConfig("cursor",     nil,           "dot",              "0")
  pfUI:UpdateConfig("cursor",     nil,           "dotsize",          "4")
  pfUI:UpdateConfig("cursor",     nil,           "cast",             "1")
  pfUI:UpdateConfig("cursor",     nil,           "castcolor",        "0.35,0.8,1,1")
  pfUI:UpdateConfig("cursor",     nil,           "flash",            "1")
  pfUI:UpdateConfig("cursor",     nil,           "gcd",              "1")
  pfUI:UpdateConfig("cursor",     nil,           "gcdcolor",         "1,1,1,0.9")
  pfUI:UpdateConfig("cursor",     nil,           "gcdcast",          "1")      -- GCD ring hidden while a cast runs
  pfUI:UpdateConfig("cursor",     nil,           "shake",            "1")      -- grows when you shake the mouse
  pfUI:UpdateConfig("cursor",     nil,           "look",             "1")      -- hidden while turning the camera
  pfUI:UpdateConfig("crosshair",  nil,           "enable",           "0")
  pfUI:UpdateConfig("crosshair",  nil,           "shape",            "crossdot")
  pfUI:UpdateConfig("crosshair",  nil,           "size",             "22")
  pfUI:UpdateConfig("crosshair",  nil,           "thick",            "2")
  pfUI:UpdateConfig("crosshair",  nil,           "gap",              "5")
  pfUI:UpdateConfig("crosshair",  nil,           "x",                "0")
  pfUI:UpdateConfig("crosshair",  nil,           "y",                "0")
  pfUI:UpdateConfig("crosshair",  nil,           "alpha",            "0.9")
  pfUI:UpdateConfig("crosshair",  nil,           "outline",          "1")
  pfUI:UpdateConfig("crosshair",  nil,           "show",             "either") -- always | combat | target | either
  pfUI:UpdateConfig("crosshair",  nil,           "range",            "1")
  pfUI:UpdateConfig("crosshair",  nil,           "c_none",           "1,1,1,1")
  pfUI:UpdateConfig("crosshair",  nil,           "c_melee",          "0.3,1,0.35,1")
  pfUI:UpdateConfig("crosshair",  nil,           "c_ranged",         "1,0.82,0.2,1")
  pfUI:UpdateConfig("crosshair",  nil,           "c_out",            "1,0.25,0.25,1")
  pfUI:UpdateConfig("crosshair",  nil,           "meleeyd",          "5")
  pfUI:UpdateConfig("crosshair",  nil,           "rangeyd",          "30")
  -- power bar (22 Dec 2026, modules/powerbar.lua): off until picked
  for k, v in pairs({ enable = "0", width = "240", height = "12", text = "percent", textsize = "11", colormode = "power",
    color = "0.3,0.55,1,1", bg = "0.08,0.08,0.09,1", texture = pfUI_DIR .. "img\\bar", show = "always", fade = "0" }) do
    pfUI:UpdateConfig("powerbar", nil, k, v)
  end
  -- GCD bar (5 Dec 2026, modules/gcdbar.lua): off until picked
  pfUI:UpdateConfig("gcdbar",     nil,           "enable",           "0")
  pfUI:UpdateConfig("gcdbar",     nil,           "anchor",           "castbar") -- castbar | free (Move Frames)
  pfUI:UpdateConfig("gcdbar",     nil,           "side",             "below")   -- below | above the cast bar
  pfUI:UpdateConfig("gcdbar",     nil,           "gap",              "4")
  pfUI:UpdateConfig("gcdbar",     nil,           "matchwidth",       "1")
  pfUI:UpdateConfig("gcdbar",     nil,           "x",                "0")
  pfUI:UpdateConfig("gcdbar",     nil,           "y",                "-160")
  pfUI:UpdateConfig("gcdbar",     nil,           "width",            "200")
  pfUI:UpdateConfig("gcdbar",     nil,           "height",           "6")
  pfUI:UpdateConfig("gcdbar",     nil,           "dir",              "right")   -- right | left | up | down
  pfUI:UpdateConfig("gcdbar",     nil,           "fill",             "fill")    -- fill | drain
  pfUI:UpdateConfig("gcdbar",     nil,           "texture",          pfUI_DIR .. "img\\bar")
  pfUI:UpdateConfig("gcdbar",     nil,           "colormode",        "class")   -- class | custom
  pfUI:UpdateConfig("gcdbar",     nil,           "color",            "1,0.82,0.2,1")
  pfUI:UpdateConfig("gcdbar",     nil,           "bg",               "0,0,0,0.6")
  pfUI:UpdateConfig("gcdbar",     nil,           "border",           "1")
  pfUI:UpdateConfig("gcdbar",     nil,           "spark",            "1")
  pfUI:UpdateConfig("gcdbar",     nil,           "sparkcolor",       "1,1,1,0.9")
  pfUI:UpdateConfig("gcdbar",     nil,           "text",             "0")
  pfUI:UpdateConfig("gcdbar",     nil,           "textpos",          "center")  -- center | end
  pfUI:UpdateConfig("gcdbar",     nil,           "textsize",         "10")
  pfUI:UpdateConfig("gcdbar",     nil,           "textcolor",        "1,1,1,1")
  pfUI:UpdateConfig("gcdbar",     nil,           "decimals",         "1")
  pfUI:UpdateConfig("gcdbar",     nil,           "icon",             "0")
  pfUI:UpdateConfig("gcdbar",     nil,           "iconsize",         "16")
  pfUI:UpdateConfig("gcdbar",     nil,           "flash",            "1")
  pfUI:UpdateConfig("gcdbar",     nil,           "show",             "busy")    -- busy | combat | always
  pfUI:UpdateConfig("gcdbar",     nil,           "hidecast",         "0")
  pfUI:UpdateConfig("gcdbar",     nil,           "fade",             "0.25")
  pfUI:UpdateConfig("gcdbar",     nil,           "alpha",            "1")
  -- Frame fade (24 Nov 2026, modules/framefade.lua): parts of the screen fade away while nothing is going on
  pfUI:UpdateConfig("framefade",  nil,           "enable",           "0")
  pfUI:UpdateConfig("framefade",  nil,           "g_player",         "1")
  pfUI:UpdateConfig("framefade",  nil,           "g_bars",           "0")
  pfUI:UpdateConfig("framefade",  nil,           "g_buffs",          "0")
  pfUI:UpdateConfig("framefade",  nil,           "g_minimap",        "0")
  pfUI:UpdateConfig("framefade",  nil,           "g_chat",           "0")
  pfUI:UpdateConfig("framefade",  nil,           "g_panels",         "0")
  pfUI:UpdateConfig("framefade",  nil,           "g_meters",         "0")
  pfUI:UpdateConfig("framefade",  nil,           "alpha",            "0")
  pfUI:UpdateConfig("framefade",  nil,           "fadein",           "0.2")
  pfUI:UpdateConfig("framefade",  nil,           "fadeout",          "0.8")
  pfUI:UpdateConfig("framefade",  nil,           "delay",            "2")
  pfUI:UpdateConfig("framefade",  nil,           "combat",           "1")
  pfUI:UpdateConfig("framefade",  nil,           "target",           "1")
  pfUI:UpdateConfig("framefade",  nil,           "hurt",             "1")
  pfUI:UpdateConfig("framefade",  nil,           "hpbelow",          "100")
  pfUI:UpdateConfig("framefade",  nil,           "power",            "1")
  pfUI:UpdateConfig("framefade",  nil,           "powbelow",         "100")
  pfUI:UpdateConfig("framefade",  nil,           "casting",          "1")
  pfUI:UpdateConfig("framefade",  nil,           "pet",              "1")
  pfUI:UpdateConfig("framefade",  nil,           "group",            "0")
  pfUI:UpdateConfig("framefade",  nil,           "instance",         "0")
  pfUI:UpdateConfig("framefade",  nil,           "resting",          "0")
  pfUI:UpdateConfig("framefade",  nil,           "hover",            "1")
  pfUI:UpdateConfig("framefade",  nil,           "hoverall",         "0")
  pfUI:UpdateConfig("framefade",  nil,           "modkey",           "alt")
  pfUI:UpdateConfig("framefade",  nil,           "taxi",             "0")
  pfUI:UpdateConfig("framefade",  nil,           "chatshow",         "10")
  -- Rare tracker (1 Jan 2027, modules/rares.lua): finds rare mobs near you from pfQuest's rare list, warns, marks, maps with the arrow, respawn timers
  pfUI:UpdateConfigOptIn("rares", nil,           "enable",           "1", "0") -- new characters on, existing installs off (then the NEW glow)
  pfUI:UpdateConfig("rares",      nil,           "alert",            "1")
  pfUI:UpdateConfig("rares",      nil,           "sound",            "1")
  pfUI:UpdateConfig("rares",      nil,           "soundid",          "alarm")
  pfUI:UpdateConfig("rares",      nil,           "marker",           "1")
  pfUI:UpdateConfig("rares",      nil,           "markicon",         "8")
  pfUI:UpdateConfig("rares",      nil,           "alertgap",         "45")
  pfUI:UpdateConfig("rares",      nil,           "autopin",          "0")
  pfUI:UpdateConfig("rares",      nil,           "killtrack",        "1")
  pfUI:UpdateConfig("rares",      nil,           "elites",           "1")
  pfUI:UpdateConfig("rares",      nil,           "zoneonly",         "0")
  pfUI:UpdateConfig("rares",      nil,           "share",            "1") -- realm-wide live timers over the bots (also needs Data sharing on)
  pfUI:UpdateConfig("flight",     nil,           "enable",           "1")
  pfUI:UpdateConfig("flight",     nil,           "width",            "420")
  pfUI:UpdateConfig("flight",     nil,           "thick",            "2")
  pfUI:UpdateConfig("flight",     nil,           "textsize",         "12")
  pfUI:UpdateConfig("flight",     nil,           "flyersize",        "16")
  pfUI:UpdateConfig("flight",     nil,           "picsize",          "30")
  pfUI:UpdateConfig("flight",     nil,           "alpha",            "1")
  pfUI:UpdateConfig("flight",     nil,           "showtime",         "1")
  pfUI:UpdateConfig("flight",     nil,           "stops",            "1")
  pfUI:UpdateConfig("flight",     nil,           "you",              "1")
  pfUI:UpdateConfig("flight",     nil,           "flyer",            "1")
  pfUI:UpdateConfig("flight",     nil,           "short",            "0")
  pfUI:UpdateConfig("flight",     nil,           "picture",          "1")
  pfUI:UpdateConfig("flight",     nil,           "tooltip",          "1")
  pfUI:UpdateConfig("flight",     nil,           "share",            "1")
  pfUI:UpdateConfig("flight",     nil,           "panel",            "0")
  pfUI:UpdateConfig("flight",     nil,           "pictex",           "")
  pfUI:UpdateConfig("flight",     nil,           "linecolor",        "1,1,1,1")
  pfUI:UpdateConfig("flight",     nil,           "donecolor",        ".35,.8,1,1")
  pfUI:UpdateConfig("flight",     nil,           "endcolor",         ".86,.6,.42,1")
  pfUI:UpdateConfig("flight",     nil,           "textcolor",        "1,1,1,1")
  -- mailbox (modules/mail.lua, 16 Nov 2026)
  pfUI:UpdateConfig("mail",       nil,           "enable",           "1")
  pfUI:UpdateConfig("mail",       nil,           "autocollect",      "0")
  pfUI:UpdateConfig("mail",       nil,           "delete",           "1")
  pfUI:UpdateConfig("mail",       nil,           "keeptext",         "1")
  pfUI:UpdateConfig("mail",       nil,           "reserve",          "0")
  pfUI:UpdateConfig("mail",       nil,           "wait",             "2.5")
  pfUI:UpdateConfig("mail",       nil,           "report",           "1")
  pfUI:UpdateConfig("mail",       nil,           "bagclick",         "1")
  pfUI:UpdateConfig("mail",       nil,           "codeach",          "0")
  pfUI:UpdateConfig("mail",       nil,           "kind",             "all")
  -- (30 Dec 2026) history + C.O.D. rules, from Postie by Apollyx (modules/mail-history.lua)
  pfUI:UpdateConfigOptIn("mail",  nil,           "history",          "1", "0")
  pfUI:UpdateConfig("mail",       nil,           "codblock",         "0")
  pfUI:UpdateConfig("mail",       nil,           "codalts",          "1")
  pfUI:UpdateConfig("mail",       nil,           "codfriends",       "1")
  pfUI:UpdateConfig("mail",       nil,           "codguild",         "1")
  pfUI:UpdateConfig("mail",       nil,           "codask",           "0")
  pfUI:UpdateConfig("mail",       nil,           "scale",            "1")
  pfUI:UpdateConfig("mail",       nil,           "x",                "")
  pfUI:UpdateConfig("mail",       nil,           "y",                "")
  -- auction house (modules/auction.lua, 15 Nov 2026)
  pfUI:UpdateConfig("auction",    nil,           "undercut",         "1")
  pfUI:UpdateConfig("auction",    nil,           "undercutpct",      "0")
  pfUI:UpdateConfig("auction",    nil,           "bidshare",         "95")
  pfUI:UpdateConfig("auction",    nil,           "hours",            "24")
  pfUI:UpdateConfig("auction",    nil,           "allstacks",        "0")
  pfUI:UpdateConfig("auction",    nil,           "autolookup",       "1")
  pfUI:UpdateConfig("auction",    nil,           "sellprice",        "under") -- under = just under the cheapest now | saved
  pfUI:UpdateConfig("auction",    nil,           "scale",            "1")
  pfUI:UpdateConfig("auction",    nil,           "lasttab",          "0")
  pfUI:UpdateConfig("auction",    nil,           "tooltip",          "1")
  pfUI:UpdateConfig("auction",    nil,           "bagclick",         "1")
  pfUI:UpdateConfig("auction",    nil,           "altbuy",           "1")
  pfUI:UpdateConfig("auction",    nil,           "fold",             "1")
  -- octo octorank-timer.lua: the OctoRanks run timer (on), boss splits, "starts at your first pull" while waiting, size
  pfUI:UpdateConfig("octorank",   nil,           "timer",            "1")
  pfUI:UpdateConfig("octorank",   nil,           "splits",           "1")
  pfUI:UpdateConfig("octorank",   nil,           "waiting",          "1")
  pfUI:UpdateConfig("octorank",   nil,           "scale",            "1")
  pfUI:UpdateConfig("auction",    nil,           "salealert",        "1")
  pfUI:UpdateConfig("auction",    nil,           "salesound",        "1")
  pfUI:UpdateConfig("auction",    nil,           "share",            "1")
  -- OctoShare (27 Nov 2026): the realm-wide share pipe (disclosed on the Data sharing page). Every broadcast is paced
  -- through its governor so the feeds together can never trip the chat throttle, and it goes quiet in combat.
  pfUI:UpdateConfig("octoshare",  nil,           "collect",          "0")        -- log every share message heard (the master only)
  pfUI:UpdateConfig("octoshare",  nil,           "enable",           "1")        -- broadcast the new OctoShare.Emit feeds (BG queues, results, population)
  -- (28 Nov 2026) realm-wide = the realm's data bot, FIXED per realm + faction in octoshare.lua (no "master" setting:
  -- nobody can change where it goes). Addon whispers are refused by this server, so it is a hidden NORMAL whisper,
  -- always on (1.2.88); turning the feeds off is the way out.
  pfUI:UpdateConfig("octoshare",  nil,           "gap",              "2")         -- seconds between outbound messages (lower = faster, riskier)
  pfUI:UpdateConfig("auction",    nil,           "dealpct",          "70")
  pfUI:UpdateConfig("auction",    nil,           "suggest",          "1")
  pfUI:UpdateConfig("auction",    nil,           "tree",             "1")
  pfUI:UpdateConfig("auction",    nil,           "treesearch",       "1")
  pfUI:UpdateConfig("auction",    nil,           "x",                "")
  pfUI:UpdateConfig("auction",    nil,           "y",                "")
  -- (16 Nov 2026) OctoLazy (modules/octolazy.lua): _LazyPig's helpers, rules for loot rolls
  for k, v in pairs({
    rolls = "1", rollshift = "1", rolldelay = "0", rollconfirm = "1", rollchat = "1", rollmax = "4", needsafe = "1",
    lootbind = "0", greenkey = "1", greenroll = "greed",
    invguild = "1", invfriend = "1", invstranger = "0", invdecline = "0", invbg = "1", guildinv = "0",
    summon = "1", summonmode = "late", summonwait = "5", summoncombat = "1",
    rez = "1", rezwhere = "instance", rezcombat = "1", duel = "0", duelfriends = "1",
    bgenter = "0", bgentermode = "late", bgwait = "5", bgafk = "1", bgleave = "0", bgleavewait = "5", bgrelease = "0",
    bgqueue = "0", bgannounce = "0", bgquest = "1",
    gossip = "0", gtaxi = "1", gvendor = "1", gbank = "1", gbattle = "1", gtrainer = "0", gtext = "Teleport me to the Molten Core",
    quests = "shift", questaccept = "1", questrepeat = "1",
    rightclick = "1", split = "1", splitsize = "1",
    chatrolls = "0", chatjunk = "0", chatjunkself = "0", chatmoney = "0",
    worldmute = "0", worldname = "World", worldraid = "1", worlddungeon = "1", worldbg = "1", worldalways = "0",
    lzsel = "0", lzadvanced = "0",
    salva = "off", camera = "0", cameradist = "50", keys = "0", keylogout = "0",
  }) do
    pfUI:UpdateConfig("octolazy", nil, k, v)
  end
  -- (5 Dec 2026, Iso) a reward picked by hand is remembered per quest: on for new characters, "Let me pick" kept elsewhere
  pfUI:UpdateConfigOptIn("octolazy", nil, "questchoice", "remember", "ask")
  -- (6 Dec 2026, user: "Add automatic quiver filling") your ammo moves from your bags into the quiver / ammo pouch
  pfUI:UpdateConfigOptIn("octolazy", nil, "quiverfill", "1", "0")
  pfUI:UpdateConfig("octolazy", nil, "quiverammo", "equipped")
  pfUI:UpdateConfig("octolazy", nil, "quivercombat", "0")
  pfUI:UpdateConfig("octolazy", nil, "quivertell", "1")
  pfUI:UpdateConfig("bagsocto",   nil,           "enable",           "1")
  pfUI:UpdateConfig("bagsocto",   nil,           "columns",          "10")
  pfUI:UpdateConfig("bagsocto",   nil,           "bankcolumns",      "14")
  pfUI:UpdateConfig("bagsocto",   nil,           "size",             "32")
  pfUI:UpdateConfig("bagsocto",   nil,           "spacing",          "3")
  pfUI:UpdateConfig("bagsocto",   nil,           "scale",            "1")
  pfUI:UpdateConfig("bagsocto",   nil,           "bgalpha",          "0.92")
  pfUI:UpdateConfig("bagsocto",   nil,           "title",            "1")
  pfUI:UpdateConfig("bagsocto",   nil,           "search",           "1")
  pfUI:UpdateConfig("bagsocto",   nil,           "bagbar",           "1")
  pfUI:UpdateConfig("bagsocto",   nil,           "money",            "1")
  pfUI:UpdateConfig("bagsocto",   nil,           "free",             "1")
  pfUI:UpdateConfig("bagsocto",   nil,           "sortbtn",          "1")
  pfUI:UpdateConfig("bagsocto",   nil,           "bagbreak",         "0")
  pfUI:UpdateConfig("bagsocto",   nil,           "reverse",          "0")
  pfUI:UpdateConfig("bagsocto",   nil,           "locked",           "0")
  pfUI:UpdateConfig("bagsocto",   nil,           "hidden",           "")
  pfUI:UpdateConfig("bagsocto",   nil,           "wash",             "class")
  pfUI:UpdateConfig("bagsocto",   nil,           "washcolor",        "0.2,0.7,1,1")
  pfUI:UpdateConfig("bagsocto",   nil,           "bankwash",         "custom")
  pfUI:UpdateConfig("bagsocto",   nil,           "bankwashcolor",    "1,0.78,0.2,1")
  pfUI:UpdateConfig("bagsocto",   nil,           "bagsx",            "")
  pfUI:UpdateConfig("bagsocto",   nil,           "bagsy",            "")
  pfUI:UpdateConfig("bagsocto",   nil,           "bankx",            "")
  pfUI:UpdateConfig("bagsocto",   nil,           "banky",            "")
  pfUI:UpdateConfig("bagsocto",   nil,           "glownew",          "1")
  pfUI:UpdateConfig("bagsocto",   nil,           "newcolor",         "1,0.85,0.3,1")
  pfUI:UpdateConfig("bagsocto",   nil,           "newclear",         "1")
  pfUI:UpdateConfig("bagsocto",   nil,           "junk",             "1")
  pfUI:UpdateConfig("bagsocto",   nil,           "quest",            "1")
  -- bag categories (modules/bagcategories.lua; the list itself is made there)
  pfUI:UpdateConfig("bagcategories", nil,       "labels",           "1")
  pfUI:UpdateConfig("appearance", "minimap",     "size",             "140")
  pfUI:UpdateConfig("appearance", "minimap",     "arrowscale",       "1")
  pfUI:UpdateConfig("appearance", "minimap",     "zonetext",         "off")
  pfUI:UpdateConfig("appearance", "minimap",     "coordstext",       "mouseover")
  pfUI:UpdateConfig("appearance", "minimap",     "coordsloc",        "bottomleft")
  pfUI:UpdateConfig("appearance", "minimap",     "tracking_size",    "16")
  pfUI:UpdateConfig("appearance", "minimap",     "tracking_pulse",   "1")
  pfUI:UpdateConfig("appearance", "worldmap",    "tooltipsize",      "0")
  pfUI:UpdateConfig("appearance", "worldmap",    "mapreveal",        "0")
  pfUI:UpdateConfig("appearance", "worldmap",    "mapreveal_color",  ".4,.4,.4,1")
  pfUI:UpdateConfig("appearance", "worldmap",    "mapexploration",   "0")
  pfUI:UpdateConfig("appearance", "worldmap",    "transports",       "1")
  pfUI:UpdateConfig("appearance", "worldmap",    "zoom",             "1")    -- wheel zooms inside the map (Magnify built in)
  pfUI:UpdateConfig("appearance", "worldmap",    "ping",             "1")    -- the game's ping on you when the map opens
  pfUI:UpdateConfig("appearance", "worldmap",    "nobattlemap",      "1")
  pfUI:UpdateConfig("appearance", "worldmap",    "fullscreen",       "0")    -- map fills the screen (button by its close button)
  pfUI:UpdateConfig("appearance", "worldmap",    "groupcircles",     "3")
  pfUI:UpdateConfig("appearance", "worldmap",    "colornames",       "1")

  pfUI:UpdateConfig("loot",       nil,           "autoresize",       "1")
  pfUI:UpdateConfig("loot",       nil,           "autopickup",       "1")
  pfUI:UpdateConfig("loot",       nil,           "mousecursor",      "1")
  pfUI:UpdateConfig("loot",       nil,           "advancedloot",     "1")
  pfUI:UpdateConfig("loot",       nil,           "rollannouncequal", "3")
  pfUI:UpdateConfig("loot",       nil,           "rollannounce",     "0")
  pfUI:UpdateConfig("loot",       nil,           "raritytimer",      "1")

  pfUI:UpdateConfig("unitframes", nil,           "disable",          "0")
  pfUI:UpdateConfig("unitframes", nil,           "pastel",           "1")
  pfUI:UpdateConfig("unitframes", nil,           "custom",           "0")
  pfUI:UpdateConfig("unitframes", nil,           "customfullhp",     "0")
  pfUI:UpdateConfig("unitframes", nil,           "customfade",       "0")
  pfUI:UpdateConfig("unitframes", nil,           "customcolor",      ".2,.2,.2,1")
  pfUI:UpdateConfig("unitframes", nil,           "custombg",         "0")
  pfUI:UpdateConfig("unitframes", nil,           "custombgcolor",    ".5,.2,.2,1")
  pfUI:UpdateConfig("unitframes", nil,           "custompbg",        "0")
  pfUI:UpdateConfig("unitframes", nil,           "custompbgcolor",   ".5,.2,.2,1")
  pfUI:UpdateConfig("unitframes", nil,           "manacolor",        ".5,.5,1,1")
  pfUI:UpdateConfig("unitframes", nil,           "energycolor",      "1,1,.5,1")
  pfUI:UpdateConfig("unitframes", nil,           "ragecolor",        "1,.5,.5,1")
  pfUI:UpdateConfig("unitframes", nil,           "focuscolor",       "1,1,.75,1")

  pfUI:UpdateConfig("unitframes", nil,           "animation_speed",  "5")
  pfUI:UpdateConfig("unitframes", nil,           "portraitalpha",    "0.1")
  pfUI:UpdateConfig("unitframes", nil,           "always2dportrait", "0")
  pfUI:UpdateConfig("unitframes", nil,           "portraittexture",  "1")
  pfUI:UpdateConfig("unitframes", nil,           "layout",           "default")
  pfUI:UpdateConfig("unitframes", nil,           "rangecheck",       "0")
  pfUI:UpdateConfig("unitframes", nil,           "losfade",          "1")
  pfUI:UpdateConfig("unitframes", nil,           "buffdetect",       "1")
  pfUI:UpdateConfig("unitframes", nil,           "druidmanabar",     "1")
  pfUI:UpdateConfig("unitframes", nil,           "druidmanaheight",  "2")
  pfUI:UpdateConfig("unitframes", nil,           "druidmanatext",    "0")
  pfUI:UpdateConfig("unitframes", nil,           "rangechecki",      "4")
  pfUI:UpdateConfig("unitframes", nil,           "combowidth",       "6")
  pfUI:UpdateConfig("unitframes", nil,           "comboheight",      "6")
  pfUI:UpdateConfig("unitframes", nil,           "abbrevnum",        "1")
  pfUI:UpdateConfig("unitframes", nil,           "abbrevname",       "1")

  pfUI:UpdateConfig("unitframes", nil,           "selfingroup",      "0")
  pfUI:UpdateConfig("unitframes", nil,           "selfinraid",       "0")
  pfUI:UpdateConfig("unitframes", nil,           "raidforgroup",     "0")
  -- Raid pets frame (modules/raidpets.lua, 14 Dec 2026): off until switched on
  pfUI:UpdateConfig("unitframes", nil,           "raidpets",         "0")
  -- (17 Dec 2026, Iso) its own grid: "raid" = like the raid frames (as before), "own" = the choices below
  pfUI:UpdateConfig("unitframes", nil,           "rp_layout",        "raid")
  pfUI:UpdateConfig("unitframes", nil,           "rp_fill",          "horizontal")
  pfUI:UpdateConfig("unitframes", nil,           "rp_count",         "8")
  pfUI:UpdateConfig("unitframes", nil,           "rp_growx",         "RIGHT")
  pfUI:UpdateConfig("unitframes", nil,           "rp_growy",         "DOWN")
  pfUI:UpdateConfig("unitframes", nil,           "maxraid",          "40")

  pfUI:UpdateConfig("unitframes", nil,           "clickcast",        "target")
  pfUI:UpdateConfig("unitframes", nil,           "clickcast_shift",  "")
  pfUI:UpdateConfig("unitframes", nil,           "clickcast_alt",    "")
  pfUI:UpdateConfig("unitframes", nil,           "clickcast_ctrl",   "")

  -- (24 Nov 2026, Khijazi) a spell on a left click also targets the unit
  pfUI:UpdateConfig("unitframes", nil,           "clickcasttarget",  "0")
  pfUI:UpdateConfig("unitframes", nil,           "clickcast2",        "menu")
  pfUI:UpdateConfig("unitframes", nil,           "clickcast2_shift",  "")
  pfUI:UpdateConfig("unitframes", nil,           "clickcast2_alt",    "")
  pfUI:UpdateConfig("unitframes", nil,           "clickcast2_ctrl",   "")

  pfUI:UpdateConfig("unitframes", nil,           "clickcast3",        "")
  pfUI:UpdateConfig("unitframes", nil,           "clickcast3_shift",  "")
  pfUI:UpdateConfig("unitframes", nil,           "clickcast3_alt",    "")
  pfUI:UpdateConfig("unitframes", nil,           "clickcast3_ctrl",   "")

  pfUI:UpdateConfig("unitframes", nil,           "clickcast4",        "")
  pfUI:UpdateConfig("unitframes", nil,           "clickcast4_shift",  "")
  pfUI:UpdateConfig("unitframes", nil,           "clickcast4_alt",    "")
  pfUI:UpdateConfig("unitframes", nil,           "clickcast4_ctrl",   "")

  pfUI:UpdateConfig("unitframes", nil,           "clickcast5",        "")
  pfUI:UpdateConfig("unitframes", nil,           "clickcast5_shift",  "")
  pfUI:UpdateConfig("unitframes", nil,           "clickcast5_alt",    "")
  pfUI:UpdateConfig("unitframes", nil,           "clickcast5_ctrl",   "")

  pfUI:UpdateConfig("unitframes", "player",      "showPVPMinimap",   "0")
  pfUI:UpdateConfig("unitframes", "player",      "showRest",         "0")
  pfUI:UpdateConfig("unitframes", "player",      "energy",           "1")
  pfUI:UpdateConfig("unitframes", "player",      "manatick",         "0")

  pfUI:UpdateConfig("unitframes", "focus",       "width",            "120")
  pfUI:UpdateConfig("unitframes", "focus",       "height",           "34")
  pfUI:UpdateConfig("unitframes", "focus",       "pheight",          "4")
  pfUI:UpdateConfig("unitframes", "focus",       "buffsize",         "12")
  pfUI:UpdateConfig("unitframes", "focus",       "debuffsize",       "12")

  pfUI:UpdateConfig("unitframes", "focustarget", "visible",          "0")
  pfUI:UpdateConfig("unitframes", "focustarget", "width",            "80")
  pfUI:UpdateConfig("unitframes", "focustarget", "height",           "12")
  pfUI:UpdateConfig("unitframes", "focustarget", "pheight",          "-1")
  pfUI:UpdateConfig("unitframes", "focustarget", "buffs",            "off")
  pfUI:UpdateConfig("unitframes", "focustarget", "debuffs",          "off")
  pfUI:UpdateConfig("unitframes", "focustarget", "txthpleft",        "none")
  pfUI:UpdateConfig("unitframes", "focustarget", "txthpcenter",      "name")
  pfUI:UpdateConfig("unitframes", "focustarget", "txthpright",       "none")

  pfUI:UpdateConfig("unitframes", "group",       "portrait",         "off")
  pfUI:UpdateConfig("unitframes", "group",       "width",            "164")
  pfUI:UpdateConfig("unitframes", "group",       "height",           "32")
  pfUI:UpdateConfig("unitframes", "group",       "pheight",          "4")
  pfUI:UpdateConfig("unitframes", "group",       "buffs",            "BOTTOMLEFT")
  pfUI:UpdateConfig("unitframes", "group",       "buffsize",         "8")
  pfUI:UpdateConfig("unitframes", "group",       "debuffs",          "BOTTOMLEFT")
  pfUI:UpdateConfig("unitframes", "group",       "debuffsize",       "8")
  pfUI:UpdateConfig("unitframes", "group",       "debufflimit",      "8")
  pfUI:UpdateConfig("unitframes", "group",       "buff_indicator",   "1")
  pfUI:UpdateConfig("unitframes", "group",       "debuff_indicator", "2")
  pfUI:UpdateConfig("unitframes", "group",       "faderange",        "1")
  pfUI:UpdateConfig("unitframes", "group",       "glowcombat",       "0")
  pfUI:UpdateConfig("unitframes", "group",       "hide_in_raid",     "0")
  pfUI:UpdateConfig("unitframes", "group",       "txthpright",       "healthmiss")

  pfUI:UpdateConfig("unitframes", "grouptarget", "portrait",         "off")
  pfUI:UpdateConfig("unitframes", "grouptarget", "width",            "120")
  pfUI:UpdateConfig("unitframes", "grouptarget", "height",           "16")
  pfUI:UpdateConfig("unitframes", "grouptarget", "pheight",          "0")
  pfUI:UpdateConfig("unitframes", "grouptarget", "buffs",            "off")
  pfUI:UpdateConfig("unitframes", "grouptarget", "buffsize",         "16")
  pfUI:UpdateConfig("unitframes", "grouptarget", "debuffs",          "off")
  pfUI:UpdateConfig("unitframes", "grouptarget", "debuffsize",       "16")
  pfUI:UpdateConfig("unitframes", "grouptarget", "faderange",        "1")
  pfUI:UpdateConfig("unitframes", "grouptarget", "glowcombat",       "0")
  pfUI:UpdateConfig("unitframes", "grouptarget", "txthpright",       "healthperc")

  pfUI:UpdateConfig("unitframes", "grouppet",    "portrait",         "off")
  pfUI:UpdateConfig("unitframes", "grouppet",    "width",            "100")
  pfUI:UpdateConfig("unitframes", "grouppet",    "height",           "14")
  pfUI:UpdateConfig("unitframes", "grouppet",    "pheight",          "0")
  pfUI:UpdateConfig("unitframes", "grouppet",    "buffs",            "off")
  pfUI:UpdateConfig("unitframes", "grouppet",    "buffsize",         "16")
  pfUI:UpdateConfig("unitframes", "grouppet",    "debuffs",          "off")
  pfUI:UpdateConfig("unitframes", "grouppet",    "debuffsize",       "16")
  pfUI:UpdateConfig("unitframes", "grouppet",    "faderange",        "1")
  pfUI:UpdateConfig("unitframes", "grouppet",    "glowcombat",       "0")
  pfUI:UpdateConfig("unitframes", "grouppet",    "txthpright",       "healthperc")

  pfUI:UpdateConfig("unitframes", "raid",        "portrait",         "off")
  pfUI:UpdateConfig("unitframes", "raid",        "width",            "50")
  pfUI:UpdateConfig("unitframes", "raid",        "height",           "26")
  pfUI:UpdateConfig("unitframes", "raid",        "pheight",          "4")
  pfUI:UpdateConfig("unitframes", "raid",        "buffs",            "off")
  pfUI:UpdateConfig("unitframes", "raid",        "buffsize",         "16")
  pfUI:UpdateConfig("unitframes", "raid",        "debuffs",          "off")
  pfUI:UpdateConfig("unitframes", "raid",        "debuffsize",       "16")
  pfUI:UpdateConfig("unitframes", "raid",        "buff_indicator",   "1")
  pfUI:UpdateConfig("unitframes", "raid",        "debuff_indicator", "2")
  pfUI:UpdateConfig("unitframes", "raid",        "faderange",        "1")
  pfUI:UpdateConfig("unitframes", "raid",        "glowcombat",       "0")
  pfUI:UpdateConfig("unitframes", "raid",        "txthpleft",        "name")
  pfUI:UpdateConfig("unitframes", "raid",        "txthpright",       "healthmiss")
  pfUI:UpdateConfig("unitframes", "raid",        "overhealperc",     "10")
  pfUI:UpdateConfig("unitframes", "raid",        "raidlayout",       "8x5")
  pfUI:UpdateConfig("unitframes", "raid",        "raidpadding",      "3")
  pfUI:UpdateConfig("unitframes", "raid",        "raidfill",         "VERTICAL")
  pfUI:UpdateConfig("unitframes", "raid",        "raidgrouplabel",   "0")
  pfUI:UpdateConfig("unitframes", "raid",        "grouplabelxoff",   "0")
  pfUI:UpdateConfig("unitframes", "raid",        "grouplabelyoff",   "8")
  pfUI:UpdateConfig("unitframes", "raid",        "squareaggro",      "1")
  pfUI:UpdateConfig("unitframes", "raid",        "squaresize",       "6")

  pfUI:UpdateConfig("unitframes", "ttarget",     "width",            "100")
  pfUI:UpdateConfig("unitframes", "ttarget",     "height",           "17")
  pfUI:UpdateConfig("unitframes", "ttarget",     "pheight",          "3")
  pfUI:UpdateConfig("unitframes", "ttarget",     "buffs",            "off")
  pfUI:UpdateConfig("unitframes", "ttarget",     "buffsize",         "16")
  pfUI:UpdateConfig("unitframes", "ttarget",     "debuffs",          "off")
  pfUI:UpdateConfig("unitframes", "ttarget",     "debuffsize",       "16")
  pfUI:UpdateConfig("unitframes", "ttarget",     "txthpleft",        "none")
  pfUI:UpdateConfig("unitframes", "ttarget",     "txthpcenter",      "name")
  pfUI:UpdateConfig("unitframes", "ttarget",     "txthpright",       "none")
  pfUI:UpdateConfig("unitframes", "ttarget",     "overhealperc",     "10")

  pfUI:UpdateConfig("unitframes", "tttarget",    "visible",          "0")
  pfUI:UpdateConfig("unitframes", "tttarget",    "width",            "100")
  pfUI:UpdateConfig("unitframes", "tttarget",    "height",           "17")
  pfUI:UpdateConfig("unitframes", "tttarget",    "pheight",          "3")
  pfUI:UpdateConfig("unitframes", "tttarget",    "buffs",            "off")
  pfUI:UpdateConfig("unitframes", "tttarget",    "buffsize",         "16")
  pfUI:UpdateConfig("unitframes", "tttarget",    "debuffs",          "off")
  pfUI:UpdateConfig("unitframes", "tttarget",    "debuffsize",       "16")
  pfUI:UpdateConfig("unitframes", "tttarget",    "txthpleft",        "none")
  pfUI:UpdateConfig("unitframes", "tttarget",    "txthpcenter",      "name")
  pfUI:UpdateConfig("unitframes", "tttarget",    "txthpright",       "none")
  pfUI:UpdateConfig("unitframes", "tttarget",    "overhealperc",     "10")

  pfUI:UpdateConfig("unitframes", "pet",         "happinessicon",    "2")
  pfUI:UpdateConfig("unitframes", "pet",         "happinesssize",    "12")
  pfUI:UpdateConfig("unitframes", "pet",         "width",            "100")
  pfUI:UpdateConfig("unitframes", "pet",         "height",           "14")
  pfUI:UpdateConfig("unitframes", "pet",         "pheight",          "4")
  pfUI:UpdateConfig("unitframes", "pet",         "buffsize",         "12")
  pfUI:UpdateConfig("unitframes", "pet",         "debuffsize",       "12")
  pfUI:UpdateConfig("unitframes", "pet",         "txthpleft",        "none")
  pfUI:UpdateConfig("unitframes", "pet",         "txthpcenter",      "name")
  pfUI:UpdateConfig("unitframes", "pet",         "txthpright",       "none")

  pfUI:UpdateConfig("unitframes", "ptarget",     "visible",          "0")
  pfUI:UpdateConfig("unitframes", "ptarget",     "width",            "100")
  pfUI:UpdateConfig("unitframes", "ptarget",     "height",           "4")
  pfUI:UpdateConfig("unitframes", "ptarget",     "pheight",          "-1")
  pfUI:UpdateConfig("unitframes", "ptarget",     "buffs",            "off")
  pfUI:UpdateConfig("unitframes", "ptarget",     "buffsize",         "16")
  pfUI:UpdateConfig("unitframes", "ptarget",     "debuffs",          "off")
  pfUI:UpdateConfig("unitframes", "ptarget",     "debuffsize",       "16")
  pfUI:UpdateConfig("unitframes", "ptarget",     "txthpleft",        "none")
  pfUI:UpdateConfig("unitframes", "ptarget",     "txthpcenter",      "name")
  pfUI:UpdateConfig("unitframes", "ptarget",     "txthpright",       "none")
  pfUI:UpdateConfig("unitframes", "ptarget",     "overhealperc",     "10")

  local ufs = { "player", "target", "focus", "focustarget", "group", "grouptarget", "grouppet", "raid", "ttarget", "pet", "ptarget", "fallback", "tttarget" }
  for _, unit in pairs(ufs) do
    pfUI:UpdateConfig("unitframes", unit,      "visible",          "1")
    pfUI:UpdateConfig("unitframes", unit,      "showPVP",          "0")
    pfUI:UpdateConfig("unitframes", unit,      "pvpiconsize",      "16" )
    pfUI:UpdateConfig("unitframes", unit,      "pvpiconalign",     "CENTER")
    pfUI:UpdateConfig("unitframes", unit,      "pvpiconoffx",      "0")
    pfUI:UpdateConfig("unitframes", unit,      "pvpiconoffy",      "0")
    pfUI:UpdateConfig("unitframes", unit,      "raidicon",         "1")
    pfUI:UpdateConfig("unitframes", unit,      "raidiconalign",    "CENTER")
    pfUI:UpdateConfig("unitframes", unit,      "raidiconoffx",     "0")
    pfUI:UpdateConfig("unitframes", unit,      "raidiconoffy",     "20")
    pfUI:UpdateConfig("unitframes", unit,      "leadericon",       "1")
    pfUI:UpdateConfig("unitframes", unit,      "looticon",         "1")
    pfUI:UpdateConfig("unitframes", unit,      "raidiconsize",     "24")
    pfUI:UpdateConfig("unitframes", unit,      "portrait",         "bar")
    pfUI:UpdateConfig("unitframes", unit,      "bartexture",       pfUI_DIR .. "img\\bar")
    pfUI:UpdateConfig("unitframes", unit,      "pbartexture",       pfUI_DIR .. "img\\bar")
    pfUI:UpdateConfig("unitframes", unit,      "width",            "200")
    pfUI:UpdateConfig("unitframes", unit,      "height",           "46")
    pfUI:UpdateConfig("unitframes", unit,      "pheight",          "10")
    pfUI:UpdateConfig("unitframes", unit,      "pwidth",           "-1")
    pfUI:UpdateConfig("unitframes", unit,      "poffx",           "0")
    pfUI:UpdateConfig("unitframes", unit,      "poffy",           "0")
    pfUI:UpdateConfig("unitframes", unit,      "portraitheight",   "-1")
    pfUI:UpdateConfig("unitframes", unit,      "portraitwidth",    "-1")
    pfUI:UpdateConfig("unitframes", unit,      "panchor",          "TOP")
    pfUI:UpdateConfig("unitframes", unit,      "pspace",           "-3")
    pfUI:UpdateConfig("unitframes", unit,      "cooldown_text",    "1")
    pfUI:UpdateConfig("unitframes", unit,      "cooldown_anim",    "0")
    pfUI:UpdateConfig("unitframes", unit,      "cooldown_reverse", "1")
    pfUI:UpdateConfig("unitframes", unit,      "buffs",            "TOPLEFT")
    pfUI:UpdateConfig("unitframes", unit,      "buffsize",         "20")
    pfUI:UpdateConfig("unitframes", unit,      "bufflimit",        "32")
    pfUI:UpdateConfig("unitframes", unit,      "buffperrow",       "8")
    pfUI:UpdateConfig("unitframes", unit,      "debuffs",          "TOPLEFT")
    pfUI:UpdateConfig("unitframes", unit,      "debuffsize",       "20")
    pfUI:UpdateConfig("unitframes", unit,      "debufflimit",      "32")
    pfUI:UpdateConfig("unitframes", unit,      "debuffperrow",     "8")
    pfUI:UpdateConfig("unitframes", unit,      "selfdebuff",       "0")
    pfUI:UpdateConfig("unitframes", unit,      "invert_healthbar", "0")
    pfUI:UpdateConfig("unitframes", unit,      "verticalbar",      "0")
    pfUI:UpdateConfig("unitframes", unit,      "buff_indicator",   "0")
    pfUI:UpdateConfig("unitframes", unit,      "debuff_indicator", "0")
    pfUI:UpdateConfig("unitframes", unit,      "custom_indicator", "")

    pfUI:UpdateConfig("unitframes", unit,      "debuff_ind_pos",   "CENTER")
    pfUI:UpdateConfig("unitframes", unit,      "debuff_ind_size",  ".65")
    pfUI:UpdateConfig("unitframes", unit,      "debuff_ind_class", "1")

    pfUI:UpdateConfig("unitframes", unit,      "show_buffs",       "1")
    pfUI:UpdateConfig("unitframes", unit,      "show_hots",        "0")
    pfUI:UpdateConfig("unitframes", unit,      "all_hots",         "0")
    pfUI:UpdateConfig("unitframes", unit,      "show_procs",       "0")
    pfUI:UpdateConfig("unitframes", unit,      "show_totems",      "0")
    pfUI:UpdateConfig("unitframes", unit,      "all_procs",        "0")
    pfUI:UpdateConfig("unitframes", unit,      "indicator_time",   "1")
    pfUI:UpdateConfig("unitframes", unit,      "indicator_stacks", "1")
    pfUI:UpdateConfig("unitframes", unit,      "indicator_size",   "10")
    pfUI:UpdateConfig("unitframes", unit,      "indicator_spacing","1")
    pfUI:UpdateConfig("unitframes", unit,      "indicator_pos",    "TOPLEFT")

    pfUI:UpdateConfig("unitframes", unit,      "clickcast",        "0")
    pfUI:UpdateConfig("unitframes", unit,      "faderange",        "0")
    pfUI:UpdateConfig("unitframes", unit,      "alpha_visible",    "1")
    pfUI:UpdateConfig("unitframes", unit,      "alpha_outrange",   ".50")
    pfUI:UpdateConfig("unitframes", unit,      "alpha_offline",    ".25")
    pfUI:UpdateConfig("unitframes", unit,      "squareaggro",      "0")
    pfUI:UpdateConfig("unitframes", unit,      "squarecombat",     "0")
    pfUI:UpdateConfig("unitframes", unit,      "squaresize",       "8")
    pfUI:UpdateConfig("unitframes", unit,      "squarepos",        "TOPLEFT")

    pfUI:UpdateConfig("unitframes", unit,      "glowaggro",        "1")
    pfUI:UpdateConfig("unitframes", unit,      "glowcombat",       "1")
    pfUI:UpdateConfig("unitframes", unit,      "showtooltip",      "1")
    pfUI:UpdateConfig("unitframes", unit,      "healthcolor",      "1")
    pfUI:UpdateConfig("unitframes", unit,      "powercolor",       "1")
    pfUI:UpdateConfig("unitframes", unit,      "levelcolor",       "1")
    pfUI:UpdateConfig("unitframes", unit,      "classcolor",       "1")
    pfUI:UpdateConfig("unitframes", unit,      "txthpleft",        "unit")
    pfUI:UpdateConfig("unitframes", unit,      "txthpleftoffx",    "0")
    pfUI:UpdateConfig("unitframes", unit,      "txthpleftoffy",    "0")
    pfUI:UpdateConfig("unitframes", unit,      "txthpcenter",      "none")
    pfUI:UpdateConfig("unitframes", unit,      "txthpcenteroffx",    "0")
    pfUI:UpdateConfig("unitframes", unit,      "txthpcenteroffy",    "0")
    pfUI:UpdateConfig("unitframes", unit,      "txthpright",       "healthdyn")
    pfUI:UpdateConfig("unitframes", unit,      "txthprightoffx",    "0")
    pfUI:UpdateConfig("unitframes", unit,      "txthprightoffy",    "0")
    pfUI:UpdateConfig("unitframes", unit,      "txtpowerleft",     "none")
    pfUI:UpdateConfig("unitframes", unit,      "txtpowerleftoffx",    "0")
    pfUI:UpdateConfig("unitframes", unit,      "txtpowerleftoffy",    "0")
    pfUI:UpdateConfig("unitframes", unit,      "txtpowercenter",   "none")
    pfUI:UpdateConfig("unitframes", unit,      "txtpowercenteroffx",    "0")
    pfUI:UpdateConfig("unitframes", unit,      "txtpowercenteroffy",    "0")
    pfUI:UpdateConfig("unitframes", unit,      "txtpowerright",    "none")
    pfUI:UpdateConfig("unitframes", unit,      "txtpowerrightoffx",    "0")
    pfUI:UpdateConfig("unitframes", unit,      "txtpowerrightoffy",    "0")
    pfUI:UpdateConfig("unitframes", unit,      "hitindicator",     "0")
    pfUI:UpdateConfig("unitframes", unit,      "hitindicatorsize", "15")
    pfUI:UpdateConfig("unitframes", unit,      "hitindicatorfont", pfUI_DIR .. "fonts\\Continuum.ttf")
    pfUI:UpdateConfig("unitframes", unit,      "defcolor",         "1")
    pfUI:UpdateConfig("unitframes", unit,      "custom",           "0")
    pfUI:UpdateConfig("unitframes", unit,      "customfullhp",     "0")
    pfUI:UpdateConfig("unitframes", unit,      "customfade",       "0")
    pfUI:UpdateConfig("unitframes", unit,      "customcolor",      ".2,.2,.2,1")
    pfUI:UpdateConfig("unitframes", unit,      "custombg",         "0")
    pfUI:UpdateConfig("unitframes", unit,      "custombgcolor",    ".5,.2,.2,1")
    pfUI:UpdateConfig("unitframes", unit,      "custompbg",        "0")
    pfUI:UpdateConfig("unitframes", unit,      "custompbgcolor",   ".5,.2,.2,1")
    pfUI:UpdateConfig("unitframes", unit,      "manacolor",        ".5,.5,1,1")
    pfUI:UpdateConfig("unitframes", unit,      "energycolor",      "1,1,.5,1")
    pfUI:UpdateConfig("unitframes", unit,      "ragecolor",        "1,.5,.5,1")
    pfUI:UpdateConfig("unitframes", unit,      "focuscolor",       "1,1,.75,1")
    pfUI:UpdateConfig("unitframes", unit,      "healcolor",        "0,1,0,0.6")
    pfUI:UpdateConfig("unitframes", unit,      "overhealperc",     "20")
    pfUI:UpdateConfig("unitframes", unit,      "o_healtext",       "0")
    pfUI:UpdateConfig("unitframes", unit,      "o_healtextsize",   "10")
    pfUI:UpdateConfig("unitframes", unit,      "customfont",       "0")
    pfUI:UpdateConfig("unitframes", unit,      "customfont_name",  pfUI_DIR .. "fonts\\BigNoodleTitling.ttf")
    pfUI:UpdateConfig("unitframes", unit,      "customfont_size",  "12")
    pfUI:UpdateConfig("unitframes", unit,      "customfont_style", "OUTLINE")
    -- octo (unitframes-octo.lua): TPerl's ideas on pfUI's frames
    pfUI:UpdateConfig("unitframes", unit,      "o_skin",           "pfui")
    -- (6 Dec 2026) painted bar outlines and fills (unitframes-octo.lua UO.BarArt): off until picked
    pfUI:UpdateConfig("unitframes", unit,      "o_hpframe",        "none")
    pfUI:UpdateConfig("unitframes", unit,      "o_pwframe",        "none")
    pfUI:UpdateConfig("unitframes", unit,      "o_hpfill",         "none")
    pfUI:UpdateConfig("unitframes", unit,      "o_pwfill",         "none")
    for _, k in pairs({ "o_buffx", "o_buffy", "o_debuffx", "o_debuffy" }) do
      pfUI:UpdateConfig("unitframes", unit,    k,                  "0")
    end
    -- each text's own colour: "" = its own colours, "class", "custom" (o_tcc_)
    for _, pos in pairs({ "hpleft", "hpcenter", "hpright", "powerleft", "powercenter", "powerright" }) do
      pfUI:UpdateConfig("unitframes", unit,    "o_tc_" .. pos,     "")
      pfUI:UpdateConfig("unitframes", unit,    "o_tcc_" .. pos,    "1,1,1,1")
      -- (8 Nov 2026) each text's own font size: "0" = its bar's size
      pfUI:UpdateConfig("unitframes", unit,    "txt" .. pos .. "size", "0")
    end
    -- each bar's text size: "0" = the frame's font size
    pfUI:UpdateConfig("unitframes", unit,      "txthpsize",        "0")
    pfUI:UpdateConfig("unitframes", unit,      "txtpowersize",     "0")
    pfUI:UpdateConfig("unitframes", unit,      "o_grad",           "none")
    pfUI:UpdateConfig("unitframes", unit,      "o_gradstart",      ".1,.1,.1,.8")
    pfUI:UpdateConfig("unitframes", unit,      "o_gradend",        ".3,.3,.3,.8")
    pfUI:UpdateConfig("unitframes", unit,      "o_fade",           "0")
    pfUI:UpdateConfig("unitframes", unit,      "o_fadetime",       ".6")
    pfUI:UpdateConfig("unitframes", unit,      "o_fadecolor",      "1,.9,.6,.7")
    pfUI:UpdateConfig("unitframes", unit,      "o_flash",          "0")
    pfUI:UpdateConfig("unitframes", unit,      "o_debuffhl",       "none")
    pfUI:UpdateConfig("unitframes", unit,      "o_curable",        "1")
    pfUI:UpdateConfig("unitframes", unit,      "o_selhl",          (unit == "group" or unit == "raid") and "1" or "0")
    pfUI:UpdateConfig("unitframes", unit,      "o_classicon",      "none")
    pfUI:UpdateConfig("unitframes", unit,      "o_classsize",      "14")
    pfUI:UpdateConfig("unitframes", unit,      "o_classport",      "0")
    pfUI:UpdateConfig("unitframes", unit,      "o_elite",          (unit == "target" or unit == "focus") and "graphic" or "none")
    pfUI:UpdateConfig("unitframes", unit,      "o_elitepos",       "TOPRIGHT")
    pfUI:UpdateConfig("unitframes", unit,      "o_crest",          "")
    pfUI:UpdateConfig("unitframes", unit,      "o_dragon",         "overlay")
    pfUI:UpdateConfig("unitframes", unit,      "o_dragonsize",     "1")
    pfUI:UpdateConfig("unitframes", unit,      "o_dragoncol",      "")
    pfUI:UpdateConfig("unitframes", unit,      "o_border",         "")
    -- (6 Dec 2026, user: "a flip option so the frame can be on the left or right mirroring the other side") per frame
    pfUI:UpdateConfig("unitframes", unit,      "o_borderflip",     "0")
    -- (10 Dec 2026) clean looks (unitframes-clean.lua): "" = pfUI's own frame; o_port2d = this frame's portrait flat
    pfUI:UpdateConfig("unitframes", unit,      "o_clean",          "")
    pfUI:UpdateConfig("unitframes", unit,      "o_port2d",         "0")
    pfUI:UpdateConfig("unitframes", unit,      "o_status",         "1")
    -- (3 Dec 2026, DaddyT) buff filter: none | white (only these) | black (all but these); names by # or comma
    -- (3 Dec 2026, DaddyT) mouseover highlight: none | line | thick | wash | both
    pfUI:UpdateConfig("unitframes", unit,      "o_hover",          "none")
    pfUI:UpdateConfig("unitframes", unit,      "o_hovercolor",     "1,.65,.25,1")
    pfUI:UpdateConfig("unitframes", unit,      "o_bufflist",       "none")
    pfUI:UpdateConfig("unitframes", unit,      "o_buffwhite",      "")
    pfUI:UpdateConfig("unitframes", unit,      "o_buffblack",      "")
    pfUI:UpdateConfig("unitframes", unit,      "o_threatpct",      "0")
    pfUI:UpdateConfig("unitframes", unit,      "o_purge",        (unit == "target" or unit == "focus") and "1" or "0")
    -- (1 Nov 2026, user: "cast bars show on raid frames of our members")
    pfUI:UpdateConfig("unitframes", unit,      "o_cast",           (unit == "group" or unit == "raid") and "1" or "0")
    -- (9 Nov 2026, unitframes-blizz.lua) Blizzard's round portrait + ring, and the stance icon
    pfUI:UpdateConfig("unitframes", unit,      "o_bz",             "0")
    pfUI:UpdateConfig("unitframes", unit,      "o_bzsize",         "64")
    pfUI:UpdateConfig("unitframes", unit,      "o_bzlevel",        "1")
    pfUI:UpdateConfig("unitframes", unit,      "o_stance",         (unit == "target" or unit == "focus") and "1" or "0")
    pfUI:UpdateConfig("unitframes", unit,      "o_stancesize",     "0")
    pfUI:UpdateConfig("unitframes", unit,      "o_stancepos",      "auto")
  end
  pfUI:UpdateConfig("unitframes", "player",      "o_flashexpire",    "0")
  -- (13 Dec 2026, JCriterio: "our own character unitframe fade out of combat ... as a separate toggle from any
  -- global fade") the player frame alone fades out of combat; api/unitframes.lua RefreshUnitState
  pfUI:UpdateConfig("unitframes", "player",      "o_oocfade",        "0")
  pfUI:UpdateConfig("unitframes", "player",      "o_oocalpha",       ".2")
  pfUI:UpdateConfig("unitframes", "player",      "o_oockeep",        "1")
  -- (22 Dec 2026, "Pet happiness sign on unit frame is now gone out of nowhere since latest update") this was "1" for
  -- everybody and did nothing until 1.4.76 repaired it: from then on a happy pet had no sign. Off now, and set to off
  -- once where the old "1" was saved.
  pfUI:UpdateConfig("unitframes", "pet",         "o_happysad",       "0")
  if pfUI_config.unitframes.pet.o_happyonce ~= "1" then
    pfUI_config.unitframes.pet.o_happysad = "0"
    pfUI_config.unitframes.pet.o_happyonce = "1"
  end
  pfUI:UpdateConfig("unitframes", "pet",         "o_happyflash",     "0")
  pfUI:UpdateConfig("unitframes", nil,           "o_targetsound",    "0")

  pfUI:UpdateConfig("bars",       "bar1",        "pageable",         "1")
  pfUI:UpdateConfig("bars",       "bar2",        "pageable",         "1")

  pfUI:UpdateConfig("bars",       "bar1",        "enable",           "1")
  pfUI:UpdateConfig("bars",       "bar3",        "enable",           "1")
  pfUI:UpdateConfig("bars",       "bar4",        "enable",           "1")
  pfUI:UpdateConfig("bars",       "bar5",        "enable",           "1")
  pfUI:UpdateConfig("bars",       "bar6",        "enable",           "1")
  pfUI:UpdateConfig("bars",       "bar11",       "enable",           "1")
  pfUI:UpdateConfig("bars",       "bar12",       "enable",           "1")

  pfUI:UpdateConfig("bars",       "bar3",        "formfactor",       "6 x 2")
  pfUI:UpdateConfig("bars",       "bar5",        "formfactor",       "6 x 2")
  pfUI:UpdateConfig("bars",       "bar4",        "formfactor",       "1 x 12")
  pfUI:UpdateConfig("bars",       "bar11",       "formfactor",       "10 x 1")
  pfUI:UpdateConfig("bars",       "bar12",       "formfactor",       "10 x 1")

  pfUI:UpdateConfig("bars",       "bar11",       "icon_size",        "18")
  pfUI:UpdateConfig("bars",       "bar12",       "icon_size",        "18")

  for i=1,12 do
    pfUI:UpdateConfig("bars",     "bar"..i,      "enable",           "0")
    pfUI:UpdateConfig("bars",     "bar"..i,      "pageable",         "0")
    pfUI:UpdateConfig("bars",     "bar"..i,      "icon_size",        "20")
    pfUI:UpdateConfig("bars",     "bar"..i,      "spacing",          "1")
    pfUI:UpdateConfig("bars",     "bar"..i,      "formfactor",       "12 x 1")
    pfUI:UpdateConfig("bars",     "bar"..i,      "background",       "1")
    pfUI:UpdateConfig("bars",     "bar"..i,      "showempty",        "1")
    pfUI:UpdateConfig("bars",     "bar"..i,      "showmacro",        "1")
    pfUI:UpdateConfig("bars",     "bar"..i,      "showkeybind",      "1")
    pfUI:UpdateConfig("bars",     "bar"..i,      "showcount",        "1")
    pfUI:UpdateConfig("bars",     "bar"..i,      "autohide",         "0")
    pfUI:UpdateConfig("bars",     "bar"..i,      "hide_time",        "3")
    pfUI:UpdateConfig("bars",     "bar"..i,      "hide_combat",      "1")
    -- octo (actionbar-octo.lua): scale, opacity, fade-to, visibility rules
    pfUI:UpdateConfig("bars",     "bar"..i,      "scale",            "1")
    pfUI:UpdateConfig("bars",     "bar"..i,      "alpha",            "1")
    pfUI:UpdateConfig("bars",     "bar"..i,      "fadeto",           "0")
    pfUI:UpdateConfig("bars",     "bar"..i,      "vis_combat",       "any")
    pfUI:UpdateConfig("bars",     "bar"..i,      "vis_pet",          "any")
    pfUI:UpdateConfig("bars",     "bar"..i,      "vis_target",       "any")
    pfUI:UpdateConfig("bars",     "bar"..i,      "vis_stealth",      "any")
    if i ~= 11 and i ~= 12 then
      pfUI:UpdateConfig("bars",     "bar"..i,      "buttons",           "12")
    end
  end

  pfUI:UpdateConfig("bars",       nil,           "skin",             "pfui")
  pfUI:UpdateConfig("bars",       nil,           "zoom",             ".08")
  -- octo (actionbar-octo.lua): hover / press looks, proc glows, cooldown
  -- swipe, empty slot fill, equipped border
  pfUI:UpdateConfig("bars",       nil,           "hover_style",      "pfui")
  pfUI:UpdateConfig("bars",       nil,           "hover_color",      "1,1,1,.8")
  pfUI:UpdateConfig("bars",       nil,           "hover_color_class","0")
  pfUI:UpdateConfig("bars",       nil,           "hover_size",       "1")
  pfUI:UpdateConfig("bars",       nil,           "press_style",      "pfui")
  pfUI:UpdateConfig("bars",       nil,           "press_color",      "1,.82,0,.9")
  pfUI:UpdateConfig("bars",       nil,           "press_color_class","0")
  pfUI:UpdateConfig("bars",       nil,           "press_size",       "2")
  pfUI:UpdateConfig("bars",       nil,           "glow_style",       "ants")
  pfUI:UpdateConfig("bars",       nil,           "glow_color",       "1,.82,0,1")
  pfUI:UpdateConfig("bars",       nil,           "glow_color_class", "0")
  pfUI:UpdateConfig("bars",       nil,           "glow_lines",       "8")
  pfUI:UpdateConfig("bars",       nil,           "glow_thick",       "2")
  pfUI:UpdateConfig("bars",       nil,           "glow_speed",       "4")
  pfUI:UpdateConfig("bars",       nil,           "glow_reactive",    "1")
  pfUI:UpdateConfig("bars",       nil,           "glow_procs",       "1")
  pfUI:UpdateConfig("bars",       nil,           "glow_names",       "")
  pfUI:UpdateConfig("meters",     nil,           "refreshrate",      "0.3")
  pfUI:UpdateConfig("bars",       nil,           "glow_burst",       "1")
  pfUI:UpdateConfig("bars",       nil,           "cd_style",         "clock")
  pfUI:UpdateConfig("bars",       nil,           "cd_color",         "0,0,0,.65")
  pfUI:UpdateConfig("bars",       nil,           "cd_color_class",   "0")
  pfUI:UpdateConfig("bars",       nil,           "cd_edge",          "1")
  pfUI:UpdateConfig("bars",       nil,           "cd_edgecolor",     "1,.9,.5,1")
  pfUI:UpdateConfig("bars",       nil,           "cd_edgecolor_class","0")
  pfUI:UpdateConfig("bars",       nil,           "slot_style",       "pfui")
  pfUI:UpdateConfig("bars",       nil,           "slot_color",       ".1,.1,.1,.6")
  pfUI:UpdateConfig("bars",       nil,           "slot_color_class", "0")
  -- each skin part's colour / size ("" = the skin's own; actionbar-octo.lua AB.PARTS)
  for _, part in pairs({ "edge", "line2", "outer", "gloss", "shade", "frame" }) do
    pfUI:UpdateConfig("bars",     nil,           "skin_" .. part,    "")
    pfUI:UpdateConfig("bars",     nil,           "skin_" .. part .. "_class", "0")
  end
  pfUI:UpdateConfig("bars",       nil,           "skin_edgesize",    "")
  pfUI:UpdateConfig("bars",       nil,           "skin_outersize",   "")
  pfUI:UpdateConfig("bars",       nil,           "bar_bg",           "")
  pfUI:UpdateConfig("bars",       nil,           "eq_style",         "fill")
  pfUI:UpdateConfig("bars",       nil,           "eq_size",          "2")
  pfUI:UpdateConfig("bars",       nil,           "keydown",          "0")
  pfUI:UpdateConfig("bars",       nil,           "altself",          "0")
  pfUI:UpdateConfig("bars",       nil,           "rightself",        "0")
  pfUI:UpdateConfig("bars",       nil,           "animation",        "zoomfade")
  pfUI:UpdateConfig("bars",       nil,           "animmode",         "keypress")
  pfUI:UpdateConfig("bars",       nil,           "animalways",       "0")
  pfUI:UpdateConfig("bars",       nil,           "macroscan",        "1")
  pfUI:UpdateConfig("bars",       nil,           "reagents",         "1")
  pfUI:UpdateConfig("bars",       nil,           "hunterbar",        "0")
  pfUI:UpdateConfig("bars",       nil,           "pagemasteralt",    "0")
  pfUI:UpdateConfig("bars",       nil,           "pagemastershift",  "0")
  pfUI:UpdateConfig("bars",       nil,           "pagemasterctrl",   "0")
  pfUI:UpdateConfig("bars",       nil,           "druidstealth",     "0")
  pfUI:UpdateConfig("bars",       nil,           "showcastable",     "1")
  pfUI:UpdateConfig("bars",       nil,           "glowrange",        "1")
  pfUI:UpdateConfig("bars",       nil,           "rangecolor",       "1,0.1,0.1,1")
  pfUI:UpdateConfig("bars",       nil,           "showoom",          "1")
  pfUI:UpdateConfig("bars",       nil,           "oomcolor",         ".2,.2,1,1")
  pfUI:UpdateConfig("bars",       nil,           "showna",           "1")
  pfUI:UpdateConfig("bars",       nil,           "nacolor",          ".3,.3,.3,1")
  pfUI:UpdateConfig("bars",       nil,           "showequipped",     "1")
  pfUI:UpdateConfig("bars",       nil,           "eqcolor",          ".2,.8,.2,.2")
  pfUI:UpdateConfig("bars",       nil,           "shiftdrag",        "1")

  pfUI:UpdateConfig("bars",       nil,           "font",             pfUI_DIR .. "fonts\\BigNoodleTitling.ttf")
  pfUI:UpdateConfig("bars",       nil,           "font_offset",      "0")
  pfUI:UpdateConfig("bars",       nil,           "macro_size",       "9")
  pfUI:UpdateConfig("bars",       nil,           "macro_color",      "1,1,1,1")
  pfUI:UpdateConfig("bars",       nil,           "count_size",       "11")
  pfUI:UpdateConfig("bars",       nil,           "count_color",      ".2,1,.8,1")
  pfUI:UpdateConfig("bars",       nil,           "bind_size",        "8")
  pfUI:UpdateConfig("bars",       nil,           "bind_color",       "1,1,0,1")
  pfUI:UpdateConfig("bars",       nil,           "cd_size",          "12")

  pfUI:UpdateConfig("bars",       "gryphons",    "texture",          "None")
  pfUI:UpdateConfig("bars",       "gryphons",    "color",            ".6,.6,.6,1")
  pfUI:UpdateConfig("bars",       "gryphons",    "size",             "64")
  pfUI:UpdateConfig("bars",       "gryphons",    "anchor_left",      "pfActionBarLeft")
  pfUI:UpdateConfig("bars",       "gryphons",    "anchor_right",     "pfActionBarRight")
  pfUI:UpdateConfig("bars",       "gryphons",    "offset_h",         "-48")
  pfUI:UpdateConfig("bars",       "gryphons",    "offset_v",         "-4")
  pfUI:UpdateConfig("bars",       "gryphons",    "sides",            "both")
  pfUI:UpdateConfig("bars",       "gryphons",    "mirror",           "0")

  pfUI:UpdateConfig("totems",     nil,           "direction",        "HORIZONTAL")
  pfUI:UpdateConfig("totems",     nil,           "iconsize",         "26")
  pfUI:UpdateConfig("totems",     nil,           "spacing",          "3")
  pfUI:UpdateConfig("totems",     nil,           "showbg",           "0")

  pfUI:UpdateConfig("panel",      nil,           "use_unitfonts",    "0")
  pfUI:UpdateConfig("panel",      nil,           "hide_leftchat",    "0")
  pfUI:UpdateConfig("panel",      nil,           "hide_rightchat",   "0")
  pfUI:UpdateConfig("panel",      nil,           "arrow",            "1")
  pfUI:UpdateConfig("panel",      nil,           "arrowwins",        "m1,m2")
  pfUI:UpdateConfig("panel",      nil,           "arrowmode",        "chat")
  pfUI:UpdateConfig("panel",      nil,           "arrowside",        "right")
  pfUI:UpdateConfig("meters",     nil,           "threatsolo",       "1")
  pfUI:UpdateConfigOptIn("meters", nil,          "threatassist",     "1", "0")
  pfUI:UpdateConfig("panel",      nil,           "arrowopen",        "0")
  pfUI:UpdateConfig("panel",      nil,           "hide_minimap",     "0")
  pfUI:UpdateConfig("panel",      nil,           "hide_microbar",    "0")
  pfUI:UpdateConfig("panel",      nil,           "seconds",          "1")
  pfUI:UpdateConfig("panel",      "left",        "left",             "guild")
  pfUI:UpdateConfig("panel",      "left",        "center",           "durability")
  pfUI:UpdateConfig("panel",      "left",        "right",            "friends")
  pfUI:UpdateConfig("panel",      "right",       "left",             "fps")
  pfUI:UpdateConfig("panel",      "right",       "center",           "time")
  pfUI:UpdateConfig("panel",      "right",       "right",            "gold")
  pfUI:UpdateConfig("panel",      "left",        "pwidth",           "0")
  pfUI:UpdateConfig("panel",      "left",        "pheight",          "0")
  pfUI:UpdateConfig("panel",      "right",       "pwidth",           "0")
  pfUI:UpdateConfig("panel",      "right",       "pheight",          "0")
  pfUI:UpdateConfig("panel",      "other",       "minimap",          "zone")
  pfUI:UpdateConfig("panel",      "micro",       "enable",           "1")
  pfUI:UpdateConfig("panel",      "micro",       "style",            "game")   -- game | flat (small one-colour icons)
  pfUI:UpdateConfig("panel",      "micro",       "size",             "14")     -- flat: the icons, px
  pfUI:UpdateConfig("panel",      "micro",       "dura",             "1")      -- flat: your gear's durability beside them
  -- (17 Dec 2026, user: micro menu and bag bar "nowhere to be seen") pfUI shipped the micro menu off and kills
  -- MainMenuBar, which hides the game's bag buttons too. Both are on by default now, and switched on ONCE for
  -- existing installs (a fix, not a new feature); turning them off afterwards sticks.
  pfUI:UpdateConfig("panel",      "bagbar",      "enable",           "1")
  -- (17 Dec 2026) when the micro menu / bag bar show: always | mouseover | combat | nocombat | hidden
  -- ("always" is how they were, so no opt-in needed); fadeto = how faded a mouse-over bar is away from the mouse
  pfUI:UpdateConfig("panel",      "micro",       "vis",              "always")
  pfUI:UpdateConfig("panel",      "bagbar",      "vis",              "always")
  pfUI:UpdateConfig("panel",      "micro",       "fadeto",           "0")
  pfUI:UpdateConfig("panel",      "bagbar",      "fadeto",           "0")
  -- (28 Dec 2026, LockStar: "made Vertical instead of Horizontal ? or even 2 columns ... leave the Main Bag only") how many
  -- in a row (1 = one column; 8 / 6 = all in one row, as it was), which bags: all | keys (main bag + key ring) | main
  pfUI:UpdateConfig("panel",      "micro",       "perrow",           "8")
  pfUI:UpdateConfig("panel",      "bagbar",      "perrow",           "6")
  pfUI:UpdateConfig("panel",      "bagbar",      "bags",             "all")
  if pfUI_config.panel.micro.octoshown ~= "1" then
    pfUI_config.panel.micro.enable = "1"
    pfUI_config.panel.bagbar.enable = "1"
    pfUI_config.panel.micro.octoshown = "1"
  end
  pfUI:UpdateConfig("panel",      nil,           "fpscolors",        "1")
  -- the info strips' text (28 Nov 2026, chat-bar.lua CB.StripTextStyle; Chat & Panels > Panels): auto = the new chat's
  -- frame (pfUI's own on the old chat); size 0 = auto; colour "" = as pfUI draws it; case normal | upper
  pfUI:UpdateConfig("panel",      nil,           "otfont",           "auto")
  pfUI:UpdateConfig("panel",      nil,           "otsize",           "0")
  pfUI:UpdateConfig("panel",      nil,           "otedge",           "auto")
  pfUI:UpdateConfig("panel",      nil,           "otcolor",          "")
  pfUI:UpdateConfig("panel",      nil,           "otcase",           "normal")
  -- label / value colours ("" = as the text colour), glow on the words (0 | soft | strong, colour "" = the accent),
  -- dividers between the three slots
  pfUI:UpdateConfig("panel",      nil,           "otlabel",          "")
  pfUI:UpdateConfig("panel",      nil,           "otvalue",          "")
  pfUI:UpdateConfig("panel",      nil,           "otglow",           "0")
  pfUI:UpdateConfig("panel",      nil,           "otglowcolor",      "")
  pfUI:UpdateConfig("panel",      nil,           "otdivs",           "0")

  pfUI:UpdateConfig("panel",      "bag",         "ignorespecial",    "1")
  pfUI:UpdateConfig("panel",      "xp",          "xp_always",        "0")
  pfUI:UpdateConfig("panel",      "xp",          "xp_display",       "XPFLEX")
  pfUI:UpdateConfig("panel",      "xp",          "xp_timeout",       "5")
  pfUI:UpdateConfig("panel",      "xp",          "xp_width",         "5")
  pfUI:UpdateConfig("panel",      "xp",          "xp_height",        "5")
  pfUI:UpdateConfig("panel",      "xp",          "xp_mode",          "VERTICAL")
  pfUI:UpdateConfig("panel",      "xp",          "xp_anchor",        "pfChatLeft")
  pfUI:UpdateConfig("panel",      "xp",          "xp_position",      "RIGHT")
  pfUI:UpdateConfig("panel",      "xp",          "xp_text",          "0")
  pfUI:UpdateConfig("panel",      "xp",          "xp_text_off_y",    "0")
  pfUI:UpdateConfig("panel",      "xp",          "xp_text_mouse",    "0")
  pfUI:UpdateConfig("panel",      "xp",          "xp_color",         ".25,.25,1,1")
  pfUI:UpdateConfig("panel",      "xp",          "rest_color",       "1,.25,1,.5")
  pfUI:UpdateConfig("panel",      "xp",          "texture",          pfUI_DIR .. "img\\bar")

  pfUI:UpdateConfig("panel",      "xp",          "rep_always",       "0")
  pfUI:UpdateConfig("panel",      "xp",          "rep_display",      "REP")
  pfUI:UpdateConfig("panel",      "xp",          "rep_timeout",      "5")
  pfUI:UpdateConfig("panel",      "xp",          "rep_width",        "5")
  pfUI:UpdateConfig("panel",      "xp",          "rep_height",       "5")
  pfUI:UpdateConfig("panel",      "xp",          "rep_mode",         "VERTICAL")
  pfUI:UpdateConfig("panel",      "xp",          "rep_anchor",       "pfChatRight")
  pfUI:UpdateConfig("panel",      "xp",          "rep_position",     "LEFT")
  pfUI:UpdateConfig("panel",      "xp",          "rep_text",         "0")
  pfUI:UpdateConfig("panel",      "xp",          "rep_text_off_y",   "0")
  pfUI:UpdateConfig("panel",      "xp",          "rep_text_mouse",   "0")
  pfUI:UpdateConfig("panel",      "xp",          "dont_overlap",     "0")

  pfUI:UpdateConfig("castbar",    "player",      "hide_blizz",       "1")
  pfUI:UpdateConfig("castbar",    "player",      "hide_pfui",        "0")
  pfUI:UpdateConfig("castbar",    "player",      "width",            "-1")
  pfUI:UpdateConfig("castbar",    "player",      "height",           "-1")
  pfUI:UpdateConfig("castbar",    "player",      "showicon",         "0")
  pfUI:UpdateConfig("castbar",    "player",      "showname",         "1")
  pfUI:UpdateConfig("castbar",    "player",      "showtimer",        "1")
  pfUI:UpdateConfig("castbar",    "player",      "decimals",         "1")
  pfUI:UpdateConfig("castbar",    "player",      "txtleftoffx",      "0")
  pfUI:UpdateConfig("castbar",    "player",      "txtleftoffy",      "0")
  pfUI:UpdateConfig("castbar",    "player",      "showlag",          "0")
  pfUI:UpdateConfig("castbar",    "player",        "showpush",         "1")
  pfUI:UpdateConfig("castbar",    "player",      "showrank",         "0")
  pfUI:UpdateConfig("castbar",    "player",      "spellqueue",       "1") -- octo: nampower's queued spell
  pfUI:UpdateConfig("castbar",    "player",      "txtrightoffx",     "0")
  pfUI:UpdateConfig("castbar",    "player",      "txtrightoffy",     "0")
  pfUI:UpdateConfig("castbar",    "target",      "hide_pfui",        "0")
  pfUI:UpdateConfig("castbar",    "target",      "width",            "-1")
  pfUI:UpdateConfig("castbar",    "target",      "height",           "-1")
  pfUI:UpdateConfig("castbar",    "target",      "showicon",         "0")
  pfUI:UpdateConfig("castbar",    "target",      "showname",         "1")
  pfUI:UpdateConfig("castbar",    "target",      "showtimer",        "1")
  pfUI:UpdateConfig("castbar",    "target",      "decimals",         "1")
  pfUI:UpdateConfig("castbar",    "target",      "txtleftoffx",      "0")
  pfUI:UpdateConfig("castbar",    "target",      "txtleftoffy",      "0")
  pfUI:UpdateConfig("castbar",    "target",      "showlag",          "0")
  pfUI:UpdateConfig("castbar",    "target",        "showpush",         "1")
  pfUI:UpdateConfig("castbar",    "target",      "showrank",         "0")
  pfUI:UpdateConfig("castbar",    "target",      "txtrightoffx",     "0")
  pfUI:UpdateConfig("castbar",    "target",      "txtrightoffy",     "0")
  pfUI:UpdateConfig("castbar",    "focus",       "hide_pfui",        "0")
  pfUI:UpdateConfig("castbar",    "focus",       "width",            "-1")
  pfUI:UpdateConfig("castbar",    "focus",       "height",           "-1")
  pfUI:UpdateConfig("castbar",    "focus",       "showicon",         "0")
  pfUI:UpdateConfig("castbar",    "focus",       "showname",         "1")
  pfUI:UpdateConfig("castbar",    "focus",       "showtimer",        "1")
  pfUI:UpdateConfig("castbar",    "focus",       "decimals",         "1")
  pfUI:UpdateConfig("castbar",    "focus",       "txtleftoffx",      "0")
  pfUI:UpdateConfig("castbar",    "focus",       "txtleftoffy",      "0")
  pfUI:UpdateConfig("castbar",    "focus",       "showlag",          "0")
  pfUI:UpdateConfig("castbar",    "focus",         "showpush",         "1")
  pfUI:UpdateConfig("castbar",    "focus",       "showrank",         "0")
  pfUI:UpdateConfig("castbar",    "focus",       "txtrightoffx",     "0")
  pfUI:UpdateConfig("castbar",    "focus",       "txtrightoffy",     "0")
  pfUI:UpdateConfig("castbar",    nil,           "use_unitfonts",    "0")

  pfUI:UpdateConfig("tooltip",    nil,           "position",         "chat")
  pfUI:UpdateConfig("tooltip",    nil,           "combat",           "0") -- 0 | units | all: hidden in combat
  pfUI:UpdateConfig("tooltip",    nil,           "instant",          "0") -- 1 = no slow fade
  pfUI:UpdateConfig("tooltip",    nil,           "cursoralign",      "native")
  pfUI:UpdateConfig("tooltip",    nil,           "cursoroffset",     "20")
  pfUI:UpdateConfig("tooltip",    nil,           "extguild",         "1")
  pfUI:UpdateConfig("tooltip",    nil,           "itemid",           "0")
  pfUI:UpdateConfig("tooltip",    nil,           "auracaster",       "1")
  pfUI:UpdateConfig("tooltip",    nil,           "itemcount",        "1") -- octo: bags / bank / worn counts
  -- octo (17 Nov 2026, modules/tooltip-extras.lua): "1" always, "shift" with Shift held, "0" off
  pfUI:UpdateConfig("tooltip",    nil,           "x_ilvl",           "1")
  pfUI:UpdateConfig("tooltip",    nil,           "x_sources",        "1")
  pfUI:UpdateConfig("tooltip",    nil,           "x_disenchant",     "auto") -- auto = always for enchanters, Shift for others
  pfUI:UpdateConfig("tooltip",    nil,           "x_gather",         "1")
  pfUI:UpdateConfig("tooltip",    nil,           "x_skin",           "1")
  pfUI:UpdateConfig("tooltip",    nil,           "x_mobstats",       "1")
  pfUI:UpdateConfig("tooltip",    nil,           "x_resistform",     "both") -- raw | pct | both
  -- (27 Nov 2026, Lobo: "turn off like the resistance numbers but not the armor value") each mob line on its own
  pfUI:UpdateConfig("tooltip",    nil,           "x_mobhits",        "1")
  pfUI:UpdateConfig("tooltip",    nil,           "x_mobarmor",       "1")
  pfUI:UpdateConfig("tooltip",    nil,           "x_mobresist",      "1")
  pfUI:UpdateConfig("tooltip",    nil,           "x_srcrows",        "3")   -- drops listed before "N more - hold Shift"
  -- (4 Dec 2026, dennis: "certain tooltip elements go over the frame", user: "make tooltip a lot neater all in box
  -- give FULL options ... edit how each bit looks") modules/tooltip-extras.lua, the Tooltip page (tooltip-options.lua)
  pfUI:UpdateConfig("tooltip",    nil,           "x_fit",            "1")   -- the box grows so no line runs out of it
  pfUI:UpdateConfigOptIn("tooltip", nil,         "x_hitsform",       "short", "full") -- full | short | range | dps
  pfUI:UpdateConfigOptIn("tooltip", nil,         "x_armorform",      "short", "full") -- full | short | raw | pct
  pfUI:UpdateConfig("tooltip",    nil,           "x_skinform",       "full")  -- full | short
  pfUI:UpdateConfig("tooltip",    nil,           "x_gap",            "1")   -- a blank line above the extras
  pfUI:UpdateConfig("tooltip",    nil,           "x_chance",         "1")   -- drop chances coloured
  pfUI:UpdateConfig("tooltip",    nil,           "x_labelcolor",     ".55,.75,1,1")
  pfUI:UpdateConfig("tooltip",    nil,           "x_valuecolor",     "1,1,1,1")
  pfUI:UpdateConfig("tooltip",    nil,           "x_namecolor",      "1,1,1,1")
  pfUI:UpdateConfig("tooltip",    nil,           "x_notecolor",      ".55,.55,.55,1")
  -- the unit lines (modules/tooltip.lua)
  pfUI:UpdateConfig("tooltip",    nil,           "u_hpbar",          "1")
  pfUI:UpdateConfig("tooltip",    nil,           "u_hptext",         "1")
  pfUI:UpdateConfig("tooltip",    nil,           "u_classname",      "1")
  pfUI:UpdateConfig("tooltip",    nil,           "u_border",         "1")
  pfUI:UpdateConfig("tooltip",    nil,           "u_guild",          "1")
  pfUI:UpdateConfig("tooltip",    nil,           "u_target",         "1")   -- 1 name | prefix "Target: name" | 0
  pfUI:UpdateConfig("tooltip",    nil,           "u_pvptitle",       "1")
  pfUI:UpdateConfigOptIn("tooltip", nil,         "u_speed",          "1", "0")
  -- OctoLoot's item tooltip lines (octoloot.lua OL.Tooltip): "1" always, "shift" with Shift, "0" never
  pfUI:UpdateConfig("octoloot",   nil,           "tip",              "1")
  pfUI:UpdateConfig("octoloot",   nil,           "tipswap",          "1")
  pfUI:UpdateConfig("octoloot",   nil,           "tippages",         "1")
  pfUI:UpdateConfig("octoloot",   nil,           "tipreagent",       "1")
  pfUI:UpdateConfig("octoloot",   nil,           "tipmine",          "0")
  -- (16 Dec 2026, Discord: Atlas-CFM ticks finished quests) count a quest done when a later step of its chain is done or
  -- in your log; qdone = the ones found or marked by hand ("id,id,...", per character)
  pfUI:UpdateConfigOptIn("octoloot", nil,        "questinfer",       "1", "0")
  pfUI:UpdateConfig("octoloot",   nil,           "qdone",            "")
  pfUI:UpdateConfig("tooltip",    nil,           "alpha",            "0.8")
  pfUI:UpdateConfig("tooltip",    nil,           "alwaysperc",       "0")
  pfUI:UpdateConfig("tooltip",    "compare",     "basestats",        "1")
  pfUI:UpdateConfig("tooltip",    "compare",     "showalways",       "0")
  pfUI:UpdateConfig("tooltip",    "vendor",      "showalways",       "0")
  pfUI:UpdateConfig("tooltip",    "vendor",      "show",             "1")
  pfUI:UpdateConfig("tooltip",    "vendor",      "style",            "coins")
  pfUI:UpdateConfig("tooltip",    "vendor",      "label",            "0")
  pfUI:UpdateConfig("tooltip",    "vendor",      "coinsize",         "13")
  pfUI:UpdateConfig("tooltip",    "vendor",      "color",            "1,1,1,1")
  pfUI:UpdateConfig("tooltip",    "questitem",   "showquest",        "1")
  pfUI:UpdateConfig("tooltip",    "questitem",   "showcount",        "0")
  pfUI:UpdateConfig("tooltip",    "statusbar",   "texture",          pfUI_DIR .. "img\\bar")
  pfUI:UpdateConfig("tooltip",     nil,          "font_tooltip",     pfUI_DIR .. "fonts\\Myriad-Pro.ttf")
  pfUI:UpdateConfig("tooltip",     nil,          "font_tooltip_size", "12")

  pfUI:UpdateConfig("chat",       "text",        "input_width",      "0")
  pfUI:UpdateConfig("chat",       "text",        "input_height",     "0")
  pfUI:UpdateConfig("chat",       "text",        "outline",          "1")
  pfUI:UpdateConfig("chat",       "text",        "history",          "1")
  pfUI:UpdateConfig("chat",       "text",        "mouseover",        "0")
  pfUI:UpdateConfig("chat",       "text",        "bracket",          "[]")
  pfUI:UpdateConfig("chat",       "text",        "time",             "0")
  pfUI:UpdateConfig("chat",       "text",        "timeformat",       "%H:%M:%S")
  pfUI:UpdateConfig("chat",       "text",        "timebracket",      "[]")
  pfUI:UpdateConfig("chat",       "text",        "timecolor",        ".8,.8,.8,1")
  pfUI:UpdateConfig("chat",       "text",        "tintunknown",      "1")
  pfUI:UpdateConfig("chat",       "text",        "unknowncolor",     ".7,.7,.7,1")
  pfUI:UpdateConfig("chat",       "text",        "channelnumonly",   "1")
  pfUI:UpdateConfig("chat",       "text",        "playerlinks",      "1")
  pfUI:UpdateConfig("chat",       "text",        "detecturl",        "1")
  pfUI:UpdateConfig("chat",       "text",        "classcolor",       "1")
  pfUI:UpdateConfig("chat",       "text",        "whosearchunknown", "0")
  pfUI:UpdateConfig("chat",       "left",        "width",            "380")
  pfUI:UpdateConfig("chat",       "left",        "height",           "180")
  pfUI:UpdateConfig("chat",       "right",       "enable",           "0")
  pfUI:UpdateConfig("chat",       "right",       "width",            "380")
  pfUI:UpdateConfig("chat",       "right",       "height",           "180")
  pfUI:UpdateConfig("chat",       "global",      "tabdock",          "0")
  pfUI:UpdateConfig("chat",       "global",      "tabmouse",         "0")
  pfUI:UpdateConfig("chat",       "global",      "chatflash",        "1")
  pfUI:UpdateConfig("chat",       "global",      "maxlines",         "128")
  pfUI:UpdateConfig("chat",       "global",      "frameshadow",      "1")
  pfUI:UpdateConfig("chat",       "global",      "custombg",         "0")
  pfUI:UpdateConfig("chat",       "global",      "background",       ".2,.2,.2,.5")
  pfUI:UpdateConfig("chat",       "global",      "border",           ".4,.4,.4,.5")
  pfUI:UpdateConfig("chat",       "global",      "whispermod",       "1")
  pfUI:UpdateConfig("chat",       "global",      "whisper",          "1,.7,1,1")
  pfUI:UpdateConfig("chat",       "global",      "sticky",           "1")
  pfUI:UpdateConfig("chat",       "global",      "fadeout",          "0")
  pfUI:UpdateConfig("chat",       "global",      "fadetime",         "300")
  pfUI:UpdateConfig("chat",       "global",      "scrollspeed",      "1")
  pfUI:UpdateConfig("chat",       "bubbles",     "borders",          "1")
  -- octo chat-plus.lua (Prat's ideas): tags "Trade=T, World=W"; words / hide comma lists
  pfUI:UpdateConfig("chat",       "plus",        "tags",             "")
  pfUI:UpdateConfig("chat",       "plus",        "levels",           "0")
  pfUI:UpdateConfig("chat",       "plus",        "mention",          "1")
  pfUI:UpdateConfig("chat",       "plus",        "mentioncolor",     "1,.82,0,1")
  pfUI:UpdateConfig("chat",       "plus",        "mentionsound",     "none")
  pfUI:UpdateConfig("chat",       "plus",        "mentionpopup",     "0")
  pfUI:UpdateConfig("chat",       "plus",        "words",            "")
  pfUI:UpdateConfig("chat",       "plus",        "wordcolor",        "1,.5,.1,1")
  for _, k in pairs({ "whisper", "guild", "officer", "party", "raid", "bg", "say", "channel" }) do
    pfUI:UpdateConfig("chat",     "plus",        "sound_" .. k,      "none")
  end
  pfUI:UpdateConfig("chat",       "plus",        "throttle",         "0")
  pfUI:UpdateConfig("chat",       "plus",        "hide",             "")
  pfUI:UpdateConfig("chat",       "plus",        "wheeljump",        "1")
  pfUI:UpdateConfig("chat",       "plus",        "altinvite",        "1")
  pfUI:UpdateConfig("chat",       "plus",        "autoinvite",       "0")
  pfUI:UpdateConfig("chat",       "plus",        "inviteword",       "inv")
  pfUI:UpdateConfig("chat",       "plus",        "findlines",        "300")
  -- octo chat-whispers.lua: mode window | tab | off; combat pop | wait | fold
  pfUI:UpdateConfig("chat",       "whisper",     "mode",             "window")
  pfUI:UpdateConfig("chat",       "whisper",     "place",            "chat")   -- new chat: "chat" inside it | "float" a window of its own
  pfUI:UpdateConfig("chat",       "whisper",     "alsochat",         "1")
  pfUI:UpdateConfig("chat",       "whisper",     "sound",            "none")
  pfUI:UpdateConfig("chat",       "whisper",     "combat",           "fold")
  pfUI:UpdateConfig("chat",       "whisper",     "width",            "320")
  pfUI:UpdateConfig("chat",       "whisper",     "height",           "200")
  pfUI:UpdateConfig("chat",       "whisper",     "hubwidth",         "440")
  pfUI:UpdateConfig("chat",       "whisper",     "hubheight",        "230")
  pfUI:UpdateConfig("chat",       "whisper",     "tabwidth",         "120")
  pfUI:UpdateConfig("chat",       "whisper",     "fontsize",         "12")
  pfUI:UpdateConfig("chat",       "whisper",     "history",          "50")
  pfUI:UpdateConfig("chat",       "whisper",     "x",                "")
  pfUI:UpdateConfig("chat",       "whisper",     "y",                "")
  pfUI:UpdateConfig("chat",       "whisper",     "listhidden",       "0")      -- the side list folded away by its arrow
  pfUI:UpdateConfig("chat",       "whisper",     "channels",         "1")      -- the guild / raid / ... row in the window
  -- OLD CHAT or NEW STYLE (23 Nov 2026, modules/chat-bar.lua): "new" = a top bar on the left chat, whispers and channel
  -- history inside the chat
  pfUI:UpdateConfig("chat",       nil,           "style",            "old")
  pfUI:UpdateConfig("chat",       nil,           "barfolded",        "0")
  -- the NEW chat's design (28 Nov 2026, chat-bar.lua CB.DESIGNS): hd | glass | minimal | tabs | royal | classic; fade when
  -- idle is shared, the rest each design keeps for itself as "<design>_<key>": tint = bar colour, alpha / stripalpha =
  -- top bar / bottom strip opacity (0 = see-through), strip "1" = the strip in the design's colours, accent "" = the
  -- UI's accent, font default | friz | arial | morpheus, edge shadow | outline | none, icons on Chat / Whispers / History
  -- layout = where the buttons are (bar | folder | header | rail | dock); look = the frame used before layouts came
  -- (12 Dec 2026) the one idle fade: a whole chat panel together, off unless picked (modules\chat-bar.lua panelfade)
  pfUI:UpdateConfig("chat",       "panelfade",   "left",             "0")
  pfUI:UpdateConfig("chat",       "panelfade",   "right",            "0")
  pfUI:UpdateConfig("chat",       "panelfade",   "delay",            "10")
  pfUI:UpdateConfig("chat",       "panelfade",   "alpha",            "0")
  pfUI:UpdateConfig("chat",       "bar",         "layout",           "bar")
  pfUI:UpdateConfig("chat",       "bar",         "look",             "hd")
  pfUI:UpdateConfig("chat",       "bar",         "fade",             "0")
  pfUI:UpdateConfig("chat",       "bar",         "fadealpha",        "0")
  pfUI:UpdateConfig("chat",       "bar",         "fadedelay",        "4")
  pfUI:UpdateConfig("chat",       "bar",         "lstriptint",       "")       -- (29 Nov 2026) own colour of the left strip ("" = the frame's)
  pfUI:UpdateConfig("chat",       "bar",         "rstriptint",       "")       -- own colour of the right strip ("" = pfUI's)
  pfUI:UpdateConfig("chat",       "bar",         "rstripalpha",      "1")      -- the right strip's opacity
  -- each frame's own (icons: glyph = our sharp line icons | game = the game's pictures | 0 = none)
  for _, d in ipairs({
    --            tint                alpha  stripalpha strip  accent        font          size   edge       icons
    { "hd",      ".035,.035,.043",   "1",   "1",       "1",   "",           "fira",       "12",  "shadow",  "glyph" },
    { "glass",   ".55,.62,.75",      "1",   "1",       "1",   "",           "expressway", "12",  "shadow",  "glyph" },
    { "minimal", "0,0,0",            "0",   "0",       "1",   "",           "myriad",     "13",  "shadow",  "0" },
    { "tabs",    ".02,.02,.025",     "1",   "1",       "1",   "",           "ptsans",     "12",  "shadow",  "glyph" },
    { "royal",   ".07,.05,.03",      "1",   "1",       "1",   "1,.78,.3,1", "friz",       "11",  "shadow",  "game" },
    { "classic", ".03,.03,.04",      "1",   "1",       "0",   "",           "default",    "11",  "outline", "game" },
    { "neon",    ".02,.02,.04",      "1",   "1",       "1",   "0,.9,1,1",   "expressway", "12",  "shadow",  "glyph" },
    { "aurora",  ".05,.05,.09",      "1",   "1",       "1",   "",           "fira",       "12",  "shadow",  "glyph" },
    { "elevated", ".11,.11,.13",     "1",   "1",       "1",   "",           "roboto",     "11",  "shadow",  "glyph" },
    { "stone",   ".22,.19,.15",      "1",   "1",       "1",   "1,.82,.4,1", "friz",       "11",  "shadow",  "game" },
  }) do
    local keys = { "tint", "alpha", "stripalpha", "strip", "accent", "font", "fontsize", "edge", "icons" }
    for i, k in ipairs(keys) do pfUI:UpdateConfig("chat", "bar", d[1] .. "_" .. k, d[i + 1]) end
  end
  -- each layout's own: its frame ("" = look), text style (normal | upper | spaced), the small title (rail / dock)
  for _, d in ipairs({
    { "bar", "", "normal" }, { "folder", "", "upper" }, { "header", "", "spaced" }, { "rail", "", "upper" }, { "dock", "glass", "normal" },
    { "under", "", "upper" }, { "chips", "aurora", "normal" }, { "slim", "", "upper" }, { "sidebar", "", "normal" },
  }) do
    pfUI:UpdateConfig("chat", "bar", d[1] .. "_frame", d[2])
    pfUI:UpdateConfig("chat", "bar", d[1] .. "_case", d[3])
    pfUI:UpdateConfig("chat", "bar", d[1] .. "_title", "1")
  end
  pfUI:UpdateConfig("chat",       "bar",         "rail_side",        "right")
  -- alerts on buttons with something new (pulse | glow | shine | flash | none), their colour and speed, channels too;
  -- text glow (frame = as the frame does | off | lit | alerts | both)
  pfUI:UpdateConfig("chat",       "bar",         "alert",            "pulse")
  pfUI:UpdateConfig("chat",       "bar",         "alertcolor",       ".3,1,.4,1")
  pfUI:UpdateConfig("chat",       "bar",         "alertspeed",       "1")
  pfUI:UpdateConfig("chat",       "bar",         "alertchan",        "1")
  pfUI:UpdateConfig("chat",       "bar",         "textglow",         "frame")
  -- what the buttons show (show_<key> "0" = that button off; the channels also need their history kept), channel
  -- names as letters or full words, the small title opens a menu, a column grows past a short chat; per layout
  -- "<layout>_chanmenu" "1" = the channels in the # menu
  for _, k in ipairs({ "whispers", "history", "raidchat", "guild", "officer", "party", "raid", "bg", "say" }) do
    pfUI:UpdateConfig("chat",     "bar",         "show_" .. k,       "1")
  end
  pfUI:UpdateConfig("chat",       "bar",         "chanlabels",       "letter")
  pfUI:UpdateConfig("chat",       "bar",         "titlemenu",        "1")
  pfUI:UpdateConfig("chat",       "bar",         "right",            "0")
  pfUI:UpdateConfig("chat",       "bar",         "railgrow",         "0")
  for _, l in ipairs({ "bar", "folder", "under", "chips", "header", "rail", "slim", "sidebar", "dock" }) do
    pfUI:UpdateConfig("chat",     "bar",         l .. "_chanmenu",   "0")
  end
  -- chat history (23 Nov 2026, modules/chat-history.lua): what is kept, for how long
  pfUI:UpdateConfig("chat",       "history",     "enable",           "1")
  pfUI:UpdateConfig("chat",       "history",     "days",             "30")
  pfUI:UpdateConfig("chat",       "history",     "max",              "4000")   -- most lines a channel keeps (a person: a quarter)
  pfUI:UpdateConfig("chat",       "history",     "whisper",          "1")
  pfUI:UpdateConfig("chat",       "history",     "guild",            "1")
  pfUI:UpdateConfig("chat",       "history",     "officer",          "1")
  pfUI:UpdateConfig("chat",       "history",     "party",            "1")
  pfUI:UpdateConfig("chat",       "history",     "raid",             "1")
  pfUI:UpdateConfig("chat",       "history",     "bg",               "1")
  pfUI:UpdateConfig("chat",       "history",     "say",              "0")
  -- octo chat-raid.lua: the raid chat window (lootq = lowest item quality shown, manafight = seconds of fight)
  pfUI:UpdateConfig("chat",       "raidchat",    "auto",             "1")
  pfUI:UpdateConfig("chat",       "raidchat",    "autohide",         "1")
  pfUI:UpdateConfig("chat",       "raidchat",    "quietch",          "0")  -- (6 Dec 2026, user: "general chat and world chat are not showing" - was "quiet" = "1": every channel hidden in raids; new key so it starts off for everyone)
  pfUI:UpdateConfig("chat",       "raidchat",    "quietsay",         "0")
  pfUI:UpdateConfig("chat",       "raidchat",    "raid",             "1")
  pfUI:UpdateConfig("chat",       "raidchat",    "acks",             "1")
  pfUI:UpdateConfig("chat",       "raidchat",    "taunts",           "1")
  pfUI:UpdateConfig("chat",       "raidchat",    "aggro",            "1")
  pfUI:UpdateConfig("chat",       "raidchat",    "elites",           "0")
  pfUI:UpdateConfig("chat",       "raidchat",    "mana",             "1")
  pfUI:UpdateConfig("chat",       "raidchat",    "manafight",        "20")
  pfUI:UpdateConfig("chat",       "raidchat",    "loot",             "1")
  pfUI:UpdateConfig("chat",       "raidchat",    "lootq",            "4")
  pfUI:UpdateConfig("chat",       "raidchat",    "width",            "400")
  pfUI:UpdateConfig("chat",       "raidchat",    "height",           "220")
  pfUI:UpdateConfig("chat",       "raidchat",    "fontsize",         "12")
  pfUI:UpdateConfig("chat",       "raidchat",    "x",                "")
  pfUI:UpdateConfig("chat",       "raidchat",    "y",                "")
  -- octo adverts.lua: adverts from chat in a window of their own (keep = minutes; alertrole "" | tank | heal | damage)
  pfUI:UpdateConfig("chat",       "adverts",     "enable",           "0") -- (off on a new character too, 24 Dec 2026)
  pfUI:UpdateConfig("chat",       "adverts",     "keep",             "30")
  pfUI:UpdateConfig("chat",       "adverts",     "alert",            "0")
  pfUI:UpdateConfig("chat",       "adverts",     "alertrole",        "")
  pfUI:UpdateConfig("chat",       "adverts",     "alertwords",       "")
  pfUI:UpdateConfig("chat",       "adverts",     "alertpopup",       "1")
  pfUI:UpdateConfig("chat",       "adverts",     "alertsound",       "1")
  pfUI:UpdateConfig("chat",       "adverts",     "whispergroup",     "Hi! Level {level} {class} here, still looking?")
  pfUI:UpdateConfig("chat",       "adverts",     "whispertrade",     "Hi! Is this still available?")
  pfUI:UpdateConfig("chat",       "adverts",     "sendnow",          "0")
  pfUI:UpdateConfig("chat",       "adverts",     "width",            "640")
  pfUI:UpdateConfig("chat",       "adverts",     "height",           "320")
  pfUI:UpdateConfig("chat",       "adverts",     "fontsize",         "11")
  pfUI:UpdateConfig("chat",       "adverts",     "x",                "")
  pfUI:UpdateConfig("chat",       "adverts",     "y",                "")
  pfUI:UpdateConfig("chat",       "bubbles",     "alpha",            ".75")

  pfUI:UpdateConfig("nameplates", nil,           "showhostile",      "1")
  pfUI:UpdateConfig("nameplates", nil,           "showfriendly",     "0")
  pfUI:UpdateConfig("nameplates", nil,           "use_unitfonts",    "0")
  pfUI:UpdateConfig("nameplates", nil,           "overlap",          "0")
  pfUI:UpdateConfig("nameplates", nil,           "targetonscreen",   "0")
  pfUI:UpdateConfig("nameplates", nil,           "verticalhealth",   "0")
  pfUI:UpdateConfig("nameplates", nil,           "vertical_offset",  "0")
  pfUI:UpdateConfig("nameplates", nil,           "showcastbar",      "1")
  pfUI:UpdateConfig("nameplates", nil,           "targetcastbar",    "0")
  pfUI:UpdateConfig("nameplates", nil,           "spellname",        "0")
  pfUI:UpdateConfig("nameplates", nil,           "showdebuffs",      "1")
  pfUI:UpdateConfig("nameplates", nil,           "selfdebuff",       "0")
  pfUI:UpdateConfig("nameplates", nil,           "guessdebuffs",     "1")
  pfUI:UpdateConfig("nameplates", nil,           "clickthrough",     "0")
  pfUI:UpdateConfig("nameplates", nil,           "rightclick",       "1")
  pfUI:UpdateConfig("nameplates", nil,           "clickthreshold",   "0.5")
  pfUI:UpdateConfig("nameplates", nil,           "enemyclassc",      "1")
  pfUI:UpdateConfig("nameplates", nil,           "friendclassc",     "1")
  -- (3 Dec 2026, DaddyT) each kind of plate its own bar colour (pfUI's colours as the defaults)
  pfUI:UpdateConfig("nameplates", nil,           "c_friendplayer",   ".2,.6,1,.8")
  pfUI:UpdateConfig("nameplates", nil,           "c_friendnpc",      ".6,1,0,.8")
  pfUI:UpdateConfig("nameplates", nil,           "c_neutral",        "1,1,.3,.8")
  pfUI:UpdateConfig("nameplates", nil,           "c_enemynpc",       ".9,.2,.3,.8")
  pfUI:UpdateConfig("nameplates", nil,           "c_enemyplayer",    ".9,.2,.3,.8")
  pfUI:UpdateConfig("nameplates", nil,           "friendclassnamec", "0")
  -- (6 Dec 2026, user: the mark on the plate was "tiny" and in the health bar, the game's own one sits big above
  -- the head) "ABOVE" = over the name, like the game's; plates still on pfUI's old place (CENTER, 0, -5, 16) move once
  pfUI:UpdateConfig("nameplates", nil,           "raidiconsize",     "64")
  pfUI:UpdateConfig("nameplates", nil,           "raidiconpos",      "ABOVE")
  pfUI:UpdateConfig("nameplates", nil,           "raidiconoffx",     "0")
  pfUI:UpdateConfig("nameplates", nil,           "raidiconoffy",     "0")
  pfUI:UpdateConfig("nameplates", nil,           "raidiconabove",    "0")
  do
    local np = pfUI_config.nameplates
    if np.raidiconabove ~= "1" then
      if np.raidiconpos == "CENTER" and np.raidiconoffx == "0" and np.raidiconoffy == "-5" then
        np.raidiconpos, np.raidiconoffy = "ABOVE", "0"
        if np.raidiconsize == "16" then np.raidiconsize = "64" end
      end
      np.raidiconabove = "1"
    end
  end
  pfUI:UpdateConfig("nameplates", nil,           "fullhealth",       "1")
  pfUI:UpdateConfig("nameplates", nil,           "target",           "1")
  pfUI:UpdateConfig("nameplates", nil,           "namefightcolor",   "1")
  pfUI:UpdateConfig("nameplates", nil,           "enemynpc",         "0")
  pfUI:UpdateConfig("nameplates", nil,           "enemyplayer",      "0")
  pfUI:UpdateConfig("nameplates", nil,           "neutralnpc",       "0")
  pfUI:UpdateConfig("nameplates", nil,           "friendlynpc",      "0")
  pfUI:UpdateConfig("nameplates", nil,           "friendlyplayer",   "0")
  pfUI:UpdateConfig("nameplates", nil,           "critters",         "1")
  pfUI:UpdateConfig("nameplates", nil,           "totems",           "1")
  pfUI:UpdateConfig("nameplates", nil,           "totemicons",       "0")
  pfUI:UpdateConfig("nameplates", nil,           "showguildname",    "0")

  pfUI:UpdateConfig("nameplates", nil,           "outcombatstate",   "1")
  pfUI:UpdateConfig("nameplates", nil,           "barcombatstate",   "1")

  pfUI:UpdateConfig("nameplates", nil,           "ccombatthreat",    "1")
  pfUI:UpdateConfig("nameplates", nil,           "ccombatofftank",   "1")
  pfUI:UpdateConfig("nameplates", nil,           "ccombatnothreat",  "1")
  pfUI:UpdateConfig("nameplates", nil,           "ccombatstun",      "1")
  pfUI:UpdateConfig("nameplates", nil,           "ccombatcasting",   "0")
  pfUI:UpdateConfig("nameplates", nil,           "combatthreat",     ".7,.2,.2,1")
  pfUI:UpdateConfig("nameplates", nil,           "combatofftank",    ".7,.4,.2,1")
  pfUI:UpdateConfig("nameplates", nil,           "combatnothreat",   ".7,.7,.2,1")
  pfUI:UpdateConfig("nameplates", nil,           "combatstun",       ".2,.7,.7,1")
  pfUI:UpdateConfig("nameplates", nil,           "combatcasting",    ".7,.2,.7,1")
  pfUI:UpdateConfig("nameplates", nil,           "combatofftanks",   "")

  pfUI:UpdateConfig("nameplates", nil,           "outfriendly",      "0")
  pfUI:UpdateConfig("nameplates", nil,           "outfriendlynpc",   "1")
  pfUI:UpdateConfig("nameplates", nil,           "outneutral",       "1")
  pfUI:UpdateConfig("nameplates", nil,           "outenemy",         "1")
  pfUI:UpdateConfig("nameplates", nil,           "targethighlight",  "0")
  pfUI:UpdateConfig("nameplates", nil,           "highlightcolor",   "1,1,1,1")

  pfUI:UpdateConfig("nameplates", nil,           "showhp",           "0")
  pfUI:UpdateConfig("nameplates", nil,           "hptextpos",        "RIGHT")
  pfUI:UpdateConfig("nameplates", nil,           "hptextformat",     "curmaxs")
  pfUI:UpdateConfig("nameplates", nil,           "width",            "120")
  pfUI:UpdateConfig("nameplates", nil,           "debuffsize",       "14")
  pfUI:UpdateConfig("nameplates", nil,           "debuffoffset",     "4")
  pfUI:UpdateConfig("nameplates", nil,           "heighthealth",     "8")
  pfUI:UpdateConfig("nameplates", nil,           "heightcast",       "8")
  pfUI:UpdateConfig("nameplates", nil,           "cpdisplay",        "0")
  pfUI:UpdateConfig("nameplates", nil,           "targetglow",       "1")
  pfUI:UpdateConfig("nameplates", nil,           "glowcolor",        "1,1,1,1")
  pfUI:UpdateConfig("nameplates", nil,           "targetzoom",       "0")
  pfUI:UpdateConfig("nameplates", nil,           "targetzoomval",    ".40")
  pfUI:UpdateConfig("nameplates", nil,           "notargalpha",      ".75")
  pfUI:UpdateConfig("nameplates", nil,           "healthtexture",    pfUI_DIR .. "img\\bar")
  pfUI:UpdateConfig("nameplates", "name",        "fontstyle",        "OUTLINE")
  pfUI:UpdateConfig("nameplates", "health",      "offset",           "-3")
  pfUI:UpdateConfig("nameplates", "debuffs",     "filter",           "none")
  pfUI:UpdateConfig("nameplates", "debuffs",     "whitelist",        "")
  pfUI:UpdateConfig("nameplates", "debuffs",     "blacklist",        "")
  pfUI:UpdateConfig("nameplates", "debuffs",     "showstacks",       "0")
  pfUI:UpdateConfig("nameplates", "debuffs",     "position",         "BOTTOM")

  -- octo: Plater's ideas on the nameplates (modules/plates.lua)
  pfUI:UpdateConfig("global",     nil,           "screenshotmsg",    "0")
  -- octo (11 Dec 2026): saved-accounts panel on the login screen (tools\Sync-LoginScreen.ps1, modules\octo-accounts.lua)
  pfUI:UpdateConfig("global",     nil,           "loginpanel",       "1")
  -- (23 Nov 2026) pfUI Octo minimap button (octo-options.lua): on, and where round the map
  pfUI:UpdateConfig("global",     nil,           "mmbutton",         "1")
  pfUI:UpdateConfig("global",     nil,           "mmangle",          "160")
  pfUI:UpdateConfig("plates",     nil,           "enable",           "1")
  pfUI:UpdateConfig("plates",     nil,           "firstlook",        "0")
  pfUI:UpdateConfig("plates",     nil,           "bartexture",       pfUI_DIR .. "img\\plates\\bar-soft")
  pfUI:UpdateConfig("plates",     nil,           "bgcolor",          ".06,.06,.06,.85")
  pfUI:UpdateConfig("plates",     nil,           "skin",             "pfui")
  pfUI:UpdateConfig("plates",     nil,           "font",             "")
  pfUI:UpdateConfig("plates",     nil,           "namesize",         "0")
  -- (25 Nov 2026, Wolfahrt) the longest name in letters (0 = any length), and how a longer one is shortened
  pfUI:UpdateConfig("plates",     nil,           "namemax",          "0")
  pfUI:UpdateConfig("plates",     nil,           "nameshort",        "dots")
  pfUI:UpdateConfig("plates",     nil,           "hpsize",           "0")
  pfUI:UpdateConfig("plates",     nil,           "size_enemynpc",    "100")
  pfUI:UpdateConfig("plates",     nil,           "size_enemyplayer", "100")
  pfUI:UpdateConfig("plates",     nil,           "size_friendlynpc", "80")
  pfUI:UpdateConfig("plates",     nil,           "size_friendlyplayer", "80")
  -- (10 Dec 2026) friends: only a class-coloured name and the raid mark, one size, in front of the world
  pfUI:UpdateConfigOptIn("plates", nil,          "cleanfriends",     "1", "0")
  pfUI:UpdateConfig("plates",     nil,           "cleanmark",        "32")
  pfUI:UpdateConfig("plates",     nil,           "cleansize",        "100")
  pfUI:UpdateConfig("plates",     nil,           "size_ooc",         "90")
  pfUI:UpdateConfig("plates",     nil,           "size_target",      "110")
  pfUI:UpdateConfig("plates",     nil,           "sizematch",        "0")
  pfUI:UpdateConfig("plates",     nil,           "threat",           "1")
  pfUI:UpdateConfig("plates",     nil,           "barby",            "threat") -- threat | combat (pfUI's combat state colours)
  pfUI:UpdateConfig("plates",     nil,           "role",             "auto")
  pfUI:UpdateConfig("plates",     nil,           "previewpick",      "1")  -- the sample shown in the preview (3 Dec 2026)
  pfUI:UpdateConfig("plates",     nil,           "classic_old",      "")   -- Classic pfUI colours: what to put back
  -- (3 Dec 2026) a bar texture per threat stage, "" = the plate's own
  for _, k in ipairs({ "c_aggro", "c_pulling", "c_safe", "c_tankaggro", "c_losing", "c_offtank", "c_lost", "c_taking" }) do
    pfUI:UpdateConfig("plates",   nil,           "tx_" .. k,         "")
  end
  -- (3 Dec 2026) each kind of plate its own: "" / "0" = as every plate (the settings on the other cards)
  for _, kind in ipairs({ "enemynpc", "enemyplayer", "friendlynpc", "friendlyplayer" }) do
    pfUI:UpdateConfig("plates",   kind,          "bar",              "")      -- a bar texture of its own
    pfUI:UpdateConfig("plates",   kind,          "colormode",        "auto")  -- auto | custom (when no threat colour) | always
    pfUI:UpdateConfig("plates",   kind,          "color",            ".8,.3,.9,1")
    pfUI:UpdateConfig("plates",   kind,          "name",             "1")
    pfUI:UpdateConfig("plates",   kind,          "level",            "1")
    pfUI:UpdateConfig("plates",   kind,          "hptext",           "1")
    pfUI:UpdateConfig("plates",   kind,          "cast",             "1")
    pfUI:UpdateConfig("plates",   kind,          "namesize",         "0")
    pfUI:UpdateConfig("plates",   kind,          "alpha",            "100")
  end
  pfUI:UpdateConfig("plates",     nil,           "pullat",           "90")
  pfUI:UpdateConfig("plates",     nil,           "aggroglow",        "1")
  pfUI:UpdateConfig("plates",     nil,           "safenormal",       "0")
  pfUI:UpdateConfig("plates",     nil,           "c_aggro",          ".93,.2,.2,1")
  pfUI:UpdateConfig("plates",     nil,           "c_pulling",        "1,.6,.1,1")
  pfUI:UpdateConfig("plates",     nil,           "c_safe",           ".55,.45,1,1")
  pfUI:UpdateConfig("plates",     nil,           "c_tankaggro",      ".25,.7,1,1")
  pfUI:UpdateConfig("plates",     nil,           "c_losing",         "1,.6,.1,1")
  pfUI:UpdateConfig("plates",     nil,           "c_offtank",        ".65,.4,1,1")
  pfUI:UpdateConfig("plates",     nil,           "c_lost",           ".93,.2,.2,1")
  pfUI:UpdateConfig("plates",     nil,           "indicator",        "arrows")
  pfUI:UpdateConfig("plates",     nil,           "targetaccent",     "1")
  pfUI:UpdateConfig("plates",     nil,           "targetcolor",      "1,1,1,1")
  pfUI:UpdateConfig("plates",     nil,           "mouseover",        "1")
  pfUI:UpdateConfig("plates",     nil,           "execute",          "auto")
  pfUI:UpdateConfig("plates",     nil,           "executepct",       "20")
  pfUI:UpdateConfig("plates",     nil,           "executecolor",     "1,.82,.2,1")
  pfUI:UpdateConfig("plates",     nil,           "executemark",      "1")
  pfUI:UpdateConfig("plates",     nil,           "castlayout",       "plater")
  pfUI:UpdateConfig("plates",     nil,           "castheight",       "12")
  pfUI:UpdateConfig("plates",     nil,           "c_cast",           "1,.72,.15,1")
  pfUI:UpdateConfig("plates",     nil,           "c_channel",        ".35,.8,.5,1")
  pfUI:UpdateConfig("plates",     nil,           "c_done",           ".3,1,.45,1")
  pfUI:UpdateConfig("plates",     nil,           "c_stopped",        ".93,.2,.2,1")
  pfUI:UpdateConfig("plates",     nil,           "spark",            "1")
  pfUI:UpdateConfig("plates",     nil,           "castend",          "1")
  pfUI:UpdateConfig("plates",     nil,           "kicker",           "1")
  pfUI:UpdateConfig("plates",     nil,           "range",            "1")
  pfUI:UpdateConfig("plates",     nil,           "rangeyards",       "40")
  pfUI:UpdateConfig("plates",     nil,           "drawrange",        "") -- how far plates show ("" = the game's; SuperWoW / nampower)
  pfUI:UpdateConfig("plates",     nil,           "drawreach",        "0") -- the distance counted like spell range (+3 yd); off since 1.2.49
  pfUI:UpdateConfig("plates",     nil,           "drawmargin",       "0") -- yards added to how far plates show (spell range is edge to edge)
  pfUI:UpdateConfig("plates",     nil,           "rangealpha",       ".4")
  pfUI:UpdateConfig("plates",     nil,           "los",              "0")
  pfUI:UpdateConfig("plates",     nil,           "eliteicon",        "1")
  pfUI:UpdateConfig("plates",     nil,           "auras",            "1")
  pfUI:UpdateConfig("plates",     nil,           "debuffshow",       "mine_cc")
  pfUI:UpdateConfig("plates",     nil,           "buffshow",         "all")
  -- octo (29 Oct 2026; user: "SHOW ENEMY BUFFS ... all ENEMY NPC AND PLAYERS buffs"): on once for
  -- everyone - every enemy buff on nameplates and the hidden ones found for the target frame
  if pfUI_config.unitframes and pfUI_config.plates and pfUI_config.unitframes.octoenemybuffs ~= "1" then
    pfUI_config.unitframes.buffdetect = "1"
    pfUI_config.plates.buffshow = "all"
    pfUI_config.unitframes.octoenemybuffs = "1"
  end
  pfUI:UpdateConfig("plates",     nil,           "aurawidth",        "20")
  pfUI:UpdateConfig("plates",     nil,           "auraheight",       "16")
  pfUI:UpdateConfig("plates",     nil,           "auraperrow",       "6")
  pfUI:UpdateConfig("plates",     nil,           "aurarows",         "2")
  pfUI:UpdateConfig("plates",     nil,           "auragrow",         "center")
  pfUI:UpdateConfig("plates",     nil,           "auraoffset",       "2")
  pfUI:UpdateConfig("plates",     nil,           "auratimer",        "1")
  pfUI:UpdateConfig("plates",     nil,           "aurastacks",       "1")
  pfUI:UpdateConfig("plates",     nil,           "auraborder",       "1")
  pfUI:UpdateConfig("plates",     nil,           "specialon",        "1")
  pfUI:UpdateConfig("plates",     nil,           "specialsize",      "32")
  pfUI:UpdateConfig("plates",     nil,           "auraver",          "0")
  pfUI:UpdateConfig("plates",     nil,           "castbg",           ".22,.22,.22,.9")
  pfUI:UpdateConfig("plates",     nil,           "markelite",        "star")
  pfUI:UpdateConfig("plates",     nil,           "markrare",         "sparkle")
  pfUI:UpdateConfig("plates",     nil,           "markrareelite",    "crown")
  pfUI:UpdateConfig("plates",     nil,           "markboss",         "skull")
  pfUI:UpdateConfig("plates",     nil,           "elitecolor",       "1,.8,.25,1")
  pfUI:UpdateConfig("plates",     nil,           "rarecolor",        ".85,.9,1,1")
  pfUI:UpdateConfig("plates",     nil,           "bosscolor",        "1,.9,.9,1")
  pfUI:UpdateConfig("plates",     nil,           "markoffx",         "0")
  pfUI:UpdateConfig("plates",     nil,           "markoffy",         "0")
  pfUI:UpdateConfig("plates",     nil,           "questobjstyle",    "diamond")
  pfUI:UpdateConfig("plates",     nil,           "queststartstyle",  "bang")
  pfUI:UpdateConfig("plates",     nil,           "questendstyle",    "ask")
  pfUI:UpdateConfig("plates",     nil,           "questgivercolor",  "1,.82,0,1")
  pfUI:UpdateConfig("plates",     nil,           "questsize",        "0")
  -- "bar" | "name" (28 Dec 2026, user: "standard that they are on healthbar so they all stay same place"; 2.1.7 had it as
  -- questbeside with "name" as standard: a new key, so that nobody keeps that one without having picked it)
  pfUI:UpdateConfig("plates",     nil,           "questat",          "bar")
  pfUI:UpdateConfig("plates",     nil,           "questoffx",        "0")
  pfUI:UpdateConfig("plates",     nil,           "questoffy",        "0")
  pfUI:UpdateConfig("plates",     nil,           "ciconsize",        "0")
  pfUI:UpdateConfig("plates",     nil,           "ciconoffx",        "0")
  pfUI:UpdateConfig("plates",     nil,           "ciconoffy",        "0")
  pfUI:UpdateConfig("plates",     nil,           "nameoffx",         "0")
  pfUI:UpdateConfig("plates",     nil,           "namealign",        "CENTER")
  pfUI:UpdateConfig("plates",     nil,           "nameoffy",         "0")
  pfUI:UpdateConfig("plates",     nil,           "leveloffx",        "0")
  pfUI:UpdateConfig("plates",     nil,           "leveloffy",        "0")
  pfUI:UpdateConfig("plates",     nil,           "hpoffx",           "0")
  pfUI:UpdateConfig("plates",     nil,           "hpoffy",           "0")
  pfUI:UpdateConfig("plates",     nil,           "targetsize",       "0")
  pfUI:UpdateConfig("plates",     nil,           "targetgap",        "0")
  pfUI:UpdateConfig("plates",     nil,           "previewgrid",      "1")
  pfUI:UpdateConfig("plates",     nil,           "nameshow",         "1")
  pfUI:UpdateConfig("plates",     nil,           "levelshow",        "1")
  pfUI:UpdateConfig("plates",     nil,           "marksize",         "0")
  pfUI:UpdateConfig("plates",     nil,           "casticon",         "1")
  pfUI:UpdateConfig("plates",     nil,           "casticonsize",     "0")
  pfUI:UpdateConfig("plates",     nil,           "casttimer",        "1")
  pfUI:UpdateConfig("plates",     nil,           "castname",         "1")
  pfUI:UpdateConfig("plates",     nil,           "casttextsize",     "0")
  pfUI:UpdateConfig("plates",     nil,           "castoffx",         "0")
  pfUI:UpdateConfig("plates",     nil,           "castoffy",         "0")
  pfUI:UpdateConfig("plates",     nil,           "auraoffx",         "0")
  pfUI:UpdateConfig("plates",     nil,           "specialoffx",      "0")
  pfUI:UpdateConfig("plates",     nil,           "specialoffy",      "0")
  pfUI:UpdateConfig("plates",     nil,           "cpoffx",           "0")
  pfUI:UpdateConfig("plates",     nil,           "cpoffy",           "0")
  pfUI:UpdateConfig("plates",     nil,           "auragap",          "2")
  pfUI:UpdateConfig("plates",     nil,           "auragaprow",       "2")
  pfUI:UpdateConfig("plates",     nil,           "specialgap",       "3")
  pfUI:UpdateConfig("plates",     nil,           "auratimersize",    "0")
  pfUI:UpdateConfig("plates",     nil,           "aurastacksize",    "0")
  pfUI:UpdateConfig("plates",     nil,           "cpstyle",          "orbs")
  pfUI:UpdateConfig("plates",     nil,           "cpsize",           "12")
  pfUI:UpdateConfig("plates",     nil,           "cpgap",            "3")
  pfUI:UpdateConfig("plates",     nil,           "cpplace",          "below")
  pfUI:UpdateConfig("plates",     nil,           "cpcolor",          "gradient")
  pfUI:UpdateConfig("plates",     nil,           "cpcustom",         "1,.8,.2,1")
  pfUI:UpdateConfig("plates",     nil,           "cpempty",          "1")
  pfUI:UpdateConfig("plates",     nil,           "cpglow",           "1")
  -- (24 Nov 2026) combo points, modules/combo.lua
  pfUI:UpdateConfig("plates",     nil,           "cpplate",          "1")      -- on the target's plate
  pfUI:UpdateConfig("plates",     nil,           "cplayout",         "row")    -- row | arc
  pfUI:UpdateConfig("plates",     nil,           "cpemptyalpha",     "45")     -- % strength of an empty slot
  pfUI:UpdateConfig("plates",     nil,           "cpfull",           "0")      -- all points one colour at 5
  pfUI:UpdateConfig("plates",     nil,           "cpfullcolor",      "1,.15,.1,1")
  pfUI:UpdateConfig("plates",     nil,           "cpc1",             "1,.95,.3,1")
  pfUI:UpdateConfig("plates",     nil,           "cpc2",             "1,.8,.2,1")
  pfUI:UpdateConfig("plates",     nil,           "cpc3",             "1,.6,.1,1")
  pfUI:UpdateConfig("plates",     nil,           "cpc4",             "1,.4,.1,1")
  pfUI:UpdateConfig("plates",     nil,           "cpc5",             "1,.2,.1,1")
  pfUI:UpdateConfig("plates",     nil,           "cpgain",           "pop")    -- none | pop | flash | bounce | drop
  pfUI:UpdateConfig("plates",     nil,           "cpanim5",          "glow")   -- none | glow | burst | shake | all
  pfUI:UpdateConfig("plates",     nil,           "cpspend",          "fade")   -- none | fade | shatter
  pfUI:UpdateConfig("plates",     nil,           "cptext",           "0")      -- the count as a number beside them
  pfUI:UpdateConfig("plates",     nil,           "cptextsize",       "12")
  pfUI:UpdateConfig("plates",     nil,           "cpsound",          "none")
  pfUI:UpdateConfig("plates",     nil,           "cpbar",            "0")      -- the bar on the screen
  pfUI:UpdateConfig("plates",     nil,           "cpbarsize",        "26")
  pfUI:UpdateConfig("plates",     nil,           "cpbargap",         "5")
  pfUI:UpdateConfig("plates",     nil,           "cpbarshow",        "target") -- target | combat | always
  pfUI:UpdateConfig("plates",     nil,           "cpbarfade",        "1")      -- fades away with no points
  pfUI:UpdateConfig("plates",     nil,           "namecustom",       "0")
  pfUI:UpdateConfig("plates",     nil,           "namecolor",        "1,1,1,1")
  pfUI:UpdateConfig("plates",     nil,           "levelcustom",      "0")
  pfUI:UpdateConfig("plates",     nil,           "levelcolor",       "1,.82,.3,1")
  pfUI:UpdateConfig("plates",     nil,           "hptextcolor",      "1,1,1,1")
  pfUI:UpdateConfig("plates",     nil,           "casttextcolor",    "1,1,1,1")
  pfUI:UpdateConfig("plates",     nil,           "bordercustom",     "0")
  pfUI:UpdateConfig("plates",     nil,           "bordercolor",      "0,0,0,1")
  pfUI:UpdateConfig("plates",     nil,           "skincustom",       "0")
  pfUI:UpdateConfig("plates",     nil,           "skincolor",        "1,1,1,1")
  pfUI:UpdateConfig("plates",     nil,           "specialauras",     "Polymorph#Blind#Sap#Fear#Hammer of Justice#Kidney Shot#Psychic Scream#Intimidating Shout#Ice Block#Divine Shield#Blessing of Protection#Evasion")
  pfUI:UpdateConfig("plates",     nil,           "importantauras",   "")
  pfUI:UpdateConfig("plates",     nil,           "ghoston",          "0")
  pfUI:UpdateConfig("plates",     nil,           "ghostauras",       "")
  pfUI:UpdateConfig("plates",     nil,           "ghostalpha",       ".5")
  pfUI:UpdateConfig("plates",     nil,           "c_taking",         "1,.7,0,1")
  pfUI:UpdateConfig("plates",     nil,           "npclist",          "")
  pfUI:UpdateConfig("plates",     nil,           "castlist",         "")
  pfUI:UpdateConfig("plates",     nil,           "npcoverthreat",    "0")
  pfUI:UpdateConfig("plates",     nil,           "questmark",        "1")
  pfUI:UpdateConfig("plates",     nil,           "questbar",         "0")
  pfUI:UpdateConfig("plates",     nil,           "questcolor",       "1,.82,0,1")
  pfUI:UpdateConfig("plates",     nil,           "classicon_enemy",  "1")
  pfUI:UpdateConfig("plates",     nil,           "classicon_friend", "0")
  pfUI:UpdateConfig("plates",     nil,           "peticon",          "1")
  pfUI:UpdateConfig("plates",     nil,           "autofriend_city",  "keep")
  pfUI:UpdateConfig("plates",     nil,           "autofriend_instance", "keep")
  pfUI:UpdateConfig("plates",     nil,           "autofriend_world", "keep")
  pfUI:UpdateConfig("plates",     nil,           "autoenemy_combat", "keep")
  pfUI:UpdateConfig("plates",     nil,           "autoenemy_ooc",    "keep")

  pfUI:UpdateConfig("abuttons",   nil,           "enable",           "1")
  pfUI:UpdateConfig("abuttons",   nil,           "position",         "bottom")
  pfUI:UpdateConfig("abuttons",   nil,           "showdefault",      "0")
  pfUI:UpdateConfig("abuttons",   nil,           "rowsize",          "6")
  pfUI:UpdateConfig("abuttons",   nil,           "spacing",          "2")
  pfUI:UpdateConfig("abuttons",   nil,           "hideincombat",     "1")
  pfUI:UpdateConfig("abuttons",   nil,           "size",             "0")

  pfUI:UpdateConfig("screenshot", nil,           "interval",         "0")
  pfUI:UpdateConfig("screenshot", nil,           "levelup",          "0")
  pfUI:UpdateConfig("screenshot", nil,           "pvprank",          "0")
  pfUI:UpdateConfig("screenshot", nil,           "faction",          "0")
  pfUI:UpdateConfig("screenshot", nil,           "battleground",     "0")
  pfUI:UpdateConfig("screenshot", nil,           "hk",               "0")
  pfUI:UpdateConfig("screenshot", nil,           "loot",             "0")
  pfUI:UpdateConfig("screenshot", nil,           "hideui",           "0")
  pfUI:UpdateConfig("screenshot", nil,           "caption",          "0")
  pfUI:UpdateConfig("screenshot", nil,           "caption_font",     pfUI_DIR .. "fonts\\BigNoodleTitling.ttf")
  pfUI:UpdateConfig("screenshot", nil,           "caption_size",     "22")

  pfUI:UpdateConfig("gm",         nil,           "disable",          "1")
  pfUI:UpdateConfig("gm",         nil,           "server",           "elysium")

  pfUI:UpdateConfig("questlog",   nil,           "showQuestLevels",  "0")
  -- the pfQuest built into pfUI (modules\questing.lua): "0" = put away at login
  pfUI:UpdateConfig("questing",   nil,           "pfquest",          "1")
  pfUI:UpdateConfig("questing",   nil,           "turtleplates",     "0") -- "1" = pfQuest's own nameplate icons were dealt with once (questing.lua)
  -- (5 Dec 2026, Raid Settings!) pfQuest put away inside raids: keep | ask | auto; freeoff = switched off also frees its data
  pfUI:UpdateConfigOptIn("questing", nil,        "raid",             "auto", "keep")
  pfUI:UpdateConfigOptIn("questing", nil,        "freeoff",          "1", "0")
  pfUI:UpdateConfig("thirdparty", nil,           "chatbg",           "1")
  pfUI:UpdateConfig("thirdparty", nil,           "showmeter",        "0")
  pfUI:UpdateConfig("thirdparty", "pfmeter",     "dock",             "1")
  pfUI:UpdateConfig("thirdparty", "pfthreat",    "dock",             "1")
  pfUI:UpdateConfig("thirdparty", "dpsmate",     "skin",             "0")
  pfUI:UpdateConfig("thirdparty", "dpsmate",     "dock",             "0")
  pfUI:UpdateConfig("thirdparty", "shagudps",    "skin",             "0")
  pfUI:UpdateConfig("thirdparty", "shagudps",    "dock",             "0")
  pfUI:UpdateConfig("thirdparty", "swstats",     "skin",             "0")
  pfUI:UpdateConfig("thirdparty", "swstats",     "dock",             "0")
  pfUI:UpdateConfig("thirdparty", "ktm",         "skin",             "0")
  pfUI:UpdateConfig("thirdparty", "ktm",         "dock",             "0")
  pfUI:UpdateConfig("thirdparty", "twt",         "skin",             "0")
  pfUI:UpdateConfig("thirdparty", "twt",         "dock",             "0")
  pfUI:UpdateConfig("thirdparty", "wim",         "enable",           "1")
  pfUI:UpdateConfig("thirdparty", "healcomm",    "enable",           "1")
  pfUI:UpdateConfig("thirdparty", "sortbags",    "enable",           "1")
  pfUI:UpdateConfig("thirdparty", "bag_sort",    "enable",           "1")
  pfUI:UpdateConfig("thirdparty", "mrplow",      "enable",           "1")
  pfUI:UpdateConfig("thirdparty", "bcs",         "enable",           "1")
  pfUI:UpdateConfig("thirdparty", "crafty",      "enable",           "1")
  pfUI:UpdateConfig("thirdparty", "clevermacro", "enable",           "1")
  pfUI:UpdateConfig("thirdparty", "flightmap",   "enable",           "1")
  pfUI:UpdateConfig("thirdparty", "sheepwatch",  "enable",           "1")
  pfUI:UpdateConfig("thirdparty", "totemtimers", "enable",           "1")
  pfUI:UpdateConfig("thirdparty", "theorycraft", "enable",           "1")
  pfUI:UpdateConfig("thirdparty", "supermacro",  "enable",           "1")
  pfUI:UpdateConfig("thirdparty", "atlasloot",   "enable",           "1")
  pfUI:UpdateConfig("thirdparty", "myroleplay",  "enable",           "1")
  pfUI:UpdateConfig("thirdparty", "druidmana",   "enable",           "1")
  pfUI:UpdateConfig("thirdparty", "druidbar",    "enable",           "1")
  pfUI:UpdateConfig("thirdparty", "ackis",       "enable",           "1")
  pfUI:UpdateConfig("thirdparty", "bcepgp",      "enable",           "1")
  pfUI:UpdateConfig("thirdparty", "noteit",      "enable",           "1")
  pfUI:UpdateConfig("thirdparty", "recount",     "skin",             "0")
  pfUI:UpdateConfig("thirdparty", "recount",     "dock",             "0")
  pfUI:UpdateConfig("thirdparty", "omen",        "skin",             "0")
  pfUI:UpdateConfig("thirdparty", "omen",        "dock",             "0")

  pfUI:UpdateConfig("position",   nil,           nil,                nil)
  pfUI:UpdateConfig("disabled",   nil,           nil,                nil)
end

function pfUI:MigrateConfig()
  -- migrating to new fonts (1.5 -> 1.6)
  if checkversion(1, 6, 0) then
    -- migrate font_default
    if pfUI_config.global.font_default == "arial" then
      pfUI_config.global.font_default = "Myriad-Pro"
    elseif pfUI_config.global.font_default == "homespun" then
      pfUI_config.global.font_default = "Homespun"
    elseif pfUI_config.global.font_default == "diediedie" then
      pfUI_config.global.font_default = "DieDieDie"
    end

    -- migrate font_square
    if pfUI_config.global.font_square == "arial" then
      pfUI_config.global.font_square = "Myriad-Pro"
    elseif pfUI_config.global.font_square == "homespun" then
      pfUI_config.global.font_square = "Homespun"
    elseif pfUI_config.global.font_square == "diediedie" then
      pfUI_config.global.font_square = "DieDieDie"
    end

    -- migrate font_combat
    if pfUI_config.global.font_combat == "arial" then
      pfUI_config.global.font_combat = "Myriad-Pro"
    elseif pfUI_config.global.font_combat == "homespun" then
      pfUI_config.global.font_combat = "Homespun"
    elseif pfUI_config.global.font_combat == "diediedie" then
      pfUI_config.global.font_combat = "DieDieDie"
    end
  end

  -- migrating to new loot config section (> 2.0.5)
  if checkversion(2, 0, 5) then
    if pfUI_config.appearance.loot and pfUI_config.appearance.loot.autoresize then
      pfUI_config.loot.autoresize = pfUI_config.appearance.loot.autoresize
      pfUI_config.appearance.loot.autoresize = nil
      pfUI_config.appearance.loot = nil
    end
  end

  -- migrating to new unitframes (> 2.5)
  if checkversion(2, 5, 0) then
    -- migrate clickcast settings
    if pfUI_config.unitframes.raid.clickcast_ctrl then
      pfUI_config.unitframes.clickcast = pfUI_config.unitframes.raid.clickcast
      pfUI_config.unitframes.clickcast_shift = pfUI_config.unitframes.raid.clickcast_shift
      pfUI_config.unitframes.clickcast_alt = pfUI_config.unitframes.raid.clickcast_alt
      pfUI_config.unitframes.clickcast_ctrl = pfUI_config.unitframes.raid.clickcast_ctrl

      pfUI_config.unitframes.raid.clickcast = "0"
      pfUI_config.unitframes.raid.clickcast_shift = nil
      pfUI_config.unitframes.raid.clickcast_alt = nil
      pfUI_config.unitframes.raid.clickcast_ctrl = nil
    end

    -- migrate buffsizes
    if pfUI_config.unitframes.buff_size then
      pfUI_config.unitframes.player.buffsize = pfUI_config.unitframes.buff_size
      pfUI_config.unitframes.target.buffsize = pfUI_config.unitframes.buff_size
      pfUI_config.unitframes.buff_size = nil
    end

    -- migrate debuffsizes
    if pfUI_config.unitframes.debuff_size then
      pfUI_config.unitframes.player.debuffsize = pfUI_config.unitframes.debuff_size
      pfUI_config.unitframes.target.debuffsize = pfUI_config.unitframes.debuff_size
      pfUI_config.unitframes.debuff_size = nil
    end
  end

  -- migrating to new fontnames (> 2.6)
  if checkversion(2, 6, 0) then
    -- migrate font_combat
    if pfUI_config.global.font_square then
      pfUI_config.global.font_unit = pfUI_config.global.font_square
      pfUI_config.global.font_square = nil
    end
  end


  -- migrating old to new font layout (> 3.0.0)
  if checkversion(3, 0, 0) then
    -- migrate font_default
    if not strfind(pfUI_config.global.font_default, "\\") then
      pfUI_config.global.font_default = pfUI_DIR .. "fonts\\" .. pfUI_config.global.font_default .. ".ttf"
    end

    -- migrate font_unit
    if not strfind(pfUI_config.global.font_unit, "\\") then
      pfUI_config.global.font_unit = pfUI_DIR .. "fonts\\" .. pfUI_config.global.font_unit .. ".ttf"
    end

    -- migrate font_combat
    if not strfind(pfUI_config.global.font_combat, "\\") then
      pfUI_config.global.font_combat = pfUI_DIR .. "fonts\\" .. pfUI_config.global.font_combat .. ".ttf"
    end
  end

  -- migrating old to new unitframe texts (> 3.0.0)
  if checkversion(3, 0, 0) then
    local unitframes = { "player", "target", "focus", "group", "grouptarget", "grouppet", "raid", "ttarget", "pet", "ptarget", "fallback" }

    for _, unitframe in pairs(unitframes) do
      if pfUI_config.unitframes[unitframe].txtleft then
        pfUI_config.unitframes[unitframe].txthpleft = pfUI_config.unitframes[unitframe].txtleft
        pfUI_config.unitframes[unitframe].txtleft = nil
      end
      if pfUI_config.unitframes[unitframe].txtcenter then
        pfUI_config.unitframes[unitframe].txthpcenter = pfUI_config.unitframes[unitframe].txtcenter
        pfUI_config.unitframes[unitframe].txtcenter = nil
      end
      if pfUI_config.unitframes[unitframe].txtright then
        pfUI_config.unitframes[unitframe].txthpright = pfUI_config.unitframes[unitframe].txtright
        pfUI_config.unitframes[unitframe].txtright = nil
      end
    end
  end

  -- migrating animation_speed (> 3.1.2)
  if checkversion(3, 1, 2) then
    if tonumber(pfUI_config.unitframes.animation_speed) >= 13 then
      pfUI_config.unitframes.animation_speed = "13"
    elseif tonumber(pfUI_config.unitframes.animation_speed) >= 8 then
      pfUI_config.unitframes.animation_speed = "8"
    elseif tonumber(pfUI_config.unitframes.animation_speed) >= 5 then
      pfUI_config.unitframes.animation_speed = "5"
    elseif tonumber(pfUI_config.unitframes.animation_speed) >= 3 then
      pfUI_config.unitframes.animation_speed = "3"
    elseif tonumber(pfUI_config.unitframes.animation_speed) >= 2 then
      pfUI_config.unitframes.animation_speed = "2"
    elseif tonumber(pfUI_config.unitframes.animation_speed) >= 1 then
      pfUI_config.unitframes.animation_speed = "1"
    else
      pfUI_config.unitframes.animation_speed = "5"
    end
  end

  -- migrating rangecheck interval (> 3.2.2)
  if checkversion(3, 2, 2) then
    if tonumber(pfUI_config.unitframes.rangechecki) <= 1 then
      pfUI_config.unitframes.rangechecki = "2"
    end
  end

  -- migrating legacy buff/debuff naming (> 3.5.0)
  if checkversion(3, 5, 0) then
    local unitframes = { "player", "target", "focus", "group", "grouptarget", "grouppet", "raid", "ttarget", "pet", "ptarget", "fallback" }

    for _, unitframe in pairs(unitframes) do
      local entry = pfUI_config.unitframes[unitframe]
      if entry.buffs and entry.buffs == "hide" then entry.buffs = "off" end
      if entry.debuffs and entry.debuffs == "hide" then entry.debuffs = "off" end
    end
  end

  -- migrating glow settings (> 3.5.1)
  if checkversion(3, 5, 0) then
    local common = { "player", "target", "ttarget", "pet", "ptarget", "tttarget"}
    for _, unitframe in pairs(common) do
      if pfUI_config.appearance.infight.group == "1" then
        pfUI_config.unitframes[unitframe].glowcombat = "1"
        pfUI_config.unitframes[unitframe].glowaggro = "1"
      elseif pfUI_config.appearance.infight.group == "0" then
        pfUI_config.unitframes[unitframe].glowcombat = "0"
        pfUI_config.unitframes[unitframe].glowaggro = "0"
      end
    end

    if pfUI_config.appearance.infight.group == "1" then
      pfUI_config.unitframes["group"].glowcombat = "1"
      pfUI_config.unitframes["group"].glowaggro = "1"
    elseif pfUI_config.appearance.infight.group == "0" then
      pfUI_config.unitframes["group"].glowcombat = "0"
      pfUI_config.unitframes["group"].glowaggro = "0"
    end
  end

  -- migrating old buff settings (> 3.6.1)
  if checkversion(3, 6, 1) then
    pfUI_config.buffs.weapons =  pfUI_config.global.hidewbuff == "1" and "0" or "1"
    pfUI_config.buffs.buffs   =  pfUI_config.global.hidebuff  == "1" and "0" or "1"
    pfUI_config.buffs.debuffs =  pfUI_config.global.hidebuff  == "1" and "0" or "1"
  end

  -- migrating default debuffbar color settings (> 3.16)
  if checkversion(3, 16, 0) then

    if pfUI_config.buffbar.pdebuff.color == ".1,.1,.1,1" then
      pfUI_config.buffbar.pdebuff.color = ".8,.4,.4,1"
    end

    if pfUI_config.buffbar.tdebuff.color == ".1,.1,.1,1" then
      pfUI_config.buffbar.tdebuff.color   =  ".8,.4,.4,1"
    end
  end

  -- migrate buff/debuff position settings (> 3.19)
  if checkversion(3, 19, 0) then
    local unitframes = { "player", "target", "focus", "group", "grouptarget", "grouppet", "raid", "ttarget", "pet", "ptarget", "fallback" }

    for _, unitframe in pairs(unitframes) do
      local entry = pfUI_config.unitframes[unitframe]
      if entry.buffs and entry.buffs == "top" then entry.buffs = "TOPLEFT" end
      if entry.buffs and entry.buffs == "bottom" then entry.buffs = "BOTTOMLEFT" end
      if entry.debuffs and entry.debuffs == "top" then entry.debuffs = "TOPLEFT" end
      if entry.debuffs and entry.debuffs == "bottom" then entry.debuffs = "BOTTOMLEFT" end
    end
  end

  -- migrating actionbar settings (> 3.19)
  if checkversion(3, 19, 0) then

    local migratebars = {
      ["pfBarActionMain"] = "pfActionBarMain",
      ["pfBarBottomLeft"] = "pfActionBarTop",
      ["pfBarBottomRight"] = "pfActionBarLeft",
      ["pfBarTwoRight"] = "pfActionBarVertical",
      ["pfBarRight"] = "pfActionBarRight",
      ["pfBarShapeshift"] = "pfActionBarStances",
      ["pfBarPet"] = "pfActionBarPet",
    }

    -- migrate bar positions and scaling
    for oldname, newname in pairs(migratebars) do
      if pfUI_config.position[oldname] then
        pfUI_config.position[newname] = pfUI.api.CopyTable(pfUI_config.position[oldname])
        pfUI_config.position[oldname] = nil
      end
    end

    -- migrate global settings to bar specifics
    for i=1,12 do
      if pfUI_config.bars.icon_size then
        pfUI_config.bars["bar"..i].icon_size = pfUI_config.bars.icon_size
      end

      if pfUI_config.bars.background then
        pfUI_config.bars["bar"..i].background = pfUI_config.bars.background
      end

      if pfUI_config.bars.showmacro then
        pfUI_config.bars["bar"..i].showmacro = pfUI_config.bars.showmacro
      end

      if pfUI_config.bars.showkeybind then
        pfUI_config.bars["bar"..i].showkeybind = pfUI_config.bars.showkeybind
      end

      if pfUI_config.bars.hide_time then
        pfUI_config.bars["bar"..i].hide_time = pfUI_config.bars.hide_time
      end
    end

    pfUI_config.bars.icon_size = nil
    pfUI_config.bars.background = nil
    pfUI_config.bars.showmacro = nil
    pfUI_config.bars.showkeybind = nil
    pfUI_config.bars.hide_time = nil

    if pfUI_config.bars.hide_actionmain then
      pfUI_config.bars.bar1.autohide = pfUI_config.bars.hide_actionmain
      pfUI_config.bars.hide_actionmain = nil
    end

    if pfUI_config.bars.hide_bottomleft then
      pfUI_config.bars.bar6.autohide = pfUI_config.bars.hide_bottomleft
      pfUI_config.bars.hide_bottomleft = nil
    end

    if pfUI_config.bars.hide_bottomright then
      pfUI_config.bars.bar5.autohide = pfUI_config.bars.hide_bottomright
      pfUI_config.bars.hide_bottomright = nil
    end

    if pfUI_config.bars.hide_right then
      pfUI_config.bars.bar3.autohide = pfUI_config.bars.hide_right
      pfUI_config.bars.hide_right = nil
    end

    if pfUI_config.bars.hide_tworight then
      pfUI_config.bars.bar4.autohide = pfUI_config.bars.hide_tworight
      pfUI_config.bars.hide_tworight = nil
    end

    if pfUI_config.bars.hide_shapeshift then
      pfUI_config.bars.bar11.autohide = pfUI_config.bars.hide_shapeshift
      pfUI_config.bars.hide_shapeshift = nil
    end

    if pfUI_config.bars.hide_pet then
      pfUI_config.bars.bar12.autohide = pfUI_config.bars.hide_pet
      pfUI_config.bars.hide_pet = nil
    end

    if pfUI_config.bars.actionmain and pfUI_config.bars.actionmain.formfactor then
      pfUI_config.bars.bar1.formfactor = pfUI_config.bars.actionmain.formfactor
      pfUI_config.bars.actionmain.formfactor = nil
    end

    if pfUI_config.bars.bottomleft and pfUI_config.bars.bottomleft.formfactor then
      pfUI_config.bars.bar6.formfactor = pfUI_config.bars.bottomleft.formfactor
      pfUI_config.bars.bottomleft.formfactor = nil
    end

    if pfUI_config.bars.bottomright and pfUI_config.bars.bottomright.formfactor then
      pfUI_config.bars.bar5.formfactor = pfUI_config.bars.bottomright.formfactor
      pfUI_config.bars.bottomright.formfactor = nil
    end

    if pfUI_config.bars.right and pfUI_config.bars.right.formfactor then
      pfUI_config.bars.bar3.formfactor = pfUI_config.bars.right.formfactor
      pfUI_config.bars.right.formfactor = nil
    end

    if pfUI_config.bars.tworight and pfUI_config.bars.tworight.formfactor then
      pfUI_config.bars.bar4.formfactor = pfUI_config.bars.tworight.formfactor
      pfUI_config.bars.tworight.formfactor = nil
    end

    if pfUI_config.bars.shapeshift and pfUI_config.bars.shapeshift.formfactor then
      pfUI_config.bars.bar11.formfactor = pfUI_config.bars.shapeshift.formfactor
      pfUI_config.bars.shapeshift.formfactor = nil
    end

    if pfUI_config.bars.pet and pfUI_config.bars.pet.formfactor then
      pfUI_config.bars.bar12.formfactor = pfUI_config.bars.pet.formfactor
      pfUI_config.bars.pet.formfactor = nil
    end
  end

  -- migrate xp-showalways (> 4.0.2)
  if checkversion(4, 0, 2) and pfUI_config.panel.xp.showalways then
    pfUI_config.panel.xp.xp_always = pfUI_config.panel.xp.showalways
    pfUI_config.panel.xp.rep_always = pfUI_config.panel.xp.showalways
    pfUI_config.panel.xp.showalways = nil
  end

  -- migrate dispell indicators into seperate options (> 4.6.1)
  if checkversion(4, 6, 1) and pfUI_config.unitframes.debuffs_class then
    local unitframes = { "player", "target", "focus", "group", "grouptarget", "grouppet", "raid", "ttarget", "pet", "ptarget", "fallback", "tttarget" }
    for _, unitframe in pairs(unitframes) do
      pfUI_config.unitframes[unitframe].debuff_ind_class = pfUI_config.unitframes.debuffs_class
    end
    pfUI_config.unitframes.debuffs_class = nil
  end

  -- migrate buff indicators into seperate options (> 4.6.2)
  if checkversion(4, 6, 2) and pfUI_config.unitframes.show_hots then
    local unitframes = { "player", "target", "focus", "group", "grouptarget", "grouppet", "raid", "ttarget", "pet", "ptarget", "fallback", "tttarget" }
    local options = { "show_hots", "all_hots", "show_procs", "show_totems", "all_procs", "indicator_time", "indicator_stacks", "indicator_size" }

    for _, unitframe in pairs(unitframes) do
      for _, option in pairs(options) do
        pfUI_config.unitframes[unitframe][option] = pfUI_config.unitframes[option]
      end
    end

    for _, option in pairs(options) do
      pfUI_config.unitframes[option] = nil
    end
  end

  -- use same powerbar texture as for health (> 5.2.10)
  if checkversion(5, 2, 10) then
    local unitframes = { "player", "target", "focus", "group", "grouptarget", "grouppet", "raid", "ttarget", "pet", "ptarget", "fallback", "tttarget" }
    for _, unitframe in pairs(unitframes) do
      pfUI_config.unitframes[unitframe].pbartexture = pfUI_config.unitframes[unitframe].bartexture
    end
  end

  -- migrate minimap zone and coords changes
  if checkversion(5, 4, 11) then
    if pfUI_config.appearance.minimap.mouseoverzone and not pfUI_config.appearance.minimap.zonetext then
      pfUI_config.appearance.minimap.zonetext = (pfUI_config.appearance.minimap.mouseoverzone == "0") and "off" or "mouseover"
      pfUI_config.appearance.minimap.mouseoverzone = nil
    end
    if pfUI_config.appearance.minimap.coordsloc and not pfUI_config.appearance.minimap.coordstext then
      if pfUI_config.appearance.minimap.coordsloc == "off" then
        pfUI_config.appearance.minimap.coordsloc = "bottomleft"
        pfUI_config.appearance.minimap.coordstext = "off"
      else
        pfUI_config.appearance.minimap.coordstext = "mouseover"
      end
    end
  end

  -- migrate pagemaster to separate settings
  if checkversion(5, 4, 15) then
    if pfUI_config.bars.pagemaster == "1" then
      pfUI_config.bars.pagemaster = nil
      pfUI_config.bars.pagemasteralt = "1"
      pfUI_config.bars.pagemastershift = "1"
      pfUI_config.bars.pagemasterctrl = "1"
    end
  end

  -- migrate cooldown font from unit_font to separate setting
  if checkversion(5, 4, 18) then
    pfUI_config.appearance.cd.font = pfUI_config.global.font_unit
  end

  -- migrate combopoint size to separate settings
  if checkversion(5, 4, 18) then
    if pfUI_config.unitframes.combosize then
      pfUI_config.unitframes.combowidth = pfUI_config.unitframes.combosize
      pfUI_config.unitframes.comboheight = pfUI_config.unitframes.combosize
      pfUI_config.unitframes.combosize = nil
    end
  end


  pfUI_config.version = pfUI.version.string
end
