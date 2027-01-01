-- Offline run of pfUI Octo through the mock client: pfUI.lua, env, compat,
-- api and libs load, the saved config is built, and every module and skin is
-- started one by one; a module that errors is reported (most need far more
-- of the client than the mock has, so only those in MUST_LOAD fail the run).
--   powershell -ExecutionPolicy Bypass -File tests\run.ps1

local DIR = "."
_G.PFUI_COLLECT = true  -- every text the options draw: tests\russian.lua, PFUI_DUMP_STRINGS
dofile(DIR .. "/tests/mock.lua")
-- the "Put it back" line of the right-click menu that is open
function Mock.PutBack()
  local W = pfUI.octoui.W
  for _, r in ipairs(W.tree and W.tree.rows or {}) do
    if r.d and (r.d.label == "Put it back" or os.getenv("PFUI_LANG") and r.d.label == pfUI.lang.Tr("Put it back")) then Mock.Run(r, "OnClick", "LeftButton") W.CloseMenus() return end
  end
  error("the right-click menu has no Put it back")
end
dofile(DIR .. "/tests/globalstrings.lua")
if os.getenv("PFUI_SHOT") then dofile(DIR .. "/tests/windowshot.lua") end

-- (OctoBG loads after pfUI in the user's game: its saved settings arrive later, see phase 6)

local fails, checks = 0, 0
-- (PFUI_LANG=<language>: the whole run in that language; these look at a fresh English login)
local NOTINLANG = { "unused languages dropped", "waste: pieces made at login", "fresh install", "it counts how many are on",
  "label above the target", "EDITING reads page", "Map Style page built", "Unit Frames has its pages in the tree", "Octo sliders have a number box",
  "taunts and a resisted", "is an overaggro", "names match in any case", "healer mana after the fight", "epic loot shows", "the Bar line is on the Swing" }
local function ok(cond, what)
  if not cond and os.getenv("PFUI_LANG") then
    for _, s in ipairs(NOTINLANG) do if string.find(what, s, 1, true) then return end end
  end
  checks = checks + 1
  if not cond then
    fails = fails + 1
    print("FAIL: " .. what)
  end
end

-- ---------------------------------------------------------------- pfUI stubs

-- 1.12's global aliases of the string / table / math libraries
strfind, strlower, strupper, strsub, strlen, strrep = string.find, string.lower, string.upper, string.sub, string.len, string.rep
format, gsub, strbyte, strchar = string.format, string.gsub, string.byte, string.char
tinsert, tremove, getn, sort = table.insert, table.remove, table.getn, table.sort
floor, ceil, abs, min, max, mod, sqrt = math.floor, math.ceil, math.abs, math.min, math.max, math.mod, math.sqrt
function strtrim(s) return (string.gsub(s or "", "^%s*(.-)%s*$", "%1")) end
MAX_PARTY_MEMBERS, MAX_RAID_MEMBERS, NUM_CHAT_WINDOWS = 4, 40, 7
NUM_ACTIONBAR_BUTTONS, NUM_SHAPESHIFT_SLOTS, NUM_PET_ACTION_SLOTS = 12, 10, 10

-- PFUI_FOLDER=UpsiUI: the same files from a folder called UpsiUI (folder.lua); every check must hold in both
PFUI_RUN = os.getenv("PFUI_FOLDER") or "pfUI"
function GetAddOnInfo(name)
  if name == PFUI_RUN then return PFUI_RUN, "|cff33b3ffUpsi|cffffffffUI", "", 1, 1 end
  return nil
end
function GetAddOnMetadata(name, field)
  if name ~= PFUI_RUN then return nil end
  for line in io.lines(DIR .. "/" .. PFUI_RUN .. ".toc") do
    local _, _, k, v = string.find(line, "^## ([%w%-]+): (.*)$")
    if k == field then return v end
  end
end
function GetBuildInfo() return "1.12.1", "5875", "Sep 19 2006", 11200 end
function GetLocale() return "enUS" end
local mockUnitName = UnitName
function UnitName(u) if u == "player" then return "Tester" end return mockUnitName(u) end
function GetRealmName() return "OctoWoW" end
function GetCVar(n) return Mock.cvars and Mock.cvars[n] or "0" end
Mock.cvars = { gxResolution = "1920x1080", uiScale = "1", useUiScale = "1" }
function setglobal(k, v) _G[k] = v end
function GetScreenWidth() return 1920 end
function GetScreenHeight() return 1080 end
function GetNumAddOns() return 1 end
function debugstack() return "" end
function GetGameTime() return 13, 37 end
-- template children the client creates with "$parent" names
local TEMPLATE_CHILDREN = {
  UIDropDownMenuTemplate = { "Button", "Text", "Left", "Middle", "Right" },
  UICheckButtonTemplate = { "Text" },
}
local createFrame = CreateFrame
function CreateFrame(kind, name, parent, template)
  local f = createFrame(kind, name, parent, template)
  if name and template and TEMPLATE_CHILDREN[template] then
    for _, child in ipairs(TEMPLATE_CHILDREN[template]) do
      Mock.New(child == "Button" and "Button" or "FontString", name .. child, f)
    end
  end
  if template == "OptionsSliderTemplate" then f:SetThumbTexture("Interface\\Buttons\\UI-SliderBar-Button-Horizontal") end
  return f
end
-- the client's cooldown animation script (nameplate debuff icons use it)
function CooldownFrame_OnUpdateModel() end
-- shapeshift forms (the action bars' stance bar asks)
function GetNumShapeshiftForms() return 0 end
-- the client's level colour (unit frames with level colours)
function GetDifficultyColor() return { r = 1, g = .82, b = 0 } end
-- the client's colour tables (FrameXML)
ManaBarColor = { [0] = { r = 0, g = 0, b = 1 }, [1] = { r = 1, g = 0, b = 0 }, [2] = { r = 1, g = .5, b = .25 },
  [3] = { r = 1, g = 1, b = 0 }, [4] = { r = 0, g = 1, b = 1 } }
-- (1.12 has no class icon table: pfUI's env/tables.lua makes one, unless
-- the mock's ALL_CAPS stand-in is there first)
CLASS_ICON_TCOORDS = { WARRIOR = { 0, .25, 0, .25 }, MAGE = { .25, .49609375, 0, .25 }, ROGUE = { .49609375, .7421875, 0, .25 },
  DRUID = { .7421875, .98828125, 0, .25 }, HUNTER = { 0, .25, .25, .5 }, SHAMAN = { .25, .49609375, .25, .5 },
  PRIEST = { .49609375, .7421875, .25, .5 }, WARLOCK = { .7421875, .98828125, .25, .5 }, PALADIN = { 0, .25, .5, .75 } }
-- unit state the unit frame extras read
function UnitIsConnected(u) return 1 end
function UnitIsDead(u) return UnitIsDeadOrGhost(u) end
function UnitIsFriend(a, u) return not UnitIsEnemy(a, u) end
function UnitClassification(u) local e = Mock.units[u] return e and e.classification or "normal" end
UnitReactionColor = {}
for i = 1, 8 do UnitReactionColor[i] = { r = i < 4 and 1 or 0, g = i > 3 and 1 or 0, b = 0 } end
-- the client's debuff type colours (unit frame debuff borders)
DebuffTypeColor = { none = { r = .8, g = 0, b = 0 }, Magic = { r = .2, g = .6, b = 1 }, Curse = { r = .6, g = 0, b = 1 },
  Disease = { r = .6, g = .4, b = 0 }, Poison = { r = 0, g = .6, b = 0 } }
-- the minimap's border parts are textures in the client (no GetScale on 1.12)
for _, n in ipairs({ "MinimapBorderTop", "MiniMapMailBorder", "MiniMapBattlefieldBorder" }) do Mock.New("Texture", n) end
function UIDropDownMenu_SetWidth() end
function UIDropDownMenu_SetButtonWidth() end
function UIDropDownMenu_JustifyText() end
function UIDropDownMenu_SetSelectedID() end
function UIDropDownMenu_SetText() end
function UIDropDownMenu_Initialize() end
function UIDropDownMenu_AddButton() end
ITEM_QUALITY_COLORS = {}
for i = 0, 6 do ITEM_QUALITY_COLORS[i] = { r = 1, g = 1, b = 1, hex = "|cffffffff" } end
table.setn(ITEM_QUALITY_COLORS, 7)
FONT_COLOR_CODE_CLOSE = "|r"
-- (9 Nov 2026) what the chat module reads at start, so it starts here and its AddMessage is tested
UnitPopupMenus = { FRIEND = { "WHISPER", "GUILD_LEAVE", "CANCEL" }, PLAYER = {}, PARTY = {}, RAID = {} }
UnitPopupButtons = {}
for i = 1, 7 do
  local cf = _G["ChatFrame" .. i]
  if cf then cf.messageTypeList = i == 2 and { "COMBAT_A", "COMBAT_B", "SPELL_A", "SPELL_B", "SPELL_C", "SPELL_D" } or { "SAY", "GUILD" } cf.HookAddMessage = false local id = i cf.GetID = function() return id end end
-- (the mock answers any "Hook..." key with a stub method, so pfUI's chat thought it had hooked already)
end
-- the game's friends list (socialmod.lua; tests\friendgroups.lua)
function TEXT(s) return s end
FRIENDS_TO_DISPLAY, FRIENDS_NAME_LOCATION = 10, "ButtonTextNameLocation"
FRIENDS_LIST_TEMPLATE, FRIENDS_LIST_OFFLINE_TEMPLATE, FRIENDS_LEVEL_TEMPLATE = "%s - %s %s", "%s - Offline", "Level %s %s"
CreateFrame("Frame", "FriendsFrame", UIParent)
for i = 1, 10 do
  local b = CreateFrame("Button", "FriendsFrameFriendButton" .. i, FriendsFrame)
  b.SetID = function(self, id) self.idIs = id end
  b.GetID = function(self) return self.idIs or 0 end
  b:CreateFontString("FriendsFrameFriendButton" .. i .. "ButtonTextNameLocation")
  b:CreateFontString("FriendsFrameFriendButton" .. i .. "ButtonTextInfo")
  _G["FriendsFrameFriendButton" .. i .. "ButtonTextName"] = false
end
function FriendsList_Update() octoFriendsStock = (octoFriendsStock or 0) + 1 end
function FriendsFrameFriendButton_OnClick() octoFriendClicked = this:GetID() end
function UnitPopup_HideButtons() end
function UnitPopup_OnClick() end
-- the game's own placing of its frames (chat.lua wraps it; tests\chatstale.lua looks at what it was given)
function UIParent_ManageFramePositions()
  if not octoManageSeen then return end
  for name in pairs(UIPARENT_MANAGED_FRAME_POSITIONS or {}) do octoManageSeen[name] = true end
end
for _, n in ipairs({ "FCF_Close", "FCF_DockFrame", "FCF_DockUpdate", "FCF_SaveDock", "FCF_SelectDockFrame",
  "FCF_SetChatWindowFontSize", "FCF_SetLocked", "FCF_SetTabPosition", "FCF_SetWindowAlpha", "FCF_SetWindowColor",
  "FCF_SetWindowName", "FCF_UnDockFrame", "FCF_UpdateButtonSide", "FloatingChatFrame_Update",
  "UIFrameFadeRemoveFrame", "UIFrameFlashRemoveFrame", "UIFrameFadeIn", "UIFrameFadeOut", "UIFrameFlash" }) do
  if not rawget(_G, n) then _G[n] = function() end end
end
SELECTED_CHAT_FRAME = ChatFrame1
DOCKED_CHAT_FRAMES = { ChatFrame1 }
CHAT_FRAME_TEXTURES = { "Background", "TopLeftTexture", "BottomLeftTexture", "TopRightTexture", "BottomRightTexture",
  "LeftTexture", "RightTexture", "BottomTexture", "TopTexture" }
ChatTypeInfo = setmetatable({}, { __index = function(t, k) local v = { r = 1, g = 1, b = 1, id = 0 } rawset(t, k, v) return v end })

-- modules that must start cleanly (the octo ones, as they are added)
local MUST_LOAD = { "dll-extras", "dll-options", "octobg-info", "coffee", "macroicons", "addonskin", "themes", "mcrunes", "bosstimers", "cursor", "cursor-options", "gcdbar", "gcdbar-options", "octolink", "octoboards", "octoboards-window", "transports", "tooltip-extras", "tooltip-options", "unitframes-blizz", "unlock", "gui", "qol-options", "firstrun", "share", "meters", "meters-clog", "meters-threat", "meters-window", "minigames", "minigames-options", "meters-capi", "sct", "octo-options", "octo-new", "sct-options", "keymap", "keybinds",
  "nameplates", "plates", "plates-options", "sct-preview", "actionbar", "actionbar-octo", "actionbar-options",
  "unitframes-options", "unitframes-clean", "unitframes-looks", "unitframes-octo", "castbar-options", "meters-options", "meters-breakdown", "meters-test", "plates-fx", "combo", "combo-options", "professions-octo", "professions-missing", "professions-profit", "enchantwork", "enchantwork-options", "octorank", "octorank-timer", "octorank-options", "octoloot", "octoloot-options", "chat-options", "chat-plus", "chat-history", "chat-whispers", "chat-bar", "chat-raid", "adverts", "swing", "swing-options",
  "minimap", "minimap-style", "minimap-options", "buffs-options", "gear", "gear-sheet", "gear-slots", "gear-options", "gear-events", "gear-queue", "gear-specs", "talentplan", "talentplan-options", "octo-context", "octo-layouts", "bags-octo", "bags-options", "bagcategories", "bagcategories-options", "raidtools", "consumes", "consumes-options", "cdm", "cdm-options", "dots", "dots-target", "dots-options", "rinse", "rinse-options", "octototems", "octototems-options", "bulwark", "bulwark-options", "flight", "flight-options", "framefade", "framefade-options", "honor", "charframe", "honor-options", "auction", "auction-ledger", "auction-window", "auction-options", "octolazy", "octolazy-options", "perf", "perf-options", "movers", "movers-options", "perf-window", "perf-checkup", "autoattack", "escapefix", "octoshare", "octoshare-feeds", "octoshare-alts", "octoshare-groupgear", "octoshare-options" }

-- ---------------------------------------------------------------- load

-- pfquest\ (pfQuest built in, 9 Nov 2026): its biggest data files pass the
-- game's Lua 5.0 but not this Lua's constant limit; tests\pfquest.lua checks it
-- (5 Dec 2026) ondemand\UpsiUI_Client builds only the client's own game text; the tests check every language
PFUI_ALL_LOCALES = true
local files = Mock.Files(DIR, PFUI_RUN .. ".toc", function(p) return string.find(p, "^pfquest/") end)
ok(table.getn(files) > 100, "toc lists UpsiUI's files (got " .. table.getn(files) .. ")")
-- Lua 5.0 reads an unknown escape like "\+" as "+"; LuaJIT refuses it
local function load50(path)
  local h = io.open(path, "rb")
  local src = h:read("*a")
  h:close()
  src = string.gsub(src, "\\(.)", function(c)
    if string.find(c, "^[abfnrtv\\\"'%d\r\n%[%]]$") then return "\\" .. c end
    return c
  end)
  return loadstring(src, "@" .. path)
end

-- pfUI.lua swaps the global error() for a chat printer; keep the real one
local realError = error
function seterrorhandler(fn) Mock.errorhandler = fn end

-- Any other CamelCase global the client would have (SystemFont, ActionButton1,
-- ClearTutorials...) becomes a stand-in widget that can also be called.
-- Names pfUI tests to detect an API or client build stay nil.
local NOT_IN_CLIENT = {
  UnitCastingInfo = 1, UnitChannelInfo = 1, GetUnitGUID = 0, SUPERWOW_VERSION = 1, SpellInfo = 0,
  UnitBuff = 0, GetNampowerVersion = 0, C_Timer = 1, GetItemStats = 1, CombatLogGetCurrentEventInfo = 1,
  GetSpecialization = 1, InCombatLockdown = 1, UnitXP = 0, QueueSpellByName = 1, Bagnon = 1,
  -- Blizzard_CombatText (LoadOnDemand) and SuperAPI exist only once loaded
  CombatText = 1, CombatText_AddMessage = 1, CombatText_UpdateDisplayedMessages = 1, SuperAPI = 1,
}
setmetatable(_G, { __index = function(t, k)
  if type(k) ~= "string" or NOT_IN_CLIENT[k] then return nil end
  -- FrameXML constants: counts (loop limits) are small numbers, the rest are
  -- global strings such as ERR_* / LOOT_* patterns
  if string.find(k, "^[A-Z][A-Z0-9_]+$") then
    if string.find(k, "VERSION") then return nil end
    local v = k
    if string.find(k, "NUM") or string.find(k, "MAX") or string.find(k, "DISPLAY") or string.find(k, "PER_")
      or string.find(k, "COUNT") or string.find(k, "SHOWN") then v = 2 end
    rawset(t, k, v)
    return v
  end
  if not string.find(k, "^[A-Z][a-z]") then return nil end
  if string.find(k, "^pf") then return nil end
  local w = Mock.New("Frame", k)
  rawset(t, k, w)
  return w
end })
getmetatable(Mock.New("Frame")).__call = function() return nil end
-- (24 Nov 2026) CreateFont for octorank\UI.lua (OctoRank's window builds its fonts at load)
if not rawget(_G, "CreateFont") then
  rawset(_G, "CreateFont", function(name)
    local f = Mock.New("Frame", name)
    if name then rawset(_G, name, f) end
    return f
  end)
end
if os.getenv("PFUI_FRAMEPROF") == "raid" or os.getenv("PFUI_FRAMEPROF") == "leak" then rawset(_G, "GetBindingText", function(k) return k or "" end) end
function geterrorhandler() return Mock.errorhandler or print end

-- (18 Nov 2026) PFUI_MEMPROF=1: memory each file and each module start keeps (after a full collect), the
-- biggest printed at the end - out-of-memory crashes in the graphics wrapper (d3d9.dll memset near 0)
local MEMPROF = os.getenv("PFUI_MEMPROF") and {}
-- (26 Nov 2026, Wolfahrt: loading screens take "a looong time") PFUI_TIMEPROF=1: the time each file and module start takes
local TIMEPROF = os.getenv("PFUI_TIMEPROF") and {}
local function MemNow() collectgarbage("collect") collectgarbage("collect") return collectgarbage("count") end
-- (24 Dec 2026) PFUI_MADE=<how many lines>: how many frames, textures and texts each file and module start makes (a window
-- built at login that nobody opens costs the client memory and login time)
-- (PFUI_MADE_BY=<module>: by the line of the module's file that asked for them)
local MADE = os.getenv("PFUI_MADE") and {}
local madeBy, madeAt = os.getenv("PFUI_MADE_BY"), {}
-- (24 Dec 2026) PFUI_SWAP="modules/dots.lua=C:/old/dots.lua;...": another copy of a file in its place, and PFUI_DO=<file>: run
-- that once everything has started, then end - to compare what an old and a new version do
local swap = {}
for f, with in string.gfind(os.getenv("PFUI_SWAP") or "", "([^=;]+)=([^;]+)") do swap[f] = with end
for _, f in ipairs(files) do
  local t0 = TIMEPROF and os.clock()
  local before = MEMPROF and MemNow()
  local fn, err = load50(swap[f] or (DIR .. "/" .. f))
  ok(fn, "parses: " .. f .. " " .. tostring(err))
  if fn then
    local good, e = pcall(fn)
    ok(good, "runs: " .. f .. " " .. tostring(e))
  end
  if MEMPROF then table.insert(MEMPROF, { f, MemNow() - before }) end
  if TIMEPROF then table.insert(TIMEPROF, { f, os.clock() - t0 }) end
end
error = realError

ok(pfUI and pfUI.version, "UpsiUI table exists")

-- pfUI's loader (pfUI.lua Start) reports a module that fails through the
-- error handler and goes on with the rest: note which module it was
local failedModules = {}
local LoadModule, LoadSkin = pfUI.LoadModule, pfUI.LoadSkin
local starting
local pfErrorHandler = Mock.errorhandler
seterrorhandler(function(msg)
  if starting then failedModules[starting] = msg end
end)
function pfUI:LoadModule(m)
  starting = m
  local before = MEMPROF and MemNow()
  local t0 = TIMEPROF and os.clock()
  local made0 = Mock.made or 0
  if madeBy == m then
    Mock.onMade = function(kind)
      local at, i = "?", 3
      while i < 14 do
        local d = debug.getinfo(i, "Sl")
        if not d then break end
        if string.find(d.short_src, "modules/", 1, true) then at = (at == "?" and "" or at .. " < ") .. string.gsub(d.short_src, "^.*/", "") .. ":" .. d.currentline end
        i = i + 1
      end
      madeAt[at] = (madeAt[at] or 0) + 1
    end
  end
  LoadModule(self, m)
  if MADE and Mock.made > made0 then table.insert(MADE, { m, Mock.made - made0 }) end
  Mock.onMade = nil
  if MEMPROF then table.insert(MEMPROF, { "module " .. m, MemNow() - before }) end
  if TIMEPROF then table.insert(TIMEPROF, { "module " .. m, os.clock() - t0 }) end
  starting = nil
end
function pfUI:LoadSkin(s)
  starting = "skin_" .. s
  LoadSkin(self, s)
  starting = nil
end

local memStart = MEMPROF and MemNow()
-- (4 Dec 2026) the languages not in use are dropped at login (pfUI.lua GetEnvironment): kept here for the
-- translation tests further down, put back after the check
local allTranslations, allLocales = {}, {}
do
  local read, e, a = dofile(DIR .. "/tests/langaddon.lua"), _G.event, _G.arg1
  ok(pfUI_translation.ruRU == nil and pfUI_locale.deDE == nil, "no other language is read with UpsiUI itself")
  read("UpsiUI_Client")
  for _, l in ipairs({ "deDE", "esES", "frFR", "huHU", "koKR", "ruRU", "zhCN", "zhTW" }) do
    pfUI.langpick, pfUI_translation[l] = l, {}
    ok(read("UpsiUI_" .. l), l .. " has its add-on")
  end
  pfUI.langpick, _G.event, _G.arg1 = nil, e, a
end
for k, v in pairs(pfUI_translation) do allTranslations[k] = v end
for k, v in pairs(pfUI_locale) do allLocales[k] = v end
for k in pairs(pfUI.LANGS) do pfUI_translation[k], pfUI_locale[k] = nil, nil end
-- (15 Dec 2026) a new character starts with every extra part off (pfUI.PARTS): counted here, but kept on so every
-- module and page below can be tested
local realSetPart, partsOff = pfUI.SetPart, 0
if not os.getenv("PFUI_NEWPLAYER") then -- (PFUI_NEWPLAYER=1: the extras really off, for measuring)
pfUI.SetPart = function(p, on) if not on then partsOff = partsOff + 1 end end
end
pfUI.keepStarts = true
-- (24 Dec 2026) PFUI_SAVES=<a COPY of SavedVariables\pfUI.lua>;<a character's>: log in with a real save (for measuring)
for path in string.gfind(os.getenv("PFUI_SAVES") or "", "[^;]+") do
  local h = assert(io.open(path, "rb"))
  assert(loadstring(h:read("*a"), "save"))()
  h:close()
end
if os.getenv("PFUI_LANG") then
  _G.pfUI_config = _G.pfUI_config or {}
  pfUI_config.global = pfUI_config.global or {}
  pfUI_config.global.language = os.getenv("PFUI_LANG")
  _G.LoadAddOn = dofile("tests/langaddon.lua")
end
-- (26 Dec 2026) UpsiQuest switched off, with its own chat hook: tests\questoff.lua and nothing else
local questOff = os.getenv("PFUI_QUESTOFF") and dofile("tests/questoff.lua")
if questOff then questOff.Before() end
-- (25 Dec 2026) the chat translator, an add-on of its own (ondemand\UpsiUI_Translate), as the game would load it
if not os.getenv("PFUI_LANG") then
  local load, was = dofile("tests/langaddon.lua"), rawget(_G, "LoadAddOn")
  _G.LoadAddOn = function(name, a) if name == "UpsiUI_Translate" then return load(name) end if was then return was(name, a) end end
end
Mock.Fire("ADDON_LOADED", PFUI_RUN)
pfUI.SetPart = realSetPart
if questOff then
  checks, fails = 0, 0
  questOff.After(ok)
  print(string.format("questoff: %d checks, %d failed", checks, fails))
  os.exit(fails > 0 and 1 or 0)
end
ok(partsOff == table.getn(pfUI.PARTS), "a new character starts with every extra part off (" .. partsOff .. ")")
-- (24 Dec 2026, Bread: "instead of having everything turned on from the start") the newer extras too, and after a reset
ok(pfUI_config.chat.adverts.enable == "0" and pfUI_config.bosstimers.enable == "0", "a new character: adverts and boss timers off")
do
  local was = pfUI_config
  _G.pfUI_config = pfUI.octo.Profile()
  pfUI:LoadConfig()
  pfUI.PartsOff()
  local on = 0
  for _, p in ipairs(pfUI.PARTS) do if pfUI.PartOn(p) then on = on + 1 end end
  _G.pfUI_config = was
  local h = io.open("modules/gui.lua", "rb")
  local _, calls = string.gsub(h:read("*a"), "pfUI:LoadConfig%(%)%s+pfUI%.PartsOff%(%)", "")
  h:close()
  ok(on == 0 and calls == 2, "settings reset: every extra off as well (" .. on .. ", " .. calls .. ")")
end
ok(pfUI_translation.ruRU == nil and pfUI_translation.zhTW == nil and pfUI_locale.frFR == nil and pfUI_locale.enUS
  and allTranslations.ruRU and allLocales.frFR, "unused languages dropped at login (client enUS)")
if MADE then
  table.sort(MADE, function(a, b) return a[2] > b[2] end)
  print("MADE at login: " .. Mock.made .. " frames, textures and texts")
  local at = {}
  for k, v in pairs(madeAt) do table.insert(at, { k, v }) end
  table.sort(at, function(a, b) return a[2] > b[2] end)
  for i = 1, math.min(40, table.getn(at)) do print(string.format("MADE-BY %6d  %s", at[i][2], at[i][1])) end
  for i = 1, math.min(tonumber(os.getenv("PFUI_MADE")) or 40, table.getn(MADE)) do print(string.format("MADE %6d  %s", MADE[i][2], MADE[i][1])) end
  os.exit(0)
end
if os.getenv("PFUI_MEMWALK") then octo_dir = DIR dofile(DIR .. "/tests/memwalk.lua") os.exit(0) end
if os.getenv("PFUI_DO") then octo_dir = DIR dofile(os.getenv("PFUI_DO")) os.exit(0) end
octo_dir, octo_ok, octo_files = DIR, ok, files
dofile(DIR .. "/tests/waste.lua") -- (what login must not make or read again)
for k, v in pairs(allTranslations) do pfUI_translation[k] = v end
for k, v in pairs(allLocales) do pfUI_locale[k] = v end
if MEMPROF then
  table.sort(MEMPROF, function(a, b) return a[2] > b[2] end)
  local total = 0
  for _, e in ipairs(MEMPROF) do total = total + e[2] end
  print(string.format("MEMPROF total %.1f MB (all files + module starts), after ADDON_LOADED %.1f MB now",
    total / 1024, MemNow() / 1024))
  for i = 1, math.min(40, table.getn(MEMPROF)) do print(string.format("MEMPROF %8.0f KB  %s", MEMPROF[i][2], MEMPROF[i][1])) end
end
if TIMEPROF then
  table.sort(TIMEPROF, function(a, b) return a[2] > b[2] end)
  local total = 0
  for _, e in ipairs(TIMEPROF) do total = total + e[2] end
  print(string.format("TIMEPROF total %.0f ms (all files + module starts)", total * 1000))
  for i = 1, math.min(30, table.getn(TIMEPROF)) do print(string.format("TIMEPROF %7.1f ms  %s", TIMEPROF[i][2] * 1000, TIMEPROF[i][1])) end
end
-- (26 Nov 2026, Wolfahrt's /pfload: 1.2 s of module starts) options pages wait until the options window first opens
do
  local waiting = pfUI.deferred and table.getn(pfUI.deferred) or 0
  ok(waiting >= 20, "options page modules wait at login (" .. waiting .. ")")
  local kept = true
  for _, m in ipairs(pfUI.deferred or {}) do if pfUI.DEFER_KEEP[m] then kept = false end end
  ok(kept, "the options modules others call at run time are not among them")
  -- and the 40 raid frames wait until first wanted
  local rf = pfUI.uf and pfUI.uf.raid
  if rf and rf.Build then
    ok(not rf.built and rawget(rf, 1) == nil and _G.pfRaidCluster:GetWidth() > 10, "solo: no raid frames made at login, the cluster box sized")
    rf:Build()
    ok(rf.built and rf[1] and rf[40], "wanted: all raid frames made")
  end
end
seterrorhandler(pfErrorHandler)
ok(Mock.errorhandler == pfErrorHandler, "UpsiUI's error handler back")
ok(pfUI.bootup == nil, "bootup finished")
ok(pfUI.version.string == "5.5.4", "upstream version read from the toc (" .. tostring(pfUI.version.string) .. ")")

-- (4 Dec 2026, "superoptimize") PFUI_FRAMEPROF=1: every OnUpdate script that runs at login, run 600 frames at 60 fps;
-- the garbage (KB) and time each makes, worst first. Garbage per frame = the collector's pauses (hitches) in game.
if os.getenv("PFUI_FRAMEPROF") then
  rawset(_G, "VIEWABLE_ACTION_BAR_PAGES", { 1, 1, 1, 1, 1, 1 })
  pcall(Mock.Fire, "PLAYER_ENTERING_WORLD")
  pcall(Mock.Tick, 1, 1 / 60)
  -- (two halves, to run side by side: "count" = only the exact counts, anything else = only garbage and time)
  -- (22 Dec 2026) "raid" = a 40-player fight instead (raidprof.lua)
  -- ("leak" = a whole evening of fights, then what only ever grew: leakwalk.lua)
  local RAID = os.getenv("PFUI_FRAMEPROF") == "raid" or os.getenv("PFUI_FRAMEPROF") == "leak"
  local COUNTONLY = os.getenv("PFUI_FRAMEPROF") == "count" or RAID
  local rows = {}
  local list = {}
  for _, f in ipairs(Mock.frames) do
    if f.scripts.OnUpdate and f:IsVisible() then table.insert(list, f) end
  end
  -- action button full updates per script (a queue refilled every frame shows here)
  if os.getenv("PFUI_FRAMEPROF_NORANGE") then C = pfUI_config C.bars.glowrange = "0" end
  local fulls = 0
  if pfUI.bars and pfUI.bars.ButtonFullUpdate then
    local full = pfUI.bars.ButtonFullUpdate
    pfUI.bars.ButtonFullUpdate = function(b) fulls = fulls + 1 return full(b) end
  end
  for _, f in ipairs(RAID and {} or list) do
    fulls = 0
    local fn = f.scripts.OnUpdate
    local info = debug.getinfo(fn, "S")
    local where = (info and info.short_src or "?") .. ":" .. tostring(info and info.linedefined)
    -- warm-up: first runs build things (textures, caches) - kept memory, not garbage
    for _ = 1, 60 do
      Mock.now = Mock.now + 1 / 60
      Mock.clock = Mock.clock + 1 / 60
      if not f:IsVisible() or f.scripts.OnUpdate ~= fn then break end
      if not pcall(Mock.Run, f, "OnUpdate", 1 / 60) then break end
    end
    collectgarbage("collect")
    collectgarbage("stop")
    local m0, c0 = collectgarbage("count"), os.clock()
    for _ = 1, COUNTONLY and 0 or 600 do
      Mock.now = Mock.now + 1 / 60
      Mock.clock = Mock.clock + 1 / 60
      if not f:IsVisible() or f.scripts.OnUpdate ~= fn then break end
      local good = pcall(Mock.Run, f, "OnUpdate", 1 / 60)
      if not good then break end
    end
    local kb, ms = collectgarbage("count") - m0, (os.clock() - c0) * 1000
    collectgarbage("restart")
    table.insert(rows, { where = where, name = (f.name or (f.GetName and f:GetName()) or "?") .. (fulls > 0 and (" full=" .. fulls) or ""), kb = kb, ms = ms })
  end
  -- (21 Dec 2026) the clock ticks in whole ms: exact counts instead. Per second of play (60 frames): Lua instructions
  -- (thousands) and calls into the game (the mock's functions), worst first; then the same per combat event
  local jitOff = rawget(_G, "jit") and jit.off
  if jitOff then jitOff() jit.flush() end
  local isMock = {}
  -- (looking up a field a frame does not have, or an unknown global, runs a function here; in the game it does not)
  local look = {}
  for _, t in ipairs({ _G, Mock.frames[1] }) do
    local mt = getmetatable(t)
    if mt and type(mt.__index) == "function" then look[mt.__index] = true end
  end
  local function Count(run)
    if not COUNTONLY then return 0, 0 end
    local ops, calls = 0, 0
    -- (the harness itself, this file included, counts as the game: only what pfUI's own code does is added up)
    local function Game(level)
      local i = debug.getinfo(level + 1, "f")
      local fn = i and i.func
      if not fn then return true end
      local m = isMock[fn]
      if m == nil then
        i = debug.getinfo(level + 1, "S")
        m = i.what == "C" or string.find(i.short_src, "tests/", 1, true) ~= nil or string.find(i.short_src, "[builtin", 1, true) ~= nil or string.find(i.short_src, "[string", 1, true) ~= nil
        isMock[fn] = m
      end
      return m
    end
    debug.sethook(function(why)
      if why == "count" then
        if not Game(2) then
          ops = ops + 20
          if octo_ops then
            local i = debug.getinfo(2, "Sl")
            local at = i.short_src .. ":" .. i.currentline
            octo_ops[at] = (octo_ops[at] or 0) + 20
          end
        end
        return
      end
      if Game(2) and not Game(3) and not look[debug.getinfo(2, "f").func] then
        calls = calls + 1
        if octo_lines then
          local i = debug.getinfo(3, "Sl")
          local at = i.short_src .. ":" .. i.currentline
          octo_lines[at] = (octo_lines[at] or 0) + 1
        end
      end
    end, "c", 20)
    run()
    debug.sethook()
    return ops, calls
  end
  octo_count = Count
  if RAID then dofile(DIR .. "/tests/raidprof.lua") os.exit(0) end
  local FPS = tonumber(os.getenv("PFUI_FRAMEPROF_FPS")) or 60
  local crow, tops, tcalls = {}, 0, 0
  for _, f in ipairs(list) do
    local fn = f.scripts.OnUpdate
    if fn and f:IsVisible() then
      -- (PFUI_FRAMEPROF_WHO=<frame name>: which lines of it call the game, how often a second)
      local who = os.getenv("PFUI_FRAMEPROF_WHO")
      octo_lines = who and f.name == who and {} or nil
      octo_ops = octo_lines and {} or nil
      local ops, calls = Count(function()
        for _ = 1, FPS do
          Mock.now = Mock.now + 1 / FPS
          Mock.clock = Mock.clock + 1 / FPS
          if f.scripts.OnUpdate ~= fn or not pcall(Mock.Run, f, "OnUpdate", 1 / FPS) then break end
        end
      end)
      for at, n in pairs(octo_lines or {}) do if n >= 10 then print(string.format("COUNTPROF-L %5d  %s", n, at)) end end
      for at2, n in pairs(octo_ops or {}) do if n >= 3000 then print(string.format("COUNTPROF-O %6d  %s", n, at2)) end end
      octo_ops = nil
      octo_lines = nil
      local info = debug.getinfo(fn, "S")
      if f.octoEvery then info = debug.getinfo(f.octoEvery, "S") info.short_src = "every " .. info.short_src end
      tops, tcalls = tops + ops, tcalls + calls
      table.insert(crow, { ops = ops, calls = calls, name = f.name or "?", where = info.short_src .. ":" .. info.linedefined })
    end
  end
  -- (22 Dec 2026) the parts on the shared clock, each for a second of its own
  local keepAt = {}
  for _, j in ipairs(pfUI.api.libclient.jobs) do
    local f, fn = j.frame, j.frame.octoEvery
    if fn and f:IsVisible() then
      local who = os.getenv("PFUI_FRAMEPROF_WHO")
      local info = debug.getinfo(fn, "S")
      local at = info.short_src .. ":" .. info.linedefined
      octo_lines = who and string.find(at, who, 1, true) and {} or nil
      octo_ops = octo_lines and {} or nil
      local ops, calls = Count(function()
        for _ = 1, math.max(1, math.floor(1 / j.secs + .5)) do
          Mock.now, Mock.clock = Mock.now + math.max(j.secs, .001), Mock.clock + j.secs
          if not pcall(Mock.Run, f, "OnUpdate", j.secs) then break end
        end
      end)
      if j.secs > 1 then ops, calls = ops / j.secs, calls / j.secs end
      for at2, n in pairs(octo_lines or {}) do if n >= 5 then print(string.format("COUNTPROF-L %5d  %s", n, at2)) end end
      for at2, n in pairs(octo_ops or {}) do if n >= 300 then print(string.format("COUNTPROF-O %6d  %s", n, at2)) end end
      octo_ops = nil
      octo_lines = nil
      table.insert(crow, { ops = ops, calls = calls, name = (f.name or "?") .. string.format(" (%.2f s)", j.secs), where = "clock " .. at })
    end
  end
  table.sort(crow, function(a, b) return a.ops + a.calls * 20 > b.ops + b.calls * 20 end)
  print(string.format("COUNTPROF idle, a second: %.0fk instructions, %.0f game calls, %d scripts", tops / 1000, tcalls, table.getn(crow)))
  for i = 1, math.min(tonumber(os.getenv("PFUI_FRAMEPROF_N") or 40), table.getn(crow)) do
    local r = crow[i]
    print(string.format("COUNTPROF %8.1fk %7.0f calls  %-28s %s", r.ops / 1000, r.calls, r.name, r.where))
  end

  table.sort(rows, function(a, b) return a.kb > b.kb end)
  local tkb, tms = 0, 0
  for _, r in ipairs(rows) do tkb = tkb + r.kb tms = tms + r.ms end
  print(string.format("FRAMEPROF %d OnUpdate scripts, 600 frames: %.0f KB garbage, %.0f ms", table.getn(rows), tkb, tms))
  for i = 1, math.min(35, table.getn(rows)) do
    local r = rows[i]
    print(string.format("FRAMEPROF %8.1f KB %7.1f ms  %-28s %s", r.kb, r.ms, tostring(r.name), r.where))
  end
  table.sort(rows, function(a, b) return a.ms > b.ms end)
  for i = 1, math.min(15, table.getn(rows)) do
    local r = rows[i]
    print(string.format("FRAMEPROF-T %7.1f ms %8.1f KB  %-28s %s", r.ms, r.kb, tostring(r.name), r.where))
  end

  -- a fight: common combat events, each through every handler on its own (300 rounds); garbage and time per handler
  local FIGHT = {
    { "CHAT_MSG_COMBAT_SELF_HITS", "You hit Defias Thug for 45." },
    { "CHAT_MSG_SPELL_SELF_DAMAGE", "Your Fireball hits Defias Thug for 312." },
    { "CHAT_MSG_COMBAT_CREATURE_VS_SELF_HITS", "Defias Thug hits you for 12." },
    { "CHAT_MSG_SPELL_PERIODIC_CREATURE_DAMAGE", "Defias Thug suffers 30 Fire damage from your Immolate." },
    { "CHAT_MSG_COMBAT_PARTY_HITS", "Lobo hits Defias Thug for 88." },
    { "CHAT_MSG_SPELL_PARTY_DAMAGE", "Lobo's Sinister Strike hits Defias Thug for 140." },
    { "CHAT_MSG_SPELL_SELF_BUFF", "Your Flash Heal heals Lobo for 400." },
    { "CHAT_MSG_SPELL_PERIODIC_SELF_BUFFS", "You gain Renew." },
    { "UNIT_HEALTH", "target" }, { "UNIT_HEALTH", "player" }, { "UNIT_HEALTH", "party1" },
    { "UNIT_MANA", "player" }, { "UNIT_AURA", "player" }, { "UNIT_AURA", "target" },
    { "UNIT_COMBAT", "target", "WOUND", "", 45, 1 },
    { "ACTIONBAR_UPDATE_COOLDOWN" }, { "ACTIONBAR_UPDATE_USABLE" }, { "SPELL_UPDATE_COOLDOWN" },
    { "PLAYER_TARGET_CHANGED" },
  }
  local erows = {}
  for _, e in ipairs(FIGHT) do
    local ev = e[1]
    for _, f in ipairs(Mock.frames) do
      local fn = f.events[ev] and f.scripts.OnEvent
      if fn then
        local function Once()
          this, event, arg1, arg2, arg3, arg4, arg5 = f, ev, e[2], e[3], e[4], e[5], e[6]
          local good = pcall(fn)
          this, event, arg1, arg2, arg3, arg4, arg5 = nil, nil, nil, nil, nil, nil, nil
          return good
        end
        for _ = 1, 20 do Once() end
        collectgarbage("collect")
        collectgarbage("stop")
        local m0, c0 = collectgarbage("count"), os.clock()
        for _ = 1, COUNTONLY and 0 or 300 do if not Once() then break end end
        local kb, ms = collectgarbage("count") - m0, (os.clock() - c0) * 1000
        collectgarbage("restart")
        local ops, calls = octo_count(function() for _ = 1, 10 do Once() end end)
        local info = debug.getinfo(fn, "S")
        table.insert(erows, { ev = ev, kb = kb, ms = ms, ops = ops / 10, calls = calls / 10,
          name = tostring(f.name or "?"), where = (info and info.short_src or "?") .. ":" .. tostring(info and info.linedefined) })
      end
    end
  end
  table.sort(erows, function(a, b) return a.kb > b.kb end)
  local ekb, ems = 0, 0
  for _, r in ipairs(erows) do ekb = ekb + r.kb ems = ems + r.ms end
  print(string.format("EVENTPROF %d handler runs x300: %.0f KB garbage, %.0f ms", table.getn(erows), ekb, ems))
  for i = 1, math.min(40, table.getn(erows)) do
    local r = erows[i]
    print(string.format("EVENTPROF %8.1f KB %7.1f ms  %-38s %-24s %s", r.kb, r.ms, r.ev, r.name, r.where))
  end
  local per = {}
  for _, r in ipairs(erows) do
    per[r.ev] = per[r.ev] or { ops = 0, calls = 0, n = 0 }
    per[r.ev].ops, per[r.ev].calls, per[r.ev].n = per[r.ev].ops + r.ops, per[r.ev].calls + r.calls, per[r.ev].n + 1
  end
  for ev, p in pairs(per) do print(string.format("COUNTPROF-E %-42s %7.0f instructions %5.0f calls %3d handlers", ev, p.ops, p.calls, p.n)) end
  table.sort(erows, function(a, b) return a.ops + a.calls * 20 > b.ops + b.calls * 20 end)
  for i = 1, math.min(40, table.getn(erows)) do
    local r = erows[i]
    print(string.format("COUNTPROF-H %7.0f instructions %5.0f calls  %-38s %-22s %s", r.ops, r.calls, r.ev, r.name, r.where))
  end
  table.sort(erows, function(a, b) return a.ms > b.ms end)
  for i = 1, math.min(20, table.getn(erows)) do
    local r = erows[i]
    print(string.format("EVENTPROF-T %7.1f ms %8.1f KB  %-38s %-24s %s", r.ms, r.kb, r.ev, r.name, r.where))
  end
  os.exit(0) -- (measured on a client run hot: the checks below want a fresh one)
end
ok(string.find(tostring(pfUI.version.octo), "^%d+%.%d+%.%d+$") and pfUI.version.octo ~= "0.0.0","octo version read from X-Octo-Version (" .. tostring(pfUI.version.octo) .. ")")
ok(pfUI_config and pfUI_config.appearance, "config built")

-- (every colour picker the Octo pages make, for the colour check near the end)
if pfUI.octoui and pfUI.octoui.W then
  OCTO_COLOR_GETS = {}
  local W0 = pfUI.octoui.W
  local made = W0.Color
  W0.Color = function(p, label, desc, get, set)
    table.insert(OCTO_COLOR_GETS, { get = get, label = label })
    return made(p, label, desc, get, set)
  end
  -- (colours in a grid of their own: actionbar-options.lua Grid)
  W0.ColorMade = function(label, get) table.insert(OCTO_COLOR_GETS, { get = get, label = label }) end
end

-- ---------------------------------------------------------------- phase 1: Octo look
local look = pfUI.octo.look
ok(pfUI_profiles["Octo"], "Octo profile registered")
ok(pfUI_config.appearance.border.default == "1", "fresh install uses the Octo profile (1px border)")
ok(pfUI_config.unitframes.player.bartexture == pfUI_DIR .. "img\\bar_elvui", "fresh install: ElvUI bar texture")
ok(pfUI_config.appearance.accent.mode == "class", "accent default is class colour")
ok(pfUI_config.unitframes.player.width ~= nil, "Octo profile keeps a full config (defaults filled)")

-- the look only touches appearance keys: an existing layout keeps its positions/sizes
local old = { unitframes = { player = { width = "300", bartexture = "x" } }, appearance = { border = { default = "3" } },
              position = { pfPlayer = { xpos = 10, ypos = 20 } } }
pfUI.octo.ApplyLook(old)
ok(old.unitframes.player.width == "300", "ApplyLook keeps sizes")
ok(old.position.pfPlayer.xpos == 10, "ApplyLook keeps positions")
ok(old.unitframes.player.bartexture == pfUI_DIR .. "img\\bar_elvui", "ApplyLook sets the bar texture")
ok(old.appearance.border.default == "1", "ApplyLook sets 1px borders")
for _, path in pairs({ look.global.font_default, look.global.font_unit, look.unitframes.player.bartexture }) do
  local file = string.gsub(string.gsub(path, "^" .. pfUI_DIR, ""), "\\", "/")
  local h = io.open(DIR .. "/" .. file, "rb") or io.open(DIR .. "/" .. file .. ".tga", "rb")
  ok(h, "look file exists: " .. file)
  if h then h:close() end
end

-- accent colour
local cr, cg, cb = pfUI.api.GetAccentColor()
ok(cr == RAID_CLASS_COLORS[select(2, UnitClass("player"))].r, "accent = class colour by default")
pfUI_config.appearance.accent.mode = "custom"
pfUI_config.appearance.accent.color = "0.1,0.2,0.3,1"
cr, cg, cb = pfUI.api.GetAccentColor()
ok(cr == 0.1 and cg == 0.2 and cb == 0.3, "custom accent colour")
pfUI_config.appearance.accent.mode = "class"

-- ---------------------------------------------------------------- phase 2: layout mode
ok(SlashCmdList.PFMOVEUI and SLASH_PFMOVEUI1 == "/moveui", "/moveui registered")
local U = pfUI.unlock
if U and U.bar then
  -- pfUI's own frames need more of the client than the mock has: use two plain ones
  local realMovables = pfUI.movables
  pfUI.movables = { pfTestOne = CreateFrame("Frame", "pfTestOne", UIParent), pfTestTwo = CreateFrame("Frame", "pfTestTwo", UIParent) }
  pfUI.gui:Hide()
  SlashCmdList.PFMOVEUI("")
  ok(U:IsShown(), "/moveui opens layout mode")
  ok(U.grids and U.grids[128], "grid drawn at the default size")
  ok(pfUI_config.unlock.helpseen == "1", "help shown once")
  ok(U.bar.snap:GetChecked(), "snap box ticked by default")
  U.bar.gridless:GetScript("OnClick")()
  ok(pfUI_config.unlock.gridsize == "64", "grid '-' makes bigger cells (" .. pfUI_config.unlock.gridsize .. ")")
  ok(U.grids[64] and U.grids[64]:IsShown() and not U.grids[128]:IsShown(), "only the new grid shows")
  U.bar.gridmore:GetScript("OnClick")()
  ok(pfUI_config.unlock.gridsize == "128", "grid '+' goes back")

  -- snapping: two frames with real geometry (UIParent units, scale 1)
  local function Box(name, l, b, w, h)
    local f = CreateFrame("Frame", name, UIParent)
    f.GetLeft = function() return l end
    f.GetRight = function() return l + w end
    f.GetBottom = function() return b end
    f.GetTop = function() return b + h end
    f.GetEffectiveScale = function() return 1 end
    return f
  end
  local saved = pfUI.movables
  local a = Box("pfTestA", 403, 300, 100, 40)   -- 3 px right of B's right edge
  local b = Box("pfTestB", 200, 500, 200, 40)
  pfUI.movables = { pfTestA = a, pfTestB = b }
  U.selection = { a }
  -- snapping uses the outer edges (frame + border) so the boxes sit flush
  local _, bd = pfUI.api.GetBorderSize()
  local function near(v, want) return v and abs(v - want) < .001 end
  local dx, dy, xline, yline = U.GetSnap(a)
  ok(near(dx, -3 + 2*bd) and near(xline, 400 + bd), "snaps A's outer left onto B's outer right (dx " .. tostring(dx) .. ")")
  -- centre: A centred 5 px off the screen's vertical centre line
  a = Box("pfTestA", 1920/2 - 50 + 5, 123, 100, 40)
  pfUI.movables = { pfTestA = a }
  U.selection = { a }
  dx, dy, xline = U.GetSnap(a)
  ok(dx == -5 and xline == 960, "snaps to the screen centre (dx " .. tostring(dx) .. ")")
  Mock.alt = true
  ok(U.GetSnap(a) == nil, "Alt turns snapping off")
  Mock.alt = nil
  pfUI_config.unlock.snap = "0"
  ok(U.GetSnap(a) == nil, "Snap box off turns snapping off")
  pfUI_config.unlock.snap = "1"
  -- a full drag and drop: the box's edges never change after SetPoint, as
  -- when the client reports positions only on the next screen update. The
  -- cursor moves 2 px left; the snap pulls A the rest of the way onto B.
  a = Box("pfTestA", 403, 300, 100, 40)
  b = Box("pfTestB", 200, 300, 200, 40)
  a:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 403, -740)
  pfUI.movables = { pfTestOne = pfTestOne, pfTestTwo = pfTestTwo }
  U:Hide()
  pfUI.movables = { pfTestA = a, pfTestB = b }
  U:Show()
  ok(a.drag, "drag box for the test frame")
  if a.drag then
    pfUI_config.position.pfTestA = nil
    Mock.cx, Mock.cy = 500, 500
    Mock.Run(a.drag, "OnDragStart")
    Mock.cx = 498
    Mock.Run(a.drag, "OnUpdate")
    -- while dragging: A is already placed on the snap (inner left = 400 + 2*border)
    local p, _, _, x, y = a:GetPoint()
    ok(p == "BOTTOMLEFT" and near(x, 400 + 2*bd) and near(y, 300), "pulled onto B while dragging (x " .. tostring(x) .. ")")
    ok(U.guides and U.guides.x:IsShown(), "guide line shows")
    Mock.Run(a.drag, "OnDragStop")
    ok(not U.guides.x:IsShown(), "guide line gone after the drop")
    local pos = pfUI_config.position.pfTestA
    ok(pos and pos.anchor == "BOTTOMLEFT", "anchor from the screen third (" .. tostring(pos and pos.anchor) .. ")")
    ok(pos and pos.xpos == pfUI.api.round(400 + 2*bd) and pos.ypos == 300, "saved where it snapped (" .. tostring(pos and pos.xpos) .. "," .. tostring(pos and pos.ypos) .. ")")
    -- Alt: no pull
    pfUI_config.position.pfTestA = nil
    Mock.cx = 500
    Mock.Run(a.drag, "OnDragStart")
    Mock.alt = true
    Mock.cx = 498
    Mock.Run(a.drag, "OnUpdate")
    Mock.Run(a.drag, "OnDragStop")
    Mock.alt = nil
    pos = pfUI_config.position.pfTestA
    ok(pos and pos.xpos == 401, "Alt drag lands where dropped (" .. tostring(pos and pos.xpos) .. ")")
  end
  U:Hide()
  U.selection = {}
  pfUI.movables = { pfTestOne = pfTestOne, pfTestTwo = pfTestTwo }
  U:Show()

  ok(pfTestOne.drag and pfTestOne.drag:IsShown(), "movers get a drag box")
  ok(pfTestOne.drag.text.text == "Test One", "box labels read as words (" .. tostring(pfTestOne.drag.text.text) .. ")")

  -- octo: left-click = nudge box, Alt-click two boxes = same size
  Mock.Run(pfTestOne.drag, "OnClick", "LeftButton")
  ok(U.dock:IsShown() and U.dock.parent == pfTestOne.drag, "left-click opens the nudge box")
  Mock.Run(pfTestOne.drag, "OnClick", "LeftButton")
  ok(not U.dock:IsShown(), "left-click again closes it")
  pfTestOne:SetWidth(240) pfTestOne:SetHeight(30) pfTestOne:SetScale(1)
  pfTestTwo:SetWidth(120) pfTestTwo:SetHeight(30) pfTestTwo:SetScale(1)
  Mock.alt = true
  Mock.Run(pfTestOne.drag, "OnClick", "LeftButton")
  Mock.Run(pfTestTwo.drag, "OnClick", "LeftButton")
  Mock.alt = nil
  local sc = pfUI_config.position.pfTestTwo and pfUI_config.position.pfTestTwo.scale
  ok(sc == 2, "Alt-click: the second box is scaled to the first one's width (" .. tostring(sc) .. ")")
  -- a unit frame and a castbar: the width goes into the castbar's setting
  local pl = CreateFrame("Frame", "pfPlayer", UIParent)
  local cb = CreateFrame("Frame", "pfPlayerCastbar", UIParent)
  pl:SetWidth(230) pl:SetHeight(46) cb:SetWidth(180) cb:SetHeight(16)
  pfUI.movables = { pfPlayer = pl, pfPlayerCastbar = cb }
  U:Hide() U:Show()
  local oldw = pfUI_config.castbar.player.width
  Mock.alt = true
  Mock.Run(pl.drag, "OnClick", "LeftButton")
  Mock.Run(cb.drag, "OnClick", "LeftButton")
  Mock.alt = nil
  ok(pfUI_config.castbar.player.width == "230" and cb:GetWidth() == 230, "Alt-click: player castbar gets the player frame's width (" .. tostring(pfUI_config.castbar.player.width) .. ")")
  pfUI_config.castbar.player.width = oldw
  -- right-click: the frame's options in the options window
  Mock.Run(pl.drag, "OnClick", "RightButton")
  local O = pfUI.octoui and pfUI.octoui.Options
  ok(pfUI.gui:IsShown() and O and O.current == "o:ufframes" and pfUI.ufOcto and pfUI.ufOcto.cur == "player",
    "right-click opens the frame's options on its tab (" .. tostring(O and O.current) .. ")")
  pfUI.gui:Hide()
  _G.pfPlayer, _G.pfPlayerCastbar = nil, nil
  pfUI.movables = { pfTestOne = pfTestOne, pfTestTwo = pfTestTwo }
  U:Show()
  U.bar.done:GetScript("OnClick")()
  ok(not U:IsShown(), "Done leaves layout mode")
  ok(not pfUI.gui:IsShown(), "options window stays closed after /moveui")
  pfUI.movables = realMovables
end

-- ---------------------------------------------------------------- phase 3: profile strings
local S = pfUI.share
ok(S and S.parse, "share module exposes its parser")
if S then
  local src = { appearance = { border = { color = "0,0,0,1", default = "1" } }, unitframes = { player = { width = "250" } },
                global = { font_size = "13", note = 'a "quoted" \\ path' }, numbers = { a = 1.5, b = -2 }, flags = { on = true, off = false } }
  local text = S.serialize(src, nil, "pfUI_config", {})
  local back, err = S.parse(text)
  ok(back, "parses its own export: " .. tostring(err))
  if back then
    ok(back.appearance.border.default == "1" and back.unitframes.player.width == "250", "round trip keeps values")
    ok(back.numbers.a == 1.5 and back.numbers.b == -2, "round trip keeps numbers")
    ok(back.flags and back.flags.on == true and back.flags.off == false, "round trip keeps true / false")
    ok(back.global.note == 'a "quoted" \\ path', "round trip keeps quotes and backslashes (" .. tostring(back.global.note) .. ")")
  end
  -- through compression and base64, as /export shows it
  local encoded = S.enc(S.compress(text))
  local decoded = S.decompress(S.dec(encoded))
  ok(S.decompress(S.compress(text)) == text, "compress round trip")
  ok(S.dec(S.enc("hello world, UpsiUI!")) == "hello world, UpsiUI!", "base64 round trip")
  -- (16 Nov 2026) the fast base64 writes what pfUI's old one did: strings shared before still import
  ok(S.enc("Man") == "TWFu" and S.enc("Ma") == "TWE=" and S.enc("M") == "TQ==", "base64 is the standard one")
  ok(S.dec("TWFu") == "Man" and S.dec("TWE=") == "Ma" and S.dec("TQ==") == "M" and S.dec("T(Fu") == nil, "base64 reads back, refuses junk")
  do
    local big = string.rep("UpsiUI profile line \1\200\255 ", 6000)
    local e = S.enc(big)
    local lines, longest = 0, 0
    for l in string.gfind(e .. "\n", "([^\n]*)\n") do lines = lines + 1 if string.len(l) > longest then longest = string.len(l) end end
    ok(longest == 92 and S.dec(e) == big, "base64: 92 letters a line, a 170 KB round trip")
    local e69 = S.enc(string.rep("x", 69))
    ok(string.len(e69) == 92 and not string.find(e69, "\n"), "no line break after the last full line")
  end
  ok(decoded == text, "compress + base64 round trip")
  if decoded ~= text and os.getenv("PFUI_TEST_VERBOSE") then
    local c = S.compress(text)
    local d = S.dec(S.enc(c))
    print("  compressed " .. string.len(c) .. " bytes, after base64 " .. string.len(d or "") .. ", equal: " .. tostring(c == d))
    for i = 1, string.len(c) do
      if string.sub(c, i, i) ~= string.sub(d or "", i, i) then
        print("  first difference at byte " .. i .. ": " .. string.byte(c, i) .. " vs " .. tostring(string.byte(d or "", i)))
        break
      end
    end
  end

  -- code is refused, never run
  _G.octo_pwned = nil
  local evil = 'pfUI_config = {\n  ["a"] = "1",\n}\nocto_pwned = true\n'
  ok(S.parse(evil) == nil, "refuses code after the table")
  -- (19 Nov 2026) an odd line is left out (never run); the rest of the string still imports
  local p1, _, sk1 = S.parse('pfUI_config = {\n  ["a"] = os.exit(),\n  ["b"] = "2",\n}')
  ok(p1 and p1.a == nil and p1.b == "2" and sk1 == 1, "a function call as a value is left out, not run")
  local p2 = S.parse('pfUI_config = {\n  ["a"] = ("x"):rep(9),\n}')
  ok(p2 and p2.a == nil, "an expression is left out")
  ok(S.parse('pfUI_config = {\n  ["a"] = {\n') == nil, "refuses an unfinished table")
  ok(_G.octo_pwned == nil, "nothing ran")

  -- preview counts changed values per section
  local list = S.preview({ appearance = { border = { color = "1,1,1,1", default = "1" } } },
                         { appearance = { border = { color = "0,0,0,1", default = "1" } } })
  ok(table.getn(list) == 1 and list[1][1] == "appearance" and list[1][2] == 1, "preview: 1 change in appearance")

  -- "Ignore Layout" strings keep the importer's positions
  local before = pfUI_config
  pfUI_config.position = { pfPlayer = { xpos = 1, ypos = 2 } }
  S.import({ appearance = { border = { color = "1,0,0,1" } } })
  ok(pfUI_config.position and pfUI_config.position.pfPlayer and pfUI_config.position.pfPlayer.xpos == 1, "import keeps positions when the string has none")
  ok(pfUI_config.appearance.border.color == "1,0,0,1", "import applies the string")
  ok(pfUI_config.unitframes and pfUI_config.unitframes.player, "import fills defaults")
  S.import({ appearance = {}, position = { pfTarget = { xpos = 5, ypos = 6 } } })
  ok(pfUI_config.position.pfTarget and not pfUI_config.position.pfPlayer, "import takes the string's positions when it has them")
  _G.pfUI_config = before
  pfUI:LoadConfig()

  -- (12 Nov 2026, Wolfahrt) pick which sections of an import / profile are applied
  if S.sections and S.importPicked and S.Pick then
    -- on a fresh default config (earlier tests leave settings changed); the real table goes back after
    local real = pfUI_config
    _G.pfUI_config = S.defaults()
    pfUI_config.appearance.border.color = "0,0,0,1"
    pfUI_config.tooltip.position = "bottom"
    pfUI_config.unitframes.player.width = "321"   -- the import has no unitframes: back to the default
    pfUI_config.position = { pfPlayer = { xpos = 1, ypos = 2 } }
    local imp = { appearance = { border = { color = "1,0,0,1" } }, tooltip = { position = "cursor" } }
    local list = S.sections(imp, pfUI_config)
    local by = {}
    for _, e in ipairs(list) do by[e[1]] = e[2] end
    ok(by.appearance == 1 and by.tooltip == 1, "pick list: appearance and tooltip change once each (" .. tostring(by.appearance) .. ", " .. tostring(by.tooltip) .. ")")
    ok(by.unitframes and by.unitframes >= 1, "pick list: a section the string leaves at its defaults is offered too")
    ok(by.position == nil and by.layouts == nil, "pick list: positions (not in the string) and layouts are never offered")
    local cfg = pfUI_config
    S.importPicked(imp, { tooltip = true })
    ok(pfUI_config == cfg, "partial import keeps the same config table")
    ok(pfUI_config.tooltip.position == "cursor", "partial import: the ticked section is applied")
    ok(pfUI_config.appearance.border.color == "0,0,0,1", "partial import: an unticked section stays as it was")
    ok(pfUI_config.unitframes.player.width == "321", "partial import: unticked unitframes keep their own width")
    ok(pfUI_config.position.pfPlayer and pfUI_config.position.pfPlayer.xpos == 1, "partial import: positions kept")
    S.importPicked(imp, { unitframes = true, position = true })
    ok(pfUI_config.unitframes.player.width ~= "321", "partial import: a ticked section the string leaves out goes back to defaults")
    ok(pfUI_config.position.pfPlayer and pfUI_config.position.pfPlayer.xpos == 1, "partial import: positions never touched when the string has none")
    -- the window: rows for every changed section, all ticked; None + Apply hands nothing, a row click toggles
    pfUI_config.tooltip.position = "bottom"
    local got
    local win = S.Pick("test", imp, function(p) got = p end)
    ok(win and win:IsShown() and win.shown == table.getn(S.sections(imp, pfUI_config)), "pick window lists the sections (" .. tostring(win and win.shown) .. ")")
    if win then
      local all = true
      for i = 1, win.shown do if not win.rows[i].check:GetChecked() then all = false end end
      ok(all, "pick window: everything ticked at first")
      win.none:GetScript("OnClick")()
      local tip
      for i = 1, win.shown do if win.rows[i].section == "tooltip" then tip = win.rows[i] end end
      ok(tip, "pick window has a tooltip row")
      if tip then _G.this = tip tip:GetScript("OnClick")() end
      win.apply:GetScript("OnClick")()
      local n = 0
      for k in pairs(got or {}) do n = n + 1 end
      ok(got and got.tooltip and n == 1, "pick window: Apply hands only the ticked section")
      ok(not win:IsShown(), "pick window closes on Apply")
    end
    _G.pfUI_config = real
    pfUI.env.C = real
    ok(S.defaults() and pfUI_config == real and pfUI.env.C == real, "the real config is back after the pick tests")
  else
    ok(false, "share module exposes sections / importPicked / Pick")
  end

  -- the window: paste the encoded string, Import is enabled
  if pfShare then
    pfShare:Show()
    pfShare.scroll.text:SetText(encoded)
    local t, e = pfShare.GetImport()
    ok(t and t.unitframes.player.width == "250", "window reads a pasted encoded string: " .. tostring(e))
    pfShare.scroll.text:SetText("print('hi')")
    ok(pfShare.GetImport() == nil, "window refuses Lua code")
    -- (19 Nov 2026, Barbeque_Squirrel: "the import button isnt pressing at all")
    pfShare.scroll.text:SetText("```\n" .. encoded .. "\n```")
    ok(pfShare.GetImport(), "a string inside Discord's ``` block imports")
    pfShare.scroll.text:SetText(string.sub(encoded, 1, math.floor(string.len(encoded) / 2)))
    local _, ecut = pfShare.GetImport()
    ok(ecut == "cut short" and string.find(pfShare.status:GetText() or "", "cut short"), "half a string says it is cut short (" .. tostring(ecut) .. ")")
    ok(pfShare.loadButton:IsEnabled() ~= 0 and pfShare.loadButton:IsEnabled() ~= false, "Import stays clickable")
    do
      local src2 = { chat = { note = "line one\nline two\r" }, octototems = { sets = { { name = "A" }, { name = "B" } } }, n = { x = 0/0, y = 2 } }
      local txt2 = S.serialize(src2, nil, "pfUI_config", {})
      local b2, e2 = S.parse(txt2)
      ok(b2 and b2.chat.note == "line one\nline two\r", "a value with line breaks round-trips (" .. tostring(e2) .. ")")
      ok(b2 and b2.octototems.sets[2] and b2.octototems.sets[2].name == "B" and table.getn(b2.octototems.sets) == 2, "lists keep number keys")
      ok(b2 and b2.n.x == nil and b2.n.y == 2, "a not-a-number value is left out")
    end
    -- (16 Nov 2026) Export first lists the changed features; only the ticked ones go into the string
    local oldTip = pfUI_config.tooltip.position
    pfUI_config.tooltip.position = "cursor"
    pfShare.exportButton:GetScript("OnClick")()
    local pw = _G.pfSharePick
    ok(pw and pw:IsShown() and string.find(pw.apply.text:GetText() or "", "Export"), "Export opens the feature list")
    if pw and pw:IsShown() then
      pw.none:GetScript("OnClick")()
      local tip
      for i = 1, pw.shown do if pw.rows[i].section == "tooltip" then tip = pw.rows[i] end end
      if tip then _G.this = tip tip:GetScript("OnClick")() end
      pw.apply:GetScript("OnClick")()
      local out = pfShare.scroll.text.value
      local back = out and S.parse(S.decompress(S.dec(out)))
      local n = 0
      for k in pairs(back or {}) do n = n + 1 end
      ok(back and back.tooltip and back.tooltip.position == "cursor" and n == 1, "Export holds only the ticked feature (" .. n .. ")")
    end
    pfUI_config.tooltip.position = oldTip
    pfShare:Hide()
  end
end

-- ---------------------------------------------------------------- phase 3: installer
local FR = pfUI.firstrun
ok(FR and FR.steps and table.getn(FR.steps) == 7, "installer has 7 steps (" .. (FR and table.getn(FR.steps) or 0) .. ")")
if FR then
  -- the steps' actions need the real client: count them instead
  local did = {}
  local realCVars = pfUI.SetupCVars
  pfUI.SetupCVars = function() did.cvars = true end
  pfUI.chat = pfUI.chat or {}
  pfUI.chat.SetupRightChat = function() did.right = true end
  pfUI.chat.SetupPositions = function() did.positions = true end
  pfUI.chat.SetupChannels = function() did.channels = true end
  _G.pfUI_init = {}
  local shown = {}
  for i = 1, 7 do
    FR:NextStep()
    -- the page on screen is the newest shown frame with a .next button
    local page
    for _, f in ipairs(Mock.frames) do
      if f.next and f.prev and f:IsShown() then page = f end
    end
    if not page then break end
    table.insert(shown, page.name)
    page.next:GetScript("OnClick")()
  end
  ok(table.getn(shown) == 7, "Next walks through every step (" .. table.concat(shown, ",") .. ")")
  ok(pfUI_init.finalize, "all steps marked done")
  ok(did.cvars and did.right and did.positions and did.channels, "ticked steps ran their setup")
  pfUI.SetupCVars = realCVars

  -- Previous goes back one step
  _G.pfUI_init = { init = true, profile = true }
  FR:NextStep()
  local page
  for _, f in ipairs(Mock.frames) do if f.next and f.prev and f:IsShown() then page = f end end
  ok(page and page.name == "layout", "resumes at the first unfinished step")
  if page then page.prev:GetScript("OnClick")() end
  page = nil
  for _, f in ipairs(Mock.frames) do if f.next and f.prev and f:IsShown() then page = f end end
  ok(page and page.name == "profile", "Previous goes back to the profile step")
  if page then page.skip:GetScript("OnClick")() end
  ok(pfUI_init.chat and pfUI_init.finalize, "Skip marks every step done")

  -- (21 Nov 2026) "Which parts do you want?": tiles turn modules / settings on and off, applied on Next
  _G.pfUI_init = { init = true, profile = true, layout = true }
  FR:NextStep()
  page = nil
  for _, f in ipairs(Mock.frames) do if f.next and f.prev and f:IsShown() then page = f end end
  ok(page and page.name == "modules" and page.tiles and table.getn(page.tiles) == table.getn(FR.PARTS), "the parts step shows a tile for each part")
  if page and page.tiles then
    local mi, si
    for i, p in ipairs(FR.PARTS) do
      if p.mod == "swing" then mi = i end
      if p.set and p.set[1] == "worldbuffs" then si = i end
    end
    local keepDis, keepWB = pfUI_config.disabled.swing, pfUI_config.worldbuffs.enable
    pfUI_config.disabled.swing, pfUI_config.worldbuffs.enable = "0", "1"
    page.want[mi], page.want[si] = true, true
    _G.this = page.tiles[mi] page.tiles[mi]:GetScript("OnClick")()
    _G.this = page.tiles[si] page.tiles[si]:GetScript("OnClick")()
    ok(pfUI_config.disabled.swing == "0", "a click alone changes nothing yet")
    ok(page.count:GetText() and string.find(page.count:GetText(), "of " .. table.getn(FR.PARTS)), "it counts how many are on (" .. tostring(page.count:GetText()) .. ")")
    page.next:GetScript("OnClick")()
    ok(pfUI_config.disabled.swing == "1" and pfUI_config.worldbuffs.enable == "0" and FR.partsChanged,
      "Next turns the unticked parts off (a module and a setting)")
    ok(pfUI_init.modules, "the parts step is marked done")
    pfUI_config.disabled.swing, pfUI_config.worldbuffs.enable = keepDis, keepWB
    FR.partsChanged = nil
    -- every part's module exists (a module name that is not registered would switch nothing)
    local missing = {}
    for _, p in ipairs(FR.PARTS) do
      if p.mod then
        local found
        for _, m in ipairs(pfUI.modules or {}) do if m == p.mod then found = true end end
        if not found and pfUI.module and pfUI.module[p.mod] then found = true end
        if not found then table.insert(missing, p.mod) end
      end
    end
    ok(table.getn(missing) == 0, "every part names a real module (" .. table.concat(missing, ", ") .. ")")
  end

  -- healer layout centres the raid frames, DPS resets them
  FR.SetRaidLayout("HEALER")
  ok(pfUI_config.position.pfRaidCluster and pfUI_config.position.pfRaidCluster.anchor == "BOTTOM", "healer layout moves the raid frames to the middle")
  FR.SetRaidLayout("DPS")
  ok(pfUI_config.position.pfRaidCluster == nil, "tank/DPS layout resets them")

  -- /pfui install restarts it
  SlashCmdList.PFUI("install")
  ok(not pfUI_init.init, "/pfui install starts over")
  _G.pfUI_init = { init = true, profile = true, layout = true, modules = true, cvars = true, chat_right = true, chat_position = true, chat_channels = true, finalize = true }
end

-- ---------------------------------------------------------------- phase 5: meters
local ME = pfUI.meters
ok(ME and ME.specs, "meters loaded")
if ME then
  ok(table.getn(ME.specs) >= 110, "combat log templates found (" .. table.getn(ME.specs) .. ")")

  -- reading single lines
  local function read(ev, msg)
    local r = ME.Read(ev, msg)
    if not r then return {} end
    local c = {}
    for k, v in pairs(r) do c[k] = v end
    return c
  end
  local r = read("CHAT_MSG_COMBAT_SELF_HITS", "You hit Hogger for 120.")
  ok(r.kind == "dmg" and r.src == "Tester" and r.tgt == "Hogger" and r.amt == 120 and not r.crit, "melee hit read")
  r = read("CHAT_MSG_COMBAT_SELF_HITS", "You crit Hogger for 240. (glancing)")
  ok(r.kind == "dmg" and r.crit and r.amt == 240 and r.glancing, "melee crit with a trailer read")
  r = read("CHAT_MSG_SPELL_SELF_DAMAGE", "Your Fireball hits Hogger for 300 Fire damage. (40 resisted)")
  ok(r.kind == "dmg" and r.spl == "Fireball" and r.amt == 300 and r.sch == "Fire", "spell hit read (" .. tostring(r.spl) .. ")")
  r = read("CHAT_MSG_SPELL_PERIODIC_CREATURE_DAMAGE", "Hogger suffers 50 Shadow damage from your Shadow Word: Pain.")
  ok(r.kind == "dmg" and r.dot and r.tgt == "Hogger" and r.spl == "Shadow Word: Pain", "damage over time read")
  r = read("CHAT_MSG_SPELL_SELF_DAMAGE", "You interrupt Kobold Geomancer's Fireball.")
  ok(r.kind == "interrupt" and r.tgt == "Kobold Geomancer" and r.spl == "Fireball", "interrupt read")
  r = read("CHAT_MSG_COMBAT_CREATURE_VS_SELF_MISSES", "Hogger attacks. You dodge.")
  ok(r.kind == "miss" and r.how == "dodge" and r.src == "Hogger" and r.tgt == "Tester", "dodge read")
  r = read("CHAT_MSG_SPELL_SELF_DAMAGE", "Your Frostbolt was resisted by Hogger.")
  ok(r.kind == "miss" and r.how == "resist" and r.spl == "Frostbolt", "spell resist read")
  r = read("CHAT_MSG_SPELL_PARTY_BUFF", "Healbot casts Dispel Magic on Tester.")
  ok(r.kind == "cast" and r.src == "Healbot" and r.spl == "Dispel Magic" and r.tgt == "Tester", "targeted cast read")
  r = read("CHAT_MSG_COMBAT_FRIENDLY_DEATH", "Healbot dies.")
  ok(r.kind == "death" and r.tgt == "Healbot", "death read")
  -- (25 Nov 2026, code review) each event's templates are worked out once: the same ones, in the same order, as
  -- every template filtered by the event's kinds (what was tried before), and fewer than all of them
  if ME.SpecsFor and ME.KindsFor then
    local same, fewer = true, true
    for _, ev in ipairs({ "CHAT_MSG_COMBAT_SELF_HITS", "CHAT_MSG_COMBAT_SELF_MISSES", "CHAT_MSG_SPELL_SELF_DAMAGE",
      "CHAT_MSG_SPELL_PARTY_BUFF", "CHAT_MSG_SPELL_PERIODIC_CREATURE_DAMAGE", "CHAT_MSG_SPELL_AURA_GONE_OTHER",
      "CHAT_MSG_COMBAT_FRIENDLY_DEATH", "CHAT_MSG_SPELL_DAMAGESHIELDS_ON_SELF", "SOMETHING_ELSE" }) do
      local kinds, want = ME.KindsFor(ev), {}
      for _, spec in ipairs(ME.specs) do if kinds[spec[2]] then table.insert(want, spec) end end
      local got = ME.SpecsFor(ev)
      if got.n ~= table.getn(want) or ME.SpecsFor(ev) ~= got then same = false end
      for i = 1, got.n do if got[i] ~= want[i] then same = false end end
      if ev == "CHAT_MSG_COMBAT_SELF_HITS" and got.n >= table.getn(ME.specs) then fewer = false end
    end
    ok(same, "each combat log event tries the same templates in the same order, worked out once")
    ok(fewer, "a melee hit line tries only the damage templates (" .. ME.SpecsFor("CHAT_MSG_COMBAT_SELF_HITS").n .. " of "
      .. table.getn(ME.specs) .. ")")
    -- a line with five captures still fills every role
    r = read("CHAT_MSG_SPELL_SELF_DAMAGE", "Your Fireball hits Hogger for 300 Fire damage.")
    ok(r.spl == "Fireball" and r.tgt == "Hogger" and r.amt == 300 and r.sch == "Fire", "every capture reaches its role")
  end

  -- a fight: Tester (mage) and Healbot (priest) in a party
  local hp = { player = 3000, party1 = 2000 }
  local partyNames = { player = "Tester", party1 = "Healbot" }
  local realUnitName = UnitName
  local saved = { UnitIsPlayer = UnitIsPlayer, UnitClass = UnitClass, UnitHealth = UnitHealth, UnitHealthMax = UnitHealthMax,
                  UnitAffectingCombat = UnitAffectingCombat, UnitExists = UnitExists, UnitCanAttack = UnitCanAttack }
  UnitName = function(u) return partyNames[u] end
  UnitIsPlayer = function(u) return partyNames[u] ~= nil end
  UnitClass = function(u) if u == "player" then return "Mage", "MAGE" elseif u == "party1" then return "Priest", "PRIEST" end end
  UnitHealth = function(u) return hp[u] or 0 end
  -- pfUI's feigndeath module keeps its own UnitHealth in pfUI's environment
  local envUnitHealth = pfUI.env.UnitHealth
  pfUI.env.UnitHealth = UnitHealth
  UnitHealthMax = function(u) return u == "player" and 3000 or 2000 end
  local fighting = true
  UnitAffectingCombat = function(u) return fighting and partyNames[u] ~= nil end
  Mock.party, Mock.raid = 1, 0
  ME.who = {}

  local function log(ev, msg) Mock.Fire(ev, msg) end
  log("CHAT_MSG_COMBAT_SELF_HITS", "You hit Hogger for 120.")
  log("CHAT_MSG_COMBAT_SELF_HITS", "You crit Hogger for 240.")
  log("CHAT_MSG_SPELL_SELF_DAMAGE", "Your Fireball hits Hogger for 300 Fire damage.")
  log("CHAT_MSG_SPELL_PERIODIC_CREATURE_DAMAGE", "Hogger suffers 50 Shadow damage from your Shadow Word: Pain.")
  log("CHAT_MSG_SPELL_SELF_DAMAGE", "Your Frostbolt was resisted by Hogger.")
  log("CHAT_MSG_SPELL_SELF_DAMAGE", "Your Fire Blast hits Kobold Geomancer for 80 Fire damage.")
  log("CHAT_MSG_SPELL_SELF_DAMAGE", "You interrupt Kobold Geomancer's Fireball.")
  log("CHAT_MSG_COMBAT_CREATURE_VS_SELF_HITS", "Hogger hits you for 400.")
  log("CHAT_MSG_COMBAT_CREATURE_VS_SELF_MISSES", "Hogger attacks. You dodge.")
  hp.player = 2800
  log("CHAT_MSG_SPELL_PARTY_BUFF", "Healbot's Flash Heal heals you for 500.")
  log("CHAT_MSG_SPELL_PARTY_BUFF", "Healbot casts Dispel Magic on Tester.")
  log("CHAT_MSG_SPELL_AURA_GONE_SELF", "Your Shadow Word: Pain is removed.")
  log("CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE", "Hogger's Smash hits you for 2600 Physical damage.")
  log("CHAT_MSG_COMBAT_FRIENDLY_DEATH", "You die.")

  local seg = ME.current
  ok(seg, "a fight started")
  local me = seg and seg.actors.Tester
  local hb = seg and seg.actors.Healbot
  ok(me and me.damage == 790, "damage done (" .. tostring(me and me.damage) .. ")")
  ok(me and me.class == "MAGE", "class known")
  local melee = me and me.spells["Melee"]
  ok(melee and melee.hits == 2 and melee.crits == 1 and melee.max == 240 and melee.min == 120, "melee hits, crits, max, min")
  local swp = me and me.spells["Shadow Word: Pain"]
  ok(swp and swp.ticks == 1 and swp.hits == 0, "damage over time counted as ticks")
  local fb = me and me.spells["Frostbolt"]
  ok(fb and fb.misses == 1 and fb.how.resist == 1, "resist counted on the spell")
  ok(me and me.targets.Hogger == 710 and me.targets["Kobold Geomancer"] == 80, "damage per target")
  ok(me and me.interrupts == 1 and me.ilist[1].spell == "Fireball" and me.ilist[1].with == "Fire Blast", "interrupt with what and of what (" .. tostring(me and me.ilist[1] and me.ilist[1].with) .. ")")
  ok(me and me.taken == 3000 and me.avoid.dodge == 1, "damage taken and dodges")
  ok(hb and hb.heal == 200 and hb.overheal == 300, "effective healing and overhealing (" .. tostring(hb and hb.heal) .. "/" .. tostring(hb and hb.overheal) .. ")")
  ok(hb and hb.dispels == 1 and hb.dlist[1].aura == "Shadow Word: Pain" and hb.dlist[1].target == "Tester", "dispel: what and from whom")
  ok(hb and hb.casts["Dispel Magic"] == 1 and hb.casts["Flash Heal"] == 1, "casts counted")
  ok(me and me.deaths == 1 and me.deathlogs[1] and table.getn(me.deathlogs[1].log) >= 3, "death with a death log")
  ok(ME.overall.actors.Tester and ME.overall.actors.Tester.damage == 790, "overall has it too")

  -- phase 2 (Details' data): friendly fire, enemies, by spell, healing taken
  log("CHAT_MSG_COMBAT_PARTY_HITS", "Healbot hits you for 50.")
  log("CHAT_MSG_COMBAT_CREATURE_VS_PARTY_HITS", "Hogger hits Healbot for 30.")
  ok(hb and hb.ff == 50 and hb.damage == 0 and hb.fftargets.Tester == 50, "a hit on your own group is friendly fire, not damage done")
  ok(seg.foes.Hogger and seg.foes.Hogger.taken == 710 and seg.foes.Hogger.from.Tester == 710, "enemy damage taken, and from whom")
  ok(seg.foes.Hogger.done == 3030 and seg.foes.Hogger.to.Healbot == 30, "enemy damage done (" .. tostring(seg.foes.Hogger.done) .. ")")
  ok(seg.byspell.Smash and seg.byspell.Smash.total == 2600 and seg.byspell.Smash.targets.Tester == 2600, "damage taken by spell")
  ok(me and me.htaken == 200 and me.hsources.Healbot == 200, "healing taken, and from whom")
  -- resources
  log("CHAT_MSG_SPELL_PERIODIC_SELF_BUFFS", "You gain 25 Rage from Bloodrage.")
  log("CHAT_MSG_SPELL_PERIODIC_PARTY_BUFFS", "Healbot gains 300 Mana from Tester's Innervate.")
  ok(me and me.power.Rage == 25 and me.psources.Rage.Bloodrage == 25, "rage generated, from what")
  ok(hb and hb.power.Mana == 300 and hb.psources.Mana["Innervate (Tester)"] == 300, "mana restored, from whose spell")
  -- buff uptime and a cooldown seen as its buff
  log("CHAT_MSG_SPELL_PERIODIC_SELF_BUFFS", "You gain Arcane Power.")
  Mock.now = Mock.now + 10
  log("CHAT_MSG_SPELL_AURA_GONE_SELF", "Arcane Power fades from you.")
  ok(me and me.buffs["Arcane Power"] and math.abs(me.buffs["Arcane Power"] - 10) < .01, "buff uptime (" .. tostring(me and me.buffs["Arcane Power"]) .. ")")
  ok(me and me.cds == 1 and me.cdlist[1].spell == "Arcane Power", "a cooldown used")
  -- debuff uptime, credited to whoever used that spell
  log("CHAT_MSG_SPELL_PERIODIC_CREATURE_DAMAGE", "Hogger is afflicted by Shadow Word: Pain.")
  Mock.now = Mock.now + 6
  log("CHAT_MSG_SPELL_AURA_GONE_OTHER", "Shadow Word: Pain fades from Hogger.")
  ok(me and me.debuffs["Shadow Word: Pain"] and math.abs(me.debuffs["Shadow Word: Pain"] - 6) < .01, "debuff uptime, the caster's (" .. tostring(me and me.debuffs["Shadow Word: Pain"]) .. ")")
  -- a resurrection
  log("CHAT_MSG_SPELL_PARTY_BUFF", "Healbot casts Resurrection on Tester.")
  ok(hb and hb.ress == 1 and hb.resslist[1].target == "Tester", "a resurrection, and on whom")
  -- SuperWoW cast events: casts with their targets, counted once
  partyNames["0xA1"], partyNames["0xB2"] = "Tester", "Healbot"
  ME.CastEvent("0xA1", "0xB2", "CAST", 774)
  ME.Cast("Tester", "Spell774", nil)
  ok(me and me.casts.Spell774 == 1, "a SuperWoW cast event counts the cast once (" .. tostring(me and me.casts.Spell774) .. ")")
  partyNames["0xA1"], partyNames["0xB2"] = nil, nil
  -- an enemy dies: a frag for the last of your group to hit it (within 10 s)
  log("CHAT_MSG_COMBAT_SELF_HITS", "You hit Hogger for 10.")
  log("CHAT_MSG_COMBAT_HOSTILE_DEATH", "Hogger dies.")
  ok(me and me.frags == 1 and me.fraglist[1].target == "Hogger", "frags")
  -- the new displays
  local er = ME.Rows("enemytaken", "current")
  ok(er[1] and er[1].name == "Hogger" and er[1].foe, "enemy damage taken rows")
  local br = ME.Rows("byspell", "current")
  ok(br[1] and br[1].name == "Smash", "damage taken by spell rows")
  local ur = ME.Rows("buffs", "current")
  ok(ur[1] and ur[1].name == "Tester" and string.find(ur[1].text, ":"), "buff uptime rows show time (" .. tostring(ur[1] and ur[1].text) .. ")")
  local groups = {}
  for _, m in ipairs(ME.MODES) do groups[m.group or "?"] = true end
  ok(groups.Damage and groups.Healing and groups.Resources and groups.Misc, "displays in Details' four groups")
  -- damage on the boss, and without it (adds, trash)
  seg.boss = "Hogger"
  local brow = ME.Rows("bossdmg", "current")
  local nrow = ME.Rows("noboss", "current")
  ok(brow[1] and brow[1].name == "Tester" and brow[1].value == me.targets.Hogger, "boss damage: on Hogger only (" .. tostring(brow[1] and brow[1].value) .. ")")
  ok(nrow[1] and nrow[1].value == me.damage - me.targets.Hogger, "damage without the boss (" .. tostring(nrow[1] and nrow[1].value) .. ")")
  seg.boss = nil
  local all = ME.Rows("noboss", "current")
  ok(all[1] and all[1].value == me.damage, "no boss in the fight: all of it counts")

  -- rows, windows, details
  local rows = ME.Rows("damage", "current")
  ok(rows[1] and rows[1].name == "Tester" and rows[1].text == "800", "damage rows (790 + the 10 before the kill)")
  rows = ME.Rows("heal", "current")
  ok(rows[1] and rows[1].name == "Healbot", "healing rows")
  local w1 = pfMeter1
  -- (20 Nov 2026) these tests read the players from line 1: the column headings line is tested in tests\threat.lua
  pfUI_config.meters.mheads = "0"
  ok(w1 and w1:IsShown(), "meter window 1 shown")
  if w1 then
    w1:SetHeight(160)
    w1.Refresh(w1)
    ok(w1.bars[1] and w1.bars[1]:IsShown() and string.find(w1.bars[1].left.text or "", "Tester"), "bar shows Tester")
    -- match all windows to one (user, 24 Oct 2026)
    if ME.MatchAll and table.getn(ME.windows) >= 2 then
      local a, b = pfUI_config.meters.win1, pfUI_config.meters.win2
      local keep = { b.width, b.texture, b.mode, a.width, a.texture }
      a.width, a.texture = "321", pfUI_DIR .. "img\\bar"
      local modeB = b.mode
      local n = ME.MatchAll(1)
      ok(n >= 1 and b.width == "321" and b.texture == a.texture and b.mode == modeB,
        "Match all: window 2 takes window 1's size and look, keeps what it shows")
      b.width, b.texture, b.mode, a.width, a.texture = keep[1], keep[2], keep[3], keep[4], keep[5]
      ME.MatchAll(1)
    end
    -- one button shows / hides every meter (user, 24 Oct 2026)
    ok(pfMeterToggle and ME.ToggleAll, "the meters button is there")
    if ME.ToggleAll then
      ME.ShowAll(true)
      pfMeterToggle:Click()
      local any = false
      for _, w in ipairs(ME.windows) do if w:IsShown() then any = true end end
      ok(not any and pfUI_config.meters.hidden == "1", "clicking it hides every meter")
      pfMeterToggle:Click()
      local all = true
      for _, w in ipairs(ME.windows) do if not w:IsShown() then all = false end end
      ok(all and pfUI_config.meters.hidden == "0", "clicking again shows them all")
    end
    -- reset positions (user, 24 Oct 2026: a window went off the screen)
    ok(ME.HomeX(6) <= 280 and ME.HomeX(4) == -280, "new windows start on the screen, three to a row")
    if ME.ResetPosition then
      local wasFree = w1.free
      w1.free = true
      pfUI_config.position[w1:GetName()] = { anchor = "TOPLEFT", xpos = 5000, ypos = -5000 }
      ME.ResetPosition(w1)
      local pt, _, _, x, y = w1:GetPoint()
      ok(pfUI_config.position[w1:GetName()] == nil and pt == "CENTER" and x == ME.HomeX(1),
        "Reset position puts a lost window back in the middle (" .. tostring(pt) .. " " .. tostring(x) .. ")")
      -- seen in game 24 Oct: closing layout mode put it back off the screen
      -- (pfUI's remembered first spot); the reset spot is the default now
      w1.posdata = { scale = 1, pos = { { "TOPLEFT", UIParent, "TOPLEFT", 5000, -5000 } } }
      ME.ResetPosition(w1)
      pfUI.api.UpdateMovable(w1)
      pt, _, _, x = w1:GetPoint()
      ok(pt == "CENTER" and x == ME.HomeX(1), "after layout mode it stays where the reset put it (" .. tostring(pt) .. " " .. tostring(x) .. ")")
      w1.free = wasFree
      if not wasFree then ME.ResetPosition(w1) end
    end
    -- the padlock (user, 24 Oct 2026): locks / unlocks a free window
    ok(w1.lockbtn ~= nil, "meter windows have a padlock")
    if w1.lockbtn and ME.ToggleLock then
      local wasFree, s = w1.free, ME.S(w1)
      local was = s.lock
      w1.free = true
      s.lock = "1"
      ME.ToggleLock(w1)
      ok(s.lock == "0" and w1.grip:IsShown(), "padlock: unlocked, the resize corner shows")
      ME.ToggleLock(w1)
      ok(s.lock == "1" and not w1.grip:IsShown(), "padlock: locked again, no resize corner")
      w1.free, s.lock = wasFree, was
      if was == "1" then w1.grip:Hide() else w1.grip:Show() end
    end
    -- raised over the chat, the buttons must still sit above the window (it takes clicks)
    w1:SetFrameLevel(w1:GetFrameLevel() + 20)
    ME.Lift(w1)
    local lvl = w1:GetFrameLevel()
    ok(w1.menu:GetFrameLevel() > lvl and w1.reset:GetFrameLevel() > lvl and w1.titlebtn:GetFrameLevel() > lvl
      and w1.bars[1]:GetFrameLevel() > lvl, "header buttons and bars above a raised window")
    w1.bars[1]:Click()
    -- phase 3: the player breakdown
    local BD = ME.breakdown
    ok(pfMeterBreakdown and pfMeterBreakdown:IsShown() and BD.actor and BD.actor.name == "Tester", "click opens the player breakdown")
    -- 25 Oct 2026: the rail has a picture and a tooltip for every view, the figures show for a player
    local rail = pfMeterBreakdown.tabs
    ok(rail[1]:IsShown() and rail[1].tip and string.find(rail[1].tip, "Summary") and rail[2].ico.texture, "the rail's views have a picture and a tooltip")
    ok(pfMeterBreakdown.tiles[1]:IsShown() and pfMeterBreakdown.tiles[1].label.text == "DAMAGE" and pfMeterBreakdown.tiles[1].go, "the figures over the list open their view")
    local found
    for _, e in ipairs(BD.listShown or {}) do if e.name == "Fireball" then found = e end end
    ok(found, "Spells lists Fireball")
    -- a spell in detail: hits, normal and critical, its targets
    if found then found.onclick() end
    local lines = {}
    for _, l in ipairs(BD.linesShown or {}) do lines[l[1]] = l[2] end
    ok(BD.spell == "Fireball" and lines["Hits"] == 1 and lines["  Critical"] and lines["Targets"], "a spell in detail")
    BD.spell = "Melee"
    BD.Draw()
    lines = {}
    for _, l in ipairs(BD.linesShown or {}) do lines[l[1]] = l[2] end
    ok(lines["Hits"] == 3 and string.find(lines["  Critical"] or "", "^1 ") and string.find(lines["  Critical"], "avg 240"),
      "melee: 3 hits, 1 crit averaging 240 (" .. tostring(lines["  Critical"]) .. ")")
    -- every tab draws
    for _, t in ipairs(BD.TABS) do
      BD.tab = t[1]
      local good, err = pcall(BD.Draw)
      ok(good, "breakdown tab " .. t[1] .. " draws: " .. tostring(err))
    end
    BD.tab = "targets"
    BD.Draw()
    ok(BD.listShown[1] and BD.listShown[1].name == "Hogger", "Targets: Hogger first")
    BD.tab = "compare"
    BD.Draw()
    ok(BD.other == "Healbot", "Compare picks another player (" .. tostring(BD.other) .. ")")
    -- the next player of the window (damage taken: both players are in it)
    BD.mode = "taken"
    BD.Step(1)
    ok(BD.actor and BD.actor.name ~= "Tester", "> shows the next player (" .. tostring(BD.actor and BD.actor.name) .. ")")
    BD.Step(-1)
    ok(BD.actor and BD.actor.name == "Tester", "< back")
    BD.mode = "damage"
    -- the chart: drawn from the fight's samples, one a second
    local cseg = ME.Segment("current")
    local tester = cseg.actors.Tester
    local d0 = tester.damage
    for i = 1, 6 do
      Mock.now = Mock.now + 1
      tester.damage = tester.damage + 100
      ME.Sample(cseg)
    end
    BD.tab = "chart"
    BD.Draw()
    ok(BD.chartPoints and BD.chartPoints >= 6 and pfMeterBreakdown.chart:IsShown(), "the Chart tab draws the fight (" .. tostring(BD.chartPoints) .. ")")
    local curve = ME.Curve(cseg, "Tester", false, 1)
    ok(curve[table.getn(curve)] and math.abs(curve[table.getn(curve)] - 100) < .01, "damage per second from the samples")
    tester.damage = d0
    -- (15 Dec 2026, Lobo) the Threat tab: the server's threat kept with each sample, the top 5 drawn
    do
      local TH = ME.threat
      local oldList, oldAt, oldEst, oldLog = TH and TH.list, TH and TH.at, TH and TH.estimated, pfUI_config.meters.threatlog
      BD.tab = "threat"
      pfUI_config.meters.threatlog = "0"
      BD.Draw()
      ok(BD.chartPoints == 0 and pfMeterBreakdown.chart:IsShown(), "Threat tab with nothing kept: says how to switch it on")
      if TH then
        pfUI_config.meters.threatlog = "1"
        local tl = cseg.timeline
        local before = table.getn(tl)
        for i = 1, 6 do
          Mock.now = Mock.now + 1
          TH.list = { { name = "Tank", tank = true, threat = 1000 * i }, { name = "Tester", threat = 900 * i },
                      { name = "Healbot", threat = 100 * i } }
          TH.at, TH.estimated = GetTime(), nil
          ME.Sample(cseg)
        end
        local last = tl[table.getn(tl)]
        ok(table.getn(tl) == before + 6 and last.th and last.th.Tester == 5400 and last.tk == "Tank", "each sample keeps the threat and the tank")
        TH.at = GetTime() - 5
        ME.Sample(cseg)
        ok(not tl[table.getn(tl)].th, "threat older than 2 s isn't kept")
        local picked, tank = BD.ThreatSeries(tester, cseg)
        ok(picked[1] == "Tester" and picked[2] == "Tank" and tank == "Tank" and table.getn(picked) == 3, "the one opened first, then the tank, then the rest")
        BD.Draw()
        ok(BD.chartPoints and BD.chartPoints >= 6, "the Threat tab draws the lines (" .. tostring(BD.chartPoints) .. ")")
        ok(string.find(pfMeterBreakdown.chart.right:GetText() or "", "90%", 1, true), "Tester's peak share of the tank's threat: 90%")
        local tbl = table.concat(BD.threatRows or {}, ",")
        ok(string.find(tbl, "Healbot", 1, true) and string.find(tbl, "Tank", 1, true), "the table lists everyone kept")
        -- (17 Dec 2026) x is time over the samples with threat only: the earlier samples without it no longer squeeze it
        ok(BD.thView and BD.thView.span >= 4 and BD.thView.span <= 6 and BD.thView.w > 300, "threat chart: x = the threat time, full width")
        local st = BD.ThreatStats(BD.thView.samples)
        ok(st.Tester and st.Tester.peak == 5400 and math.abs(st.Tester.share - .9) < .01 and st.Tester.over >= 4,
          "threat table: peak, % of tank and time over 90%")
        -- a click on a name hides its line
        BD.thPick.Healbot = false
        BD.Draw()
        ok(string.find(pfMeterBreakdown.chart.top:GetText() or "", "2 of 3", 1, true), "threat table: a click hides a line")
        BD.thPick.Healbot = nil
        BD.Draw()
        ok(pcall(BD.ThreatCard, "Tester") and pcall(BD.ThreatCard, "Tank", true), "threat: a person's full hover card builds")
        ok(string.find(pfMeterBreakdown.tiles[1].tip or "", "Top spells", 1, true), "summary tiles: the hover holds the breakdown")
        local oldLines = pfUI_config.meters.threatloglines
        pfUI_config.meters.threatloglines = "1"
        local one = BD.ThreatSeries(tester, cseg)
        ok(table.getn(one) == 1 and one[1] == "Tester", "Lines on the Threat chart: 1 draws only the one opened")
        pfUI_config.meters.threatloglines = "40"
        BD.Draw()
        ok(string.find(pfMeterBreakdown.chart.top:GetText() or "", "3 of 3", 1, true), "40 lines: everyone kept is drawn")
        pfUI_config.meters.threatloglines = oldLines
        local oldKeep = pfUI_config.meters.threatlogkeep
        pfUI_config.meters.threatlogkeep = "2"
        TH.at = GetTime()
        ME.Sample(cseg)
        local s2 = tl[table.getn(tl)].th
        ok(s2 and s2.Tank and s2.Tester and not s2.Healbot, "Players kept per fight: 2 keeps the top 2")
        ok(TH.Limit() >= 10, "the server is still asked for at least 10")
        pfUI_config.meters.threatlogkeep = "30"
        ok(TH.Limit() == 30, "keeping 30 asks the server for 30")
        pfUI_config.meters.threatlogkeep = oldKeep
        TH.list, TH.at, TH.estimated = oldList, oldAt, oldEst
      end
      pfUI_config.meters.threatlog = oldLog
      BD.tab = "chart"
    end
    -- custom displays: one spell's damage per player
    local cu = pfUI_config.meters.custom1
    cu.kind, cu.spell = "dmgspell", "Fireball"
    local crow = ME.Rows("custom1", "current")
    ok(crow[1] and crow[1].name == "Tester" and crow[1].value == 300, "a custom display: Fireball damage (" .. tostring(crow[1] and crow[1].value) .. ")")
    ME.CustomNames()
    local cm
    for _, m in ipairs(ME.MODES) do if m.key == "custom1" then cm = m end end
    ok(cm and cm.name == "Fireball" and cm.shown(), "named after its spell and in the menu")
    cu.spell = ""
    ok(not cm.shown(), "not in the menu without a spell")
    -- a window's look as text, taken by another window
    local mc2 = pfUI_config.meters
    local tex2 = mc2.win2.texture
    mc2.win1.texture = pfUI_DIR .. "img\\bars\\bar-steel"
    local str = ME.ExportLook({ cfg = 1 })
    ok(string.find(str, "^OCTOMETER1:") and not string.find(str, "mode="), "look exported without what it shows")
    local took = ME.ImportLook({ cfg = 2 }, str)
    ok(took > 10 and mc2.win2.texture == mc2.win1.texture, "another window takes the look (" .. took .. " settings)")
    ok(ME.ImportLook({ cfg = 2 }, "hello") == 0, "not a look: nothing taken")
    mc2.win2.texture = tex2
    mc2.win1.texture = pfUI_DIR .. "img\\bar_elvui"
    -- report the open tab
    BD.tab = "spells"
    BD.Draw()
    local rl = BD.ReportLines()
    ok(rl[1] and string.find(rl[1], "Tester") and rl[2] and string.find(rl[2], "^1%. "), "report the tab (" .. tostring(rl[2]) .. ")")
    -- (21 Nov 2026, Wolfahrt: Lua error reporting a death log) the Summary and Deaths tabs report too, as plain text
    local keepLogs, keepDeaths = tester.deathlogs, tester.deaths
    tester.deaths = 1
    tester.deathlogs = { { t = GetTime(), killer = "Onyxia", log = {
      { t = GetTime() - 2, kind = "dmg", amount = 1000, crit = true, spell = "Melee", who = "Onyxia", hp = 300, hpmax = 1000 },
      { t = GetTime() - 1, kind = "heal", amount = 400, spell = "Flash Heal", who = "Healer", hp = 700, hpmax = 1000 } } } }
    for _, tab in ipairs({ "deaths", "summary" }) do
      BD.tab = tab
      BD.Draw()
      local good, lines = pcall(BD.ReportLines)
      local clean = good and table.getn(lines) > 1
      for _, l in ipairs(good and lines or {}) do if type(l) ~= "string" or string.find(l, "|") then clean = false end end
      ok(clean, "report the " .. tab .. " tab: plain lines, no error (" .. tostring(good and lines[2] or lines) .. ")")
    end
    tester.deathlogs, tester.deaths = keepLogs, keepDeaths
    -- its menu shows over the breakdown window
    local strata = { BACKGROUND = 1, LOW = 2, MEDIUM = 3, HIGH = 4, DIALOG = 5, FULLSCREEN = 6, FULLSCREEN_DIALOG = 7, TOOLTIP = 8 }
    ok((strata[pfMeterMenu:GetFrameStrata()] or 0) > (strata[pfMeterBreakdown:GetFrameStrata()] or 9),
      "the Report menu is above the breakdown (" .. tostring(pfMeterMenu:GetFrameStrata()) .. ")")
    pfMeterBreakdown:Hide()
    -- each mode and its breakdown builds
    for _, m in ipairs(ME.MODES) do
      w1.mode = m.key
      local good, e = pcall(w1.Refresh, w1)
      ok(good, "mode " .. m.key .. " draws: " .. tostring(e))
      if w1.bars[1] and w1.bars[1].row and w1.bars[1].row.actor then
        good, e = pcall(ME.ShowDetails, w1, w1.bars[1].row)
        ok(good, "mode " .. m.key .. " breakdown: " .. tostring(e))
      end
    end
    w1.mode = "damage"
    -- test mode: a made-up fight with everything in it, real fights kept aside
    local realHistory, realOverall = ME.history, ME.overall
    local realTesterDamage = ME.Segment("current").actors.Tester.damage
    ok(ME.TestMode and ME.TestMode(true), "test mode on")
    local ts = ME.testSeg
    ok(ts and ts.test and ME.Segment("current") == ts and ME.Segment("overall") == ts, "every window shows the test fight")
    ok(ME.history == realHistory and ME.overall == realOverall and realHistory[1].actors.Tester.damage == realTesterDamage
      and not realHistory[1].actors.Garrosh, "the real fights are untouched")
    local ga, an, rx, ja = ts.actors.Garrosh, ts.actors.Anduin, ts.actors.Rexxar, ts.actors.Jaina
    ok(ga and ga.damage > 0 and ga.taken > ga.damage / 3 and next(ga.avoid), "the tank hits, takes the most and avoids (" .. tostring(ga and ga.taken) .. ")")
    ok(an and an.heal > 0 and an.overheal > 0 and an.dispels == 1 and an.power[pfUI.env.MANA or "Mana"], "a healer heals, overheals, dispels, gets mana")
    ok(rx and rx.deaths == 1 and rx.deathlogs[1].killer == "Onyxia" and table.getn(rx.deathlogs[1].log) > 0, "a death with its log")
    ok(ts.actors.Malfurion.ress == 1 and ga.cds >= 2 and ja.interrupts == 1 and ja.ilist[1].with == "Counterspell", "res, cooldowns, interrupt with its spell")
    ok(ts.actors["Gul'dan"].ff > 0 and ga.buffs["Battle Shout"] and ts.actors["Gul'dan"].debuffs["Curse of Agony"], "friendly fire and uptime")
    ok(ts.foes.Onyxia and ts.foes["Onyxian Whelp"] and ts.byspell["Flame Breath"] and table.getn(ts.timeline) > 100 and ts.boss == "Onyxia",
      "enemies, spells on the group, a chart, the boss")
    local frags = 0
    for _, a in pairs(ts.actors) do frags = frags + a.frags end
    ok(frags >= 5, "whelp kills (" .. frags .. ")")
    -- every bar opens its breakdown; every tab of every view draws
    w1.Refresh(w1)
    ok(w1.bars[1].row and w1.bars[1].row.actor and ts.actors[w1.bars[1].row.name], "test bars are the test fight's players")
    w1.bars[1]:Click()
    ok(pfMeterBreakdown:IsShown() and BD.seg == ts, "a test bar opens its breakdown")
    for _, t in ipairs(BD.TABS) do
      for _, k in ipairs(BD.KINDS) do
        BD.tab, BD.kind = t[1], k[1]
        local good, err = pcall(BD.Draw)
        ok(good, "test breakdown " .. t[1] .. " / " .. k[1] .. ": " .. tostring(err))
      end
    end
    BD.kind = "damage"
    -- links: Targets -> Onyxia -> who hit her -> back
    BD.actor = ga
    BD.tab = "targets"
    BD.Draw()
    local link
    for _, l in ipairs(BD.linesShown) do if l[1] == "Open Onyxia" then link = l.go end end
    ok(BD.listShown[1].name == "Onyxia" and BD.listShown[1].link and link, "a target is a link")
    link()
    ok(BD.foe == "Onyxia" and not BD.actor and BD.tab == "fsummary", "it opens the enemy")
    for _, t in ipairs(BD.FOETABS) do
      BD.tab = t[1]
      local good, err = pcall(BD.Draw)
      ok(good, "enemy tab " .. t[1] .. ": " .. tostring(err))
    end
    BD.tab = "fhitby"
    BD.Draw()
    local who = BD.listShown[1]
    ok(who and who.onclick, "who hit her are links")
    who.onclick()
    ok(BD.actor and BD.actor.name == who.name, "and open the player (" .. tostring(BD.actor and BD.actor.name) .. ")")
    BD.Back()
    ok(BD.foe == "Onyxia", "Back returns to the enemy")
    BD.Back()
    ok(BD.actor == ga and BD.tab == "targets", "and to the player")
    -- Summary lines jump to their tab
    BD.tab = "summary"
    BD.Draw()
    for _, l in ipairs(BD.linesShown) do if l[1] == "Damage taken" then l.go() end end
    ok(BD.tab == "taken", "Summary: Damage taken opens Taken")
    -- an enemy bar and a spell bar open their own views
    w1.mode = "enemytaken"
    w1.Refresh(w1)
    w1.bars[1]:Click()
    ok(BD.foe and not BD.actor, "an enemy bar opens the enemy (" .. tostring(BD.foe) .. ")")
    w1.mode = "byspell"
    w1.Refresh(w1)
    w1.bars[1]:Click()
    ok(BD.bspell and pcall(BD.Draw), "a spell bar opens the spell (" .. tostring(BD.bspell) .. ")")
    w1.mode = "damage"
    -- menus of everyone / every enemy
    ok(pcall(BD.PeopleMenu, pfMeterBreakdown.who) and pcall(BD.FoeMenu, pfMeterBreakdown.foes), "people and enemy menus")
    -- the displays at the top: pick another one inside the breakdown
    ok(table.getn(BD.GROUPS) >= 4 and pfMeterBreakdown.groups[1], "a display picker per group (" .. table.getn(BD.GROUPS) .. ")")
    BD.actor, BD.foe, BD.bspell = ga, nil, nil
    BD.SetMode("heal")
    ok(BD.mode == "heal" and BD.kind == "heal" and BD.actor, "healing picked: healing spells")
    local litGroup
    for _, b in ipairs(pfMeterBreakdown.groups) do if b.lit then litGroup = b.group end end
    ok(litGroup == "Healing", "its group is lit (" .. tostring(litGroup) .. ")")
    BD.SetMode("interrupts")
    ok(BD.tab == "utility", "interrupts open Utility")
    BD.SetMode("enemytaken")
    ok(BD.foe and not BD.actor, "an enemy display opens its top enemy (" .. tostring(BD.foe) .. ")")
    BD.SetMode("damage")
    ok(BD.actor and not BD.foe, "back to a player for damage")
    ok(pcall(BD.ModeMenu, pfMeterBreakdown.groups[1], BD.GROUPS[1]), "a group's menu opens")
    if pfMeterMenu then pfMeterMenu:Hide() end
    if pfMeterMenu then pfMeterMenu:Hide() end
    ME.TestMode(false)
    ok(not ME.testOn and ME.Segment("current") == realHistory[1] and not pfMeterBreakdown:IsShown(), "test mode off: the real fight is back")
    w1.Refresh(w1)
    -- report to party
    Mock.chat = {}
    local envSend = pfUI.env.SendChatMessage
    pfUI.env.SendChatMessage = function(msg, ch) table.insert(Mock.chat, { msg, ch }) end
    w1.report:Click()
    pfMeterMenu.buttons[2]:Click()
    ok(Mock.chat[1] and string.find(Mock.chat[1][1], "Damage Done") and Mock.chat[1][2] == "PARTY", "report title to party")
    ok(Mock.chat[2] and string.find(Mock.chat[2][1], "1. Tester"), "report lines")
    pfUI.env.SendChatMessage = envSend
  end

  -- window settings menu (the three-line button)
  if w1 then
    w1.menu:Click()
    ok(pfMeterMenu:IsShown(), "window menu opens")
    local function find(label)
      for _, b in ipairs(pfMeterMenu.buttons) do
        if b:IsShown() and b.text.text and string.find(b.text.text, label, 1, true) then return b end
      end
    end
    ok(not find("Docked in the chat panel") and find("Lock position") and find("Merge pets") and find("All meter options"), "menu has lock, tracking and options, no docking (removed 24 Oct)")
    -- lock: hides the resize grip, stays open
    ok(w1.grip:IsShown(), "free window has a resize grip")
    find("Lock position"):Click()
    ok(pfUI_config.meters.win1.lock == "1" and not w1.grip:IsShown() and pfMeterMenu:IsShown(), "lock hides the grip, menu stays open")
    find("Lock position"):Click()
    -- bar height cycles
    local before = pfUI_config.meters.win1.barheight
    find("Bar height"):Click()
    ok(pfUI_config.meters.win1.barheight ~= before, "bar height changes (" .. before .. " -> " .. pfUI_config.meters.win1.barheight .. ")")
    pfUI_config.meters.win1.barheight = before
    -- rank numbers off
    find("Rank numbers"):Click()
    w1.Refresh(w1)
    ok(pfUI_config.meters.win1.rank == "0" and w1.bars[1].left.text == "Tester", "rank numbers off (" .. tostring(w1.bars[1].left.text) .. ")")
    find("Rank numbers"):Click()
    pfMeterMenu:Hide()

    -- resize with the grip: the new size is kept
    w1.GetWidth = function() return 333 end
    w1.GetHeight = function() return 222 end
    Mock.Run(w1.grip, "OnMouseDown")
    Mock.Run(w1.grip, "OnMouseUp")
    ok(pfUI_config.meters.win1.width == "333" and pfUI_config.meters.win1.height == "222", "resized window keeps its size")
    w1.GetWidth, w1.GetHeight = nil, nil

    -- dock and undock while playing (a stand-in right chat)
    local chat = CreateFrame("Frame", "pfTestChatRight", UIParent)
    chat.panelTop = CreateFrame("Frame", nil, chat)
    local oldChat = pfUI.chat
    pfUI.chat = { right = chat }
    pfUI_config.chat.right.enable = "1"
    pfUI.thirdparty.meters.state = nil
    ME.SetDocked(w1, true)
    ok(w1.free and pfUI_config.thirdparty.pfmeter.dock == "0" and not pfUI.thirdparty.meters.damage, "docking is gone: a window stays free")
    ME.SetDocked(w1, false)
    ok(w1.free and w1:IsShown() and pfUI_config.thirdparty.pfmeter.dock == "0", "undock: free window")
    ok(not pfUI.thirdparty.meters.state, "nothing docked: chat back")
    pfUI.chat = oldChat
  end

  -- the fight ends a second after the group leaves combat; named after the enemy
  fighting = false
  Mock.now = Mock.now + 1.5
  pfMetersParser.tick, pfMetersParser.check = 0, 0
  Mock.Run(pfMetersParser, "OnUpdate")
  ok(ME.current == nil and ME.history[1] and ME.history[1].name == "Hogger", "fight ended, named Hogger (" .. tostring(ME.history[1] and ME.history[1].name) .. ")")
  ok(ME.history[1].trash, "no boss: a trash fight")

  -- time measure: per second over each player's active time, or the whole fight
  local hog = ME.history[1]
  local a1 = hog.actors.Tester
  local before = ME.Rows("dps", "current")[1].value
  pfUI_config.meters.timemeasure = "effective"
  local after = ME.Rows("dps", "current")[1].value
  ok(math.abs(after - a1.damage / ME.Duration(hog)) < .01 and after ~= before, "whole-fight DPS (" .. before .. " -> " .. after .. ")")
  pfUI_config.meters.timemeasure = "active"

  -- trash fights in a row merge into one
  local n0 = table.getn(ME.history)
  local s2 = ME.StartFight()
  ME.Actor(s2, "Tester", { class = "MAGE" }).damage = 100
  s2.enemies["Gnoll"] = 100
  ME.EndFight()
  ok(table.getn(ME.history) == n0 and ME.history[1] == hog and hog.actors.Tester.damage == a1.damage,
    "the next trash fight merged into the last (" .. tostring(hog.actors.Tester.damage) .. ")")
  ok(string.find(hog.name, "%(2%)"), "named as merged trash (" .. tostring(hog.name) .. ")")

  -- (25 Nov 2026, code review) overall DPS stays true past the kept fights; merged trash counts only its fighting time
  do
    local keep = { overall = ME.overall, history = ME.history, current = ME.current, hist = pfUI_config.meters.history,
                   merge = pfUI_config.meters.mergetrash, now = Mock.now }
    ME.Reset()
    pfUI_config.meters.history = "10"
    pfUI_config.meters.mergetrash = "0"
    for i = 1, 12 do
      local s = ME.StartFight()
      ME.overall.actors.Tester = ME.overall.actors.Tester or { name = "Tester", damage = 0 }
      ME.overall.actors.Tester.damage = ME.overall.actors.Tester.damage + 1000
      s.boss = "Boss" .. i
      s.last = s.start + 10
      ME.EndFight()
      while table.getn(ME.history) > 10 do table.remove(ME.history) end
    end
    ok(math.abs(ME.overall.actors.Tester.damage / ME.Duration(ME.overall) - 100) < .01,
      "12 fights of 10 s at 100 a second: overall DPS 100 (" .. ME.Duration(ME.overall) .. " s)")
    ME.Reset()
    pfUI_config.meters.mergetrash = "1"
    local a = ME.StartFight() a.enemies.Gnoll = 1 a.last = a.start + 10 ME.EndFight()
    Mock.now = Mock.now + 40
    local b = ME.StartFight() b.enemies.Gnoll = 1 b.last = b.start + 10 ME.EndFight()
    ok(table.getn(ME.history) == 1 and ME.Duration(ME.history[1]) == 20 and ME.Duration(ME.overall) == 20,
      "two 10 s trash pulls 30 s apart, merged: 20 s, not 50 (" .. ME.Duration(ME.history[1]) .. ")")
    ME.overall, ME.history, ME.current = keep.overall, keep.history, keep.current
    pfUI_config.meters.history, pfUI_config.meters.mergetrash, Mock.now = keep.hist, keep.merge, keep.now
  end

  -- threat: parse, ask, warn
  local TH = ME.threat
  if TH then TH.JUDGE_KEEP, TH.MYDOTS_KEEP = 0, 0 end  -- (settings change between asks in the same instant)
  ok(TH, "threat module loaded")
  if TH then
    local list = TH.Parse("TWTv4=Tankguy:1:5000:100:1;Tester:0:4600:92:1;Healbot:0:1000:20:0#TMTv1=x")
    ok(list and table.getn(list) == 3 and list[1].name == "Tankguy" and list[1].tank, "threat answer parsed")
    -- asking: in a group, target a mob in combat
    fighting = true
    UnitExists = function(u) return u == "target" or partyNames[u] ~= nil end
    UnitCanAttack = function(a, b) return b == "target" end
    UnitClassification = function() return "elite" end   -- the server answers elites and bosses only
    local oldIsPlayer = UnitIsPlayer
    UnitAffectingCombat = function(u) return u == "target" or (fighting and partyNames[u] ~= nil) end
    Mock.sent = {}
    TH.at = 0
    TH.Ask()
    ok(Mock.sent[1] and Mock.sent[1][1] == "TWT_UDTSv4" and Mock.sent[1][3] == "PARTY", "asks the server in a party")
    Mock.sounds = {}
    Mock.Fire("CHAT_MSG_ADDON", "TWT", "TWTv4=Tankguy:1:5000:100:1;Tester:0:4600:92:1;Healbot:0:1000:20:0", "PARTY", "Tester")
    ok(TH.list and TH.list[2].name == "Tester", "answer stored")
    ok(table.getn(Mock.sounds) == 0, "no warning at 84% of the pull point")
    TH.takenAt = nil  -- (a moment later: answers in a burst wait for the next take)
    Mock.Fire("CHAT_MSG_ADDON", "TWT", "TWTv4=Tankguy:1:5000:100:1;Tester:0:5100:102:1", "PARTY", "Tester")
    ok(table.getn(Mock.sounds) == 1, "warning past 90% of the pull point")
    -- (22 Nov 2026, /pfperf in a raid: the target frame 32 ms) aura changes redraw a frame at most every AURA_EVERY s
    do
      local uf = pfUI.uf
      local fr = { label = "target", id = "", predictAt = 1e12, baseAt = 1e12, config = {} }
      local realRefresh, n = uf.RefreshUnit, 0
      uf.RefreshUnit = function(self, f, what) if what == "aura" then n = n + 1 end end
      local realTime = GetTime
      local t = 500
      GetTime = function() return t end
      local keepThis = _G.this
      _G.this = fr
      fr.update_aura = true uf.OnUpdate()
      fr.update_aura = true uf.OnUpdate()
      local first = n
      t = t + uf.AURA_EVERY + .01
      uf.OnUpdate()
      ok(first == 1 and n == 2 and not fr.update_aura, "two aura changes at once redraw once, the next after the wait ("
        .. first .. ", " .. n .. ")")
      _G.this = keepThis
      GetTime, uf.RefreshUnit = realTime, realRefresh
    end
    -- (22 Nov 2026, /pfperf in a raid) the debuff scanner only matches tick lines that can be "afflicted by" ones
    do
      local LD = pfUI.api.libdebuff
      ok(LD and LD.afflicted == " is afflicted by " and LD.ScanTarget and LD.auraWatch, "debuff scanner: plain find before the pattern ("
        .. tostring(LD and LD.afflicted) .. ")")
    end
    -- (22 Nov 2026, user's /pfperf in a raid: meters-threat the costliest add-on) a burst of answers (every raider's
    -- ask brings one) is read once, not once per message; the newest few wait for the next take
    do
      local realParse, parsed = TH.Parse, 0
      TH.Parse = function(m) parsed = parsed + 1 return realParse(m) end
      TH.takenAt = nil
      for i = 1, 30 do
        Mock.Fire("CHAT_MSG_ADDON", "TWT", "TWTv4=Tankguy:1:5000:100:1;Tester:0:" .. (5100 + i) .. ":102:1", "PARTY", "Tester")
      end
      ok(parsed == 1 and table.getn(TH.inbox) == 4, "30 answers at once: 1 read now, the newest 4 wait (" .. parsed .. " read, "
        .. table.getn(TH.inbox) .. " waiting)")
      TH.takenAt = nil
      TH.Take()
      ok(TH.list and TH.list[1].threat >= 5130 and not TH.inbox[1], "the next take has the newest numbers (" .. tostring(TH.list and TH.list[1].threat) .. ")")
      TH.Parse = realParse
      -- back to the answer the next checks read
      TH.list, TH.base, TH.takenAt = nil, nil, nil
      Mock.Fire("CHAT_MSG_ADDON", "TWT", "TWTv4=Tankguy:1:5000:100:1;Tester:0:5100:102:1", "PARTY", "Tester")
    end
    -- (25 Nov 2026, code review) a made-up threat line on the guild channel (or a whisper) is not the server's: it
    -- changes nothing, and only an answer to our own fresh ask switches normal mobs on for good
    do
      local keepList, keepOK, keepAsk, keepAns = TH.list, pfUI_config.meters.normalok, TH.askAt, TH.ansAsk
      TH.takenAt = nil
      for _, ch in ipairs({ "GUILD", "OFFICER", "WHISPER", "SAY" }) do
        Mock.Fire("CHAT_MSG_ADDON", "Anything", "TWTv4=Faker:1:999999:100:1", ch, "Faker")
      end
      ok(TH.list == keepList and not TH.inbox[1] and (TH.refused.GUILD or 0) >= 1,
        "a threat line on the guild channel or a whisper is turned away")
      local realKind = TH.ServerKind
      TH.ServerKind = function() return false end -- a normal mob
      pfUI_config.meters.normalok = "0"
      TH.askAt, TH.ansAsk = GetTime() - 30, nil -- our last ask was long ago: this answer is not ours
      TH.takenAt = nil
      Mock.Fire("CHAT_MSG_ADDON", "TWT", "TWTv4=Tankguy:1:5000:100:1;Tester:0:5100:102:1", "RAID", "Someone")
      ok(pfUI_config.meters.normalok == "0", "an answer someone else's ask brought does not switch normal mobs on")
      TH.askAt, TH.ansAsk = GetTime(), nil -- just asked
      TH.takenAt = nil
      Mock.Fire("CHAT_MSG_ADDON", "TWT", "TWTv4=Tankguy:1:5000:100:1;Tester:0:5100:102:1", "PARTY", "Tester")
      ok(pfUI_config.meters.normalok == "1", "an answer to our own ask does")
      TH.ServerKind = realKind
      TH.list, pfUI_config.meters.normalok, TH.askAt, TH.ansAsk, TH.takenAt = keepList, keepOK, keepAsk, keepAns, nil
    end
    local w2 = pfMeter2
    if w2 then
      w2.Refresh(w2)
      -- (12 Nov 2026) the pull line first, then the players; threat and % in their own columns
      -- (20 Nov 2026) the pull line, the column headings, then the players
      -- (24 Dec 2026, "number one should be ontop of 2") the headings, the holder, the players; the pull line in the panel over them
      local bh, b2, b3, b1 = w2.bars[1], w2.bars[2], w2.bars[3]
      for _, b in ipairs(w2.bars) do if b:IsShown() and b.row and b.row.pullrow == "pull" then b1 = b end end
      ok(bh and bh.row and bh.row.pullrow == "head" and bh.pct.text == "%", "the column headings over the players")
      -- (20 Nov 2026, user: "nothing ever goes above tank without [the boss targeting them]") the tank first on Aggro;
      -- Tester's 102% of the tank is 92% of their own pull point (110%)
      ok(b2 and string.find(b2.left.text or "", "Tankguy") and b2.pct and (b2.pct.text or "") ~= "" and not string.find(b2.pct.text, "%%")
        and string.find(b3.left.text or "", "Tester") and string.find(b3.pct.text or "", "^92%%"), "threat window: the tank first, then % of each one's pull point")
      ok(b1 and b1.row and b1.row.pullrow == "pull" and string.find(b1.left.text or "", "Pull at", 1, true) and math.abs(b1.row.value / b1.row.max - 5100 / 5500) < .001 and string.find(b1.left.text or "", "5.50k", 1, true) and (b1.mid.text or "") == "" and b1.pct.text == "+400",
        "threat window: the pull line (" .. tostring(b1 and b1.left and b1.left.text) .. " / " .. tostring(b1 and b1.mid and b1.mid.text) .. " / " .. tostring(b1 and b1.pct and b1.pct.text) .. ")")
      ok(b3.mid.text == "5.10k" and (b3.right.text or "") == "" and string.find(b2.left.text or "", "^|c%x+1%.|r"), "threat and % in two columns; ranks start under the pull line")
      ok(string.find(w2.seg.text or "", "Onyxia") or (w2.seg.text or "") ~= nil, "the mob's name beside the title")
      ok(string.find(Mock.sent[1][2] or "", "^limit=%d+$") and tonumber(string.sub(Mock.sent[1][2], 7)) >= 10, "asks for at least 10 players (" .. tostring(Mock.sent[1][2]) .. ")")
      w2.visibleRows = 18
      ok(TH.Limit() == 18, "asks for as many players as the threat window shows")
      w2.visibleRows = 90
      ok(TH.Limit() == 40, "at most 40")
      -- a long answer in two parts: both parts join
      local j = TH.Join(TH.Parse("TWTv4=A:1:900:100:1;B:0:800:88:1"), TH.Parse("TWTv4=C:0:700:77:1;B:0:850:94:1"))
      ok(table.getn(j) == 3 and j[2].name == "B" and j[2].threat == 850 and j[3].name == "C", "two parts of an answer join, newer numbers win")
      -- as the tank: the lead on the next player
      local svn = UnitName
      UnitName = function(u) return u == "player" and "Tankguy" or svn(u) end
      local kind, lead, nxt = TH.Pull()
      ok(kind == "lead" and lead == -100 and nxt.name == "Tester", "the tank sees the lead on the next player (" .. tostring(lead) .. ")")
      UnitName = svn
    end
    -- moved from OctoBG: the cap against the pull point or the top players
    local mc = pfUI_config.meters
    local l2 = TH.Parse("TWTv4=Tankguy:1:5000:100:1;Tester:0:4600:92:1;Healbot:0:1000:20:0")
    mc.threatwarn, mc.threatref, mc.tnear = "90", "1", "80"
    local j = TH.Judge(l2)
    ok(math.abs(j.share - 92) < .01 and j.state == 3, "92% of the tank: past a 90% cap (" .. j.share .. ")")
    mc.threatref = "pull"
    j = TH.Judge(l2)
    ok(math.abs(j.share - 92 / 110 * 100) < .01 and j.state == 2, "of the pull point: near the cap")
    j = TH.Judge(TH.Parse("TWTv4=Tester:1:6000:100:1;Tankguy:0:5500:92:1"))
    ok(j.aggro and j.nextName == "Tankguy" and string.find(TH.Text(j), "next Tankguy 92%%"), "with aggro: the next player and their name")
    -- (20 Nov 2026, Shemp) threat on the way: DoT ticks left, the cast, "aggro in x s"
    if TH.Predict then
      local svDots, svK = TH.MyDots, TH.k.Tester
      TH.ticks, TH.hits, TH.samples, TH.cast = {}, {}, {}, nil
      TH.k.Tester = 1
      mc.tpredict, mc.tpredsec = "1", "8"
      TH.LearnHit({ kind = "dmg", src = "Tester", spl = "Corruption", amt = 450, dot = true }, 100)
      TH.LearnHit({ kind = "dmg", src = "Tester", spl = "Corruption", amt = 450, dot = true }, 103)
      ok(TH.ticks.Corruption.amt == 450 and math.abs(TH.ticks.Corruption.gap - 3) < .01, "a DoT's tick and its gap are learnt")
      TH.MyDots = function() return { { name = "Corruption", left = 9 } } end
      TH.list = l2   -- Tester 4600, tank 5000 in melee: pulls at 5500, 900 to go
      local pend, steps = TH.OnTheWay(GetTime())
      ok(pend == 1350 and table.getn(steps) == 3 and math.abs(steps[1][1] - 3) < .01, "3 ticks left: 1350 threat on the way (" .. pend .. ")")
      local p = TH.Predict()
      ok(p and p.stopNow and math.abs(p.aggroIn - 6) < .01, "the DoTs alone pull at the 2nd tick, in 6 s")
      j = TH.Judge(l2)
      ok(j.pendShare and math.abs(j.pendShare - 5950 / 5500 * 100) < .1 and string.find(TH.Text(j), "DoTs pull in 6 s"),
        "label: threat on the way and the DoT countdown (" .. TH.Text(j) .. ")")
      -- no DoTs: the pace of the last seconds
      TH.MyDots = function() return {} end
      TH.samples = { { 0, 4000, 5000 }, { 2, 4600, 5000 } }
      p = TH.Predict()
      ok(p and not p.stopNow and math.abs(p.aggroIn - 3) < .01, "300 threat a second: aggro in 3 s")
      -- the cast you are casting counts until it lands
      TH.hits["Shadow Bolt"] = 1000
      TH.cast = { name = "Shadow Bolt", ends = GetTime() + 1 }
      p = TH.Predict()
      ok(p and p.stopNow and math.abs(p.aggroIn - 1) < .05, "a Shadow Bolt on its way pulls as it lands")
      TH.LearnHit({ kind = "dmg", src = "Tester", spl = "Shadow Bolt", amt = 1000 })
      ok(TH.cast == nil, "the hit landing clears the cast")
      mc.tpredict = "0"
      ok(TH.Predict() == nil and not TH.Judge(l2).pendShare, "switched off: nothing predicted")
      mc.tpredict = "1"
      TH.MyDots, TH.k.Tester, TH.samples, TH.ticks, TH.hits = svDots, svK, {}, {}, {}
    end
    -- the label goes on your target's nameplate
    local Fx = pfUI.plates and pfUI.plates.Fx
    if Fx then
      local tplate = CreateFrame("Frame", nil, UIParent)
      tplate.istarget = true
      Fx.seen[tplate] = GetTime()
      TH.list, TH.at = l2, GetTime()
      mc.tlabel, mc.tlook, mc.twhere = "1", "words", "above"
      TH.Draw()
      local lp = TH.label.points and TH.label.points[1]
      ok(TH.label:IsShown() and lp and lp[2] == tplate and string.find(TH.label.text.text or "", "Threat"), "label above the target's plate")
      mc.twhere = "screen"
      TH.Draw()
      lp = TH.label.points and TH.label.points[1]
      ok(lp and lp[2] == pfThreatBox, "or in the box you place")
      mc.twhere = "above"
      Fx.seen[tplate] = nil
    end
    -- a popup when you pass your cap
    mc.threatflash = "1"
    TH.warned = nil
    TH.Popups({ share = 120, state = 3 })
    ok(pfThreatAlert:IsShown() and pfThreatAlert.text.text == mc.threatpopup, "the popup shouts your message")
    -- OctoBG's settings taken over once
    local oldDB, oldImp = OctoBGDB, mc.timported
    OctoBGDB = { threat = { enabled = true, look = "bar", where = "below", limit = 70, ref = 2, popupText = "Back off!" } }
    mc.timported = "0"
    ok(TH.ImportOctoBG() and mc.tlook == "bar" and mc.twhere == "below" and mc.threatwarn == "70" and mc.threatref == "2"
      and mc.threatpopup == "Back off!", "OctoBG's threat settings taken over")
    ok(not TH.ImportOctoBG(), "only once")
    OctoBGDB, mc.timported = oldDB, oldImp
    mc.tlook, mc.twhere, mc.threatwarn, mc.threatref, mc.threatpopup = "words", "above", "90", "pull", "THREAT - back off!"
  end

  -- ClassicAPI's combat log (25 Oct 2026): the same fight told by COMBAT_LOG_EVENT_UNFILTERED subevents
  do
    ME.Reset()
    ME.who = {}
    fighting = true
    hp.player = 2800
    local GRP, HOST = 0x511, 0x548   -- mine / friendly player; hostile npc
    local g = ME.ClogHandle
    ok(g and ME.ClogGroup(GRP) and ME.ClogGroup(0x1000) and not ME.ClogGroup(HOST), "clog: group and pet flags are told from a hostile npc's")
    ok(not ME.clog, "the text lines are read until the first event")
    g(1, "SPELL_DAMAGE", false, "0xA", "Tester", GRP, 0, "0xB", "Hogger", HOST, 0, 133, "Fireball", 4, 300, 0, 4, nil, nil, nil, 1, nil, nil, nil)
    ok(ME.clog, "the first event switches the text lines off")
    g(2, "SWING_DAMAGE", false, "0xA", "Tester", GRP, 0, "0xB", "Hogger", HOST, 0, 120, 0, 1, nil, nil, nil, nil, 1)
    g(3, "SPELL_INTERRUPT", false, "0xA", "Tester", GRP, 0, "0xB", "Kobold Geomancer", HOST, 0, 2139, "Counterspell", 64, 133, "Fireball", 4)
    g(4, "SPELL_HEAL", false, "0xC", "Healbot", GRP, 0, "0xA", "Tester", GRP, 0, 2061, "Flash Heal", 2, 500, 0, 0, 1)
    g(5, "SPELL_MISSED", false, "0xB", "Hogger", HOST, 0, "0xA", "Tester", GRP, 0, 0, "Smash", 1, "DODGE")
    g(6, "SPELL_CAST_SUCCESS", false, "0xC", "Healbot", GRP, 0, "0xA", "Tester", GRP, 0, 527, "Dispel Magic", 2)
    g(7, "SPELL_DISPEL", false, "0xC", "Healbot", GRP, 0, "0xA", "Tester", GRP, 0, 0, nil, 0, 589, "Shadow Word: Pain", 32, "DEBUFF")
    g(8, "SPELL_AURA_APPLIED", false, "0xA", "Tester", GRP, 0, "0xB", "Hogger", HOST, 0, 589, "Shadow Word: Pain", 32, "DEBUFF")
    g(9, "SPELL_ENERGIZE", false, "0xC", "Healbot", GRP, 0, "0xA", "Tester", GRP, 0, 1, "Innervate", 8, 200, 0)
    g(10, "PARTY_KILL", false, "0xA", "Tester", GRP, 0, "0xB", "Hogger", HOST, 0)
    g(11, "UNIT_DIED", true, nil, nil, 0x80000000, 0, "0xB", "Hogger", HOST, 0)
    -- no interest in two strangers
    g(12, "SPELL_DAMAGE", false, "0xD", "Rando", HOST, 0, "0xE", "Boar", HOST, 0, 133, "Fireball", 4, 999, 0, 4)
    local cs = ME.current
    local ca = cs and cs.actors.Tester
    local ch = cs and cs.actors.Healbot
    ok(ca and ca.damage == 420 and not ca.targets.Boar, "clog: damage counted, strangers ignored (" .. tostring(ca and ca.damage) .. ")")
    local cf = ca and ca.spells["Fireball"]
    ok(cf and cf.hits == 1 and cf.crits == 1 and cf.max == 300, "clog: the critical flag")
    local cm = ca and ca.spells["Melee"]
    ok(cm and cm.how.glancing == 1, "clog: the glancing flag")
    ok(ca and ca.ncasts == 0, "clog: a hit does not count a cast of its own")
    ok(ca and ca.interrupts == 1 and ca.ilist[1].spell == "Fireball" and ca.ilist[1].with == "Counterspell", "clog: interrupted spell and the interrupting one")
    ok(ch and ch.heal == 200 and ch.overheal == 300, "clog: heal split into effective and over")
    ok(ca and ca.avoid.dodge == 1, "clog: dodge")
    ok(ch and ch.dispels == 1 and ch.dlist[1].aura == "Shadow Word: Pain" and ch.dlist[1].target == "Tester", "clog: dispel names the dispeller and the aura")
    ok(ch and ch.casts["Dispel Magic"] == 1, "clog: a cast")
    ok(ca and ca.power[MANA or "Mana"] == 200, "clog: resource gained (credited to who gets it)")
    ok(ca and ca.frags == 1, "clog: the kill goes to who PARTY_KILL names")
    -- Power Overwhelming (spell 51714) damages your OWN pet; with pets merged the pet rolls into you, so the source
    -- and the target are both you. That must be friendly fire, not your damage - it was inflating Demonology warlock
    -- DPS (Tom on Discord, 1 Jan 2027).
    do
      local keepMerge = pfUI_config.meters.mergepets
      pfUI_config.meters.mergepets = "1"
      ME.SetOwner("Impy", "Tester")
      local dmg0, ff0, taken0 = ca.damage, ca.ff or 0, ca.taken or 0
      g(13, "SPELL_DAMAGE", false, "0xA", "Tester", GRP, 0, "0xP", "Impy", 0x1001, 0, 51714, "Power Overwhelming", 32, 100, 0, 32)
      ok(ca.damage == dmg0 and not ca.spells["Power Overwhelming"],
        "clog: damage to your own pet is not your damage (+" .. tostring(ca.damage - dmg0) .. ")")
      ok(ca.ff == ff0 + 100 and ca.taken == taken0 + 100, "clog: your own-pet damage counts as friendly fire and as taken")
      pfUI_config.meters.mergepets = keepMerge
    end
    -- the text lines are off now: the same hit in chat adds nothing
    local before = ca and ca.damage
    Mock.Fire("CHAT_MSG_COMBAT_SELF_HITS", "You hit Hogger for 120.")
    ok(ca and ca.damage == before, "clog: the text lines step aside")
    ok(string.find(ME.ClogStatus(), "In use") ~= nil or not ME.ClogAvailable(), "clog: a status line")
    ME.clog = nil
  end

  UnitName = realUnitName
  pfUI.env.UnitHealth = envUnitHealth
  for k, f in pairs(saved) do _G[k] = f end
  Mock.party, Mock.raid = 0, 0
  fighting = false
  ME.Reset()
  ok(table.getn(ME.history) == 0 and not ME.current, "reset clears everything")
end

-- ---------------------------------------------------------------- phase 6: combat text
local SB = pfUI.sctB
ok(pfUI.sct and SB and SB.SCT and SB.db, "combat text loaded with its settings")
if pfUI.sct and SB and SB.db then
  local CTX = SB.SCT
  local s = pfUI_config.sct
  local tableBefore = SB.db.sct
  ok(s.speed == 1 and not s.fromOctoBG, "at UpsiUI's load: defaults (OctoBG not loaded yet)")
  -- OctoBG loads after pfUI; at login its settings are there (combat text was off in OctoBG)
  OctoBGDB = { sct = { speed = 1.5, enabled = false, areas = { inc = { x = -321, size = 24 } } } }
  pfUI.sct.ImportOctoBG()
  ok(s.speed == 1.5 and s.areas.inc.x == -321 and s.areas.inc.size == 24, "OctoBG's combat text settings copied at login")
  ok(s.fromOctoBG, "marked as copied from OctoBG")
  ok(s.enabled == true, "UpsiUI's on / off kept (OctoBG's was off)")
  ok(SB.db.sct == tableBefore, "the same settings table (live options keep working)")
  s.speed = 1.2
  pfUI.sct.ImportOctoBG()
  ok(s.speed == 1.2, "copied only once")
  s.speed = 1.5
  ok(s.areas.out and s.areas.out.anim and s.plates and s.events.outMelee, "missing settings filled from the defaults")
  ok(type(s.enabled) == "boolean" and type(s.speed) == "number", "settings keep real Lua values")
  ok(pfUI.sct:On(), "combat text on (OctoBG hands over to it)")

  -- login: the five areas are built as pfUI movers
  SB:Fire("OBG_INIT")
  local inc = pfCombatTextIncoming
  ok(inc and pfUI.movables["pfCombatTextIncoming"], "areas are UpsiUI movers (/moveui)")
  ok(pfCombatTextNotes and pfCombatTextOutgoing and pfCombatTextHealing and pfCombatTextExtra, "all five areas")
  local _, _, _, ax, ay = inc:GetPoint()
  ok(ax == -321, "area placed from its x (" .. tostring(ax) .. ")")

  -- a drop in layout mode: x / y come from pfUI's saved mover position
  pfUI_config.position.pfCombatTextIncoming = { anchor = "CENTER", xpos = -100, ypos = 50 }
  inc:OnMove()
  ok(s.areas.inc.x == -100 and s.areas.inc.y == 50, "moved area keeps its new x / y (" .. s.areas.inc.x .. "," .. s.areas.inc.y .. ")")
  ok(pfUI_config.position.pfCombatTextIncoming == nil, "mover position folded into x / y")

  -- texts show
  local before = CTX.nlive
  local good, e = pcall(CTX.Show, CTX, "-1234", 1, .2, .2, "inc", { crit = true })
  ok(good and CTX.nlive == before + 1, "a combat text shows: " .. tostring(e))
  -- (12 Nov 2026, Lobo) an area hidden with layout mode's Hide shows no texts
  do
    pfUI_config.unlock.hidden = pfUI_config.unlock.hidden or {}
    pfUI_config.unlock.hidden.pfCombatTextNotes = "1"
    local n0 = CTX.nlive
    CTX:Show("KILLING BLOW", 1, 1, 1, "note")
    ok(CTX.nlive == n0, "Notes hidden in layout mode: its texts stay away")
    pfUI_config.unlock.hidden.pfCombatTextNotes = nil
    CTX:Show("KILLING BLOW", 1, 1, 1, "note")
    ok(CTX.nlive == n0 + 1, "shown again: its texts come back")
  end
  good, e = pcall(CTX.TestMode, CTX, true)
  ok(good and CTX:Testing(), "test mode starts: " .. tostring(e))
  good, e = pcall(CTX.TestRound, CTX)
  ok(good and CTX.nlive > before + 1, "a test round shows texts: " .. tostring(e))
  CTX:TestMode(false)
  CTX:Clear()
  ok(CTX.nlive == 0, "cleared")

  -- layout mode shows samples in each area
  ok(pfUI.unlock and pfUI.unlock:GetScript("OnShow"), "layout mode hooked")

  -- options proxies write real values back
  local Nat = pfUI.gui.Native(function() return pfUI_config.sct end)
  Nat.shadow = "0"
  ok(pfUI_config.sct.shadow == false, "tick box writes false")
  Nat.shadow = "1"
  ok(pfUI_config.sct.shadow == true and Nat.shadow == "1", "and true")
  Nat.speed = "1.25"
  ok(pfUI_config.sct.speed == 1.25, "slider writes a number")
  local Ev = pfUI.gui.Native(function() return pfUI_config.sct.events.outMelee end)
  Ev.rgb = "0.5,0.25,1,1"
  ok(pfUI_config.sct.events.outMelee.r == .5 and pfUI_config.sct.events.outMelee.b == 1, "colour writes r, g, b")
  ok(Ev.rgb == "0.5,0.25,1,1", "colour reads back")

  -- /pfui sct test
  SlashCmdList.PFUI("sct test")
  ok(CTX:Testing(), "/pfui sct test starts the test")
  SlashCmdList.PFUI("sct test")
  ok(not CTX:Testing(), "and stops it")
  CTX:Clear()
end

-- the combat text's detailed tests (moved from OctoBG with the engine)
octo_ok = ok
if pfUI.sctB and pfUI.sctB.db then dofile(DIR .. "/tests/sct.lua") end

-- ---------------------------------------------------------------- map style (SexyMap)
local MAP = pfUI.minimap
ok(MAP and MAP.ApplyStyle and MAP.PRESETS, "map style loaded")
if MAP and MAP.ApplyStyle then
  local MS = pfUI_config.mapstyle
  local mask
  Minimap.SetMaskTexture = function(self, t) mask = t end
  Minimap.GetWidth = function() return 140 end

  -- pfQuest's minimap pins follow the shape (Javelin, 20 Nov 2026: pins outside a round map)
  do
    local was = MS.shape
    MS.shape = "square"
    ok(MAP.PinInside(55, 55, 8) and not MAP.PinInside(64, 0, 8), "pins: square map keeps its corners, edge pad")
    MS.shape = "round"
    ok(not MAP.PinInside(55, 55, 8) and MAP.PinInside(0, -60, 8) and MAP.PinInside(40, 40, 8), "pins: round map drops the corners")
    MS.shape = "diamond"
    ok(not MAP.PinInside(35, 35, 8) and MAP.PinInside(30, 0, 8), "pins: diamond")
    MS.shape = "corner-tl"
    ok(MAP.PinInside(-55, -55, 8) and not MAP.PinInside(55, 55, 8), "pins: corner-tl keeps only the top-left corner (y down)")
    -- (Javelin again: "look at the edges") any pfQuest's pins, where they are now: over the ring = see-through
    if MAP.ClipPins then
      local function Pin(x, y)
        local p = { x = x, y = y, a = 1, shown = true }
        function p:GetCenter() return 500 + self.x, 400 + self.y end
        function p:IsShown() return self.shown end
        function p:GetWidth() return 14 end
        function p:GetEffectiveScale() return 1 end
        function p:GetAlpha() return self.a end
        function p:SetAlpha(v) self.a = v end
        function p:EnableMouse(v) self.mouse = v end
        return p
      end
      local inner, edge, corner = Pin(20, 30), Pin(-68, 0), Pin(60, 60)
      local keepMap = rawget(_G, "pfMap")
      local mc, ms, mw = Minimap.GetCenter, Minimap.GetEffectiveScale, Minimap.GetWidth
      Minimap.GetCenter = function() return 500, 400 end
      Minimap.GetEffectiveScale = function() return 1 end
      Minimap.GetWidth = function() return 140 end
      rawset(_G, "pfMap", { mpins = { inner, edge, corner } })
      MS.shape = "round"
      MAP.ClipPins()
      ok(inner.a == 1 and edge.a == 0 and corner.a == 0 and edge.mouse == false, "pins: on or past the ring go see-through, inside ones stay")
      edge.x = -40
      MAP.ClipPins()
      ok(edge.a == 1 and edge.mouse == true, "pins: back as they were once inside")
      MS.shape = "square"
      MAP.ClipPins()
      ok(corner.a == 1, "pins: a square map hides none")
      rawset(_G, "pfMap", keepMap)
      Minimap.GetCenter, Minimap.GetEffectiveScale, Minimap.GetWidth = mc, ms, mw
    end
    MS.shape = was
  end

  MAP.ApplyStyle()
  ok(mask == pfUI.media["img:minimap"], "default: UpsiUI's square mask")
  ok(MAP.backdrop:IsShown() and not pfMinimapOutline:IsShown(), "default: UpsiUI's frame, no outline")

  -- every shape has its mask and outline files
  for _, sh in ipairs({ "rounded", "rounder", "squircle", "octagon", "diamond", "corner-tl", "corner-tr", "corner-bl", "corner-br" }) do
    local h = io.open(DIR .. "/img/minimap/mask-" .. sh .. ".tga", "rb")
    ok(h, "mask file " .. sh)
    if h then h:close() end
  end
  for _, sh in ipairs({ "round", "square", "rounded", "octagon" }) do
    local h = io.open(DIR .. "/img/minimap/outline-" .. sh .. ".tga", "rb")
    ok(h, "outline file " .. sh)
    if h then h:close() end
  end

  -- round + outline: the square frame goes, the outline follows the shape
  MS.shape, MS.border = "round", "outline"
  MAP.ApplyStyle()
  ok(mask == "Textures\\MinimapMask", "round uses the game's own mask")
  ok(not MAP.backdrop:IsShown() and pfMinimapOutline:IsShown(), "round: no square frame, outline shown")
  ok(string.find(pfMinimapOutline.tex.texture or "", "outline%-round"), "outline of the round shape")
  MS.shape = "octagon"
  MAP.ApplyStyle()
  ok(string.find(mask or "", "mask%-octagon") and string.find(pfMinimapOutline.tex.texture or "", "outline%-octagon"), "octagon mask and outline")

  -- presets: rune circle spins its art
  MAP.ApplyPreset("runes")
  ok(MS.shape == "round" and MS.art1 == "Spells\\AuraRune256", "preset sets the style")
  local spun
  local tex = pfMinimapArtAbove
  ok(tex, "art layer frame")
  local before = MS.art1speed
  Mock.Run(pfMinimapArtAbove, "OnUpdate", 1)
  ok(tonumber(before) ~= 0, "rune circle spins (" .. tostring(before) .. " degrees a second)")
  MAP.ApplyPreset("pfui")
  ok(MS.shape == "square" and MS.border == "pfui" and MS.art1 == "none", "back to UpsiUI's square")
  MAP.ApplyStyle()
  ok(MAP.backdrop:IsShown(), "UpsiUI frame back")

  -- buttons: never / mouse over
  MS.clock = "hide"
  MAP.ApplyStyle()
  ok(pfMinimapClock.alpha == 0, "clock hidden")
  MS.clock = "hover"
  MAP.ApplyStyle()
  Mock.over = nil
  ok(pfMinimapClock.alpha == 0, "clock waits for the mouse")
  MS.clock = "show"
  MAP.ApplyStyle()
  ok(pfMinimapClock.alpha == 1, "clock always shown")
  Mock.Run(pfMinimapClock, "OnUpdate")
  ok(pfMinimapClock.text.text and string.find(pfMinimapClock.text.text, "%d"), "clock shows the time (" .. tostring(pfMinimapClock.text.text) .. ")")

  -- who pinged
  UnitName = function(u) if u == "party1" then return "Healbot" end if u == "player" then return "Tester" end end
  Mock.Fire("MINIMAP_PING", "party1", 0.1, 0.2)
  ok(pfMinimapPing:IsShown() and string.find(pfMinimapPing.text.text or "", "Healbot"), "ping shows who")

  -- zoom back out
  local zoom = 3
  Minimap.GetZoom = function() return zoom end
  Minimap.SetZoom = function(self, z) zoom = z end
  MS.autozoom = "5"
  local hoverFrame
  for _, f in ipairs(Mock.frames) do if f._parent == MAP and f.alpha ~= nil and f:GetScript("OnUpdate") and f ~= pfMinimapPing and f ~= pfMinimapClock and f ~= pfMinimapArtAbove and f ~= pfMinimapDock then hoverFrame = f end end
  ok(hoverFrame, "map hover / zoom timer found")
  if hoverFrame then
    Mock.now = Mock.now + 1
    Mock.Run(hoverFrame, "OnUpdate", .1)
    Mock.now = Mock.now + 6
    Mock.Run(hoverFrame, "OnUpdate", .1)
    ok(zoom == 0, "zoomed back out after 5 s")
  end
  MS.autozoom = "0"

  -- every part has a place of its own: move, size, put back
  ok(MAP.PARTS and table.getn(MAP.PARTS) == 10, "ten parts around the map")
  MAP.MovePart("mail", -20, -12)
  local mp = MiniMapMailFrame.point or {}
  ok(MS.mailx == "-20" and MS.maily == "-12" and MS.mailpt == "TOPRIGHT", "a moved part keeps its place")
  ok(mp[1] == "TOPRIGHT" and mp[2] == Minimap and mp[4] == -20 and mp[5] == -12, "and sits there (" .. tostring(mp[4]) .. ", " .. tostring(mp[5]) .. ")")
  MAP.SizePart("mail", 150)
  ok(MS.mailscale == "150" and MiniMapMailFrame:GetScale() == 1.5, "a part can be bigger")
  MAP.ResetPart("mail")
  ok(MS.mailx == "" and MS.mailscale == "100" and MiniMapMailFrame:GetScale() == 1, "right-click puts it back")
  -- (17 Nov 2026) the side bar: buttons in one strip down a side of the map
  ok(MS.dock == "0" and pfMinimapDock and not pfMinimapDock:IsShown(), "side bar off by default")
  MS.dock = "left"
  MS.dockbtns = "tracking,mail,zoom"
  MAP.ApplyStyle()
  ok(pfMinimapDock:IsShown() and MiniMapMailFrame:GetParent() == pfMinimapDock, "side bar on: mail sits in it")
  local bar, spots = MAP.DockRect(4)
  ok(bar.x < 0 and bar.h > bar.w and spots[1][2] > spots[2][2], "left side: a tall strip, buttons from the top down")
  -- (user, 17 Nov 2026: "looks aweful") as long as its buttons, every button one box of the same size
  ok(bar.h == 4 * 22 + 3 * 4, "the strip is only as long as its buttons (" .. tostring(bar.h) .. ")")
  ok(math.abs(MiniMapMailFrame:GetWidth() - 22) < .01 and MiniMapMailFrame:GetScale() == 1, "mail: a 22 px box, not scaled")
  ok(MAP.dock.slot.mail and MAP.dock.slot.mail:IsShown(), "mail gets a box of its own behind its icon")
  for _, pr in ipairs(MAP.PRESETS) do ok(pr[3].dock == nil, "look " .. pr[1] .. " leaves the side bar alone") end
  -- (user, 17 Nov 2026: "more profesional skins") the clean square look: a solid line of its own size and colour
  MAP.ApplyPreset("solid")
  ok(MS.border == "solid" and pfMinimapOutline:IsShown(), "Clean square: a solid line round the map")
  MS.bordercolor = "custom"
  MS.outlinecolor = "1,0,0,1"
  local br = MAP.BorderColor()
  ok(br == 1, "the border takes your own colour")
  MS.bordercolor = "black"
  MAP.ApplyPreset("pfui")
  ok(MAP.Docked("mail") and not MAP.Docked("battlefield"), "only the ticked buttons are in it")
  MAP.MovePart("mail", 50, 50)
  ok(MS.mailx == "", "a docked button is not dragged away")
  local px, py = MAP.PartOffset(MAP.Part("mail"))
  ok(MAP.PartPoint(MAP.Part("mail")) == "CENTER" and px and px < 0, "the preview finds a docked button in the bar")
  MS.dockbtns = "tracking,zoom"
  MAP.ApplyStyle()
  ok(MiniMapMailFrame:GetParent() ~= pfMinimapDock, "taken out of the bar: back on the map")
  MS.dock = "0"
  MS.dockbtns = "tracking,mail,battlefield,zoom,abutton"
  MAP.ApplyStyle()
  ok(not pfMinimapDock:IsShown() and not pfMinimapZoomIn:IsShown(), "side bar off again")

  -- the zone name always follows its setting; the coordinates' corner is live
  MAP.MovePart("zone", 0, -20)
  ok(pfMinimapZone.point and pfMinimapZone.point[5] == -20, "zone name moved")
  MAP.ResetPart("zone")
  pfUI_config.appearance.minimap.coordsloc = "topright"
  MAP.ApplyStyle()
  ok(pfMinimapCoord.point and pfMinimapCoord.point[1] == "TOPRIGHT" and pfMinimapCoord.point[4] == -3, "coordinates go to the picked corner")
  pfUI_config.appearance.minimap.coordsloc = "bottomleft"
  -- pfUI's addon buttons put their arrow back: ours wins after
  if pfUI.addonbuttons and pfMinimapButton then
    MAP.MovePart("abutton", 30, 6)
    pfUI.addonbuttons:ProcessButtons()
    ok(pfMinimapButton.point and pfMinimapButton.point[4] == 30, "the arrow stays where you put it")
    MAP.ResetPart("abutton")
  end
  MS.shape, MS.border = "square", "pfui"
  MAP.ApplyStyle()
end

-- ---------------------------------------------------------------- options pages
-- build every page of the options window (pages build on first show)
-- PFUI_DUMP_STRINGS=<file>: every text Octo draws or shows in a tooltip (the list to translate)
local dumpFile = os.getenv("PFUI_DUMP_STRINGS")
local pages, pageErrors, built = 0, {}, {}
-- the page width in game: window 940 - 2*7 margin - 170 tree - 2*2 scroll inset
local PAGE_WIDTH = 752
local function BuildPage(path, area)
  if area and area.MakeScroll then area.MakeScroll() end
  local content = area and area.scroll and area.scroll.content
  if not content then return end
  pages = pages + 1
  content.parent.GetLeft = function() return 0 end
  content.parent.GetRight = function() return PAGE_WIDTH end
  local good, e = pcall(Mock.Run, content, "OnShow")
  if not good then pageErrors[path] = e else built[path] = content end
end
ok(pfUI.gui and pfUI.gui.frames, "options window built")
if pfUI.gui and pfUI.gui.frames then
  for parent, pframe in pairs(pfUI.gui.frames) do
    if type(pframe) == "table" and type(parent) == "string" then
      BuildPage(parent, pframe.area)
      for title, tframe in pairs(pframe) do
        if type(tframe) == "table" and type(title) == "string" and tframe.area then
          BuildPage(parent .. " > " .. title, tframe.area)
        end
      end
    end
  end
end
ok(pages > 30, "options pages found (" .. pages .. ")")
ok(not pageErrors["Settings > Appearance"], "Settings > Appearance builds: " .. tostring(pageErrors["Settings > Appearance"]))
ok(not pageErrors["Settings > General"], "Settings > General builds: " .. tostring(pageErrors["Settings > General"]))
local broken = 0
for path, e in pairs(pageErrors) do
  broken = broken + 1
  if os.getenv("PFUI_TEST_VERBOSE") then print("  page " .. path .. ": " .. tostring(e)) end
end
print(string.format("options pages built in the mock: %d, need more of the client: %d", pages - broken, broken))

if dumpFile then
  -- every Octo page, built once (pages are made when first opened)
  local OO = pfUI.octoui and pfUI.octoui.Options
  if OO and OO.BUILD then
    local keys = {}
    for k in pairs(OO.BUILD) do table.insert(keys, k) end
    table.sort(keys)
    -- (18 Dec 2026) which page shows a text first: <file>.pages, "page<TAB>text" (PFUI_DUMP_MISSING: how many per page)
    OCTO_TEXT_PAGE = {}
    for s in pairs(pfUI.octoui.W.seen) do OCTO_TEXT_PAGE[s] = "(windows)" end
    for _, k in ipairs(keys) do
      local good, e = pcall(function() OO:Page(k) end)
      if not good then print("dump: page " .. k .. " failed: " .. tostring(e)) end
      for s in pairs(pfUI.octoui.W.seen) do if not OCTO_TEXT_PAGE[s] then OCTO_TEXT_PAGE[s] = k end end
    end
    -- the topic list: section titles and page names
    local W2 = pfUI.octoui.W
    for _, sec in ipairs(OO.octo or {}) do
      W2.T(sec[1])
      for _, pg in ipairs(sec[2] or {}) do W2.T(pg[2]) end
    end
    for _, n in ipairs(OO.NAV or {}) do W2.T(n[1]) end
  end
end
if dumpFile and pfUI.octoui and pfUI.octoui.W then
  local list = {}
  for s in pairs(pfUI.octoui.W.seen) do
    -- only words: something with a letter, no colour-code-only or number-only text
    if string.find(s, "%a%a") then table.insert(list, s) end
  end
  table.sort(list)
  local h = io.open(dumpFile, "w")
  for _, s in ipairs(list) do
    s = string.gsub(s, "\\", "\\\\")
    s = string.gsub(s, '"', '\\"')
    s = string.gsub(s, "\n", "\n")
    h:write(s, "\n")
  end
  h:close()
  print("strings written: " .. table.getn(list))
  -- PFUI_DUMP_MISSING=<lang>: the same list, only the texts that language has no entry for (<file>.<lang>)
  local lang = os.getenv("PFUI_DUMP_MISSING")
  local tt = lang and pfUI_translation and pfUI_translation[lang]
  if tt then
    local m = io.open(dumpFile .. "." .. lang, "w")
    local miss, per = 0, {}
    for _, s in ipairs(list) do
      if rawget(tt, s) == nil then
        miss = miss + 1
        local pg = OCTO_TEXT_PAGE and OCTO_TEXT_PAGE[s] or "(menu)"
        per[pg] = (per[pg] or 0) + 1
        m:write(pg, "\t")
        local e = string.gsub(s, "\\", "\\\\")
        e = string.gsub(e, '"', '\\"')
        e = string.gsub(e, "\n", "\\n")
        m:write(e, "\n")
      end
    end
    m:close()
    print("missing " .. lang .. ": " .. miss)
    local rows = {}
    for k, v in pairs(per) do table.insert(rows, { k, v }) end
    table.sort(rows, function(a, b) return a[2] > b[2] end)
    for _, r in ipairs(rows) do print("missing " .. r[2] .. "\t" .. r[1]) end
  end
end
ok(broken == 0, "every options page builds (" .. broken .. " failed)")
if os.getenv("PFUI_AUDIT_OPTIONS") then dofile("tests/options-audit.lua") end
if os.getenv("PFUI_SEARCHINDEX") then dofile(DIR .. "/tests/searchindex.lua") end -- (writes or checks modules\search-index.lua, then ends)

-- Map Style: a preset button changes the style and the page's controls follow
do
  local page = built["Minimap > Map Style"]
  ok(page, "Map Style page built")
  if page then
    local arcane, shapeCell
    for _, c in ipairs(page._kids) do
      if c.button and c.button.text == "Arcane" then arcane = c.button end
      if c.config == "shape" then shapeCell = c end
    end
    ok(arcane and shapeCell, "preset button and shape control on the page")
    if arcane and shapeCell then
      local good, e = pcall(arcane:GetScript("OnClick"))
      ok(good, "preset button works: " .. tostring(e))
      ok(pfUI_config.mapstyle.shape == "round" and pfUI_config.mapstyle.art1 == "Spells\\AuraRune_A", "Arcane preset applied")
      ok(string.find(shapeCell.input.text.text or "", "Round"), "shape control shows the new shape (" .. tostring(shapeCell.input.text.text) .. ")")
      pfUI.minimap.ApplyPreset("pfui")
    end
  end
end

-- tree: one column; a category's pages show under it only while it is open
do
  local F = pfUI.gui.frames
  local uf = F["Unit Frames"]
  ok(uf and uf.children and table.getn(uf.children) > 5, "Unit Frames has its pages in the tree")
  ok(F.order and table.getn(F.order) >= 15, "categories in the tree (" .. (F.order and table.getn(F.order) or 0) .. ")")
  if os.getenv("PFUI_TREE") then for i, b in ipairs(F.order) do print("  tree " .. i .. " " .. tostring(b.text.text)) end end
  if uf and uf.children then
    F["Settings"]:Click()
    local hidden = true
    for _, c in ipairs(uf.children) do if c:IsShown() then hidden = false end end
    ok(hidden, "closed category hides its pages")
    -- open a page directly (as search does): its category opens with it
    local player = uf["Player"]

    player:Click()

    ok(uf.area:IsShown() and player.area:IsShown(), "clicking a page opens it and its category")
    local shown = 0
    for _, c in ipairs(uf.children) do if c:IsShown() then shown = shown + 1 end end
    ok(shown == table.getn(uf.children), "open category lists all its pages")
    ok(not F["Settings"].area:IsShown(), "the other category closed")
    local _, _, _, _, y = player:GetPoint()
    local _, _, _, _, yuf = uf:GetPoint()
    ok(y and yuf and y < yuf, "pages sit below their category")
    ok(uf.arrow.text == "-", "open category shows -")

    -- clicking the open category folds and unfolds its pages
    uf:Click()
    ok(not player:IsShown() and uf.arrow.text == "+", "click again folds the pages")
    uf:Click()
    ok(player:IsShown() and uf.arrow.text == "-", "and unfolds them")

    -- a short window: the tree scrolls, the opened category stays in view
    F.area.h = 400
    F["Settings"]:Click()
    uf:Click()
    local last = uf.children[table.getn(uf.children)]
    ok(last:IsShown(), "opening a long category scrolls its last page into view")
    local hiddenRoot = 0
    for _, b in ipairs(F.order) do if not b:IsShown() then hiddenRoot = hiddenRoot + 1 end end
    ok(hiddenRoot > 0, "rows beyond the column are hidden (" .. hiddenRoot .. ")")
    ok(F.area.moreUp:IsShown() or F.area.more:IsShown(), "more-rows mark shows")
    arg1 = 1
    for i = 1, 20 do pfUI.gui_TreeScroll() end
    ok(F.order[1]:IsShown() and not F.area.moreUp:IsShown(), "wheel up back to the top")
    arg1 = nil
    F.area.h = 0
    pfUI.gui_RelayoutTree()
  end
end

-- layout: cells of a page never overlap, stay inside the page and inside their group box
local overlaps, outside, cellsSeen = 0, 0, 0
local function Cells(content)
  local list = {}
  for _, c in ipairs(content._kids) do
    if c.cell and c.cell.h then table.insert(list, c) end
  end
  return list
end
for path, content in pairs(built) do
  local list = Cells(content)
  cellsSeen = cellsSeen + table.getn(list)
  for i = 1, table.getn(list) do
    local a = list[i].cell
    if a.x < 0 or a.x + a.w > PAGE_WIDTH - 16 + .01 then
      outside = outside + 1
      if os.getenv("PFUI_TEST_VERBOSE") then print("  outside: " .. path) end
    end
    for j = i + 1, table.getn(list) do
      local b = list[j].cell
      if a.x < b.x + b.w - .01 and b.x < a.x + a.w - .01 and a.y < b.y + b.h - .01 and b.y < a.y + a.h - .01 then
        overlaps = overlaps + 1
        if os.getenv("PFUI_TEST_VERBOSE") then print("  overlap on " .. path) end
      end
    end
  end
  -- every group box encloses the cells placed after it and before the next one
  for gi, g in ipairs(content.groups or {}) do
    local nextg = content.groups[gi + 1]
    for _, c in ipairs(list) do
      if c.cell.y >= g.cell.y and (not nextg or c.cell.y < nextg.cell.y) then
        if c.cell.y + c.cell.h > g.cell.y + (g.h or 0) + .01 then
          outside = outside + 1
          if os.getenv("PFUI_TEST_VERBOSE") then print("  cell below its group box: " .. path) end
        end
      end
    end
  end
end
ok(cellsSeen > 500, "settings laid out as cells (" .. cellsSeen .. ")")
ok(overlaps == 0, "no settings overlap (" .. overlaps .. ")")
ok(outside == 0, "every setting inside its page and group box (" .. outside .. ")")

-- PFUI_PREVIEW_DIR=<dir>: writes an HTML drawing of each page's layout
local previewDir = os.getenv("PFUI_PREVIEW_DIR")
if previewDir then
  local function esc(s)
    s = string.gsub(tostring(s or ""), "|c%x%x%x%x%x%x%x%x", "")
    s = string.gsub(s, "|r", "")
    s = string.gsub(s, "&", "&amp;")
    s = string.gsub(s, "<", "&lt;")
    return s
  end
  local ar, ag, ab = pfUI.api.GetAccentColor()
  local accent = string.format("rgb(%d,%d,%d)", ar * 255, ag * 255, ab * 255)
  local html = { "<!doctype html><meta charset=utf-8><title>UpsiUI options preview</title><style>",
    "body{background:#0b0b0b;color:#eee;font:13px 'PT Sans Narrow',Arial Narrow,sans-serif;margin:16px}",
    ".page{position:relative;width:" .. PAGE_WIDTH .. "px;background:#161616;border:1px solid #000;margin:0 0 24px 0;overflow:hidden}",
    ".g{position:absolute;background:rgba(255,255,255,.03);border:1px solid #383838}",
    ".gt{position:absolute;left:10px;top:6px;color:" .. accent .. ";font-weight:bold;font-size:14px}",
    ".c{position:absolute;box-sizing:border-box;white-space:nowrap;overflow:hidden}",
    ".box{display:inline-block;width:12px;height:12px;border:1px solid #000;background:#222;margin:0 8px 0 6px;vertical-align:middle}",
    ".on{background:" .. accent .. "}",
    ".lbl{color:#ccc;font-size:12px;padding:2px 6px}",
    ".in{margin:1px 6px;height:18px;background:#0e0e0e;border:1px solid #000;padding:0 5px;color:" .. accent .. ";line-height:18px}",
    ".sw{display:inline-block;width:28px;height:12px;border:1px solid #000;margin:0 8px 0 6px;vertical-align:middle;background:#ddd}",
    ".bt{margin:3px 4px;height:18px;border:1px solid #000;background:#1a1a1a;text-align:center;line-height:18px}",
    "h2{font-size:18px;margin:4px 0}</style>" }
  local paths = {}
  for path in pairs(built) do table.insert(paths, path) end
  table.sort(paths)
  for _, path in ipairs(paths) do
    local content = built[path]
    local height = 60
    for _, c in ipairs(Cells(content)) do
      if c.cell.y + c.cell.h + 20 > height then height = c.cell.y + c.cell.h + 20 end
    end
    table.insert(html, "<h2>" .. esc(path) .. "</h2><div class=page style='height:" .. height .. "px'>")
    if content.title then
      table.insert(html, "<div class=c style='left:12px;top:10px;font-size:19px;font-weight:bold'>" .. esc(content.title.text) .. "</div>")
    end
    for _, g in ipairs(content.groups or {}) do
      table.insert(html, string.format("<div class=g style='left:%dpx;top:%dpx;width:%dpx;height:%dpx'>", g.cell.x, g.cell.y, g.cell.w, g.h or 0))
      if g.caption then table.insert(html, "<div class=gt>" .. esc(g.caption.text) .. "</div>") end
      table.insert(html, "</div>")
    end
    for _, c in ipairs(Cells(content)) do
      local k, inner = c.cellkind, ""
      local cap = c.caption and esc(c.caption.text) or ""
      if k == "checkbox" then
        inner = "<span class='box" .. (c.input and c.input.checked and " on" or "") .. "'></span>" .. cap
      elseif k == "color" then
        inner = "<span class=sw></span>" .. cap
      elseif k == "button" then
        inner = "<div class=bt>" .. esc(c.button and c.button.text) .. "</div>"
      elseif k == "dropdown" or k == "list" then
        inner = "<div class=lbl>" .. cap .. "</div><div class=in>" .. esc(c.input and c.input.text and c.input.text.text) .. " &#9662;</div>"
      elseif k == "text" then
        inner = "<div class=lbl>" .. cap .. "</div><div class=in>" .. esc(c.input and c.input.text) .. "</div>"
      else
        inner = cap
      end
      table.insert(html, string.format("<div class=c style='left:%dpx;top:%dpx;width:%dpx;height:%dpx;line-height:%dpx'>%s</div>",
        c.cell.x, c.cell.y, c.cell.w, c.cell.h, (k == "checkbox" or k == "color") and c.cell.h or 16, inner))
    end
    table.insert(html, "</div>")
  end
  local h = io.open(previewDir .. "/options-preview.html", "w")
  h:write(table.concat(html, "\n"))
  h:close()
  print("preview written to " .. previewDir .. "/options-preview.html")
end

-- ---------------------------------------------------------------- the OctoBG-style window

do
  local O = pfUI.octoui and pfUI.octoui.Options
  ok(O and O.frame == pfUI.gui, "UpsiUI's window has the Octo shell")
  if O and O.frame then
    pfUI.gui:Show()
    ok(pfUI.deferred == nil and O.pages and O.BUILD and O.BUILD.octoloot, "opening the options starts the waiting pages (OctoLoot's is there)")
    -- Combat Text first, with five pages (16 Nov 2026: Crits merged into Scroll areas, Nameplates and General)
    local ct
    for _, s in ipairs(O.octo) do if s[1] == "Combat Text" then ct = s end end
    ok(ct and table.getn(ct[2]) == 5, "Combat Text section with its five pages")
    ok(O.first == "o:home" and string.sub(O.first, 1, 2) == "o:", "the window first opens on an Octo page: " .. tostring(O.first))
    -- Action Bars: five clean pages instead of pfUI's old Actionbar category
    local abs
    for _, s in ipairs(O.octo) do if s[1] == "Action Bars" then abs = s end end
    ok(abs and table.getn(abs[2]) == 5, "Action Bars section with its five pages")
    local oldab = 0
    for k in pairs(O.legacy) do if string.find(k, "^l:Actionbar") then oldab = oldab + 1 end end
    ok(oldab == 0, "UpsiUI's old Actionbar pages are gone from the list")
    -- (12 Dec 2026) Simple: Paging and Gryphons leave the Action Bars tabs; All options brings them back
    do
      local WW = pfUI.octoui.W
      local function TabsShown()
        local grp = O.groupOf and O.groupOf["o:abgeneral"]
        local n = 0
        for _, b in ipairs(grp and grp.buttons or {}) do if b:IsShown() then n = n + 1 end end
        return n
      end
      pcall(function() O:Select("o:abgeneral") end)
      WW.SetSimple(true)
      local simple = TabsShown()
      WW.SetSimple(false)
      local all = TabsShown()
      WW.SetSimple(true)
      ok(simple == 3 and all == 5, "Action Bars: 3 page tabs in Simple, 5 in All (" .. simple .. ", " .. all .. ")")
      -- (12 Dec 2026) the Simple / All button wears a NEW mark until it is clicked
      local NN = pfUI.octonew
      if NN and NN.Paint then
        NN.Store().seen.simplemode = nil
        NN.Paint()
        local m = NN.simpleMark
        ok(m and m.glow:IsShown() and m.badge:IsShown(), "the Simple button has a NEW mark")
        O.simpleButton:GetScript("OnClick")()
        ok(m and not m.badge:IsShown(), "clicking Simple clears its NEW mark")
        O.simpleButton:GetScript("OnClick")()
      end
      -- every extra page is a real page, and no section loses all its pages
      local bad = {}
      for key in pairs(WW.SIMPLE_EXTRA_PAGES or {}) do
        local grp = O.groupOf and O.groupOf["o:" .. key]
        if not grp then table.insert(bad, key .. " (no page)")
        else
          local left = 0
          for _, b in ipairs(grp.buttons) do
            if not WW.SIMPLE_EXTRA_PAGES[string.gsub(b.key or "", "^o:", "")] then left = left + 1 end
          end
          if left == 0 then table.insert(bad, key .. " (empty section)") end
        end
      end
      ok(table.getn(bad) == 0, "Simple's extra pages exist and leave every section a page: " .. table.concat(bad, ", "))
    end
    for _, pg in ipairs(abs and abs[2] or {}) do
      local good, err = pcall(function() O:Select("o:" .. pg[1]) end)
      ok(good and O.pages[pg[1]] and O.pages[pg[1]].frame:IsShown(), "page " .. pg[1] .. " builds and shows: " .. tostring(err))
    end
    for _, pg in ipairs(ct and ct[2] or {}) do
      local okk, err = pcall(function() O:Select("o:" .. pg[1]) end)
      ok(okk and O.pages[pg[1]] and O.pages[pg[1]].frame:IsShown(), "page " .. pg[1] .. " builds and shows: " .. tostring(err))
      local p = O.pages[pg[1]]
      if p then
        local rok, rerr = pcall(function() pfUI.octoui.W.Refresh(p) end)
        ok(rok, "page " .. pg[1] .. " refreshes: " .. tostring(rerr))
      end
    end
    -- (12 Dec 2026) Simple mode: every title on the basics list is a real card on its page, every listed page keeps
    -- at least one card, and switching Simple on and off leaves every card where it was
    do
      local WW = pfUI.octoui.W
      local missing = {}
      for key, list in pairs(WW.SIMPLE_LIST or {}) do
        pcall(function() O:Select("o:" .. key) end)
        local p = O.pages[key]
        if not p then
          table.insert(missing, key .. " (no page)")
        else
          local have = {}
          for _, c in ipairs(p.cards or {}) do have[c.title] = true end
          for _, t in ipairs(list) do if not have[t] then table.insert(missing, key .. ": " .. t) end end
        end
      end
      table.sort(missing)
      ok(table.getn(missing) == 0, "every Simple basics card exists: " .. table.concat(missing, ", "))
      -- (12 Dec 2026) every page has its What / Why / How lines, and shows them under its heading
      local noGuide, noBox = {}, {}
      for _, s in ipairs(O.octo) do
        for _, pg in ipairs(s[2]) do
          if not WW.GUIDE[pg[1]] then table.insert(noGuide, pg[1]) end
          pcall(function() O:Select("o:" .. pg[1]) end)
          local pp = O.pages[pg[1]]
          if pp and WW.GUIDE[pg[1]] and not pp.guide then table.insert(noBox, pg[1]) end
        end
      end
      ok(table.getn(noGuide) == 0, "every page has What / Why / How text: " .. table.concat(noGuide, ", "))
      ok(table.getn(noBox) == 0, "every page shows its What / Why / How box: " .. table.concat(noBox, ", "))
      local sok, serr = pcall(function() WW.SetSimple(true) WW.SetSimple(false) WW.SetSimple(true) end)
      ok(sok, "Simple mode switches on and off on every built page: " .. tostring(serr))
      local hidden, shown = 0, 0
      for _, c in ipairs(O.pages.npgeneral and O.pages.npgeneral.cards or {}) do
        if WW.SimpleHidden(c) then hidden = hidden + 1 else shown = shown + 1 end
      end
      ok(hidden > 0 and shown > 0, "Simple hides the extras on Nameplates > Look and keeps its basics (" .. shown .. " / " .. hidden .. ")")
      -- no section tab may be left empty by Simple (12 Dec 2026: Unit Frames' Painted art / Icons tabs)
      local empty = {}
      for key in pairs(WW.SIMPLE_LIST or {}) do
        local p = O.pages[key]
        local of = p and not (p.tabs and p.tabs.auto) and ((p.tabs and p.tabs.of) or p.sectionOf)
        if of then
          local tabs, any = {}, {}
          for _, c in ipairs(p.cards) do
            local s = of[c.title]
            if s then tabs[s] = true if not WW.SimpleHidden(c) then any[s] = true end end
          end
          for s in pairs(tabs) do if not any[s] then table.insert(empty, key .. ":" .. s) end end
        end
      end
      ok(table.getn(empty) == 0, "Simple leaves no section tab empty: " .. table.concat(empty, ", "))
    end
    -- (12 Dec 2026) UI look: the Octo skin's colours come in, picked colours win, the page builds; back to Christmas
    do
      local WW, BS = pfUI.octoui.W, pfUI.octoui.Store()
      local keepSkin, keepCol = BS.skin, BS.colors
      BS.skin, BS.colors = "octo", nil
      WW.ApplyPalette()
      ok(math.abs(WW.C.bg[1] - .067) < .001 and pfUI.xmas.Def().flat, "the Octo skin brings its own colours")
      BS.colors = { accent = { .1, .2, .3 } }
      WW.ApplyPalette()
      ok(WW.C.accent[1] == .1 and WW.C.accent[3] == .3, "a picked colour wins over the skin's")
      local lok, lerr = pcall(function() O:Select("o:stlook") end)
      ok(lok and O.pages.stlook, "the UI look page builds: " .. tostring(lerr))
      -- live: a fill in the old accent takes the new one at once; a skin swap repaints buttons and frame
      BS.colors = nil
      WW.ApplyPalette()
      local a0 = WW.C.accent
      local dot = { c = { a0[1], a0[2], a0[3], 1 }, GetObjectType = function() return "Texture" end }
      function dot.GetVertexColor(s) return s.c[1], s.c[2], s.c[3], s.c[4] end
      function dot.SetVertexColor(s, r, g, b, a) s.c = { r, g, b, a } end
      local fake = { [dot] = "fill" }
      local old = WW.PaletteCopy()
      BS.colors = { accent = { .2, .4, .6 } }
      WW.ApplyPalette()
      local n = WW.Recolor(fake, old, WW.C)
      ok(n == 1 and math.abs(dot.c[1] - .2) < .001 and math.abs(dot.c[3] - .6) < .001, "a colour change repaints what is drawn in the old colour (" .. tostring(n) .. ")")
      local lok2, lerr2 = pcall(WW.ApplyLive)
      ok(lok2, "the live repaint walks the whole window without an error: " .. tostring(lerr2))
      BS.skin = "xmas"
      local rok, rerr = pcall(WW.ApplyLive)
      BS.skin = "octo"
      local rok2, rerr2 = pcall(WW.ApplyLive)
      ok(rok and rok2, "the skin swaps live both ways: " .. tostring(rerr) .. " " .. tostring(rerr2))
      -- a picked profile (OctoOps model) builds every shade; the page's cards and swatches build
      BS.colors, BS.paint = nil, { hue = 212, strength = .8, bright = .5, blend = "opposite", trim = "silver" }
      WW.ApplyPalette()
      ok(WW.C.bg[3] > WW.C.bg[1] and WW.C.panel[3] > WW.C.panel[1], "a blue profile makes the window blue")
      ok(WW.Paint.ColourName(212, .8) == "Blue", "the profile is named by its colour")
      BS.paint = nil
      BS.skin, BS.colors = "xmas", keepCol
      WW.ApplyLive()
      ok(math.abs(WW.C.accent[1] - WW.BASE.accent[1]) < .001, "back to the Christmas colours")
      -- (24 Dec 2026) the UpsiUI skin is the standard one; nobody who had ours before loses the look they had
      BS.skin = nil
      ok(pfUI.xmas.Skin() == "upsi", "nothing picked: the UpsiUI skin")
      BS.skin = keepSkin
      WW.ApplyLive()
      local function Kept(cache, fresh, original)
        pfUI.KeepSkin(cache, fresh, original)
        return type(cache.octoui) == "table" and cache.octoui.skin or nil
      end
      ok(Kept({}, true) == nil, "a new player: the standard skin")
      ok(Kept({}, nil, true) == nil, "from the original pfUI: the standard skin")
      ok(Kept({ octoui = {} }) == "xmas", "had ours, never picked: Christmas stays")
      ok(Kept({ octoui = {} }, true) == "xmas", "a new character on an old account: Christmas stays")
      ok(Kept({}) == "xmas", "had ours, the window never opened: Christmas stays")
      ok(Kept({ octoui = { skin = "gothic" } }) == "gothic", "a picked skin stays")
      local new = {}
      pfUI.KeepSkin(new, true)
      new.octoui = {}
      ok(Kept(new) == nil, "a new player's second login: still the standard skin")
    end    -- (12 Dec 2026) every glow style draws on a frame without an error, and the NEW marks use them
    do
      local GL = pfUI.glow
      local okAll, err = true, nil
      local holder = CreateFrame("Frame", nil, UIParent)
      for _, st in ipairs(GL and GL.STYLES or {}) do
        local g = GL.New(holder, 100, 24)
        local s, e = pcall(function() g:Draw(1.3, st.key) g:Draw(0.2, st.key) end)
        if not s then okAll, err = false, st.key .. ": " .. tostring(e) end
      end
      ok(GL and table.getn(GL.STYLES) == 10 and okAll, "all ten glow styles draw: " .. tostring(err))
      -- (22 Dec 2026, the user's pictures) the client says a 187 x 26 button is 100 x 14 (GetWidth of an anchored frame):
      -- the glow must still sit on its corners, its lights reach all round it, and every style look different
      local shapes, same = {}, nil
      for _, size in ipairs({ { 187, 26 }, { 122, 18 }, { 24, 24 }, { 500, 30 }, { 60, 300 }, { 700, 400 } }) do
        local w, h, bad = size[1], size[2], nil
        for _, st in ipairs(GL.STYLES) do
          local box = CreateFrame("Frame", nil, UIParent)
          local g = GL.New(box, w * .53, h * .53)
          local f = g.frame
          f.GetWidth = function() return w * .53 end f.GetHeight = function() return h * .53 end
          f.GetLeft = function() return 50 end f.GetRight = function() return 50 + w end
          f.GetTop = function() return 900 end f.GetBottom = function() return 900 - h end
          local maxx, maxy, minx, miny = 0, 0, 9999, 9999
          local most = { dots = 0, edges = 0, halos = 0, fills = 0 }
          for at = 0, 240 do
            g:Draw(at / 60, st.key)
            for k in pairs(most) do most[k] = math.max(most[k], g.used[k]) end
            for n = 1, g.used.dots do
              local d = g.dots[n]
              maxx, maxy = math.max(maxx, d.x0), math.max(maxy, d.y0)
              minx, miny = math.min(minx, d.x0), math.min(miny, d.y0)
            end
          end
          if most.dots > 0 and (maxx < w * .97 or maxy < h * .9 or minx > w * .03 or miny > h * .1) then bad = st.key .. ": lights end at " .. maxx .. ", " .. maxy end
          if maxx > w + 20 or maxy > h + 20 then bad = st.key .. ": lights too far out" end
          for _, kind in ipairs({ "edges", "halos" }) do
            for _, r in ipairs(g[kind] or {}) do
              local tl, br
              for _, p in ipairs(r.points) do if p[1] == "TOPLEFT" then tl = p elseif p[1] == "BOTTOMRIGHT" then br = p end end
              if not (tl and br and tl[2] == f and br[2] == f and br[3] == "BOTTOMRIGHT" and tl[4] == -br[4] and tl[4] < 0) then bad = st.key .. ": a ring is not pinned to both corners" end
              if not r.tall and h + 2 * r.out > 2.5 * r.cap or not r.wide and w + 2 * r.out > 2.5 * r.cap then bad = st.key .. ": round ends out of shape" end
              if 2 * r.cap > h + 2 * r.out + 1.5 or 2 * r.cap > w + 2 * r.out + 1.5 then bad = st.key .. ": round ends on top of each other" end
              if r.out > 60 then bad = st.key .. ": reaches too far" end
            end
          end
          if size[1] == 187 then
            local sig = (most.dots > 0 and most.dots or "-") .. "/" .. most.edges .. "/" .. most.halos .. "/" .. most.fills
            if shapes[sig] then same = st.key .. " = " .. shapes[sig] end
            shapes[sig] = st.key
          end
        end
        ok(not bad, "glows fit a " .. w .. " x " .. h .. " box though GetWidth says half: " .. (bad or "all ten"))
      end
      ok(not same, "no two glow styles are made the same way: " .. tostring(same))
      -- a ring's nine pieces are placed once, not on every draw
      local g = GL.New(CreateFrame("Frame", nil, UIParent), 187, 26)
      g:Draw(.1, "breathe")
      local placed, moves = table.getn(g.halos[1].bits[1].points), 0
      for at = 1, 156 do local out = g.halos[1].out g:Draw(.1 + at / 60, "breathe") if out ~= g.halos[1].out then moves = moves + 1 end end
      ok(table.getn(g.halos[1].bits[1].points) == placed and moves < 40, "a swelling cloud moves one frame, not its pieces (" .. moves .. " moves in 156 draws)")
    end
    -- PFUI_DUMP_CARDS=<file>: every page's cards and their settings, for the Simple mode audit (12 Dec 2026)
    local dumpTo = os.getenv("PFUI_DUMP_CARDS")
    if dumpTo and dumpTo ~= "" then
      local out = {}
      for _, s in ipairs(O.octo) do
        for _, pg in ipairs(s[2]) do
          pcall(function() O:Select("o:" .. pg[1]) end)
          local p = O.pages[pg[1]]
          table.insert(out, "## " .. s[1] .. " > " .. tostring(pg[2]) .. " [" .. pg[1] .. "]")
          for _, c in ipairs(p and p.cards or {}) do
            local labels = {}
            for _, e in ipairs(pfUI.octoui.W.index) do
              if e.card == c and e.label ~= c.title then table.insert(labels, e.label) end
            end
            table.insert(out, string.format("  %s%s | %s", c.advanced and "[x] " or "", c.title, table.concat(labels, "; ")))
          end
        end
      end
      local fh = io.open(dumpTo, "w")
      if fh then fh:write(table.concat(out, "\n")) fh:close() end
    end
    -- (3 Dec 2026) the nameplate preview's side columns: every plate's options build, each column holds rows
    do
      local PL = pfUI.plates
      local nok, nerr = pcall(function() O:Select("o:npgeneral") end)
      ok(nok, "nameplate Look page opens: " .. tostring(nerr))
      local cols = PL and PL.sideCols
      ok(cols and table.getn(cols) == 2, "the nameplate preview has a column each side")
      for i = 1, table.getn(PL and PL.SAMPLES or {}) do
        for side = 1, 2 do
          local col = cols and cols[side]
          -- (every section tab of the column too)
          local good, err = pcall(function() col.Show(i) end)
          local n, built = 0, good
          for s, b in ipairs(good and col.tabs or {}) do
            if b:IsShown() then
              n = n + 1
              local g2, e2 = pcall(function() col.Section(s) end)
              local body = col.col.bodies[i .. ":" .. s]
              if not (g2 and body and body.c.last) then built, err = false, e2 or ("section " .. s) end
            end
          end
          ok(built and n > 0, "plate " .. i .. " side " .. side .. " options build (" .. n .. " tabs): " .. tostring(err))
        end
      end
      if cols then for _, col in ipairs(cols) do col.Show(1) end end
    end
    -- a switch on a page changes the setting
    local wasOn = pfUI_config.sct.enabled
    O:Select("o:ctgeneral")
    local ctg = O.pages.ctgeneral
    local cards = ctg and table.getn(ctg.cards) or 0
    ok(cards >= 3, "Basics has its cards: " .. cards)
    -- pfUI's pages: a section per category, shown in the page panel
    local lkey
    -- a fixed page with number fields (pairs order changes as the code grows)
    for _, k in ipairs({ "l:Minimap/Minimap", "l:XP Bar/Experience Bar", "l:Buffs/Player Buff Bar" }) do
      if not lkey and O.legacy[k] then lkey = k end
    end
    ok(lkey ~= nil, "UpsiUI's own pages are in the topic list (" .. tostring(lkey) .. ")")
    if lkey then
      O:Select(lkey)
      local l = O.legacy[lkey]
      ok(l.cat.area:IsShown() and l.page.area:IsShown() and not ctg.frame:IsShown(), "an UpsiUI page shows in place of the Octo page")
      ok(l.cat:GetParent() == O.hidden, "the old tree button is tucked away")
      local content = l.page.area.scroll and l.page.area.scroll.content
      ok(content and content.octoSkinned, "UpsiUI's page gets OctoBG's look")
      local sliders, skinned = 0, 0
      for _, c in ipairs(content and { content:GetChildren() } or {}) do
        if c.cellkind == "slider" then sliders = sliders + 1 if c.input.fill then skinned = skinned + 1 end end
      end
      ok(sliders == skinned, "every slider has the blue fill (" .. skinned .. "/" .. sliders .. ")")
      -- number boxes get a slider beside them; dragging it writes the setting
      local numc
      for _, c in ipairs(content and { content:GetChildren() } or {}) do
        if c.octoSlider and not numc then numc = c end
      end
      ok(numc ~= nil, "number fields get a slider")
      if numc then
        local was = numc.category[numc.config]
        local lo, hi = numc.octoSlider:GetMinMaxValues()
        numc.octoSlider:SetValue(hi)
        ok(tonumber(numc.category[numc.config]) == hi, "slider writes the number (" .. tostring(numc.category[numc.config]) .. ")")
        numc.input:SetText(tostring(hi * 3))
        local _, hi2 = numc.octoSlider:GetMinMaxValues()
        ok(hi2 >= hi * 3, "typing a bigger number widens the slider")
        numc.input:SetText(was)
      end
    end
    -- (20 Dec 2026, FilotiKilla: the XP bar's Always Show was not there) no setting is made before its panel, on any page
    do
      local pages, bad, always = 0, nil, nil
      for key, l in pairs(O.legacy) do
        O:Select(key)
        local area = (l.page or l.cat).area
        local content = area and area.scroll and area.scroll.content
        if content and content.groups then
          pages = pages + 1
          local isGroup, seen = {}, false
          for _, gr in ipairs(content.groups) do isGroup[gr] = true end
          for _, c in ipairs({ content:GetChildren() }) do
            if isGroup[c] then seen = true
            elseif c.cellkind then
              if not seen or c:GetFrameLevel() <= content.groups[1]:GetFrameLevel() then bad = key .. ": " .. tostring(c.config) end
              if c.config == "xp_always" and c:IsShown() then always = true end
            end
          end
        end
      end
      ok(pages > 5 and not bad, "every setting sits over its panel on " .. pages .. " pages (" .. tostring(bad) .. ")")
      ok(always, "the XP bar's page has Always Show")
      if lkey then O:Select(lkey) end
    end
    -- right-click lookups: a page in another category still found, any case
    do -- (25 Dec 2026) the pages carry the picked language's names: right-click asks in English and must still find them
      local tr, groups = pfUI.lang.Tr, O.groups
      local ru = { ["XP Bar"] = "Полоса опыта", ["Experience Bar"] = "Панель опыта", ["Minimap"] = "Миникарта", ["Castbar"] = "施法条" }
      pfUI.lang.Tr = function(s) return ru[s] or s end
      local head = { text = { GetText = function() return "Панели" end } }
      O.groups = { { header = head, buttons = { { key = "l:Миникарта/Миникарта" }, { key = "l:Полоса опыта/Панель опыта" }, { key = "l:施法条" } } } }
      ok(O:FindLegacy("XP Bar", "Experience Bar") == "l:Полоса опыта/Панель опыта" and O:FindLegacy("Castbar") == "l:施法条"
        and O:FindLegacy("Nothing", "Here") == nil, "a settings page is found by its English name in every language")
      pfUI.lang.Tr, O.groups = tr, groups
    end
    ok(O:FindLegacy("Bars", "Experience Bar") == "l:XP Bar/Experience Bar", "page found outside its old category: " .. tostring(O:FindLegacy("Bars", "Experience Bar")))
    ok(O:FindLegacy("settings", "gm-mode") == "l:Settings/GM-Mode", "names match in any case")
    ok(O:FindLegacy("Bags & Bank") == "l:Bags & Bank", "a category without pages")
    -- an Octo slider takes a typed number (and percent for 0-1 values)
    local ar = O:Page("ctareas")
    if ar then
      local box
      for _, e in ipairs(pfUI.octoui.W.index) do
        if e.page == ar and e.label == "Opacity" then box = e.region end
      end
      local nb
      for _, k in ipairs(box and { box:GetChildren() } or {}) do if k.OnNumber then nb = k end end
      ok(nb ~= nil, "Octo sliders have a number box")
      if nb then
        local a = pfUI_config.sct.areas.inc.alpha
        nb.OnNumber("40%")
        ok(math.abs(pfUI_config.sct.areas.inc.alpha - .4) < .001, "typing 40% sets 0.4 (" .. tostring(pfUI_config.sct.areas.inc.alpha) .. ")")
        pfUI_config.sct.areas.inc.alpha = a
      end
    end
    -- O:Open by category name (meter window menu, mover right-click)
    O:Open("Meters")
    ok(O.current == "o:mtwindows", "Open(Meters) opens the new Meters pages: " .. tostring(O.current))
    -- the Find box finds Octo and pfUI settings
    O.quickFind:SetText("crit")
    local res = O.results or {}
    local octo, legacy = 0, 0
    for _, e in ipairs(res) do if e.legacy then legacy = legacy + 1 else octo = octo + 1 end end
    ok(octo > 0, "Find: combat text settings for crit (" .. octo .. ")")
    O.quickFind:SetText("castbar")
    legacy = 0
    for _, e in ipairs(O.results or {}) do if e.legacy then legacy = legacy + 1 end end
    ok(legacy > 0, "Find: UpsiUI settings for castbar (" .. legacy .. ")")
    local first = O.results and O.results[1]
    if first then
      local rok, rerr = pcall(function() O:Reveal(first) end)
      ok(rok, "a result opens its page: " .. tostring(rerr))
    end
    O.quickFind:SetText("")
    ok(not O.searching, "clearing Find goes back to the page")
    pfUI_config.sct.enabled = wasOn
    -- page switches (user, 24 Oct 2026: "toggles anywhere that is possible")
    local sw = O.ModuleSwitch("swing", "Swing Timer")
    local wasDis = pfUI_config.disabled.swing
    pfUI.gui.settingChanged = nil
    sw[2](false)
    ok(pfUI_config.disabled.swing == "1" and pfUI.gui.settingChanged and not sw[1](), "a page switch turns its module off and asks for a reload")
    -- a feature whose page needs it running keeps a stand-in page with the switch
    local realBuild = O.BUILD.stbars
    O.BUILD.stbars = nil
    O:AddStandIns()
    ok(O.BUILD.stbars ~= nil, "switched off: a stand-in page keeps the switch")
    local sg = pcall(function() O.pages.stbars = nil O:Page("stbars") end)
    ok(sg, "the stand-in page builds")
    sw[2](true)
    pfUI_config.disabled.swing = wasDis
    O.BUILD.stbars, O.pages.stbars = realBuild, nil
    pfUI.gui.settingChanged = nil
    pfUI.gui:Hide()
  end
end

-- ---------------------------------------------------------------- action bars (Bartender)

do
  local AB = pfUI.barsOcto
  ok(AB and pfUI.bars and pfUI.bars[1], "action bars and their extras loaded")
  if AB and pfUI.bars[1] then
    local d = pfUI_config.bars.bar1
    -- scale, opacity, fade-to
    d.scale, d.alpha, d.fadeto = "1.25", ".8", ".3"
    pfUI.bars:UpdateConfig()
    ok(pfUI.bars[1].octoAlpha == .8 and pfUI.bars[1].fadeTo == .3 and pfUI.bars[1].alpha == .8, "bar opacity and fade-to applied")
    d.scale, d.alpha, d.fadeto = "1", "1", "0"
    -- visibility rules
    d.vis_combat = "combat"
    Mock.units.player = { combat = false }
    ok(not AB.Wanted(1), "a combat-only bar hides out of combat")
    Mock.units.player.combat = true
    ok(AB.Wanted(1), "and shows in combat")
    d.vis_combat = "any"
    d.vis_target = "target"
    local tgt = Mock.target
    Mock.target = nil
    ok(not AB.Wanted(1), "a target-only bar hides without a target")
    Mock.target = tgt
    d.vis_target = "any"
    Mock.units.player = nil
    -- button looks
    pfUI_config.bars.skin = "thick"
    pfUI.bars:UpdateConfig()
    local b = pfUI.bars[1][1]
    ok(b and b.octoSkin and b.octoSkin:IsShown(), "button border skin")
    for _, pr in ipairs(AB.PRESETS) do
      AB.ApplyPreset(pr[1])
      ok(AB.CurrentLook() == pr[1], "bar look " .. pr[1] .. " applies and is lit")
    end
    -- every skin draws; Neon is its own colour, not the class / accent white
    -- (25 Oct 2026: a priest's Neon was a thick grey-white box round every slot)
    for _, sk in ipairs(AB.SKINS) do
      pfUI_config.bars.skin = sk.key
      local good, err = pcall(AB.Draw, b, sk.key)
      ok(good, "skin " .. sk.key .. " draws: " .. tostring(err or ""))
    end
    AB.ApplyPreset("neon")
    local r, g = AB.PartColor(AB.SKINBY.neon, "edge")
    ok(r < .5 and g > .9, "Neon's line is its own cyan")
    pfUI_config.bars.skin_edge = "1,0,0,1"
    r, g = AB.PartColor(AB.SKINBY.neon, "edge")
    ok(r == 1 and g == 0, "a picked border colour wins")
    local look, _, exact = AB.CurrentLook()
    ok(look == "neon" and exact, "a colour change keeps the look lit")
    AB.ApplyPreset("neon")
    ok(pfUI_config.bars.skin_edge == "", "picking a look starts from its own colours")
    -- the skin hangs on pfUI's backdrop: an empty slot pfUI hides takes it along
    ok(b.octoSkin and b.backdrop and b.octoSkin:GetParent() == b.backdrop, "the skin follows the button's backdrop")
    ok(b.octoOuter and b.octoOuter:GetParent() == b.backdrop, "Neon's halo too")
    AB.ApplyPreset("game")
    ok(b.octoFrame and b.octoFrame.want, "the Game look uses the game's frame")
    AB.ApplyPreset("pfui")
    ok(not (b.octoFrame.want or b.octoGloss and b.octoGloss.want), "UpsiUI's look adds nothing over the icon")
    -- effects (EllesmereUI's ideas): hover / press looks
    local cb = pfUI_config.bars
    cb.hover_style, cb.press_style = "inner", "border"
    pfUI.bars:UpdateConfig()
    ok(not b.highlight or b.octoHover, "hover look: nothing made before the first hover, or painted already")
    _G.this = b
    Mock.Run(b, "OnEnter")
    ok(b.octoHover and b.octoHover.fill:IsShown(), "hover look painted on the highlight")
    ok(b.octoPress and b.octoPress.on and b.octoPress.edges[1]:IsShown(), "press look: border lines")
    _G.this = b
    Mock.Run(b, "OnMouseDown", "LeftButton")
    ok(b.octoPress:IsShown(), "pressing the button shows the press look")
    Mock.Run(b, "OnMouseUp", "LeftButton")
    ok(not b.octoPress:IsShown(), "letting go hides it")
    Mock.Run(b, "OnMouseDown", "LeftButton")
    Mock.now = Mock.now + 4
    _G.this = b.octoPress
    Mock.Run(b.octoPress, "OnUpdate", .1)
    ok(not b.octoPress:IsShown(), "a lost key-up never leaves the press look stuck")
    cb.hover_style, cb.press_style = "pfui", "pfui"
    -- proc glow on a reactive ability
    local usable = IsUsableAction
    IsUsableAction = function() return 1 end
    b.texture = "Interface\\Icons\\Ability_MeleeDamage"
    ok(AB.ShouldGlow(b), "Overpower glows while usable")
    IsUsableAction = function() return nil end
    ok(not AB.ShouldGlow(b), "and not when it is not")
    IsUsableAction = usable
    for _, g in ipairs(AB.GLOWS) do
      cb.glow_style = g.key
      AB.Glow(b, false)
      if b.octoGlow then b.octoGlow.lit = nil end
      AB.Glow(b, true)
      _G.this = b.octoGlow
      local good, err = pcall(Mock.Run, b.octoGlow, "OnUpdate", .1)
      if g.key == "none" then ok(not (b.octoGlow and b.octoGlow:IsShown()), "glow none: nothing shows")
      else ok(good and b.octoGlow:IsShown(), "glow " .. g.key .. " runs: " .. tostring(err or "")) end
    end
    cb.glow_style = "ants"
    AB.Glow(b, false)
    ok(not b.octoGlow:IsShown(), "the glow goes when the reason does")
    -- "Test on my bars": every button with an action glows for a while
    b.texture = "Interface\\Icons\\Spell_Fire_FlameBolt"
    AB.Test(6)
    ok(AB.ShouldGlow(b) and b.octoGlow:IsShown(), "Test on my bars lights the buttons")
    Mock.now = Mock.now + 7
    ok(not AB.ShouldGlow(b), "and stops after its time")
    AB.Glow(b, false)
    -- cooldown swipe
    cb.cd_style = "drain"
    pfUI.bars:UpdateConfig()
    ok(b.cd.pfCooldownStyleAnimation == 0, "the game's clock hides under another swipe")
    AB.Drain(b, Mock.now, 10, 1)
    ok(b.octoDrain and b.octoDrain:IsShown() and b.octoDrain.edge:IsShown(), "drain swipe with its edge line")
    AB.Drain(b, Mock.now, 1, 1)
    ok(not b.octoDrain:IsShown(), "no swipe for the global cooldown")
    cb.cd_style = "clock"
    pfUI.bars:UpdateConfig()
    ok(b.cd.pfCooldownStyleAnimation == 1, "clock style keeps the game's clock")
    -- empty slot fill and the equipped border
    cb.slot_style = "stripes"
    pfUI.bars:UpdateConfig()
    ok(b.octoSlot and b.octoSlot:IsShown(), "empty slot fill")
    cb.slot_style = "pfui"
    pfUI.bars:UpdateConfig()
    ok(not b.octoSlot:IsShown(), "UpsiUI's slot again")
    if b.equipped then
      cb.eq_style = "border"
      b.equipped:Show()
      AB.Equipped(b)
      ok(b.octoEq and b.octoEq:IsShown(), "equipped items get a quality border")
      cb.eq_style = "fill"
      AB.Equipped(b)
      ok(not b.octoEq:IsShown(), "and only the tint in UpsiUI's style")
      b.equipped:Hide()
    end
  end
end

-- ---------------------------------------------------------------- meters phase 1: windows, looks, options

do
  local ME = pfUI.meters
  ok(ME and ME.S and ME.AddWindow, "meter windows have their own settings")
  if ME and ME.AddWindow then
    local mc = pfUI_config.meters
    ok(mc.win1 and mc.win6 and mc.win3.mode == "heal", "six windows' settings")
    -- a new window floats with its own settings
    local n0 = table.getn(ME.windows)
    local w = ME.AddWindow()
    ok(w and w.free and table.getn(ME.windows) == n0 + 1 and mc.windows == tostring(n0 + 1), "a new window (" .. tostring(mc.windows) .. ")")
    mc["win" .. w.id].rank = "0"
    mc["win" .. w.id].grow = "up"
    w.Refresh(w)
    local w1 = ME.windows[1]
    ok(ME.S(w).rank == "0" and ME.S(w1).rank ~= "0", "each window keeps its own settings")
    -- the right text in each order
    local row = { text = "48.2k", extra = "472", pct = 22 }
    local s = { showps = "1", showpct = "1", brackets = "1", order = "tps" }
    ok(string.find(ME.RightText(s, row), "^48.2k |cffababab%(472, 22%%%)"), "total (per second, percent)")
    s.order = "t"
    ok(ME.RightText(s, row) == "48.2k", "total only")
    s.order = "p"
    ok(ME.RightText(s, row) == "22%", "percent only")
    -- 25 Oct 2026: text colours, icon side and size, bar border all reach the bars
    local s2 = ME.S(w)
    local keep = {}
    for _, k in ipairs({ "iconside", "iconsize", "barborder", "valuecolor", "valuecustom", "subcolor", "selfmark" }) do keep[k] = s2[k] end
    s2.iconside, s2.iconsize, s2.barborder, s2.subcolor = "right", "20", "1", "0,1,0,1"
    s2.valuecolor, s2.valuecustom, s2.selfmark = "custom", "1,0,0,1", "border"
    ME.TestBars(30)
    w.Refresh(w)
    local b1 = w.bars[1]
    ok(b1 and b1.rim:IsShown() and b1.icon:GetWidth() == 20, "bar border and icon size reach the bar: " .. tostring(b1 and b1:IsShown()) .. " rim " .. tostring(b1 and b1.rim:IsShown()) .. " iconw " .. tostring(b1 and b1.icon:GetWidth()) .. " shown " .. tostring(w:IsShown()) .. " row " .. tostring(b1 and b1.row and b1.row.class))
    ok(string.find(ME.RightText(s2, row), "|cff00ff00%("), "the small numbers' colour is a setting")
    for k, v in pairs(keep) do s2[k] = v end
    ME.testUntil = nil
    w.Refresh(w)
    -- looks: applied and known
    ME.ApplyLook(w, "classic")
    ok(ME.CurrentLook(w) == "classic" and ME.S(w).border == "gold", "a look applies and is lit")
    -- hide out of combat
    ME.S(w).autohide = "outofcombat"
    Mock.units.player = { combat = false }
    ME.CombatLook()
    ok(w:GetAlpha() == 0, "hidden out of combat")
    ME.S(w).autohide = "never"
    ME.CombatLook()
    ok(w:GetAlpha() == 1, "shown again")
    Mock.units.player = nil
    -- phase 4: number formats
    mc.numformat = "comma"
    ok(ME.Num(1234567) == "1,234,567", "numbers with commas (" .. ME.Num(1234567) .. ")")
    mc.numformat = "full"
    ok(ME.Num(12345) == "12345", "numbers in full")
    mc.numformat = "short"
    ok(ME.Num(12345) == "12.3k", "short numbers")
    -- the status bar, with its slots
    ME.S(w).status, ME.S(w).statusleft, ME.S(w).statusright = "1", "time", "fps"
    ME.ApplyStyle(w)
    w.Refresh(w)
    ok(w.status:IsShown() and string.find(w.status.slots[1].text or "", ":") and string.find(w.status.slots[3].text or "", "fps"),
      "status bar: fight time and fps (" .. tostring(w.status.slots[1].text) .. ")")
    ME.S(w).status = "0"
    ME.ApplyStyle(w)
    ok(not w.status:IsShown(), "status bar off")
    -- test bars: the real windows show the made-up fight
    ME.TestBars(30)
    w.Refresh(w)
    local first = ME.SampleRows(w.mode)[1]
    ok(first and w.bars[1] and string.find(w.bars[1].left.text or "", first.name, 1, true),
      "test bars on a real window (" .. tostring(w.bars[1] and w.bars[1].left.text) .. ")")
    ME.testUntil = nil
    -- right-click the title: the displays used last
    local was = w.mode
    ME.SetMode(w, "interrupts")
    ok(ME.Recent()[1] == "interrupts" and w.mode == "interrupts", "a display picked goes first in the recent list")
    ME.SetMode(w, was)
    -- windows snap together
    local w2 = ME.windows[1]
    local function Box(f, l, t, r, b)
      f.GetLeft, f.GetTop, f.GetRight, f.GetBottom = function() return l end, function() return t end,
        function() return r end, function() return b end
    end
    -- A window as the drag leaves it: one BOTTOMLEFT point on UIParent and its size. The
    -- client reports a dragged frame's edges late (seen in game 9 Nov 2026: the snap read
    -- where the window had been before the drag), so its GetLeft & co. are stale here on
    -- purpose: the snap must go by the point. Backdrops sit 1 px outside their frames.
    local saved = {}
    local function Win(f, l, t, r, b)
      f:ClearAllPoints()
      f:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", l, b)
      f:SetWidth(r - l)
      f:SetHeight(t - b)
      Box(f, 2000, 2000, 2100, 1900)
      if f.backdrop then
        saved[f] = saved[f] or { f.backdrop:GetPoint(1) }
        f.backdrop:ClearAllPoints()
        f.backdrop:SetPoint("TOPLEFT", f, "TOPLEFT", -1, 1)
        f.backdrop:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", 1, -1)
      end
    end
    Win(w2, 100, 500, 360, 340)
    Win(w, 368, 496, 628, 336)
    local snapped = ME.Snap(w)
    local p = w.points and w.points[1]
    ok(snapped and p and p[4] == 362 and p[5] == 500 - GetScreenHeight(), "dropped near another window: borders touch, tops lined up (" ..
      tostring(p and p[4]) .. ", " .. tostring(p and p[5]) .. ")")
    -- the user's screenshot: one dropped on top of another, 14 px to the left and its
    -- border over the other's title -> in line and touching (9 Nov 2026)
    Win(w2, 114, 300, 374, 100)
    Win(w, 100, 500, 360, 298)
    snapped = ME.Snap(w)
    p = w.points and w.points[1]
    ok(snapped and p and p[4] == 114 and p[5] == 504 - GetScreenHeight(), "stacked: left edges in line, borders touching, no overlap (" ..
      tostring(p and p[4]) .. ", " .. tostring(p and p[5]) .. ")")
    -- far away: left alone
    Win(w, 700, 900, 960, 700)
    ok(not ME.Snap(w), "a window far from the others does not snap")
    for _, f in ipairs({ w2, w }) do
      f.GetLeft, f.GetTop, f.GetRight, f.GetBottom = nil, nil, nil, nil
    end
    -- layout mode closed (every mover set unmovable): the title still drags it
    -- (user, 23 Oct 2026: "Frame pfMeter3 is not movable")
    w:SetMovable(false)
    local good, err = pcall(Mock.Run, w.titlebtn, "OnDragStart")
    ok(good and w.moving, "a new window drags by its title after layout mode: " .. tostring(err))
    Mock.Run(w.titlebtn, "OnDragStop")
    -- remove it again
    ME.RemoveWindow(w.id)
    ok(table.getn(ME.windows) == n0 and mc.windows == tostring(n0), "the window is removed")

    -- the options: a preview of the window, every part opens its card
    local MO = pfUI.metersOcto
    local O = pfUI.octoui.Options
    pfUI.gui:Show()
    O:Select("o:mtwindows")
    ok(MO and MO.preview and MO.preview.preview, "the Windows page has a preview window")
    if MO and MO.preview then
      local pw = MO.preview
      ok(pw.bars[1] and pw.bars[1]:IsShown() and string.find(pw.bars[1].left.text or "", "Thrall"), "it shows the made-up fight")
      ok(pw:GetFrameStrata() == "FULLSCREEN", "above the options window")
      local missing = {}
      for part, title in pairs(MO.GO) do
        if not pfUI.plates.OpenSection("mtwindows", title) then table.insert(missing, title) end
      end
      ok(table.getn(missing) == 0, "every part opens its card (" .. table.concat(missing, ", ") .. ")")
      -- clicking the preview's title opens Title bar
      O:Select("o:mtwindows")
      pw.titlebtn:Click()
      ok(O.current == "o:mtwindows", "the preview's title opens its settings, not the mode menu")
      -- a setting reaches the preview
      local bh = mc.win1.barheight
      mc.win1.barheight = "24"
      MO.cur = 1
      MO.Apply()
      ok(pw.bars[1]:GetHeight() == 24, "bar height reaches the preview")
      mc.win1.barheight = bh
      MO.Apply()
      -- Shift + wheel: taller bars
      Mock.shift = true
      _G.arg1 = 1
      Mock.Run(pw, "OnMouseWheel", 1)
      Mock.shift = nil
      ok(mc.win1.barheight == tostring(tonumber(bh) + 1), "Shift + wheel: taller bars")
      mc.win1.barheight = bh
      MO.Apply()
    end
    -- the threat preview: drag the label, Shift + wheel its size, right-click back
    O:Select("o:mtthreat")
    local tp = MO and MO.threatPreview
    ok(tp and tp.label and tp.plate, "the Threat page has a preview with a label")
    if tp and tp.label then
      local l = tp.label
      mc.tlabel, mc.tlook, mc.twhere, mc.tx, mc.ty, mc.tsize = "1", "words", "above", "0", "2", "13"
      tp.holder.t = 0
      Mock.Run(tp.holder, "OnUpdate", .05)
      ok(l:IsShown() and l.point and l.point[2] == tp.plate, "label sits on the mock plate")
      Mock.cx, Mock.cy = 500, 500
      _G.arg1 = "LeftButton"
      Mock.Run(l, "OnMouseDown", "LeftButton")
      Mock.cx, Mock.cy = 540, 520
      Mock.Run(tp.holder, "OnUpdate", .05)
      _G.arg1 = "LeftButton"
      Mock.Run(l, "OnMouseUp", "LeftButton")
      local k = tp.holder:GetEffectiveScale() or 1
      ok(mc.tx == tostring(math.floor(40 / k + .5)) and mc.ty == tostring(math.floor(2 + 20 / k + .5)), "dragging the label moves it (" .. mc.tx .. ", " .. mc.ty .. ")")
      ok(O.current == "o:mtthreat", "a drag is not a click")
      Mock.shift = true
      _G.arg1 = 1
      Mock.Run(l, "OnMouseWheel", 1)
      Mock.shift = nil
      ok(mc.tsize == "14", "Shift + wheel: bigger text")
      _G.arg1 = "RightButton"
      Mock.Run(l, "OnMouseUp", "RightButton")
      Mock.PutBack()
      ok(mc.tx == "0" and mc.ty == "2" and mc.tsize == "13", "right-click puts it back")
    end
    -- the chat pages: a preview with a line of every kind, cards for each part
    local CHO = pfUI.chatOcto
    if CHO then
      for _, k in ipairs({ "o:chwindows", "o:chmessages", "o:chinput" }) do O:Select(k) end
      ok(O.pages.chwindows and O.pages.chmessages and O.pages.chinput, "Chat: Windows, Messages, Typing and tools")
      local tx = pfUI_config.chat.text
      local was = { tx.time, tx.timeformat, tx.channelnumonly, tx.classcolor }
      tx.time, tx.timeformat, tx.channelnumonly, tx.classcolor = "1", "%H:%M", "1", "1"
      local stamp, text = CHO.Format({ "CHANNEL", "Rexxar", "HUNTER", "LFM", channel = "2. Trade" })
      ok(stamp ~= "" and string.find(text, "[2]", 1, true) and not string.find(text, "Trade", 1, true), "a channel line: time, [2], no name of the channel")
      tx.channelnumonly = "0"
      stamp, text = CHO.Format({ "CHANNEL", "Rexxar", "HUNTER", "LFM", channel = "2. Trade" })
      ok(string.find(text, "2. Trade", 1, true), "and with the channel's name")
      tx.time = "0"
      stamp = CHO.Format({ "GUILD", "Thrall", "SHAMAN", "hi" })
      ok(stamp == "", "no time when timestamps are off")
      tx.time, tx.timeformat, tx.channelnumonly, tx.classcolor = was[1], was[2], was[3], was[4]
      -- every card a line or part opens exists
      local missing = {}
      for _, card in ipairs({ "Left window", "Loot & Spam window", "Tabs and dock", "Lines", "Timestamps", "Channel names",
                               "Names", "Links", "Whispers", "Text", "Typing box", "Chat bubbles" }) do
        CHO.Open(card)
        local found
        for _, pg in pairs({ O.pages.chwindows, O.pages.chmessages, O.pages.chinput }) do
          for _, c in ipairs(pg.cards or {}) do if c.title == card then found = true end end
        end
        if not found then table.insert(missing, card) end
      end
      ok(table.getn(missing) == 0, "every part of the chat preview opens a card (" .. table.concat(missing, ", ") .. ")")
      -- the switches: timestamps on and off from the preview
      local tsw
      for _, t in ipairs(CHO.TOGGLES) do if t.key == "time" then tsw = t end end
      local before = tx.time
      tsw.set(not tsw.on())
      ok(tx.time ~= before, "the Timestamps switch flips the real setting")
      tsw.set(before == "1")
      -- a look lights up when it is in use
      local gl = pfUI_config.chat.global
      local keep = { tx.time, tx.timeformat, tx.channelnumonly, tx.classcolor, gl.custombg, gl.background, gl.border, gl.tabdock, gl.frameshadow }
      CHO.ApplyLook("clean")
      ok(CHO.CurrentLook() == "clean", "a look picked is the look in use")
      tx.time, tx.timeformat, tx.channelnumonly, tx.classcolor, gl.custombg, gl.background, gl.border, gl.tabdock, gl.frameshadow =
        keep[1], keep[2], keep[3], keep[4], keep[5], keep[6], keep[7], keep[8], keep[9]
    end
    -- chat phase 2: tags, filters, highlights, levels, /find, sounds, invites
    local CP = pfUI.chatPlus
    ok(CP and O.pages.chinput, "chat features loaded, Typing and tools page built")
    if CP then
      local pl = pfUI_config.chat.plus
      local keep = { pl.tags, pl.hide, pl.throttle, pl.words, pl.mention, pl.levels, pl.sound_guild, pl.autoinvite }
      pl.tags = "Trade=T, World=W"
      ok(CP.Pre("[2. Trade] |Hplayer:Bob|h[Bob]|h: wts") == "[T] |Hplayer:Bob|h[Bob]|h: wts", "own channel tag")
      ok(CP.Pre("[4. LookingForGroup] |Hplayer:Bob|h[Bob]|h: lfg") == "[4. LookingForGroup] |Hplayer:Bob|h[Bob]|h: lfg",
        "a channel without a tag stays as it was")
      pl.hide = "gold, cheap"
      ok(CP.Pre("|Hplayer:Spam|h[Spam]|h: CHEAP GOLD") == nil and CP.Pre("You receive gold.") == "You receive gold.",
        "hidden words drop player lines only")
      pl.hide, pl.throttle = "", "10"
      local line = "|Hplayer:Rex|h[Rex]|h: LFM MC"
      ok(CP.Pre(line) == line and CP.Pre(line) == nil, "the same line again too soon is dropped")
      pl.throttle, pl.words, pl.mention = "0", "onyxia", "1"
      local me = UnitName("player") or "Tester"
      local out = CP.Post(nil, "|Hplayer:Malf|h[Malf]|h: " .. me .. " are we doing onyxia?")
      ok(string.find(out, "|Hplayer:Malf|h[Malf]|h: ", 1, true) and string.find(out, "|r are we doing ", 1, true)
        and string.find(out, "onyxia|r", 1, true), "your name and words highlighted, the name link untouched")
      CP.levels.Malf = 60
      pl.levels = "1"
      ok(string.find(CP.Post(nil, "|Hplayer:Malf|h[Malf]|h: hi"), ":60", 1, true)
        and CP.Post(nil, "|Hplayer:Nobody|h[Nobody]|h: hi") == "|Hplayer:Nobody|h[Nobody]|h: hi", "levels next to known names only")
      CP.buffer = { [1] = { "|Hplayer:A|h[A]|h: hello world", "nothing here" } }
      ok(table.getn(CP.Find("WORLD")) == 1, "/find finds a word in any case")
      -- a sound for guild, a popup and invite on a keyword
      local played
      local playWas = CP.Play
      CP.Play = function(k) played = k end
      pl.sound_guild, pl.words, pl.mention = "RaidWarning", "", "0"
      CP.OnMessage("CHAT_MSG_GUILD", "hi all", "Thrall")
      ok(played == "RaidWarning", "a sound for guild messages")
      CP.Play = playWas
      local invited
      local invWas = _G.InviteByName
      _G.InviteByName = function(n) invited = n end
      pl.autoinvite, pl.inviteword = "1", "inv"
      local partyWas = Mock.party
      Mock.party = 0
      CP.OnMessage("CHAT_MSG_WHISPER", "INV", "Jaina")
      Mock.party = partyWas
      ok(invited == "Jaina", "a whispered invite word invites")
      _G.InviteByName = invWas
      pl.tags, pl.hide, pl.throttle, pl.words, pl.mention, pl.levels, pl.sound_guild, pl.autoinvite =
        keep[1], keep[2], keep[3], keep[4], keep[5], keep[6], keep[7], keep[8]
    end
    -- (20 Nov 2026, user: "add on off switches here like the rest anything that can be turned off") a power dot on
    -- every section with a module, and a stand-in page for each so the dot is still there once it is off
    do
      local missing = {}
      for _, name in ipairs({ "Swing Timer", "Demo Mode" }) do
        if not O.POWERMOD[name] or O:PowerOn({ name = name }) == nil then table.insert(missing, name) end
      end
      for name, m in pairs(O.POWERMOD) do
        local has
        for _, s in ipairs(O.STANDIN) do if s[1] == m[1] then has = true end end
        if not has then table.insert(missing, name .. " (no stand-in)") end
      end
      ok(table.getn(missing) == 0, "every switchable section has a power dot that survives being off (" .. table.concat(missing, ", ") .. ")")
      -- switched off, Demo mode's section gets its stand-in page (its switch on top)
      local CD = pfUI_config
      CD.disabled = CD.disabled or {}
      local keepDis, keepBuild = CD.disabled.demo, O.BUILD.demo
      CD.disabled.demo, O.BUILD.demo = "1", nil
      O:AddStandIns()
      local stand = O.BUILD.demo
      CD.disabled.demo, O.BUILD.demo = keepDis, keepBuild
      ok(stand and stand ~= keepBuild, "Demo mode off: a stand-in page keeps its switch")
    end
    -- chat phase 3: whisper windows
    local WHm = pfUI.whispers
    ok(WHm and O:Select("o:chwhispers") == nil and O.pages.chwhispers, "whisper windows loaded, Whispers page built")
    if WHm then
      local ws = pfUI_config.chat.whisper
      local keepMode, keepCombat = ws.mode, ws.combat
      ws.mode = "window"
      WHm.OnEvent("CHAT_MSG_WHISPER", "hello there", "Jaina")
      local wf = WHm.windows.Jaina
      local hub = WHm.hub
      ok(wf and wf:IsShown() and wf.unread == 1 and WHm.active == "Jaina", "a whisper opens the window on its tab, one unread")
      -- (19 Nov 2026: in the real client a new frame is shown at once, so the window was never placed = never drawn)
      ok(hub and hub:IsShown() and hub:GetPoint() ~= nil, "the window has a place on the screen")
      WHm.OnEvent("CHAT_MSG_WHISPER_INFORM", "hi!", "Jaina")
      -- (24 Dec 2026) the chat history keeps them (its own event); the window's own store only when that is off
      local function OwnLines()
        local n = 0
        for _, list in pairs(pfUI_cache.whispers) do if list.Jaina then n = table.getn(list.Jaina) end end
        return n
      end
      ok(OwnLines() == 0 or not pfUI.chatHistory.On("whisper"), "with the chat history on a whisper is kept once")
      do
        local hist = pfUI_config.chat.history
        local was = hist.whisper
        hist.whisper = "0"
        WHm.OnEvent("CHAT_MSG_WHISPER", "hello there", "Jaina")
        WHm.OnEvent("CHAT_MSG_WHISPER_INFORM", "hi!", "Jaina")
        ok(OwnLines() == 2, "without it the window keeps both lines for next time (" .. OwnLines() .. ")")
        hist.whisper = was
        for _, list in pairs(pfUI_cache.whispers) do list.Jaina = nil end
      end
      WHm.Seen(wf)
      ok(wf.unread == 0, "looking at it clears the count")
      -- (20 Nov 2026, user: master looting "opens 10 windows at once when people bid with a whisper") one window,
      -- a tab each; a new whisper never takes the tab you are on
      local frames = 0
      local rawCF = _G.CreateFrame
      _G.CreateFrame = function(kind, name, parent, tmpl)
        if kind == "Frame" and parent == UIParent then frames = frames + 1 end
        return rawCF(kind, name, parent, tmpl)
      end
      for i = 1, 10 do WHm.OnEvent("CHAT_MSG_WHISPER", "bid " .. (i * 10), "Bidder" .. i) end
      _G.CreateFrame = rawCF
      ok(frames == 0 and WHm.windows.Bidder10 and WHm.windows.Bidder10:IsShown(), "ten bidders: ten tabs, no new window (" .. frames .. ")")
      ok(WHm.active == "Jaina" and WHm.windows.Bidder3.unread == 1, "the tab you are on stays picked, the new ones count")
      ok(WHm.windows.Jaina.msg:IsShown() and not WHm.windows.Bidder3.msg:IsShown(), "only the picked conversation shows")
      ok(WHm.Next(1) == "Bidder1" and WHm.active == "Bidder1" and WHm.windows.Bidder1.unread == 0, "Tab jumps to the next unread one")
      -- (20 Nov 2026, user: "it shows on this bar with green + 1 ... when you open it will go to the new message ...
      -- oldest new message to newest") folded: a green +N on the bar and the newest line; unfolding goes to the oldest
      WHm.Seen(WHm.windows.Bidder4)
      WHm.Fold(nil, true)
      WHm.OnEvent("CHAT_MSG_WHISPER", "bid 99 now", "Bidder4")
      local bt = hub.badge:IsShown() and hub.badge.text:GetText() or ""
      ok(string.find(bt, "^%+9") ~= nil, "folded: the bar shows +9 in green (" .. bt .. ")")
      ok(string.find(hub.title:GetText() or "", "bid 99 now", 1, true) ~= nil, "and the newest line in the title")
      WHm.Fold(nil, false)
      ok(WHm.active == "Bidder2", "unfolding goes to the oldest new message (" .. tostring(WHm.active) .. ")")
      ok(WHm.Next(1) == "Bidder3", "Tab takes the next oldest")
      local order = {}
      for _ = 1, 7 do table.insert(order, WHm.Next(1)) end
      ok(order[7] == "Bidder4", "the one that wrote last comes last (" .. table.concat(order, ",") .. ")")
      ok(not hub.badge:IsShown(), "all read: the badge goes")
      WHm.Close("Bidder1")
      ok(WHm.active and WHm.active ~= "Bidder1" and hub:IsShown(), "closing a tab picks another, the window stays")
      for i = 2, 10 do WHm.Close("Bidder" .. i) end
      WHm.Select("Jaina")
      WHm.Fold(nil, true)
      ok(hub.folded and not hub.page:IsShown() and not hub.list:IsShown(), "it folds")
      WHm.Fold(nil, false)
      ok(hub.page:IsShown() and wf.msg:IsShown(), "and unfolds")
      WHm.Close("Jaina")
      ok(not wf:IsShown() and not hub:IsShown(), "and closes with its last tab")
      -- (21 Nov 2026, Lobo: folded "and it pops up open again with no new replies or me touching it") a fight's end
      -- opens only a window the fight folded, never one you folded
      do
        WHm.OnEvent("CHAT_MSG_WHISPER", "hi", "Jaina")
        WHm.Fold(nil, true)
        WHm.OnEvent("PLAYER_REGEN_ENABLED")
        ok(hub.folded, "folded by you: still folded after a fight")
        WHm.Close("Jaina")
        local combatWas2, keepC = _G.UnitAffectingCombat, ws.combat
        ws.combat = "fold"
        hub.folded = false
        _G.UnitAffectingCombat = function() return true end
        WHm.OnEvent("CHAT_MSG_WHISPER", "inc", "Jaina")
        _G.UnitAffectingCombat = combatWas2
        ok(hub.folded and hub.combatFolded, "a whisper in a fight opens it folded")
        WHm.OnEvent("PLAYER_REGEN_ENABLED")
        ok(not hub.folded, "and the fight's end opens it")
        ws.combat = keepC
        WHm.Close("Jaina")
      end
      -- in combat: waits until the fight ends
      ws.combat = "wait"
      local combatWas = UnitAffectingCombat
      _G.UnitAffectingCombat = function() return true end
      WHm.OnEvent("CHAT_MSG_WHISPER", "inc!", "Garrosh")
      ok(not WHm.windows.Garrosh and WHm.queue.Garrosh, "a whisper in a fight waits")
      _G.UnitAffectingCombat = combatWas
      WHm.OnEvent("PLAYER_REGEN_ENABLED")
      ok(WHm.windows.Garrosh and WHm.windows.Garrosh:IsShown(), "and opens when it ends")
      -- (19 Nov 2026, mechanism: whisper windows "not working") the 1.12 client refuses AddMessage on a message frame
      -- with no font: a window opening with kept lines must have its font before the first line
      do
        -- (the test client always answers GetFont: watch the calls instead, as the real client would refuse them)
        local rawCreate, bad, made = _G.CreateFrame, nil, 0
        _G.CreateFrame = function(kind, name, parent, tmpl)
          local fr = rawCreate(kind, name, parent, tmpl)
          if kind == "ScrollingMessageFrame" or kind == "EditBox" then
            made = made + 1
            local rawSet, rawAdd, rawText = fr.SetFont, fr.AddMessage, fr.SetText
            fr.fontSet = false
            fr.SetFont = function(self, a, b, c) self.fontSet = true if rawSet then return rawSet(self, a, b, c) end end
            fr.SetFontObject = function(self) self.fontSet = true end
            fr.AddMessage = function(self, a, b, c, d) if not self.fontSet then bad = true end if rawAdd then return rawAdd(self, a, b, c, d) end end
          end
          return fr
        end
        WHm.windows.Thrall2 = nil
        -- (a window made fresh, not a closed one used again)
        for _, w in pairs(WHm.windows) do if not w.open then w.test = true end end
        pfUI_cache.whispers = pfUI_cache.whispers or {}
        for _, list in pairs(pfUI_cache.whispers) do list.Thrall2 = { { t = 1, dir = "in", msg = "kept line" } } end
        local tw = WHm.Open("Thrall2", true)
        _G.CreateFrame = rawCreate
        ok(tw and made >= 1 and not bad and tw.msg.fontSet, "a tab with kept lines has its font before the first line (the answer box is shared)")
        WHm.Close("Thrall2")
      end
      -- the test window talks only to itself
      local sent
      local sendWas = _G.SendChatMessage
      _G.SendChatMessage = function() sent = true end
      local tf = WHm.Test()
      WHm.Send(WHm.TEST, "testing")
      ok(tf and tf.test and not sent, "the test window sends nothing")
      _G.SendChatMessage = sendWas
      WHm.CloseAll()
      ws.mode, ws.combat = keepMode, keepCombat
    end
    -- (6 Dec 2026, user: Fill my quiver said "no ammo in your ammo slot" with arrows equipped) the ammo slot gives no link
    -- on this client, only its picture: a stack from the backpack must go into the empty quiver
    do
      local LZq = pfUI.octolazy
      local keep = {}
      for _, n in ipairs({ "GetContainerNumSlots", "GetContainerItemInfo", "GetContainerItemLink", "GetInventoryItemLink",
        "GetInventoryItemTexture", "GetItemInfo", "PickupContainerItem", "CursorHasItem", "ClearCursor", "ContainerIDToInventoryID",
        "UnitAffectingCombat", "SplitContainerItem" }) do keep[n] = _G[n] end
      local bags = {
        [0] = { { id = "2512", n = 200, tex = "arrowtex" }, { id = "2512", n = 150, tex = "arrowtex" }, { id = "2512", n = 120, tex = "arrowtex" } },
        [1] = { {}, {} },   -- the quiver
      }
      local cursor
      _G.GetContainerNumSlots = function(b) return bags[b] and table.getn(bags[b]) or 0 end
      _G.GetContainerItemInfo = function(b, s) local e = bags[b] and bags[b][s] if e and e.id then return e.tex, e.n, nil end end
      _G.GetContainerItemLink = function(b, s) local e = bags[b] and bags[b][s] if e and e.id then return "|Hitem:" .. e.id .. ":0:0:0|h[x]|h" end end
      _G.ContainerIDToInventoryID = function(b) return 19 + b end
      _G.GetInventoryItemLink = function(u, slot) if slot == 20 then return "|Hitem:7371:0:0:0|h[Quiver]|h" end end
      _G.GetInventoryItemTexture = function(u, slot) if slot == 0 then return "arrowtex" end end
      _G.GetItemInfo = function(id)
        if tonumber(id) == 7371 then return "Heavy Quiver", "x", 1, 30, "Quiver", "Quiver", 1, "INVTYPE_BAG", "t" end
        if tonumber(id) == 2512 then return "Rough Arrow", "x", 1, 5, "Projectile", "Arrow", 200, "INVTYPE_AMMO", "t" end
      end
      _G.CursorHasItem = function() return cursor ~= nil end
      _G.ClearCursor = function() cursor = nil end
      _G.UnitAffectingCombat = function() return false end
      _G.SplitContainerItem = function(b, s, n)
        local e = bags[b][s]
        e.n = e.n - n
        cursor = { id = e.id, n = n, tex = e.tex }
      end
      _G.PickupContainerItem = function(b, s)
        local e = bags[b][s]
        if cursor and e and e.id == cursor.id and e.n + cursor.n <= 200 then e.n = e.n + cursor.n cursor = nil
        elseif cursor then bags[b][s] = cursor cursor = (e and e.id) and e or nil
        else cursor = (e and e.id) and e or nil bags[b][s] = {} end
      end
      local lz = pfUI_config.octolazy
      local was = { lz.quiverfill, lz.quiverammo, lz.quivertell }
      lz.quiverfill, lz.quiverammo, lz.quivertell = "1", "equipped", "0"
      local r = LZq and LZq.QuiverMove and LZq.QuiverMove()
      ok(bags[1][1].id == "2512" and bags[1][1].n == 120 and not cursor, "quiver: a stack goes from the backpack into the empty quiver, ammo known by its picture (" .. tostring(r) .. ")")
      LZq.QuiverMove()
      ok(bags[1][2].id == "2512" and bags[1][2].n == 150 and not cursor, "quiver: the next stack fills the next empty slot")
      LZq.QuiverMove()
      ok(bags[1][1].n == 200 and bags[0][1].n == 120 and not cursor, "quiver: a part stack is topped up with just what fits")
      LZq.QuiverMove()
      ok(bags[1][2].n == 200 and bags[0][1].n == 70 and not cursor, "quiver: and the other")
      ok(LZq.QuiverMove() == "your quiver is full", "quiver: full is said")
      lz.quiverfill, lz.quiverammo, lz.quivertell = was[1], was[2], was[3]
      for n, f in pairs(keep) do _G[n] = f end
    end
    -- (20 Nov 2026, user: "a raid chat window that enables when you enter a raid ... Shows Taunts, Overaggros, Healer %
    -- of mana ... Loot that is linked from the masterlooter ... a raider puts + to show they have heard him")
    local RCm = pfUI.raidchat
    ok(RCm and O:Select("o:chraid") == nil and O.pages.chraid, "raid chat loaded, Raid chat page built")
    if RCm then
      local sent
      local sendWas = _G.SendChatMessage
      _G.SendChatMessage = function() sent = true end
      RCm.Test()
      local all = {}
      for _, l in ipairs(RCm.lines) do table.insert(all, l.text) end
      local text = table.concat(all, "\n")
      local function has(s) return string.find(text, s, 1, true) ~= nil end
      ok(RCm.frame and RCm.frame:IsShown() and RCm.frame:GetPoint() ~= nil, "the test raid opens the window in a place")
      ok(has("[Lead]") and has("+ 4 heard:") and has("Valeera"), "a call stands out and its four + answers are one line")
      ok(has("+ 1 heard:") and has("[RW]"), "a raid warning is a call too, with its own + line")
      ok(has("TAUNT|r") and has("TAUNT RESISTED"), "taunts and a resisted taunt")
      ok(has("OVERAGGRO") and has("pulled"), "a mage taking the boss off its tank is an overaggro")
      ok(has("[ML]") and has("|Hitem:16800"), "the master looter's link is tagged and stays a link")
      ok(has("HEALER MANA") and has("dead"), "healer mana after the fight, lowest first")
      ok(has("LOOT|r"), "epic loot shows")
      local function Count(who)
        local n = 0
        for _, l in ipairs(RCm.lines) do if string.find(l.text, who, 1, true) then n = n + 1 end end
        return n
      end
      RCm.Raid("Valeera", "+", "RAID")
      local n1 = Count("Valeera")
      RCm.Raid("Valeera", "+", "RAID")
      ok(n1 == 2 and Count("Valeera") == 2, "the same + twice under one call counts once (" .. n1 .. ")")
      -- the combat log's failed taunts
      local before = table.getn(RCm.lines)
      RCm.CombatLine("Corvin's Mocking Blow was parried by Ragnaros.")
      RCm.CombatLine("Corvin's Heroic Strike was parried by Ragnaros.")
      ok(table.getn(RCm.lines) == before + 1 and string.find(RCm.lines[before + 1].text, "MOCKING BLOW PARRIED", 1, true),
        "a parried Mocking Blow shows, a parried Heroic Strike does not")
      before = table.getn(RCm.lines)
      RCm.Loot("Jaina receives loot: |cff1eff00|Hitem:2589:0:0:0|h[Linen Cloth]|h|r.")
      ok(table.getn(RCm.lines) == before, "green loot is left out by default")
      RCm.Say("hello raid")
      ok(not sent, "out of a raid the box sends nothing")
      _G.SendChatMessage = sendWas
      ok(RCm.IsAck(" + ") and RCm.IsAck("OK!") and not RCm.IsAck("+5 dkp please"), "what counts as a + answer")
      -- the other chat goes quiet in a raid, and comes back
      local rs = pfUI_config.chat.raidchat
      RCm.inRaid = true
      ok(rs.quietch == "0", "quiet chat in raids starts off (General and World stay)")
      rs.quietch = "1"
      RCm.ApplyQuiet()
      local shown
      local rawFrame = _G.ChatFrame1 and _G.ChatFrame1.AddMessage
      if _G.ChatFrame1 then _G.ChatFrame1.AddMessage = function() shown = true end end
      _G.this = _G.ChatFrame1
      pcall(_G.ChatFrame_OnEvent, "CHAT_MSG_CHANNEL")
      ok(RCm.quieted and not shown, "in a raid the trade channels are quiet")
      RCm.inRaid = false
      RCm.ApplyQuiet()
      ok(not RCm.quieted, "and back after the raid")
      if _G.ChatFrame1 then _G.ChatFrame1.AddMessage = rawFrame end
      RCm.EndTest()
      ok(not RCm.test and table.getn(RCm.lines) == 0, "the test ends clean")
    end
    -- the swing timer: its page and preview, then the engine
    local SW = pfUI.swing
    O:Select("o:stbars")
    ok(SW and O.pages.stbars and pfUI.swingOcto and pfUI.swingOcto.bars and pfUI.swingOcto.bars.player, "Swing Timer page with a preview")
    -- (20 Nov 2026, Wolfahrt: "the module does not include st variable, that I use on my macros") SP / ST_Swingtimer's
    -- st_timer (seconds left on the main-hand swing) and st_timerOff, for macros
    if SW and SW.PublishST then
      local st, keepOther = SW.state, SW.stOther
      local keepM, keepS = st.mhStart, st.mhSpeed
      SW.stOther = nil
      st.mhStart, st.mhSpeed = GetTime() - 1, 2.6
      SW.PublishST()
      ok(math.abs((rawget(_G, "st_timer") or -1) - 1.6) < .01, "st_timer = seconds left on the swing (" .. tostring(rawget(_G, "st_timer")) .. ")")
      -- (26 Nov 2026, Wolfahrt: the macros' swing conditionals still wanted SP_SwingTimer) its other globals too
      ok(rawget(_G, "st_timerMax") == 2.6, "st_timerMax = this swing's length (" .. tostring(rawget(_G, "st_timerMax")) .. ")")
      local keepR, keepRS, keepRg = st.rgStart, st.rgSpeed, st.ranged
      st.ranged, st.rgStart, st.rgSpeed = true, GetTime() - 1, 3
      SW.PublishST()
      ok(math.abs((rawget(_G, "st_timerRange") or -1) - 2) < .01 and rawget(_G, "st_timerRangeMax") == 3,
        "st_timerRange / st_timerRangeMax for the ranged conditionals")
      st.rgStart, st.rgSpeed, st.ranged = keepR, keepRS, keepRg
      -- the built-in macros' [swingtimer] reads them: a percentage, as with SP_SwingTimer
      local CR = rawget(_G, "CleveRoids")
      if CR and CR.GetSwingPercentElapsed and CR.GetSwingTimerRaw then
        st.mhStart, st.mhSpeed = GetTime() - 1, 2
        SW.PublishST()
        local pct = CR.GetSwingPercentElapsed()
        local left, len = CR.GetSwingTimerRaw()
        ok(pct and math.abs(pct - 50) < 2 and len == 2 and left and math.abs(left - 1) < .02,
          "the built-in macros' swing conditionals see our swing (" .. tostring(pct) .. "%, " .. tostring(left) .. " / " .. tostring(len) .. ")")
      end
      st.mhStart = GetTime() - 5
      SW.PublishST()
      ok(rawget(_G, "st_timer") == 0 and rawget(_G, "st_timerOff") == 0, "no swing running: 0, as SP_SwingTimer")
      SW.stOther = "ST_Swingtimer"
      _G.st_timer = 9
      SW.PublishST()
      ok(rawget(_G, "st_timer") == 9, "with ST_Swingtimer loaded its own values are left alone")
      st.mhStart, st.mhSpeed, SW.stOther = keepM, keepS, keepOther
    end
    -- (1 Nov 2026) every style applies, reads back as itself and has a bar picture
    if SW and SW.STYLES then
      local look, keep = pfUI_config.swing.look, {}
      for k, v in pairs(pfUI_config.swing.look) do keep[k] = v end
      local bars = {}
      for _, b in ipairs({ "player", "target", "ranged", "cast" }) do
        bars[b] = {}
        for k, v in pairs(pfUI_config.swing[b]) do bars[b][k] = v end
      end
      local bad = {}
      for _, s in ipairs(SW.STYLES) do
        local good = pcall(SW.ApplyStyle, s.key)
        local tex = SW.BarTexture()
        if not good or SW.CurrentStyle() ~= s.key or not tex or tex == "" then table.insert(bad, s.key) end
      end
      ok(table.getn(bad) == 0, table.getn(SW.STYLES) .. " swing styles apply and read back: " .. table.concat(bad, ", "))
      ok(pfUI_config.swing.player.height == "12" and pfUI_config.swing.player.maincolor == ".25,.5,.9,1", "a style sets the bars' height and colours too")
      for k, v in pairs(keep) do look[k] = v end
      for b, t in pairs(bars) do for k, v in pairs(t) do pfUI_config.swing[b][k] = v end end
      if SW.ApplyLayout then SW.ApplyLayout() end
    end
    if SW then
      local st = SW.state
      local now0 = GetTime()
      -- SuperWoW tells the hand
      local _, pg = UnitExists("player")
      SW.OnEvent("UNIT_CASTEVENT", pg, nil, "OFFHAND", 0)
      ok(math.abs(st.ohStart - now0) < .01, "SuperWoW: an off hand swing restarts the off hand")
      st.sw = nil
      -- the combat log: the hand nearest its end takes the swing
      st.dual, st.mhSpeed, st.ohSpeed = true, 2, 2
      st.mhStart, st.ohStart = now0 - 1.9, now0 - .5
      SW.OnEvent("CHAT_MSG_COMBAT_SELF_HITS", "You hit Ogre for 120.")
      ok(math.abs(st.mhStart - now0) < .01 and st.ohStart < now0 - .4, "the combat log swing goes to the hand nearest its end")
      -- parry haste: you parry -> your swing comes sooner, but not under 20% left
      st.mhStart, st.mhSpeed = now0 - .2, 2
      SW.OnEvent("CHAT_MSG_COMBAT_CREATURE_VS_SELF_MISSES", "Ogre attacks. You parry.")
      local left = st.mhSpeed - (now0 - st.mhStart)
      ok(math.abs(left - 1.0) < .02, "a parry takes 40% of the swing off (" .. string.format("%.2f", left) .. " s left)")
      -- the target's swing, by its name
      local tnWas = UnitName
      _G.UnitName = function(u) if u == "target" then return "Ogre" end return tnWas(u) end
      st.tgStart = 0
      SW.OnEvent("CHAT_MSG_COMBAT_CREATURE_VS_SELF_HITS", "Ogre hits you for 50.")
      ok(math.abs(st.tgStart - now0) < .01, "the target's swing from the combat log")
      _G.UnitName = tnWas
      -- drawing: half way through = half the bar, the queued colour on it
      local f = SW.bars.player
      SW.ApplyLayout()
      st.mhStart, st.mhSpeed, st.queued = now0 - 1, 2, "queue"
      SW.Paint(f, "player", now0)
      ok(math.abs((f.main.fill:GetWidth() or 0) - 150) < 1, "half way: half the bar (" .. tostring(f.main.fill:GetWidth()) .. ")")
      st.queued = nil
      -- a wand: one bar over the whole shot time, full = ready (user, 24 Oct 2026)
      local rf = SW.bars.ranged
      st.wand = true
      SW.ApplyLayout()
      st.rgStart, st.rgSpeed = now0 - .75, 1.5
      SW.Paint(rf, "ranged", now0)
      ok(not (rf.off and rf.off:IsShown()) and math.abs(rf.main.fill:GetWidth() - 150) < 1 and rf.main.left:GetText() == "Wand",
        "a wand is one bar, half full half way to the next shot (" .. tostring(rf.main.fill:GetWidth()) .. ")")
      -- SuperWoW tells the shot; the combat log line when it lands must not restart it
      local _, pg2 = UnitExists("player")
      SW.OnEvent("UNIT_CASTEVENT", pg2, nil, "CAST", 5019)
      local shotAt = st.rgStart
      Mock.now = Mock.now + .6
      SW.OnEvent("CHAT_MSG_SPELL_SELF_DAMAGE", "Your Shoot hits Ogre for 80 Shadow damage.")
      ok(st.rgStart == shotAt, "the shot's combat log line does not restart the wand bar")
      Mock.now = Mock.now - .6
      st.rsw = nil
      -- moving near the end does not hold a wand back (only a hunter's aim)
      st.rgStart, st.rgSpeed = GetTime() - 1.3, 1.5
      st.px, st.py = .1, .1
      local gpmp = GetPlayerMapPosition
      _G.GetPlayerMapPosition = function() return .2, .2 end
      Mock.Run(SW.ticker, "OnUpdate", .02)
      _G.GetPlayerMapPosition = gpmp
      ok(math.abs((GetTime() - st.rgStart) - 1.3) < .01, "moving does not restart a wand")
      -- ranged (hunters): reload, then the aim
      st.wand = false
      SW.ApplyLayout()
      st.rgStart, st.rgSpeed = now0 - 2.7, 3
      SW.Paint(rf, "ranged", now0)
      ok(rf.main.fill:GetWidth() >= 299 and rf.off.fill:GetWidth() > 100, "after the reload the aim fills")
      -- the clip zone: hunters' Auto Shot only (in game it covered half a wand bar)
      local ucWas = UnitClass
      _G.UnitClass = function(u) if u == "player" then return "Hunter", "HUNTER" end return ucWas(u) end
      local swClass = SW.class
      SW.class = "HUNTER"
      st.wand = false
      SW.Paint(rf, "ranged", now0)
      ok(rf.main.clip:IsShown() and math.abs(rf.main.clip:GetWidth() - 60) < 1, "the Multi-Shot clip zone: the reload's last half second ("
        .. tostring(rf.main.clip:GetWidth()) .. ")")
      SW.Shot(true)
      st.rgStart = now0 - 2.7
      SW.Paint(rf, "ranged", now0)
      ok(not rf.main.clip:IsShown(), "no clip zone for a wand")
      st.wand = false
      _G.UnitClass = function(u) if u == "player" then return "Priest", "PRIEST" end return ucWas(u) end
      SW.class = "PRIEST"
      SW.Paint(rf, "ranged", now0)
      ok(not rf.main.clip:IsShown(), "no clip zone for other classes")
      _G.UnitClass = ucWas
      SW.class = swClass
      -- (22 Dec 2026, "make it all perfect pixel") every edge, gap and size a whole number of screen pixels, at any scale
      local pb = SW.bars.player.main
      local function Whole(v, px) return math.abs(v / px - math.floor(v / px + .5)) < .001 end
      local badpx = {}
      for _, scale in ipairs({ 1, .711, .64, .9 }) do
        for _, part in pairs({ SW.bars.player, SW.bars.player.main, SW.bars.player.off }) do part.GetEffectiveScale = function() return scale end end
        local px = pfUI.api.ScreenPixel(scale)
        for _, bo in ipairs(SW.BORDERS) do
          pfUI_config.swing.look.border = bo.key
          SW.ApplyLayout()
          if not Whole(pb.w, px) or not Whole(pb.h, px) or not Whole(pb.ext, px) then table.insert(badpx, bo.key .. " size") end
          for _, ring in ipairs({ pb.inner, pb.line, pb.outer }) do
            if ring[1] and ring[1]:IsShown() then
              local _, _, _, x, y = ring[1]:GetPoint(1)
              if not Whole(x, px) or not Whole(y, px) or not Whole(ring[1]:GetHeight(), px) or not Whole(ring[3]:GetWidth(), px)
                or ring[1]:GetHeight() < px * .99 then table.insert(badpx, bo.key .. " at " .. scale) end
            end
          end
        end
      end
      for _, part in pairs({ SW.bars.player, SW.bars.player.main, SW.bars.player.off }) do part.GetEffectiveScale = nil end
      ok(table.getn(badpx) == 0, "every swing bar border lies on whole pixels: " .. table.concat(badpx, ", "))
      pfUI_config.swing.look.border = "none"
      SW.ApplyLayout()
      ok(not pb.line[1]:IsShown() and not pb.outer[1]:IsShown(), "no border: no lines")
      pfUI_config.swing.look.border = "cdm"
      SW.ApplyLayout()
      -- the texture picked in the menu, with a real click (Discord: "u can't change Swing bar texture")
      do
        local lk = pfUI_config.swing.look
        local was = lk.bar
        local row
        for _, e in ipairs(pfUI.octoui.W.index) do
          if e.label == "Bar" and e.page and e.page.key == "stbars" and not row then row = e.region end
        end
        local tex = pfUI_DIR .. "img\\bar_striped"
        ok(row ~= nil, "the Bar line is on the Swing Timer page")
        lk.bar = tex
        SW.ApplyLayout()
        pfUI.swingOcto.Layout()
        ok(pb.fill:GetTexture() == tex and pfUI.swingOcto.bars.player.main.fill:GetTexture() == tex, "a picked texture is on the real bar and in the preview")
        pfUI_config.swing.player.tex = "plain"
        SW.ApplyLayout()
        ok(pb.fill:GetTexture() == "Interface\\Buttons\\WHITE8X8" and SW.bars.target.main.fill:GetTexture() == tex, "one bar can have its own texture")
        pfUI_config.swing.player.tex = ""
        lk.bar = was
        SW.ApplyLayout()
      end
      -- options that change the drawing
      do
        local lk, pl = pfUI_config.swing.look, pfUI_config.swing.player
        local function Try(t, k, v, fn, what)
          local was = t[k]
          t[k] = v
          SW.ApplyLayout()
          SW.Draw(pb, .5, 1, 0, 0, 1, "Main hand", 1.3, 2.6, true, 100)
          local good, err = pcall(fn)
          ok(good and err, what .. " " .. tostring(err))
          t[k] = was
          SW.ApplyLayout()
        end
        Try(lk, "timefmt", "2", function() return pb.right:GetText() == "1.30" end, "time with two decimals")
        Try(lk, "timefmt", "of", function() return pb.right:GetText() == "1.3 / 2.6" end, "time of the whole swing")
        Try(lk, "timefmt", "of2", function() return pb.right:GetText() == "1.30 / 2.60" end, "with the exact attack speed")
        Try(pl, "dir", "left", function() return (pb.fill:GetPoint(1)) == "TOPRIGHT" end, "a bar that grows to the left")
        Try(pl, "namepos", "above", function() return (pb.left:GetPoint(1)) == "BOTTOMLEFT" end, "the name above the bar")
        Try(lk, "shadow", "0", function() return not pb.shadow:IsShown() end, "no shadow")
        Try(lk, "borderown", "1", function() return pb.line[1]:IsShown() end, "a border in your own colour")
        Try(pl, "icon", "1", function() return pb.icon:IsShown() and pb.iconw end, "an icon beside the bar")
        lk.flash = "1"
        SW.ApplyLayout()
        SW.Draw(pb, .98, 1, 0, 0, 1, "", 0, 2.6, true, 100)
        SW.Draw(pb, .01, 1, 0, 0, 1, "", 2.5, 2.6, true, 100.05)
        ok(pb.flash:IsShown(), "a flash as the swing lands")
        SW.Draw(pb, .2, 1, 0, 0, 1, "", 2.1, 2.6, true, 100.6)
        ok(not pb.flash:IsShown(), "and it goes again")
        lk.flash = "0"
        SW.ApplyLayout()
      end
      -- a picture of every style, half full (only in picture mode)
      if Mock.Shot and os.getenv("PFUI_SHOT") then
        local root = CreateFrame("Frame", nil, UIParent)
        root:SetWidth(760) root:SetHeight(620)
        root:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 10, -10)
        local bg = root:CreateTexture(nil, "BACKGROUND")
        bg:SetTexture("Interface\\Buttons\\WHITE8X8") bg:SetVertexColor(.42, .47, .40, 1) bg:SetAllPoints(root)
        local keepAll = {}
        for g, t in pairs(pfUI_config.swing) do if type(t) == "table" then keepAll[g] = {} for k, v in pairs(t) do keepAll[g][k] = v end end end
        for i, sty in ipairs(SW.STYLES) do
          SW.ApplyStyle(sty.key)
          local f = SW.NewBar(nil, root)
          f:SetPoint("TOPLEFT", root, "TOPLEFT", 60 + math.mod(i - 1, 2) * 370, -30 - math.floor((i - 1) / 2) * 52)
          SW.Layout(f, pfUI_config.swing.player, false)
          f.main.icon:SetTexture("Interface\\Icons\\INV_Sword_04")
          local r, g, b = pfUI.api.GetStringColor(pfUI_config.swing.player.maincolor)
          SW.Draw(f.main, .6, tonumber(r), tonumber(g), tonumber(b), 1, sty.label, 1.4, 2.6, true)
        end
        Mock.Shot("swing-styles", root)
        root:Hide()
        for g, t in pairs(keepAll) do for k, v in pairs(t) do pfUI_config.swing[g][k] = v end end
        SW.ApplyLayout()
      end
      -- nampower's queue: the queued colour at once
      SW.OnEvent("SPELL_QUEUE_EVENT", 0, 78)
      ok(st.queued == "queue" and st.dirty, "Heroic Strike queued: drawn on the next frame")
      SW.OnEvent("SPELL_QUEUE_EVENT", 1, 78)
      ok(not st.queued, "and gone when it went off")
      -- the texts sit over the border art
      ok(rf.main.text and rf.main.text:GetFrameLevel() > rf.main.border:GetFrameLevel() and rf.main.left:GetParent() == rf.main.text,
        "bar texts above the border")
      -- layout mode shows every bar, and leaving it ends the made-up fight
      for k in pairs(pfUI.movables) do if type(k) ~= "string" then pfUI.movables[k] = nil end end
      pfUI.unlock:Show()
      local tick = SW.ticker
      if tick then
        Mock.Run(tick, "OnUpdate", .02)
        ok(SW.bars.ranged:IsShown() and SW.bars.target:IsShown() and SW.bars.cast:IsShown(), "layout mode shows every swing bar to place")
        pfUI.unlock:Hide()
        Mock.Run(tick, "OnUpdate", .02)
        ok(not SW.bars.cast:IsShown() and not SW.testUnlock, "and they go when layout mode ends")
      end
      pfUI.unlock:Hide()
      -- the cast bar: Aimed Shot from SPELLCAST_START, pushed back, stopped
      local cf = SW.bars.cast
      SW.OnEvent("SPELLCAST_START", "Aimed Shot", 3000)
      ok(st.cast and st.cast.kind == "aimed" and math.abs(st.cast.dur - 3) < .01, "Aimed Shot starts the cast bar")
      SW.OnEvent("SPELLCAST_DELAYED", 500)
      ok(math.abs(st.cast.dur - 3.5) < .01, "a push back makes the cast longer")
      st.cast.start = now0 - 1.75
      pfUI_config.swing.cast.latency = "1"
      local gnsWas = _G.GetNetStats
      _G.GetNetStats = function() return 0, 0, 350 end
      SW.Paint(cf, "cast", now0)
      ok(math.abs(cf.main.fill:GetWidth() - 150) < 1, "the cast bar: half way, half the bar")
      ok(cf.main.lag:IsShown() and math.abs(cf.main.lag:GetWidth() - 30) < 1, "the latency part: 350 ms of 3.5 s ("
        .. tostring(cf.main.lag:GetWidth()) .. ")")
      _G.GetNetStats = gnsWas
      pfUI_config.swing.cast.latency = "0"
      SW.OnEvent("SPELLCAST_START", "Frostbolt", 3000)
      ok(st.cast and st.cast.kind == "aimed", "other spells leave the cast bar alone")
      SW.OnEvent("SPELLCAST_INTERRUPTED")
      ok(st.cast == nil, "an interrupt ends the cast bar")
      pfUI_config.swing.cast.multi = "0"
      SW.OnEvent("SPELLCAST_START", "Multi-Shot", 500)
      ok(not SW.CastWanted(st.cast and st.cast.kind), "Multi-Shot switched off: no cast bar")
      st.cast = nil
      pfUI_config.swing.cast.multi = "1"
      -- Slam and seal twisting marks (the preview state shows them for every class)
      local ps = pfUI.swingOcto.state
      ps.mhStart, ps.mhSpeed = now0 - 1, 3
      pfUI_config.swing.paladin.twist, pfUI_config.swing.paladin.gcd = "1", "1"
      local pf = pfUI.swingOcto.bars.player
      SW.ApplyLayout()
      pfUI.swingOcto.Layout()
      SW.Paint(pf, "player", now0, ps)
      ok(pf.main.slam:IsShown() and math.abs(pf.main.slam:GetWidth() - 10) < 1, "the Slam window: 0.1 s of a 3 s swing ("
        .. tostring(pf.main.slam:GetWidth()) .. ")")
      ok(pf.main.gcd:IsShown() and pf.main.mark1:IsShown() and pf.main.mark2:IsShown(), "the GCD spark and both paladin lines")
      pfUI_config.swing.paladin.twist, pfUI_config.swing.paladin.gcd = "0", "0"
      pfUI_config.swing.warrior.slam = "0"
      SW.Paint(pf, "player", now0, ps)
      ok(not pf.main.slam:IsShown() and not pf.main.mark1:IsShown(), "the marks go when switched off")
      pfUI_config.swing.warrior.slam = "1"
      local _, cls = UnitClass("player")
      ok(not SW.SlamShown(st) or cls == "WARRIOR", "no Slam marks on the real bar for other classes")
      -- every look draws
      for _, b in ipairs(SW.BORDERS) do
        pfUI_config.swing.look.border = b.key
        local good, err = pcall(SW.ApplyLayout)
        ok(good, "border " .. b.key .. ": " .. tostring(err))
      end
      pfUI_config.swing.look.border = "cdm"
      SW.Test(5)
      ok(SW.testUntil and SW.state.tgSeen, "Test on my bars starts a made-up fight")
      SW.testUntil = nil
      SW.ApplyLayout()
    end
    -- the minimap guard (user, 13 Nov 2026: "my minimap keeps dissapearing"): whatever hides it is undone
    local mm = pfUI.minimap
    if mm and mm.GuardCheck then
      local logWas = pfUI_cache.maplog
      pfUI_cache.maplog = {}
      local unl = pfUI.unlock and pfUI.unlock:IsShown()
      if unl then pfUI.unlock:Hide() end
      Minimap:Hide()
      mm.GuardCheck()
      ok(Minimap:IsShown() and table.getn(pfUI_cache.maplog) == 1, "a hidden Minimap is shown again and noted (" .. tostring(pfUI_cache.maplog[1]) .. ")")
      Minimap:SetParent(UIParent)
      mm:SetAlpha(0)
      mm.GuardCheck()
      ok(Minimap:GetParent() == mm and mm:GetAlpha() > .05, "out of UpsiUI's frame or see-through: put back")
      mm:Hide()
      mm.GuardCheck()
      ok(mm:IsShown(), "UpsiUI's map frame hidden: shown again")
      -- your own Toggle Minimap is left alone
      mm.guard.toggled = true
      Minimap:Hide()
      mm.GuardCheck()
      ok(not Minimap:IsShown(), "hidden with the game's Toggle Minimap key: left alone")
      mm.guard.toggled = nil
      -- hidden on purpose by "Hide by itself": left alone
      if pfUI.context then
        pfUI.context.mapHidden = true
        mm.GuardCheck()
        ok(not Minimap:IsShown(), "hidden by the zone setting: left alone")
        pfUI.context.mapHidden = nil
      end
      mm.GuardCheck()
      ok(Minimap:IsShown() and SlashCmdList.PFMAP ~= nil, "and back once nothing wants it hidden; /pfmap lists it")
      pfUI_cache.maplog = logWas
    end
    -- the minimap pages: a preview whose parts are picked, moved and sized
    local MMO = pfUI.minimapOcto
    O:Select("o:mmmap")
    O:Select("o:mmparts")
    ok(MMO and MMO.Current().hots and MMO.Current().hots.mail and MMO.Current().hots.map and MMO.Current().hots.bar, "the Minimap pages have a preview with every part")
    ok(O.pages.mmmap and O.pages.mmparts and not O.pages.mmart, "two Minimap pages: Map, Buttons and text")
    if MMO and MMO.Current().hots then
      local ms = pfUI_config.mapstyle
      -- clicking a part picks it: the Part card follows
      Mock.Run(MMO.Current().hots.mail, "OnClick", "LeftButton")
      ok(MMO.sel == "mail" and O.current == "o:mmparts", "clicking a part picks it")
      local h = MMO.Current().hots.tracking
      local x0, y0 = pfUI.minimap.PartOffset(pfUI.minimap.Part("tracking"))
      Mock.cx, Mock.cy = 300, 300
      _G.arg1 = "LeftButton"
      Mock.Run(h, "OnMouseDown", "LeftButton")
      Mock.cx, Mock.cy = 330, 300
      Mock.Run(h:GetParent(), "OnUpdate", .05)
      _G.arg1 = "LeftButton"
      Mock.Run(h, "OnMouseUp", "LeftButton")
      ok(tonumber(ms.trackingx) and tonumber(ms.trackingx) > x0 and tonumber(ms.trackingy) == y0, "dragging a part in the preview moves it (" .. tostring(ms.trackingx) .. ")")
      Mock.Run(h, "OnClick", "LeftButton")
      ok(MMO.sel == "mail", "a drag is not a click")
      Mock.shift = true
      _G.arg1 = 1
      Mock.Run(h, "OnMouseWheel", 1)
      Mock.shift = nil
      ok(ms.trackingscale == "110", "Shift + wheel makes it bigger")
      _G.arg1 = "RightButton"
      Mock.Run(h, "OnClick", "RightButton")
      Mock.PutBack()
      ok(ms.trackingx == "" and ms.trackingscale == "100", "right-click puts it back")
      -- Never: left out of the preview (unless picked) and off in game
      MMO.SetMode("zone", "hide")
      MMO.Layout()
      ok(pfUI_config.appearance.minimap.zonetext == "off" and not MMO.Current().hots.zone:IsShown() and not pfMinimapZone:IsShown(), "zone name off: gone from the preview and the map")
      MMO.SetMode("bar", "hide")
      ok(pfUI_config.panel.other.minimap == "none" and pfPanelMinimap and not pfPanelMinimap:IsShown(), "the bar under the map hides at once")
      MMO.SetMode("bar", "show")
      ok(pfUI_config.panel.other.minimap ~= "none" and pfPanelMinimap:IsShown(), "and comes back with its words")
      MMO.SetMode("zone", "hover")
      -- the bar under the map moves like any part
      pfUI.minimap.MovePart("bar", 10, -20)
      ok(pfPanelMinimap.point and pfPanelMinimap.point[1] == "TOP" and pfPanelMinimap.point[3] == "BOTTOM", "the bar hangs under the map where you put it")
      pfUI.minimap.ResetPart("bar")
      -- the map itself: Shift + wheel = size, drag = move on screen
      local was = pfUI_config.appearance.minimap.size
      Mock.shift = true
      _G.arg1 = 1
      Mock.Run(MMO.Current().hots.map, "OnMouseWheel", 1)
      Mock.shift = nil
      ok(pfUI_config.appearance.minimap.size == tostring((tonumber(was) or 140) + 5), "Shift + wheel over the map: bigger map")
      pfUI_config.appearance.minimap.size = was
      pfUI.minimap:UpdateConfig()
      Mock.cx, Mock.cy = 300, 300
      _G.arg1 = "LeftButton"
      Mock.Run(MMO.Current().hots.map, "OnMouseDown", "LeftButton")
      Mock.cx, Mock.cy = 280, 290
      Mock.Run(MMO.Current().hots.map:GetParent(), "OnUpdate", .05)
      Mock.Run(MMO.Current().hots.map, "OnMouseUp", "LeftButton")
      ok(pfUI_config.position.pfMinimap and pfUI_config.position.pfMinimap.anchor == "TOPLEFT", "dragging the map moves it and saves its place")
      pfUI_config.position.pfMinimap = nil
    end
    -- addon buttons: each one in the panel, on the map or hidden
    if pfUI.addonbuttons and pfUI.addonbuttons.SetPlace then
      local fake = CreateFrame("Button", "OctoTestMinimapButton", Minimap)
      fake:SetWidth(20)
      fake:SetHeight(20)
      fake:SetScript("OnClick", function() end)
      fake:SetPoint("TOPLEFT", Minimap, "TOPLEFT", 0, 0)
      pfUI.addonbuttons:ProcessButtons()
      local found
      for _, n in ipairs(pfUI.addonbuttons:List()) do if n == "OctoTestMinimapButton" then found = true end end
      ok(found and pfUI.addonbuttons:GetPlace("OctoTestMinimapButton") == "panel", "a new addon button is gathered")
      pfUI.addonbuttons:SetPlace("OctoTestMinimapButton", "hide")
      ok(pfUI.addonbuttons:GetPlace("OctoTestMinimapButton") == "hide" and fake.alpha == 0, "and can be hidden")
      pfUI.addonbuttons:SetPlace("OctoTestMinimapButton", "map")
      ok(pfUI.addonbuttons:GetPlace("OctoTestMinimapButton") == "map" and fake.alpha == 1, "or left on the map")
      pfUI.addonbuttons:ProcessButtons()
      ok(pfUI.addonbuttons:GetPlace("OctoTestMinimapButton") == "map", "and the next look round leaves it on the map")
      -- on the map: in a row along the map's top, each its own size (user, 25 Oct 2026)
      local _, rel, relpt = fake:GetPoint()
      ok(fake:GetParent() == Minimap and rel == Minimap and relpt == "TOPLEFT", "a button on the map sits along the map's top")
      pfUI.addonbuttons:SetSize("OctoTestMinimapButton", 30)
      ok(math.abs(fake:GetScale() - 30 / 20) < .01, "and takes a size of its own (" .. tostring(fake:GetScale()) .. ")")
      pfUI.addonbuttons:SetSize("OctoTestMinimapButton", 0)
      ok(pfUI.addonbuttons:GetSize("OctoTestMinimapButton") == 0, "all the way left = the size for all")
      -- map -> panel -> map again, with the panel shut (user, 25 Oct 2026: "when i move
      -- it back to panel then back to map it doesnt work")
      pfUI.addonbuttons:Hide()
      pfUI.addonbuttons:SetPlace("OctoTestMinimapButton", "panel")
      ok(fake:GetParent() == pfUI.addonbuttons, "to the panel")
      pfUI.addonbuttons:SetPlace("OctoTestMinimapButton", "map")
      local _, rel2 = fake:GetPoint()
      ok(fake:GetParent() == Minimap and rel2 == Minimap and fake:IsShown() and fake:GetAlpha() == 1,
        "and back on the map at once (parent " .. tostring(fake:GetParent() and fake:GetParent():GetName()) .. ", shown " .. tostring(fake:IsShown()) .. ")")
      -- a button inside an unnamed holder: the holder goes, never the panel
      local holder = CreateFrame("Frame", nil, Minimap)
      local inner = CreateFrame("Button", "OctoTestHeldButton", holder)
      inner:SetWidth(20) inner:SetHeight(20)
      inner:SetScript("OnClick", function() end)
      inner:SetPoint("CENTER", holder, "CENTER", 0, 0)
      pfUI.addonbuttons:SetPlace("OctoTestHeldButton", "panel")
      pfUI.addonbuttons:SetPlace("OctoTestHeldButton", "map")
      ok(pfUI.addonbuttons:GetParent() ~= Minimap and inner:GetParent() == Minimap and inner:IsShown(),
        "a held button goes on the map itself, the panel stays put")
      pfUI.addonbuttons:SetPlace("OctoTestHeldButton", "hide")
      pfUI.addonbuttons:Show()
      -- a size of their own (user, 25 Oct 2026: "the resizer hardly changes the buttons")
      local ab = pfUI_config.abuttons
      local was = { ab.size, ab.rowsize, ab.spacing, ab.position }
      ab.size, ab.rowsize, ab.spacing, ab.position = "40", "6", "2", "bottom"
      pfUI.addonbuttons:ProcessButtons()
      ok(math.abs(pfUI.addonbuttons:GetWidth() - (6 * 42 + 2)) < .5, "a button size makes the panel as wide as a row of them (" .. tostring(pfUI.addonbuttons:GetWidth()) .. ")")
      ab.size, ab.rowsize, ab.spacing, ab.position = was[1], was[2], was[3], was[4]
      pfUI.addonbuttons:ProcessButtons()
      -- buttons made elsewhere and only anchored to the map are not looked for
      -- (that scan crashed the client at login; /abp add takes them by hand)
      if not MinimapCluster:GetParent() then MinimapCluster:SetParent(UIParent) end
      local loose = CreateFrame("Button", "OctoLooseMapButton", MinimapCluster)
      loose:SetWidth(24)
      loose:SetHeight(24)
      loose:SetPoint("BOTTOMLEFT", Minimap, "BOTTOMLEFT", 0, 0)
      loose:SetScript("OnClick", function() end)
      local foundLoose
      for _, n in ipairs(pfUI.addonbuttons:List()) do if n == "OctoLooseMapButton" then foundLoose = true end end
      ok(not foundLoose, "a button made elsewhere and anchored to the map is not searched for")
      loose:Hide()
      local ownSpot
      -- (26 Nov 2026, user: OctoLoot's button "should drop into the menu like the rest") it is collected too
      for _, n in ipairs(pfUI.addonbuttons:List()) do if string.find(n, "^pf") and n ~= "pfGearMinimapButton" and n ~= "pfUIMinimapButton" and n ~= "pfOctoLootMinimapButton" then ownSpot = n end end
      ok(not ownSpot, "UpsiUI's own parts are left alone (" .. tostring(ownSpot) .. ")")
      local takenOcto
      for _, n in ipairs(pfUI.addonbuttons:List()) do if n == "pfUIMinimapButton" then takenOcto = true end end
      ok(takenOcto, "the UpsiUI minimap button goes into the addon button bar like the rest")
      -- a lit button row: on while its check says so
      local litOn = false
      local litPage = { items = {}, cur = { parent = UIParent, x0 = 0, y0 = 0, lastX = 0, width = 600 } }
      local okRow, litRow = pcall(pfUI.octoui.W.Buttons, litPage, { { "Try", function() litOn = not litOn end, nil, nil, on = function() return litOn end } })
      local lb = okRow and litRow and ({ litRow:GetChildren() })[1]
      ok(lb and not lb.picked, "a toggle button starts off")
      if lb then
        Mock.Run(lb, "OnClick")
        ok(lb.picked, "and is lit once on")
      end
      pfUI.addonbuttons:SetPlace("OctoTestMinimapButton", "panel")
    end
    pfUI.gui:Hide()
  end
end

-- ---------------------------------------------------------------- Blizzard look + stance icon (9 Nov 2026)

do
  local BZ = pfUI.ufBlizz
  local f = pfUI.uf and pfUI.uf.player
  ok(BZ and f, "unitframes-blizz loaded")
  if BZ and f then
    -- the ring piece: right of the portrait as on the target frame, mirrored on the left
    local x, y, w, h, l, r = BZ.Place(BZ.PIECES[1], 1, false)
    ok(x == -33 and y == 44 and w == 107 and h == 100 and l == 149 / 256 and r == 1, "ring piece placed from the portrait's centre")
    x, y, w, h, l, r = BZ.Place(BZ.PIECES[1], 2, true)
    ok(x == -148 and y == 88 and w == 214 and l == 1 and r == 149 / 256, "mirrored and scaled for a portrait on the left")
    local c = pfUI_config.unitframes.player
    local was = { c.portrait, c.o_bz, c.o_stance, c.bartexture, c.o_skin }
    c.portrait, c.o_bz = "left", "1"
    f:UpdateConfig()
    ok(f.bz and f.bz:IsShown() and not f.portrait:IsShown() and f.bz.mirror, "Blizzard portrait on, UpsiUI's square one hidden, art mirrored")
    ok(f.bz.art[1]:IsShown() and not f.bz.art[2]:IsShown(), "the player has the plain ring, no dragon")
    -- an elite target gets the dragon (head and tail pieces too)
    local label = f.label
    f.label, f.octoForceElite = "target", "elite"
    BZ.Update(f)
    ok(f.bz.art[2]:IsShown() and f.bz.art[3]:IsShown() and string.find(f.bz.art[1].texture or "", "Elite", 1, true),
      "elite: the gold dragon")
    f.octoForceElite = "rare"
    BZ.Update(f)
    ok(string.find(f.bz.art[1].texture or "", "Rare", 1, true), "rare: the silver one")
    f.label, f.octoForceElite = label, nil
    -- portrait on the bar: nothing to put a ring round
    c.portrait = "bar"
    f:UpdateConfig()
    ok(not f.bz:IsShown(), "no ring without a side portrait")
    c.o_bz = "0"
    f:UpdateConfig()
    ok(not f.bz:IsShown(), "and off again")
    -- one button for the whole look
    BZ.MakeBlizzard("player")
    ok(c.o_bz == "1" and c.portrait == "left" and string.find(c.bartexture, "UI-StatusBar", 1, true), "Make it look like Blizzard's")
    -- stance icon
    c.o_stance = "1"
    f.octoForceStance = "Interface\\Icons\\Ability_Warrior_DefensiveStance"
    f:UpdateConfig()
    local s = f.octoStance
    ok(s and s:IsShown() and s.icon.texture == f.octoForceStance, "stance icon shows")
    local p = s and s.points and s.points[1]
    ok(p and p[1] == "LEFT" and p[3] == "RIGHT", "at the bar's end away from the portrait")
    f.octoForceStance = nil
    -- from a buff: a druid in bear form
    Mock.units.player = { faction = Mock.faction, buffs = { { "Interface\\Icons\\Ability_Racial_BearForm" } } }
    ok(BZ.StanceBuff("player") == "Interface\\Icons\\Ability_Racial_BearForm", "a form read from the buffs")
    Mock.units.player = { faction = Mock.faction, buffs = { { "Interface\\Icons\\Spell_Holy_DevotionAura" } } }
    local UC = _G.UnitClass
    _G.UnitClass = function() return "Warrior", "WARRIOR" end
    ok(BZ.StanceBuff("player") == nil, "a paladin's aura on someone else is not their stance")
    _G.UnitClass = UC
    Mock.units.player = nil
    -- a warrior's stance from SuperWoW's cast event
    _G.arg1, _G.arg2, _G.arg3, _G.arg4 = "0xF100", "", "CAST", 71
    Mock.Run(BZ.events, "OnEvent", "0xF100")
    ok(BZ.seen["0xF100"] ~= nil, "a stance cast is remembered by GUID")
    _G.arg1, _G.arg2, _G.arg3, _G.arg4 = nil, nil, nil, nil
    -- classic mode (Blizzard's own frames): the icon goes on the game's player frame, a
    -- priest's Shadowform from the buffs
    local oldPF, oldBar, oldBlizz = _G.PlayerFrame, _G.PlayerFrameHealthBar, pfUI_config.blizz.unitframes
    _G.PlayerFrame = CreateFrame("Frame", "OctoTestPlayerFrame", UIParent)
    _G.PlayerFrameHealthBar = CreateFrame("Frame", nil, _G.PlayerFrame)
    _G.PlayerFrameHealthBar:SetHeight(12)
    pfUI_config.blizz.unitframes = "1"
    Mock.units.player = { faction = Mock.faction, buffs = { { "Interface\\Icons\\Spell_Shadow_Shadowform" } } }
    BZ.GameStance()
    local gi = BZ.gameIcons.PlayerFrame
    ok(gi and gi:IsShown() and gi.icon.texture == "Interface\\Icons\\Spell_Shadow_Shadowform",
      "classic mode: Shadowform on Blizzard's player frame")
    pfUI_config.blizz.unitframes = "0"
    BZ.GameStance()
    ok(gi and not gi:IsShown(), "and gone when UpsiUI's frames are back")
    Mock.units.player = nil
    _G.PlayerFrame, _G.PlayerFrameHealthBar, pfUI_config.blizz.unitframes = oldPF, oldBar, oldBlizz
    BZ.gameIcons.PlayerFrame = nil
    c.portrait, c.o_bz, c.o_stance, c.bartexture, c.o_skin = was[1], was[2], was[3], was[4], was[5]
    f:UpdateConfig()
  end
end

-- ---------------------------------------------------------------- unit frame extras (TPerl's ideas)

do
  local X = pfUI.ufExtras
  local f = pfUI.uf and pfUI.uf.player
  ok(X and f and f.octoClass and f.octoFlash and f.octoSkin, "unit frame extras built on the player frame")
  if X and f then
    local c = pfUI_config.unitframes.player
    -- border skin and the shade behind the bars
    c.o_skin, c.o_grad = "gold", "VERTICAL"
    f:UpdateConfig()
    ok(f.octoSkin:IsShown() and f.hp.bar.octoGrad and f.hp.bar.octoGrad:IsShown(), "border skin and bar shade")
    c.o_skin, c.o_grad = "pfui", "none"
    f:UpdateConfig()
    ok(not f.octoSkin:IsShown() and not f.hp.bar.octoGrad:IsShown(), "and off again")
    -- combat flash
    X.Flash(f, false)
    ok(f.octoFlash:IsShown(), "a hit flashes the frame")
    Mock.now = Mock.now + 1
    _G.this = X.watch
    Mock.Run(X.watch, "OnUpdate", .1)
    ok(not f.octoFlash:IsShown(), "the flash fades out")
    -- debuff highlight in the debuff's colour
    c.o_debuffhl, c.o_curable = "both", "0"
    Mock.units.player = { faction = Mock.faction, debuffs = { { "Interface\\Icons\\Spell_Shadow_ShadowWordPain", 1, "Magic" } } }
    X.Update(f)
    ok(f.octoDebuff:IsShown() and f.octoDebuffBg:IsShown(), "a magic debuff colours the border and background")
    Mock.units.player = nil
    X.Update(f)
    ok(not f.octoDebuff:IsShown(), "gone with the debuff")
    c.o_debuffhl = "none"
    -- elite / rare badge, status words
    c.o_elite = "graphic"
    f.octoForceElite = "rare"
    X.Update(f)
    ok(f.octoElite:IsShown() and string.find(f.octoElite.texture or "", "uf%-rare"), "rare badge")
    c.o_elite = "text"
    f.octoForceElite = "worldboss"
    X.Update(f)
    ok(f.octoEliteText:IsShown() and f.octoEliteText:GetText() == "Boss", "boss as a word")
    -- Elite Overlay dragons (19 Nov 2026): gold for elite on the right, grey for rare on the left, gone when off
    c.o_elite, c.o_elitepos = "dragon", "TOPRIGHT"
    f.octoForceElite = "elite"
    X.Update(f)
    ok(f.octoDragon:IsShown() and not f.octoElite:IsShown() and not f.octoEliteText:IsShown()
      and f.octoDragonTop.texture == pfUI_DIR .. "img\\eliteoverlay\\TOP_GOLD_RIGHT"
      and f.octoDragonBottom.texture == pfUI_DIR .. "img\\eliteoverlay\\BOTTOM_GOLD_RIGHT", "elite dragons on the right")
    c.o_elitepos, f.octoForceElite = "TOPLEFT", "rare"
    X.Update(f)
    ok(f.octoDragonTop.texture == pfUI_DIR .. "img\\eliteoverlay\\TOP_GRAY_LEFT", "rare dragons grey on the left")
    local okFiles = true
    for _, n in ipairs({ "TOP_GOLD_LEFT", "TOP_GOLD_RIGHT", "TOP_GRAY_LEFT", "TOP_GRAY_RIGHT", "BOTTOM_GOLD_LEFT",
      "BOTTOM_GOLD_RIGHT", "BOTTOM_GRAY_LEFT", "BOTTOM_GRAY_RIGHT" }) do
      local fh = io.open("img\\eliteoverlay\\" .. n .. ".tga", "rb")
      if fh then fh:close() else okFiles = false end
    end
    ok(okFiles, "all eight dragon pictures are in img\\eliteoverlay")
    c.o_elite, c.o_elitepos = "none", "TOPRIGHT"
    X.Update(f)
    ok(not f.octoDragon:IsShown(), "dragons gone when the badge is off")
    f.octoForceElite, c.o_elite = nil, "none"
    f.octoForceStatus = { nil, "Dead", Mock.now + 3 }
    X.Update(f)
    ok(f.octoStatusText:IsShown() and f.octoStatusText:GetText() == "Dead", "dead mark")
    f.octoForceStatus = nil
    X.Update(f)
    -- class icon
    c.o_classicon = "TOPLEFT"
    f:UpdateConfig()
    ok(f.octoClass:IsShown(), "class icon on a player")
    c.o_classicon = "none"
    -- fading bar: the lost health stays and shrinks away
    c.o_fade = "1"
    f:UpdateConfig()
    -- (the bar's value, as pfUI sets it from the unit)
    f.hp.bar:SetMinMaxValues(0, 100)
    f.hp.bar:SetValue(100)
    X.watch.next, X.watch.fullAt = 0, 0
    Mock.Run(X.watch, "OnUpdate", .1)
    ok(X.watch.next and X.watch.next > Mock.now, "nothing moving: the watcher waits a tenth of a second")
    f.hp.bar:SetValue(40)
    Mock.now = Mock.now + .11
    Mock.Run(X.watch, "OnUpdate", .11)
    ok(X.watch.next and X.watch.next - Mock.now < .04, "a bar fading: 30 times a second again")
    ok(f.octoGhost:IsShown() and f.octoGhostFrac > .4, "the lost health shows a moment (" .. tostring(f.octoGhostFrac) .. ")")
    for i = 1, 40 do
      Mock.now = Mock.now + .05
      Mock.Run(X.watch, "OnUpdate", .05)
    end
    ok(not f.octoGhost:IsShown(), "and fades away")
    Mock.playerHp, c.o_fade = nil, "0"
    f:UpdateConfig()
    -- more bar textures in every texture menu
    local found = 0
    for _, e in ipairs(pfUI.gui.dropdowns.uf_bartexture) do if string.find(e, ":Octo ") then found = found + 1 end end
    ok(found == table.getn(X.BARS), "our bar textures in the texture menus (" .. found .. ")")
  end
end

-- ---------------------------------------------------------------- unit frames section

do
  local UF = pfUI.ufOcto
  local O = pfUI.octoui and pfUI.octoui.Options
  ok(UF and O, "unit frames section loaded")
  if UF and O then
    local sec
    for _, s in ipairs(O.octo) do if s[1] == "Unit Frames" then sec = s end end
    ok(sec and table.getn(sec[2]) == 5, "Unit Frames: five pages (Frames, Click casting, Cast bars, Target range, Power bar) instead of fifteen")
    local old = 0
    for k in pairs(O.legacy) do if string.find(k, "^l:Unit Frames") then old = old + 1 end end
    ok(old == 0, "UpsiUI's own Unit Frames pages are gone from the list")
    pfUI.gui:Show()
    for _, pg in ipairs(sec and sec[2] or {}) do
      local good, err = pcall(function() O:Select("o:" .. pg[1]) end)
      ok(good and O.pages[pg[1]] and O.pages[pg[1]].frame:IsShown(), "page " .. pg[1] .. " builds and shows: " .. tostring(err))
    end
    O:Select("o:ufframes")
    local M = UF.mini
    ok(M and M.sets.player and table.getn(M.sets.player.frames) == 1, "the preview shows the player frame")
    -- (3 Dec 2026) every frame's tab brings its own options either side of the preview
    local cols = UF.sideCols
    ok(UF.Pick and cols and table.getn(cols) == 2, "the unit frame preview has a column each side")
    if UF.Pick and cols then
      local secWas = UF.sec
      for _, u in ipairs(UF.UNITS) do
        local good, err = pcall(UF.Pick, u[1])
        ok(good and UF.cur == u[1] and cols[1].key == u[1] and cols[2].key == u[1]
          and cols[1].bodies[u[1]].c.last and cols[2].bodies[u[1]].c.last,
          "frame " .. u[1] .. ": its options build beside the preview: " .. tostring(err))
      end
      UF.Pick("player")
      if secWas and UF.sec ~= secWas then UF.SetSection(secWas, true) end
    end
    -- (3 Dec 2026) a preview part never takes the mouse from the drag spots over it
    if M and M.sets.player then
      local f = M.sets.player.frames[1]
      local grabbing
      local function Walk(fr)
        for _, k in ipairs({ fr:GetChildren() }) do
          if k.IsMouseEnabled and k:IsMouseEnabled() and not k.octoHotSpot then grabbing = true end
          Walk(k)
        end
      end
      Walk(f)
      ok(not grabbing, "no part of the preview frame takes the mouse")
    end
    -- a text's own colour, over its colour codes
    if M and M.sets.player then
      local pf = M.sets.player.frames[1]
      local pc = pfUI_config.unitframes.player
      pc.o_tc_hpleft, pc.o_tcc_hpleft = "custom", "1,0,0,1"
      local s = pfUI.uf:GetStatusValue(pf, "hpleft")
      ok(not s or s == "" or string.find(s, "^|cffff0000") and not string.find(string.sub(s, 11), "|c", 1, true), "one colour on a text (" .. tostring(s) .. ")")
      pc.o_tc_hpleft = ""
      UF.Open("hpright")
      ok(UF.text == "hpright", "clicking the right health text opens its own tab")
      UF.text = "hpleft"
      -- (19 Nov 2026) switched-off parts show faded in the preview, ready to click; on = full
      local oe, ori = pc.o_elite, pc.raidicon
      pc.o_elite, pc.raidicon = "none", "0"
      M.Refresh()
      ok(pf.octoElite:IsShown() and pf.octoElite.octoGhost and pf.octoElite:GetAlpha() < .5
        and pf.raidIcon:IsShown() and pf.raidIcon.octoGhost, "switched-off elite badge and raid mark show faded")
      ok(UF.GO.elite == "Painted art", "a click on the faded badge opens the painted art")
      UF.Open("elite")
      ok(UF.sec == "art" and pfUI.artManager.tab == "crest", "...on its crests")
      pc.o_elite, pc.raidicon = "dragon", "1"
      M.Refresh()
      ok(pf.octoDragon:IsShown() and not pf.octoElite.octoGhost and not pf.raidIcon.octoGhost and pf.raidIcon:GetAlpha() == 1,
        "switched on: dragons on the preview, nothing faded")
      -- (19 Nov 2026) the elite art card: a tile for every dragon and crest; a click sets this frame's own
      local od, oc = pc.o_dragon, pc.o_crest
      UF.SetSection("art")
      local AM, cells = pfUI.artManager, {}
      local nd, ncr = 0, 0
      for _, tab in ipairs({ "crest", "dragon", "border" }) do
        AM.tab = tab
        AM.Refresh()
        for k, b in pairs(AM.tiles[tab] or {}) do
          if tab == "dragon" then
            cells["dragon:" .. k] = b
            if k ~= "" then nd = nd + 1 end
          elseif tab == "crest" then
            cells[k] = b
            if string.find(k, "^crest:") then ncr = ncr + 1 end
          end
        end
      end
      ok(cells.none and cells.text and nd == 1 + 8 * (1 + table.getn(pfUI.ufExtras.DRAGONCOLOURS)) and cells["dragon:skullking:jade"] and cells["dragon:bonewyrm:boss"] and cells["dragon:lionguard:rare"] and ncr == table.getn(pfUI.art.ELITE) + 1,
        "elite art card: off, word, 4 dragons and every crest (" .. nd .. " / " .. ncr .. ")")
      local function Click(b) _G.this = b b:GetScript("OnClick")() end
      if cells["dragon:wyrmcoil"] then Click(cells["dragon:wyrmcoil"]) end
      pc.o_elitepos = "TOPRIGHT"
      M.Refresh()
      ok(pc.o_elite == "dragon" and pc.o_dragon == "wyrmcoil" and pf.octoDragonSide:IsShown() and not pf.octoDragonTop:IsShown()
        and string.find(pf.octoDragonSide.texture or "", "dragons\\wyrmcoil-", 1, true), "painted dragon tile: flush on the frame")
      -- (6 Dec 2026) every painted dragon in every colour exists; old picks fall back to a painted one
      local allDr = true
      for _, d in ipairs(pfUI.artDragons or {}) do
        for _, t in ipairs({ "elite", "rare", "rareelite", "boss" }) do
          local fh = io.open("img\\dragons\\" .. d[1] .. "-" .. t .. ".tga", "rb")
          if fh then fh:close() else allDr = false end
        end
      end
      ok(table.getn(pfUI.artDragons or {}) == 8 and allDr, "32 painted dragon and corner pictures")
      ok(pfUI.ufExtras.DragonStyle("golddragon").key == "wyrmcoil", "an old dragon pick shows the first painted one")
      -- (6 Dec 2026) painted frame borders: every picture exists, the opening fits the frame, a tile sets it
      local XB = pfUI.ufExtras
      local allB = table.getn(pfUI.artBorders or {}) == 28
      for _, d in ipairs(pfUI.artBorders or {}) do
        local fh = io.open("img\\borders\\" .. d[1] .. ".tga", "rb")
        if fh then fh:close() else allB = false end
      end
      ok(allB, "28 painted frame border pictures")
      local fitOk = true
      for _, s in ipairs(XB.BORDERS) do
        for _, size in ipairs({ { 197, 36 }, { 120, 30 }, { 300, 50 } }) do
          local sl, bh = XB.BorderSlices(s, size[1], size[2])
          local x0 = sl[1][1] + s.il * (sl[1][2] / math.max(.0001, s.s1))
          local w = 0
          for _, p in ipairs(sl) do w = w + p[2] end
          -- the opening's left edge on the frame's left, its height the frame's
          if math.abs(bh * (s.ib - s.it) - size[2]) > .01 or math.abs(x0) > .5 then fitOk = false end
        end
      end
      ok(fitOk, "every border's opening is the frame's size")
      local bc = AM.tiles.border or {}
      ok(bc[""] and bc.phoenix and bc.railgold, "frame border card: off + every border")
      if bc.phoenix then Click(bc.phoenix) end
      M.Refresh()
      ok(pc.o_border == "phoenix" and pf.octoBorder:IsShown() and string.find(pf.octoBorderPart[1].texture or "", "borders\\phoenix", 1, true),
        "a border tile puts the border on the frame")
      if bc[""] then Click(bc[""]) end
      M.Refresh()
      ok(pc.o_border == "" and not pf.octoBorder:IsShown(), "and off takes it away")
      local gi
      -- (6 Dec 2026) the painted crests replaced the game-icons ones
      if cells["crest:arachnid_widow"] then gi = "crest:arachnid_widow" Click(cells[gi]) end
      M.Refresh()
      ok(gi and pc.o_elite == "graphic" and pc.o_crest == string.sub(gi, 7) and string.find(pf.octoElite.texture or "", "crests\\", 1, true),
        "a crest tile gives this frame its own crest")
      pc.o_elite, pc.raidicon, pc.o_dragon, pc.o_crest = oe, ori, od, oc
      M.Refresh()
    end
    -- (8 Nov 2026, Bread) health and power texts their own sizes; "0" / "" = the shared size
    do
      local TS = pfUI.uf.TextSize
      ok(TS({}, "hpleft", 12) == 12 and TS({ txthpsize = "0", txthpleftsize = "" }, "hpleft", 12) == 12, "text size: nothing set = the shared size")
      ok(TS({ txthpsize = "16" }, "hpright", 12) == 16 and TS({ txthpsize = "16" }, "powerright", 12) == 12, "text size: the health bar's size leaves the power texts alone")
      ok(TS({ txtpowersize = "9", txtpowercentersize = "14" }, "powercenter", 12) == 14 and TS({ txtpowersize = "9" }, "powerleft", 12) == 9,
        "text size: a text's own size beats its bar's")
      local pc = pfUI_config.unitframes.player
      ok(pc.txthpsize == "0" and pc.txtpowersize == "0" and pc.txthpleftsize == "0" and pc.txtpowerrightsize == "0", "text size defaults are 0 (today's look)")
      local real = pfUI.uf.player
      if real and real.hpLeftText and real.UpdateConfig then
        local base = tonumber(pfUI_config.global.font_unit_size)
        pc.txthpsize, pc.txtpowersize, pc.txtpowerleftsize = "18", "8", "10"
        UF.cur = "player"
        UF.Apply("player")
        local _, hs = real.hpLeftText:GetFont()
        local _, ps = real.powerRightText:GetFont()
        local _, pl = real.powerLeftText:GetFont()
        ok(tonumber(hs) == 18 and tonumber(ps) == 8 and tonumber(pl) == 10, "player frame: health 18, power 8, power left 10 (" .. tostring(hs) .. " " .. tostring(ps) .. " " .. tostring(pl) .. ")")
        local pv = M and M.sets.player and M.sets.player.frames[1]
        if pv and pv.hpRightText then
          local _, vs = pv.hpRightText:GetFont()
          ok(tonumber(vs) == 18, "the preview follows the health text size (" .. tostring(vs) .. ")")
        end
        pc.txthpsize, pc.txtpowersize, pc.txtpowerleftsize = "0", "0", "0"
        UF.Apply("player")
        local _, back = real.hpLeftText:GetFont()
        ok(tonumber(back) == base or pc.customfont == "1", "back to the shared size (" .. tostring(back) .. ")")
      end
      ok(UF.SIZE.hpleft and UF.SIZE.powerright and UF.SIZE.powerright[1] == "txtpowerrightsize", "Shift + wheel on a text changes its own size")
    end
    if M and M.sets.player then
      local f = M.sets.player.frames[1]
      ok(f.octoPreview and f.label == "player" and f:GetParent() == M.sets.player, "a real UpsiUI frame, on your character, inside the box")
      ok(f:GetFrameStrata() == "FULLSCREEN" and f.hp:GetFrameStrata() == "FULLSCREEN", "drawn above the options window")
      ok(f:GetScript("OnClick") == nil and f:GetScript("OnUpdate") == nil, "the preview frame does nothing on its own")
      -- every part has a spot, and every spot opens its own card
      local kinds = {}
      for _, h in ipairs(M.sets.player.hots) do kinds[h.what] = true end
      local missing = {}
      for what in pairs(UF.GO) do
        if not kinds[what] then table.insert(missing, "no spot: " .. what) end
        if not pfUI.plates.OpenSection("ufframes", UF.GO[what]) then table.insert(missing, "no card: " .. UF.GO[what]) end
      end
      ok(table.getn(missing) == 0, "every part of the frame opens its own card (" .. table.concat(missing, ", ") .. ")")
      -- the cast bar under the frame opens the Cast bars page on its tab
      local cbh
      for _, h in ipairs(M.sets.player.hots) do if h.what == "castbar" then cbh = h end end
      ok(cbh and M.sets.player.castbar, "the player frame's preview has its cast bar")
      local pcb = M.sets.player.castbar
      M.CastTick(3000 + 1)
      local v1 = pcb.val or (pcb.GetValue and pcb:GetValue())
      M.CastTick(3000 + 1.05)
      local v2 = pcb.val or (pcb.GetValue and pcb:GetValue())
      ok(v1 and v2 and v2 > v1 and v2 - v1 < 5, "the sample cast fills in small steps (" .. tostring(v1) .. " -> " .. tostring(v2) .. ")")
      if cbh then
        _G.this = cbh
        Mock.Run(cbh, "OnClick", "LeftButton")
        ok(O.current == "o:ufcastbar" and pfUI.castbarOcto.cur == "player", "clicking it opens Cast bars on Player")
        O:Select("o:ufframes")
      end
      -- sample buffs and marks so they can be clicked
      local b1 = f.buffs and f.buffs[1]
      ok(b1 and b1:IsShown(), "sample buffs on the preview")
      ok(f.raidIcon:IsShown(), "sample raid mark on the preview")
      -- a setting changes the preview (and the real frame)
      local C = pfUI_config
      local h0 = C.unitframes.player.height
      C.unitframes.player.height = "30"
      UF.Apply("player")
      ok(math.abs(f.hp:GetHeight() - pfUI.api.Px(30)) < .001, "a new height reaches the preview frame")
      C.unitframes.player.height = h0
      UF.Apply("player")
      -- Shift + wheel over the health bar: taller
      local hot
      for _, h in ipairs(M.sets.player.hots) do if h.what == "hp" then hot = h end end
      Mock.shift = true
      _G.this, _G.arg1 = hot, 1
      Mock.Run(hot, "OnMouseWheel", 1)
      Mock.shift = nil
      ok(C.unitframes.player.height == tostring(tonumber(h0) + 1), "Shift + wheel on the health bar makes it taller")
      C.unitframes.player.height = h0
      UF.Apply("player")
    end
    -- tabs: the raid tab shows one raid frame (user, 3 Dec 2026: one preview at a time)
    UF.cur = "raid"
    M.Refresh()
    ok(M.sets.raid and table.getn(M.sets.raid.frames) == 1 and M.sets.raid:IsShown() and not M.sets.player:IsShown(),
      "the Raid tab shows one raid frame instead (one preview at a time)")
    -- (6 Dec 2026, user: "FOCUS IS STILL DROPPING AFTER MY FIRST ONE") the built-in macros' /focus wrapper must never
    -- wipe the focus frame's unit (pfUI's ClassicAPI / GUID focus sets no unitname)
    do
      local fh = io.open("scrm\\Core.lua", "rb")
      local src = fh and fh:read("*a") or ""
      if fh then fh:close() end
      ok(src ~= "" and not string.find(src, "pfUI.uf.focus.label = nil", 1, true)
        and string.find(src, "if found_label then pfUI.uf.focus.label = found_label end", 1, true),
        "the macros' /focus wrapper leaves UpsiUI's own focus alone")
    end
    -- (6 Dec 2026, user: "dragon size should be individual on each frame") each frame's own dragon size
    do
      local rf = M.sets.raid and M.sets.raid.frames[1]
      if rf and rf.octoDragonSide then
        local rc = rf.config
        local was = { rc.o_elite, rc.o_dragon, rc.o_dragonsize, pfUI_config.unitframes.player.o_dragonsize }
        rc.o_elite, rc.o_dragon = "dragon", "wyrmcoil"
        rf.octoForceElite = "elite"
        pfUI_config.unitframes.player.o_dragonsize = "2"
        rc.o_dragonsize = "1"
        pfUI.ufExtras.Update(rf)
        local h1 = rf.octoDragonSide:GetHeight()
        rc.o_dragonsize = ".5"
        pfUI.ufExtras.Update(rf)
        local h2 = rf.octoDragonSide:GetHeight()
        ok(rc == pfUI_config.unitframes.raid and h2 < h1 * .6, "the raid frame's dragon takes the raid frame's own size ("
          .. tostring(h1) .. " / " .. tostring(h2) .. ")")
        -- and a crest (or the faded switched-off one) by the same slider
        rc.o_elite, rc.o_dragonsize = "graphic", "1"
        pfUI.ufExtras.Update(rf)
        local c1 = rf.octoElite:GetWidth()
        rc.o_dragonsize = "2"
        pfUI.ufExtras.Update(rf)
        ok(rf.octoElite:GetWidth() > c1 * 1.9, "the crest takes the frame's own badge size too")
        rf.octoForceElite = nil
        rc.o_elite, rc.o_dragon, rc.o_dragonsize, pfUI_config.unitframes.player.o_dragonsize = was[1], was[2], was[3], was[4]
        pfUI.ufExtras.Update(rf)
      else
        ok(false, "raid preview frame has dragons")
      end
    end
    -- view controls: Alt + wheel zooms, dragging empty space moves the view,
    -- double-click fits it again
    UF.cur = "player"
    M.FitView()
    M.Refresh()
    local z0 = M.zoom
    Mock.alt = true
    _G.arg1 = 1
    Mock.Run(M.pan, "OnMouseWheel", 1)
    Mock.alt = nil
    ok(M.manual and M.zoom > z0, "Alt + wheel zooms in (" .. z0 .. " -> " .. M.zoom .. ")")
    local dx0 = M.dx
    Mock.cx, Mock.cy = 100, 100
    _G.arg1 = "LeftButton"
    Mock.Run(M.pan, "OnMouseDown", "LeftButton")
    Mock.cx = 160
    Mock.Run(M.pan, "OnUpdate", .05)
    Mock.Run(M.pan, "OnMouseUp", "LeftButton")
    ok(M.dx ~= dx0, "dragging empty space moves the view")
    Mock.Run(M.pan, "OnDoubleClick", "LeftButton")
    ok(not M.manual, "a double-click fits the view again")
    -- (in another language: this far, then tests\inlanguage.lua - the rest reads English labels)
    dofile(DIR .. "/tests/startsafe.lua")(ok)
    if os.getenv("PFUI_LANG") then
      assert(loadfile("tests/inlanguage.lua"))(ok)
      print(string.format("%s: %d checks, %d failed", os.getenv("PFUI_LANG"), checks, fails))
      os.exit(fails > 0 and 1 or 0)
    end
    -- a part with a place of its own can be dragged; right-click puts it back
    local raidHot
    for _, h in ipairs(M.sets.player.hots) do if h.drag == UF.DRAG.raidIcon then raidHot = h end end
    ok(raidHot, "the raid mark can be dragged")
    if raidHot then
      local pc = pfUI_config.unitframes.player
      local x0 = pc.raidiconoffx
      -- (3 Dec 2026) dragged out of the preview box: nothing moves
      Mock.cx, Mock.cy = 150, 650
      _G.this, _G.arg1 = raidHot, "LeftButton"
      Mock.Run(raidHot, "OnMouseDown", "LeftButton")
      Mock.cx, Mock.cy = 150, 100
      Mock.Run(raidHot, "OnUpdate", .05)
      Mock.Run(raidHot, "OnMouseUp", "LeftButton")
      ok(pc.raidiconoffx == x0, "a part dragged out of the preview box stays (" .. tostring(pc.raidiconoffx) .. ")")
      Mock.cx, Mock.cy = 110, 650
      _G.this, _G.arg1 = raidHot, "LeftButton"
      Mock.Run(raidHot, "OnMouseDown", "LeftButton")
      Mock.cx = 150
      Mock.Run(raidHot, "OnUpdate", .05)
      Mock.Run(raidHot, "OnMouseUp", "LeftButton")
      ok(pc.raidiconoffx ~= x0, "dragging the raid mark moves it (" .. tostring(x0) .. " -> " .. tostring(pc.raidiconoffx) .. ")")
      Mock.Run(raidHot, "OnClick", "LeftButton")
      ok(O.current == "o:ufframes", "the drag was not taken as a click")
      _G.arg1 = "RightButton"
      Mock.Run(raidHot, "OnClick", "RightButton")
      Mock.PutBack()
      ok(pc.raidiconoffx == "0" and pc.raidiconoffy == "20", "right-click puts it back")
    end
    -- buffs drag freely (their corner is a setting on the card);
    -- right-click puts them back
    local buffHot
    for _, h in ipairs(M.sets.player.hots) do if h.what == "buffs" and h.drag and not h.drag.pick then buffHot = h end end
    ok(buffHot, "the buffs can be dragged")
    if buffHot then
      local pc = pfUI_config.unitframes.player
      pc.o_buffx, pc.o_buffy = "0", "0"
      -- (3 Dec 2026: drags count only inside the preview box - the mock's box is x 100-300, y 600-700)
      Mock.cx, Mock.cy = 150, 670
      _G.this, _G.arg1 = buffHot, "LeftButton"
      Mock.Run(buffHot, "OnMouseDown", "LeftButton")
      Mock.cx, Mock.cy = 190, 650
      Mock.Run(buffHot, "OnUpdate", .05)
      Mock.Run(buffHot, "OnMouseUp", "LeftButton")
      ok(tonumber(pc.o_buffx) > 0 and tonumber(pc.o_buffy) < 0, "dragging moves the buffs (" .. tostring(pc.o_buffx) .. ", " .. tostring(pc.o_buffy) .. ")")
      _G.arg1 = "RightButton"
      Mock.Run(buffHot, "OnClick", "RightButton")
      do
        -- the menu holds the part's own settings, and they work
        local W, seen = pfUI.octoui.W, {}
        for _, r in ipairs(W.tree.rows) do if r.d then seen[r.d.label] = r end end
        ok(seen["Size"] and seen["How many"] and seen["Per row"] and seen["Where"], "right-click on the buffs: their settings in a menu")
        local b0 = tonumber(pc.buffsize)
        Mock.Run(seen["Size"].plus, "OnClick", "LeftButton")
        ok(tonumber(pc.buffsize) == b0 + 1, "+ in the menu makes them bigger (" .. tostring(b0) .. " > " .. tostring(pc.buffsize) .. ")")
        Mock.Run(seen["Size"].minus, "OnClick", "LeftButton")
        ok(tonumber(pc.buffsize) == b0, "- makes them smaller again")
        ok(O.current == "o:ufframes" and not W.rightMenu, "the page stays where it is")
        ok(W.tree:IsShown() and seen["Where"].d.sub and table.getn(seen["Where"].d.sub()) > 2, "a choice opens its list")
      end
      Mock.PutBack()
      ok(pc.o_buffx == "0" and pc.o_buffy == "0", "right-click puts them back")
    end
    ok(UF.PLACES.portrait.pick(.1, .5) == "left" and UF.PLACES.portrait.pick(.9, .5) == "right" and UF.PLACES.portrait.pick(.5, .5) == "bar",
      "the portrait goes left, right or on the bar by where it is dropped")
    Mock.cx, Mock.cy = nil, nil
    -- the preview shows part health, so textures and shades can be seen
    local rf = M.sets.raid.frames[1]
    local function Frac(bar) return (bar.val - (bar.min or 0)) / (bar.max - (bar.min or 0)) end
    ok(Frac(rf.hp.bar) < 1 and math.abs(Frac(rf.power.bar) - .6) < .01, "the preview's bars are part full (" .. tostring(Frac(rf.hp.bar)) .. ")")
    -- a refresh keeps the bar's scale (no jump) and its value in the same phase
    local max0, val0 = rf.hp.bar.max, rf.hp.bar.val
    M.Refresh()
    ok(rf.hp.bar.max == max0 and rf.hp.bar.val == val0, "refreshing does not make the bars jump")
    -- the shared settings sit on the Frames page, the font under the preview
    local fp = O.pages.ufframes
    local titles = {}
    for i, card in ipairs(fp and fp.cards or {}) do titles[i] = card.title end
    ok(titles[1] == "All frames: text", "the font card comes first, under the preview (" .. tostring(titles[1]) .. ")")
    local hasBottom
    for _, t in ipairs(titles) do if t == "All frames: colours" then hasBottom = true end end
    ok(hasBottom, "the other shared cards are on the Frames page too")
    -- the font changes the frames at once
    local was = pfUI_config.global.font_unit
    pfUI_config.global.font_unit = pfUI_DIR .. "fonts\\Myriad-Pro.ttf"
    UF.FontNow()
    ok(pfUI.font_unit == pfUI.media[pfUI_config.global.font_unit], "a new unit frame font applies without a reload")
    pfUI_config.global.font_unit = was
    UF.FontNow()
    UF.cur = "player"
    M.Refresh()
    -- the cast bar page: an animated sample, every part opens its card
    local CB = pfUI.castbarOcto
    O:Select("o:ufcastbar")
    ok(CB and CB.mini and CB.mini.cb, "the cast bar page has its preview")
    if CB and CB.mini then
      local cb = CB.mini.cb
      -- (8 Nov 2026, "STILL DARK") the dark backdrops draw nothing themselves: their look is textures on the
      -- parent, under the bar and the icon whatever the levels
      for _, part in ipairs({ cb.bar, cb.icon }) do
        local u = part.octoUnder
        ok(u and part.backdrop:GetAlpha() == 0 and table.getn(u.parts) == 5, "cast bar preview: the backdrop is drawn under its part, on the parent")
      end
      local sc = pfUI_config.castbar.player
      sc.showicon, sc.showlag = "1", "1"
      CB.mini.Refresh()
      Mock.now = 1000 * 4 * 4 + 1   -- the first sample (a cast), 1 s in
      CB.mini.Animate(Mock.now)
      ok(cb.bar:GetValue() > 0 and cb.bar:GetValue() < 2.5 and string.find(cb.bar.left:GetText() or "", "Frostbolt"), "it casts, filling")
      ok(string.find(cb.bar.right:GetText() or "", " / "), "with the timer")
      ok(cb.icon:IsShown() and cb.bar.lag:IsShown(), "icon and lag as set")
      Mock.now = 1000 * 4 * 4 + 4 + 1   -- the second (a channel), 1 s in
      CB.mini.Animate(Mock.now)
      ok(cb.bar:GetValue() > 1.5 and string.find(cb.bar.left:GetText() or "", "Arcane Missiles"), "then channels, emptying")
      local missing = {}
      for what, title in pairs(CB.GO) do
        if not CB.mini.hots[what] then table.insert(missing, "no spot: " .. what) end
        if not pfUI.plates.OpenSection("ufcastbar", title) then table.insert(missing, "no card: " .. title) end
      end
      ok(table.getn(missing) == 0, "every part of the cast bar opens its own card (" .. table.concat(missing, ", ") .. ")")
      -- Shift + wheel on the bar: taller
      local h0 = sc.height
      Mock.shift = true
      _G.this, _G.arg1 = CB.mini.hots.bar, 1
      Mock.Run(CB.mini.hots.bar, "OnMouseWheel", 1)
      Mock.shift = nil
      ok(tonumber(sc.height) and tonumber(sc.height) > 0, "Shift + wheel sets a height (" .. tostring(sc.height) .. ")")
      sc.height, sc.showicon, sc.showlag = h0, "0", "0"
      -- the spell name can be dragged; right-click puts it back
      local nh = CB.mini.hots.name
      local lx0 = sc.txtleftoffx
      Mock.cx, Mock.cy = 100, 100
      _G.this, _G.arg1 = nh, "LeftButton"
      Mock.Run(nh, "OnMouseDown", "LeftButton")
      Mock.cx = 130
      Mock.Run(nh, "OnUpdate", .05)
      Mock.Run(nh, "OnMouseUp", "LeftButton")
      ok(sc.txtleftoffx ~= lx0, "dragging the spell name moves it (" .. tostring(sc.txtleftoffx) .. ")")
      _G.arg1 = "RightButton"
      Mock.Run(nh, "OnClick", "RightButton")
      Mock.PutBack()
      ok(sc.txtleftoffx == "0" and sc.txtleftoffy == "0", "right-click puts the name back")
      Mock.cx, Mock.cy = nil, nil
      -- tabs
      O.tabs.ufcastbar("target")
      ok(CB.cur == "target", "a cast bar's box opens its tab")
      CB.cur = "player"
    end
    pfUI.gui:Hide()
  end
end

-- ---------------------------------------------------------------- combat text preview

do
  local CT = pfUI.sctB and pfUI.sctB.SCT
  ok(CT and CT.Mini, "combat text preview loaded")
  if CT and CT.Mini then
    local box = CreateFrame("Frame", nil, UIParent)
    box:SetWidth(640)
    box:SetHeight(300)
    local picked
    local good, M = pcall(CT.Mini, box, function(k) picked = k end)
    ok(good and M and M.rects.inc and M.rects.note, "the mini screen has every area: " .. tostring(good and "" or M))
    -- (22 Dec 2026, user: "unique to their page") Over plates and Looks and letters have their own
    for _, mode in ipairs({ "plate", "letters" }) do
      local g2, M2 = pcall(CT.Mini, box, nil, mode)
      ok(g2 and M2 and not next(M2.rects) and table.getn(M2.spots) == (mode == "plate" and 1 or 4), "the " .. mode .. " preview builds: " .. tostring(g2 and "" or M2))
      if g2 and M2 then
        local top = 0
        for i = 1, 30 do Mock.now = Mock.now + .1 Mock.Run(M2.scr, "OnUpdate", .1) top = math.max(top, table.getn(M2.live)) end
        ok(top > 0, "  its sample texts move (" .. top .. " at once)")
        M2.scr:Hide()
      end
    end
    if good and M then
      -- texts spawn and move
      for i = 1, 20 do
        Mock.now = Mock.now + .1
        Mock.Run(M.scr, "OnUpdate", .1)
      end
      ok(table.getn(M.live) > 0, "sample texts move in the areas (" .. table.getn(M.live) .. ")")
      local r = M.rects.out
      local A = pfUI.sctB.db.sct.areas.out
      -- click: its options
      Mock.Run(r, "OnClick", "LeftButton")
      ok(picked == "out", "a click on an area opens its options")
      -- drag: the real area moves
      local x0 = A.x
      Mock.cx, Mock.cy = 0, 0
      Mock.Run(r, "OnMouseDown", "LeftButton")
      Mock.cx, Mock.cy = 30, 0
      Mock.Run(r, "OnUpdate", .1)
      Mock.Run(r, "OnMouseUp")
      Mock.Run(r, "OnClick", "LeftButton")
      ok(A.x > x0, "dragging an area moves it (" .. x0 .. " -> " .. A.x .. ")")
      -- (22 Dec 2026) right-click: a menu - its messages, movement, size, back in its place
      local W = pfUI.octoui.W
      Mock.Run(r, "OnClick", "RightButton")
      local function Row(panel, what)
        for _, q in ipairs(panel.rows) do if q.d and q:IsShown() and string.find(q.d.label or "", what, 1, true) then return q end end
      end
      ok(W.tree and W.tree:IsShown() and Row(W.tree, "Your damage") and Row(W.tree, "Movement"), "right-click: the area's menu")
      Mock.Run(Row(W.tree, "Put it back"), "OnClick", "LeftButton")
      ok(A.x == pfUI.sctB.DEFAULTS.sct.areas.out.x, "it puts the area back")
      local ev = pfUI.sctB.db.sct.events
      local wasArea = ev.killBlow.area
      Mock.Run(Row(W.tree, "Your damage"), "OnEnter")
      ok(W.tree.sub:IsShown() and Row(W.tree.sub, "Killing blows"), "a kind of message opens its messages beside it")
      Mock.Run(Row(W.tree.sub, "Killing blows"), "OnClick", "LeftButton")
      ok(ev.killBlow.area == "out" and Row(W.tree.sub, "Killing blows").d.on and W.tree:IsShown(), "a click sends it here, ticked, the menu stays")
      Mock.Run(Row(W.tree.sub, "Killing blows"), "OnClick", "LeftButton")
      ok(not ev.killBlow.on and not Row(W.tree.sub, "Killing blows").d.on, "a second click switches it off")
      ev.killBlow.on, ev.killBlow.area = true, "note"
      -- (22 Dec 2026) as in game: the mouse goes down over the line first (ClassicAPI's GLOBAL_MOUSE_DOWN closes menus the
      -- mouse is not in), and the click only arrives when the line is still there
      do
        local env = pfUI.env
        local kg, ke, over = rawget(_G, "MouseIsOver"), rawget(env, "MouseIsOver"), nil
        local function Over(f) local x = over while x do if x == f then return true end x = x._parent end return false end
        _G.MouseIsOver = Over
        rawset(env, "MouseIsOver", Over)
        local function Click(f)
          over = f
          Mock.Fire("GLOBAL_MOUSE_DOWN", "LeftButton")
          if f:IsVisible() then Mock.Run(f, "OnClick", "LeftButton") return true end
          return false
        end
        ok(Click(Row(W.tree.sub, "Killing blows")) and ev.killBlow.area == "out" and W.tree:IsShown(), "a real click in the list beside the menu: done, the menu stays")
        ok(Click(Row(W.tree.sub, "Killing blows")) and not ev.killBlow.on and W.tree:IsShown(), "a real click again: off")
        ev.killBlow.on, ev.killBlow.area = true, "note"
        ok(Click(Row(W.tree, "Show this area")) and not A.enabled and W.tree:IsShown(), "a real click in the menu itself")
        A.enabled = true
        -- every line that opens a list: each line and each - / + in it takes its click
        local lists, bad = 0, nil
        for i = 1, table.getn(W.tree.rows) do
          local q = W.tree.rows[i]
          if q:IsShown() and q.d and q.d.sub then
            Mock.Run(q, "OnEnter")
            lists = lists + 1
            for _, s in ipairs(W.tree.sub.rows) do
              if s:IsShown() and s.d and (s.d.fn or s.d.step) then
                over = s.d.step and s.plus or s
                Mock.Fire("GLOBAL_MOUSE_DOWN", "LeftButton")
                if not over:IsVisible() then bad = q.d.label .. " > " .. s.d.label end
              end
            end
          end
        end
        ok(lists >= 9 and not bad, "every list beside the menu stays under the mouse (" .. lists .. " lists" .. (bad and ", not: " .. bad or "") .. ")")
        -- the menus made from a page's own settings
        W.PartMenu("ctareas")
        local opened
        for _, q in ipairs(W.tree.rows) do if not opened and q:IsShown() and q.d and q.d.sub then Mock.Run(q, "OnEnter") opened = W.tree.sub.rows[1] end end
        over = opened
        Mock.Fire("GLOBAL_MOUSE_DOWN", "LeftButton")
        ok(opened and opened:IsVisible(), "a page's menu: its lists stay too")
        over = UIParent
        Mock.Fire("GLOBAL_MOUSE_DOWN", "LeftButton")
        ok(not W.tree:IsShown(), "a click outside closes it")
        _G.MouseIsOver = kg
        rawset(env, "MouseIsOver", ke)
      end
      ev.killBlow.area = wasArea
      -- (22 Dec 2026, user: "could we also get the glow and crit and colour behaviour in this menu")
      local mel = ev.outMelee.area
      ev.outMelee.area = "out"
      Mock.Run(r, "OnClick", "RightButton")
      Mock.Run(Row(W.tree, "Crits"), "OnEnter")
      local cs = A.critScale
      Mock.Run(Row(W.tree.sub, "Crit size").plus, "OnClick", "LeftButton")
      ok(A.critScale > cs and Row(W.tree.sub, "Entrance") and Row(W.tree.sub, "Crit movement"), "Crits: size, entrance and movement in the menu")
      A.critScale = cs
      Mock.Run(Row(W.tree, "Glow"), "OnEnter")
      Mock.Run(Row(W.tree.sub, "Every message"), "OnClick", "LeftButton")
      ok(A.glow == "all" and Row(W.tree.sub, "Every message").d.on and Row(W.tree.sub, "Glow size").d.step, "Glow: picked and ticked, its size under it")
      for i = 1, 20 do Mock.now = Mock.now + .1 Mock.Run(M.scr, "OnUpdate", .1) end
      local lit
      for _, o in ipairs(M.live) do if o.key == "out" and o.shines then lit = true end end
      ok(lit, "the preview shows the glow")
      Mock.Run(Row(W.tree.sub, "Same as all"), "OnClick", "LeftButton")
      ok(A.glow == nil, "Same as all: back to the common setting")
      Mock.Run(Row(W.tree, "Colours"), "OnEnter")
      ok(Row(W.tree.sub, "A colour of their own") and Row(W.tree.sub, "MESSAGES HERE"), "Colours: the crits' and the messages'")
      local dot = Row(W.tree.sub, "\226\150\160")
      Mock.Run(Row(W.tree.sub, "The message's colour"), "OnClick", "LeftButton")
      ok(A.critTint == "msg", "crits in their message's colour")
      A.critTint = nil
      local line
      for _, q in ipairs(W.tree.sub.rows) do
        if q:IsShown() and q.d and q.d.tip and string.find(q.d.tip, "pick its colour", 1, true) and not line then line = q end
      end
      ok(dot and line, "a coloured line for each message here")
      -- (the client's picker: holds a colour)
      ColorPickerFrame.SetColorRGB = function(f, r, g, b) f.pr, f.pg, f.pb = r, g, b end
      ColorPickerFrame.GetColorRGB = function(f) return f.pr or 1, f.pg or 1, f.pb or 1 end
      Mock.Run(line, "OnClick", "LeftButton")
      ok(ColorPickerFrame.func and not W.tree:IsShown(), "a click opens the colour picker")
      if ColorPickerFrame.cancelFunc then ColorPickerFrame.cancelFunc() end
      Mock.Run(M.plate, "OnClick", "RightButton")
      ok(Row(W.tree, "Crits") and Row(W.tree, "Glow") and Row(W.tree, "Colours"), "the nameplate's menu has them too")
      ev.outMelee.area = mel
      W.tree:Hide()
      -- right-click on the empty screen: an area of your own
      Mock.Run(M.scr, "OnMouseUp", "RightButton")
      Mock.Run(Row(W.tree, "New area here"), "OnClick", "LeftButton")
      local own = pfUI.sctB.db.sct.own[1]
      ok(own and M.rects[own] and M.rects[own]:IsShown() and picked == own and not W.tree:IsShown(), "New area here: made, shown and picked")
      Mock.Run(M.rects[own], "OnClick", "RightButton")
      Mock.Run(Row(W.tree, "Remove this area"), "OnClick", "LeftButton")
      ok(table.getn(pfUI.sctB.db.sct.own) == 0 and not M.rects[own]:IsShown(), "Remove this area: gone")
      -- Shift + wheel: text size
      local s0 = A.size
      Mock.shift = true
      Mock.Run(r, "OnMouseWheel", 1)
      Mock.shift = nil
      ok(A.size == s0 + 1, "Shift + wheel: bigger text")
      A.size = s0
      Mock.cx, Mock.cy = nil, nil
      -- one-click looks for all combat text, the picked one known
      local db = pfUI.sctB.db.sct
      if CT.ApplyLook then
        for _, l in ipairs(CT.LOOKS) do
          CT.ApplyLook(l[1])
          ok(CT.CurrentLook() == l[1], "combat text look " .. l[1] .. " applies and is lit")
        end
        CT.ApplyLook("msbt")
        ok(db.areas.inc.anim == "parabola" and db.plates.crit == "pow" and db.areas.note.anim == "static", "MSBT: arcs, pow crits, notes stand still")
        db.areas.out.anim = "spiral"
        ok(CT.CurrentLook() == nil, "a change = your own mix")
        CT.ApplyLook("octo")
      end
      -- the new settings have their defaults
      ok(db.scale == 1 and db.fade == .25 and db.maxLive == 90, "text size, fade and most on screen defaults")
    end
  end
end

-- ---------------------------------------------------------------- nameplates (Plater)

do
  local P, NP = pfUI.plates, pfUI.nameplates
  local S = pfUI_config.plates
  ok(P and NP and S, "Plater-style nameplates loaded")
  if P and NP and S then
    -- the first load gave Plater's look once; the presets switch looks
    ok(S.firstlook == "1" and pfUI_config.nameplates.heighthealth == "12" and S.castlayout == "plater", "first load: Plater's look")
    P.ApplyPreset("pfui")
    ok(pfUI_config.nameplates.heighthealth == "8" and S.indicator == "none" and S.castlayout == "pfui", "UpsiUI look preset")
    P.ApplyPreset("plater")
    ok(pfUI_config.nameplates.width == "130" and S.indicator == "arrows", "Plater look preset")

    -- our own art is there
    for _, n in ipairs({ "bar-soft", "bar-flat", "bar-gloss", "bar-glass", "bar-split", "arrow", "chevron", "corner",
                         "underglow", "spark", "star", "skull", "tick" }) do
      local h = io.open(DIR .. "/img/plates/" .. n .. ".tga", "rb")
      ok(h, "plate art " .. n)
      if h then h:close() end
    end

    -- a mob and who it attacks (GUID.."target")
    local MOB = "0xF13000ABCD000001"
    local saved = { UnitName = UnitName, UnitIsUnit = UnitIsUnit, UnitExists = UnitExists, superwow = superwow_active }
    local mobTarget = "player"
    Mock.Enemy(MOB, "Gnoll Shaman", "WARRIOR", 50, 0, { npc = true, combat = true })
    Mock.units.player = { combat = true }
    UnitName = function(u)
      if u == MOB .. "target" then return mobTarget == "player" and "Tester" or mobTarget end
      -- (the map style test leaves a UnitName that knows only party1)
      if Mock.units[u] and Mock.units[u].name then return Mock.units[u].name end
      return saved.UnitName(u)
    end
    UnitIsUnit = function(a, b)
      if a == MOB .. "target" and b == "player" then return mobTarget == "player" end
      return a == b
    end
    UnitExists = function(u)
      if u == MOB .. "target" then return 1 end
      return saved.UnitExists(u)
    end
    superwow_active = true

    -- threat states for damage dealers
    S.role = "dps"
    ok(P.ThreatState(MOB) == "aggro", "on you: aggro (" .. tostring(P.ThreatState(MOB)) .. ")")
    mobTarget = "Bob"
    ok(P.ThreatState(MOB) == "safe", "on someone else: safe")
    ok(P.ThreatColor("safe") == P.COL.c_safe, "safe has its own colour by default (red would look like aggro)")
    S.safenormal = "1"
    ok(P.ThreatColor("safe") == nil, "or keeps the normal colour")
    S.safenormal = "0"
    local TH = pfUI.meters and pfUI.meters.threat
    if TH then
      TH.list, TH.at = { { name = "Bob", tank = true, perc = 100 }, { name = "Tester", perc = 95 } }, GetTime()
      ok(P.ThreatState(MOB, true) == "pulling", "near the tank on your target: pulling")
      ok(P.ThreatState(MOB, false) == "safe", "the threat list is only about your target")
    end
    Mock.units.player.combat = false
    ok(P.ThreatState(MOB) == nil, "you out of combat: no threat colour")
    Mock.units.player.combat = true

    -- tanks
    S.role = "tank"
    mobTarget = "player"
    ok(P.ThreatState(MOB) == "aggro", "tank: on you")
    if TH then
      TH.list, TH.at = { { name = "Tester", tank = true, perc = 100 }, { name = "Rogue", perc = 96 } }, GetTime()
      ok(P.ThreatState(MOB, true) == "losing", "tank: someone near you = losing")
      TH.list = nil
    end
    pfUI_config.nameplates.combatofftanks = "Bob#Alice"
    NP.UpdateConfig()
    mobTarget = "Bob"
    ok(P.ThreatState(MOB) == "offtank", "tank: on another tank")
    mobTarget = "Mage"
    ok(P.ThreatState(MOB) == "lost", "tank: loose on someone else")
    ok(P.Alarming("lost") and not P.Alarming("offtank"), "tank: the glow is for lost mobs")
    pfUI_config.nameplates.combatofftanks = ""

    -- automatic role from the stance
    S.role = "auto"
    local forms = GetShapeshiftFormInfo
    GetNumShapeshiftForms = function() return 3 end
    GetShapeshiftFormInfo = function(i)
      if i == 2 then return "Interface\\Icons\\Ability_Warrior_DefensiveStance", "Defensive Stance", 1 end
      return "Interface\\Icons\\Ability_Warrior_OffensiveStance", "Battle Stance", nil
    end
    Mock.now = Mock.now + 2
    ok(P.Role() == "tank", "warrior in Defensive Stance counts as a tank")
    GetShapeshiftFormInfo = function(i) return "Interface\\Icons\\Ability_Warrior_OffensiveStance", "Battle Stance", i == 1 and 1 or nil end
    Mock.now = Mock.now + 2
    ok(P.Role() == "dps", "Battle Stance: damage")
    GetShapeshiftFormInfo = forms
    S.role = "dps"

    -- execute range
    ok(P.ExecutePct() == 20, "warriors get execute range (" .. tostring(P.ExecutePct()) .. ")")
    S.execute = "off"
    ok(P.ExecutePct() == nil, "execute range off")
    S.execute = "auto"

    -- who interrupted
    local v, by = P.ParseInterrupt("Bob interrupts Gnoll Shaman's Healing Wave.")
    ok(v == "Gnoll Shaman" and by == "Bob", "interrupt line: who and whom (" .. tostring(by) .. " -> " .. tostring(v) .. ")")
    v, by = P.ParseInterrupt("You interrupt Gnoll Shaman's Lightning Bolt.")
    ok(v == "Gnoll Shaman" and by == "You", "your own interrupt")
    ok(P.ParseInterrupt("Bob hits Gnoll Shaman for 50.") == nil, "other lines are not interrupts")

    -- a whole plate: the game's frame, pfUI's overlay, our parts
    local game = Mock.Plate(MOB)
    local hb = CreateFrame("StatusBar", nil, game)
    CreateFrame("StatusBar", nil, game)
    hb.GetStatusBarColor = function() return 1, 0, 0 end
    hb:SetMinMaxValues(0, 100)
    hb.value = 80
    local regions = {}
    for _, k in ipairs(pfUI.env.NAMEPLATE_OBJECTORDER) do
      local r
      if k == "name" or k == "level" then r = game:CreateFontString(nil, "OVERLAY") else r = game:CreateTexture(nil, "OVERLAY") end
      r.GetObjectType = function() return (k == "name" or k == "level") and "FontString" or "Texture" end
      r.GetTextColor = function() return 1, 1, 1 end
      if k == "levelicon" then r.shown = false end
      regions[table.getn(regions) + 1] = r
      if k == "name" then r.text = "Gnoll Shaman" end
      if k == "level" then r.text = "60" end
    end
    game.GetRegions = function() return unpack(regions) end
    local good, err = xpcall(function() NP.OnCreate(game) end, debug.traceback)
    ok(good, "UpsiUI makes its overlay on a game plate: " .. tostring(err))
    local plate = game.nameplate
    local o = plate and plate.octo
    ok(o ~= nil, "our parts are built on it")
    if o then
      ok(o.hl.texture and string.find(o.hl.texture, "plates\\bar%-soft"), "Octo soft bar texture (" .. tostring(o.hl.texture) .. ")")
      -- the mob on you, damage role: red bar and the aggro glow
      mobTarget = "player"
      hb.value = 80
      P.Update(plate)
      ok(o.state == "aggro" and plate.cache.r == P.COL.c_aggro[1], "aggro colour on the bar")
      ok(o.glow:IsShown(), "aggro glow")
      ok(o.tick:IsShown(), "execute marker above 20%")
      -- low health: execute colour wins
      plate.health:SetMinMaxValues(0, 100)
      plate.health.value = 15
      P.Update(plate)
      ok(plate.cache.r == P.COL.executecolor[1] and not o.tick:IsShown(), "execute colour under 20%")
      plate.health.value = 80
      -- your target: arrows and a bigger plate
      plate.istarget = true
      P.Update(plate)
      ok(o.left:IsShown() and o.right:IsShown(), "target arrows")
      S.indicator = "corners"
      P.Update(plate)
      ok(o.corners[1]:IsShown() and not o.left:IsShown(), "target corners")
      S.indicator = "arrows"
      o.scale = nil
      P.Tick(plate)
      ok(math.abs(o.scale - 1.1) < .001, "target in combat: 110% (" .. tostring(o.scale) .. ")")
      plate.istarget = nil
      Mock.units.player.combat = false
      Mock.now = Mock.now + .05
      P.Tick(plate)
      -- (11 Nov 2026: sizes change in one step - while a plate's scale changes every frame the client
      -- draws its health fill full or empty)
      ok(math.abs(o.scale - .9) < .01, "out of combat: 90% at once, no easing (" .. tostring(o.scale) .. ")")
      -- (the time the easing checks used to let pass: older kicks are forgotten before the cast bar test)
      Mock.now = Mock.now + 4
      P.Tick(plate)
      Mock.units.player.combat = true
      -- range: 50 yd away fades
      plate.alpha = 1
      o.rangeAt = 0
      P.Tick(plate)
      ok(o.far and math.abs(plate.alpha - .4) < .001, "50 yd away: faded to 40% (" .. tostring(plate.alpha) .. ")")
      -- (11 Nov 2026, Wolfahrt) without UnitXP the ClassicAPI / SuperWoW distance fades too
      do
        local ux, lcd = rawget(_G, "UnitXP"), pfUI.api.libclient.Distance
        local uxe = rawget(pfUI.env, "UnitXP")
        _G.UnitXP, pfUI.env.UnitXP = nil, nil
        local uds = rawget(_G, "UnitDistanceSquared")
        _G.UnitDistanceSquared = function() return 2500 end
        pfUI.api.libclient.Distance = function() return 50 end
        plate.alpha, o.rangeAt, o.far = 1, 0, nil
        P.Tick(plate)
        ok(o.far and math.abs(plate.alpha - .4) < .001, "no UnitXP: ClassicAPI's 50 yd fades too (" .. tostring(plate.alpha) .. ")")
        _G.UnitXP, pfUI.env.UnitXP, _G.UnitDistanceSquared = ux, uxe, uds
        pfUI.api.libclient.Distance = lcd
      end
      -- how far plates show: SuperWoW / nampower settings, set only when the user picks a distance
      do
        local cv, gcv, scv = { NameplateRange = "20" }, rawget(_G, "GetCVar"), rawget(_G, "SetCVar")
        local egc, esc = rawget(pfUI.env, "GetCVar"), rawget(pfUI.env, "SetCVar")
        local function G1(n) if cv[n] == nil then error("unknown CVar") end return cv[n] end
        local function S1(n, v) if cv[n] == nil then error("unknown CVar") end cv[n] = v end
        _G.GetCVar, _G.SetCVar, pfUI.env.GetCVar, pfUI.env.SetCVar = G1, S1, G1, S1
        local now1, list = P.PlateRange()
        ok(now1 == 20 and table.getn(list) == 1, "SuperWoW's NameplateRange read (20), nampower's absent")
        -- (off by default since 1.2.49: the number as it is; the option adds 3 yd, edges vs middles)
        ok(P.SetPlateRange(41) == 1 and cv.NameplateRange == "41", "a picked distance is set on it as it is")
        -- (25 Nov 2026, Javelin: gone at 38.9 when set to 41) a margin of your own goes on top
        pfUI_config.plates.drawmargin = "2"
        ok(P.SetPlateRange(41) == 1 and cv.NameplateRange == "43", "a 2 yd margin: 43 (" .. tostring(cv.NameplateRange) .. ")")
        pfUI_config.plates.drawmargin = "0"
        -- (22 Dec 2026) at login it is really changed, also when the saved number is the same
        local seen = {}
        pfUI.env.SetCVar = function(n, v) S1(n, v) table.insert(seen, v) end
        local kr = pfUI_config.plates.drawrange
        pfUI_config.plates.drawrange = "43"
        P.TouchPlateRange()
        ok(seen[1] == "42" and seen[2] == "43" and cv.NameplateRange == "43", "login: the plate distance is moved and put back")
        pfUI_config.plates.drawrange = ""
        cv.NameplateRange, seen = "30", {}
        P.TouchPlateRange()
        ok(cv.NameplateRange == "30" and table.getn(seen) == 2, "none picked: the game's own number is kept")
        pfUI_config.plates.drawrange = kr
        _G.GetCVar, _G.SetCVar, pfUI.env.GetCVar, pfUI.env.SetCVar = gcv, scv, egc, esc
      end
      -- cast bar: a stopped cast flashes red and says who did it
      local cb = plate.castbar
      cb:SetMinMaxValues(0, 2)
      cb.value = .8
      cb:Show()
      P.TickCast(plate, o, GetTime())
      ok(o.casting and o.spark:IsShown(), "casting: spark shown")
      cb:Hide()
      P.TickCast(plate, o, GetTime())
      ok(o.cend:IsShown() and not o.cendDone and o.cend.text.text == "Interrupted", "stopped: red flash")
      P.ParseInterrupt("Bob interrupts Gnoll Shaman's Healing Wave.")
      P.TickCast(plate, o, GetTime() + .1)
      ok(o.cend.text.text == "Interrupted by Bob", "then names the kicker (" .. tostring(o.cend.text.text) .. ")")
      P.TickCast(plate, o, GetTime() + 2)
      ok(not o.cend:IsShown(), "the flash fades away")
      cb.value = 1.9
      cb:Show()
      P.TickCast(plate, o, GetTime())
      cb:Hide()
      P.TickCast(plate, o, GetTime())
      ok(o.cend:IsShown() and o.cendDone, "a cast that went off flashes green")
      -- switched off: our parts go
      S.enable = "0"
      P.Configure(plate)
      ok(not o.glow:IsShown() and not o.left:IsShown() and not o.cend:IsShown(), "switched off: nothing of ours shows")
      S.enable = "1"
      P.Configure(plate)
      -- (10 Dec 2026) clean friends: only a name and the mark, one size, in front of the world
      do
        local hbc, cn = hb.GetStatusBarColor, pfUI_config.nameplates
        local size0, pos0, fp0 = cn.raidiconsize, cn.raidiconpos, cn.friendlyplayer
        cn.raidiconsize, cn.raidiconpos, cn.friendlyplayer = "121", "CENTER", "0"
        hb.GetStatusBarColor = function() return 0, 0, 1 end
        local shown = 0
        local sf, hf = rawget(_G, "ShowFriendNameplates"), rawget(_G, "HideFriendNameplates")
        local esf, ehf = rawget(pfUI.env, "ShowFriendNameplates"), rawget(pfUI.env, "HideFriendNameplates")
        local function Sh() shown = 1 end
        local function Hi() shown = 0 end
        _G.ShowFriendNameplates, _G.HideFriendNameplates = Sh, Hi
        pfUI.env.ShowFriendNameplates, pfUI.env.HideFriendNameplates = Sh, Hi
        P.SetClean(true)
        NP.OnConfigChange(game)
        P.Tick(plate)
        ok(shown == 1, "clean names: friendly plates go on")
        ok(not plate.health:IsShown() and plate.name:IsShown(), "clean names: no bar, only the name (hurt or not)")
        ok(plate.raidicon._parent == plate, "clean names: the mark does not go away with the bar")
        ok(tonumber(plate.raidicon:GetWidth()) == 32, "clean names: the mark has its own size (" .. tostring(plate.raidicon:GetWidth()) .. ")")
        local s1 = plate:GetScale()
        plate.istarget = true
        P.Tick(plate)
        plate.istarget = nil
        ok(plate:GetScale() == s1, "clean names: one size, target or not")
        ok(plate.level:GetAlpha() == 0, "clean names: no level number")
        game:SetWidth(120)
        local this0 = _G.this
        _G.this = game
        NP.OnUpdate(game)
        _G.this = this0
        ok(not game:IsMouseEnabled() and not plate:IsMouseEnabled(), "clean names take no clicks")
        ok(game:GetWidth() == 1, "clean names do not push each other away")
        -- an enemy on the same plate afterwards: all as it was
        hb.GetStatusBarColor = hbc
        NP:OnDataChanged(plate)
        ok(plate.health:IsShown() and plate.raidicon._parent == plate.health, "an enemy on it next: bar and mark are back")
        ok(math.abs(plate.raidicon:GetWidth() - pfUI.api.Px(121)) < .001, "enemies keep the mark size you set")
        hb.GetStatusBarColor = function() return 0, 0, 1 end
        P.SetClean(false)
        NP.OnConfigChange(game)
        ok(shown == 0 and plate.health:IsShown(), "switched off: friendly plates as they were")
        hb.GetStatusBarColor = hbc
        cn.raidiconsize, cn.raidiconpos, cn.friendlyplayer = size0, pos0, fp0
        _G.ShowFriendNameplates, _G.HideFriendNameplates = sf, hf
        pfUI.env.ShowFriendNameplates, pfUI.env.HideFriendNameplates = esf, ehf
        NP.OnConfigChange(game)
        P.Tick(plate)
      end
      -- border skins
      S.skin = "shadow"
      P.Configure(plate)
      ok(o.skinH:IsShown() and o.skinC:IsShown(), "shadow skin around the bars")
      S.skin = "pfui"
      P.Configure(plate)
      ok(not o.skinH:IsShown(), "UpsiUI skin: only UpsiUI's own border")
      -- test mode: pretend threat states and casts on real plates
      P.Test(60)
      ok(P.Testing(), "test mode on")
      local seen = {}
      for i = 1, 6 do
        Mock.now = Mock.now + 3
        P.Update(plate)
        if o.state then seen[o.state] = true end
      end
      ok(seen.aggro and seen.pulling and seen.safe, "test mode cycles the threat colours")
      Mock.now = Mock.now + .5
      P.Tick(plate)
      P.Test(0)
      ok(not P.Testing(), "test stops")
    end

    -- phase 2: auras
    local A = P.Auras
    ok(A ~= nil, "plate auras loaded")
    if A then
      local list = {
        { name = "Shadow Word: Pain", kind = "debuff", dtype = "Magic" },
        { name = "Corruption", kind = "debuff", mine = true },
        { name = "Hammer of Justice", kind = "debuff", cc = true },
        { name = "Arcane Intellect", kind = "buff" },
        { name = "Evasion", kind = "buff", important = true },
        { name = "Polymorph", kind = "debuff", cc = true },
      }
      local specials = S.specialauras
      -- (enemy buffs "Important ones" here: the default is All since 29 Oct 2026)
      local bshow = S.buffshow
      S.buffshow = "important"
      S.specialauras = "Polymorph"
      A.ReadLists()
      local row, big = A.Pick(list, true)
      ok(table.getn(row) == 3 and row[1].name == "Corruption" and row[2].name == "Hammer of Justice" and row[3].name == "Evasion",
        "row: yours, then crowd control, then important buffs (" .. table.getn(row) .. ")")
      ok(table.getn(big) == 1 and big[1].name == "Polymorph", "special auras go big")
      S.debuffshow = "all"
      row = A.Pick(list, true)
      ok(table.getn(row) == 4, "all debuffs (" .. table.getn(row) .. ")")
      S.debuffshow = "mine_cc"
      S.buffshow = bshow
      row = A.Pick(list, false)
      ok(table.getn(row) == 2, "no enemy buffs on a friend")
      pfUI_config.nameplates.debuffs.filter = "blacklist"
      pfUI_config.nameplates.debuffs.blacklist = "Corruption"
      A.ReadLists()
      row = A.Pick(list, true)
      ok(row[1].name == "Hammer of Justice", "black list hides a debuff")
      pfUI_config.nameplates.debuffs.filter, pfUI_config.nameplates.debuffs.blacklist = "none", ""
      S.specialauras = specials
      A.ReadLists()

      -- reading a GUID's auras: SuperWoW ids -> names, own timers from libdebuff
      local savedD, savedB, savedSI = UnitDebuff, UnitBuff, SpellInfo
      UnitDebuff = function(u, i)
        if i == 1 then return "Interface\\Icons\\Spell_Shadow_AbominationExplosion", 1, "Magic", 172 end
        if i == 2 then return "Interface\\Icons\\Spell_Holy_SealOfMight", 1, nil, 853 end
      end
      UnitBuff = function(u, i) if i == 1 then return "Interface\\Icons\\Spell_Frost_Frost", 1, 11958 end end
      SpellInfo = function(id)
        local names = { [172] = "Corruption", [853] = "Hammer of Justice", [11958] = "Ice Block" }
        return names[id], "", ""
      end
      local lib = pfUI.api.libdebuff
      lib.objects = lib.objects or {}
      lib.objects["Gnoll Shaman"] = { [60] = { Corruption = { duration = 18, start = GetTime() - 3, caster = "player" } } }
      local ao = {}
      local read = A.Read(ao, MOB)
      ok(table.getn(read) == 3 and read[1].name == "Corruption" and read[1].mine and read[1].ends and math.abs(read[1].ends - GetTime() - 15) < .01,
        "reads your Corruption with 15 s left (" .. table.getn(read) .. " auras, " .. tostring(read[1] and read[1].name) .. ", mine "
        .. tostring(read[1] and read[1].mine) .. ", ends " .. tostring(read[1] and read[1].ends and read[1].ends - GetTime()) .. ")")
      ok(read[2].cc and read[3].kind == "buff" and read[3].important, "crowd control and an important buff recognised")
      -- (18 Nov 2026, Petersen) no SuperWoW spell id: the name comes from the tooltip, own list counts too
      UnitDebuff = function() end
      UnitBuff = function(u, i)
        if i == 1 then return "Interface\\Icons\\Spell_Nature_AncestralGuardian", 1 end
        if i == 2 then return "Interface\\Icons\\Spell_Holy_Excorcism", 1 end
      end
      local realTip = A.TipBuff
      local tipped = 0
      A.TipBuff = function(u, i) tipped = tipped + 1 return i == 1 and "Berserker Rage" or "Holy Strength" end
      S.importantauras = "Holy Strength"
      A.ReadLists()
      local bo = {}
      read = A.Read(bo, MOB)
      ok(read[1] and read[1].name == "Berserker Rage" and read[1].important and read[2] and read[2].important,
        "without SuperWoW a buff's name comes from its tooltip; Berserker Rage and your own list count as important")
      A.Read(bo, MOB)
      ok(tipped == 2, "each buff's tooltip is read once while its icon stays (" .. tipped .. " reads)")
      A.TipBuff, S.importantauras = realTip, ""
      A.ReadLists()
      UnitDebuff, UnitBuff, SpellInfo = savedD, savedB, savedSI
      lib.objects["Gnoll Shaman"] = nil

      -- ghost auras: your spells missing from the mob
      S.ghostauras = "Execute#Revenge"
      A.ReadLists()
      local ghosts = A.Ghosts({ { name = "Execute", kind = "debuff" } })
      ok(table.getn(ghosts) == 1 and ghosts[1].name == "revenge" and ghosts[1].icon, "ghost: the missing one, with its spellbook icon")
      S.ghostauras = ""
      A.ReadLists()

      -- timers
      ok(A.Timer(125) == "3m" and A.Timer(42.4) == "42" and A.Timer(2.34) == "2.3", "timer text")

      -- on the plate: test auras show, pfUI's own row is skipped and its setting kept
      if o then
        pfUI_config.nameplates.showdebuffs = "1"
        P.Test(30)
        NP:OnDataChanged(plate)
        ok(pfUI_config.nameplates.showdebuffs == "1", "UpsiUI's debuff setting is left as it was")
        local shown = 0
        for _, f in ipairs(o.aicons or {}) do if f:IsShown() then shown = shown + 1 end end
        local bigs = 0
        for _, f in ipairs(o.bicons or {}) do if f:IsShown() then bigs = bigs + 1 end end
        ok(shown >= 3, "aura icons on the plate (" .. shown .. ")")
        ok(bigs >= 1, "special icons on the plate (" .. bigs .. ")")
        P.Tick(plate)
        ok(o.aicons[1].timer.text and o.aicons[1].timer.text ~= "", "icons count down (" .. tostring(o.aicons[1].timer.text) .. ")")
        S.auras = "0"
        P.Update(plate)
        local still = 0
        for _, f in ipairs(o.aicons) do if f:IsShown() then still = still + 1 end end
        ok(still == 0, "auras off: icons gone")
        S.auras = "1"
        local sp = o.aicons[1].stacks.point
        ok(sp and sp[1] == "TOPRIGHT", "stacks sit in the top right corner, clear of the timer")
        ok(S.specialsize == "32" and S.auraver == "2", "special icons 32 px (old 28 moved up once)")
        -- friendly plates get no pretend casts or auras
        local hbc = hb.GetStatusBarColor
        hb.GetStatusBarColor = function() return 0, 0, 1 end
        plate.castbar:Hide()
        o.casting = nil
        P.Update(plate)
        for i = 1, 5 do Mock.now = Mock.now + .3 P.Tick(plate) end
        local fshown = 0
        for _, f in ipairs(o.aicons) do if f:IsShown() then fshown = fshown + 1 end end
        ok(o.kind == "friendlyplayer" and fshown == 0 and not plate.castbar:IsShown(), "the test leaves friendly plates alone")
        hb.GetStatusBarColor = hbc
        P.Update(plate)
        P.Test(0)
        ok(P.COL.castbg and P.COL.castbg[1] > P.COL.bgcolor[1], "cast bar background lighter than the health bar's")
      end
    end

    -- phase 3: lists, quests, icons, auto
    local L = P.Lists
    ok(L ~= nil, "plate lists loaded")
    if L then
      local parsed = L.Parse("Defias Pillager|1.00,0.00,0.00|Pillager#Fireball||Big fire#Gnoll Shaman|0.20,0.40,1.00|")
      ok(parsed["defias pillager"].color[1] == 1 and parsed["defias pillager"].rename == "Pillager", "list: colour and new name")
      ok(parsed["fireball"].color == nil and parsed["fireball"].rename == "Big fire", "list: new name only")
      ok(L.Parse(L.Serialize(parsed))["gnoll shaman"].color[3] == 1, "list survives a round trip")
      S.npclist = ""
      L.Put("npclist", "Gnoll Shaman", { 0, 1, 0 }, "Shaman")
      ok(L.Npc("gnoll shaman") and L.Npc("Gnoll Shaman").rename == "Shaman", "Put adds an NPC")
      -- colour order on the plate: execute > threat > NPC > quest
      if o then
        mobTarget = "Bob"
        S.role = "dps"
        plate.health.value = 80
        P.Update(plate)
        ok(plate.cache.r == P.COL.c_safe[1], "threat colour wins over the NPC colour")
        ok(plate.name.text == "Shaman", "the NPC's new name shows (" .. tostring(plate.name.text) .. ")")
        S.npcoverthreat = "1"
        P.Update(plate)
        ok(plate.cache.r == 0 and plate.cache.g == 1, "or the NPC colour wins when set")
        S.npcoverthreat = "0"
        L.Remove("npclist", "Gnoll Shaman")
        ok(S.npclist == "", "Remove takes it off")
        -- cast colour by spell
        S.castlist = "Fireball|0.10,0.20,0.30|Big fire"
        L.Read()
        local cb = plate.castbar
        o.casting = nil
        cb:SetMinMaxValues(0, 3)
        cb.value = .5
        cb.spell.text = "Fireball"
        cb:Show()
        P.TickCast(plate, o, GetTime())
        local c = cb.barColor or {}
        ok(math.abs((c[1] or 0) - .1) < .001 and cb.spell.text == "Big fire", "cast colour and new spell name")
        cb:Hide()
        P.TickCast(plate, o, GetTime())
        S.castlist = ""
        L.Read()
        -- quest marks from pfQuest's map data
        pfMap = { tooltips = { ["Gnoll Shaman"] = { ["The Gnolls"] = { [40] = { QTYPE = "UNIT_OBJECTIVE" } } },
                               ["Marshal Dughan"] = { ["A Quest"] = { [40] = { QTYPE = "NPC_END" } } } } }
        ok(L.Quest("Gnoll Shaman") == "objective" and L.Quest("Marshal Dughan") == "end" and L.Quest("Nobody") == nil, "pfQuest: objective / hand in")
        P.Update(plate)
        ok(o.qmark:IsShown() and string.find(o.qmark.texture or "", "quest%-objective"), "quest mark on the plate")
        do -- (28 Dec 2026, Morlitanan) beside the name or the health bar
          local at
          local set = o.qmark.SetPoint
          o.qmark.SetPoint = function(self, a, to, b, x, y) at = { a, to, b, x } return set(self, a, to, b, x, y) end
          ok(S.questat == "bar", "quest marks sit beside the health bar as standard")
          S.questat = "name"
          L.Configure(plate, o)
          ok(at and at[2] == plate.name and at[3] == "RIGHT", "the mark sits by the name when picked")
          local arrow
          local setr = o.right.SetPoint
          o.right.SetPoint = function(self, a, to, b, x, y) arrow = x return setr(self, a, to, b, x, y) end
          S.questat, S.questoffx, at = "bar", "5", nil
          L.Configure(plate, o)
          P.Update(plate)
          ok(at and at[2] == plate.health and at[3] == "RIGHT" and at[4] == 7, "...or by the health bar, with your distance")
          ok(arrow and arrow >= 7 + o.qmark:GetWidth(), "the target arrow stands outside the mark (" .. tostring(arrow) .. ")")
          at, arrow = nil, nil
          P.Update(plate)
          ok(not at and not arrow, "...placed once, not at every update")
          S.questmark = "0" P.Update(plate)
          ok(arrow == 3 + (o.tgap or 0), "no mark: the arrow is back at the bar")
          S.questmark = "1" P.Update(plate) at = nil
          plate.health:Hide() L.PlaceMark(plate, o)
          ok(at and at[2] == plate.name, "a plate without a bar: by the name")
          plate.health:Show() P.Update(plate)
          ok(at and at[2] == plate.health, "the bar is back: beside it again")
          S.questoffx, o.qmark.SetPoint, o.right.SetPoint = "0", nil, nil
          L.Configure(plate, o)
        end
        S.questbar = "1"
        mobTarget = nil
        Mock.units[MOB].combat = false
        P.Update(plate)
        ok(plate.cache.r == 1 and math.abs(plate.cache.g - .82) < .01, "quest mob coloured when out of a fight")
        Mock.units[MOB].combat = true
        S.questbar = "0"
        pfMap = nil
        mobTarget = "player"
      end
      -- the quest log fallback
      local qfn = { GetNumQuestLogEntries, GetNumQuestLeaderBoards, GetQuestLogLeaderBoard }
      GetNumQuestLogEntries = function() return 1 end
      GetNumQuestLeaderBoards = function() return 2 end
      GetQuestLogLeaderBoard = function(i)
        if i == 1 then return "Defias Pillager slain: 3/10", "monster", nil end
        return "Red Bandana: 2/6", "item", nil
      end
      L.ReadQuestLog()
      ok(L.Quest("Defias Pillager") == "objective" and L.Quest("Red Bandana") == nil, "quest log: mobs to kill (" .. L.SLAIN .. ")")
      GetNumQuestLogEntries, GetNumQuestLeaderBoards, GetQuestLogLeaderBoard = qfn[1], qfn[2], qfn[3]
      L.ReadQuestLog()
      -- auto toggles
      local calls = {}
      local saveAuto = { ShowNameplates, HideNameplates, ShowFriendNameplates, HideFriendNameplates, GetRealZoneText }
      ShowNameplates = function() table.insert(calls, "enemy on") end
      HideNameplates = function() table.insert(calls, "enemy off") end
      ShowFriendNameplates = function() table.insert(calls, "friend on") end
      HideFriendNameplates = function() table.insert(calls, "friend off") end
      GetRealZoneText = function() return "Orgrimmar" end
      S.autofriend_city, S.autoenemy_combat, S.autoenemy_ooc = "hide", "show", "hide"
      ok(L.Place() == "city", "Orgrimmar is a city")
      L.Auto(true)
      ok(calls[1] == "friend off" and calls[2] == "enemy on", "auto: friends off in a city, enemies on in combat")
      calls = {}
      L.Auto(false)
      ok(calls[2] == "enemy off", "auto: enemies off out of combat")
      S.autofriend_city, S.autoenemy_combat, S.autoenemy_ooc = "keep", "keep", "keep"
      calls = {}
      L.Auto(true)
      ok(table.getn(calls) == 0, "auto: Leave changes nothing")
      ShowNameplates, HideNameplates, ShowFriendNameplates, HideFriendNameplates, GetRealZoneText =
        saveAuto[1], saveAuto[2], saveAuto[3], saveAuto[4], saveAuto[5]
    end

    -- looks: picking one must not switch plates off (pfUI re-applied "show
    -- on enemies" from the config, which the V key does not change)
    local hid = 0
    local hide, hidef = HideNameplates, HideFriendNameplates
    HideNameplates = function() hid = hid + 1 end
    HideFriendNameplates = function() hid = hid + 1 end
    pfUI_config.nameplates.showhostile = "0"
    P.ApplyPreset("neon")
    ok(hid == 0, "a look leaves the plates on screen alone (" .. hid .. " hide calls)")
    pfUI_config.nameplates.showhostile = "1"
    HideNameplates, HideFriendNameplates = hide, hidef
    ok(P.CurrentLook() == "neon" and S.skin == "neon", "the picked look is known (" .. tostring(P.CurrentLook()) .. ")")
    S.indicator = "corners"
    ok(P.CurrentLook() == nil, "a changed setting = your own mix")
    for _, pr in ipairs(P.PRESETS) do
      P.ApplyPreset(pr[1])
      ok(P.CurrentLook() == pr[1], "look " .. pr[1] .. " applies and is lit")
    end
    P.ApplyPreset("plater")

    -- the preview: four sample plates drawn by the real code
    local box = CreateFrame("Frame", nil, UIParent)
    box:SetWidth(640)
    box:SetHeight(118)
    local pgood, samples = pcall(P.AttachPreview, box)
    -- (3 Dec 2026) six samples, one shown at a time (C.plates.previewpick)
    ok(pgood and type(samples) == "table" and table.getn(samples) == 6, "preview builds six sample plates: " .. tostring(pgood and "" or samples))
    ok(P.PreviewKind and P.PreviewKind() == "enemynpc", "the preview's first pick is an enemy NPC")
    -- (3 Dec 2026) target first, enemies, friends, the rare / quest mob last
    pfUI_config.plates.previewpick = "4"
    ok(P.PreviewKind() == "friendlynpc", "picking the fourth sample edits friendly NPCs")
    ok(P.SAMPLES[1].role == "target" and P.SAMPLES[table.getn(P.SAMPLES)].role == "rare", "the target first, the rare last")
    pfUI_config.plates.previewpick = "99"
    ok(P.PreviewPick() == 1, "a pick out of range falls back to the first sample")
    pfUI_config.plates.previewpick = "1"
    ok(type(pfUI_config.plates.enemyplayer) == "table" and pfUI_config.plates.enemyplayer.colormode == "auto",
      "every kind has its own settings, as every plate by default")
    if pgood and type(samples) == "table" then
      local first = samples[1]
      for i = 1, 30 do
        Mock.now = Mock.now + .1
        for _, s in ipairs(samples) do Mock.Run(s, "OnUpdate", .1) end
      end
      local so = first.nameplate and first.nameplate.octo
      ok(so and so.left:IsShown(), "sample target shows its arrows")
      ok(so and (so.casting or so.cend:IsShown()), "sample target casts")
      local thug = samples[2].nameplate.octo
      ok(thug and thug.state ~= nil and samples[2].caption.text and string.find(samples[2].caption.text, "^mob "), "sample mob shows a threat state (" .. tostring(samples[2].caption.text) .. ")")
      local fp = first.nameplate
      ok(fp.health.backdrop and fp.health.backdrop:GetFrameLevel() < fp.health:GetFrameLevel()
        and fp.health:GetFrameLevel() > box:GetFrameLevel(),
        "sample bar: above its box, its dark backdrop still under the fill")
      -- (3 Dec 2026) the kind's own settings reach its plates, and only its own
      local ek = pfUI_config.plates.enemynpc
      ek.name, ek.hptext, ek.namesize = "0", "0", "17"
      Mock.now = Mock.now + .3
      Mock.Run(first, "OnUpdate", .3)
      ok(fp.name:GetAlpha() == 0 and fp.health.text:GetAlpha() == 0, "enemy NPCs: name and health text off for their kind")
      local _, nsz = fp.name:GetFont()
      ok(nsz == 17, "enemy NPCs: their own name size (" .. tostring(nsz) .. ")")
      local hb = samples[5].nameplate
      Mock.Run(samples[5], "OnUpdate", .3)
      ok(hb.name:GetAlpha() == 1, "a friendly player's name stays on (only enemy NPCs changed)")
      ek.name, ek.hptext, ek.namesize = "1", "1", "0"
      Mock.Run(first, "OnUpdate", .3)
      ok(fp.name:GetAlpha() == 1, "enemy NPCs: name back on")
      -- (3 Dec 2026) pfUI's cast layout is put back when picked after Plater's (it stayed Plater's until a reload)
      local layoutWas = pfUI_config.plates.castlayout
      pfUI_config.plates.castlayout = "plater"
      P.Refresh()
      pfUI_config.plates.castlayout = "pfui"
      P.Refresh()
      local pt = fp.castbar.spell:GetPoint(1)
      ok(pt == "CENTER", "UpsiUI cast layout: the spell name centred again (" .. tostring(pt) .. ")")
      local ip = fp.castbar.icon:GetPoint(1)
      ok(ip == "BOTTOMLEFT", "UpsiUI cast layout: the icon right of the bars (" .. tostring(ip) .. ")")
      pfUI_config.plates.castlayout = "plater"
      P.Refresh()
      local ip2 = fp.castbar.icon:GetPoint(1)
      ok(ip2 == "TOPRIGHT", "Plater cast layout: the icon left of the bar (" .. tostring(ip2) .. ")")
      pfUI_config.plates.castlayout = layoutWas
      P.Refresh()
      pfUI_config.nameplates.cpdisplay = "1"
      -- (24 Nov 2026, combo.lua: an empty slot is the same shape dimmed - the mock keeps no colours, so empty slots off
      -- while lit ones are counted)
      local cpemptyWas, cpspendWas = pfUI_config.plates.cpempty, pfUI_config.plates.cpspend
      pfUI_config.plates.cpempty, pfUI_config.plates.cpspend = "0", "none"
      local seen = {}
      for i = 1, 12 do
        Mock.now = Mock.now + .35
        Mock.Run(first, "OnUpdate", .35)
        local n, pf = 0, 0
        for c = 1, 5 do
          local f = fp.octo.cp and fp.octo.cp[c]
          if f and f:IsShown() and string.find(f.tex.texture or "", "cp%-orb") then n = n + 1 end
          if fp.combopoints[c]:IsShown() then pf = pf + 1 end
        end
        seen[n] = true
        if pf > 0 then seen.pfui = true end
      end
      ok(seen[0] and seen[3] and seen[5] and not seen.pfui, "our orbs roll on the sample target (UpsiUI's squares stay hidden)")
      pfUI_config.plates.cpempty, pfUI_config.plates.cpspend = cpemptyWas, cpspendWas
      pfUI_config.nameplates.cpdisplay = "0"
      -- every part is clickable; parts with a place can be dragged
      local hot = fp.castbar.hots and fp.castbar.hots[first]
      ok(hot and fp.name.hots and fp.level.hots and fp.health.hots, "cast bar, name, level and bar are clickable")
      local opened
      local was = P.OnPreviewClick
      -- (the mock puts every frame at the same place: no box limits here)
      local limits = P.Limits
      P.Limits = function() end
      P.OnPreviewClick = function(w) opened = w end
      fp.castbar:Show()
      if hot then Mock.Run(hot, "OnClick") end
      ok(opened == "cast", "a click on the cast bar opens the cast bar options")
      if hot then
        Mock.cx, Mock.cy = 100, 100
        Mock.Run(hot, "OnMouseDown")
        Mock.cx, Mock.cy = 120, 70
        Mock.now = Mock.now + 1
        Mock.Run(hot, "OnUpdate", .1)
        Mock.Run(hot, "OnMouseUp")
        opened = nil
        Mock.Run(hot, "OnClick")
        ok(S.castoffx == "20" and S.castoffy == "-30" and opened == nil, "dragging the cast bar moves it (" .. S.castoffx .. ", " .. S.castoffy .. "), not a click")
        -- it stops at the edge of the box: here 5 px of room to the right
        P.Limits = function() return { 0, 5, 0, 5 } end
        Mock.cx, Mock.cy = 100, 100
        Mock.Run(hot, "OnMouseDown")
        Mock.cx, Mock.cy = 400, 100
        Mock.now = Mock.now + 1
        Mock.Run(hot, "OnUpdate", .1)
        Mock.Run(hot, "OnMouseUp")
        Mock.Run(hot, "OnClick")
        P.Limits = function() end
        ok(S.castoffx == "25", "a drag stops at the edge of the preview box (" .. S.castoffx .. ")")
        S.castoffx, S.castoffy = "0", "0"
        Mock.cx, Mock.cy = nil, nil
      end
      -- the name drags too; the wheel resizes; right-click puts it back
      local nh = fp.name.hots and fp.name.hots[first]
      if nh then
        Mock.cx, Mock.cy = 0, 0
        Mock.Run(nh, "OnMouseDown")
        Mock.cx, Mock.cy = 10, 6
        Mock.now = Mock.now + 1
        Mock.Run(nh, "OnUpdate", .1)
        Mock.Run(nh, "OnMouseUp")
        Mock.Run(nh, "OnClick")   -- the client clicks after a drag; it is swallowed
        ok(S.nameoffx == "10" and S.nameoffy == "6", "the name drags (" .. S.nameoffx .. ", " .. S.nameoffy .. ")")
        local cast = fp.castbar.hots[first]
        local h0 = tonumber(S.castheight)
        Mock.Run(cast, "OnMouseWheel", 1)
        ok(tonumber(S.castheight) == h0, "the plain wheel leaves sizes alone (it scrolls the page)")
        ok(rawget(pfUI.env, "this") == nil, "passing the wheel on leaves no UpsiUI-only `this` behind")
        Mock.shift = true
        Mock.Run(cast, "OnMouseWheel", 1)
        Mock.shift = nil
        ok(tonumber(S.castheight) == h0 + 1, "Shift + wheel makes the cast bar taller")
        -- parts move on their own: the name's move leaves the auras and marks put
        local keepx, keepy = S.nameoffx, S.nameoffy
        S.nameoffx, S.nameoffy = "0", "0"
        P.Refresh()
        local before = { fp.octo.arow.point[4], fp.octo.arow.point[5] }
        S.nameoffx, S.nameoffy = "15", "4"
        P.Refresh()
        ok(fp.octo.arow.point[4] == before[1] - 15 and fp.octo.arow.point[5] == before[2] - 4,
          "moving the name does not move the auras (" .. tostring(before[1]) .. "," .. tostring(before[2]) .. " -> "
          .. tostring(fp.octo.arow.point[4]) .. "," .. tostring(fp.octo.arow.point[5]) .. ")")
        S.nameoffx, S.nameoffy = keepx, keepy
        P.Refresh()
        P.OnPreviewClick = was
        _G.arg1 = "RightButton"
        Mock.Run(nh, "OnClick", "RightButton")
        Mock.PutBack()
        ok(S.nameoffx == "0" and S.nameoffy == "0", "right-click puts the name back")
        _G.arg1 = "RightButton"
        Mock.Run(cast, "OnClick", "RightButton")
        Mock.PutBack()
        ok(S.castheight == "12", "right-click puts the cast bar's size back")
        Mock.cx, Mock.cy = nil, nil
      end
      -- every mark has its art
      S.markelite = "crown"
      P.Update(fp)
      ok(fp.octo.mark:IsShown() and string.find(fp.octo.mark.texture or "", "mark%-crown"), "elite mark as a crown")
      S.markelite = "none"
      P.Update(fp)
      ok(not fp.octo.mark:IsShown(), "elite mark None")
      S.markelite = "star"
      P.OnPreviewClick = was
      P.Limits = limits
      -- the grid behind the samples, with its tick box
      ok(box.grid and box.grid:IsShown() and table.getn(box.grid.lines) > 20, "preview grid with middle lines")
      S.previewgrid = "0"
      P.Refresh()
      ok(not box.grid:IsShown(), "grid off")
      S.previewgrid = "1"
      P.Refresh()
      -- a sample sticking out of its column shrinks; with room it grows back
      local col, ext = P.Column, P.Extent
      P.Column = function() return 0, 100, 100, 0 end
      P.Extent = function() return -20, 90, 90, 10 end
      first.fit = 1
      P.Fit(first)
      ok(first.fit < 1, "a sample sticking out shrinks (" .. first.fit .. ")")
      P.Extent = function() return 30, 70, 70, 30 end
      local f0 = first.fit
      P.Fit(first)
      ok(first.fit > f0, "with room to spare it grows back")
      P.Column, P.Extent = col, ext
      ok(fp.octo.cp and fp.octo.cp[1].hots, "combo points are clickable")
      S.skin = "thick"
      P.Refresh()
      ok(so.skinH:IsShown(), "a setting change redraws the samples")
      S.skin = "pfui"
      P.Refresh()
    end
    ok(P.SuperWoW(), "SuperWoW seen from its version (before any cast event)")

    UnitName, UnitIsUnit, UnitExists, superwow_active = saved.UnitName, saved.UnitIsUnit, saved.UnitExists, saved.superwow
    Mock.units.player = nil
    Mock.units[MOB] = nil
  end

  -- the Nameplates section replaces pfUI's own page
  local O = pfUI.octoui and pfUI.octoui.Options
  if O and O.frame then
    pfUI.gui:Show()
    local sec
    for _, s in ipairs(O.octo) do if s[1] == "Nameplates" then sec = s end end
    -- (24 Nov 2026: nine merged into five, EllesmereUI-like; then Combo points got a tab of its own, combo-options.lua)
    ok(sec and table.getn(sec[2]) == 6, "Nameplates section with its six tabs (five + Combo points)")
    -- the topic list: most used first, small categories grouped
    local heads = {}
    for _, grp in ipairs(O.groups) do table.insert(heads, grp.header.text.text) end
    -- (8 Nov 2026) Quality of Life after Blizzard UI, with Auto Loot inside it;
    -- (9 Nov 2026) Questing after it
    -- (11 Nov 2026) Consumables after Gear
    -- (16 Nov 2026, user: "make the important ones be top of order dots are high up the combat list")
    -- (20 Nov 2026, user: OctoProcs "its own tab ... under cooldown manager")
    -- (17 Nov 2026, user: OctoRinse "top of the combat list")
    -- (5 Dec 2026, user: "Move Bigwigs to the top of the Interface list")
    -- (5 Dec 2026, user: "move settings above ui layouts")
    -- (10 Dec 2026) Home first: no row of its own, the header bar opens it
    ok(table.remove(heads, 1) == "Home", "Home leads the sections")
    -- (12 Dec 2026) the overhaul's seven headings: Look, Frames & bars, Chat & map, Combat, Bags & loot, Helpers, More
    ok(heads[1] == "Settings" and heads[2] == "Layouts & Art" and heads[4] == "Unit Frames" and heads[5] == "Nameplates" and heads[12] == "OctoRinse" and heads[20] == "Auctions" and heads[6] == "CoolDownManager" and heads[16] == "OctoBG" and heads[17] == "BigWigs" and heads[24] == "Quality of Life" and heads[table.getn(heads)] == "About",
      "topic list in order of importance (" .. table.concat(heads, ", ") .. ")")
    local castTopic
    for _, grp in ipairs(O.groups) do
      if grp.header.text.text == "Unit Frames" then
        for _, b in ipairs(grp.buttons) do if b.key == "o:ufcastbar" then castTopic = true end end
      end
    end
    ok(castTopic, "Cast bars is a topic under Unit Frames")
    -- the topic list uses the panel's real height: an open section pushes the
    -- rest down, nothing past the old 540 px guess is dropped
    local nav = O.navFrame
    local gh = nav.GetHeight
    nav.GetHeight = function() return 720 end
    O.openGroup = nil
    O:LayoutNav()
    local shown = 0
    for _, grp in ipairs(O.groups) do if grp.header:IsShown() or grp.top then shown = shown + 1 end end
    ok(shown == table.getn(O.groups), "every section shows in a tall list (" .. shown .. "/" .. table.getn(O.groups) .. ")")
    nav.GetHeight = gh
    -- (8 Nov 2026) the sidebar is sized from the window's height (the client reported the sidebar
    -- too short and the rows came out tiny with half the column empty): every section, no scrolling,
    -- and the rows fill the column - the last one ends near its bottom
    local fgh = O.frame.GetHeight
    for _, H in ipairs({ 740, 600 }) do
      O.frame.GetHeight = function() return H end
      nav.GetHeight = function() return 120 end   -- a wrong, small report must not matter
      O:LayoutNav()
      shown = 0
      local last
      for _, grp in ipairs(O.groups) do
        if grp.header:IsShown() or grp.top then shown = shown + 1 end
        last = grp.header
      end
      local _, _, _, _, y = last:GetPoint(1)
      local bottom = -(y or 0) + (last:GetHeight() or 0)
      ok(shown == table.getn(O.groups) and not nav.down:IsShown() and bottom > H - 34 - 40 and bottom <= H - 24,
        "window " .. H .. ": every section shows and the list fills the sidebar (" .. shown .. "/" .. table.getn(O.groups) .. ", ends at " .. bottom .. ")")
    end
    O.frame.GetHeight = fgh
    nav.GetHeight = gh
    O:LayoutNav()
    -- (22 Dec 2026, user: "make this row better ... should be squred pixel perfect") at any window scale every row and
    -- every heading is a whole number of screen pixels, all the same, one left edge, one width
    do
      local sp, bad = pfUI.api.ScreenPixel, {}
      for _, px in ipairs({ 1, .711, 1.094, 1.641 }) do
        pfUI.api.ScreenPixel = function() return px end
        O:LayoutNav()
        local rowh, headh, prev
        for _, grp in ipairs(O.groups) do
          if not grp.top then
            for _, f in ipairs({ grp.headFrame or false, grp.header }) do
              if f then
                local _, _, _, x, y = f:GetPoint(1)
                local h, isHead = f:GetHeight(), f == grp.headFrame
                local steps = (-y - 104) / px
                if math.abs(steps - math.floor(steps + .5)) > .01 then table.insert(bad, grp.name .. " off a pixel at " .. px) end
                if x ~= O.lootButton.points[1][4] and x ~= 7 then table.insert(bad, grp.name .. " left edge " .. tostring(x)) end
                if f:GetWidth() ~= 190 then table.insert(bad, grp.name .. " width " .. f:GetWidth()) end
                if isHead then headh = headh or h if math.abs(h - headh) > .001 then table.insert(bad, grp.name .. " heading") end
                else rowh = rowh or h if math.abs(h - rowh) > .001 then table.insert(bad, grp.name .. " row") end end
                if prev and -y < prev - .001 then table.insert(bad, grp.name .. " overlaps") end
                prev = -y + h
              end
            end
          end
        end
        if nav.down:IsShown() or not prev or prev > 767 then table.insert(bad, "does not fit at " .. px) end
      end
      pfUI.api.ScreenPixel = sp
      O:LayoutNav()
      ok(table.getn(bad) == 0, "sidebar: equal whole-pixel rows on one edge (" .. table.concat(bad, ", ", 1, math.min(4, table.getn(bad))) .. ")")
    end
    -- (8 Nov 2026, user: a long menu "just picks any" after scrolling) the click takes focus from the
    -- filter box first; that must not put the list back at the top under the mouse
    do
      local LW = pfUI.octoui.W
      local opts, picked = {}, nil
      for i = 1, 100 do table.insert(opts, { key = "k" .. i, label = "Item " .. i }) end
      local lm = LW.LongMenu(UIParent, opts, 250, function(k) picked = k end)
      lm:Show()
      Mock.Run(lm, "OnShow")
      for _ = 1, 10 do Mock.Run(lm, "OnMouseWheel", -1) end
      local row = lm.rows[1]
      local was = row.key
      if lm.box:GetScript("OnEditFocusLost") then Mock.Run(lm.box, "OnEditFocusLost") end
      Mock.Run(row, "OnClick")
      ok(was ~= "k1" and picked == was, "a scrolled long menu picks the row clicked (" .. tostring(was) .. " -> " .. tostring(picked) .. ")")
    end
    -- (8 Nov 2026) the Quality of Life section: its own tabs, then Auto Loot's
    do
      local qgrp = O.groupOf["o:qolgeneral"]
      local labels = {}
      for _, b in ipairs(qgrp and qgrp.buttons or {}) do table.insert(labels, b.text:GetText() or "") end
      -- (26 Nov 2026) ID Timer after Screenshots
      ok(qgrp and qgrp.name == "Quality of Life" and labels[1] == "QoL" and labels[2] == "Raid Tools" and labels[3] == "Screenshots"
        and labels[4] == "ID Timer" and labels[5] == "Enchant requests" and labels[6] == "Data sharing" and labels[7] == "Minigames" and labels[8] == "Cursor & crosshair" and labels[9] == "Gathering", "Quality of Life tabs: " .. table.concat(labels, ", "))
      for _, k in ipairs({ "qolgeneral", "qolraid", "qolshots" }) do
        local okq, errq = pcall(function() O:Select("o:" .. k) end)
        ok(okq and O.pages[k], "QoL page " .. k .. " builds: " .. tostring(errq))
      end
      ok(pfUI.raidtools and pfUI.raidtools.frame and pfUI.raidtools.Pull, "the Raid Tools window is made")
    end
    -- (8 Nov 2026, user: the item icons "look childish") plain words in the sections, our own white
    -- glyphs on the big entries only, a power glyph for on / off
    do
      local pics, power = 0, 0
      for _, grp in ipairs(O.groups) do
        if grp.header.pic:IsShown() then pics = pics + 1 end
        if grp.power and string.find(grp.power.dot.texture or "", "octo\\icons\\power", 1, true) then power = power + 1 end
      end
      ok(pics == 0 and power > 0, "sidebar sections: no pictures, power glyphs (" .. pics .. " / " .. power .. ")")
      local glyphs = 0
      for _, k in ipairs({ O.navFrame:GetChildren() }) do
        if k.pic and string.find(k.pic.texture or "", "octo\\icons\\", 1, true) then glyphs = glyphs + 1 end
      end
      -- (16 Nov 2026) five: Quality of Life under Install; (24 Nov 2026) six: OctoRanks above Move Frames;
      -- (26 Nov 2026) seven: OctoLoot under OctoRanks
      ok(glyphs == 1 and O.lootButton, "Install wears our white glyph, OctoLoot is a big button (10 Dec 2026) (" .. glyphs .. ")")
      -- the faint Octo mark: the page panel's own BACKGROUND texture (under every card and preview), can be hidden
      local mk = O.mark
      -- (the mock keeps no draw layers: the texture belonging to the page panel is what it can check)
      ok(mk and mk:GetParent() == O.content, "the Octo mark lies under the pages")
      pfUI_cache.octoui.mark = false
      O.PaintMark()
      local hid = not mk:IsShown()
      pfUI_cache.octoui.mark = nil
      O.PaintMark()
      ok(hid and mk:IsShown(), "the Octo mark hides and shows with its switch")
    end
    -- (8 Nov 2026, user screenshot: the header was empty on the Settings page) every way in names the page
    for _, how in ipairs({ "select", "open", "profiles" }) do
      pfUI.gui:Hide()
      O.frame.title:SetText("")
      if how == "select" then pfUI.gui:Show() O:Select("o:stgeneral")
      elseif how == "open" then O:Open("stgeneral")
      else pfUI.plates.OpenSection("stgeneral", "Profiles") end
      local t = O.frame.title:GetText()
      local tabs = 0
      for _, b in ipairs(O.groupOf["o:stgeneral"] and O.groupOf["o:stgeneral"].buttons or {}) do if b:IsShown() then tabs = tabs + 1 end end
      ok(t and t ~= "" and tabs > 0, "Settings opened by " .. how .. ": big title (" .. tostring(t) .. ") and its tab")
    end
    -- the corner grip scales the window, within limits, and remembers it
    ok(O.grip ~= nil, "the window has a resize grip")
    O:ApplyScale(3)
    ok(pfUI_cache.octoui.winscale == O.MaxScale() and O.MaxScale() <= 1.6, "window size stops at 160% or the screen, whichever is smaller")
    O:ApplyScale(1)
    ok(pfUI_cache.octoui.winscale == math.min(1, O.MaxScale()), "back to normal size (or the screen)")
    -- no spacing slider any more (it rebuilt pages, which came out overlapped)
    ok(O.quickSpace == nil and O.RebuildPages == nil, "no spacing slider")
    for _, pg in ipairs(sec and sec[2] or {}) do
      local okk, err = pcall(function() O:Select("o:" .. pg[1]) end)
      ok(okk and O.pages[pg[1]] and O.pages[pg[1]].frame:IsShown(), "page " .. pg[1] .. " builds and shows: " .. tostring(err))
      local p = O.pages[pg[1]]
      if p then
        local rok, rerr = pcall(function() pfUI.octoui.W.Refresh(p) end)
        ok(rok, "page " .. pg[1] .. " refreshes: " .. tostring(rerr))
      end
    end
    -- menus show textures and fonts (made on the first click, 22 Dec 2026)
    local textured, fonted = 0, 0
    local boxes, unmade = {}, table.getn(pfUI.octoui.W.menus)
    for _, f in ipairs(Mock.frames) do if rawget(f, "MenuOf") then table.insert(boxes, f) end end
    ok(unmade < table.getn(boxes), "a page makes no list before it is clicked (" .. unmade .. " lists for " .. table.getn(boxes) .. " boxes)")
    for _, f in ipairs(boxes) do f.MenuOf() end
    for _, m in ipairs(pfUI.octoui.W.menus) do
      for _, e in ipairs({ m:GetChildren() }) do
        for _, r in ipairs(e._kids or {}) do
          if r.kind == "Texture" and type(r.texture) == "string" and string.find(r.texture, "plates\\bar%-") then textured = textured + 1 end
          if r.kind == "FontString" and r.font and string.find(string.lower(r.font[1] or ""), "%.ttf$") then fonted = fonted + 1 end
        end
      end
    end
    ok(textured >= 5 and fonted >= 5, "menus picture the textures and fonts (" .. textured .. " / " .. fonted .. ")")
    local old = 0
    for k in pairs(O.legacy) do if string.find(k, "^l:Nameplates") then old = old + 1 end end
    ok(old == 0, "UpsiUI's own Nameplates page is gone from the list")
    O.quickFind:SetText("debuff")
    local octo, legacy = 0, 0
    for _, e in ipairs(O.results or {}) do
      if e.legacy and string.find(e.where, "^Nameplates") then legacy = legacy + 1 end
      if not e.legacy and string.sub(e.key or "", 1, 2) == "np" then octo = octo + 1 end
    end
    ok(octo > 0 and legacy == 0, "Find: nameplate settings on the new pages only (" .. octo .. " / " .. legacy .. ")")
    O.quickFind:SetText("")
    -- the preview is pinned above the page's scrolling part, and can fold
    O:Select("o:nplook")
    local pl = O.pages.npgeneral
    -- (4 Dec 2026) a strip taller than ~45% of the page scrolls with the options instead (pin.inWrap)
    if pl and pl.pin and pl.pin.inWrap then
      ok(pl.pin:GetParent() == pl.pin.wrap and pl.body:GetParent() == pl.pin.wrap, "a tall preview scrolls with the options, above them")
    else
      ok(pl and pl.pin and pl.pin.octoPinned and pl.pin:GetParent() == pl.frame, "the preview is pinned at the top of the page")
      local top = pl.frame.points and pl.frame.points[1]
      ok(top and top[1] == "TOPLEFT" and top[5] < -40, "the options scroll below it (" .. tostring(top and top[5]) .. ")")
      ok(pfUI.octoui.W.Viewport(pl.pin) == nil, "nothing cuts the pinned strip off")
    end
    -- every part of the preview has its card (one card per part)
    local missing = {}
    for what, t in pairs(pfUI.plates.GO or {}) do
      if not pfUI.plates.OpenSection(t[1], t[2]) then table.insert(missing, what .. " -> " .. t[2]) end
    end
    ok(table.getn(missing) == 0, "every preview part opens its own card (" .. table.concat(missing, ", ") .. ")")
    -- a part's options card lights up itself (cut off by the page's scrolling)
    -- (12 Dec 2026) raid marks have one page: Art & Extras > Raid marks
    local c = pfUI.plates.OpenSection and pfUI.plates.OpenSection("artmarks", "On nameplates")
    ok(c and c.card, "Raid mark card opened from the preview")
    if c then
      pfUI.octoui.W.Flash(c.card)
      ok(c.card.octoFlash and c.card.octoFlash:IsShown() and c.card.octoFlash:GetParent() == c.card, "the card itself lights up")
    end
    -- the looks live on Look and size, not General; sizes sit right under them
    ok(pfUI.plates.OpenSection("nplook", "Looks") and O.pages.npgeneral.tabs.cur == "look", "Looks card is on the Look tab of Look (the old Look and size key still finds it)")
    local cp = pfUI_config.plates
    local was = { cp.size_enemynpc, cp.size_enemyplayer, cp.size_friendlynpc, cp.size_friendlyplayer, cp.sizematch }
    cp.size_friendlynpc = "125"
    pfUI.plates.lastSize = "size_friendlynpc"
    pfUI.plates.MatchSizes()
    ok(cp.size_enemynpc == "125" and cp.size_enemyplayer == "125" and cp.size_friendlyplayer == "125", "Match all sizes copies the one changed last")
    local sizeSlider
    for _, e in ipairs(pfUI.octoui.W.index) do
      if e.page == pl and e.label == "Enemy players" then sizeSlider = e end
    end
    ok(sizeSlider, "the size sliders are on Look and size")
    cp.size_enemynpc, cp.size_enemyplayer, cp.size_friendlynpc, cp.size_friendlyplayer, cp.sizematch = unpack(was)
    pfUI.plates.lastSize = nil
    pfUI.gui:Hide()
  end

  -- a text's spot is only as big as its words, so the bar under it can be picked
  if pfUI.plates and pfUI.plates.previews and pfUI.plates.previews[1] then
    local g = pfUI.plates.previews[1]
    local txt = g.nameplate.health.text
    local th = txt.hots and txt.hots[g]
    local bh = g.nameplate.health.hots and g.nameplate.health.hots[g]
    ok(th and bh and th.fit and th:GetWidth() < 60, "health text spot fits its words (" .. tostring(th and th:GetWidth()) .. " px)")
  end

  -- the cast bar's spot answers between casts
  local P = pfUI.plates
  if P and P.previews and P.previews[1] then
    local cb = P.previews[1].nameplate.castbar
    local hot = cb.hots and cb.hots[P.previews[1]]
    ok(hot and hot.always, "the cast bar can be clicked even between casts")
  end

  -- phase 4: animations and rules
  local Fx = P and P.Fx
  ok(Fx and Fx.Play and Fx.Rules, "nameplate animations and rules loaded")
  if Fx and P.previews and P.previews[1] then
    local plate = P.previews[1].nameplate
    local o = plate.octo
    local now = GetTime()
    -- (11 Nov 2026) pop / bounce resized the plate every frame (health drawn full / empty): now the flash
    Fx.Play(o, "pop", now)
    ok(o.anim == "flash" and Fx.Scale(plate, o, now + .09) == 1, "a saved pop plays the white flash, the plate keeps its size")
    o.anim = nil
    ok(table.getn(Fx.ANIMS) == 2, "only None and Flash white are offered")
    -- (10 Nov 2026, user, arenas: the health "would show for a split second that the health was full") the fill
    -- shown is drawn from the value, never the game's own fill: through a pop and a resize it stays 40%
    do
      local hb = plate.health
      -- (11 Nov 2026) off in game for now: the game's own fill shows
      local enable0 = pfUI_config.plates.enable
      pfUI_config.plates.enable = "1"
      P.Fill(plate)
      ok(hb:GetStatusBarTexture() == nil or hb:GetStatusBarTexture():GetAlpha() == 1, "own fill off: the game's fill shows")
      P.OWNFILL = true
      local keepW, keepV, keepEn = hb:GetWidth(), hb:GetValue(), enable0
      local _, keepMax = hb:GetMinMaxValues()
      pfUI_config.plates.enable = "1"
      if not hb:GetStatusBarTexture() then hb:SetStatusBarTexture(pfUI_DIR .. "img\\bar") end
      hb:SetWidth(120)
      hb:SetMinMaxValues(0, 100)
      hb:SetValue(40)
      local ob = plate.original and plate.original.healthbar
      local obV, obMin, obMax
      if ob then
        obV = ob:GetValue()
        obMin, obMax = ob:GetMinMaxValues()
        ob:SetMinMaxValues(0, 100)
        ob:SetValue(40)
      end
      P.Fill(plate)
      local f, own = o.fill, hb:GetStatusBarTexture()
      ok(f and f:IsShown() and math.abs(f:GetWidth() - 48) < .01, "health 40%: the fill is 40% of the bar (" .. tostring(f and f:GetWidth()) .. ")")
      ok(own:GetAlpha() == 0 and f:GetTexture() == own:GetTexture(), "the game's own fill is hidden, its texture used")
      Fx.Play(o, "pop", GetTime())
      P.Tick(plate)
      hb:SetWidth(150)
      P.Tick(plate)
      ok(math.abs(f:GetWidth() - 60) < .01, "a pop / bigger target plate: still 40% (" .. tostring(f:GetWidth()) .. ")")
      hb:SetStatusBarColor(.9, .1, .1, 1)
      hb:SetValue(0)
      P.Fill(plate)
      ok(not f:IsShown(), "no health: no fill")
      hb:SetValue(100)
      P.Fill(plate)
      ok(math.abs(f:GetWidth() - 150) < .01, "full health: the whole bar")
      -- (11 Nov 2026) never an empty bar: no width yet -> the game's fill stays on
      hb:SetWidth(0)
      P.Fill(plate)
      ok(not f:IsShown() and own:GetAlpha() == 1, "bar with no width yet: the game's fill shows, ours waits")
      hb:SetWidth(150)
      local realGet, keepPath = own.GetTexture, o.barPath
      own.GetTexture = function() return nil end
      o.barPath = nil
      P.Fill(plate)
      ok(not f:IsShown() and own:GetAlpha() == 1, "bar picture unknown: the game's fill shows, ours waits")
      o.barPath = pfUI_DIR .. "img\\bar"
      P.Fill(plate)
      ok(f:IsShown() and own:GetAlpha() == 0, "picture from the plate's own setting when the bar does not say")
      own.GetTexture, o.barPath = realGet, keepPath
      pfUI_config.plates.enable = "0"
      P.Fill(plate)
      ok(not f:IsShown() and own:GetAlpha() == 1, "Octo plates off: the game's fill is back")
      o.anim = nil
      pfUI_config.plates.enable = keepEn
      if ob then ob:SetMinMaxValues(obMin or 0, obMax or 100) ob:SetValue(obV or 100) end
      hb:SetWidth(keepW)
      hb:SetMinMaxValues(0, keepMax or 100)
      hb:SetValue(keepV or 100)
      P.OWNFILL = nil
      P.Fill(plate)
    end
    -- your crit on it animates its plate
    local pname = plate.original.name:GetText()
    Fx.seen[plate] = GetTime()
    Fx.OnCrit(pname)
    ok(o.anim == pfUI_config.plates.animcrit, "your crit on " .. tostring(pname) .. " plays its animation")
    o.anim = nil
    ok(Fx.CritTarget("CHAT_MSG_SPELL_SELF_DAMAGE", "Your Fireball crits Hogger for 500 Fire damage.") == "Hogger",
      "a crit line names who was crit")
    -- a rule: names with that word grow and turn orange
    local r1, r2 = pfUI_config.plates.rule1, pfUI_config.plates.rule2
    r1.on, r1.when, r1.value, r1.effect, r1.size = "1", "name", string.sub(pname or "x", 1, 3), "bigger", "150"
    r2.on, r2.when, r2.value, r2.effect, r2.color = "1", "name", pname or "x", "color", "1,0.5,0,1"
    o.fxAt = 0
    Fx.Tick(plate, o, GetTime())
    ok(o.fx and o.fx.scale == 1.5 and o.fx.color, "rules match by name: bigger and coloured")
    local cr2, cg2 = plate.health:GetStatusBarColor()
    ok(math.abs((cr2 or 0) - 1) < .01 and math.abs((cg2 or 0) - .5) < .01, "the rule's colour is on the bar")
    r1.when, r1.value = "health", "200"
    o.fxAt = 0
    Fx.Rules(plate, o, GetTime())
    ok(o.fx and o.fx.scale == 1.5, "health below 200%: always true")
    r1.on, r2.on = "0", "0"
    o.fxAt = 0
    Fx.Tick(plate, o, GetTime())
    ok(not o.fx, "rules off: nothing")
  end

  -- everything back as it came
  if P and P.ResetAll then
    pfUI_config.plates.size_target = "150"
    pfUI_config.plates.castoffx = "40"
    pfUI_config.nameplates.width = "200"
    P.ResetAll()
    ok(pfUI_config.plates.size_target == "110" and pfUI_config.plates.castoffx == "0" and pfUI_config.nameplates.width == "130"
      and P.CurrentLook() == "plater", "Reset everything: as it came, with the Plater look")
  end
end

-- ---------------------------------------------------------------- Key Map

do
  local KM = pfUI.keymap
  ok(KM ~= nil, "Key Map module")
  if KM then
    ok(KM.SlotOf("ACTIONBUTTON5") == 5 and KM.SlotOf("MULTIACTIONBAR1BUTTON2") == 62
      and KM.SlotOf("MULTIACTIONBAR3BUTTON12") == 36 and KM.SlotOf("TOGGLEBACKPACK") == nil, "binding -> action slot")
    ok(KM.CommandOf(62) == "MULTIACTIONBAR1BUTTON2" and KM.CommandOf(7) == "ACTIONBUTTON7", "action slot -> binding")
    for _, l in ipairs(KM.LAYOUTS) do
      local rows = KM.Rows(l.key)
      ok(table.getn(rows) == 7, l.key .. " keyboard has its rows")
    end
    -- a pretend binding table
    local binds = { ["1"] = "ACTIONBUTTON1", ["2"] = "ACTIONBUTTON2", Q = "TOGGLEBACKPACK" }
    local saved = { SetBinding, GetBindingAction, GetBindingKey, SaveBindings, HasAction, GetActionTexture, PlaceAction }
    _G.SetBinding = function(k, a) binds[k] = a end
    _G.GetBindingAction = function(k) return binds[k] or "" end
    _G.GetBindingKey = function(a) for k, v in pairs(binds) do if v == a then return k end end end
    _G.SaveBindings = function() end
    local actions = { [1] = "Interface\\Icons\\Spell_Fire_FlameBolt", [3] = "Interface\\Icons\\INV_Misc_Gear_01" }
    _G.HasAction = function(s) return actions[s] ~= nil end
    _G.GetActionTexture = function(s) return actions[s] end
    local placed
    _G.PlaceAction = function(s) placed = s end
    KM:Toggle()
    ok(KM.frame and KM.frame:IsShown(), "/keymap opens the Key Map")
    local function Cell(key)
      for _, c in ipairs(KM.cells) do if c.key == key and c:IsShown() then return c end end
    end
    local one, two, q = Cell("1"), Cell("2"), Cell("Q")
    ok(one and one.icon:IsShown(), "a key on an action button shows the spell's icon")
    ok(q and q.what.text and q.what.text ~= "", "a key with another binding shows its name")
    -- pick up 1, put it on 2: they swap
    Mock.Run(one, "OnClick", "LeftButton")
    ok(KM.picked == "1", "left-click picks a binding up")
    Mock.Run(two, "OnClick", "LeftButton")
    ok(binds["2"] == "ACTIONBUTTON1" and binds["1"] == "ACTIONBUTTON2", "clicking another key swaps them")
    Mock.Run(q, "OnClick", "RightButton")
    ok(binds.Q == nil, "right-click unbinds")
    -- unbound abilities: slot 3 has a spell and no key
    local list = KM.Unbound()
    ok(table.getn(list) == 1 and list[1] == 3, "unbound ability found on the bars")
    KM.ability = 3
    Mock.Run(q, "OnClick", "LeftButton")
    ok(binds.Q == "ACTIONBUTTON3", "an unbound ability goes onto the clicked key")
    -- a spell dropped on an action button key goes onto its button
    ok(KM.Drop("1") and placed == 2, "dropping on an action button key places it there (" .. tostring(placed) .. ")")
    -- the Shift layer
    Mock.Run(Cell(nil) or KM.cells[1], "OnShow")
    for _, c in ipairs(KM.cells) do
      if c.modifier == "SHIFT" then Mock.Run(c, "OnClick", "LeftButton") break end
    end
    ok(KM.layer == "SHIFT-", "clicking Shift shows the Shift layer")
    KM.frame:Hide()
    _G.SetBinding, _G.GetBindingAction, _G.GetBindingKey, _G.SaveBindings, _G.HasAction, _G.GetActionTexture, _G.PlaceAction =
      saved[1], saved[2], saved[3], saved[4], saved[5], saved[6], saved[7]
  end
end

-- ---------------------------------------------------------------- where you are, map hiding, UI layouts

do
  local X, L = pfUI.context, pfUI.layouts
  ok(X and X.Zone and L and L.Switch, "context and layouts are there")
  if X and L then
    local bf, ii = GetBattlefieldStatus, IsInInstance
    local inBG, inRaid = false, false
    _G.GetBattlefieldStatus = function() return inBG and "active" or "none" end
    _G.IsInInstance = function() if inRaid then return 1, "raid" end return nil end
    ok(X.Zone() == "world", "open world")
    inRaid = true
    ok(X.Zone() == "raid", "a raid")
    inRaid, inBG = false, true
    ok(X.Zone() == "bg", "a battleground")
    -- this server's arenas: battlefield "active", IsInInstance "pvp" (never "arena"); the zone name decides
    do
      local stub, realZone = IsInInstance, GetRealZoneText
      local zone, kind = "Orgrimmar", "none"
      _G.GetRealZoneText = function() return zone end
      _G.IsInInstance = function() if kind == "none" then return nil, "none" end return 1, kind end
      inBG = true
      for _, name in ipairs({ "Blood Ring", "Lordaeron Arena", "Sunstrider Court" }) do
        zone, kind = name, "pvp"
        ok(X.Zone() == "arena", name .. " is an arena, though the status is active and the kind pvp")
      end
      inBG = false
      ok(X.Zone() == "arena", "an arena by kind pvp alone")
      inBG, kind = true, "none"
      ok(X.Zone() == "arena", "an arena by the active battlefield alone")
      zone, kind = "Warsong Gulch", "pvp"
      ok(X.Zone() == "bg", "any other pvp zone stays a battleground")
      inBG = false
      ok(X.Zone() == "bg", "also by kind pvp alone")
      zone, kind = "Orgrimmar", "arena"
      ok(X.Zone() == "arena", "a client that does say arena still counts")
      zone, kind = "Blood Ring", "none"
      ok(X.Zone() == "world", "after a match: the arena's name, kind none, no battlefield = the open world")
      -- the way in: the old zone name with kind pvp for half a second; the 2 s poll puts it right
      local told = {}
      X.listeners.testarena = function(z, old) table.insert(told, tostring(old) .. ">" .. z) end
      zone, kind, inBG = "Orgrimmar", "none", false
      X.Check()
      kind, inBG = "pvp", true
      X.Check()
      ok(X.zone == "bg", "the old zone name still reads as a battleground on the way in")
      -- (the poll runs on libclient.Every since 17 Nov 2026: one run starts its 2 s)
      Mock.now = Mock.now + 2.1
      Mock.Run(X.ev, "OnUpdate", 2.1)
      zone = "Blood Ring"
      Mock.now = Mock.now + 1.5
      ok(X.zone == "bg" and X.ev.octoJob and X.ev.octoJob.secs == 2, "the poll runs every 2 s")
      Mock.now = Mock.now + 0.6
      Mock.Run(X.ev, "OnUpdate", 0.6)
      ok(X.zone == "arena" and told[table.getn(told)] == "bg>arena", "the 2 s poll corrects it to arena (" .. tostring(X.zone) .. ")")
      -- so arenas go by their own map setting, not the battleground's
      local map = pfUI.minimap
      if map then
        pfUI_config.mapauto.bg, pfUI_config.mapauto.arena, pfUI_config.mapauto.tell = "1", "0", "0"
        map:Show()
        X.ApplyMap()
        ok(map:IsShown(), "the battleground setting does not hide the minimap in an arena")
        pfUI_config.mapauto.bg, pfUI_config.mapauto.arena = "0", "1"
        X.ApplyMap()
        ok(not map:IsShown(), "the arena setting does")
        pfUI_config.mapauto.arena = "0"
      end
      X.listeners.testarena = nil
      zone, kind, inBG = "Orgrimmar", "none", false
      X.Check()
      if map then ok(map:IsShown(), "and the minimap comes back on leaving") end
      _G.IsInInstance, _G.GetRealZoneText = stub, realZone
      inBG = true
    end
    -- the minimap hides by itself in battlegrounds and comes back after
    local map = pfUI.minimap
    if map then
      pfUI_config.mapauto.bg, pfUI_config.mapauto.tell = "1", "0"
      inBG = false X.Check()
      map:Show()
      inBG = true X.Check()
      ok(not map:IsShown(), "the minimap hides in a battleground")
      inBG = false X.Check()
      ok(map:IsShown(), "and comes back in the open world")
      pfUI_config.mapauto.bg = "0"
    end
    -- layouts keep their own frame places
    local s = L.Store()
    local wasPos, wasCur, wasAuto = pfUI_config.position, s.current, s.auto
    s.current = "Normal"
    s.saved = {}
    pfUI_config.position = { pfTestFrameA = { anchor = "CENTER", xpos = 10, ypos = 10 } }
    L.Switch("Raid")
    ok(s.current == "Raid" and pfUI_config.position.pfTestFrameA and pfUI_config.position.pfTestFrameA.xpos == 10,
      "a new layout starts as a copy of the one you were in")
    pfUI_config.position.pfTestFrameA.xpos = 99
    L.Switch("Normal")
    ok(pfUI_config.position.pfTestFrameA.xpos == 10, "Normal keeps its own places")
    L.Switch("Raid")
    ok(pfUI_config.position.pfTestFrameA.xpos == 99, "Raid keeps what was arranged in it")
    -- every setting is the layout's own (user, 25 Oct 2026: "ANY MENU SELECTION ANYTHING")
    do
      local m = pfUI_config.meters
      local was = m.win1 and m.win1.width
      if m.win1 then
        m.win1.width = "333"
        L.Switch("Normal")
        m.win1.width = "222"
        L.Switch("Raid")
        ok(m.win1.width == "333", "a meter window's size is kept in each layout (" .. tostring(m.win1.width) .. ")")
        L.Switch("Normal")
        ok(m.win1.width == "222" and pfUI_config.meters == m, "and the other layout's, filled into the same settings table")
        L.Switch("Raid")
        m.win1.width = was
      end
      local needs = L.ApplyCfg({ octotestpart = { a = "1" } })
      ok(table.getn(needs) == 1 and needs[1] == "octotestpart", "a part that cannot change live is noted (no question asked)")
      pfUI_config.octotestpart = nil
      local M = pfUI.meters
      if M and M.windows and M.AddWindow then
        local n = table.getn(M.windows)
        L.ApplyCfg({ meters = { windows = tostring(n + 1) } })
        ok(table.getn(M.windows) == n + 1, "a layout with one more meter window makes it at once")
        L.ApplyCfg({ meters = { windows = tostring(n) } })
        ok(table.getn(M.windows) == n, "and one fewer takes it away")
      end
    end
    -- a meter window stays where it was put, in each layout (user, 25 Oct 2026)
    do
      local M = pfUI.meters
      local SaveMovable = pfUI.api.SaveMovable
      local w = M and M.windows and M.windows[1]
      if w and w.free then
        w:ClearAllPoints()
        w:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", 300, 500)
        SaveMovable(w)
        L.Switch("Normal")
        w:ClearAllPoints()
        w:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", 600, 200)
        SaveMovable(w)
        L.Switch("Raid")
        local function XY() local p = { w:GetPoint() } if type(p[2]) == "number" then return p[2], p[3] end return p[4], p[5] end
        local x, y = XY()
        ok(x == 300 and y == 500, "a meter window goes back where it was in Raid (" .. tostring(x) .. ", " .. tostring(y) .. ")")
        L.Switch("Normal")
        x, y = XY()
        ok(x == 600 and y == 200, "and where it was in Normal (" .. tostring(x) .. ", " .. tostring(y) .. ")")
        L.Switch("Raid")
      end
    end
    -- the on-screen buttons keep one place in every layout (user, 25 Oct 2026)
    pfUI_config.position.pfGearButton = { anchor = "CENTER", xpos = 77, ypos = 5 }
    L.Switch("Normal")
    ok(pfUI_config.position.pfGearButton and pfUI_config.position.pfGearButton.xpos == 77, "the gear button stays put when the layout changes")
    pfUI_config.position.pfGearButton.xpos = 88
    L.Switch("Raid")
    ok(pfUI_config.position.pfGearButton.xpos == 88 and pfUI_config.position.pfTestFrameA.xpos == 99, "moved in one layout, it is there in the others")
    pfUI_config.position.pfGearButton = nil
    -- each layout keeps its own spells (user, 24 Oct 2026): a made-up action bar
    do
      local bar, cursor = { [1] = { t = "spell", name = "Smite", rank = "Rank 2" } }, nil
      local book = { { "Smite", "Rank 1" }, { "Smite", "Rank 2" }, { "Psychic Scream", "Rank 1" } }
      local saved = { HasAction, GetActionText, GetSpellName, PickupSpell, PlaceAction, PickupAction, ClearCursor, GetActionInfo }
      local km = pfUI.keymap and pfUI.keymap.ActionSpell
      _G.HasAction = function(s) return bar[s] ~= nil end
      _G.GetActionText = function(s) return bar[s] and bar[s].t == "macro" and bar[s].name or nil end
      _G.GetActionInfo = nil
      _G.GetSpellName = function(i) local b = book[i] if b then return b[1], b[2] end end
      _G.PickupSpell = function(i) cursor = { t = "spell", name = book[i][1], rank = book[i][2] } end
      _G.PlaceAction = function(s) local old = bar[s] bar[s] = cursor cursor = old end
      _G.PickupAction = function(s) cursor = bar[s] bar[s] = nil end
      _G.ClearCursor = function() cursor = nil end
      if pfUI.keymap then pfUI.keymap.ActionSpell = function(s) if bar[s] then return bar[s].name, bar[s].rank end end end
      local cur = s.current
      local otherName = cur == "Normal" and "PvP" or "Normal"
      -- (9 Nov 2026, players' keys "dropping or resetting") not ticked = the bars are never touched
      local was1, was2 = s.saved[cur] and s.saved[cur].ownbars, s.saved[otherName] and s.saved[otherName].ownbars
      if s.saved[cur] then s.saved[cur].ownbars = nil end
      if s.saved[otherName] then s.saved[otherName].ownbars = nil end
      L.Switch(otherName)
      bar[1] = { t = "spell", name = "Psychic Scream", rank = "Rank 1" }
      bar[2] = { t = "spell", name = "Smite", rank = "Rank 1" }
      L.Switch(cur)
      ok(bar[1].name == "Psychic Scream" and bar[2] and bar[2].name == "Smite", "Its own spells not ticked: switching layouts leaves the bars alone")
      L.Switch(otherName)
      ok(bar[1].name == "Psychic Scream" and bar[2], "...both ways")
      L.Switch(cur)
      -- ticked: each layout's own spells
      s.saved[cur].ownbars, s.saved[otherName].ownbars = "1", "1"
      bar[1], bar[2] = { t = "spell", name = "Smite", rank = "Rank 2" }, nil
      L.Switch(otherName)                                     -- the layout left keeps Smite on slot 1
      local other = s.current
      bar[1] = { t = "spell", name = "Psychic Scream", rank = "Rank 1" }
      bar[3] = { t = "spell", name = "Smite", rank = "Rank 1" }
      L.Switch(cur)
      ok(bar[1] and bar[1].name == "Smite" and bar[1].rank == "Rank 2", "switching back puts that layout's spell back, rank too")
      ok(bar[3] and bar[3].name == "Smite", "a slot the layout has nothing saved for is never emptied")
      L.Switch(other)
      ok(bar[1] and bar[1].name == "Psychic Scream", "and the other layout's spell on the other layout")
      -- the same spell at another rank (learned since) stays; a slot that cannot be read stays
      L.Switch(cur)
      bar[1] = { t = "spell", name = "Psychic Scream", rank = "Rank 2" }
      L.Switch(other)                                         -- (saved there: Psychic Scream Rank 1)
      ok(bar[1].rank == "Rank 2", "a rank learned since is never put back to the old one")
      local tipWas = pfUI.keymap and pfUI.keymap.ActionSpell
      if pfUI.keymap then pfUI.keymap.ActionSpell = function() return nil end end
      bar[4] = { t = "item", name = "Unknown" }
      ok(L.PutSlot(4, { t = "spell", name = "Smite", rank = "Rank 1" }) and bar[4].name == "Unknown", "a slot whose action cannot be read now is left alone")
      if pfUI.keymap then pfUI.keymap.ActionSpell = tipWas end
      L.Switch(cur)
      s.saved[cur].ownbars, s.saved[otherName].ownbars = was1, was2
      _G.HasAction, _G.GetActionText, _G.GetSpellName, _G.PickupSpell, _G.PlaceAction, _G.PickupAction, _G.ClearCursor, _G.GetActionInfo =
        saved[1], saved[2], saved[3], saved[4], saved[5], saved[6], saved[7], saved[8]
      if pfUI.keymap then pfUI.keymap.ActionSpell = km end
    end
    -- your own layouts (user, 25 Oct 2026: "add option to add more profiles")
    do
      local specs = pfUI_config.gear and pfUI_config.gear.specs
      if pfUI_config.gear then pfUI_config.gear.specs = { ["1"] = { name = "Holy", layout = "Arena", bars = { Arena = {} } } } end
      local n = table.getn(L.NAMES)
      ok(L.New("Arena") == "Arena" and table.getn(L.NAMES) == n + 1 and L.NAMES[n + 1] == "Arena", "a new layout joins the list")
      ok(L.New("Arena") == nil, "two layouts cannot share a name")
      ok(s.saved.Arena and s.saved.Arena.pos, "it starts as a copy of the layout you are in")
      local r1, g1 = L.Color("Arena")
      ok(r1 and g1 and L.Hex("Arena") and L.Icon("Arena"), "it has a colour and a picture")
      s.byzone.arena = "Arena"
      ok(L.Rename("Arena", "Duels") == "Duels" and L.Has("Duels") and not L.Has("Arena") and s.byzone.arena == "Duels",
        "renaming keeps it in the list and in the automatic places")
      if pfUI_config.gear then
        local sp = pfUI_config.gear.specs["1"]
        ok(sp.layout == "Duels" and sp.bars.Duels and not sp.bars.Arena, "a talent spec using it follows the new name")
      end
      local cur = s.current
      L.Switch("Duels")
      ok(L.Delete("Duels") == nil, "the layout you are in cannot be deleted")
      L.Switch(cur)
      ok(L.Delete("Duels") and not L.Has("Duels") and table.getn(L.NAMES) == n and s.byzone.arena == "", "deleting takes it out everywhere")
      if pfUI_config.gear then
        ok(pfUI_config.gear.specs["1"].layout == "", "and talent specs that used it keep the layout they are in")
        pfUI_config.gear.specs = specs
      end
      local pg, pe = pcall(function() pfUI.octoui.Options:Page("layouts") end)
      ok(pg, "the layouts page builds with its tiles: " .. tostring(pe))
    end
    -- automatic: a battleground puts PvP on
    s.auto = "1"
    inBG = false X.Check()
    inBG = true X.Check()
    ok(s.current == "PvP", "entering a battleground switches to PvP (" .. tostring(s.current) .. ")")
    s.auto = wasAuto
    local pg, pe = pcall(function() pfUI.octoui.Options:Page("layouts") end)
    ok(pg, "the UI layouts page builds: " .. tostring(pe))
    pg, pe = pcall(function() pfUI.octoui.Options.pages.mmmap = nil pfUI.octoui.Options:Page("mmmap") end)
    ok(pg, "the Minimap page builds with its Hide by itself card: " .. tostring(pe))
    pfUI_config.position, s.current = wasPos, wasCur
    _G.GetBattlefieldStatus, _G.IsInInstance = bf, ii
    inBG = false
  end
end

-- ---------------------------------------------------------------- Key Map: spell ranks

do
  local KM = pfUI.keymap
  if KM then
    local book = { { "Fireball", "Rank 1" }, { "Frostbolt", "Rank 1" }, { "Fireball", "Rank 2" }, { "Fireball", "Rank 3" } }
    local saved = { GetSpellName, KM.ActionSpell, PickupSpell, PlaceAction, ClearCursor }
    _G.GetSpellName = function(i) local s = book[i] if s then return s[1], s[2] end end
    KM.ActionSpell = function(slot) if slot == 5 then return "Fireball", "Rank 1" end end
    local ranks = KM.SpellRanks("Fireball")
    ok(table.getn(ranks) == 3 and ranks[3][1] == 4 and ranks[3][2] == "Rank 3", "every rank of a spell found in the spellbook")
    local picked, placed, done
    _G.PickupSpell = function(i) picked = i end
    _G.PlaceAction = function(s) placed = s end
    _G.ClearCursor = function() end
    local anchor = CreateFrame("Button", nil, UIParent)
    ok(KM.PickRank(5, anchor, function() done = true end) and KM.rankMenu and KM.rankMenu:IsShown(),
      "a spell with several ranks asks which one")
    -- the menu lists highest first, under a heading; pick Rank 2 (spellbook index 3)
    local entry
    for _, e in ipairs({ KM.rankMenu:GetChildren() }) do if e.key == 3 then entry = e end end
    ok(entry ~= nil, "each rank is in the menu")
    if entry then Mock.Run(entry, "OnClick", "LeftButton") end
    ok(picked == 3 and placed == 5 and done, "the chosen rank goes on the button, then it is picked")
    KM.ActionSpell = function() return "Frostbolt", "Rank 1" end
    done = nil
    ok(not KM.PickRank(6, anchor, function() done = true end) and done, "one rank: no question")
    _G.GetSpellName, KM.ActionSpell, _G.PickupSpell, _G.PlaceAction, _G.ClearCursor = saved[1], saved[2], saved[3], saved[4], saved[5]
  end
end

-- ---------------------------------------------------------------- Key Bindings

do
  local KB = pfUI.keybinds
  ok(KB ~= nil, "Key Bindings module")
  if KB then
    local list = { "HEADER_MOVEMENT", "MOVEFORWARD", "JUMP", "HEADER_BLANK2", "TOGGLEAUTORUN",
                   "HEADER_ACTIONBAR", "ACTIONBUTTON1", "HEADER_RAID_TARGET", "RAIDTARGET8" }
    local binds = { W = "MOVEFORWARD", SPACE = "JUMP", ["1"] = "ACTIONBUTTON1" }
    local saved = { GetNumBindings, GetBinding, GetBindingKey, GetBindingAction, SetBinding, SaveBindings }
    _G.GetNumBindings = function() return table.getn(list) end
    _G.GetBinding = function(i) return list[i] end
    _G.GetBindingKey = function(a)
      local ks = {}
      for k, v in pairs(binds) do if v == a then table.insert(ks, k) end end
      table.sort(ks)
      return ks[1], ks[2]
    end
    _G.GetBindingAction = function(k) return binds[k] or "" end
    _G.SetBinding = function(k, a) binds[k] = a end
    _G.SaveBindings = function() end
    _G.BINDING_HEADER_MOVEMENT = "Movement Keys"
    local secs = KB.Read()
    ok(table.getn(secs) == 3 and secs[1].name == "Movement Keys" and table.getn(secs[1].rows) == 3,
      "categories read from the game's list (BLANK joins the one before)")
    ok(secs[3].raid and KB.Icon(secs[3], "RAIDTARGET8") ~= nil, "raid mark rows show the mark")
    pfUI.octoui.Store().kbFold = {}
    KB:Toggle()
    local shown = 0
    for _, r in ipairs(KB.rows) do if r:IsShown() then shown = shown + 1 end end
    ok(KB.frame:IsShown() and table.getn(KB.heads) == 3 and shown == 0, "/keybinds opens with every category folded")
    KB.heads[1]:Click()
    shown = 0
    for _, r in ipairs(KB.rows) do if r:IsShown() then shown = shown + 1 end end
    ok(shown == 3, "opening Movement shows its commands (" .. shown .. ")")
    -- bind JUMP's second key
    local jump
    for _, r in ipairs(KB.rows) do if r.cmd == "JUMP" and r:IsShown() then jump = r end end
    ok(jump ~= nil, "a row per command")
    if jump then
      Mock.Run(jump.k2, "OnClick", "LeftButton")
      ok(KB.waiting and KB.waiting.cmd == "JUMP", "clicking a key box waits for a key")
      KB.Pressed("SHIFT")
      ok(KB.waiting ~= nil, "a modifier alone does not bind")
      KB.Pressed("NUMPAD0")
      ok(binds.NUMPAD0 == "JUMP" and binds.SPACE == "JUMP", "the key goes onto key 2, key 1 stays")
      Mock.Run(jump.k1, "OnClick", "LeftButton")
      KB.Pressed("W")
      ok(binds.W == "JUMP", "taking a key from another command")
      Mock.Run(jump.k1, "OnClick", "RightButton")
      local k1 = GetBindingKey("JUMP")
      ok(k1 ~= "NUMPAD0" or binds.NUMPAD0 == "JUMP", "right-click clears a box")
    end
    -- fold a category, search
    KB.heads[1]:Click()
    shown = 0
    for _, r in ipairs(KB.rows) do if r:IsShown() then shown = shown + 1 end end
    ok(shown == 0, "folding Movement hides its rows (" .. shown .. " left)")
    KB.find:SetText("autorun")
    shown = 0
    for _, r in ipairs(KB.rows) do if r:IsShown() then shown = shown + 1 end end
    ok(shown == 1, "search keeps the matching command (" .. shown .. ")")
    KB.find:SetText("")
    KB.frame:Hide()
    -- the Key Map's All bindings tab: the same categories, folded; drag a command onto a key
    local KM = pfUI.keymap
    if KM then
      KM.Store().tab = "all"
      KM.Store().open = {}
      KM.Store().hidePanel = nil
      KM.layer, KM.locked = "", ""
      KM:Toggle()
      ok(KM.listScroll:IsShown() and KM.listHeads[1] and KM.listHeads[1]:IsShown(), "All bindings tab lists the categories")
      local rowsShown = 0
      for _, r in ipairs(KM.listRows) do if r:IsShown() then rowsShown = rowsShown + 1 end end
      ok(rowsShown == 0, "categories start folded")
      KM.listHeads[1]:Click()
      local jumpRow
      for _, r in ipairs(KM.listRows) do if r:IsShown() and r.cmd == "JUMP" then jumpRow = r end end
      ok(jumpRow ~= nil, "opening one lists its commands")
      if jumpRow then
        -- drag JUMP onto F: picture follows, let go over the F key
        local fcell
        for _, c in ipairs(KM.cells) do if c.key == "F" then fcell = c end end
        local mo = MouseIsOver
        _G.MouseIsOver = function(fr) return fr == fcell end
        Mock.Run(jumpRow, "OnDragStart")
        ok(KM.ghost and KM.ghost:IsShown(), "dragging shows the picture")
        Mock.Run(jumpRow, "OnDragStop")
        _G.MouseIsOver = mo
        ok(binds.F == "JUMP" and not KM.ghost:IsShown(), "let go over a key: bound (" .. tostring(binds.F) .. ")")
        -- click, then click a key
        Mock.Run(jumpRow, "OnMouseDown")
        Mock.Run(jumpRow, "OnClick", "LeftButton")
        ok(KM.command == "JUMP", "clicking a command picks it")
        local qcell
        for _, c in ipairs(KM.cells) do if c.key == "Q" then qcell = c end end
        Mock.Run(qcell, "OnClick", "LeftButton")
        ok(binds.Q == "JUMP" and KM.command == nil, "then clicking a key binds it")
      end
      -- the Unbound tab
      KM.tabs[1]:Click()
      ok(not KM.listScroll:IsShown(), "Unbound tab hides the list")
      KM.frame:Hide()
    end
    _G.GetNumBindings, _G.GetBinding, _G.GetBindingKey, _G.GetBindingAction, _G.SetBinding, _G.SaveBindings =
      saved[1], saved[2], saved[3], saved[4], saved[5], saved[6]
  end
end

-- ---------------------------------------------------------------- pfUI Octo or Blizzard, per section

do
  local BZ = pfUI.blizz
  ok(BZ and BZ.S and BZ.snap[PlayerFrame], "the Blizzard switch noted Blizzard's frames before UpsiUI")
  ok(BZ and BZ.GROUPS and BZ.snap[MinimapBorderTop], "the switch module ran to the end (textures noted too)")
  if BZ then
    BZ.Ready()
    ok(BZ.ready and BZ.globals.ToggleBackpack.octo, "UpsiUI's own functions noted after every module ran")
    -- every section switches both ways without an error
    for id, s in pairs(BZ.S) do
      ok(BZ.Set(id, "blizz") and pfUI_config.blizz[id] == "1", id .. ": to Blizzard's")
      ok(BZ.Set(id, "octo") and pfUI_config.blizz[id] == "0", id .. ": back to UpsiUI's")
    end
    -- unit frames: pfUI's out of sight, the game's player frame listening again
    local pf = pfUI.uf and pfUI.uf.player
    BZ.Set("unitframes", "blizz")
    ok(pf and pf:GetParent() == BZ.hider and PlayerFrame:IsShown(), "Blizzard unit frames: UpsiUI's player frame away, the game's shown")
    BZ.Set("unitframes", "octo")
    ok(pf:GetParent() ~= BZ.hider and not PlayerFrame:IsShown(), "and back")
    -- the minimap goes home and comes back
    BZ.Set("minimap", "blizz")
    ok(Minimap:GetParent() ~= pfUI.minimap and pfUI.minimap:GetParent() == BZ.hider, "Blizzard minimap: out of UpsiUI's frame")
    BZ.Set("minimap", "octo")
    ok(Minimap:GetParent() == pfUI.minimap and pfUI.minimap:GetParent() ~= BZ.hider, "and back in UpsiUI's")
    -- bags: the game's functions, then pfUI's
    BZ.Set("bags", "blizz")
    ok(_G.ToggleBackpack == BZ.globals.ToggleBackpack.blizz, "Blizzard bags: the game's ToggleBackpack")
    BZ.Set("bags", "octo")
    ok(_G.ToggleBackpack == BZ.globals.ToggleBackpack.octo, "and UpsiUI's again")
    -- chat: the game's windows and strings, then pfUI's panels again
    if pfUI.chat and pfUI.chat.left and ChatFrame1 then
      BZ.Set("chat", "blizz")
      ok(ChatFrame1:GetParent() ~= pfUI.chat.left and pfUI.chat.left:GetParent() == BZ.hider
        and _G.CHAT_GUILD_GET == BZ.globals.CHAT_GUILD_GET.blizz, "Blizzard chat: the game's windows and \"[Guild]\" names")
      ok(pfUI.chat.RefreshChat(pfUI.chat) == nil and ChatFrame1:GetParent() ~= pfUI.chat.left, "UpsiUI's chat refresh leaves Blizzard's windows alone")
      -- (16 Nov 2026, Barbeque: separated chat windows on top of each other at every login) logging in with
      -- Blizzard's chat on, the main window is where the player left it - not put back on the default spot
      ChatFrame1.pfOnPanel = nil
      ChatFrame1:SetParent(UIParent)
      ChatFrame1:ClearAllPoints()
      ChatFrame1:SetPoint("CENTER", UIParent, "CENTER", 111, 222)
      BZ.Set("chat", "blizz")
      local a, _, _, x, y = ChatFrame1:GetPoint(1)
      ok(a == "CENTER" and x == 111 and y == 222 and BZ.chatTaken and BZ.chatTaken[1] == false,
        "Blizzard chat at login: the main window stays where the player put it")
      -- one pfUI had on its panel (a switch in the options) does get the game's place back
      ChatFrame1.pfOnPanel = true
      BZ.Set("chat", "blizz")
      a, _, _, x, y = ChatFrame1:GetPoint(1)
      ok(a == "BOTTOMLEFT" and x == 32 and y == 95 and ChatFrame1.pfOnPanel == nil,
        "Blizzard chat from UpsiUI's panel: the main window goes to the game's own spot")
      -- (16 Nov 2026, Barbeque's screenshot: "General" left of the window, under the other tabs) the first tab
      -- goes on the game's own anchor and its text inside it, whatever spot pfUI had given them
      local tab, text = _G.ChatFrame1Tab, _G.ChatFrame1TabText
      if tab and text and _G.ChatFrame1TabLeft and _G.ChatFrame1TabRight then
        local keepPos, placed = rawget(_G, "FCF_SetTabPosition"), nil
        placed = {}
        _G.FCF_SetTabPosition = function(f, x) placed[f] = x end
        tab:ClearAllPoints() tab:SetPoint("CENTER", UIParent, "CENTER", -500, -300)
        text:ClearAllPoints() text:SetPoint("BOTTOM", tab, "BOTTOM", 0, 3)
        BZ.Set("chat", "blizz")
        local tp, rel = text:GetPoint(1)
        ok(placed[ChatFrame1] == 0, "Blizzard chat: the General tab back on the game's own place")
        ok(tp == "LEFT" and rel == _G.ChatFrame1TabLeft, "and its name inside the tab (" .. tostring(tp) .. ")")
        _G.FCF_SetTabPosition = keepPos
      end
      BZ.Set("chat", "octo")
      ok(pfUI.chat.left:GetParent() ~= BZ.hider and _G.CHAT_GUILD_GET == BZ.globals.CHAT_GUILD_GET.octo, "and UpsiUI's chat back")
    end
    -- tooltip: the game's anchor and backdrop
    BZ.Set("tooltip", "blizz")
    ok(_G.GameTooltip_SetDefaultAnchor == BZ.globals.GameTooltip_SetDefaultAnchor.blizz
      and (not pfUI.tooltip or pfUI.tooltip:GetParent() == BZ.hider), "Blizzard tooltip: the game's anchor")
    BZ.Set("tooltip", "octo")
    ok(_G.GameTooltip_SetDefaultAnchor == BZ.globals.GameTooltip_SetDefaultAnchor.octo, "and UpsiUI's again")
    -- panels hide and come back
    BZ.Set("panels", "blizz")
    ok(not pfUI.panel or not pfUI.panel.left or pfUI.panel.left:GetParent() == BZ.hider, "Blizzard: no info panels")
    BZ.Set("panels", "octo")
    -- raid frames: pfUI's away, back
    if pfRaidCluster then
      BZ.Set("raid", "blizz")
      ok(pfRaidCluster:GetParent() == BZ.hider, "Blizzard raid: UpsiUI's raid frames away")
      BZ.Set("raid", "octo")
      ok(pfRaidCluster:GetParent() ~= BZ.hider, "and back")
    end
    -- the world map: the game's toggle and art, then pfUI's again
    if pfUI.map and BZ.map.regions then
      local carto = rawget(_G, "Cartographer")
      _G.Cartographer = nil  -- (another test leaves one; pfUI leaves the map to it)
      local pfToggle = _G.ToggleWorldMap
      BZ.Set("worldmap", "blizz")
      ok(_G.ToggleWorldMap == BZ.map.toggle and (not WorldMapFrame.backdrop or not WorldMapFrame.backdrop:IsShown()),
        "Blizzard world map: the game's toggle, no UpsiUI frame")
      BZ.Set("worldmap", "octo")
      ok(_G.ToggleWorldMap == pfToggle, "and UpsiUI's map again")
      _G.Cartographer = carto
    end
    ok(BZ.GROUPS["Unit Frames"][3] == "raid" and BZ.GROUPS["Minimap & Buffs"][3] == "worldmap", "raid and world map switches on their topics")
    -- keep it or not: a pick goes back by itself unless kept
    BZ.Pick("panels", "blizz")
    ok(BZ.IsBlizz("panels") and pfOctoBlizzConfirm:IsShown() and BZ.confirm.id == "panels", "a switch to Blizzard's asks to be kept")
    Mock.now = Mock.now + 16
    Mock.Run(pfOctoBlizzConfirm, "OnUpdate", .1)
    ok(not BZ.IsBlizz("panels") and not pfOctoBlizzConfirm:IsShown(), "not kept in 15 s: UpsiUI's again")
    BZ.Pick("panels", "blizz")
    Mock.Run(BZ.confirm.keep, "OnClick")
    Mock.now = Mock.now + 16
    Mock.Run(pfOctoBlizzConfirm, "OnUpdate", .1)
    ok(BZ.IsBlizz("panels"), "kept: it stays")
    -- one way back for everything, with no chat needed
    BZ.Set("tooltip", "blizz")
    BZ.AllOcto()
    ok(not BZ.IsBlizz("panels") and not BZ.IsBlizz("tooltip"), "undo Blizzard: every section back")
    ok(SlashCmdList.OCTOUNDO and GameMenuButtonOctoUndo, "/octoundo and an Esc menu button")
    -- a switch that goes wrong is undone at once
    local good = BZ.S.panels.blizz
    BZ.S.panels.blizz = function() error("boom") end
    BZ.Set("panels", "blizz")
    ok(not BZ.IsBlizz("panels") and BZ.state.panels == "octo", "a failed switch to Blizzard's is undone")
    BZ.S.panels.blizz = good
    -- the strip over the page: shown in a section that has a switch
    local O = pfUI.octoui and pfUI.octoui.Options
    if O and O.frame then
      pfUI.gui:Show()
      O:Select("o:ufframes")
      ok(O.swap:IsShown() and O.swap.parts[1].octo.id == "unitframes" and O.swap.parts[2].octo.id == "castbar",
        "Unit Frames pages: an UpsiUI / Blizzard switch for frames and cast bar")
      ok(O.swap.parts[1].octo.picked and not O.swap.parts[1].blizz.picked, "UpsiUI lit while in use")
      Mock.Run(O.swap.parts[1].blizz, "OnClick")
      ok(pfUI_config.blizz.unitframes == "1" and O.swap.parts[1].blizz.picked, "one click: Blizzard's, lit")
      Mock.Run(O.swap.parts[1].octo, "OnClick")
      ok(pfUI_config.blizz.unitframes == "0", "one click back")
      O:Select("o:ctplates")
      -- (8 Nov 2026) combat text and meters are sections of their own, each with its switch
      ok(O.swap:IsShown() and O.swap.parts[1].octo.id == "combattext" and not O.swap.parts[2].octo:IsShown(), "Combat Text: its own switch")
      O:Select("o:mtwindows")
      ok(O.swap:IsShown() and O.swap.parts[1].octo.id == "meters", "Meters: its own switch")
      local about
      for k in pairs(O.nav) do if string.find(k, "About") then about = k end end
      if about then
        O:Select(about)
        ok(not O.swap:IsShown(), "no switch where there is nothing of Blizzard's")
      end
      pfUI.gui:Hide()
    end
  end
end

-- layout mode: a bar sized with the wheel keeps that size after Esc and the
-- bars' next refresh (user, 24 Oct 2026: it went back)
do
  local bar = _G.pfActionBarMain
  if bar and pfUI.unlock and pfUI.bars then
    for k in pairs(pfUI.movables) do if type(k) ~= "string" then pfUI.movables[k] = nil end end
    pfUI.unlock:Show()
    local was = bar:GetScale()
    if bar.drag then
      _G.this, _G.arg1 = bar.drag, 2
      bar.drag:GetScript("OnMouseWheel")()
    end
    local sized = bar:GetScale()
    pfUI.unlock:Hide()
    pfUI.bars:UpdateConfig()
    -- (25 Oct 2026: a notch is 2% now, it was 10%)
    ok(math.abs(sized - was) > .01 and math.abs(bar:GetScale() - sized) < .001,
      "a bar sized in layout mode keeps its size after Esc (" .. was .. " -> " .. sized .. " -> " .. bar:GetScale() .. ")")
    ok(pfUI_config.bars.bar1.scale == tostring(sized), "and the Bars page's Scale shows it (" .. tostring(pfUI_config.bars.bar1.scale) .. ")")
    -- the Scale setting changed on the page: layout mode's saved size follows
    pfUI_config.bars.bar1.scale = "1"
    pfUI.bars:UpdateConfig()
    pfUI.api.UpdateMovable(bar)
    ok(math.abs(bar:GetScale() - 1) < .01, "and a Scale picked on the page holds in layout mode too")
  end
end

-- Action Bars > Buttons: one group of cards at a time
do
  local O = pfUI.octoui and pfUI.octoui.Options
  local AB = pfUI.barsOcto
  if O and AB and O.BUILD.abbuttons then
    pfUI.gui:Show()
    local good, err = pcall(function() O:Select("o:abbuttons") end)
    local p = O.pages.abbuttons
    ok(good and p and p.abFirst, "the Buttons page builds with its tabs: " .. tostring(err))
    if p and AB.BSetSection then
      AB.BSetSection("cd")
      local shown, hidden = {}, 0
      for _, c in ipairs(p.cards) do
        if c.card:IsShown() then table.insert(shown, c.title) else hidden = hidden + 1 end
      end
      ok(table.getn(shown) == 4 and shown[1] == "Cooldown swipe" and hidden >= 6, "the Cooldowns tab shows only its 4 cards: " .. table.concat(shown, ", "))
      ok(p.last == p.cards[1].card or p.last:IsShown(), "the page ends at the last card shown")
      AB.BSetSection("look")
    end
    -- (8 Nov 2026) General: one bar's row as the preview, the looks as one dropdown that Find still reaches
    local okg, errg = pcall(function() O:Select("o:abgeneral") end)
    ok(okg and O.pages.abgeneral and AB.BarRow, "Action bars > General builds with the one-bar preview: " .. tostring(errg))
    local found
    for _, e in ipairs(pfUI.octoui.W.index) do
      if e.page == O.pages.abgeneral and e.label == "Look: Glass" and e.region then found = true end
    end
    ok(found, "Find knows the looks on the Look dropdown")
    pfUI.gui:Hide()
  end
end

-- (22 Dec 2026, user: "all menus can use right click options on preview") a right-click on any preview opens a menu of
-- real settings: every page's menu builds, each line can be drawn, and a tick really switches
do
  local O, W = pfUI.octoui.Options, pfUI.octoui.W
  pfUI.gui:Show()
  local bad, none, cards = {}, {}, 0
  for _, s in ipairs(O.octo) do
    for _, pg in ipairs(s[2]) do
      local key = pg[1]
      pcall(function() O:Select("o:" .. key) end)
      local p = O.pages[key]
      if p and p.howDone and table.getn(p.cards) > 0 then
        local good, err = pcall(W.PartMenu, key)
        if not good then table.insert(bad, key .. ": " .. tostring(err)) end
        local n = 0
        for _, r in ipairs(W.tree and W.tree.rows or {}) do if r.d and r.d.sub then n = n + 1 end end
        if n == 0 then table.insert(none, key) end
        for _, c in ipairs(p.cards) do
          for _, x in ipairs(c.ctls or {}) do
            local g2, e2 = pcall(W.CtlLine, x, true)
            if not g2 then table.insert(bad, key .. "/" .. tostring(x.label) .. ": " .. tostring(e2)) end
          end
          if c.ctls then
            cards = cards + 1
            local g3, e3 = pcall(W.PartMenu, key, c.title)
            if not g3 then table.insert(bad, key .. "/" .. c.title .. ": " .. tostring(e3)) end
          end
        end
      end
    end
  end
  W.CloseMenus()
  ok(cards > 60 and table.getn(bad) == 0, "right-click menus build for " .. cards .. " cards: " .. table.concat(bad, ", "))
  ok(table.getn(none) == 0, "no preview has an empty right-click menu: " .. table.concat(none, ", "))
  pfUI.gui:Hide()
end

-- (22 Dec 2026, user: folded lines "feel hidden and hard to read") section buttons on the long pages: every page in the
-- list gets them, every title in it exists, a click shows that group's cards and nothing is ever folded
do
  local O, W = pfUI.octoui.Options, pfUI.octoui.W
  pfUI.gui:Show()
  local simple = W.IsSimple()
  W.SetSimple(false)
  local bare, gone, wrong, wide = {}, {}, {}, {}
  for key, list in pairs(O.SECTIONS) do
    if O.BUILD[key] then
      pcall(function() O:Select("o:" .. key) end)
      local p = O.pages[key]
      if not (p and p.tabs and p.tabs.auto) then table.insert(bare, key .. (p and p.loose and " (loose)" or ""))
      else
        for _, s in ipairs(list) do
          for _, want in ipairs(s[2]) do
            local star, hit = string.sub(want, -1) == "*", nil
            for _, c in ipairs(p.cards) do
              if c.title == want or (star and string.sub(c.title, 1, string.len(want) - 1) == string.sub(want, 1, -2)) then hit = true end
            end
            if not hit then table.insert(gone, key .. ":" .. want) end
          end
        end
        for _, b in ipairs(p.tabs.btns) do
          if b:IsShown() then
            Mock.Run(b, "OnClick", "LeftButton")
            local n = 0
            for _, c in ipairs(p.cards) do
              if c.card:IsShown() then
                n = n + 1
                if p.tabs.of[c.title] ~= b.key then table.insert(wrong, key .. ":" .. c.title) end
              end
            end
            if n == 0 or not b.picked then table.insert(wrong, key .. ":" .. b.key .. " shows nothing") end
            b.label:SetText(b.name)
            if (b.label:GetStringWidth() or 0) > b:GetWidth() - 6 then table.insert(wide, key .. ":" .. b.name) end
          end
        end
      end
    end
  end
  ok(table.getn(bare) == 0, "every long page has its section buttons: " .. table.concat(bare, ", "))
  ok(table.getn(gone) == 0, "every title in O.SECTIONS is a card: " .. table.concat(gone, ", "))
  ok(table.getn(wrong) == 0, "each button shows its own cards: " .. table.concat(wrong, ", "))
  ok(table.getn(wide) == 0, "the names fit their buttons: " .. table.concat(wide, ", "))
  -- a found setting opens its section
  local p = O.pages.ctplates or O:Page("ctplates")
  O.TabSet(p, "Numbers")
  for _, e in ipairs(W.index) do if e.page == p and e.label == "Beside yours by" then O:Reveal(e) break end end
  ok(p.tabs.cur == "Teammates", "Find a setting opens the section it is in")
  O.TabSet(p, "Numbers")
  -- Simple: only the sections with basics
  W.SetSimple(true)
  local n = 0
  for _, b in ipairs(p.tabs.btns) do if b:IsShown() then n = n + 1 end end
  ok(n == 0 and p.cards[1].card:IsShown(), "Simple: one group left, no buttons, its card shows")
  W.SetSimple(simple)
  O.tabMem = {}
  -- pages with neither: list the long ones that stay a plain list
  if os.getenv("PFUI_LONG") then
    for key, q in pairs(O.pages) do if not W.OwnLayout(q) and table.getn(q.cards) > 3 then print("long: " .. key .. " " .. table.getn(q.cards)) end end
  end
  pfUI.gui:Hide()
end

-- Nameplates > Look and size: card tabs (O.CardTabs)
do
  local O = pfUI.octoui and pfUI.octoui.Options
  local P = pfUI.plates
  if O and O.CardTabs and O.BUILD.npgeneral and P and P.OpenSection then
    pfUI.gui:Show()
    pcall(function() O:Select("o:nplook") end)
    local p = O.pages.npgeneral
    ok(p and p.tabs and p.tabs.cur == "look", "Look and size starts on its Look tab")
    local function Shown()
      local out = {}
      for _, c in ipairs(p.cards) do if c.card:IsShown() then table.insert(out, c.title) end end
      return out
    end
    if p and p.tabs then
      -- (12 Dec 2026) Simple: no cards, one More settings button; the button brings the tabs back
      pfUI.octoui.W.SetSimple(true)
      p.more = nil
      O.TabFilter(p)
      ok(table.getn(Shown()) == 0 and p.moreBtn and p.moreBtn:IsShown(), "Simple Nameplates: no cards, a More settings button")
      p.moreBtn:GetScript("OnClick")()
      ok(table.getn(Shown()) > 0 and not p.moreBtn:IsShown(), "More settings shows the nameplate tabs again")
      pfUI.octoui.W.SetSimple(false)
      ok(table.getn(Shown()) == 5, "only the Look tab's 5 cards show: " .. table.concat(Shown(), ", "))
      pfUI.octoui.W.SetSimple(true) -- (the click must show the hidden card: Simple turns to All)
      P.OpenSection("nplook", "Level")
      ok(p.tabs.cur == "text" and table.getn(Shown()) > 0, "a preview click on the level goes to the Name and level tab")
      O.TabSet(p, "look")
    end
    pfUI.gui:Hide()
  end
end

-- cast bars on raid frames (1 Nov 2026)
do
  local UO = pfUI.ufExtras
  if UO and UO.CastTick then
    local E = pfUI.env
    local keepCast, keepChan = rawget(E, "UnitCastingInfo"), rawget(E, "UnitChannelInfo")
    local f = CreateFrame("Frame", nil, UIParent)
    f:SetWidth(80) f:SetHeight(30) f:Show()
    f.label, f.id, f.config = "raid", 3, { o_cast = "1" }
    local now = GetTime() * 1000
    E.UnitCastingInfo = function(u) if u == "raid3" then return "Flash Heal", "", "", "tex", now - 500, now + 1000 end end
    E.UnitChannelInfo = function() end
    pcall(UO.CastTick, f)
    ok(f.octoCast and f.octoCast:IsShown() and math.abs(f.octoCast:GetValue() - 1 / 3) < .05,
      "a raid member's cast shows on their frame, a third done")
    E.UnitCastingInfo = function() end
    pcall(UO.CastTick, f)
    ok(f.octoCast and not f.octoCast:IsShown(), "and goes when they stop")
    E.UnitCastingInfo, E.UnitChannelInfo = keepCast, keepChan
    f:Hide()
  end
end

-- solo threat estimate (1 Nov 2026): only solo with a pet, never in a group
do
  local TH = pfUI.meters and pfUI.meters.threat
  if TH and TH.EstRecord and TH.Estimate then
    local keep = {}
    for _, k in ipairs({ "GetNumRaidMembers", "GetNumPartyMembers", "UnitExists", "UnitName", "UnitLevel", "UnitIsUnit", "CheckInteractDistance" }) do keep[k] = rawget(_G, k) end
    local party = 0
    _G.GetNumRaidMembers = function() return 0 end
    _G.GetNumPartyMembers = function() return party end
    _G.UnitExists = function(u) return u == "pet" or u == "target" or u == "player" end
    _G.UnitName = function(u) return ({ player = "Me", pet = "Voidy", target = "Boar" })[u] end
    _G.UnitLevel = function() return 60 end
    _G.UnitIsUnit = function(a, b) return a == "targettarget" and b == "pet" end
    _G.CheckInteractDistance = function() return false end
    local wasSolo = pfUI_config.meters.threatsolo
    pfUI_config.meters.threatsolo = "1"
    TH.est, TH.list = {}, nil
    TH.EstRecord({ kind = "dmg", src = "Me", tgt = "Boar", amt = 100 })
    TH.EstRecord({ kind = "dmg", src = "Voidy", tgt = "Boar", amt = 300 })
    TH.EstRecord({ kind = "cast", src = "Voidy", tgt = "Boar", spl = "Torment" })
    TH.Estimate()
    local l = TH.list
    ok(l and l[1].name == "Voidy" and l[1].threat == 695 and l[1].tank and l[2].name == "Me" and l[2].threat == 100,
      "solo: you and your pet's threat estimated from hits and Torment (" .. tostring(l and l[1].threat) .. ")")
    party = 1
    TH.est = {}
    TH.EstRecord({ kind = "dmg", src = "Me", tgt = "Boar", amt = 500 })
    ok(next(TH.est) == nil, "in a group nothing is estimated (the server's numbers only)")
    TH.est, TH.list, TH.estimated = {}, nil, nil
    pfUI_config.meters.threatsolo = wasSolo
    for k, v in pairs(keep) do rawset(_G, k, v) end
  end
end

-- Blizzard UI (1 Nov 2026): the page, and Blizzard's frames as layout mode boxes
do
  local O = pfUI.octoui and pfUI.octoui.Options
  local BZ = pfUI.blizz
  if O and BZ and BZ.Movers then
    pfUI.gui:Show()
    local good, err = pcall(function() O:Select("o:blizzui") end)
    ok(good and O.pages.blizzui, "the Blizzard UI page builds: " .. tostring(err))
    pfUI.gui:Hide()
    local cb = _G.CastingBarFrame
    if cb and cb.GetName and cb:GetName() == "CastingBarFrame" then
      -- (16 Nov 2026, Barbeque: the aspect bar did not lift above the extra bars) the game keeps placing a
      -- frame until the player has moved it; only a moved one is held back, and only while the game places
      local man, fn, hook = _G.UIPARENT_MANAGED_FRAME_POSITIONS, rawget(_G, "UIParent_ManageFramePositions"), BZ.manageOrig
      local keepPos = pfUI_config.position.CastingBarFrame
      pfUI_config.position.CastingBarFrame = nil
      local placed, calls = nil, 0
      _G.UIPARENT_MANAGED_FRAME_POSITIONS = { CastingBarFrame = { baseY = 1 } }
      BZ.manageOrig = nil
      rawset(_G, "UIParent_ManageFramePositions", function()
        calls = calls + 1
        placed = _G.UIPARENT_MANAGED_FRAME_POSITIONS.CastingBarFrame ~= nil
      end)
      BZ.Movers("castbar", true)
      ok(pfUI.movables.CastingBarFrame == cb and calls == 1 and placed == true,
        "a Blizzard part's frames become layout mode boxes, and the game still places one nobody moved")
      pfUI_config.position.CastingBarFrame = { xpos = 5, ypos = 5 }
      _G.UIParent_ManageFramePositions()
      ok(calls == 2 and placed == false and _G.UIPARENT_MANAGED_FRAME_POSITIONS.CastingBarFrame ~= nil,
        "one the player moved is left where it is while the game places the rest")
      pfUI_config.position.CastingBarFrame = nil
      BZ.Movers("castbar", false)
      _G.UIParent_ManageFramePositions()
      ok(pfUI.movables.CastingBarFrame == nil and calls == 3 and placed == true,
        "and it is the game's again when the part is UpsiUI's")
      pfUI_config.position.CastingBarFrame = keepPos
      rawset(_G, "UIParent_ManageFramePositions", fn)
      BZ.manageOrig = hook
      _G.UIPARENT_MANAGED_FRAME_POSITIONS = man
    end
  end
end

-- Settings > General: the UI scale slider
do
  local O = pfUI.octoui and pfUI.octoui.Options
  local PP = pfUI.pixelperfect
  ok(O and O.BUILD.stgeneral and PP and PP.Set, "Settings > General page with the UI scale")
  if O and PP then
    pfUI.gui:Show()
    local good, err = pcall(function() O:Select("o:stgeneral") end)
    ok(good and O.pages.stgeneral and O.pages.stgeneral.frame:IsShown(), "the General page builds: " .. tostring(err))
    local keep = pfUI_config.global.uiscale
    PP.Set(.55)
    ok(pfUI_config.global.uiscale == "0.550" and math.abs(UIParent:GetScale() - .55) < .001, "a picked scale is kept and set, below the game's .64 too")
    do -- a pixel perfect scale kept as .711 is set exactly (dennis' reputation names were only "...")
      local get = _G.GetCVar
      _G.GetCVar = function(n) if n == "gxResolution" then return "1920x1080" end return get(n) end
      UIParent:SetScale(.711)
      PP.Set(768 / 1080)
      ok(pfUI_config.global.uiscale == "0.711" and math.abs(UIParent:GetScale() - 768 / 1080) < .0000001, "a rounded pixel perfect scale is set exactly")
      PP.Set(.72)
      ok(math.abs(UIParent:GetScale() - .72) < .0000001, "other scales stay as picked")
      _G.GetCVar = get
    end
    PP.Set(nil)
    ok(pfUI_config.global.uiscale == "", "and can go back to the presets")
    -- named profiles: account-wide, without this character's UI layouts
    if O.ProfileSave then
      local hadLayouts = pfUI_config.layouts
      pfUI_config.layouts = pfUI_config.layouts or { current = "Normal" }
      O.ProfileSave("TestProfile")
      local saved = pfUI_profiles.TestProfile
      -- (2 Dec 2026, Discord: a loaded profile moved no frames) it carries the UI layouts and chat windows too
      ok(saved and type(saved.layouts) == "table" and saved.global and saved.global.uiscale ~= nil, "a named profile keeps the settings and the UI layouts")
      ok(saved and (saved.chat == nil or saved.chat.restore == nil), "a saved profile holds no pending chat restore")
      -- a profile saved before 2 Dec has no layouts: loading it clears this character's saved layout spots
      if O.ProfileLoad then
        local realReload, realCfg = rawget(_G, "ReloadUI"), pfUI_config
        _G.ReloadUI = function() end
        pfUI_profiles.OldProfile = { global = {}, chat = {}, chatwindows = { [1] = { msgs = { "SAY" }, chans = {} } } }
        pfUI_config.layouts = { current = "Normal", saved = { Normal = { pos = { x = 1 } } } }
        local oldLayouts = pfUI_config.layouts
        O.ProfileLoad("OldProfile")
        ok(pfUI_config.layouts == oldLayouts and next(oldLayouts.saved) == nil, "an old profile clears the saved layout spots")
        ok(pfUI_config.chat.restore and pfUI_config.chat.restore[1].msgs[1] == "SAY" and pfUI_config.chatwindows == nil,
          "loading a profile queues its chat windows for after the reload")
        pfUI_profiles.OldProfile = nil
        _G.pfUI_config, _G.ReloadUI = realCfg, realReload
        pfUI:LoadConfig()
      end
      pfUI_profiles.TestProfile = nil
      pfUI_config.layouts = hadLayouts
    end
    pfUI_config.global.uiscale = keep
    pfUI.gui:Hide()
  end
end

-- the Buffs section: one page with a preview laid out as buff.lua does it
do
  local O = pfUI.octoui and pfUI.octoui.Options
  local BO = pfUI.buffsOcto
  ok(BO and O and O.BUILD.bfbuffs and O.replaced[pfUI.env.T["Buffs"]], "Buffs page in place of UpsiUI's Buffs category")
  if BO and O then
    pfUI.gui:Show()
    local good, err = pcall(function() O:Select("o:bfbuffs") end)
    ok(good and O.pages.bfbuffs and O.pages.bfbuffs.frame:IsShown(), "the Buffs page builds: " .. tostring(err))
    ok(BO.parts and BO.parts.buffs and BO.parts.debuffs and BO.parts.weapons and BO.parts.bar and BO.parts.totems,
      "its preview has buffs, debuffs, weapon buffs, a buff bar and totems")
    if BO.parts then
      local s = pfUI_config.buffs
      local was = { s.size, s.spacing, s.buffrowsize }
      s.size, s.spacing, s.buffrowsize = "30", "2", "4"
      BO.Layout()
      -- 10 sample buffs, 4 per row: 3 rows of (30 + 2 * 2) plus text under each
      local g = BO.parts.buffs
      ok(math.abs(g:GetWidth() - 4 * 34) < .5, "buffs per row and spacing as buff.lua (" .. tostring(g:GetWidth()) .. ")")
      -- Shift + wheel = icon size
      local isk = IsShiftKeyDown
      _G.IsShiftKeyDown = function() return true end
      _G.this, _G.arg1 = g, 1
      Mock.Run(g, "OnMouseWheel", 1)
      _G.IsShiftKeyDown = isk
      ok(s.size == "31", "Shift + wheel over the icons makes them bigger (" .. tostring(s.size) .. ")")
      s.size, s.spacing, s.buffrowsize = was[1], was[2], was[3]
      BO.Layout()
      -- the buff bar tab changes what the cards set
      BO.bar = "tdebuff"
      BO.Layout()
      ok(BO.parts.bar.name:GetText() == "Shadow Word: Pain", "the Target's debuffs tab shows a target debuff on the sample bar")
      BO.bar = "pbuff"
    end
    pfUI.gui:Hide()
  end
end

-- gear sets (gear.lua): a small made-up character with bags, swaps through
-- the client's pick-up / equip calls as 1.12 does them
do
  local GR = pfUI.gear
  ok(GR and GR.Equip and GR.Flyout and GR.trinkets and pfUI.gearOcto, "gear sets, item menu, trinket bar and the Gear page are there")
  if GR then
    local function Item(id, name, loc, ench)
      return { link = "|cffffffff|Hitem:" .. id .. ":" .. (ench or 0) .. ":0:0|h[" .. name .. "]|h|r", loc = loc,
               tex = "Interface\\Icons\\" .. name, ench = ench }
    end
    local sword, shield = Item(100, "Sword", "INV_WEAPON"), Item(101, "Shield", "INVTYPE_SHIELD")
    local axe, ring, ring2 = Item(200, "Axe", "INVTYPE_2HWEAPON"), Item(300, "Ring", "INVTYPE_FINGER"), Item(301, "Band", "INVTYPE_FINGER")
    local trink, trink2 = Item(400, "Idol", "INVTYPE_TRINKET"), Item(401, "Charm", "INVTYPE_TRINKET")
    local axeFiery = Item(200, "Axe", "INVTYPE_2HWEAPON", 803)
    sword.loc = "INVTYPE_WEAPON"
    local inv = { [16] = sword, [17] = shield, [11] = ring, [13] = trink }
    local bags = { [0] = { axe, ring2, trink2, axeFiery }, [1] = {} }
    local cursor
    local saved = {}
    local function Stub(name, fn) saved[name] = _G[name] _G[name] = fn end
    local combat = false
    Stub("GetContainerNumSlots", function(b) if b == 0 then return 8 elseif b == 1 then return 4 end return 0 end)
    Stub("GetContainerItemLink", function(b, s) return bags[b] and bags[b][s] and bags[b][s].link end)
    Stub("GetContainerItemInfo", function(b, s) local it = bags[b] and bags[b][s] return it and it.tex, 1, nil end)
    Stub("GetInventoryItemLink", function(u, i) return inv[i] and inv[i].link end)
    Stub("GetInventoryItemTexture", function(u, i) return inv[i] and inv[i].tex end)
    Stub("IsInventoryItemLocked", function() return nil end)
    Stub("CursorHasItem", function() return cursor ~= nil end)
    Stub("SpellIsTargeting", function() return nil end)
    Stub("UnitIsDeadOrGhost", function() return nil end)
    Stub("UnitAffectingCombat", function(u) return u == "player" and combat end)
    Stub("GetItemInfo", function(s)
      local _, _, id, ench = string.find(s, "item:(%d+):(%d*)")
      if not id then _, _, id = string.find(s, "item:(%d+)") end
      for _, it in ipairs({ sword, shield, axe, ring, ring2, trink, trink2, axeFiery }) do
        local want = ench and ("item:" .. id .. ":" .. ench .. ":") or ("item:" .. tostring(id) .. ":")
        if id and string.find(it.link, want, 1, true) then
          return "x", it.link, 1, 1, "Armor", "Misc", 1, it.loc, it.tex
        end
      end
    end)
    Stub("PickupContainerItem", function(b, s)
      local here = bags[b][s]
      if cursor then
        bags[b][s] = cursor.item
        cursor = here and { item = here, bag = b, slot = s } or nil
      else
        bags[b][s] = nil
        cursor = here and { item = here, bag = b, slot = s } or nil
      end
    end)
    -- (as the 1.12 client: a slot clicked with an item held puts it on and the
    -- one worn goes where the held one came from; there is no EquipCursorItem)
    Stub("EquipCursorItem", nil)
    Stub("PickupInventoryItem", function(i)
      local here = inv[i]
      if cursor then
        local held = cursor.item
        inv[i] = held
        if here and cursor.bag then bags[cursor.bag][cursor.slot] = here
        elseif here and cursor.inv then inv[cursor.inv] = here end
        cursor = nil
        -- (a two-hander takes the off hand off into the bags)
        if held.loc == "INVTYPE_2HWEAPON" and inv[17] then
          for s = 1, 8 do if not bags[0][s] then bags[0][s] = inv[17] inv[17] = nil break end end
        end
      else
        inv[i] = nil
        cursor = here and { item = here, inv = i } or nil
      end
    end)
    local function Run() for _ = 1, 40 do GR.Tick() end end
    local sets = pfUI_config.gear.sets
    local wasSets, wasCur, wasBefore = {}, pfUI_config.gear.current, pfUI_config.gear.before
    for k, v in pairs(sets) do wasSets[k] = v sets[k] = nil end

    GR.Save("Tank", GR.Snapshot())
    ok(sets.Tank and type(sets.Tank.slots.s16) == "table" and sets.Tank.slots.s16.id == "100:0:0" and sets.Tank.slots.s1 == "empty",
      "a set saved from what is worn (empty slots too)")
    ok(GR.IsEquipped("Tank") and GR.Current() == "Tank", "it counts as worn")
    -- a partial set: only the weapons
    GR.Save("Axe", { s16 = { id = "200:0:0", name = "Axe" }, s17 = "empty" })
    GR.Equip("Axe")
    Run()
    ok(inv[16] == axe and inv[17] == nil and GR.IsEquipped("Axe") and GR.Current() == "Axe", "a weapons-only set goes on (two-hander, off hand off)")
    ok(inv[11] == ring and inv[13] == trink, "slots outside the set stay as they are")
    -- back to what was worn before
    GR.Unequip()
    Run()
    ok(inv[16] == sword and inv[17] == shield, "taking a set off puts back the gear worn before")
    -- Birthday suit (user, 24 Oct 2026): everything into the bags, then back on
    GR.Naked()
    Run()
    local left = 0
    for _ in pairs(inv) do left = left + 1 end
    ok(left == 0 and GR.IsNaked(), "Birthday suit: nothing worn (" .. left .. " left)")
    local inBags = 0
    for _, b in pairs(bags) do for _, it in pairs(b) do if it == sword or it == shield or it == ring or it == trink then inBags = inBags + 1 end end end
    ok(inBags == 4, "all four things went into the bags (" .. inBags .. ")")
    GR.ToggleNaked()
    Run()
    ok(inv[16] == sword and inv[17] == shield and inv[11] == ring and inv[13] == trink, "Dress again puts it all back on")
    -- the same item with another enchant is another copy
    GR.Save("Fiery", { s16 = { id = "200:803:0", name = "Axe" } })
    GR.Equip("Fiery")
    Run()
    ok(inv[16] == axeFiery, "the copy with the saved enchant is picked, not another")
    GR.Equip("Tank")
    Run()
    ok(GR.IsEquipped("Tank"), "and back to the full set")
    -- in combat: weapons now, armour after
    GR.Save("Rings", { s11 = { id = "301:0:0", name = "Band" }, s16 = { id = "200:0:0", name = "Axe" }, s17 = "empty" })
    combat = true
    GR.Equip("Rings")
    Run()
    ok(inv[16] == axe and inv[11] == ring and GR.queue and GR.queue.waiting, "in combat: the weapon changes, the ring waits")
    combat = false
    Mock.Fire("PLAYER_REGEN_ENABLED")
    Run()
    ok(inv[11] == ring2 and not GR.queue, "the ring goes on when combat ends")
    -- a ring worn in the other slot is moved, not looked for in the bags
    GR.Save("Swap", { s12 = { id = "301:0:0", name = "Band" }, s11 = "empty" })
    GR.Equip("Swap")
    Run()
    ok(inv[12] == ring2 and inv[11] == nil, "an item worn in another slot moves across")
    -- what fits a slot, for the item menus and the trinket bar
    local trinkets = GR.ItemsFor(13)
    ok(table.getn(trinkets) == 1 and trinkets[1].id == "401:0:0", "the trinket menu lists the carried trinkets")
    GR.EquipItem(14, trinkets[1])
    Run()
    ok(inv[14] == trink2, "picking one from the menu puts it on")
    -- two rings with one name and id, told apart only by the link's 4th number
    -- (user's friend, 25 Oct 2026: "Jasper Link of Fire Resistance" +19 / +20)
    do
      local j19 = { link = "|cff1eff00|Hitem:500:0:1200:19|h[Jasper Link of Fire Resistance]|h|r", loc = "INVTYPE_FINGER", tex = "x" }
      local j20 = { link = "|cff1eff00|Hitem:500:0:1200:20|h[Jasper Link of Fire Resistance]|h|r", loc = "INVTYPE_FINGER", tex = "x" }
      ok(GR.IdOf(j19.link) == GR.IdOf(j20.link) and GR.FullOf(j19.link) ~= GR.FullOf(j20.link), "the 4th number tells the two rings apart")
      local keep11, keep12, keep10 = inv[11], inv[12], bags[1][1]
      inv[11], inv[12], bags[1][1] = j19, nil, j20
      GR.EquipItem(11, { bag = 1, slot = 1, id = GR.IdOf(j20.link), link = j20.link, name = "Jasper", tex = "x" })
      Run()
      ok(inv[11] == j20 and bags[1][1] == j19, "picking the +20 ring puts on the +20 ring, not nothing")
      -- the other one worn in the other ring slot stays there
      inv[11], inv[12], bags[1][1] = nil, j19, j20
      GR.EquipItem(11, { bag = 1, slot = 1, id = GR.IdOf(j20.link), link = j20.link, name = "Jasper", tex = "x" })
      Run()
      ok(inv[11] == j20 and inv[12] == j19, "and does not take the +19 from the other ring slot")
      -- a set keeps which copy it wants
      local snap = GR.Snapshot({ s11 = true, s12 = true })
      ok(snap.s11.full == GR.FullOf(j20.link) and snap.s12.full == GR.FullOf(j19.link), "a set saves the very copy")
      inv[11], inv[12] = j19, j20
      GR.Wear("Rings", snap)
      Run()
      ok(inv[11] == j20 and inv[12] == j19, "and wearing it swaps the two rings round")
      inv[11], inv[12], bags[1][1] = keep11, keep12, keep10
    end
    -- ClassicAPI (friend of the user: brues' pfUI had "instant gear swap"):
    -- the whole set in one pass with C_Item.EquipItemByName, no cursor
    do
      local savedAuras, savedItem, realPick = C_UnitAuras, rawget(_G, "C_Item"), PickupContainerItem
      local calls, picks = 0, 0
      C_UnitAuras = C_UnitAuras or {}
      _G.C_Item = { EquipItemByName = function(loc, dst)
        calls = calls + 1
        local here = inv[dst]
        if loc.bagID then
          inv[dst], bags[loc.bagID][loc.slotIndex] = bags[loc.bagID][loc.slotIndex], here
        else
          inv[dst], inv[loc.equipmentSlotIndex] = inv[loc.equipmentSlotIndex], here
        end
      end }
      _G.PickupContainerItem = function(b, s) picks = picks + 1 return realPick(b, s) end
      GR.Equip("Tank")
      Run()

      GR.Save("Swift", { s16 = { id = "200:0:0", name = "Axe" }, s11 = { id = "301:0:0", name = "Band" } })
      calls, picks = 0, 0
      GR.Equip("Swift")
      ok(inv[16] == axe and inv[11] == ring2 and calls == 2 and picks == 0,
        "instant swap: the set goes on in one pass, no cursor (" .. calls .. " / " .. picks .. ")")
      GR.Tick()
      ok(not GR.queue, "and the swap is finished")
      pfUI_config.gear.instant = "0"
      calls = 0
      GR.Equip("Tank")
      Run()
      ok(calls == 0 and GR.IsEquipped("Tank"), "Instant swap off: the one-a-tick queue")
      pfUI_config.gear.instant = "1"
      C_UnitAuras, _G.C_Item, _G.PickupContainerItem = savedAuras, savedItem, realPick
    end
    -- without ClassicAPI too, every piece in the click itself (17 Nov 2026, Wolfahrt: "it doesnt
    -- change every piece of stuff instantly where ItemRack does"), and a second set right after
    do
      GR.Equip("Tank")
      Run()
      GR.Equip("Swift")
      ok(inv[16] == axe and inv[11] == ring2, "a set goes on in one pass with the cursor")
      GR.Equip("Tank")
      ok(GR.IsEquipped("Tank"), "and another set straight after goes on at once too")
      -- a slot still locked from the last swap waits; the others go now
      local realLock = IsInventoryItemLocked
      _G.IsInventoryItemLocked = function(i) return i == 16 end
      GR.Equip("Swift")
      ok(inv[11] == ring2 and inv[16] == sword and GR.queue, "a locked slot waits, the rest go")
      _G.IsInventoryItemLocked = realLock
      GR.Tick()
      ok(inv[16] == axe and not GR.queue, "and it goes on when the lock clears")
      GR.Equip("Tank")
      Run()
    end
    -- (19 Dec 2026, Big Ouwl) re-enchanted after the set was saved: the same copy in its own slot is
    -- right - it was picked up and put back every tick for 5-10 s
    do
      local LC = pfUI.api.libclient
      local keepGuid, keep13, realPick = LC.ItemGUID, inv[13], PickupInventoryItem
      local picks = 0
      inv[13] = Item(400, "Idol", "INVTYPE_TRINKET", 55)
      _G.PickupInventoryItem = function(i) picks = picks + 1 return realPick(i) end
      LC.ItemGUID = function(b, s) if not b and s == 13 and inv[13] then return "G400" end end
      GR.Save("Reench", { s13 = { id = "400:0:0", full = "400:0:0:0", guid = "G400", name = "Idol" } })
      GR.ForgetWhere()
      GR.Equip("Reench")
      for i = 1, 5 do GR.Tick() end
      ok(picks == 0 and not GR.queue and GR.IsEquipped("Reench"), "re-enchanted item (same GUID): nothing is moved (" .. picks .. " pick-ups)")
      LC.ItemGUID = nil
      GR.ForgetWhere()
      GR.Equip("Reench")
      for i = 1, 5 do GR.Tick() end
      ok(picks == 0 and not GR.queue and GR.IsEquipped("Reench"), "and without ClassicAPI it counts as worn, not missing")
      bags[1][2] = Item(400, "Idol", "INVTYPE_TRINKET")
      GR.ForgetWhere()
      ok(not GR.IsEquipped("Reench"), "but the copy with the saved enchant is still preferred")
      bags[1][2] = nil
      GR.Delete("Reench")
      LC.ItemGUID, inv[13], _G.PickupInventoryItem = keepGuid, keep13, realPick
      GR.ForgetWhere()
      GR.Equip("Tank")
      Run()
    end
    -- (18 Nov 2026, Wolfahrt: unequip a set / go back to the previous one from a macro)
    do
      SlashCmdList.PFGEAR("equip swift")
      Run()
      ok(GR.IsEquipped("Swift"), "/gear equip finds a set whatever its capitals")
      ok(pfUI_config.gear.previous == "Tank", "the set worn before is remembered")
      SlashCmdList.PFGEAR("back")
      Run()
      ok(GR.IsEquipped("Tank") and pfUI_config.gear.previous == "Swift", "/gear back puts the previous set back on")
      SlashCmdList.PFGEAR("toggle Swift, Tank")
      Run()
      ok(GR.IsEquipped("Swift"), "/gear toggle a, b swaps to the other set")
      SlashCmdList.PFGEAR("unequip Swift")
      Run()
      ok(GR.IsEquipped("Tank"), "/gear unequip <set> takes it off, back to what was worn")
      GR.Equip("Tank")
      Run()
    end
    -- key bindings and /gear
    sets.Tank.key = "3"
    GR.Changed()
    ok(BINDING_NAME_PFGEAR3 == "Gear set 3: Tank", "key 3 is named after its set in Key Bindings")
    GR.KeyPress(3)
    Run()
    ok(GR.IsEquipped("Tank"), "the key puts the set on")
    SlashCmdList.PFGEAR("save Bank")
    ok(sets.Bank ~= nil, "/gear save")
    ok(GR.Rename("Bank", "Bank alt") and sets["Bank alt"] and not sets.Bank, "a set can be renamed")
    -- the Gear page: tiles for the sets, the slots of the one picked
    local O = pfUI.octoui and pfUI.octoui.Options
    local GO = pfUI.gearOcto
    -- phase 3: the queue waits while casting / dead, and says why
    do
      local uci = UnitCastingInfo
      local casting = true
      pfUI.env.UnitCastingInfo = function() if casting then return "Frostbolt" end end
      _G.UnitCastingInfo = pfUI.env.UnitCastingInfo
      ok(GR.Blocked() == "casting", "gear cannot change while casting")
      casting = nil
      ok(GR.Blocked() == nil, "and can once the cast ends")
      pfUI.env.UnitCastingInfo, _G.UnitCastingInfo = uci, uci
      ok(GR.WaitText({ name = "Tank", waiting = "dead" }) == "Tank: it goes on when you are alive again", "the wait is explained")
    end
    -- the trinket queue (TrinketMenu's rules, written fresh)
    local Q = GR.tq
    ok(Q and Q.Pick and GR.ToggleQueue and pfUI.octoui.Options.BUILD.gearqueue, "the trinket queue and its page are there")
    if Q then
      local pg, pe = pcall(function() pfUI.octoui.Options:Page("gearqueue") end)
      ok(pg, "the Trinket queue page builds: " .. tostring(pe))
      local saved = { GR.Worn, GR.Bags, GR.EquipLoc, Q.HasUse, Q.Left, GR.EquipItem, GR.InvTex }
      -- worn: A in the top slot; in the bags: B and C
      local worn = { [13] = "100:0:0" }
      local cds = { ["100"] = 0, ["200"] = 0, ["300"] = 0 }
      GR.Worn = function(inv) local id = worn[inv] return id, id and ("|Hitem:" .. id .. ":0|h[T" .. id .. "]|h") end
      GR.Bags = function() return {
        { bag = 0, slot = 1, id = "200:0:0", link = "|Hitem:200:0:0:0|h[T200]|h" },
        { bag = 0, slot = 2, id = "300:0:0", link = "|Hitem:300:0:0:0|h[T300]|h" } } end
      GR.EquipLoc = function() return "INVTYPE_TRINKET" end
      GR.InvTex = function() return "x" end
      Q.HasUse = function() return true end
      Q.Left = function(t) return cds[t.base] or 0 end
      local put
      GR.EquipItem = function(inv, item) put = inv .. "=" .. item.id end
      local q = Q.Slot(13)
      q.on, q.paused, q.order = "1", nil, { "200", "100", "300", "stop" }
      for _, k in ipairs({ "100", "200", "300" }) do pfUI_config.gear.tflags[k] = nil end
      -- A ready to use: it stays
      ok(Q.Pick(13) == nil, "the worn trinket ready to use stays on")
      -- A on cooldown (2 min left): the first ready one above the mark goes on
      cds["100"] = 120
      local t = Q.Pick(13)
      ok(t and t.base == "200", "on cooldown: the first ready trinket goes on (" .. tostring(t and t.base) .. ")")
      -- B with 25 s left counts as ready (putting it on starts 30 s anyway)
      cds["200"] = 25
      t = Q.Pick(13)
      ok(t and t.base == "200", "30 seconds or less counts as ready")
      -- B with 50 s left: C is below the mark only if listed after stop - here it is above
      cds["200"] = 50
      t = Q.Pick(13)
      ok(t and t.base == "300", "the next ready one when the first is not")
      q.order = { "200", "100", "stop", "300" }
      ok(Q.Pick(13) == nil, "nothing below the stop mark is used")
      -- Priority: A ready, B above it ready and Priority -> B
      cds["100"], cds["200"] = 0, 0
      Q.Flags("200").prio = "1"
      t = Q.Pick(13)
      ok(t and t.base == "200", "a ready Priority trinket above takes over")
      Q.Flags("200").prio = "0"
      -- Pause on the worn one: nothing happens
      Q.Flags("100").pause = "1"
      cds["100"] = 120
      ok(Q.Pick(13) == nil and Q.state[13] == "pause", "a Pause trinket worn holds the queue")
      Q.Flags("100").pause = "0"
      -- Process swaps one in through EquipItem (out of combat, nothing running)
      local inq = GR.queue
      GR.queue = nil
      Q.Process()
      ok(put == "13=200:0:0", "the queue puts it on (" .. tostring(put) .. ")")
      GR.queue = inq
      q.on = "0"
      GR.Worn, GR.Bags, GR.EquipLoc, Q.HasUse, Q.Left, GR.EquipItem, GR.InvTex =
        saved[1], saved[2], saved[3], saved[4], saved[5], saved[6], saved[7]
    end
    -- phase 3: automatic swaps
    local GE = GR.events
    ok(GE and GE.Check and pfUI.octoui.Options.BUILD.gearevents, "automatic swaps and their page are there")
    local pgood, perr = pcall(function() pfUI.octoui.Options:Page("gearevents") end)
    ok(pgood, "the Automatic swaps page builds: " .. tostring(perr))
    -- Rename (user, 24 Oct 2026): the button / right-click ask for a new name
    if GO and GO.AskRename then
      local first = GR.Sets()[1]
      GO.AskRename(first)
      local d = _G["pfQuestionDialog"]
      ok(d and d.input and d.input.text == first, "Rename asks with the old name filled in")
      if d and d.input and d.yes then
        d.input:SetText("Renamed set")
        d.yes:Click()
        ok(pfUI_config.gear.sets["Renamed set"] and not pfUI_config.gear.sets[first], "the set has its new name")
        GR.Rename("Renamed set", first)
      end
    end
    -- seen in game 24 Oct: Wear stayed clickable for a set that was worn
    if GO and GO.wear and GO.Paint then
      local ie = GR.IsEquipped
      GR.IsEquipped = function() return true end
      GO.edit = GR.Sets()[1]
      pcall(GO.Paint)
      ok(GO.wear:IsEnabled() ~= 1 and (GO.wear.text or GO.wear.label.text) == "Worn", "Wear is greyed out while the set is worn")
      GR.IsEquipped = function() return false end
      pcall(GO.Paint)
      ok(GO.wear:IsEnabled() == 1 and (GO.wear.text or GO.wear.label.text) == "Wear", "and back when it is not")
      GR.IsEquipped = ie
    end
    -- seen in game 24 Oct: a set made after the page was built was not in its menus
    do
      local W = pfUI.octoui.W
      local names = { "A" }
      local box = W.MiniDrop(UIParent, 120, function()
        local o = {}
        for _, n in ipairs(names) do table.insert(o, { key = n, label = n }) end
        return o
      end, function() return "A" end, function() end)
      table.insert(names, "Brand new")
      box:Click()
      local found
      for _, m in ipairs(W.menus) do
        if m:IsShown() then
          for _, e in ipairs({ m:GetChildren() }) do if e.key == "Brand new" then found = true end end
        end
      end
      ok(found, "a dropdown's menu is read again when it opens")
      W.CloseMenus()
      -- the Options button / right-click on a set open the window itself
      pfUI.gui:Hide()
      if pfUI.plates and pfUI.plates.OpenSection then
        pfUI.plates.OpenSection("gearsets")
        ok(pfUI.gui:IsShown() and pfUI.octoui.Options.current == "o:gearsets", "opening a Gear page from outside shows the window")
        pfUI.gui:Hide()
      end
    end
    if GE then
      local equip, wear, worn = GR.Equip, GR.Wear, GR.IsEquipped
      local got, back
      GR.Equip = function(n) got = n end
      GR.Wear = function(n, slots) back = slots end
      GR.IsEquipped = function() return false end
      pfUI_config.gear.sets.Riding = { icon = "x", slots = { s8 = { id = "1:0:0", name = "Riding boots", tex = "" } } }
      GE.Cfg("mount").on, GE.Cfg("mount").set, GE.Cfg("mount").back = "1", "Riding", "1"
      local m = IsMounted
      local up = true
      _G.IsMounted = function() return up end
      pfUI.env.IsMounted = _G.IsMounted
      GE.Check()
      ok(got == "Riding" and GE.state.active == "mount|Riding", "mounting wears the riding set")
      up = false
      GE.Check()
      ok(back and back.s8 ~= nil and GE.state.active == nil, "getting off puts back what was worn in its slots")
      _G.IsMounted, pfUI.env.IsMounted = m, m

      -- (11 Nov 2026, Wolfahrt) target level triggers, and a set per talent spec
      local stubs = { "UnitExists", "UnitCanAttack", "UnitIsDead", "UnitLevel", "UnitClassification" }
      local keepT = {}
      for _, n in ipairs(stubs) do keepT[n] = { rawget(_G, n), rawget(pfUI.env, n) } end
      local tlevel, tclass, there = 60, "elite", true
      local function Stub(n, f) _G[n] = f pfUI.env[n] = f end
      Stub("UnitExists", function(u) return u == "target" and there end)
      Stub("UnitCanAttack", function() return true end)
      Stub("UnitIsDead", function() return false end)
      Stub("UnitLevel", function() return tlevel end)
      Stub("UnitClassification", function() return tclass end)
      pfUI_config.gear.sets.Trash = { icon = "x", slots = { s1 = { id = "2:0:0", name = "Hat", tex = "" } } }
      pfUI_config.gear.sets.Boss = { icon = "x", slots = { s1 = { id = "3:0:0", name = "Helm", tex = "" } } }
      pfUI_config.gear.sets.TankBoss = { icon = "x", slots = { s1 = { id = "4:0:0", name = "Tank helm", tex = "" } } }
      GE.Cfg("tmob").on, GE.Cfg("tmob").set = "1", "Trash"
      GE.Cfg("tboss").on, GE.Cfg("tboss").set = "1", "Boss"
      local lvl, specnow = pfUI_config.gear.bosslevel, pfUI_config.gear.specnow
      pfUI_config.gear.bosslevel, pfUI_config.gear.specnow = "63", nil
      got = nil GE.Check()
      ok(got == "Trash", "a level 60 target: the not-a-boss set (" .. tostring(got) .. ")")
      tlevel = 63 got = nil GE.Check()
      ok(got == "Boss", "level 63 and up: the boss set")
      tlevel, tclass = -1, "elite" got = nil GE.Check()
      ok(got == nil and GE.state.active == "tboss|Boss", "a skull level is a boss too (no swap again)")
      tlevel, tclass = 55, "worldboss" got = nil GE.Check()
      ok(got == nil and GE.state.active == "tboss|Boss", "and so is a world boss of any level")
      GE.Cfg("tboss").specsets = { ["2"] = "TankBoss" }
      pfUI_config.gear.specnow = "2" got = nil GE.Check()
      ok(got == "TankBoss", "in spec 2 the boss event wears that spec's set (" .. tostring(got) .. ")")
      pfUI_config.gear.specnow = "1" got = nil GE.Check()
      ok(got == "Boss", "in a spec without its own set: the usual one")
      -- no Brainwashing Device spec: the talent tree with most points picks the set
      pfUI_config.gear.sets.DestroBoss = { icon = "x", slots = { s1 = { id = "5:0:0", name = "Destro helm", tex = "" } } }
      local tabs = { rawget(_G, "GetNumTalentTabs"), rawget(_G, "GetTalentTabInfo"), rawget(pfUI.env, "GetNumTalentTabs"), rawget(pfUI.env, "GetTalentTabInfo") }
      local pts = { 31, 0, 20 }
      Stub("GetNumTalentTabs", function() return 3 end)
      Stub("GetTalentTabInfo", function(i) return ({ "Affliction", "Demonology", "Destruction" })[i], "x", pts[i] end)
      GE.Cfg("tboss").treesets = { ["3"] = "DestroBoss" }
      pfUI_config.gear.specnow = nil got = nil GE.Check()
      ok(got == nil and GE.state.active == "tboss|Boss", "mostly Affliction (no set of its own): the usual boss set stays on ("
        .. tostring(GE.state.active) .. ")")
      pts = { 11, 0, 40 } got = nil GE.Check()
      ok(got == "DestroBoss", "mostly Destruction: its own boss set (" .. tostring(got) .. ")")
      _G.GetNumTalentTabs, _G.GetTalentTabInfo, pfUI.env.GetNumTalentTabs, pfUI.env.GetTalentTabInfo = tabs[1], tabs[2], tabs[3], tabs[4]
      pfUI_config.gear.sets.DestroBoss = nil
      -- automatic swaps may keep their weapons till combat ends (a weapon swap costs a global cooldown)
      local fight, acw = rawget(_G, "UnitAffectingCombat"), pfUI_config.gear.autocombatweapons
      _G.UnitAffectingCombat = function() return true end
      pfUI_config.gear.autocombatweapons = "0"
      ok(GR.WaitsForCombat({ auto = true }, 16) and not GR.WaitsForCombat({}, 16) and GR.WaitsForCombat({}, 1),
        "in combat: an automatic swap's weapon waits, your own swaps' weapons do not, armour always waits")
      pfUI_config.gear.autocombatweapons = "1"
      ok(not GR.WaitsForCombat({ auto = true }, 16), "switched on, automatic swaps change weapons in combat")
      _G.UnitAffectingCombat, pfUI_config.gear.autocombatweapons = fight, acw
      there = false back = nil GE.Check()
      ok(GE.state.active == nil, "no target: the event ends")
      for _, n in ipairs(stubs) do _G[n], pfUI.env[n] = keepT[n][1], keepT[n][2] end
      pfUI_config.gear.bosslevel, pfUI_config.gear.specnow = lvl, specnow
      pfUI_config.gear.events.tmob, pfUI_config.gear.events.tboss = nil, nil
      pfUI_config.gear.sets.Trash, pfUI_config.gear.sets.Boss, pfUI_config.gear.sets.TankBoss = nil, nil, nil
      GR.Equip, GR.Wear, GR.IsEquipped = equip, wear, worn
      pfUI_config.gear.events.mount, pfUI_config.gear.sets.Riding = nil, nil
    end
    -- slot buttons bindable by hovering (user, 24 Oct 2026)
    do
      local sb = GR.slotbar and GR.slotbar.buttons and GR.slotbar.buttons[16] or pfGearSlot16
      ok(sb and sb.pfBinding == "PFGEARSLOT16" and sb.pfHoverbind, "the main hand slot button has a key binding and a hover-bind overlay")
      ok(pfGearTrinket1 and pfGearTrinket1.pfBinding == "PFGEARSLOT13", "the trinket buttons too")
      if sb and sb.pfHoverbind then
        local binds, saved = {}, { SetBinding, GetMouseFocus, SaveBindings, GetBindingKey }
        _G.SetBinding = function(k, a) binds[k] = a return 1 end
        _G.SaveBindings = function() end
        _G.GetMouseFocus = function() return sb.pfHoverbind end
        _G.GetBindingKey = function(a) for k, v in pairs(binds) do if v == a then return k end end end
        -- seen in game 24 Oct: hovering it left a stray "this" in pfUI's
        -- environment, and every pfUI script after it read the wrong frame
        Mock.Run(sb.pfHoverbind, "OnEnter")
        Mock.Run(sb.pfHoverbind, "OnLeave")
        ok(rawget(pfUI.env, "this") == nil, "hovering a gear button's overlay leaves UpsiUI's 'this' alone")
        Mock.Run(sb.pfHoverbind, "OnKeyUp", "F")
        ok(binds.F == "PFGEARSLOT16", "hovering it and pressing F binds F to it")
        GR.ShowKeys()
        ok(sb.hotkey.text == "F", "its key shows in the corner (" .. tostring(sb.hotkey.text) .. ")")
        _G.SetBinding, _G.GetMouseFocus, _G.SaveBindings, _G.GetBindingKey = saved[1], saved[2], saved[3], saved[4]
      end
      local KM = pfUI.keymap
      if KM then
        local t = GetInventoryItemTexture
        _G.GetInventoryItemTexture = function(_, inv) if inv == 16 then return "Interface\\Icons\\INV_Sword_04" end end
        local iv = GR.InvTex
        GR.InvTex = function(inv) if inv == 16 then return "Interface\\Icons\\INV_Sword_04" end end
        ok(KM.Describe("PFGEARSLOT16") == "Interface\\Icons\\INV_Sword_04", "the Key Map shows the worn item's picture on that key")
        GR.InvTex = iv
        _G.GetInventoryItemTexture = t
      end
    end
    if GO and GO.TexOf then
      -- seen in game 24 Oct: a set saved with the game's placeholder picture
      -- (INV_Robe_02, missing on this client) drew blank; the picture now
      -- comes from the item itself, any enchant
      ok(not GR.GoodTex("Interface\\Icons\\INV_Robe_02") and GR.GoodTex("Interface\\Icons\\INV_Sword_04"), "the placeholder picture is refused")
      local w, t, b = GR.Worn, GetInventoryItemTexture, GR.Bags
      GR.Worn = function(inv) if inv == 7 then return "47204:999:0" end end
      _G.GetInventoryItemTexture = function(_, inv) if inv == 7 then return "Interface\\Icons\\INV_Pants_08" end end
      GR.Bags = function() return {} end
      local gl0 = GetInventoryItemLink
      _G.GetInventoryItemLink = function(_, inv) if inv == 7 then return "|Hitem:47204:999:0:0|h[Trousers]|h" end end
      ok(GO.TexOf("47204:3025:0", 7) == "Interface\\Icons\\INV_Pants_08", "the worn copy's picture, whatever its enchant")
      _G.GetInventoryItemLink = gl0
      GR.Worn, _G.GetInventoryItemTexture, GR.Bags = w, t, b
      -- worn custom items keep giving the placeholder: GetItemInfo has the real one
      local gl, gi = GetInventoryItemLink, _G.GetItemInfo
      _G.GetInventoryItemTexture = function() return "Interface\\Icons\\INV_Robe_02" end
      _G.GetInventoryItemLink = function() return "|cffa335ee|Hitem:47198:2544:0:0|h[Coronet of Prophecy]|h|r" end
      _G.GetItemInfo = function(s) if s == "item:47198" then return "Coronet of Prophecy", s, 4, 60, "Armor", "Cloth", 1, "INVTYPE_HEAD", "Interface\\Icons\\INV_Crown_01" end end
      ok(GR.InvTex(1) == "Interface\\Icons\\INV_Crown_01", "a worn item's picture skips the placeholder (" .. tostring(GR.InvTex(1)) .. ")")
      -- a morph's picture (DmorphOcto) is not the item's: the real one wins
      _G.GetInventoryItemTexture = function() return "Interface\\Icons\\INV_Sword_04" end
      ok(GR.InvTex(1) == "Interface\\Icons\\INV_Crown_01", "the real item's picture, not the morph's")
      -- a two-hander hides the empty off-hand button
      _G.GetInventoryItemLink = function(_, inv) if inv == 16 then return "|Hitem:18609:0:0:0|h[Anathema]|h" end end
      _G.GetItemInfo = function(s) if s == "item:18609" then return "Anathema", s, 4, 60, "Weapon", "Staves", 1, "INVTYPE_2HWEAPON", "Interface\\Icons\\INV_Staff_12" end end
      ok(GR.TwoHanded(), "a staff counts as two-handed")
      local f = CreateFrame("Frame", nil, UIParent)
      local bts = { [16] = CreateFrame("Button", nil, f), [17] = CreateFrame("Button", nil, f) }
      for _, bt in pairs(bts) do bt.icon = bt:CreateTexture() end
      ok(GR.LayoutSlots(f, bts, { 16, 17 }) == 1 and not bts[17]:IsShown(), "the empty off hand hides under a two-hander")
      -- seen in game 24 Oct: the staff put away - the morph's picture stayed, the off hand stayed away
      _G.GetInventoryItemLink = function() return nil end
      _G.GetInventoryItemTexture = function() return "Interface\\Icons\\INV_Sword_04" end
      ok(GR.InvTex(16) == nil, "an empty slot shows no picture, morph or not")
      ok(GR.LayoutSlots(f, bts, { 16, 17 }) == 2 and bts[17]:IsShown(), "the off hand comes back once the two-hander is off")
      _G.GetInventoryItemTexture, _G.GetInventoryItemLink, _G.GetItemInfo = t, gl, gi
    end
    if O and GO then
      pfUI.gui:Show()
      local good, err = pcall(function() GO.Open("Tank") end)
      ok(good and O.pages.gearsets and O.pages.gearsets.frame:IsShown() and GO.slots and table.getn(GO.slots) == 19,
        "the Gear page opens with all 19 slots: " .. tostring(err))
      local shown = 0
      for _, r in ipairs(GO.rows or {}) do if r:IsShown() then shown = shown + 1 end end
      ok(shown == table.getn(GR.Sets()), "the saved sets listed on the left (" .. shown .. ")")
      ok(GO.name and GO.name:GetText() == "Tank" and GO.model, "the set's name and the character beside its slots")
      -- the slots where the character sheet has them: head top left, main hand under the middle
      local slotOf = {}
      for _, s in ipairs(GO.slots) do slotOf[s.inv] = s end
      local _, _, _, hx = slotOf[1]:GetPoint(1)
      local _, _, _, gx = slotOf[10]:GetPoint(1)
      local _, _, _, mx, my = slotOf[16]:GetPoint(1)
      ok(hx < mx and mx < gx and my < -200, "head on the left, hands on the right, weapons underneath")
      -- the tick and right-click: in the set or not
      ok(slotOf[16].tick:GetChecked(), "a slot of the set is ticked")
      _G.this, _G.arg1 = slotOf[1], "RightButton"
      slotOf[1]:GetScript("OnClick")()
      ok(sets.Tank.slots.s1 == nil and not slotOf[1].tick:GetChecked(), "right-click leaves a slot out (tick off)")
      _G.this = slotOf[1].tick
      slotOf[1].tick:GetScript("OnClick")()
      ok(sets.Tank.slots.s1 ~= nil, "the tick puts it back in")
      -- a slot's menu: the item worn there, its pair's, the bags, "take it off"
      local picked
      local fl = GR.Flyout
      GR.Flyout = function(owner, inv, onPick, opts) picked = opts.items end
      local had12 = inv[12]
      inv[12] = ring2
      GO.PickFor(slotOf[11])
      inv[12] = had12
      GR.Flyout = fl
      local hasWorn12, hasEmpty
      for _, it in ipairs(picked or {}) do
        if it == "empty" then hasEmpty = true elseif it.id == "301:0:0" then hasWorn12 = true end
      end
      ok(hasWorn12 and hasEmpty, "a ring slot's menu has the ring worn in the other slot and \"take it off\"")
      -- the character window's menus: the other ring too, and picking it swaps it across
      local had11, had12b = inv[11], inv[12]
      inv[11], inv[12] = nil, ring2
      local menuItems = GR.MenuItems(11)
      ok(menuItems[1] and menuItems[1].worn == 12, "a ring slot's menu starts with the ring worn in the other slot")
      GR.EquipItem(11, menuItems[1])
      for _ = 1, 40 do GR.Tick() end
      ok(inv[11] == ring2 and inv[12] == nil, "and picking it moves it across")
      inv[11], inv[12] = had11, had12b
      -- a picture saved blank is filled in from the worn item (seen in game)
      sets.Tank.slots.s16 = { id = GR.Worn(16), name = "x", tex = "" }
      GO.Paint()
      ok(sets.Tank.slots.s16.tex ~= "" and slotOf[16].icon:GetTexture() == sets.Tank.slots.s16.tex,
        "a blank set picture is filled in (" .. tostring(sets.Tank.slots.s16.tex) .. ")")
      -- the character: a size of its own, one point
      -- the character: on the screen itself (a model in the scaled-down window
      -- drew off to the bottom-left in game), over its spot, gone with the page
      ok(GO.model:GetParent() == UIParent and GO.spot and GO.spot:GetWidth() > 100, "the character sits on the screen, over its spot in the editor")
      pfUI.gui:Hide()
      ok(not GO.model:IsShown(), "and goes with the options window")
      pfUI.gui:Show()
      GO.Open("Tank")
      -- the icon picker: the set's items first, then the macro icons, search
      local gnm, gmi = GetNumMacroIcons, GetMacroIconInfo
      _G.GetNumMacroIcons = function() return 30 end
      _G.GetMacroIconInfo = function(i) return i <= 20 and ("Interface\\Icons\\Spell_Fire_" .. i) or ("INV_Sword_" .. i) end
      local picked2
      local pk = GO.IconPicker(slotOf[1], nil, { "Interface\\Icons\\Own" }, function(path) picked2 = path end)
      ok(pk:IsShown() and pk.shown[1] == "Interface\\Icons\\Own" and table.getn(pk.shown) == 31, "the icon picker: the set's items first, then every macro icon")
      ok(pk.shown[31] == "Interface\\Icons\\INV_Sword_30", "a bare icon name gets its folder")
      pk.search:SetText("sword")
      pk:Fill()
      ok(table.getn(pk.shown) == 10, "searching narrows it (" .. table.getn(pk.shown) .. ")")
      _G.this = pk.buttons[1]
      pk.buttons[1]:GetScript("OnClick")()
      ok(picked2 == "Interface\\Icons\\INV_Sword_21" and not pk:IsShown(), "a click picks it and closes")
      _G.GetNumMacroIcons, _G.GetMacroIconInfo = gnm, gmi
      -- New set: what you wear, picked and named
      local before = table.getn(GR.Sets())
      GO.NewSet()
      ok(table.getn(GR.Sets()) == before + 1 and GO.edit and sets[GO.edit], "New set saves what you wear and picks it")
      GR.Delete(GO.edit)
      GO.edit = "Tank"
      pfUI.gui:Hide()
    end
    -- slot buttons (phase 2): the slots picked, laid out, a click uses the item
    if GR.slotbar then
      local wasList, wasBar = pfUI_config.gear.slotlist, pfUI_config.gear.slotbar
      pfUI_config.gear.slotbar, pfUI_config.gear.slotlist = "1", "16,13"
      GR.Changed()
      local sb = GR.slotbar
      ok(sb:IsShown() and sb.buttons[16]:IsShown() and sb.buttons[13]:IsShown() and not sb.buttons[1]:IsShown(),
        "the slot buttons show the slots picked")
      local _, _, _, x13 = sb.buttons[13]:GetPoint(1)
      ok(x13 == 40, "in the order picked, size + spacing apart (" .. tostring(x13) .. ")")
      ok(GR.ToggleSlot(1) and pfUI_config.gear.slotlist == "16,13,1" and sb.buttons[1]:IsShown(), "a slot put on the bar")
      ok(not GR.ToggleSlot(13) and pfUI_config.gear.slotlist == "16,1", "and one taken off")
      local used
      local uii = UseInventoryItem
      _G.UseInventoryItem = function(i) used = i end
      _G.this, _G.arg1 = sb.buttons[16], "LeftButton"
      sb.buttons[16]:GetScript("OnClick")()
      _G.UseInventoryItem = uii
      ok(used == 16, "a click uses the item in that slot")
      -- hidden items: Alt-click in a menu hides it, Alt held shows it again
      -- (a ring is in the bags by now)
      local ringList = GR.ItemsFor(11, true)
      local rings = table.getn(ringList)
      local rid = ringList[1] and ringList[1].id
      GR.SetHidden(rid, true)
      local alt = IsAltKeyDown
      _G.IsAltKeyDown = function() return false end
      local hiddenNow = table.getn(GR.ItemsFor(11, true))
      _G.IsAltKeyDown = function() return true end
      local withAlt = GR.ItemsFor(11, true)
      _G.IsAltKeyDown = alt
      GR.SetHidden(rid, false)
      ok(rings >= 1 and hiddenNow == rings - 1 and table.getn(withAlt) == rings and withAlt[1].hidden,
        "a hidden item is left out of the menus, and shown dimmed with Alt (" .. rings .. "/" .. hiddenNow .. "/" .. table.getn(withAlt) .. ")")
      -- the Slot buttons page: picks lit, the sample bar drawn
      local O2 = pfUI.octoui and pfUI.octoui.Options
      if O2 then
        pfUI.gui:Show()
        local good, err = pcall(function() O2:Select("o:gearslots") end)
        ok(good and O2.pages.gearslots and pfUI.gearOcto.picks and table.getn(pfUI.gearOcto.picks) == 19
          and pfUI.gearOcto.sampleButtons[16]:IsShown(), "the Slot buttons page with its preview: " .. tostring(err))
        pfUI.gui:Hide()
      end
      pfUI_config.gear.slotlist, pfUI_config.gear.slotbar = wasList, wasBar
      GR.Changed()
    end
    -- a cooldown that ends says so
    do
      local b = { inv = 13, cd = CreateFrame("Model"), num = UIParent:CreateFontString(nil, "OVERLAY"),
                  icon = UIParent:CreateTexture(nil, "ARTWORK") }
      local cdOn = true
      local gic = GetInventoryItemCooldown
      _G.GetInventoryItemCooldown = function() if cdOn then return GetTime() - 10, 120, 1 end return 0, 0, 1 end
      local said
      local nt = GR.Notify
      GR.Notify = function(link, what) said = what end
      GR.PaintCooldown(b)
      cdOn = false
      GR.PaintCooldown(b)
      GR.Notify = nt
      _G.GetInventoryItemCooldown = gic
      ok(said == " is ready", "an item's cooldown ending is announced")
    end
    -- the trinket bar and the character window panel follow their switches
    pfUI_config.gear.trinketbar = "0"
    GR.Changed()
    ok(not GR.trinkets:IsShown(), "the trinket bar can be switched off")
    pfUI_config.gear.trinketbar = "1"
    GR.Changed()
    ok(GR.trinkets:IsShown(), "and on")
    -- (25 Dec 2026, user: "i cant see my trinket menu anywhere when i enable it")
    do
      local G, Q = pfUI_config.gear, GR.tq
      local bar, list, tq = G.slotbar, G.slotlist, G.tqueue
      G.tqueue, G.trinketbar, G.slotbar, G.slotlist = {}, "0", "1", "16,17,18"
      GR.Changed()
      Q.Switch(13, true)
      ok(Q.Slot(13).on == "1" and GR.trinkets:IsShown(), "the trinket queue switched on shows the trinket bar")
      Q.Switch(13, false)
      ok(Q.Slot(13).on == "0" and GR.trinkets:IsShown(), "switched off: the bar stays, it has its own switch")
      G.trinketbar, G.slotlist = "0", "13,14,16"
      GR.Changed()
      Q.Switch(14, true)
      ok(Q.Slot(14).on == "1" and not GR.trinkets:IsShown(), "slot buttons with your trinkets on them: no second bar")
      G.slotbar, G.slotlist, G.tqueue, G.trinketbar = bar, list, tq, "1"
      GR.Changed()
    end

    for k in pairs(sets) do sets[k] = nil end
    for k, v in pairs(wasSets) do sets[k] = v end
    pfUI_config.gear.current, pfUI_config.gear.before = wasCur, wasBefore
    GR.queue = nil
    for name, fn in pairs(saved) do _G[name] = fn end
  end
end

-- the set button: a trinket the queue swapped does not stop the set counting,
-- and a set with a piece changed by hand still shows (user, 25 Oct 2026: "No set")
do
  local GR = pfUI.gear
  if GR and GR.Match then
    local sets, worn, tq = pfUI_config.gear.sets, GR.Worn, pfUI_config.gear.tqueue
    local keep = sets.OctoTestSet
    local wearing = { [1] = "10:0:0", [3] = "11:0:0", [5] = "12:0:0", [7] = "13:0:0", [13] = "99:0:0" }
    GR.Worn = function(inv) local id = wearing[inv] return id, id and ("|Hitem:" .. id .. ":0|h[x]|h") end
    sets.OctoTestSet = { slots = { s1 = { id = "10:0:0" }, s3 = { id = "11:0:0" }, s5 = { id = "12:0:0" }, s7 = { id = "13:0:0" }, s13 = { id = "50:0:0" } } }
    pfUI_config.gear.tqueue = { ["13"] = { on = "1", order = { "stop" } } }
    ok(GR.IsEquipped("OctoTestSet"), "a trinket swapped by its queue does not stop the set counting as worn")
    pfUI_config.gear.tqueue = { ["13"] = { on = "0", order = { "stop" } } }
    local name, partly = GR.Current()
    ok(not GR.IsEquipped("OctoTestSet") and name == "OctoTestSet" and partly, "one piece changed: the set still shows, marked as part")
    sets.OctoTestSet, GR.Worn, pfUI_config.gear.tqueue = keep, worn, tq
  end
end

-- talent specs (1 Nov 2026): splits compare tree by tree, and two slots with
-- the same tree totals (Spec 1 and Spec 3 both 23/28/0, other talents inside
-- the trees) are told apart only by the one switched to last - never both ACTIVE
do
  local GS = pfUI.gear and pfUI.gear.specs
  if GS and GS.Read and GS.Same then
    local wasTab, specs, now = _G.GetTalentTabInfo, pfUI_config.gear.specs, pfUI_config.gear.specnow
    pfUI_config.gear.specs, pfUI_config.gear.specnow = {}, nil
    local split = { 23, 28, 0 }
    _G.GetTalentTabInfo = function(i) return "Tree" .. i, "tex", split[i] end
    local function Set(slot, a, b, c) local s = GS.Ensure(slot) s.t1, s.t2, s.t3 = a, b, c end
    Set(1, 23, 28, 0) Set(2, 0, 14, 30) Set(3, 23, 28, 0) Set(4, 28, 23, 0)
    ok(not GS.Same(23, 28, 0, 28, 23, 0), "31/20/0 and 20/31/0 are different specs (tree by tree)")
    ok(not GS.IsActive(4), "a slot with the same points in other trees is not ACTIVE")
    ok(not GS.IsActive(1) and not GS.IsActive(3), "two slots with the same tree totals and no known switch: neither is ACTIVE")
    pfUI_config.gear.specnow = "3"
    ok(GS.IsActive(3) and not GS.IsActive(1), "the one switched to last is ACTIVE, the twin is not")
    split = { 0, 14, 30 }
    ok(GS.IsActive(2) and not GS.IsActive(3), "your talents changed to slot 2's: slot 2 is ACTIVE")
    pfUI_config.gear.specs, pfUI_config.gear.specnow, _G.GetTalentTabInfo = specs, now, wasTab
  end
end

-- leaving layout mode leaves every frame you did not move where it is (user,
-- 26 Oct 2026: Escape after Move Frames moved the meters)
do
  if pfUI.unlock and pfUI.api.UpdateMovable then
    local f = CreateFrame("Frame", "pfOctoTestStay", UIParent)
    f:SetWidth(20) f:SetHeight(20)
    f:SetPoint("CENTER", UIParent, "CENTER", 10, 10)
    pfUI.api.UpdateMovable(f)
    pfUI_config.position.pfOctoTestStay = { anchor = "CENTER", xpos = 500, ypos = 500 }
    f:ClearAllPoints()
    f:SetPoint("CENTER", UIParent, "CENTER", 10, 10)
    pfUI.unlock:Show()
    pfUI.unlock:Hide()
    local p = { f:GetPoint() }
    local x = type(p[2]) == "number" and p[2] or p[4]
    ok(x == 10, "a frame not moved in layout mode stays where it was (" .. tostring(x) .. ")")
    pfUI_config.position.pfOctoTestStay = nil
    pfUI.movables.pfOctoTestStay = nil
  end
end

-- the tooltip anchor's size in layout mode is the game tooltip's size
do
  local a = pfUI.tooltip and pfUI.tooltip.anchorframe
  if a and GameTooltip and GameTooltip.GetScale then
    a:SetScale(1.4)
    ok(math.abs((GameTooltip:GetScale() or 0) - 1.4) < .01, "a bigger tooltip box makes the tooltip bigger")
    a:SetScale(1)
  end
end

-- the preview help strips: keys and what they do, read from the old text
do
  local W = pfUI.octoui.W
  local pr = W.HowToPairs("|cff3399ffClick|r a part  its settings     |cff3399ffShift + wheel|r  size")
  ok(table.getn(pr) == 2 and pr[1][1] == "Click" and pr[1][2] == "a part  its settings" and pr[2][1] == "Shift + wheel",
    "a help strip's keys and actions are read apart")
  local pl = W.HowToPairs("Click a bar: its settings          Shift + wheel: button size")
  ok(table.getn(pl) == 2 and pl[1][1] == "Click a bar" and pl[2][2] == "button size", "plain \"Key: action\" help is read too")
  ok(string.find(W.HowIcon("Wheel", "zoom in"), "Spyglass") and string.find(W.HowIcon("Drag", "move"), "Pickup"), "each key gets a picture")
end

-- (22 Dec 2026, user: "Make all these CLEAR ... on all pages") a gold tag, a button per key, all inside the bar
do
  local W, O = pfUI.octoui.W, pfUI.octoui.Options
  local p = W.Page(UIParent)
  for _, t in ipairs({ "Click: options     Drag: move     Shift + wheel: size",
    "Right-click: messages and a new area on the empty screen     Click: its options and everything else     Drag: move it anywhere     Shift + wheel: the size of the text     Move frames: place it" }) do
    local band = W.Row(p, 20)
    W.HowTo(p, band, t, nil, 0)
    local bar, over = band.bar, nil
    for _, c in ipairs(bar.caps) do if c.right > W.PW - 28 then over = c.right end end
    ok(bar.tag and table.getn(bar.caps) == table.getn(W.HowToPairs(t)) and not over, "the preview bar shows every key inside its edges (" .. tostring(over) .. ")")
  end
  -- the two big buttons on both combat text pages
  O:Select("o:ctplates")
  O:Select("o:ctareas")
  local CT, w = pfUI.sctB.SCT, pfUI.sctB.SCT.whereButtons
  ok(w and w.ctplates and w.ctareas, "Over nameplates / Scrolling areas on top of both pages")
  local was = CT.OnPlates()
  Mock.Run(w.ctareas[2], "OnClick", "LeftButton")
  ok(not CT.OnPlates() and w.ctareas[2].picked and not w.ctareas[1].picked, "Scrolling areas: in use and lit")
  Mock.Run(w.ctareas[1], "OnClick", "LeftButton")
  ok(CT.OnPlates() and w.ctplates[1].picked and not w.ctplates[2].picked, "Over nameplates: in use and lit")
  CT.SetWhere(was)
end

-- the trinket queue from the bar (25 Oct 2026): the cog is a button, right-click
-- opens a quick menu; item tooltips can be off and never cover the item menu
do
  local GR = pfUI.gear
  if GR and GR.QueueMenu and GR.trinkets then
    local b = GR.trinkets.slots[1]
    if GR.tq and GR.tq.Paint then GR.tq.Paint() end
    ok(b.qbtn and b.qbtn:GetScript("OnClick"), "the cog on a trinket is a button")
    local good, err = pcall(GR.QueueMenu, b, 13)
    ok(good and GR.qmenu, "right-click opens the quick queue menu: " .. tostring(err))
    if GR.qmenu then GR.qmenu:Hide() end
    local was = pfUI_config.gear.tooltips
    pfUI_config.gear.tooltips = "0"
    ok(not GR.TipsOn(), "item tooltips can be switched off")
    pfUI_config.gear.tooltips = was
    ok(pcall(GR.TipClear, true), "keeping the tooltip off the item menu runs")
  end
end

-- the updated ClassicAPI (25 Oct 2026): item GUIDs, soulbound bit, line of
-- sight, clipboard, PLAYER_SWING - stand-ins shaped like its docs
do
  local LC = pfUI.api.libclient
  local was = { C_Item = _G.C_Item, UnitInLineOfSight = _G.UnitInLineOfSight, CopyToClipboard = _G.CopyToClipboard,
                C_UnitAuras = _G.C_UnitAuras, C_SwingTimer = _G.C_SwingTimer, C_EventUtils = _G.C_EventUtils }
  ok(LC.ItemGUID(0, 1) == nil and LC.IsBound(0, 1) == nil and LC.Copy("x") == nil, "without ClassicAPI the new calls say nothing")
  local copied
  _G.C_Item = {
    GetItemGUID = function(loc) return loc.bagID and ("0xB" .. loc.bagID .. loc.slotIndex) or ("0xE" .. loc.equipmentSlotIndex) end,
    IsBound = function(loc) return loc.bagID == 0 end,
  }
  _G.CopyToClipboard = function(text) copied = text return string.len(text) end
  _G.C_UnitAuras = _G.C_UnitAuras or {}
  _G.UnitInLineOfSight = function(u) return u ~= "party1" end
  ok(LC.ItemGUID(1, 3) == "0xB13" and LC.ItemGUID(nil, 11) == "0xE11", "an item's GUID in a bag or worn")
  ok(LC.IsBound(0, 2) == true and LC.IsBound(1, 2) == false, "the soulbound bit, no tooltip")
  ok(LC.Copy("hello") and copied == "hello", "text onto the clipboard")
  local exists = _G.UnitExists
  _G.UnitExists = function() return 1 end
  ok(LC.LineOfSight("party1") == false and LC.LineOfSight("party2") == true, "line of sight")
  _G.UnitExists = exists
  _G.C_SwingTimer = { EnableRangeCheck = function() end, IsTargetWithinSwingRange = function() return nil end }
  _G.C_EventUtils = { IsEventValid = function(e) return e == "PLAYER_SWING" end }
  ok(LC.SwingEvents() == true, "PLAYER_SWING is there")
  _G.C_EventUtils = { IsEventValid = function() return false end }
  ok(LC.SwingEvents() == nil, "and not when the client says the event is unknown")
  -- the swing timer takes PLAYER_SWING's time to the next swing
  local ST = pfUI.swing
  if ST and ST.OnEvent and ST.state then
    local st = ST.state
    local keep = { st.mhStart, st.mhSpeed, st.cw }
    st.mhSpeed = 2.6
    st.casting, st.castEnded = nil, nil   -- (no cast of an earlier test still counting: the mock's clock stands still)
    ST.OnEvent("PLAYER_SWING", 1.5, 0)
    ok(st.cw and math.abs((st.mhStart + st.mhSpeed) - (GetTime() + 1.5)) < .05, "PLAYER_SWING sets when the next main-hand swing lands")
    -- (13 Nov 2026, Bread: "the cast bar is resetting the swing timer") a cast with a cast time is not a swing
    do
      local sw = pfUI_config.swing
      local was = sw.castswing
      sw.castswing = "pause"
      local before = st.mhStart
      ST.OnEvent("SPELLCAST_START", "Slam", 1500)
      ST.OnEvent("PLAYER_SWING", 2.6, 0)
      ok(st.mhStart == before, "the client's timer reset when a cast starts is not a swing")
      st.casting.start = st.casting.start - 1.5   -- (the cast took its 1.5 s)
      ST.OnEvent("SPELLCAST_STOP")
      ok(math.abs(st.mhStart - (before + 1.5)) < .01, "the swing paused for the cast and goes on from where it was")
      ST.OnEvent("PLAYER_SWING", 2.6, 0)
      ok(math.abs(st.mhStart - (before + 1.5)) < .01, "nor is the reset when the cast ends")
      st.castEnded = GetTime() - 1
      ST.OnEvent("PLAYER_SWING", 2.6, 0)
      ok(math.abs(st.mhStart - GetTime()) < .01, "a real swing afterwards counts again")
      sw.castswing = "restart"
      st.mhStart = GetTime() - 2
      ST.OnEvent("SPELLCAST_START", "Slam", 1500)
      ST.OnEvent("SPELLCAST_STOP")
      ok(math.abs(st.mhStart - GetTime()) < .01, "set to start again: a new swing when the cast lands")
      sw.castswing = "client"
      st.mhStart = GetTime() - 2
      ST.OnEvent("SPELLCAST_START", "Slam", 1500)
      ST.OnEvent("PLAYER_SWING", 2.6, 0)
      ok(math.abs(st.mhStart - GetTime()) < .01, "set to the client: its event decides, as before")
      ST.OnEvent("SPELLCAST_STOP")
      sw.castswing, st.casting, st.castEnded = was, nil, nil
      -- (16 Nov 2026, Bread: "still happening") the reset can come BEFORE the cast's start event
      sw.castswing = "pause"
      st.swOwn, st.swPend, st.swSeen, st.swUndo = nil, nil, nil, nil
      st.mhStart = GetTime() - 1
      local b2 = st.mhStart
      ST.OnEvent("PLAYER_SWING", 2.6, 0)
      ok(math.abs(st.mhStart - GetTime()) < .01, "no SuperWoW: a reset is taken as a swing at first")
      ST.OnEvent("SPELLCAST_START", "Slam", 1500)
      ok(st.mhStart == b2, "and put back when a cast starts right after it (it was the cast's reset)")
      st.casting, st.castEnded = nil, nil
      -- with SuperWoW showing your own swings, a reset alone is never a swing
      ok(ST.SeenSwing ~= nil, "swing: SuperWoW's own swings pair with ClassicAPI's resets")
      if ST.SeenSwing then
        st.mhStart = GetTime() - 1
        ST.SeenSwing("main")
        ok(st.swOwn and math.abs(st.mhStart - GetTime()) < .01, "a swing SuperWoW saw starts the bar")
        ST.OnEvent("PLAYER_SWING", 2.0, 0)
        ok(math.abs((st.mhStart + st.mhSpeed) - (GetTime() + 2.0)) < .01, "the reset that follows gives its exact end")
        st.mhStart = GetTime() - 1
        local b3 = st.mhStart
        st.swSeen, st.swPend = nil, nil
        ST.OnEvent("PLAYER_SWING", 2.6, 0)
        ok(st.mhStart == b3 and st.swPend ~= nil, "a full reset with no swing seen (Slam) does not restart the bar")
        ST.SeenSwing("main")
        ok(math.abs(st.mhStart - GetTime()) < .01 and st.swPend == nil, "unless the swing shows up right after it")
        st.mhStart = GetTime() - 1
        st.swSeen, st.swPend = nil, nil
        ST.OnEvent("PLAYER_SWING", 1.0, 0)
        ok(math.abs((st.mhStart + st.mhSpeed) - (GetTime() + 1.0)) < .01, "a shorter time (parry haste) always counts")
        st.castEnded = GetTime()
        st.mhStart = GetTime() - 1
        local b4 = st.mhStart
        ST.SeenSwing("main")
        ok(st.mhStart == b4, "a hit in the moment a cast ends is the cast's, not a swing")
      end
      sw.castswing, st.casting, st.castEnded = was, nil, nil
      st.swOwn, st.swPend, st.swSeen, st.swUndo = nil, nil, nil, nil
    end
    ST.OnEvent("PLAYER_SWING_RANGE_UPDATE", 0, nil, 1)
    ok(st.outMelee == true, "out of reach dims the bar")
    ST.OnEvent("PLAYER_SWING_RANGE_UPDATE", 0, 1, 1)
    ok(st.outMelee == false, "back in reach")
    st.mhStart, st.mhSpeed, st.cw = keep[1], keep[2], keep[3]
    -- (8 Nov 2026) stopping the wand keeps its bar 5 s more (the bar shows while rgSeen is under 10 s old)
    local rg = st.rgSeen
    ST.OnEvent("STOP_AUTOREPEAT_SPELL")
    local left = 10 - (GetTime() - (st.rgSeen or 0))
    ok(left > 4.9 and left < 5.1, "wand bar stays 5 s after shooting stops (" .. tostring(left) .. ")")
    st.rgSeen = rg
  end
  for k, v in pairs(was) do _G[k] = v end
end

-- one colour language (user, 25 Oct 2026): green go / on, red off / delete,
-- purple pick one, gold save, blue open
do
  local W = pfUI.octoui.W
  ok(W.RoleOf("Delete set") == "danger" and W.RoleOf("Reset positions") == "danger" and W.RoleOf("Save here") == "save"
    and W.RoleOf("Activate") == "go" and W.RoleOf("Move frames") == "open" and W.RoleOf("Name") == nil,
    "buttons get their colour from their words")
  local b = W.Tint(W.Button(UIParent, "Delete", 80, 22), "danger")
  ok(b.role == "danger" and b.PaintRole, "a danger button is painted red")
  ok(W.CardArt("Automatic") and string.find(W.CardArt("Talent specs"), "ShadowWordDominate") and W.CardArt("zzz"),
    "every card gets a picture")
end

-- talent specs at the Goblin Brainwashing Device (gear-specs.lua): the menu read,
-- a switch, its gear set and its own spells
do
  local GR = pfUI.gear
  local GS = GR and GR.specs
  ok(GS and GS.Read and GS.Activate and pfUI.octoui.Options.BUILD.gearspecs, "talent specs and their page are there")
  if GS then
    local m = GS.Read({
      { text = "Reset my talents. (1g0s0c)", index = 1 },
      { text = "Activate 1st Specialization  (31/20/0)", index = 2 },
      { text = "Save 1st Specialization.", index = 3 },
      { text = "Activate 2nd Specialization  (0/21/30)", index = 4 },
      { text = "Save 2nd Specialization.", index = 5 },
      { text = "Buy 3rd Specialization tab for 200 gold.", index = 6 } })
    ok(m and m.slots == 3 and m.activate[1].index == 2 and m.save[2].index == 5 and m.buy[3].price == 200,
      "the device's menu: activate, save and buy per slot")
    ok(m and m.split[2][3] == 30 and m.reset and m.reset.price == "1g", "talent splits and the reset price")
    ok(GS.Read({ { text = "I would like to train.", index = 1 } }) == nil, "any other NPC is not the device")

    local specs, wasNow = pfUI_config.gear.specs, pfUI_config.gear.specnow
    pfUI_config.gear.specs = {}
    local split = { 31, 20, 0 }
    local picked, worn, bars, wrote
    local now = 1000
    local saved = { GetGossipOptions, SelectGossipOption, GetTalentTabInfo, CreateQuestionDialog, GetTime, C_GossipInfo,
      UnitAffectingCombat }
    local GE, RB, WB = GR.Equip, pfUI.layouts.ReadBars, pfUI.layouts.WriteBars
    _G.C_GossipInfo = nil
    _G.GetGossipOptions = function()
      return "Reset my talents. (5g0s0c)", "gossip", "Activate 1st Specialization  (31/20/0)", "gossip", "Save 1st Specialization.", "gossip",
        "Activate 2nd Specialization  (0/21/30)", "gossip", "Save 2nd Specialization.", "gossip"
    end
    local rawSel = GS.rawSelect
    GS.rawSelect = function(i) picked = i end
    _G.GetTalentTabInfo = function(i) return "Tree" .. i, "tex" .. i, split[i] end
    local ask = GS.Ask GS.Ask = function(text, yes) yes() end
    _G.GetTime = function() return now end
    _G.UnitAffectingCombat = function() return nil end
    GR.Equip = function(name) worn = name end
    pfUI.layouts.ReadBars = function() return { ["1"] = { t = "spell", name = bars } } end
    pfUI.layouts.WriteBars = function(b) wrote = b["1"] and b["1"].name end
    pfUI_config.gear.sets.Healing = pfUI_config.gear.sets.Healing or { slots = {} }
    local hadHealing = pfUI_config.gear.sets.Healing

    GS.OnGossip()
    ok(GS.frame:IsShown(), "talking to the device opens the specs window")
    ok(GS.IsActive(1) and not GS.IsActive(2), "the spec you are in is marked active")
    do
      local asked, yes
      GS.Ask = function(text, fn) asked, yes = text, fn end
      picked = nil
      _G.SelectGossipOption(1)
      ok(asked and string.find(asked, "5g", 1, true) and picked == nil, "the device's own Reset asks first, with its price")
      yes()
      ok(picked == 1, "and goes on when you say yes")
      asked, picked = nil, nil
      GS.Save(1)
      ok(asked and string.find(asked, "lost", 1, true) and picked == nil, "Save over a spec says what is lost")
      GS.Ask = function(text, fn) fn() end
      picked = nil
    end
    GS.Ensure(2).set = "Healing"
    pfUI_config.gear.specnow = "1"
    bars = "Smite"
    GS.Activate(2)
    ok(picked == 4, "Activate picks the device's option for that slot (" .. tostring(picked) .. ")")
    ok(GS.Spec(1).bars[pfUI.layouts.Store().current] and GS.Spec(1).bars[pfUI.layouts.Store().current]["1"].name == "Smite",
      "the spec left keeps the spells on the bars")
    split = { 0, 21, 30 }
    GS.OnTalents(true)
    now = now + 1
    GS.Tick()
    ok(worn == nil, "nothing goes on before the talents settle")
    now = now + 2
    GS.Tick()
    ok(worn == "Healing" and pfUI_config.gear.specnow == "2", "once the talents are in, the spec's gear set goes on")
    -- back to spec 1: its spells come back
    bars = "Holy Fire"
    GS.OnGossip()
    GS.Activate(1)
    split = { 31, 20, 0 }
    GS.OnTalents(true)
    now = now + 3
    GS.Tick()
    ok(wrote == "Smite" and pfUI_config.gear.specnow == "1", "coming back puts that spec's own spells back")
    ok(GS.Spec(2).bars[pfUI.layouts.Store().current]["1"].name == "Holy Fire", "and spec 2 kept its own")
    -- changed some other way: a split that is one spec's
    worn = nil
    split = { 0, 21, 30 }
    GS.OnTalents(true)
    now = now + 3
    GS.Tick()
    ok(worn == nil and wrote == "Smite" and pfUI_config.gear.specnow == "2", "talents changed elsewhere that match a spec only mark it: gear and spells left alone")
    GS.frame:Hide()
    GS.Open()
    ok(GS.frame:IsShown(), "/gear specs opens the window away from the device")
    GS.frame:Hide()
    local pg, pe = pcall(function() pfUI.octoui.Options:Page("gearspecs") end)
    ok(pg, "the Talent specs page builds: " .. tostring(pe))

    if not hadHealing.icon and next(hadHealing.slots) == nil then pfUI_config.gear.sets.Healing = nil end
    pfUI_config.gear.specs, pfUI_config.gear.specnow = specs, wasNow
    _G.GetGossipOptions, _G.SelectGossipOption, _G.GetTalentTabInfo, _G.CreateQuestionDialog, _G.GetTime, _G.C_GossipInfo,
      _G.UnitAffectingCombat = saved[1], saved[2], saved[3], saved[4], saved[5], saved[6], saved[7]
    GR.Equip, pfUI.layouts.ReadBars, pfUI.layouts.WriteBars = GE, RB, WB
    GS.Ask = ask
    GS.rawSelect = rawSel
  end
end

-- the bar end art: the game's dragons too, in their own shape, one side or both
do
  local GR = pfUI.gryphons
  ok(GR and GR.Art("Dragon2") and GR.Art("Elite") and table.getn(GR.art) >= 6, "end art: gryphon, lion and four dragons")
  -- (25 Oct 2026: the options module starts before gryphons.lua and kept a nil copy: the Art list showed only None)
  local AL = pfUI.barsOcto and pfUI.barsOcto.ArtList
  ok(AL and table.getn(AL()) >= 7, "the Gryphons page's Art list has every picture (" .. tostring(AL and table.getn(AL())) .. ")")
  if GR then
    local set = pfUI_config.bars.gryphons
    local was = { set.texture, set.size, set.sides }
    set.texture, set.size, set.sides = "Elite", "60", "left"
    local good, err = pcall(GR.UpdateConfig)
    ok(good, "end art draws: " .. tostring(err))
    local l, r = GR.frames.left, GR.frames.right
    ok(math.abs(l:GetWidth() - 60 * (.44 / .85)) < .5 and l:GetHeight() == 60, "a cropped picture keeps its shape (" .. tostring(l:GetWidth()) .. ")")
    ok(not r:IsShown(), "left end only: no right one")
    set.texture, set.size, set.sides = was[1], was[2], was[3]
    GR.UpdateConfig()
    local O = pfUI.octoui and pfUI.octoui.Options
    if O then
      pfUI.gui:Show()
      O:Select("o:abgryphons")
      local AB = pfUI.barsOcto
      ok(AB and AB.gryEnds and AB.PaintGry, "the Gryphons page has a preview of both ends")
      pfUI.gui:Hide()
    end
  end
end

-- every colour setting has a picker (user, 23 Oct 2026: "EVERYTHING that can
-- change colour can and has a clear and simple selector"): each colour in
-- pfUI_config is set to an odd value in turn, and some picker of an Octo page
-- (W.Color, wrapped before the pages were built) or a colour box on one of
-- pfUI's own pages still in the list must show it
do
  local O = pfUI.octoui and pfUI.octoui.Options
  if O and OCTO_COLOR_GETS then
    pfUI.gui:Show()
    for _, sec in ipairs(O.octo) do
      for _, pg in ipairs(sec[2]) do pcall(function() O:Select("o:" .. pg[1]) end) end
    end
    pfUI.gui:Hide()
    -- pfUI's own colour boxes, by the category they are in
    local legacy, cat = {}, nil
    local fh = io.open(DIR .. "/modules/gui.lua", "r")
    for line in fh:lines() do
      local _, _, c = string.find(line, 'CreateGUIEntry%(T%["([^"]+)"%]')
      if c then cat = c end
      local _, _, path, key = string.find(line, 'CreateConfig%([^,]*,[^,]*,%s*C%.([%w_%.]+),%s*"([%w_]+)",%s*"color"')
      if path and cat and not O.replaced[pfUI.env.T[cat]] then legacy[path .. "." .. key] = true end
    end
    fh:close()
    local function Shows(r0, g0)
      for _, c in ipairs(OCTO_COLOR_GETS) do
        local good, r, g = pcall(c.get)
        if good and math.abs((tonumber(r) or 0) - r0) < .003 and math.abs((tonumber(g) or 0) - g0) < .003 then return true end
      end
    end
    -- (a colour: three or four numbers, each 0 to 1 - "16,17,18" is a slot list)
    local function IsColor(v)
      if type(v) ~= "string" or not string.find(v, "^%s*[%d%.]+%s*,%s*[%d%.]+%s*,%s*[%d%.]+") then return false end
      for n in string.gfind(v, "[%d%.]+") do if (tonumber(n) or 2) > 1 then return false end end
      return true
    end
    local SKIP = { position = 1, disabled = 1, blizz = 1 }
    local list = {}
    for g, gt in pairs(pfUI_config) do
      if type(gt) == "table" and not SKIP[g] then
        for s, st in pairs(gt) do
          if IsColor(st) then table.insert(list, { gt, s, g .. "." .. s })
          elseif type(st) == "table" then
            for k, v in pairs(st) do if IsColor(v) then table.insert(list, { st, k, g .. "." .. s .. "." .. k, g, k }) end end
          end
        end
      end
    end
    -- one picker for what is picked on the page: the text (unit frames), the art layer (minimap)
    local PICKED = {
      { "^unitframes%..-%.o_tcc_(.+)$", function(x) if pfUI.ufOcto then pfUI.ufOcto.text = x end end },
      { "^mapstyle%.art(%d)color$", function(x) if pfUI.minimapOcto then pfUI.minimapOcto.layer = tonumber(x) end end },
      -- the chat design's own colours (chat-bar.lua): the Design tab shows the picked design's
      { "^chat%.bar%.(%a+)_tint$", function(x) pfUI_config.chat.bar.look = x end },
      { "^chat%.bar%.(%a+)_accent$", function(x) pfUI_config.chat.bar.look = x end },
    }
    local chatLookWas = pfUI_config.chat and pfUI_config.chat.bar and pfUI_config.chat.bar.look
    -- copied once into each meter window (meters-window.lua, C.meters.migrated)
    local OLD = { ["meters.background"] = true }
    local missing = {}
    for _, e in ipairs(list) do
      local t, k, path = e[1], e[2], e[3]
      local found = legacy[path] or OLD[path]
      if not found then
        local was = t[k]
        t[k] = ".123,.456,.789,.5"
        for _, pk in ipairs(PICKED) do
          local _, _, x = string.find(path, pk[1])
          if x then pk[2](x) end
        end
        found = Shows(.123, .456)
        -- a tabbed page (one unit / window at a time): the same key on every tab
        if not found and e[4] then
          local olds = {}
          for s, st in pairs(pfUI_config[e[4]]) do
            if type(st) == "table" and IsColor(st[e[5]]) then olds[s] = st[e[5]] st[e[5]] = ".123,.456,.789,.5" end
          end
          found = Shows(.123, .456)
          for s, v in pairs(olds) do pfUI_config[e[4]][s][e[5]] = v end
        end
        t[k] = was
      end
      if not found then table.insert(missing, path) end
    end
    if chatLookWas then pfUI_config.chat.bar.look = chatLookWas end
    table.sort(missing)
    ok(table.getn(missing) == 0, "every colour has a picker; none for: " .. table.concat(missing, ", "))
  end
end

-- cooldown sweeps (brues-code's fork): your buffs get one, the direction is set where ClassicAPI can
do
  local b = pfUI.buff and pfUI.buff.buffs and pfUI.buff.buffs.buttons[1]
  ok(b and b.cd and b.overlay and b.timer:GetParent() == b.overlay, "player buffs have a sweep, their texts above it")
  if b then
    local gl, gt, gb = GetPlayerBuffTimeLeft, GetPlayerBuffTexture, GetPlayerBuffApplications
    local left = 100
    _G.GetPlayerBuffTimeLeft = function() return left end
    _G.GetPlayerBuffTexture = function() return "Interface\\Icons\\Spell_Holy_WordFortitude" end
    _G.GetPlayerBuffApplications = function() return 0 end
    local set
    local st = CooldownFrame_SetTimer
    _G.CooldownFrame_SetTimer = function(cd, s, d, e) if cd == b.cd then set = { s, d, e } end return st(cd, s, d, e) end
    b.mode, b.next = b.btype, 0
    _G.this = b _G.arg1 = .1
    b:GetScript("OnUpdate")()
    ok(set and set[2] == 100 and set[3] == 1, "the sweep runs over the time left when first seen")
    left, b.next, set = 60, 0, nil
    Mock.now = Mock.now + 40
    b:GetScript("OnUpdate")()
    ok(not set and b.cdLen == 100, "it keeps its length while the buff runs down")
    left, b.next = 120, 0
    b:GetScript("OnUpdate")()
    ok(set and set[2] == 120, "a renewed buff starts a new sweep")
    pfUI_config.buffs.cooldown_anim, b.next, set = "0", 0, nil
    b:GetScript("OnUpdate")()
    ok(set and set[2] == 0, "switched off: no sweep")
    pfUI_config.buffs.cooldown_anim = "1"
    _G.CooldownFrame_SetTimer = st
    _G.GetPlayerBuffTimeLeft, _G.GetPlayerBuffTexture, _G.GetPlayerBuffApplications = gl, gt, gb
  end
  -- (22 Dec 2026, Morlitanan) a timer that starts this very frame keeps its text, and a start a hair ahead does too
  do
    local par = CreateFrame("Frame", "OctoCdNow", UIParent)
    local cd = CreateFrame("Frame", "OctoCdNowCooldown", par)
    cd:SetParent(par)
    cd.pfCooldownType, cd.pfCooldownStyleText = "ALL", 1
    for _, ahead in ipairs({ 0, .001, -20 }) do
      CooldownFrame_SetTimer(cd, GetTime() + ahead, 1800, 1)
      local t = cd.pfCooldownText
      cd:Show() t.tick = 0
      _G.this = t
      t:GetScript("OnUpdate")()
      ok(t:IsShown() and (t.text:GetText() or "") ~= "", "buff time: text there for a timer started " .. ahead .. " s from now (" .. tostring(t.text:GetText()) .. ")")
    end
  end
  -- the direction: ClassicAPI's SetReverse when the frame has it
  local cdf = CreateFrame("Frame", "OctoRevTestCooldown", UIParent)
  local parent = CreateFrame("Frame", "OctoRevTest", UIParent)
  cdf:SetParent(parent)
  local reversed
  cdf.SetReverse = function(_, r) reversed = r end
  cdf.pfCooldownType, cdf.pfCooldownReverse = "ALL", 1
  CooldownFrame_SetTimer(cdf, GetTime(), 30, 1)
  ok(reversed == true, "a sweep set to the other way turns the other way (ClassicAPI's SetReverse)")
end

-- the price in an item's tooltip: coins everywhere, in the tooltip's font, no gap (22 Dec 2026)
if rawget(_G, "pfSellData") and pfUI.sellvalue and pfUI.sellprice and pfUI.api.libtooltip then
  local tip, was, SV, V = _G.GameTooltip, pfSellData[999901], pfUI.sellprice, pfUI_config.tooltip.vendor
  local lt = pfUI.api.libtooltip
  local l1, l2, l3 = lt.GetItemLink, lt.GetItemID, lt.GetItemCount
  local count = 1
  lt.GetItemLink = function() return "x" end
  lt.GetItemID = function() return 999901 end
  lt.GetItemCount = function() return count end
  local add, dbl, num, smw = tip.AddLine, tip.AddDoubleLine, tip.NumLines, rawget(tip, "SetMinimumWidth")
  local lines, doubles, wide = {}, 0, 0
  for i = 1, 6 do
    local n = "GameTooltipTextLeft" .. i
    if not rawget(_G, n) then _G[n] = tip:CreateFontString(n) end
  end
  local raw = {}
  tip.AddLine = function(_, t)
    table.insert(raw, t)
    -- (what the player sees: without the colour codes that carry the row's mark)
    table.insert(lines, (string.gsub(string.gsub(t, "|c%x%x%x%x%x%x%x%x", ""), "|r", "")))
    _G["GameTooltipTextLeft" .. table.getn(lines)]:SetText(t)
  end
  tip.AddDoubleLine = function() doubles = doubles + 1 end
  tip.NumLines = function() return table.getn(lines) end
  tip.SetMinimumWidth = function(_, w) wide = w end
  pfSellData[999901] = "750,3000"
  local shown = rawget(_G, "MerchantFrame") and MerchantFrame:IsShown()
  local sa, st, lb, sh = V.showalways, V.style, V.label, V.show
  ok(V.style == "coins" and V.show == "1" and V.coinsize == "13", "price: coins everywhere to start with")
  local function Clear()
    lines, raw, wide = {}, {}, 0
    _G.this = tip
    GameTooltip_ClearMoney()
  end
  local function Go() Clear() pfUI.sellvalue:GetScript("OnShow")() end
  V.showalways, V.label = "0", "0"
  if _G.MerchantFrame then MerchantFrame:Hide() end
  Go()
  ok(table.getn(lines) == 1 and doubles == 0 and lines[1] == " " and SV.Used(tip) and wide > 20, "no vendor: one row of coins, the tooltip as wide as it")
  local away = wide
  Clear()
  ok(not SV.Used(tip), "a new tooltip starts without the old coins")
  if _G.MerchantFrame then MerchantFrame:Show() end
  SetTooltipMoney(tip, 750)
  pfUI.sellvalue:GetScript("OnShow")()
  ok(table.getn(lines) == 1 and wide == away, "at a vendor: the same row, once")
  Clear()
  V.showalways = "1"
  SetTooltipMoney(tip, 750)
  pfUI.sellvalue:GetScript("OnShow")()
  ok(table.getn(lines) == 2 and lines[1] == "Sell:" and lines[2] == "Buy:" and doubles == 0, "Buy too: Sell and Buy, the sell price not twice")
  if _G.MerchantFrame then MerchantFrame:Hide() end
  Go()
  local one = wide
  count = 5
  Go()
  ok(table.getn(lines) == 2 and wide > one, "a stack: the price of one behind it")
  count = 1
  V.showalways, V.label = "0", "1"
  Go()
  ok(lines[1] == "Sell:" and SV.Used(tip), "the word Sell in front when asked for")
  -- (22 Dec 2026, Morlitanan: no price on armor and weapons) a transmog add-on empties the tooltip and writes every
  -- line again with one of its own ("Not collected") in between: the coins find their line again
  for _, label in ipairs({ "0", "1" }) do
    V.label = label
    Go()
    local copy = raw
    Clear()
    ok(not SV.Used(tip), "emptied by another add-on: the coins wait")
    tip:AddLine("Not collected")
    for i = 1, table.getn(copy) do tip:AddLine(copy[i]) end
    tip:AddLine("Non-unique appearance")
    if SV.Look then SV.Look() end
    ok(SV.Used(tip) and SV.LineOf and SV.LineOf(tip) == GameTooltipTextLeft2 and wide > 20,
      "written again by another add-on: the coins are back on their line (label " .. label .. ")")
    -- a line put in front without emptying it: the coins move along
    GameTooltipTextLeft3:SetText(raw[2])
    GameTooltipTextLeft2:SetText("New line")
    if SV.Look then SV.Look() end
    ok(SV.LineOf and SV.LineOf(tip) == GameTooltipTextLeft3, "a line put in front: the coins move with theirs")
    Clear()
    tip:AddLine("Another item")
    if SV.Look then SV.Look() SV.Look() SV.Look() end
    ok(not SV.Used(tip) and SV.watch and not SV.watch:IsShown(), "another tooltip: no old coins, and nothing keeps looking")
  end
  V.style = "text"
  Go()
  ok(string.find(lines[1], "^Sell: ") and string.find(lines[1], "50") and not SV.Used(tip), "letters: right behind the word (" .. lines[1] .. ")")
  V.style, V.show = "coins", "vendor"
  Go()
  ok(table.getn(lines) == 0, "only at a vendor: nothing elsewhere")
  local O, TO, W = pfUI.octoui.Options, pfUI.tooltipOcto, pfUI.octoui.W
  O:Rebuild("tttips")
  O:Page("tttips")
  TO.Draw()
  local menu, asked = W.PartMenu, nil
  W.PartMenu = function(key, title) asked = key .. ":" .. tostring(title) end
  _G.this, _G.arg1 = TO.priceHot, "RightButton"
  TO.priceHot:GetScript("OnClick")()
  W.PartMenu = menu
  ok(asked == "tttips:Sell price", "right-click the sample's price: its settings (" .. tostring(asked) .. ")")
  Clear()
  V.showalways, V.style, V.label, V.show = sa, st, lb, sh
  if shown then MerchantFrame:Show() end
  pfSellData[999901] = was
  lt.GetItemLink, lt.GetItemID, lt.GetItemCount = l1, l2, l3
  tip.AddLine, tip.AddDoubleLine, tip.NumLines, tip.SetMinimumWidth = add, dbl, num, smw
else
  ok(false, "price test: no pfSellData or sellvalue module")
end

-- the tracking buff can stay off the buff bar and the player frame (29 Oct 2026)
do
  local PBI = pfUI.api.PlayerBuffIndex
  local gb, gt, gtt, pbs = GetPlayerBuff, GetPlayerBuffTexture, GetTrackingTexture, rawget(_G, "PLAYER_BUFF_START_ID")
  _G.PLAYER_BUFF_START_ID = -1
  local texs = { "Interface\\Icons\\Fort", "Interface\\Icons\\INV_Misc_Flower_02", "Interface\\Icons\\Kings" }
  _G.GetPlayerBuff = function(i) local k = i - (PLAYER_BUFF_START_ID or 0) if texs[k] then return k end return -1 end
  _G.GetPlayerBuffTexture = function(bid) return texs[bid] end
  _G.GetTrackingTexture = function() return "Interface\\Icons\\INV_Misc_Flower_02" end
  pfUI_config.buffs.hidetracking = "0"
  ok(PBI(2, "HELPFUL") == 2, "tracking shown: the second buff is the second slot")
  pfUI_config.buffs.hidetracking = "1"
  ok(PBI(2, "HELPFUL") == 3 and PBI(1, "HELPFUL") == 1 and PBI(3, "HELPFUL") > 3, "tracking hidden: it is skipped, the rest move up")
  ok(PBI(2, "HARMFUL") == 2, "debuffs are untouched")
  pfUI_config.buffs.hidetracking = "0"
  _G.GetPlayerBuff, _G.GetPlayerBuffTexture, _G.GetTrackingTexture, _G.PLAYER_BUFF_START_ID = gb, gt, gtt, pbs
end

-- heal prediction from everyone (libpredict; user, 28 Oct 2026: "MUST SHOW ALL HEALS IN ALL FRAMES")
do
  local LP = pfUI.api.libpredict
  ok(LP and LP.others and LP.Learn and LP.Guess, "heal prediction listens for other players' heals")
  if LP and LP.others then
    local me = UnitName("player")
    local run = LP.others:GetScript("OnEvent")
    local function Fire(e, a1, a2, a3, a4, a5)
      _G.event, _G.arg1, _G.arg2, _G.arg3, _G.arg4, _G.arg5 = e, a1, a2, a3, a4, a5
      run()
    end
    -- sizes learned from the heal lines in chat (no combat log)
    Fire("CHAT_MSG_SPELL_PARTY_BUFF", "Anna's Flash Heal heals Bob for 900.")
    ok(LP:Guess("Flash Heal", "Flash Heal", nil, "Anna") == 900, "a healer's heal size learned from chat")
    Fire("CHAT_MSG_SPELL_PARTY_BUFF", "Anna's Greater Heal critically heals you for 3000.")
    ok(LP:Guess("Greater Heal", "Greater Heal", nil, "Anna") == 2000, "a critical heal counts as its normal size")
    local carl = LP:Guess("Flash Heal", "Flash Heal", nil, "Carl")
    ok(carl and carl > 500 and carl < 900, "another healer's same spell: the average of everyone's until theirs is known (" .. tostring(carl) .. ")")
    ok(LP:Guess("Fireball", "Fireball", nil, "Anna") == nil, "only heals are predicted")
    -- SuperWoW: Anna starts a Flash Heal on you
    local si, un = SpellInfo, UnitName
    _G.SpellInfo = function(id) if id == 10917 then return "Flash Heal", "Rank 7" end end
    _G.UnitName = function(u) if u == "0xANNA" then return "Anna" elseif u == "0xME" then return me end return un(u) end
    Fire("UNIT_CASTEVENT", "0xANNA", "0xME", "START", 10917, 1500)
    ok(LP:UnitGetIncomingHeals("player") == 900, "SuperWoW: a heal being cast on you shows on your frame (" .. LP:UnitGetIncomingHeals("player") .. ")")
    Fire("UNIT_CASTEVENT", "0xANNA", "0xME", "CAST", 10917, 0)
    ok(LP:UnitGetIncomingHeals("player") == 0, "and goes when it lands")
    -- ClassicAPI: the cast events of every unit, the target by name, sizes from the combat log
    local cs, ust, uiu, clog = C_Spell, UnitSpellTargetName, UnitIsUnit, CombatLogGetCurrentEventInfo
    _G.C_Spell = { GetSpellName = function(id) return id == 25314 and "Greater Heal" or nil end,
                   GetSpellSubtext = function() return "Rank 5" end,
                   UnitCastingInfo = function() return "Greater Heal", nil, nil, 1000, 3500 end }
    _G.UnitSpellTargetName = function() return me end
    _G.UnitIsUnit = function(a, b) return a == b end
    _G.CombatLogGetCurrentEventInfo = function()
      return 0, "SPELL_HEAL", false, "0xB", "Bert", 0, 0, "0xME", me, 0, 0, 25314, "Greater Heal", 2, 2100, 0, 0, nil
    end
    Fire("COMBAT_LOG_EVENT_UNFILTERED")
    Fire("UNIT_SPELLCAST_START", "party1", "cast-1", 25314)
    Fire("UNIT_SPELLCAST_START", "raid3", "cast-1", 25314)
    ok(LP:UnitGetIncomingHeals("player") == 2100, "ClassicAPI: Bert's Greater Heal on you, learned from the combat log, counted once ("
      .. LP:UnitGetIncomingHeals("player") .. ")")
    Fire("UNIT_SPELLCAST_INTERRUPTED", "party1", "cast-1", 25314)
    ok(LP:UnitGetIncomingHeals("player") == 0, "an interrupted heal goes")
    -- a typical size, not the biggest one (user, 28 Oct 2026: "acuratly")
    LP.Learn("Carl", "Renewal Light", nil, 1000)
    LP.HEALS["Renewal Light"] = true
    LP.Learn("Carl", "Renewal Light", nil, 1300)
    ok(LP:Guess("Renewal Light", "Renewal Light", nil, "Carl") == 1100, "heal sizes average out (" .. tostring(LP:Guess("Renewal Light", "Renewal Light", nil, "Carl")) .. ")")
    -- YOUR heals from the cast itself (ClassicAPI): the size your gear gives, the real target
    local own = LP.ownByCast
    LP.ownByCast = true
    _G.UnitSpellTargetName = function(u) return nil end
    _G.UnitIsUnit = function(a, b) return a == b or (a == "target" and b == "player") end
    _G.CombatLogGetCurrentEventInfo = function()
      return 0, "SPELL_HEAL", false, "0xME", me, 0, 0, "0xME", me, 0, 0, 25314, "Greater Heal", 2, 1800, 0, 0, nil
    end
    Fire("COMBAT_LOG_EVENT_UNFILTERED")
    Fire("UNIT_SPELLCAST_START", "player", "cast-me", 25314)
    Fire("UNIT_SPELLCAST_START", "target", "cast-me2", 25314)
    ok(LP:UnitGetIncomingHeals("player") == 1800, "your own Greater Heal shows, at the size it healed you for, once ("
      .. LP:UnitGetIncomingHeals("player") .. ")")
    Fire("UNIT_SPELLCAST_SUCCEEDED", "player", "cast-me", 25314)
    ok(LP:UnitGetIncomingHeals("player") == 0, "and goes when it lands")
    -- on a friend: the target the cast went at
    _G.UnitSpellTargetName = function(u) if u == "player" then return "Bob" end end
    local un2 = UnitName
    _G.UnitName = function(u) if u == "party1" then return "Bob" end return un2(u) end
    Fire("UNIT_SPELLCAST_START", "player", "cast-me3", 25314)
    ok(LP:UnitGetIncomingHeals("party1") == 1800 and LP:UnitGetIncomingHeals("player") == 0, "your heal on a friend shows on their frame only")
    Fire("UNIT_SPELLCAST_STOP", "player", "cast-me3", 25314)
    -- the button-click way drew first (the original pfUI way, on a wrong target here): the cast
    -- event replaces it - one bar, on the right frame
    LP:Heal(me, "Bob", 500, 2000)
    _G.UnitSpellTargetName = function() return nil end
    Fire("UNIT_SPELLCAST_START", "player", "cast-me4", 25314)
    ok(LP:UnitGetIncomingHeals("party1") == 0 and LP:UnitGetIncomingHeals("player") == 1800,
      "the cast event replaces the button-click guess (one bar, right frame)")
    Fire("UNIT_SPELLCAST_STOP", "player", "cast-me4", 25314)
    _G.UnitName = un2
    -- the first cast of a spell: its own base heal plus your healing power x cast time / 3.5 s
    local bh, gsbh = LP.BaseHeal, GetSpellBonusHealing
    LP.BaseHeal = function() return 1000 end
    _G.GetSpellBonusHealing = function() return 350 end
    ok(LP:Guess("Flash Heal", "Flash HealRank 9", nil, me, 1500) == 1150, "first cast: base 1000 + 350 healing x 1.5 / 3.5 = 1150 ("
      .. tostring(LP:Guess("Flash Heal", "Flash HealRank 9", nil, me, 1500)) .. ")")
    LP.BaseHeal, _G.GetSpellBonusHealing = bh, gsbh
    -- /pfheal readout
    ok(SlashCmdList.PFHEAL ~= nil, "/pfheal readout is there")
    -- the green on the frame: over the health bar, from where the health ends, as wide as the heal
    -- (user, 28 Oct 2026: "still no green glow on the frames" - it was drawn behind the bar's empty part)
    local pf = pfUI.uf and pfUI.uf.player
    if pf and pf.incHeal and pf.hp and pf.hp.bar and pf:GetScript("OnUpdate") then
      local uh, uhm, uig = UnitHealth, UnitHealthMax, LP.UnitGetIncomingHeals
      _G.UnitHealth = function() return 500 end
      _G.UnitHealthMax = function() return 1000 end
      LP.UnitGetIncomingHeals = function() return 250 end
      pf.label, pf.id, pf.predictAt, pf.predictstate = "player", "", nil, nil
      local w = pf.hp.bar:GetWidth()
      if not w or w <= 0 then w = tonumber(pf.config.width) or 100 end
      _G.this = pf
      local good, err = pcall(pf:GetScript("OnUpdate"))
      -- (user, 29 Oct 2026: it must START where the health ends) pinned to the health fill's right end
      local q1, rel, q3 = pf.incHeal:GetPoint(1)
      local fillW = pf.incHeal:IsShown() and pf.incHeal:GetWidth() or 0
      ok(good and fillW > 0, "a heal on you shows green on the bar: " .. tostring(err))
      ok(rel == pf.hp.bar.bar and q1 == "TOPLEFT" and q3 == "TOPRIGHT", "the green starts at the end of the health fill")
      ok(fillW <= w / 4 + .5, "and is no longer than the heal (" .. fillW .. " of " .. w .. ")")
      ok(pf.incHeal:GetFrameLevel() > pf.hp.bar:GetFrameLevel(), "and sits over the health bar, not behind it")
      -- a heal bigger than the whole bar: the overheal glows past the bar's end, as long as the frame's
      -- overheal % of the bar, with its amount on it
      LP.UnitGetIncomingHeals = function() return 5000 end
      pf.predictAt, pf.predictstate, pf.octoIdle = nil, nil, nil
      pcall(pf:GetScript("OnUpdate"))
      local p1, orel, p3 = pf.overHeal:GetPoint(1)
      ok(pf.overHeal:IsShown() and p1 == "TOPRIGHT" and orel == pf.hp.bar and p3 == "TOPRIGHT" and pf.overHeal:GetWidth() == 3,
        "a big overheal is a thin mark inside the bar's end (nothing past it)")
      _G.UnitHealth, _G.UnitHealthMax, LP.UnitGetIncomingHeals = uh, uhm, uig
      pf.predictAt, pf.predictstate, pf.octoIdle = nil, nil, nil
    end
    LP.ownByCast = own
    -- your own heal lines: the critical ones read right (they used to read the name as the amount)
    local sender = LP.sender:GetScript("OnEvent")
    _G.event, _G.arg1 = "CHAT_MSG_SPELL_SELF_BUFF", "Your Holy Light critically heals Bob for 1500."
    sender()
    ok(LP:Guess("Holy Light", "Holy Light", nil, me) == 1000, "your critical heal line teaches its normal size")
    _G.C_Spell, _G.UnitSpellTargetName, _G.UnitIsUnit, _G.CombatLogGetCurrentEventInfo = cs, ust, uiu, clog
    _G.SpellInfo, _G.UnitName = si, un
  end
end

-- meters: totems, guardians and item pets count for their owner (user, 29 Oct 2026: "TOTEMS TOO")
do
  local M = pfUI.meters
  if M and M.SummonCast and M.Who then
    local me = UnitName("player")
    M.SummonCast(me, "Searing Totem")
    local w = M.Who("Searing Totem III")
    ok(w and w.kind == "PET" and w.owner == me, "a totem (any rank) belongs to the one who cast it")
    M.SummonCast(me, "Arcanite Dragonling")
    w = M.Who("Arcanite Dragonling")
    ok(w and w.owner == me, "an item pet belongs to the one who used the item")
    M.SetOwner("Infernal", me)
    ok(M.Who("Infernal") and M.Who("Infernal").owner == me, "a summon from the combat log belongs to its summoner")
    M.owners["Searing Totem"], M.owners["Arcanite Dragonling"], M.owners["Infernal"] = nil, nil, nil
    M.who["Searing Totem III"], M.who["Arcanite Dragonling"], M.who["Infernal"] = nil, nil, nil
  end
end

-- cast bar pushback on someone else's cast (user, 29 Oct 2026: "a live count of the knockback on his target")
do
  local cb = pfUI.castbar and pfUI.castbar.target
  if cb and cb:GetScript("OnUpdate") and cb.bar and cb.bar.push then
    local uci, ue, uiu, uch = UnitCastingInfo, UnitExists, UnitIsUnit, UnitChannelInfo
    local endMs = 3000
    _G.UnitCastingInfo = function() return "Frostbolt", "", "", "Interface\\Icons\\Spell_Frost_FrostBolt02", 1000, endMs end
    _G.UnitChannelInfo = function() end
    _G.UnitExists = function() return true end
    _G.UnitIsUnit = function() return false end
    local was = { cb.showpush, cb.showtimer, cb.castStart, cb.origEnd, cb.delay }
    cb.showpush, cb.showtimer, cb.castStart, cb.origEnd, cb.delay = true, true, nil, nil, 0
    _G.this = cb
    pcall(cb:GetScript("OnUpdate"))
    endMs = 3500
    local good, err = pcall(cb:GetScript("OnUpdate"))
    ok(good and math.abs((cb.delay or 0) - .5) < .01, "a pushed-back cast on your target counts its pushback (" .. tostring(cb.delay) .. " " .. tostring(err) .. ")")
    ok(cb.bar.push:IsShown(), "and shows it as a red stretch at the end of the bar")
    ok(string.find(cb.bar.right:GetText() or "", "+0.5", 1, true), "and as +0.5 in the timer (" .. tostring(cb.bar.right:GetText()) .. ")")
    ok(string.find(cb.bar.right:GetText() or "", "%d%.%d / %d"), "one decimal as before")
    cb.decimals, cb.lasttenth = true, nil
    pcall(cb:GetScript("OnUpdate"))
    ok(string.find(cb.bar.right:GetText() or "", "%d%.%d%d / %d%.%d%d$"), "two decimals when picked (" .. tostring(cb.bar.right:GetText()) .. ")")
    cb.decimals = nil
    _G.UnitCastingInfo, _G.UnitExists, _G.UnitIsUnit, _G.UnitChannelInfo = uci, ue, uiu, uch
    cb.showpush, cb.showtimer, cb.castStart, cb.origEnd, cb.delay = was[1], was[2], was[3], was[4], was[5]
  end
end

-- (12 Dec 2026, Big Ouwl: 1.4.44 broke every quest window) one handler hooked onto two functions: each must keep
-- calling its OWN original (compat\vanilla.lua stored them under the handler, so the last hook won everywhere)
do
  local calls = {}
  _G.OctoHookA = function(x) table.insert(calls, "A" .. tostring(x)) return "ra" end
  _G.OctoHookB = function(x) table.insert(calls, "B" .. tostring(x)) return "rb" end
  local seen = 0
  local h = function() seen = seen + 1 end
  local hsf = pfUI.env.hooksecurefunc or hooksecurefunc
  hsf("OctoHookA", h)
  hsf("OctoHookB", h)
  local ra, rb = _G.OctoHookA(1), _G.OctoHookB(2)
  ok(ra == "ra" and rb == "rb" and calls[1] == "A1" and calls[2] == "B2" and seen == 2,
    "hooksecurefunc: one handler on two functions keeps each original (" .. table.concat(calls, ",") .. ")")
  _G.OctoHookA, _G.OctoHookB = nil, nil
end

-- SuperWoW / ClassicAPI use across the modules (libs\libclient.lua)
octo_ok, octo_dir = ok, DIR
dofile(DIR .. "/tests/clientapi.lua")

-- the Bagnon-style bag windows (modules/bags-octo.lua)
dofile(DIR .. "/tests/bags.lua")
dofile(DIR .. "/tests/wornitem.lua")

-- bag categories in the bag windows (9 Nov 2026)
dofile(DIR .. "/tests/bagcats.lua")

-- the consumables tracker (11 Nov 2026)
dofile(DIR .. "/tests/consumes.lua")
dofile(DIR .. "/tests/cdm.lua")
dofile(DIR .. "/tests/bigwigs.lua")
dofile(DIR .. "/tests/dots.lua")
dofile(DIR .. "/tests/dots-target.lua")
dofile(DIR .. "/tests/octoboards.lua")
dofile(DIR .. "/tests/gearicon.lua")
dofile(DIR .. "/tests/mapcolors.lua")
dofile(DIR .. "/tests/mapglow.lua")
dofile(DIR .. "/tests/honor.lua")
dofile(DIR .. "/tests/charpage-stats.lua")
dofile(DIR .. "/tests/chathistory.lua")
dofile(DIR .. "/tests/combo.lua")
dofile(DIR .. "/tests/professions.lua")
dofile(DIR .. "/tests/professions-missing.lua")
dofile(DIR .. "/tests/enchantwork.lua")
dofile(DIR .. "/tests/professions-profit.lua")
dofile(DIR .. "/tests/autosell.lua")
dofile(DIR .. "/tests/octorank.lua")
dofile(DIR .. "/tests/challenges.lua")
dofile(DIR .. "/tests/rinse.lua")
dofile(DIR .. "/tests/movers.lua")
dofile(DIR .. "/tests/layers.lua")
dofile(DIR .. "/tests/mapmarks.lua")
dofile(DIR .. "/tests/clicks.lua")
dofile(DIR .. "/tests/minigames.lua")
dofile(DIR .. "/tests/meterscapi.lua")
dofile(DIR .. "/tests/flight.lua")
dofile(DIR .. "/tests/itemcount.lua")
dofile(DIR .. "/tests/friendgroups.lua")
dofile(DIR .. "/tests/platemotion.lua")
dofile(DIR .. "/tests/framefade.lua")
dofile(DIR .. "/tests/solid.lua")
dofile(DIR .. "/tests/text.lua")
dofile(DIR .. "/tests/inspecttalents.lua")
dofile(DIR .. "/tests/tradeoffset.lua")
dofile(DIR .. "/tests/tipsize.lua")
dofile(DIR .. "/tests/inline.lua")
dofile(DIR .. "/tests/clickcast.lua")
dofile(DIR .. "/tests/keymap.lua")
dofile(DIR .. "/tests/worldbuffs.lua")
dofile(DIR .. "/tests/mcrunes.lua")
dofile(DIR .. "/tests/bosstimers.lua")
dofile(DIR .. "/tests/demo.lua")
dofile(DIR .. "/tests/bulwark.lua")
dofile(DIR .. "/tests/octototems.lua")
dofile(DIR .. "/tests/auction.lua")
dofile(DIR .. "/tests/auction-ledger.lua")
dofile(DIR .. "/tests/octolazy.lua")
dofile(DIR .. "/tests/procdoc.lua")
dofile(DIR .. "/tests/shaguscan.lua")
dofile(DIR .. "/tests/sellprice.lua")
dofile(DIR .. "/tests/perf.lua")
dofile(DIR .. "/tests/sleep.lua")
dofile(DIR .. "/tests/octousers.lua")
dofile(DIR .. "/tests/updatepopup.lua")
dofile(DIR .. "/tests/mail.lua")
dofile(DIR .. "/tests/lft.lua")
dofile(DIR .. "/tests/platenames.lua")
dofile(DIR .. "/tests/meterprocs.lua")
dofile(DIR .. "/tests/meterslost.lua")
dofile(DIR .. "/tests/raidpetgrid.lua")
dofile(DIR .. "/tests/memgrow.lua")
dofile(DIR .. "/tests/meterkeep.lua")
dofile(DIR .. "/tests/smallsave.lua")
dofile(DIR .. "/tests/combat.lua")
dofile(DIR .. "/tests/raidslots.lua")
dofile(DIR .. "/tests/memorymap.lua")
dofile(DIR .. "/tests/checkup.lua")
dofile(DIR .. "/tests/fromoriginal.lua")
dofile(DIR .. "/tests/scrm.lua")
dofile(DIR .. "/tests/twins.lua")
dofile(DIR .. "/tests/macroicons.lua")
dofile(DIR .. "/tests/speed.lua")
dofile(DIR .. "/tests/macros-along.lua")
dofile(DIR .. "/tests/parts.lua")
dofile(DIR .. "/tests/bagshui.lua")
-- ready for nampower 5.0.0 (pfUI.lua CVar shim, scrm fixes, 4 Dec 2026)
dofile(DIR .. "/tests/nampower5.lua")
-- talent planner in the talent spec changer (modules/talentplan.lua, 4 Dec 2026)
dofile(DIR .. "/tests/talentplan.lua")
-- NEW marks on new options, opt-in defaults (modules/octo-new.lua, 3 Dec 2026)
dofile(DIR .. "/tests/octonew.lua")
dofile(DIR .. "/tests/perfpc.lua")
dofile(DIR .. "/tests/dllcheck.lua")
dofile(DIR .. "/tests/dll-options.lua")
-- (5 Dec 2026) Raid Settings!: pfQuest put away in raids, its data freed, the gold first Settings tab
dofile(DIR .. "/tests/raidsettings.lua")
-- (5 Dec 2026) cursor ring + crosshair
dofile(DIR .. "/tests/cursor.lua")
dofile(DIR .. "/tests/gcdbar.lua")
dofile(DIR .. "/tests/threatpin.lua")
dofile(DIR .. "/tests/leaks.lua")
do -- key names that fit their button (actionbar.lua SetKey)
  local K = pfUI.keyname
  ok(K and K.Short("SHIFT-SPACE") == "sSp" and K.Short("SHIFT-BUTTON5") == "sM5" and K.Short("SHIFT-MOUSEWHEELDOWN") == "sWD" and K.Short("CTRL-ALT-NUMPAD5") == "caN5"
    and K.Short("ALT-E") == "aE" and K.Short("-") == "-" and K.Short("CTRL--") == "c-" and K.Short("5") == "5", "short key names")
  local box = {}
  local fs = { SetText = function(_, t) box.text = t end, SetFont = function(_, _, s) box.size = s end }
  local keep = pfUI_config.bars.bar1.icon_size
  for _, c in ipairs({ { "60", "S-W" }, { "12", "SHIFT-MOUSEWHEELDOWN" }, { "5", "CTRL-ALT-NUMPAD5" } }) do
    pfUI_config.bars.bar1.icon_size = c[1]
    local okk, err = pcall(K.Set, { bar = 1, keybind = fs }, c[2])
    ok(okk and box.text and box.size and box.size >= 6 and box.size <= 20, "a key on a " .. c[1] .. " button: " .. tostring(okk and box.text or err) .. " " .. tostring(box.size))
  end
  K.Set({ bar = 1, keybind = fs }, nil)
  ok(box.text == "", "no key, no letters")
  pfUI_config.bars.bar1.icon_size = keep
end
dofile(DIR .. "/tests/layouts-ready.lua")
dofile(DIR .. "/tests/layouts-forever.lua")
dofile(DIR .. "/tests/layouts-pvp.lua")
dofile(DIR .. "/tests/classic-tidy.lua")
dofile(DIR .. "/tests/screens-share.lua")
-- dofile(DIR .. "/tests/procs.lua") -- OctoProcs parked 21 Nov 2026 (init\modules.xml)
dofile(DIR .. "/tests/review.lua")
dofile(DIR .. "/tests/challenges.lua")

-- meter window preview never scaled past 1 (11 Nov 2026: a window under ~120 px high crashed the client)
do
  local MO, OO = pfUI.metersOcto, pfUI.octoui and pfUI.octoui.Options
  if MO and OO then pcall(function() OO:Page("mtwindows") end) end
  if MO and MO.preview and MO.Sync and MO.box then
    local s = pfUI_config.meters and pfUI_config.meters["win" .. (MO.cur or 1)]
    if type(s) == "table" then
      local was = s.height
      local worst = 0
      for _, h in ipairs({ "60", "80", "104", "119", "160", "300" }) do
        s.height = h
        MO.preview.psize = nil
        pcall(MO.Sync)
        worst = math.max(worst, MO.preview:GetScale() or 0)
      end
      s.height = was
      pcall(MO.Sync)
      ok(worst <= 1, "meter preview: never scaled past 1 at any height (" .. worst .. ")")
      -- (22 Dec 2026) a tall window is cut to its bars, not shrunk until nobody can read it; the grip still knows the rest
      s.height = "420"
      pcall(MO.Sync)
      local pw = MO.preview
      ok(pw:GetScale() >= .8, "meter preview: a 420 high window stays readable (" .. pw:GetScale() .. ")")
      ok(pw:GetHeight() * pw:GetScale() <= MO.box:GetHeight() and math.abs(pw:GetHeight() + pw.cutH - 420) < 1, "  and fits its box, "
        .. pw.cutH .. " left out")
      s.height = was
      pcall(MO.Sync)
    end
  end
end

-- automatic area looting (4 Nov 2026)
dofile(DIR .. "/tests/autoloot.lua")
dofile(DIR .. "/tests/autoloot-keys.lua")

-- nearest herb and ore nodes (9 Nov 2026)
dofile(DIR .. "/tests/gather.lua")

-- pfQuest built in (9 Nov 2026)
dofile(DIR .. "/tests/pfquest.lua")
dofile(DIR .. "/tests/pfquest-pack.lua")
dofile(DIR .. "/tests/needle.lua")

-- add-ons pfUI Octo already does (11 Nov 2026): found by any folder name, asked about, "No" remembered
do
  local AC = pfUI.addoncompat
  ok(AC ~= nil, "addoncompat started")
  if AC then
    ok(AC.Plain("pfQuest-master") == "pfquest" and AC.Plain("Bagnon") == "bagnon"
      and AC.Plain("pfUI-CustomMedia") == "pfuicustommedia", "names made plain: case, dashes, -master")
    local realNum, realInfo, realAsk, realDis = GetNumAddOns, GetAddOnInfo, pfUI.env.CreateQuestionDialog, DisableAddOn
    local list = { { PFUI_RUN, 1 }, { "pfQuest-master", 1 }, { "ShaguDPS", 1 }, { "pfQuest-turtle", 1 },
                   { "ItemRack", nil }, { "BigWigs", 1 } }
    _G.GetNumAddOns = function() return table.getn(list) end
    _G.GetAddOnInfo = function(i) local e = list[i] if e then return e[1], e[1], "", e[2], 1 end end
    local found = AC.Doubled()
    local names = {}
    for _, e in ipairs(found) do names[e[1]] = e[2] end
    ok(names["pfQuest-master"] and names["ShaguDPS"] and not names["pfQuest-turtle"] and not names["ItemRack"]
      and not names["BigWigs"] and not names["pfUI"], "doubled: pfQuest-master and ShaguDPS, not switched-off, "
      .. "pfQuest's add-ons or unrelated ones")
    -- (23 Nov 2026, Wolfahrt) aux, Bagshui, TurtleMail and swing timers are flagged too; SCRM hands over by itself
    local list2 = { { "aux-addon", 1 }, { "Bagshui", 1 }, { "TurtleMail", 1 }, { "SP_SwingTimer", 1 }, { "Postal", 1 },
                    { "SuperCleveRoidMacros", 1 } }
    local keepList = list
    list = list2
    local n2 = {}
    for _, e in ipairs(AC.Doubled()) do n2[e[1]] = true end
    ok(n2["aux-addon"] and n2["Bagshui"] and n2["TurtleMail"] and n2["SP_SwingTimer"] and n2["Postal"]
      and not n2["SuperCleveRoidMacros"], "doubled: aux, Bagshui, TurtleMail, swing timer, Postal (not SCRM)")
    list = keepList
    local asked, disabled = {}, {}
    pfUI.env.CreateQuestionDialog = function(text, yes, no, _, after)
      table.insert(asked, text)
      if string.find(text, "pfQuest", 1, true) then no[2]() else yes[2]() end
      if after then after() end
    end
    _G.DisableAddOn = function(id) disabled[id] = true end
    pfUI_init = pfUI_init or {}
    pfUI_init.addons = pfUI_init.addons or {}
    pfUI_init.addons["pfQuest-master"] = true
    local checked = AC.Check()
    if os.getenv("PFUI_TEST_VERBOSE") then
      print("addoncompat: checked " .. tostring(checked) .. ", asked " .. table.getn(asked) .. ": " .. tostring(asked[1]))
    end
    ok(disabled[3] and not disabled[2], "asked again: Yes turns ShaguDPS off, No keeps pfQuest-master")
    ok(pfUI_init.addons["pfQuest-master"] == true and string.find(asked[1] or "", "built into UpsiUI", 1, true),
      "the question names what UpsiUI does; No is remembered")
    ok(string.find(asked[table.getn(asked)] or "", "reload", 1, true), "a reload is offered after turning one off")
    pfUI_init.addons["pfQuest-master"] = nil
    -- (29 Dec 2026, vibraloop) pfQuest with add-ons that need it is asked about too, and they go with it
    do
      local realDeps = GetAddOnDependencies
      list = { { PFUI_RUN, 1 }, { "pfQuest", 1 }, { "pfQuest-turtle", 1, "pfQuest" }, { "pfExtend", 1, "pfQuest" },
        { "MoreDrops", 1, "pfExtend" }, { "Off", nil, "pfQuest" }, { "BigWigs", 1 } }
      _G.GetAddOnDependencies = function(i) return list[i][3] end
      ok(table.concat(AC.NeededBy("pfQuest"), ",") == "pfQuest-turtle,pfExtend,MoreDrops", "what needs pfQuest: " .. table.concat(AC.NeededBy("pfQuest"), ","))
      local said, off = nil, {}
      pfUI.env.CreateQuestionDialog = function(text, yes, no, _, after)
        if string.find(text, "pfExtend", 1, true) then said = text yes[2]() if after then after() end end
      end
      _G.DisableAddOn = function(id) off[id] = true end
      AC.Check()
      ok(said and string.find(said, "MoreDrops", 1, true) and off[2] and off["pfQuest-turtle"] and off["pfExtend"] and off["MoreDrops"] and not off["BigWigs"],
        "pfQuest is asked about although others need it; Yes switches them off together")
      local q = pfUI_config.questing.pfquest
      pfUI_config.questing.pfquest = "0"
      ok(table.getn(AC.Doubled()) == 0, "UpsiQuest switched off on purpose: pfQuest is left alone")
      pfUI_config.questing.pfquest = q
      -- /pfmem says whose it is
      local lines, add, skip, addons = {}, DEFAULT_CHAT_FRAME.AddMessage, pfQuestOctoSkip, PFUI_LOADCLOCK.addons
      DEFAULT_CHAT_FRAME.AddMessage = function(_, s) table.insert(lines, s) end
      PFUI_LOADCLOCK.addons = { { "pfQuest", 92979 }, { UpsiUI_Folder, 53043 } }
      _G.pfQuestOctoSkip = true
      SlashCmdList.PFMEM()
      local with = table.concat(lines, "\n")
      lines = {}
      _G.pfQuestOctoSkip = nil
      SlashCmdList.PFMEM()
      local without = table.concat(lines, "\n")
      _G.pfQuestOctoSkip, PFUI_LOADCLOCK.addons, DEFAULT_CHAT_FRAME.AddMessage = skip, addons, add
      ok(string.find(with, "not part of UpsiUI", 1, true) and string.find(with, "Needed by: pfQuest-turtle, pfExtend", 1, true)
        and not string.find(without, "not part of UpsiUI", 1, true), "/pfmem says a separate pfQuest is not ours")
      _G.GetAddOnDependencies = realDeps
    end
    _G.GetNumAddOns, _G.GetAddOnInfo, pfUI.env.CreateQuestionDialog, _G.DisableAddOn = realNum, realInfo, realAsk, realDis
  end
end

-- chat lines really pass pfUI's chat (9 Nov 2026: in game a World line came out with no time, no short
-- channel and no class colour while all three were on)
do
  local cf = ChatFrame1
  ok(cf and cf.HookAddMessage, "chat: UpsiUI's AddMessage sits on ChatFrame1")
  if cf and cf.HookAddMessage then
    local got
    local hook = cf.HookAddMessage
    cf.HookAddMessage = function(self, text) got = text end
    local tx = pfUI_config.chat.text
    local was = { tx.time, tx.channelnumonly, tx.classcolor }
    tx.time, tx.channelnumonly, tx.classcolor = "1", "1", "1"
    local cache = rawget(_G, "C_PlayerCache")
    _G.C_PlayerCache = { GetPlayerInfoByName = function(n) if n == "Ulfsar" then return n, "WARRIOR" end end }
    local okc, err = pcall(cf.AddMessage, cf, "[6. World] |Hplayer:Ulfsar|h[Ulfsar]|h: wts runecloth", 1, 1, 1)

    ok(okc and got and string.find(got, "Ulfsar", 1, true) and string.find(got, "[6]", 1, true), "chat: a World line gets the short channel (" .. tostring(got or err) .. ")")
    ok(got and string.find(got, "|h|cff%x%x%x%x%x%xUlfsar|h") and not string.find(got, "b2b2b2", 1, true), "chat: a known warrior's name is in class colour (" .. tostring(got) .. ")")

    -- (11 Nov 2026, dennis: class colours, times and short channels gone again) a standalone pfQuest
    -- loaded after pfUI hooks chat with "pfQuestHookAddMessage = pfQuestHookAddMessage or AddMessage".
    -- The built-in copy keeps the game's under its own name, so the standalone's hook chains to pfUI's.
    ok(cf.pfQuestHookAddMessage == nil, "chat: the built-in pfQuest leaves pfQuest's own hook name free")
    local cur = cf.AddMessage
    cf.pfQuestHookAddMessage = cf.pfQuestHookAddMessage or cf.AddMessage
    cf.AddMessage = function(self, text, a1, a2, a3) self.pfQuestHookAddMessage(self, text, a1, a2, a3) end
    got = nil
    pcall(cf.AddMessage, cf, "[6. World] |Hplayer:Ulfsar|h[Ulfsar]|h: wts runecloth", 1, 1, 1)
    ok(got and string.find(got, "|h|cff%x%x%x%x%x%xUlfsar|h") and string.find(got, "[6]", 1, true),
      "chat: a standalone pfQuest's chat hook still goes through UpsiUI's chat (" .. tostring(got) .. ")")
    cf.AddMessage, cf.pfQuestHookAddMessage = cur, nil
    _G.C_PlayerCache = cache
    tx.time, tx.channelnumonly, tx.classcolor = was[1], was[2], was[3]
    cf.HookAddMessage = hook
  end
end

-- (11 Nov 2026, Keeyn: #132 at 0x007A2452 logging in = the game's GetPoint on a freed UIParent) the login
-- snapshot of the game's frames never asks GetPoint of a frame on UIParent
do
  local BZ = pfUI.blizz
  if BZ and BZ.Snap then
    local f = CreateFrame("Frame", nil, UIParent)
    local asked = false
    f.GetPoint = function() asked = true end
    f.GetNumPoints = function() return 1 end
    f.GetLeft = function() return 10 end
    f.GetTop = function() return 20 end
    local store = {}
    BZ.Snap(f, store)
    local p = store[f] and store[f].points[1]
    ok(not asked and p and p[1] == "TOPLEFT" and p[2] == UIParent and p[4] == 10 and p[5] == 20,
      "login snapshot: a frame on UIParent is noted by its place on screen, GetPoint never asked")
    -- (16 Nov 2026, Barbeque: "fix the blizzard ui options") the game's own frames go back on the game's own
    -- anchors (BZ.DEFAULTS, from its FrameXML), not a fixed screen spot or nowhere - and still no GetPoint
    local D = BZ.DEFAULTS
    ok(D and D.PlayerFrame and D.MultiBarBottomLeft and D.MultiBarBottomLeft[1][2] == "ActionButton1"
      and D.PartyMemberFrame2[1][2] == "PartyMemberFrame1PetFrame" and table.getn(D.ChatFrameEditBox) == 2,
      "Blizzard frames: the game's own anchors are known")
    if D then
      local keepA, keepB = rawget(_G, "OctoTestBlizzBar"), rawget(_G, "ActionButton1")
      local anchor = CreateFrame("Frame", nil, UIParent)
      local bar = CreateFrame("Frame", "OctoTestBlizzBar", UIParent)
      local asked2 = false
      bar.GetPoint = function() asked2 = true end
      bar.GetNumPoints = function() return 1 end
      bar.GetLeft = function() return nil end -- no screen place yet, as at load
      bar.GetTop = function() return nil end
      rawset(_G, "ActionButton1", anchor)
      D.OctoTestBlizzBar = D.MultiBarBottomLeft
      local was = BZ.snap[bar]
      BZ.snap[bar] = nil
      BZ.Snap(bar)
      local q = BZ.snap[bar] and BZ.snap[bar].points[1]
      ok(not asked2 and q and q[1] == "BOTTOMLEFT" and q[2] == anchor and q[3] == "TOPLEFT" and q[4] == 0 and q[5] == 17,
        "Blizzard frames: a bar with no screen place yet is noted on the game's anchor (ActionButton1), GetPoint never asked")
      -- and put back there
      bar:ClearAllPoints()
      bar:SetPoint("CENTER", UIParent, "CENTER", 300, 300)
      BZ.Restore(bar, false)
      bar.GetPoint = nil -- (the mock's own GetPoint again, to read where it went)
      local a, rel, b, x, y = bar:GetPoint(1)
      ok(a == "BOTTOMLEFT" and rel == anchor and b == "TOPLEFT" and x == 0 and y == 17,
        "Blizzard frames: switching back puts the bar on the game's anchor again")
      BZ.snap[bar] = was
      D.OctoTestBlizzBar = nil
      rawset(_G, "ActionButton1", keepB)
      rawset(_G, "OctoTestBlizzBar", keepA)
    end
  end
end

-- auto attack (11 Nov 2026, Origummy / user): starts in reach, never twice, never through CC or stealth
do
  local AA = pfUI.autoattack
  ok(AA and AA.Check and AA.Toggle, "auto attack loaded")
  if AA then
    local cfg = pfUI_config.autoattack
    local keep = {}
    for k, v in pairs(cfg) do keep[k] = v end
    local names = { "UnitExists", "UnitIsDead", "UnitIsDeadOrGhost", "UnitCanAttack", "UnitIsPlayer", "UnitReaction",
      "UnitAffectingCombat", "UnitDebuff", "AttackTarget", "UnitXP", "UnitName", "UnitLevel", "IsStealthed" }
    local old = {}
    for _, n in ipairs(names) do old[n] = { rawget(_G, n), rawget(pfUI.env, n) } end
    local function Stub(n, fn) _G[n] = fn pfUI.env[n] = fn end
    local dist, cc, attacks, there = 8, nil, 0, true
    Stub("UnitExists", function(u) return u == "target" and there end)
    Stub("UnitIsDead", function() return false end)
    Stub("UnitIsDeadOrGhost", function() return false end)
    Stub("UnitCanAttack", function() return true end)
    Stub("UnitIsPlayer", function() return false end)
    Stub("UnitReaction", function() return 2 end)
    Stub("UnitAffectingCombat", function() return false end)
    Stub("UnitDebuff", function(u, i) if i == 1 and cc then return cc end end)
    Stub("AttackTarget", function() attacks = attacks + 1 end)
    Stub("UnitXP", function(a, b, c, d) if a == "distanceBetween" then return dist end end)
    Stub("UnitName", function() return "Gnoll" end)
    Stub("UnitLevel", function() return 20 end)
    Stub("IsStealthed", function() return false end)
    local capi = rawget(_G, "C_SwingTimer")
    _G.C_SwingTimer = nil
    AA.attacking, AA.stopped = false, nil
    cfg.enable, cfg.players, cfg.neutral, cfg.combatonly, cfg.skipcc, cfg.reach = "1", "0", "1", "0", "1", "5"
    AA.Check()
    ok(attacks == 0, "8 yd away: no attack yet")
    dist = 3
    AA.Check()
    ok(attacks == 1, "3 yd away: auto attack starts")
    AA.attacking = true
    AA.Check()
    ok(attacks == 1, "already attacking: not called again (AttackTarget would switch it off)")
    -- melee stopped by the game (a stun, Gouge, an evading mob): it starts again (29 Nov 2026, Lo5t1ncyb3r)
    local f = AA.frame
    AA.userAt = nil
    _G.event = "PLAYER_LEAVE_COMBAT" f:GetScript("OnEvent")()
    ok(not AA.stopped, "stopped by the game, not you: the target is not marked")
    AA.Check()
    ok(attacks == 2, "stopped by the game: the swing starts again")
    attacks = 1
    AA.attacking = true
    -- you stop it yourself: that target is left alone
    AA.UserStop()
    _G.event = "PLAYER_LEAVE_COMBAT" f:GetScript("OnEvent")()
    AA.Check()
    ok(attacks == 1 and AA.stopped, "stopped by you: it does not start again on the same target")
    _G.event = "PLAYER_TARGET_CHANGED" f:GetScript("OnEvent")()
    ok(attacks == 2, "a new target in reach: it starts")
    AA.attacking = false
    cc = "Interface\\Icons\\Spell_Nature_Polymorph"
    AA.Check()
    ok(attacks == 2, "a sheeped target: left alone")
    cc = nil
    Stub("IsStealthed", function() return true end)
    AA.Check()
    ok(attacks == 2, "stealthed: left alone")
    Stub("IsStealthed", function() return false end)
    Stub("UnitIsPlayer", function() return true end)
    AA.Check()
    ok(attacks == 2, "a player while Players too is off: left alone")
    Stub("UnitIsPlayer", function() return false end)
    cfg.enable = "0"
    AA.Check()
    ok(attacks == 2, "switched off: nothing")
    -- (28 Nov 2026, Лев, hunter) Auto Shot switching melee off is not "you stopped": the mob in melee gets a swing
    cfg.enable = "1"
    AA.attacking, AA.stopped, AA.autoshot = true, nil, nil
    _G.event = "START_AUTOREPEAT_SPELL" f:GetScript("OnEvent")()
    _G.event = "PLAYER_LEAVE_COMBAT" f:GetScript("OnEvent")()
    ok(not AA.stopped, "Auto Shot started, then melee off: the target is not marked as stopped")
    AA.Check()
    ok(attacks == 3, "Auto Shot on and the mob in melee: melee starts")
    _G.event = "STOP_AUTOREPEAT_SPELL" f:GetScript("OnEvent")()
    AA.attacking, AA.stopped = true, nil
    _G.event = "PLAYER_LEAVE_COMBAT" f:GetScript("OnEvent")()
    _G.event = "START_AUTOREPEAT_SPELL" f:GetScript("OnEvent")()
    ok(not AA.stopped, "melee off just before Auto Shot (other order): the mark is cleared")
    AA.Check()
    ok(attacks == 4, "other order: melee starts too")
    _G.event = "STOP_AUTOREPEAT_SPELL" f:GetScript("OnEvent")()
    AA.attacking, AA.stopped = true, nil
    _G.event = "PLAYER_LEAVE_COMBAT" f:GetScript("OnEvent")()
    ok(AA.stopped, "no Auto Shot: stopping melee yourself still marks the target")
    _G.event = nil
    _G.C_SwingTimer = capi
    for _, n in ipairs(names) do _G[n], pfUI.env[n] = old[n][1], old[n][2] end
    for k, v in pairs(keep) do cfg[k] = v end
    AA.attacking, AA.stopped = false, nil
  end
end

-- meter windows snapped together move together (11 Nov 2026, Wolfahrt)
do
  local M = pfUI.meters
  if M and M.Group and M.Outer then
    local n = 0
    local function Win(l, b, w, h)
      n = n + 1
      local f = CreateFrame("Frame", "pfTestMeterWin" .. n, UIParent)
      f.pos = { l, b }
      f.GetLeft = function() return f.pos[1] end
      f.GetBottom = function() return f.pos[2] end
      f.GetRight = function() return f.pos[1] + w end
      f.GetTop = function() return f.pos[2] + h end
      f.GetWidth = function() return w end
      f.GetHeight = function() return h end
      f.GetNumPoints = function() return 0 end
      f.GetEffectiveScale = function() return 1 end
      f.free = true
      f:Show()
      return f
    end
    local a = Win(100, 100, 200, 120)
    local L = M.Outer(a)
    local e = a:GetLeft() - L
    local b = Win(300 + 2 * e, 100, 150, 120)  -- outer edges flush, to the right of A
    local c = Win(300 + 2 * e, 220 + 2 * e, 150, 60) -- on top of B
    local d = Win(900, 600, 100, 50)           -- far away
    local keepW, keepG = M.windows, pfUI_config.meters.snapgroup
    M.windows = { a, b, c, d }
    pfUI_config.meters.snapgroup = "1"
    local g = M.Group(a)
    local has = {}
    for _, o in ipairs(g) do has[o] = true end
    ok(table.getn(g) == 2 and has[b] and has[c] and not has[d], "snapped windows are one group (through each other), a far one is not")
    M.GroupStart(a)
    a.pos = { 150, 80 } -- dragged 50 right, 20 down
    M.GroupFollow(a, true)
    -- (21 Nov 2026) saved by their top-left corner against the screen's top-left
    local bp, _, _, bx, by = b:GetPoint(1)
    local _, _, _, cx, cy = c:GetPoint(1)
    local SH = GetScreenHeight()
    ok(bp == "TOPLEFT" and bx and math.abs(bx - (350 + 2 * e)) <= .5 and math.abs(by - (80 + 120 - SH)) <= .5 and cx
      and math.abs(cy - (200 + 2 * e + 60 - SH)) <= .5,
      "dragging one moves the others with it (" .. tostring(bx) .. ", " .. tostring(by) .. ")")
    pfUI_config.meters.snapgroup = "0"
    M.GroupStart(a)
    ok(a.followers == nil, "switched off: a window moves alone")
    ok(keepG == "0" and pfUI_config.meters.snapgroupreset == "1", "moving together is off after load (" .. tostring(keepG) .. ")")
    M.windows, pfUI_config.meters.snapgroup = keepW, keepG
  end
end

-- (21 Nov 2026, Javelin: Damage Done and Threat placed side by side and locked "keep breaking their positions")
do
  local M = pfUI.meters
  if M and M.Pin and M.TopLeft and M.FixOldSnap then
    local SH = GetScreenHeight()
    local function Win(name, w, h)
      local f = CreateFrame("Frame", name, UIParent)
      f:SetWidth(w) f:SetHeight(h)
      f.free = true
      f.GetNumPoints = function() return f.points and table.getn(f.points) or 0 end
      return f
    end
    local function Top(f) local l, t = M.TopLeft(f) return l, t end
    local a, b = Win("pfTestPinA", 200, 120), Win("pfTestPinB", 180, 200)
    -- A dropped by a drag (bottom-left on the screen), B snapped beside it (top-left on the screen's bottom-left)
    a:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", 100, 600)
    M.Pin(a)
    b:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", 300, 720)
    M.Pin(b)
    local pa, pb = pfUI_config.position.pfTestPinA, pfUI_config.position.pfTestPinB
    ok(pa.anchor == "TOPLEFT" and pa.xpos == 100 and pa.ypos == 720 - SH and pb.anchor == "TOPLEFT" and pb.xpos == 300
      and pb.ypos == 720 - SH, "side-by-side windows are saved by their top-left corners, tops level ("
      .. tostring(pa.ypos) .. ", " .. tostring(pb.ypos) .. ")")
    -- locked, then reloaded: the saved spot is put back and saved again unchanged
    for _, f in ipairs({ a, b }) do
      pfUI_config.meters["win" .. (f == a and 1 or 2)] = pfUI_config.meters["win" .. (f == a and 1 or 2)] or {}
      f:ClearAllPoints()
      pfUI.api.LoadMovable(f)
      M.Pin(f)
    end
    local la, ta = Top(a)
    local lb, tb = Top(b)
    ok(pa.xpos == 100 and pa.ypos == 720 - SH and pb.xpos == 300 and pb.ypos == 720 - SH and la == 100 and lb == 300
      and ta == 720 and tb == 720, "after a reload both are where they were dropped (" .. tostring(ta) .. ", " .. tostring(tb) .. ")")
    -- the windows fit their lines: growing or shrinking keeps the top where it is
    a:SetHeight(300) b:SetHeight(40)
    M.Pin(a) M.Pin(b)
    la, ta = Top(a) lb, tb = Top(b)
    ok(ta == 720 and tb == 720 and la == 100 and lb == 300 and pa.ypos == 720 - SH and pb.ypos == 720 - SH,
      "growing and shrinking keeps the tops level (" .. tostring(ta) .. ", " .. tostring(tb) .. ")")
    -- moved in layout mode (saved by the screen third's point, here the centre): its top-left is kept
    a:ClearAllPoints()
    a:SetPoint("CENTER", UIParent, "CENTER", -760, 30)
    a:SetHeight(300)
    local wantL, wantT = 960 - 760 - 100, 540 + 30 + 150
    M.Pin(a)
    la, ta = Top(a)
    ok(pa.anchor == "TOPLEFT" and la == wantL and ta == wantT, "a layout mode drop is saved by its top-left (" .. tostring(la) .. ", " .. tostring(ta) .. ")")
    -- a window locked onto another frame in layout mode is left as it is
    pa.attach = "pfTestPinB"
    local x0 = pa.xpos
    a:ClearAllPoints() a:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", 5, 5)
    M.Pin(a)
    ok(pa.xpos == x0 and pa.attach == "pfTestPinB", "a window locked onto another frame keeps that")
    -- an older snap's save (measured from the bottom) is moved onto the screen
    local old = { anchor = "TOPLEFT", xpos = 300, ypos = 720 }
    ok(M.FixOldSnap(b, old) and old.ypos == 720 - SH and not M.FixOldSnap(b, { anchor = "TOPLEFT", xpos = 1, ypos = -5 }),
      "an older snapped save comes back where it was (" .. tostring(old.ypos) .. ")")
    -- (22 Nov 2026, user: resizing the threat meter threw it to the screen's top-left) after StartSizing the client
    -- hands the point back with no frame: (point, nil, relativePoint, x, y) is the screen, not SetPoint(point, x, y)
    local realGet = b.GetPoint
    b:SetHeight(200)
    b.GetPoint = function() return "BOTTOMLEFT", nil, "BOTTOMLEFT", 300, 500 end
    lb, tb = Top(b)
    b.GetPoint = realGet
    ok(lb == 300 and tb == 700, "a point with no frame is read against the screen (" .. tostring(lb) .. ", " .. tostring(tb) .. ")")
    -- only the first read is the client's (the window is put back by its top-left after that)
    b.GetPoint = function(self, n)
      b.GetPoint = realGet
      return "BOTTOMLEFT", nil, "BOTTOMLEFT", 300, 500
    end
    M.Pin(b)
    b.GetPoint = realGet
    ok(pb.anchor == "TOPLEFT" and pb.xpos == 300 and pb.ypos == 700 - SH, "a resized window is saved where it is, not at the top-left ("
      .. tostring(pb.xpos) .. ", " .. tostring(pb.ypos) .. ")")
    pfUI_config.position.pfTestPinA, pfUI_config.position.pfTestPinB = nil, nil
  end
  -- (22 Nov 2026, user: the threat window "stays this size even if i drag it") a size dragged with the grip stays,
  -- even with no lines to show
  local w = M and M.windows and M.windows[1]
  if w and w.grip then
    ok(pfUI_config.meters.tfit == "0", "windows do not shrink to their lines unless asked")
    local keepFree, keepLock = w.free, M.S(w).lock
    w.free = true
    M.S(w).lock = "0"
    w:SetWidth(300) w:SetHeight(90)
    w.grip:GetScript("OnMouseDown")()
    w:SetWidth(340) w:SetHeight(420)
    w.grip:GetScript("OnMouseUp")()
    M.RestyleAll()
    ok(math.floor(w:GetHeight() + .5) == 420 and math.floor(w:GetWidth() + .5) == 340 and M.S(w).height == "420",
      "a meter dragged to 340 x 420 stays 340 x 420 (" .. tostring(w:GetWidth()) .. " x " .. tostring(w:GetHeight()) .. ")")
    w.free, M.S(w).lock = keepFree, keepLock
  end
end

-- /pfprof (9 Nov 2026): off = the game's CreateFrame back; on = scripts timed, GetScript unchanged
do
  local P = pfUI.prof
  ok(P and P.load == nil and CreateFrame == P.make and not P.on, "profiler off: CreateFrame is the game's again after load")
  local realClock, realGc, realCF = rawget(_G, "debugprofilestop"), rawget(_G, "gcinfo"), CreateFrame
  local now, mem = 0, 100
  _G.debugprofilestop = function() return now end
  _G.gcinfo = function() return mem end
  pfUI_cache.profile = true
  P.load = {}
  P.Init()
  ok(P.on and CreateFrame ~= P.make, "profiler on: UpsiUI's frames are timed")
  local f = P.make("Frame")
  P.Instrument(f, "modules/test.lua:1")
  local fn = function() now = now + 2 mem = mem + 3 end
  f:SetScript("OnUpdate", fn)
  ok(f:GetScript("OnUpdate") == fn, "profiler: GetScript gives back the function that was set")
  f.scripts.OnUpdate()
  f.scripts.OnUpdate()
  local r = P.rows["modules/test.lua:1 OnUpdate"]
  ok(r and r.n == 2 and r.ms == 4 and r.kb == 6 and r.max == 2, "profiler: calls, time, worst and memory counted")
  f:SetScript("OnUpdate", nil)
  ok(f:GetScript("OnUpdate") == nil, "profiler: a cleared script reads nil")
  now = 1000
  local lines = P.Lines(5)
  ok(lines[1] and string.find(lines[1], "UpsiUI profile", 1, true) and string.find(table.concat(lines, "\n"), "modules/test.lua:1 OnUpdate", 1, true), "profiler: the report names the line")
  pfUI_cache.profile, P.on, P.rows = nil, nil, {}
  CreateFrame = realCF
  _G.debugprofilestop, _G.gcinfo = realClock, realGc
end

-- item rules for the loot filter and bag categories (9 Nov 2026)
dofile(DIR .. "/tests/rules.lua")

-- the loot filter and master-loot-safe Auto Loot (9 Nov 2026)
dofile(DIR .. "/tests/lootfilter.lua")

-- the language of Octo's own pages (4 Nov 2026)
dofile(DIR .. "/tests/translate.lua")

-- art sets (5 Nov 2026)
dofile(DIR .. "/tests/art.lua")
dofile(DIR .. "/tests/unitlooks.lua")
dofile(DIR .. "/tests/xmas.lua")
dofile(DIR .. "/tests/coffee.lua")
dofile(DIR .. "/tests/octobg-info.lua")

-- threat between the answers (6 Nov 2026)
dofile(DIR .. "/tests/threat.lua")

-- avoidable damage taken (7 Nov 2026)
dofile(DIR .. "/tests/avoid.lua")

-- the guard round WeirdUtils tracking calls (7 Nov 2026)
dofile(DIR .. "/tests/wuguard.lua")

-- target range (6 Nov 2026)
dofile(DIR .. "/tests/range.lua")

-- pfUI-CustomMedia built in (7 Nov 2026)
dofile(DIR .. "/tests/custommedia.lua")

-- layout mode sizes, Match, the raid grid and the Unit Frames sections (25 Oct 2026)
dofile(DIR .. "/tests/layout-size.lua")

-- boats and zeppelins on the world map (15 Nov 2026)
dofile(DIR .. "/tests/transports.lua")

-- tooltip extras: drops, disenchants, nodes, skinning, mob stats (17 Nov 2026)
dofile(DIR .. "/tests/tooltip-extras.lua")

-- OctoLoot: every boss and its drops, read only while the window is open (26 Nov 2026)
dofile(DIR .. "/tests/octoloot.lua")

-- Adverts: group, trade and guild adverts from chat (22 Dec 2026)
dofile(DIR .. "/tests/adverts.lua")

-- the chat translator: an add-on of its own, nothing of it in UpsiUI while it is off (25 Dec 2026)
dofile(DIR .. "/tests/chattranslate.lua")

-- ID Timer: the user's IDTimer add-on built in, off until asked (26 Nov 2026)
dofile(DIR .. "/tests/idtimer.lua")

-- Buffs: tracking filter keeps the Onyxia buff, consolidated buffs, grow direction (27 Nov 2026)
dofile(DIR .. "/tests/buffs-cons.lua")
dofile(DIR .. "/tests/partygap.lua")

-- OctoShare: disclosed collector + new-feed Emit (27 Nov 2026)
dofile(DIR .. "/tests/octoshare.lua")
dofile(DIR .. "/tests/octoshare-feeds.lua")
dofile(DIR .. "/tests/octoshare-alts.lua")
dofile(DIR .. "/tests/octoshare-groupgear.lua")

-- /pfui check: what this client has, to paste on Discord (29 Nov 2026, Wolfahrt)
dofile(DIR .. "/tests/check.lua")

-- XP / rep bars moved in layout mode keep a real size (29 Nov 2026, Raymon)
dofile(DIR .. "/tests/xpbar.lua")

-- Skin any add-on (21 Dec 2026, vibraloop)
dofile(DIR .. "/tests/addonskin.lua")
dofile(DIR .. "/tests/themes.lua")
dofile(DIR .. "/tests/tutorial.lua")
-- every action button reaches the game, by mouse and key (25 Dec 2026)
dofile(DIR .. "/tests/barpress.lua")

local started, broken = 0, 0
for _, m in ipairs(pfUI.modules) do
  if failedModules[m] then broken = broken + 1 else started = started + 1 end
end
for _, m in ipairs(MUST_LOAD) do
  ok(not failedModules[m], "module " .. m .. " starts: " .. tostring(failedModules[m]))
end

if os and os.getenv and os.getenv("PFUI_TEST_VERBOSE") then
  for m, e in pairs(failedModules) do print("  module " .. m .. ": " .. tostring(e)) end
end
print(string.format("modules started in the mock: %d, need more of the client: %d", started, broken))

-- settings from another pfUI with a string where a table goes are replaced
do
  local saved = pfUI_config
  _G.pfUI_config = { octotest = "1", octotest2 = { sub = "x" } }
  pfUI:UpdateConfig("octotest", "sub", "k", "v")
  pfUI:UpdateConfig("octotest2", "sub", "k", "v")
  pfUI:UpdateConfig("octotest2", nil, "list", { 1 })
  ok(type(pfUI_config.octotest) == "table" and pfUI_config.octotest.sub.k == "v", "config: a string group becomes a table")
  ok(type(pfUI_config.octotest2.sub) == "table" and type(pfUI_config.octotest2.list) == "table", "config: wrong-typed entries replaced")
  _G.pfUI_config = saved
end

-- Find a setting: the setting's own name beats help text and card names
do
  local W = pfUI.octoui and pfUI.octoui.W
  if W and W.Score then
    local exact = W.Score("enemy buffs", "Show enemy buffs", "Unit frames > All frames: basics", "Shows enemies' buffs")
    local card = W.Score("enemy buffs", "Size", "Unit frames > Buffs", "How big enemy buffs are")
    ok(exact and card and exact > card, "search: a setting named for the words comes first")
    ok(W.Score("enemy buffs", "Size", "Unit frames > Debuffs", "") == nil, "search: every word must match")
    ok(W.Score("buffs", "Buffs", "x") > W.Score("buffs", "Buff and dispel markers buffs", "x"), "search: exact name first")
  end
end

-- (8 Nov 2026, user: "MAKE SURE EVERY SINGLE PREVIEW WINDOW ALWAYS IS CLEAN AND SHARP AND BRIGHT") Previews
-- draw in FULLSCREEN, often on low frame levels (pfUI's plates and cast bars use 1-4): a texture on a zoom
-- box's clip or canvas lies OVER them (cast bar and nameplate previews came out dark). Every page is built,
-- then no zoom box may carry a texture of its own inside the clip; its dark fill is the box's backdrop.
do
  local OO = pfUI.octoui and pfUI.octoui.Options
  if OO and OO.BUILD then
    for k in pairs(OO.BUILD) do pcall(function() OO:Page(k) end) end
    local boxes, bad = 0, {}
    for _, f in ipairs(Mock.frames) do
      if f.view and f.outer and f._parent and f._parent._parent then
        boxes = boxes + 1
        local canvas, sf = f._parent, f._parent._parent
        for _, holder in ipairs({ canvas, sf }) do
          for _, r in ipairs(holder._kids) do
            if r.kind == "Texture" and r.shown then table.insert(bad, tostring(f.outer.cell and f.outer.cell.title or "a zoom box")) end
          end
        end
      end
    end
    ok(boxes >= 10, "zoom box previews found on the pages: " .. boxes)
    ok(table.getn(bad) == 0, "no zoom box draws a fill over its preview: " .. table.concat(bad, ", "))
    local P = pfUI.plates
    local g = P and P.previews and P.previews[1] and P.previews[1]:GetParent().grid
    ok(not g or g:GetFrameLevel() < P.previews[1].nameplate.health:GetFrameLevel(), "nameplate preview grid lies under the bars")
    -- the sample plates' parts all sit above their (zoom) box, in pfUI's order; still so after a settings change
    if P and P.AttachPreview then
      local stage = CreateFrame("Frame", nil, UIParent)
      stage:SetFrameLevel(30)
      stage:SetWidth(640)
      stage:SetHeight(118)
      local zgood, zs = pcall(P.AttachPreview, stage)
      if zgood and zs and zs[1] then
        local low = {}
        local function Walk(f)
          for _, k in ipairs({ f:GetChildren() }) do
            if k.kind ~= "Texture" and k.kind ~= "FontString" and (k:GetFrameLevel() or 0) <= 30 then table.insert(low, tostring(k:GetFrameLevel())) end
            Walk(k)
          end
        end
        pcall(pfUI.nameplates.OnConfigChange, zs[1])
        for _, s in ipairs(zs) do Walk(s) end
        local hp = zs[1].nameplate.health
        ok(table.getn(low) == 0 and hp.backdrop:GetFrameLevel() < hp:GetFrameLevel(),
          "sample plates above their box, backdrop still under the bar (low levels: " .. table.concat(low, " ") .. ")")
        -- the client puts a re-levelled bar's children above it: the backdrop goes back under
        hp.backdrop:SetFrameLevel(hp:GetFrameLevel() + 1)
        P.Raise(zs[1])
        ok(hp.backdrop:GetFrameLevel() < hp:GetFrameLevel(), "nameplate preview: a backdrop over its bar goes back under it")
        for _, s in ipairs(zs) do s:Hide() for i, v in ipairs(P.previews) do if v == s then table.remove(P.previews, i) break end end end
      else
        ok(false, "sample plates on a raised box build: " .. tostring(zs))
      end
    end
    local CBO = pfUI.castbarOcto
    if CBO and CBO.Mini then
      local cbox = CreateFrame("Frame", nil, UIParent)
      cbox:SetWidth(600)
      cbox:SetHeight(110)
      local mgood, m = pcall(CBO.Mini, cbox)
      local bar = mgood and m and m.cb and m.cb.bar
      if bar and bar.backdrop and m.KeepUnder then
        bar:SetFrameLevel(5)
        bar.backdrop:SetFrameLevel(6)
        m.cb.icon.backdrop:SetFrameLevel(m.cb.icon:GetFrameLevel() + 1)
        m.KeepUnder()
        ok(bar.backdrop:GetFrameLevel() < bar:GetFrameLevel() and m.cb.icon.backdrop:GetFrameLevel() < m.cb.icon:GetFrameLevel(),
          "cast bar preview: backdrops back under the bar and icon")
      else
        ok(false, "cast bar preview builds with backdrops: " .. tostring(mgood and "no backdrop" or m))
      end
      if mgood and m and m.cb then m.cb:GetParent():Hide() end
    end
    -- (the mock does not hand frame levels down: read the zoom previews' code instead) no preview
    -- holder is pinned to a fixed low level - it would lie under its zoom box
    local pinned = {}
    for _, file in ipairs({ "castbar-options", "actionbar-options", "buffs-options", "chat-options", "gear-options",
      "meters-options", "minimap-options", "swing-options", "plates", "plates-options", "sct-preview", "bags-options" }) do
      local h = io.open(DIR .. "/modules/" .. file .. ".lua", "rb")
      if h then
        local src = h:read("*a")
        h:close()
        if string.find(src, "holder:SetFrameLevel%(%d%)") or string.find(src, "game:SetFrameLevel%(%d%)") then table.insert(pinned, file) end
      end
    end
    ok(table.getn(pinned) == 0, "no zoom preview pinned to a low frame level: " .. table.concat(pinned, ", "))
  end
end
-- macrotweak stands aside for SuperCleveRoidMacros (Geekoi, 12 Nov 2026: a #showtooltip macro froze the game)
do
  local mt = pfUI.macrotweak
  ok(mt and mt.Other, "macrotweak: started with its SuperCleveRoidMacros check")
  if mt and mt.Other then
    -- (the mock makes unknown CamelCase globals into stand-ins: say plainly that the others are absent)
    local wasCR, wasSM, wasIA = rawget(_G, "CleveRoids"), rawget(_G, "SuperMacroFrame"), rawget(_G, "IsAddOnLoaded")
    rawset(_G, "CleveRoids", false)
    rawset(_G, "SuperMacroFrame", false)
    rawset(_G, "IsAddOnLoaded", function() return nil end)
    local was = rawget(_G, "SRCM_LOADED")
    rawset(_G, "SRCM_LOADED", false) -- (ALL_CAPS names read as strings in the mock)
    local plain = mt.Other()
    _G.SRCM_LOADED = true
    ok(not plain and mt.Other(), "macrotweak: SuperCleveRoidMacros' SRCM_LOADED flag is seen, nothing else trips it")
    _G.SRCM_LOADED = was
    local send = _G.SendChatMessage
    _G.SRCM_LOADED = true
    Mock.Fire("PLAYER_LOGIN")
    _G.SRCM_LOADED = was
    ok(_G.SendChatMessage == send and mt.off and not mt.on,
      "macrotweak: with SuperCleveRoidMacros loaded no chat / slash hooks are put in")
    rawset(_G, "CleveRoids", wasCR)
    rawset(_G, "SuperMacroFrame", wasSM)
    rawset(_G, "IsAddOnLoaded", wasIA)
  end
end
-- (22 Dec 2026) the game's Lua 5.0 counts on with a for loop's own variable: writing to it froze the login (loopvars.lua)
do
  local LV = dofile(DIR .. "/tests/loopvars.lua")
  local hits = 0
  LV.Scan("for k = 1, 9 do k = mod(k, 4) end for _, v in ipairs(x) do _, g = f() end for w in string.gfind(a, b) do w = 1 end for i = 1, 2 do local i = 1 i = 2 f({ i = 3 }) end", function(l, v, kind) if kind == "write" then hits = hits + 1 end end)
  ok(hits == 2, "loopvars finds a loop that writes to its own counter (" .. hits .. ")")
  local loops, bad = 0, {}
  for _, path in ipairs(files) do
    loops = loops + LV.File(DIR .. "/" .. path, function(l, v, kind) if kind == "write" then table.insert(bad, path .. ":" .. l .. " " .. v) end end)
  end
  ok(loops > 4000, "loopvars read every loop (" .. loops .. ")")
  ok(table.getn(bad) == 0, "no loop writes to its own counter: " .. table.concat(bad, ", "))
end
-- (24 Dec 2026) the add-on is called UpsiUI: no text may show the old name (tests\rebrand.lua says what may)
do
  local RB = dofile(DIR .. "/tests/rebrand.lua")
  ok(RB.Old("Welcome to pfUI Octo!") and RB.Old("|cff33ccffpfUI|r: hello") and RB.Old("pfUI's own") and RB.Old("|cff33ffccpf|cffffffffUI|r: hi")
    and RB.Old("ADD-ONS PFUI OCTO ALREADY DOES"), "rebrand: the old name is found")
  ok(not RB.Old("Interface\\\\AddOns\\\\pfUI\\\\img\\\\x y") and not RB.Old("Original pfUI") and not RB.Old("pfUIOctoCheck")
    and not RB.Old("run it in the pfUI folder"), "rebrand: the folder and Shagu's pfUI are left alone")
  local bad, seen = {}, 0
  for _, path in ipairs(files) do
    local f = io.open(DIR .. "/" .. path, "rb")
    local s = f and f:read("*a") or ""
    if f then f:close() end
    s = string.gsub(s, "\r", "")
    if not string.find(path, "^pfquest[\\/]db") and not string.find(path, "octoboards%-data") then
      -- (a translation file is one long [[ ]] text: its strings are read all the same)
      local translated = string.find(path, "^env[\\/]octo") or string.find(path, "^env[\\/]translations")
      for _, t in ipairs(RB.Strings(s)) do
        seen = seen + 1
        if RB.Old(t[1], translated) or (not string.find(path, "changelog%-data") and (RB.OldQuest(t[1]) and not (translated and string.find(t[1], "pfQuest-turtle", 1, true)))) then table.insert(bad, path .. ":" .. t[2] .. " " .. string.sub(t[1], 1, 90)) end
      end
      if translated then RB.Pairs(s, path, bad) end
    end
  end
  for i = 1, math.min(table.getn(bad), 40) do print("    old name: " .. bad[i]) end
  ok(seen > 30000, "rebrand read every text (" .. seen .. ")")
  ok(table.getn(bad) == 0, "rebrand: " .. table.getn(bad) .. " texts still show the old name")
  ok(SlashCmdList.PFUI and SLASH_PFUI1 == "/pfui" and SLASH_PFUI2 == "/upsiui", "rebrand: /pfui and /upsiui both open the options")
  ok(RB.OldQuest("Use pfQuest") and RB.OldQuest("type /pfperf map") and not RB.OldQuest("the separate pfQuest add-on") , "rebrand: old quest and command names are found")
  pfUI:UpsiCommands()
  local function Says(key, cmd)
    for i = 1, 20 do if rawget(_G, "SLASH_" .. key .. i) == cmd then return true end end
  end
  ok(Says("PFPERF", "/upsiperf") and Says("PFPERF", "/pfperf") and Says("PFTHEME", "/upsitheme"), "every /pf command answers to its /upsi name, the old one stays")
  ok(pfUI:UpsiCommands() == 0, "no name is added twice")
end
-- (5 Dec 2026) last: Find a setting builds every page afresh; none may stay on screen
dofile(DIR .. "/tests/searchleak.lua")
-- (27 Nov 2026) PFUI_DUMP_ALL=<file>: every text shown anywhere in the run, tab-separated: file, text
if os.getenv("PFUI_DUMP_ALL") and Mock.texts then
  local out = io.open(os.getenv("PFUI_DUMP_ALL"), "w")
  for t, src in pairs(Mock.texts) do out:write(src, "\t", (string.gsub(t, "\n", "\\n")), "\n") end
  out:close()
end
-- (15 Dec 2026, Ervi: settings text too small to read) the words of pfUI Octo's windows grow on their own
do
  local W = pfUI.octoui.W
  local f = CreateFrame("Frame")
  local fs = W.Font(f:CreateFontString(nil, "OVERLAY"), 12)
  local own = W.Font(f:CreateFontString(nil, "OVERLAY"), 12)
  own:SetFont("Fonts\\FRIZQT__.TTF", 18, "OUTLINE")
  W.SetTextScale(1.25)
  local _, size = fs:GetFont()
  local p2, size2, fl2 = own:GetFont()
  ok(math.abs(size - 15) < .01, "text size 125%: a 12 text is drawn at 15 at once")
  ok(size2 == 18 and fl2 == "OUTLINE", "a text given its own size later is left alone")
  local later = W.Font(f:CreateFontString(nil, "OVERLAY"), 10)
  local _, size3 = later:GetFont()
  ok(math.abs(size3 - 12.5) < .01, "text made after the change gets the size too")
  ok(W.SetTextScale(3) == W.TEXT_MAX and W.SetTextScale(.2) == 1, "the size stays between 100% and 140%")
  local _, back = fs:GetFont()
  ok(back == 12 and pfUI_cache.octoui.textscale == nil, "back at 100%: normal size, nothing saved")
  SlashCmdList.PFUI("text 120")
  local _, viaSlash = fs:GetFont()
  ok(math.abs(viaSlash - 14.4) < .01, "/pfui text 120 sets it")
  SlashCmdList.PFUI("text")
end
dofile(DIR .. "/tests/bigwigs-words.lua")
dofile(DIR .. "/tests/russian.lua")
print(string.format("%d checks, %d failed", checks, fails))
if fails > 0 then os.exit(1) end

-- OctoRinse's page shows the bar itself, in every look, inside its box (22 Dec 2026)
do
  local R = pfUI.rinse
  local OO = pfUI.octoui and pfUI.octoui.Options
  if R and OO and R.LOOKS then
    local g, e = pcall(function() OO:Page("rinsegeneral") end)
    local was, bad = pfUI_config.rinse.look, nil
    for _, l in ipairs(R.LOOKS) do
      pfUI_config.rinse.look = l.key
      local g2, e2 = pcall(R.ApplyLayout)
      local m = R.mini
      if not g2 then bad = l.key .. " " .. tostring(e2)
      elseif not m or not m.buttons[1] or not m.buttons[1]:IsShown() or m.frame:GetHeight() * m.frame:GetScale() > 212 then bad = l.key end
    end
    pfUI_config.rinse.look = was
    pcall(R.ApplyLayout)
    ok(g and not bad, "OctoRinse's preview draws every look (" .. tostring(bad or e or "") .. ")")
  end
end
