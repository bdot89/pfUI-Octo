if UpsiUI_Skip then return end -- octo (26 Nov 2026, Wolfahrt: "my loading screen is now taking a looong time before connecting ... I suppose this comes
-- from PFUI"): a load clock with the client's own precise timer (debugprofilestop, in WoW.exe). Marks along the way
-- (pfUI's first file, pfQuest's database and clean-ups, all files read, modules, skins, in the world) and each module's
-- start; /pfload prints where the time went (kept in pfUI_cache.loadprof for the next session too).
PFUI_LOADCLOCK = { marks = {}, mods = {} }
function pfUI_LoadMark(name)
  if not debugprofilestop then return end
  table.insert(PFUI_LOADCLOCK.marks, { name, debugprofilestop(), gcinfo and gcinfo() or 0 })
end
pfUI_LoadMark("UpsiUI's first file")

-- octo (29 Nov 2026, user's game: 213 MB of Lua kept after a clean-up, then "not enough memory" (lmemPool.cpp) at the
-- next big load): /pfmem - how much Lua memory each loading step and each add-on loaded after pfUI added, so the big
-- ones can be found. Memory is read with gcinfo (KB, garbage included), so the numbers are a guide, not exact.
PFUI_LOADCLOCK.addons = {}
do
  local watch = CreateFrame("Frame")
  local last = gcinfo and gcinfo() or 0
  watch:RegisterEvent("ADDON_LOADED")
  watch:RegisterEvent("PLAYER_ENTERING_WORLD")
  watch:SetScript("OnEvent", function()
    local now = gcinfo and gcinfo() or 0
    if event == "ADDON_LOADED" then
      table.insert(PFUI_LOADCLOCK.addons, { arg1, now - last })
    else
      this:UnregisterAllEvents()
      PFUI_LOADCLOCK.world = now
    end
    last = now
  end)
end

-- octo (4 Dec 2026, getting ready for nampower 5.0.0): nampower 5 removed six event CVars (since 4.5.0 registering
-- the event switches it on) and GetCVar / SetCVar on those names now raise an error. pfUI's macro module, the Chronicle
-- logger and other add-ons still set them, so calls on those six names can't fail any more: SetCVar does nothing,
-- GetCVar answers "1" (the events are on). Every other CVar, and nampower 4.x, behave exactly as before.
-- WhoDidIt and OctoRank carry the same lines (NP_CVAR_SHIM: whichever loads first puts it in).
if not NP_CVAR_SHIM and GetCVar and SetCVar then
  NP_CVAR_SHIM = true
  local gone = { NP_EnableAuraCastEvents = true, NP_EnableAutoAttackEvents = true, NP_EnableSpellStartEvents = true,
    NP_EnableSpellGoEvents = true, NP_EnableSpellHealEvents = true, NP_EnableSpellEnergizeEvents = true }
  local get, set = GetCVar, SetCVar
  GetCVar = function(name)
    if name and gone[name] then
      local ok, v = pcall(get, name)
      if ok then return v end
      return "1"
    end
    return get(name)
  end
  SetCVar = function(name, value, extra)
    if name and gone[name] then pcall(set, name, value) return end
    if extra ~= nil then return set(name, value, extra) end
    return set(name, value)
  end
end

-- octo (4 Dec 2026, user: "MAKE PEOPLE KNOW WHEN UPDATING TO UPDATE DLLS TO NEW NAMPOWER POPUP IN GAME ALSO") pfUI Octo
-- is made for nampower 5: a client with an older nampower gets a pop-up at every login (once a session) saying how
-- to update, with the installer's link to copy. No nampower at all: nothing (pfUI runs without it). Kept here, not in
-- a module, so it shows even after a plain /reload of an older install.
NP_WANT_MAJOR = 5
function pfUIOctoNampowerOld()
  if type(GetNampowerVersion) ~= "function" then return nil end
  local ok, major, minor, patch = pcall(GetNampowerVersion)
  -- (older builds may answer one "4.6.1" string)
  if ok and type(major) == "string" and not tonumber(major) then
    local _, _, a, b, c = string.find(major, "(%d+)%.?(%d*)%.?(%d*)")
    major, minor, patch = a, b, c
  end
  major = ok and tonumber(major) or nil
  if not major or major >= NP_WANT_MAJOR then return nil end
  return major .. "." .. (tonumber(minor) or 0) .. "." .. (tonumber(patch) or 0)
end
do
  local URL = "https://github.com/bdot89/OctoInstaller/releases/latest"
  local f = CreateFrame("Frame")
  f:RegisterEvent("PLAYER_ENTERING_WORLD")
  f:SetScript("OnEvent", function()
    this:UnregisterAllEvents()
    local old = pfUIOctoNampowerOld()
    if not old or not StaticPopupDialogs or not StaticPopup_Show then return end
    StaticPopupDialogs["PFUI_OCTO_NAMPOWER"] = {
      text = "|cff33b3ffUpsi|cffffffffUI|r\n\nPlease update your DLLs.\n\nYou have |cffff6060nampower " .. old .. "|r. "
        .. "UpsiUI now needs |cff40ff60nampower 5.0.0|r.\n\nClose the game, then run |cffffffffOcto Installer.bat|r "
        .. "and click Install / update. No installer yet? Copy the link below.",
      button1 = OKAY or "OK",
      hasEditBox = 1,
      hasWideEditBox = 1,
      OnShow = function()
        local eb = getglobal(this:GetName() .. "WideEditBox") or getglobal(this:GetName() .. "EditBox")
        if eb then eb:SetText(URL) eb:HighlightText() end
      end,
      EditBoxOnEscapePressed = function() this:GetParent():Hide() end,
      timeout = 0, whileDead = 1, hideOnEscape = 1,
    }
    StaticPopup_Show("PFUI_OCTO_NAMPOWER")
    if DEFAULT_CHAT_FRAME then
      DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r: you have nampower " .. old .. " - please update your DLLs to "
        .. "nampower 5.0.0 with the Octo Installer: " .. URL)
    end
  end)
end

SLASH_PFMEM1 = '/pfmem'
function SlashCmdList.PFMEM()
  local p = function(s) DEFAULT_CHAT_FRAME:AddMessage(s) end
  local lc = PFUI_LOADCLOCK
  local m = lc.marks
  collectgarbage()
  p(string.format("|cff33b3ffUpsi|cffffffffUI|r Lua memory now (after a clean-up): |cffffffff%.1f MB|r", (gcinfo() or 0) / 1024))
  if m[1] then p(string.format("   before UpsiUI (add-ons that load earlier): %.1f MB", (m[1][3] or 0) / 1024)) end
  p("|cff33ffccgrowth during UpsiUI's loading steps:|r")
  for i = 2, table.getn(m) do
    local d = (m[i][3] or 0) - (m[i - 1][3] or 0)
    local what = m[i][1]
    -- (UpsiQuest stands aside: this is UpsiUI's own files)
    if pfQuestOctoSkip and what == "UpsiQuest's files" then what = "UpsiUI's files" end
    if d > 1024 then p(string.format("   %6.1f MB  up to: %s", d / 1024, what)) end
  end
  local list = {}
  for _, a in ipairs(lc.addons) do table.insert(list, a) end
  table.sort(list, function(a, b) return a[2] > b[2] end)
  p("|cff33ffccbiggest add-ons loaded after UpsiUI started:|r")
  for i = 1, math.min(10, table.getn(list)) do
    local name = tostring(list[i][1])
    if name == UpsiUI_Folder then name = name == "UpsiUI" and name or "UpsiUI (folder " .. name .. ")" end
    if list[i][2] > 512 then p(string.format("   %6.1f MB  %s", list[i][2] / 1024, name)) end
  end
  -- (29 Dec 2026, vibraloop took the separate pfQuest in this list for ours)
  if pfQuestOctoSkip and not pfQuestOctoNoData then
    p("|cffffcc00The separate pfQuest add-on is running|r - it is not part of UpsiUI, and UpsiUI's own UpsiQuest stands aside for it.")
    local AC = pfUI.addoncompat
    local needs = AC and AC.NeededBy and AC.NeededBy("pfQuest") or {}
    if needs[1] then p("   Needed by: " .. table.concat(needs, ", ")) end
    p("   To use UpsiQuest instead, switch these off under AddOns at the character screen.")
  end
end

SLASH_RELOAD1 = '/rl'
function SlashCmdList.RELOAD(msg, editbox)
  ReloadUI()
end

-- octo (29 Nov 2026, Wolfahrt: built-in pfQuest and Auto Loot "not working" unless other add-ons were installed - and
-- nothing in pfUI needs them): /pfui check prints what this client really has, in a few lines a player can paste on
-- Discord (copied to the clipboard with ClassicAPI). Kept here, not in a module, so it works even when modules failed.
function pfUIOctoCheck()
  local G = getfenv(0)
  local lines = {}
  local function Add(s) table.insert(lines, s) end
  local function YN(v) return v and "yes" or "NO" end
  local cfg = G.pfUI_config or {}
  local dis = cfg.disabled or {}
  local octo = G.pfUI and G.pfUI.version and G.pfUI.version.octo or (GetAddOnMetadata and GetAddOnMetadata(UpsiUI_Folder, "X-Octo-Version")) or "?"
  Add("UpsiUI check - version " .. tostring(octo) .. ", " .. (date and date("%Y-%m-%d %H:%M") or ""))
  -- the client's DLLs
  local capi = G.CLASSIC_API_VERSION or (G.C_UnitAuras and "yes (no version)") or "NO"
  Add("DLLs: ClassicAPI " .. tostring(capi) .. ", SuperWoW " .. tostring(G.SUPERWOW_VERSION or "NO")
    .. ", nampower " .. YN(type(G.QueueSpellByName) == "function" or type(G.GetSpellRecField) == "function")
    .. ", UnitXP " .. YN(type(G.UnitXP) == "function"))
  -- every other quest / loot add-on in the AddOns folder (name, on / off, loaded)
  local others = {}
  if type(GetNumAddOns) == "function" and type(GetAddOnInfo) == "function" then
    for i = 1, GetNumAddOns() do
      local name, _, _, enabled, loadable, reason = GetAddOnInfo(i)
      local n = string.lower(name or "")
      if n ~= "pfui" and (string.find(n, "quest") or string.find(n, "loot") or string.find(n, "^pf")) then
        local state = (IsAddOnLoaded and IsAddOnLoaded(name)) and "loaded" or ((enabled and enabled ~= 0) and ("on, not loaded" .. (reason and (" - " .. tostring(reason)) or "")) or "off")
        table.insert(others, name .. " (" .. state .. ")")
      end
    end
  end
  Add("Other quest / loot / pf add-ons: " .. (others[1] and table.concat(others, ", ") or "none"))
  -- built-in pfQuest
  local qstate = (G.pfUI and G.pfUI.questing and G.pfUI.questing.State and G.pfUI.questing.State())
    or (G.pfQuestOctoSkip and "standalone") or (G.pfQuestOcto and "builtin") or "none"
  local db = G.pfDB
  local quests = 0
  if type(db) == "table" and G.pfQuestPack and G.pfQuestPack.db == db then
    quests = G.pfQuestPack.QuestCount()
  elseif type(db) == "table" and type(db.quests) == "table" and type(db.quests.data) == "table" then
    for _ in pairs(db.quests.data) do quests = quests + 1 end
  end
  local cache = G.pfUI_cache or {}
  Add("UpsiQuest: " .. qstate .. (cfg.questing and cfg.questing.pfquest == "0" and " (switched off on the Questing page)" or "")
    .. ", database " .. (type(db) == "table" and (quests .. " quests") or "MISSING")
    .. ", map " .. YN(G.pfMap ~= nil) .. ", tracker " .. YN(G.pfQuestMapTracker ~= nil or G.pfQuestTracker ~= nil)
    .. (cache.pfquesterror and (", last load error: " .. tostring(cache.pfquesterror)) or ""))
  -- Auto Loot
  local AL = G.pfUI and G.pfUI.autoloot
  local al = cfg.autoloot or {}
  local why = AL and AL.Blocked and AL.Blocked()
  Add("Auto Loot: module " .. (dis.autoloot == "1" and "DISABLED" or (AL and "running" or "NOT STARTED"))
    .. ", switch " .. (al.enable == "1" and "on" or "OFF (Quality of Life > Auto Loot)")
    .. ", ClassicAPI loot " .. YN(type(G.C_Loot) == "table" and type(G.C_Loot.LootAllCorpses) == "function")
    .. ", " .. (why and ("waiting: " .. tostring(why)) or "ready") .. ", passes " .. tostring(AL and AL.state and AL.state.runs or 0))
  -- modules switched off on this character
  local off = {}
  for k, v in pairs(dis) do if v == "1" then table.insert(off, k) end end
  table.sort(off)
  Add("Modules switched off: " .. (off[1] and table.concat(off, ", ") or "none"))
  -- (26 Dec 2026, Лев) what failed while UpsiUI started, and the first text the translation could not read
  local P = G.pfUI
  for i, f in ipairs(P and P.failed or {}) do if i <= 5 then Add("Did not start: " .. f) end end
  if P and P.lang and P.lang.broke then Add("Translation error: " .. P.lang.broke) end
  return lines
end

SLASH_PFUI1 = '/pfui'
SLASH_PFUI2 = '/upsiui' -- (24 Dec 2026) the new name; /pfui stays
function SlashCmdList.PFUI(msg, editbox)
  -- octo: "/pfui install" reruns the installer, "/pfui move" is /moveui
  local cmd = string.lower(msg or "")
  if cmd == "check" or cmd == "doctor" then
    local lines = pfUIOctoCheck()
    for _, l in ipairs(lines) do
      -- the label (up to the first ":" or " - ") in pfUI's colour
      local _, e = string.find(l, "^[^:]-:")
      if not e then _, e = string.find(l, "^.- %- ") end
      if e then DEFAULT_CHAT_FRAME:AddMessage("|cff33ffcc" .. string.sub(l, 1, e) .. "|r" .. string.sub(l, e + 1))
      else DEFAULT_CHAT_FRAME:AddMessage(l) end
    end
    if type(CopyToClipboard) == "function" then
      pcall(CopyToClipboard, table.concat(lines, "\n"))
      DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r: copied - paste it on Discord (Ctrl+V).")
    else
      DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r: take a screenshot of these lines for Discord.")
    end
    return
  end
  if cmd == "install" and pfUI.firstrun then
    pfUI.gui:Hide()
    pfUI.firstrun:Restart()
    return
  elseif (cmd == "tutorial" or cmd == "tour") and pfUI.tutorial then
    pfUI.tutorial.Start()
    return
  elseif (cmd == "move" or cmd == "moveui" or cmd == "unlock") and pfUI.unlock then
    if pfUI.unlock:IsShown() then pfUI.unlock:Hide() else pfUI.unlock:Show() end
    return
  elseif cmd == "size" or cmd == "reset size" or cmd == "resetsize" then
    -- (11 Dec 2026, Javelin) the options window back to its normal size, in the middle of the screen
    local O = pfUI.octoui and pfUI.octoui.Options
    if pfUI_cache and pfUI_cache.octoui then pfUI_cache.octoui.winscale = nil end
    if O and O.ResetScale then O:ResetScale() end
    DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r: the options window is back to its normal size.")
    if pfUI.gui and not pfUI.gui:IsShown() then pfUI.gui:Show() end
    return
  elseif string.find(cmd, "^text") then
    -- (15 Dec 2026, Ervi) the words in pfUI Octo's windows bigger without making the windows bigger: /pfui text 120
    local W = pfUI.octoui and pfUI.octoui.W
    local _, _, pct = string.find(cmd, "^text%s*(%d+)")
    if W and W.SetTextScale then
      local s = W.SetTextScale(pct and tonumber(pct) / 100 or 1)
      DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r: window text at " .. math.floor(s * 100 + .5) .. "% (100 to 140; /upsiui text 120).")
    end
    return
  elseif (cmd == "export" or cmd == "import" or cmd == "share") and pfShare then
    pfShare:Show()
    return
  end

  if pfUI.gui:IsShown() then
    pfUI.gui:Hide()
  else
    pfUI.gui:Show()
  end
end

SLASH_GM1, SLASH_GM2 = '/gm', '/support'
function SlashCmdList.GM(msg, editbox)
  ToggleHelpFrame(1)
end

pfUI = CreateFrame("Frame", nil, UIParent)
-- (24 Dec 2026, user: "Yes, make it standard") the UpsiUI skin is the standard one for new players. Whoever had our version
-- already and never picked a skin was looking at Christmas: that is written down once per account, so theirs stays.
function pfUI.KeepSkin(cache, fresh, original)
  if cache.skinkept then return end
  cache.skinkept = 1
  local ours = type(cache.octoui) == "table" or cache.octonew or (not fresh and not original)
  if not ours then return end
  if type(cache.octoui) ~= "table" then cache.octoui = {} end
  if not cache.octoui.skin then cache.octoui.skin = "xmas" end
end

-- (24 Dec 2026, user: "everything pf") every /pfsomething answers to /upsisomething too, which is what the texts say now;
-- the old names stay, so nobody's macro breaks. Only the names of commands that exist are looked at. Run when the world
-- is there and again when the options window opens (some parts start later).
function pfUI:UpsiCommands()
  local env, new = getfenv(0), 0
  for key in pairs(SlashCmdList) do
    if type(key) == "string" then
      local n, want, have = 1, {}, {}
      while n < 30 and type(rawget(env, "SLASH_" .. key .. n)) == "string" do
        local cmd = string.lower(rawget(env, "SLASH_" .. key .. n))
        have[cmd] = true
        local _, _, rest = string.find(cmd, "^/pf(%a+)$")
        if rest then table.insert(want, "/upsi" .. rest) end
        n = n + 1
      end
      for _, cmd in ipairs(want) do
        if not have[cmd] then
          env["SLASH_" .. key .. n] = cmd
          have[cmd], n, new = true, n + 1, new + 1
        end
      end
    end
  end
  return new
end
do
  local late = CreateFrame("Frame")
  late:RegisterEvent("PLAYER_ENTERING_WORLD")
  late:SetScript("OnEvent", function() pfUI:UpsiCommands() end)
end
pfUI:RegisterEvent("ADDON_LOADED")
pfUI:RegisterEvent("PLAYER_ENTERING_WORLD")

-- the load clock's report: the steps between marks, then the slowest module starts
function pfUI.LoadReport()
  local lc = PFUI_LOADCLOCK
  local out = {}
  local m = lc.marks
  for i = 2, table.getn(m) do table.insert(out, { m[i][1], m[i][2] - m[i - 1][2] }) end
  local mods = {}
  for name, ms in pairs(lc.mods) do table.insert(mods, { name, ms }) end
  table.sort(mods, function(a, b) return a[2] > b[2] end)
  local total = table.getn(m) > 1 and (m[table.getn(m)][2] - m[1][2]) or 0
  return out, mods, total
end
function pfUI.LoadReportSave()
  if not pfUI_cache then return end
  local steps, mods, total = pfUI.LoadReport()
  local top = {}
  for i = 1, math.min(15, table.getn(mods)) do top[i] = mods[i] end
  pfUI_cache.loadprof = { steps = steps, mods = top, total = total, when = date and date("%d %b %H:%M") or "" }
end
SLASH_PFLOAD1 = '/pfload'
function SlashCmdList.PFLOAD()
  local steps, mods, total = pfUI.LoadReport()
  if table.getn(steps) == 0 and pfUI_cache and pfUI_cache.loadprof then
    local lp = pfUI_cache.loadprof
    steps, mods, total = lp.steps or {}, lp.mods or {}, lp.total or 0
  end
  local p = function(s) DEFAULT_CHAT_FRAME:AddMessage(s) end
  p(string.format("|cff33b3ffUpsi|cffffffffUI|r load time: |cffffffff%.1f s|r from UpsiUI's first file to the world", total / 1000))
  for _, s in ipairs(steps) do p(string.format("   %6.0f ms  up to: %s", s[2], s[1])) end
  p("|cff33ffccslowest module starts:|r")
  for i = 1, math.min(12, table.getn(mods)) do p(string.format("   %6.0f ms  %s", mods[i][2], mods[i][1])) end
end

-- setup bootvar
pfUI.bootup = true

-- initialize saved variables
pfUI_playerDB = {}
pfUI_config = {}
pfUI_init = {}
pfUI_profiles = {}
pfUI_addon_profiles = {}
pfUI_cache = {}

-- localization
pfUI_locale = {}
pfUI_translation = {}

-- (25 Dec 2026, user: "move the old language files out too") the other languages are add-ons of their own that the game reads
-- only when asked (ondemand\UpsiUI_<lang>: api\translate.lua TL.Start; UpsiUI_Client: the game's own words for a client that is
-- not English). They came as 4.6 MB of plain text at every login before, thrown away again. What such a file holds:
--   "game"  locales_*: the client's own language, at once (PFUI_ALL_LOCALES: all, for the tests)
--   "text"  translations_* and octo*_*: the language picked in the options (pfUI.langpick); more words join its list
pfUI.LANGS = { deDE = 1, esES = 1, frFR = 1, huHU = 1, koKR = 1, ruRU = 1, zhCN = 1, zhTW = 1 }
function pfUI_LangFile(lang, kind, src)
  if kind == "game" then
    if GetLocale() ~= lang and not PFUI_ALL_LOCALES then return end
  elseif pfUI.langpick ~= lang then return end
  local t = pfUI_translation[lang]
  local fn, err = loadstring(src, "UpsiUI " .. lang)
  if fn then fn() else geterrorhandler()("UpsiUI " .. lang .. ": " .. tostring(err)) end
  -- (the list stays the same one: others hold on to it)
  local new = pfUI_translation[lang]
  if kind ~= "game" and t and new ~= t then
    for k, v in pairs(new) do if rawget(t, k) == nil then t[k] = v end end
    pfUI_translation[lang] = t
  end
end

-- initialize default variables
pfUI.cache = {}
pfUI.module = {}
pfUI.modules = {}
pfUI.skin = {}
pfUI.skins = {}
pfUI.environment = {}
pfUI.movables = {}
pfUI.version = {}
pfUI.hooks = {}
pfUI.env = {}

-- detect current addon path
pfUI.name = UpsiUI_Folder -- "pfUI" or "UpsiUI" (folder.lua)
pfUI.path = "Interface\\AddOns\\" .. UpsiUI_Folder

-- handle/convert media dir paths
pfUI.media = setmetatable({}, { __index = function(tab,key)
  local value = tostring(key)
  if strfind(value, "img:") then
    value = string.gsub(value, "img:", pfUI.path .. "\\img\\")
  elseif strfind(value, "font:") then
    value = string.gsub(value, "font:", pfUI.path .. "\\fonts\\")
  else
    value = UpsiUI_FixPaths(value) -- (another add-on may ask for "Interface\\AddOns\\pfUI\\...")
  end
  rawset(tab,key,value)
  return value
end})

-- cache client version
local _, _, _, client = GetBuildInfo()
client = client or 11200

-- detect client expansion
if client >= 20000 and client <= 20400 then
  pfUI.expansion = "tbc"
  pfUI.client = client
elseif client >= 30000 and client <= 30300 then
  pfUI.expansion = "wotlk"
  pfUI.client = client
else
  pfUI.expansion = "vanilla"
  pfUI.client = client
end

-- setup pfUI namespace
setmetatable(pfUI.env, {__index = getfenv(0)})

function pfUI:UpdateColors()
  if pfUI.expansion == "vanilla" then
    -- update table to get unknown colors and blue shamans for vanilla
    RAID_CLASS_COLORS = {
      ["WARRIOR"] = { r = 0.78, g = 0.61, b = 0.43, colorStr = "ffc79c6e" },
      ["MAGE"]    = { r = 0.41, g = 0.8,  b = 0.94, colorStr = "ff69ccf0" },
      ["ROGUE"]   = { r = 1,    g = 0.96, b = 0.41, colorStr = "fffff569" },
      ["DRUID"]   = { r = 1,    g = 0.49, b = 0.04, colorStr = "ffff7d0a" },
      ["HUNTER"]  = { r = 0.67, g = 0.83, b = 0.45, colorStr = "ffabd473" },
      ["SHAMAN"]  = { r = 0.14, g = 0.35, b = 1.0,  colorStr = "ff0070de" },
      ["PRIEST"]  = { r = 1,    g = 1,    b = 1,    colorStr = "ffffffff" },
      ["WARLOCK"] = { r = 0.58, g = 0.51, b = 0.79, colorStr = "ff9482c9" },
      ["PALADIN"] = { r = 0.96, g = 0.55, b = 0.73, colorStr = "fff58cba" },
    }

    RAID_CLASS_COLORS = setmetatable(RAID_CLASS_COLORS, { __index = function(tab,key)
      return { r = 0.6,  g = 0.6,  b = 0.6,  colorStr = "ff999999" }
    end})
  end
end

function pfUI:UpdateFonts()
  -- abort when config is not ready yet
  if not pfUI_config or not pfUI_config.global then return end

  -- load font configuration
  local default, tooltip, unit, unit_name, combat
  if pfUI_config.global.force_region == "1" and GetLocale() == "zhCN" and pfUI.expansion == "vanilla" then
    -- force locale compatible fonts (zhCN 1.12)
    default = "Fonts\\FZXHLJW.TTF"
    tooltip = "Fonts\\FZXHLJW.TTF"
    combat = "Fonts\\FZXHLJW.TTF"
    unit = "Fonts\\FZXHLJW.TTF"
    unit_name = "Fonts\\FZXHLJW.TTF"
  elseif pfUI_config.global.force_region == "1" and GetLocale() == "zhCN" and pfUI.expansion == "tbc" then
    -- force locale compatible fonts (zhCN 2.4.3)
    default = "Fonts\\ZYHei.ttf"
    tooltip = "Fonts\\ZYHei.ttf"
    combat = "Fonts\\ZYKai_C.ttf"
    unit = "Fonts\\ZYKai_T.ttf"
    unit_name = "Fonts\\ZYHei.ttf"
  elseif pfUI_config.global.force_region == "1" and GetLocale() == "zhTW" and pfUI.expansion == "vanilla" then
    -- force locale compatible fonts (zhTW 1.12)
    default = "Fonts\\FZXHLJW.ttf"
    tooltip = "Fonts\\FZXHLJW.ttf"
    combat = "Fonts\\FZXHLJW.ttf"
    unit = "Fonts\\FZXHLJW.ttf"
    unit_name = "Fonts\\FZXHLJW.ttf"
  elseif pfUI_config.global.force_region == "1" and GetLocale() == "zhTW" and pfUI.expansion == "tbc" then
    -- force locale compatible fonts (zhTW 2.4.3)
    default = "Fonts\\bHEI01B.ttf"
    tooltip = "Fonts\\bHEI01B.ttf"
    combat = "Fonts\\bHEI01B.ttf"
    unit = "Fonts\\bHEI01B.ttf"
    unit_name = "Fonts\\bHEI01B.ttf"
  elseif pfUI_config.global.force_region == "1" and GetLocale() == "koKR" then
    -- force locale compatible fonts (koKR)
    default = "Fonts\\2002.TTF"
    tooltip = "Fonts\\2002.TTF"
    combat = "Fonts\\2002.TTF"
    unit = "Fonts\\2002.TTF"
    unit_name = "Fonts\\2002.TTF"
  else
    -- use default entries
    default = pfUI.media[pfUI_config.global.font_default]
    tooltip = pfUI.media[pfUI_config.tooltip.font_tooltip]
    combat = pfUI.media[pfUI_config.global.font_combat]
    unit = pfUI.media[pfUI_config.global.font_unit]
    unit_name = pfUI.media[pfUI_config.global.font_unit_name]
  end

  -- write setting shortcuts
  pfUI.font_default = default
  pfUI.font_combat = combat
  pfUI.font_unit = unit
  pfUI.font_unit_name = unit_name

  -- skip setting fonts, keep blizzard defaults
  if pfUI_config.global.font_blizzard == "1" then
    return
  end

  -- set game constants
  STANDARD_TEXT_FONT = default
  DAMAGE_TEXT_FONT   = combat
  NAMEPLATE_FONT     = default
  UNIT_NAME_FONT     = unit_name

  -- set dropdown font to default size
  UIDROPDOWNMENU_DEFAULT_TEXT_HEIGHT = 11

  -- change default game font objects
  SystemFont:SetFont(default, 15)
  GameFontNormal:SetFont(default, 12)
  GameFontBlack:SetFont(default, 12)
  GameFontNormalSmall:SetFont(default, 11)
  GameFontNormalLarge:SetFont(default, 16)
  GameFontNormalHuge:SetFont(default, 20)
  NumberFontNormal:SetFont(default, 14, "OUTLINE")
  NumberFontNormalSmall:SetFont(default, 14, "OUTLINE")
  NumberFontNormalLarge:SetFont(default, 16, "OUTLINE")
  NumberFontNormalHuge:SetFont(default, 30, "OUTLINE")
  QuestTitleFont:SetFont(default, 18)
  QuestFont:SetFont(default, 13)
  QuestFontHighlight:SetFont(default, 14)
  ItemTextFontNormal:SetFont(default, 15)
  MailTextFontNormal:SetFont(default, 15)
  SubSpellFont:SetFont(default, 12)
  DialogButtonNormalText:SetFont(default, 16)
  ZoneTextFont:SetFont(default, 34, "OUTLINE")
  SubZoneTextFont:SetFont(default, 24, "OUTLINE")
  GameTooltipText:SetFont(tooltip, pfUI_config.tooltip.font_tooltip_size)
  GameTooltipTextSmall:SetFont(tooltip, pfUI_config.tooltip.font_tooltip_size)
  GameTooltipHeaderText:SetFont(tooltip, pfUI_config.tooltip.font_tooltip_size + 1)
  WorldMapTextFont:SetFont(default, 102, "THICK")
  InvoiceTextFontNormal:SetFont(default, 12)
  InvoiceTextFontSmall:SetFont(default, 12)
  CombatTextFont:SetFont(combat, 25)
  ChatFontNormal:SetFont(default, 13, pfUI_config.chat.text.outline == "1" and "OUTLINE")

  if TextStatusBarTextSmall then -- does not exist in koKR
    TextStatusBarTextSmall:SetFont(default, 12, "NORMAL")
  end
end

local translations
function pfUI:GetEnvironment()
  -- load api into environment
  for m, func in pairs(pfUI.api or {}) do
    pfUI.env[m] = func
  end

  if pfUI_config and pfUI_config.global and pfUI_config.global.language and not translations then
    local want = pfUI_config.global.language
    local lang = (pfUI.LANGS[want] or pfUI_translation[want]) and want or GetLocale()
    -- (25 Dec 2026) every text on the screen in that language (api\translate.lua); English: nothing runs
    local started, why = pcall(pfUI.lang.Start, lang)
    if not started then pfUI.Failed("translation did not start: " .. tostring(why), "translation") end
    pfUI.env.T = setmetatable(pfUI_translation[lang] or {}, { __index = function(tab,key)
      local value = tostring(key)
      if pfUI.lang.lang then return pfUI.lang.Tr(value) end
      rawset(tab,key,value)
      return value
    end})
    translations = true
    -- octo (4 Dec 2026, "superoptimize"): a session only ever reads one language: the chosen language, the client's own (L, game text) and English (fallback).
    -- The language is fixed until a reload, so the rest are dropped here for the collector.
    local keep = { [lang] = true, [GetLocale()] = true, enUS = true }
    for k in pairs(pfUI_translation) do if not keep[k] then pfUI_translation[k] = nil end end
    for k in pairs(pfUI_locale) do if not keep[k] then pfUI_locale[k] = nil end end
  end

  pfUI.env._G = getfenv(0)
  pfUI.env.C = pfUI_config
  pfUI.env.L = (pfUI_locale[GetLocale()] or pfUI_locale["enUS"])

  return pfUI.env
end

function pfUI:RegisterModule(name, a2, a3)
  if pfUI.module[name] then return end
  local hasv = type(a2) == "string"
  local func, version = hasv and a3 or a2, hasv and a2 or "vanilla:tbc:wotlk"

  -- check for client compatibility
  if not strfind(version, pfUI.expansion) then return end

  pfUI.module[name] = func
  table.insert(pfUI.modules, name)
  if not pfUI.bootup then
    pfUI:LoadModule(name)
  end
end

function pfUI:RegisterSkin(name, a2, a3)
  if pfUI.skin[name] then return end
  local hasv = type(a2) == "string"
  local func, version = hasv and a3 or a2, hasv and a2 or "vanilla:tbc:wotlk"

  -- check for client compatibility
  if not strfind(version, pfUI.expansion) then return end

  pfUI.skin[name] = func
  table.insert(pfUI.skins, name)
  if not pfUI.bootup then
    pfUI:LoadSkin(name)
  end
end

-- (26 Dec 2026, Лев: action bars there, but no map, no player frame, half the options and no red line) the report goes
-- through the chat window, and when that failed too, the error left the start-up loop: nothing after it ever started.
-- Now it is said the plain way then, and kept for /upsiui check.
pfUI.failed = {}
function pfUI.Failed(msg, what)
  table.insert(pfUI.failed, (what or "?") .. " - " .. string.sub(msg, 1, 400))
  local handler = geterrorhandler and geterrorhandler()
  if handler and pcall(handler, msg) then return end
  local cf = DEFAULT_CHAT_FRAME
  if cf then pcall(cf.octoLines or cf.HookAddMessage or cf.AddMessage, cf, "|cffcc3333ERROR: |cffff5555" .. msg) end
end

-- octo: a module or skin that errors while starting is reported in chat and
-- the others still start (one error used to stop every module after it)
local function Start(kind, name, fn)
  setfenv(fn, pfUI:GetEnvironment())
  -- (16 Nov 2026) the module starting, for the profiler's labels (modules\perf.lua)
  pfUI.loading = name
  local t0 = debugprofilestop and debugprofilestop()
  local ok, err = pcall(fn)
  if t0 then PFUI_LOADCLOCK.mods[kind .. " " .. tostring(name)] = (PFUI_LOADCLOCK.mods[kind .. " " .. tostring(name)] or 0) + debugprofilestop() - t0 end
  pfUI.loading = nil
  if not ok then pfUI.Failed("pfUI " .. kind .. " '" .. tostring(name) .. "' did not start: " .. tostring(err), kind .. " " .. tostring(name)) end
end

-- pfUI Octo's extra parts, as the installer's "Parts" tiles show them. Off = pfUI_config.disabled[mod] (the same switch
-- as the options' power dots) or the part's own setting. rec = in the installer's "Recommended" set.
-- { module or setting, title, line, icon }; set = { group, key, on value, off value }
pfUI.PARTS = {
  { mod = "meters", rec = true, "Meters", "Damage, healing and threat windows with full breakdowns.", "Ability_Marksmanship" },
  { mod = "sct", "Combat Text", "Your damage and heals scrolling round you and on nameplates.", "Spell_Fire_FlameBolt" },
  { mod = "swing", "Swing Timer", "Your swings and shots as bars, with Slam and twist marks.", "INV_Sword_04" },
  { mod = "cdm", rec = true, "CoolDownManager", "Your cooldowns on bars that glow when they are ready.", "INV_Misc_PocketWatch_01" },
  { mod = "dots", "OctoDoTs", "Every DoT and debuff on every mob, with timers.", "Spell_Shadow_AbominationExplosion" },
  { mod = "rinse", "OctoRinse", "One button to cure your group, boss by boss.", "Spell_Holy_DispelMagic" },
  { mod = "octototems", "OctoTotems", "Totem bars, sets, timers and smart heals for shamans.", "Spell_Nature_StoneSkinTotem" },
  { mod = "consumes", rec = true, "OctoConsumes", "Tells you which flask, food or oil is missing.", "INV_Potion_62" },
  { mod = "gear", "ItemRack", "Gear sets, slot buttons, a trinket queue and talent specs.", "INV_Chest_Plate06" },
  { mod = "octolazy", "OctoLazy", "Rolls by your rules, accepts invites, skips gossip.", "Spell_Holy_SealOfSalvation" },
  { mod = "auction", rec = true, "Auction House", "Fast searches, prices, shopping lists and a ledger.", "INV_Misc_Coin_01" },
  { mod = "mail", rec = true, "Mailbox", "Collect all that never stalls, many items in one go.", "INV_Letter_15" },
  { mod = "bagcategories", "Bag Categories", "Your bags sorted into groups: gear, food, herbs...", "INV_Misc_Bag_08" },
  { mod = "lootfilter", "Loot Filter", "Leaves the loot you never want behind.", "INV_Misc_Coin_02" },
  { set = { "autoloot", "enable", "1", "0" }, "Auto Loot", "Loots every corpse around you after a fight.", "INV_Misc_Bag_10_Blue" },
  { set = { "worldbuffs", "enable", "1", "0" }, rec = true, "World Buffs", "A countdown for Onyxia, Nefarian, Rend and Hakkar buffs.", "INV_Misc_Head_Dragon_01" },
  { set = { "mcrunes", "enable", "1", "0" }, "Molten Core Runes", "Says in raid chat who doused which rune, and asks after each boss.", "Spell_Frost_SummonWaterElemental" },
  { set = { "flight", "enable", "1", "0" }, rec = true, "Flight Timer", "How long your flight takes, as a bar.", "INV_Feather_01" },
  { set = { "appearance.worldmap", "transports", "1", "0" }, "Boats & Zeppelins", "Where every boat, zeppelin and the tram is on the map.", "INV_Misc_Map_01" },
  { set = { "raidtools", "show", "lead", "never" }, rec = true, "Raid Tools", "Ready check, pull timer and marks when you lead.", "Ability_Warrior_BattleShout" },
  { mod = "chat-whispers", "Whisper Window", "Your whispers in a window of their own, one tab each.", "INV_Scroll_03" },
  { mod = "demo", "Demo Mode", "Try every frame in a made-up raid, dungeon or battleground.", "INV_Misc_Key_03" },
  { mod = "art", "Art", "Crests and dragons on frames and nameplates.", "INV_Misc_Gem_Variety_01" },
}
-- the settings table of "a.b" (nil when missing)
local function PartGroup(path)
  local t = pfUI_config
  for part in string.gfind(path, "[^%.]+") do t = t and t[part] end
  return t
end
function pfUI.PartOn(p)
  if p.mod then return not (pfUI_config.disabled and pfUI_config.disabled[p.mod] == "1") end
  local g = PartGroup(p.set[1])
  return g and g[p.set[2]] ~= p.set[4] and true or false
end
function pfUI.SetPart(p, on)
  if p.mod then
    pfUI_config.disabled = pfUI_config.disabled or {}
    -- (combat text has an ON box of its own: the part picked again means it shows)
    if p.mod == "sct" and on and pfUI_config.disabled.sct == "1" and type(pfUI_config.sct) == "table" then
      pfUI_config.sct.enabled = true
      if type(pfUI_config.blizz) == "table" then pfUI_config.blizz.combattext = "0" end
    end
    pfUI_config.disabled[p.mod] = on and "0" or "1"
  else
    local g = PartGroup(p.set[1])
    if g then g[p.set[2]] = on and p.set[3] or p.set[4] end
  end
end
-- every extra part off: how a new character starts, and one whose settings were reset (24 Dec 2026, Bread: "instead of having
-- everything turned on from the start" - after a reset all of them were on)
function pfUI.PartsOff()
  for _, p in ipairs(pfUI.PARTS) do pfUI.SetPart(p, false) end
end

-- (20 Dec 2026, Morlitanan: "It says to keep our settings, but action bars are literally the only thing that was kept ...
-- is it possible to have just minor changes and keep layout, outfitter, aux, threatmeter, etc as it was?") Someone coming
-- from the original pfUI kept their settings, but every part of ours they had never seen started switched on on top.
-- Now they start with all of it off (pfUI.KeepOriginal), as a new character does; Home > Quick setup has it as a button.

-- settings written by the original pfUI and never by ours: none of our groups in them (asked before LoadConfig)
function pfUI.FromOriginal()
  if type(pfUI_config) ~= "table" or pfUI.api.isempty(pfUI_config) then return nil end
  if type(pfUI_init) == "table" and pfUI_init.wizardv2 then return nil end
  for _, g in ipairs({ "meters", "plates", "bagsocto", "mapstyle", "art", "gear" }) do
    if pfUI_config[g] ~= nil then return nil end
  end
  return type(pfUI_config.unitframes) == "table" or type(pfUI_config.global) == "table" or nil
end

-- a copy of the settings as they are, among the profiles (Settings > Profiles loads it)
function pfUI.KeepCopy(name)
  pfUI_profiles = pfUI_profiles or {}
  pfUI_profiles[name] = pfUI.api.CopyTable(pfUI_config)
end

-- everything we add to the original pfUI's looks: off. Settings the original has too are never touched here.
function pfUI.KeepOriginal()
  for _, p in ipairs(pfUI.PARTS) do pfUI.SetPart(p, false) end
  local c = pfUI_config
  local function Set(path, values)
    local g = PartGroup(path)
    if type(g) ~= "table" then return end
    for k, v in pairs(values) do g[k] = v end
  end
  Set("plates", { enable = "0", firstlook = "1" }) -- (firstlook: plates.lua would put our sizes over theirs once)
              -- pfUI's own nameplates
  Set("bagsocto", { enable = "0" })            -- pfUI's own bags
  Set("appearance", { charlook = "0" })        -- character window, spellbook, professions, honor
  Set("charframe", { enable = "0", others = "0", prof = "0" })
  Set("honor", { page = "0" })
  Set("range", { enable = "0" })
  Set("tooltip", { x_sources = "0", x_mobstats = "0", x_mobhits = "0", x_mobarmor = "0", x_mobresist = "0", x_ilvl = "0",
                   x_disenchant = "0", x_gather = "0", x_skin = "0", itemcount = "0", auracaster = "0" })
  Set("buffs", { cooldown_anim = "0" })
  Set("castbar.player", { showpush = "0", spellqueue = "0" })
  Set("castbar.target", { showpush = "0" })
  Set("castbar.focus", { showpush = "0" })
  Set("unitframes", { losfade = "0" })
  for _, u in pairs(type(c.unitframes) == "table" and c.unitframes or {}) do
    if type(u) == "table" and u.o_elite ~= nil then
      u.o_elite, u.o_stance, u.o_purge, u.o_selhl, u.o_cast, u.o_status = "none", "0", "0", "0", "0", "0"
    end
  end
  Set("panel", { arrow = "0", arrowon = "1" })
  c.setup = "original"
end

-- the options modules that start at login all the same (see the module loop below)
pfUI.DEFER_KEEP = {
  ["octo-options"] = true,        -- the options window itself
  ["castbar-options"] = true,     -- pfUI.castbarOcto: UI layouts and layout mode call it
  ["gear-options"] = true,        -- pfUI.gearOcto: gear, specs, layouts, cooldowns
  ["unitframes-options"] = true,  -- pfUI.ufOcto, pfUI.font_unit: layouts, layout mode, every frame's font
  ["sct-options"] = true,         -- /sct
  ["actionbar-options"] = true, ["buffs-options"] = true, ["minimap-options"] = true, -- set defaults at load
  ["plates-options"] = true,      -- pfUI.plates.OpenSection (the sidebar's Profiles entry and others)
  ["dots-options"] = true,        -- a named frame other code finds
}
-- start the options modules that waited (the first time the options window opens); true when any started
function pfUI.StartDeferred()
  local list = pfUI.deferred
  if not list or table.getn(list) == 0 then return false end
  pfUI.deferred = nil
  for _, m in ipairs(list) do pfUI:LoadModule(m) end
  return true
end

-- (22 Dec 2026, memory) a start function runs once: afterwards only "it is there" is kept, and its code can go
-- (pfUI.keepStarts: the tests start some of them again)
function pfUI:LoadModule(m)
  local fn = pfUI.module[m]
  if type(fn) ~= "function" then return end
  Start("module", m, fn)
  if not pfUI.keepStarts then pfUI.module[m] = true end
end

function pfUI:LoadSkin(s)
  local fn = pfUI.skin[s]
  if type(fn) ~= "function" then return end
  Start("skin", s, fn)
  if not pfUI.keepStarts then pfUI.skin[s] = true end
end

pfUI:SetScript("OnEvent", function()
  -- enforce color updates on each event
  pfUI:UpdateColors()

  -- make sure to initialize and set our fonts
  -- each time an addon got loaded but only
  -- when the config is already accessible
  if not pfUI.bootup then
    pfUI:UpdateFonts()
  end

  if event == "PLAYER_ENTERING_WORLD" then
    pfUI:UnregisterEvent("PLAYER_ENTERING_WORLD")
    pfUI_LoadMark("in the world")
    if pfUI.LoadReportSave then pfUI.LoadReportSave() end
    return
  end
  if arg1 == pfUI.name then
    pfUI_LoadMark("every file read (UpsiUI and UpsiQuest)")
    -- read pfUI version from .toc file
    local major, minor, fix = pfUI.api.strsplit(".", tostring(GetAddOnMetadata(pfUI.name, "Version")))
    pfUI.version.major = tonumber(major) or 1
    pfUI.version.minor = tonumber(minor) or 2
    pfUI.version.fix   = tonumber(fix)   or 0
    pfUI.version.string = pfUI.version.major .. "." .. pfUI.version.minor .. "." .. pfUI.version.fix

    -- octo edition version: kept apart from "Version" (the upstream base), which
    -- updatenotify broadcasts to other pfUI users
    pfUI.version.octo = GetAddOnMetadata(pfUI.name, "X-Octo-Version") or "0"

    -- octo (6 Nov 2026, "attempt to index global 'pfUI_init' (a nil value)" in firstrun / updatenotify): a
    -- saved variable that came back empty (a damaged saved variables file) is made again, never nil
    pfUI_init = pfUI_init or {}
    pfUI_config = pfUI_config or {}
    pfUI_cache = pfUI_cache or {}
    pfUI_profiles = pfUI_profiles or {}
    pfUI_playerDB = pfUI_playerDB or {}
    pfUI_addon_profiles = pfUI_addon_profiles or {}

    -- octo: /pfprof (profiler.lua) times pfUI's scripts while it is on
    if pfUI.prof then pfUI.prof.Init() end
    -- (while measuring: which module made a frame, modules\perf.lua)
    if pfUI.perf then pfUI.perf.NoteFrames() end

    -- use the "Octo" profile (env/octo.lua) on a fresh install
    -- (3 Dec 2026) pfUI.freshInstall: a character that never had pfUI. New features start on only there
    -- (pfUI:UpdateConfigOptIn, modules\octo-new.lua); where pfUI was set up already they start off.
    pfUI.freshInstall = pfUI.api.isempty(pfUI_init) and pfUI.api.isempty(pfUI_config) and true or nil
    if pfUI.freshInstall then
      pfUI_config = pfUI.octo.Profile()
    end

    -- (20 Dec 2026, Morlitanan) from the original pfUI: their settings kept as a profile, our extras off. What our
    -- one-time fixes below would change of theirs (micro menu, buff finding, the bar under the map) stays theirs.
    local original, own = not pfUI.freshInstall and pfUI.FromOriginal(), nil
    if original then
      pfUI.fromOriginal = true
      pcall(pfUI.KeepCopy, "My old pfUI (" .. (UnitName("player") or "?") .. ")")
      local panel, uf = pfUI_config.panel, pfUI_config.unitframes
      own = { micro = type(panel) == "table" and type(panel.micro) == "table" and panel.micro.enable or "0",
              buffs = type(uf) == "table" and uf.buffdetect or "0" }
      -- (their raid mark's place and size: LoadConfig moves the old default once)
      if type(pfUI_config.nameplates) == "table" then pfUI_config.nameplates.raidiconabove = "1" end
    end

    pfUI.KeepSkin(pfUI_cache, pfUI.freshInstall, original)

    pfUI:LoadConfig()
    pfUI:MigrateConfig()
    pfUI:UpdateFonts()

    if original then
      pfUI.KeepOriginal()
      pfUI_config.panel.micro.enable, pfUI_config.panel.bagbar.enable = own.micro, own.micro
      pfUI_config.unitframes.buffdetect = own.buffs
      pfUI_config.mapstyle.barback = "1"
      local say = CreateFrame("Frame")
      say:RegisterEvent("PLAYER_ENTERING_WORLD")
      say:SetScript("OnEvent", function()
        this:UnregisterAllEvents()
        DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r: your pfUI setup is kept as it was, and every extra is off. "
          .. "Add the ones you like: |cffffffff/upsiui|r > Home > Quick setup > |cffffffffPick parts|r.")
      end)
    end

    -- (24 Dec 2026, user: pfUI Octo becomes UpsiUI) said once per account to those who knew the old name
    if not pfUI_cache.upsiui then
      pfUI_cache.upsiui = 1
      if not pfUI.freshInstall and not original then
        local say = CreateFrame("Frame")
        say:RegisterEvent("PLAYER_ENTERING_WORLD")
        say:SetScript("OnEvent", function()
          this:UnregisterAllEvents()
          DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r: pfUI Octo is now called UpsiUI. "
            .. "Your settings are unchanged, and |cffffffff/pfui|r still opens the options (|cffffffff/upsiui|r too).")
        end)
      end
    end

    -- (15 Dec 2026, user: players find it "overwhelming ... maybe have all modules turned off ... unless they choose
    -- otherwise in the setup") a brand-new character starts with every extra part (pfUI.PARTS) off: the core UI only.
    -- The installer's "Parts" step turns them on (Minimal / Recommended / Everything or one by one).
    if pfUI.freshInstall then
      pfUI.PartsOff()
    end

    -- load modules
    -- (26 Nov 2026, user: "1 and 2 do it amazingly" - Wolfahrt's /pfload: 1.2 s of module starts) an options page's module
    -- only registers its pages: it starts the first time the options window opens (pfUI.StartDeferred), not at login.
    -- Kept at login: the options shell and the pages whose code other modules call at run time or that set defaults.
    pfUI.deferred = {}
    for _, m in pairs(this.modules) do
      -- (chat-whispers always starts: the new chat is built on it; switched off it stays quiet - WH.Quiet)
      if m == "chat-whispers" or not ( pfUI_config["disabled"] and pfUI_config["disabled"][m]  == "1" ) then
        if string.find(m, "%-options$") and not pfUI.DEFER_KEEP[m] and not pfUI.nodefer then
          table.insert(pfUI.deferred, m)
        else
          pfUI:LoadModule(m)
        end
      end
    end

    pfUI_LoadMark("modules started")
    -- load skins
    for _, s in pairs(this.skins) do
      if not ( pfUI_config["disabled"] and pfUI_config["disabled"]["skin_" .. s]  == "1" ) then
        pfUI:LoadSkin(s)
      end
    end
    pfUI_LoadMark("skins started")

    pfUI.bootup = nil
  end
end)

pfUI.backdrop = {
  bgFile = "Interface\\BUTTONS\\WHITE8X8", tile = false, tileSize = 0,
  edgeFile = "Interface\\BUTTONS\\WHITE8X8", edgeSize = 1,
  insets = {left = -1, right = -1, top = -1, bottom = -1},
}
pfUI.backdrop_no_top = pfUI.backdrop

pfUI.backdrop_thin = {
  bgFile = "Interface\\BUTTONS\\WHITE8X8", tile = false, tileSize = 0,
  edgeFile = "Interface\\BUTTONS\\WHITE8X8", edgeSize = 1,
  insets = {left = 0, right = 0, top = 0, bottom = 0},
}

pfUI.backdrop_hover = {
  edgeFile = "Interface\\BUTTONS\\WHITE8X8", edgeSize = 24,
  insets = {left = -1, right = -1, top = -1, bottom = -1},
}

pfUI.backdrop_shadow = {
  edgeFile = pfUI.media["img:glow2"], edgeSize = 8,
  insets = {left = 0, right = 0, top = 0, bottom = 0},
}

pfUI.backdrop_blizz_bg = {
  bgFile =  "Interface\\BUTTONS\\WHITE8X8", tile = true, tileSize = 8,
  insets = { left = 3, right = 3, top = 3, bottom = 3 }
}

pfUI.backdrop_blizz_border = {
  edgeFile = pfUI.media["img:border_blizz"], edgeSize = 6,
  insets = { left = 3, right = 3, top = 3, bottom = 3 }
}

pfUI.backdrop_blizz_full = {
  bgFile =  "Interface\\BUTTONS\\WHITE8X8", tile = true, tileSize = 8,
  edgeFile = pfUI.media["img:border_blizz"], edgeSize = 6,
  insets = { left = 3, right = 3, top = 3, bottom = 3 }
}

message = function(msg)
  DEFAULT_CHAT_FRAME:AddMessage("|cffcccc33INFO: |cffffff55" .. ( msg or "nil" ))
end
print = print or message

error = function(msg)
  if PF_DEBUG_MODE then message(debugstack()) end
  -- (20 Dec 2026) "C stack overflow" names no file: the first time in a session, say which files were running
  if msg == "C stack overflow" and not PFUI_CSTACK_SAID and debugstack then
    PFUI_CSTACK_SAID = true
    local ok, st = pcall(debugstack, 2, 12, 4)
    if ok and st then DEFAULT_CHAT_FRAME:AddMessage("|cffcc3333C stack overflow, from:|r " .. string.sub(st, 1, 900)) end
  end
  if string.find(msg, "AddOns\\" .. UpsiUI_Folder .. "\\", 1, true) then
    DEFAULT_CHAT_FRAME:AddMessage("|cffcc3333ERROR: |cffff5555".. (msg or "nil" ))
  elseif not pfUI_config or (pfUI_config.global and pfUI_config.global.errors == "1") then
    DEFAULT_CHAT_FRAME:AddMessage("|cffcc3333ERROR: |cffff5555".. (msg or "nil" ))
  end
end
seterrorhandler(error)

function pfUI.SetupCVars()
  ClearTutorials()
  TutorialFrame_HideAllAlerts()

  ConsoleExec("CameraDistanceMaxFactor 5")

  SetCVar("autoSelfCast", "1")
  SetCVar("profanityFilter", "0")

  MultiActionBar_ShowAllGrids()
  ALWAYS_SHOW_MULTIBARS = "1"

  SHOW_BUFF_DURATIONS = "1"
  QUEST_FADING_DISABLE = "1"
  NAMEPLATES_ON = "1"
  SIMPLE_CHAT = "0"

  SHOW_COMBAT_TEXT = "1"
  COMBAT_TEXT_SHOW_LOW_HEALTH_MANA = "1"
  COMBAT_TEXT_SHOW_AURAS = "1"
  COMBAT_TEXT_SHOW_AURA_FADE = "1"
  COMBAT_TEXT_SHOW_COMBAT_STATE = "1"
  COMBAT_TEXT_SHOW_DODGE_PARRY_MISS = "1"
  COMBAT_TEXT_SHOW_RESISTANCES = "1"
  COMBAT_TEXT_SHOW_REPUTATION = "1"
  COMBAT_TEXT_SHOW_REACTIVES = "1"
  COMBAT_TEXT_SHOW_FRIENDLY_NAMES = "1"
  COMBAT_TEXT_SHOW_COMBO_POINTS = "1"
  COMBAT_TEXT_SHOW_MANA = "1"
  COMBAT_TEXT_FLOAT_MODE = "1"
  COMBAT_TEXT_SHOW_HONOR_GAINED = "1"
  UIParentLoadAddOn("Blizzard_CombatText")
end
