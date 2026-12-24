if UpsiUI_Skip then return end -- pfUI Octo: SuperCleveRoidMacros built in (20 Nov 2026, user: "merge the SCRM into this version so it works
-- across all it will fetch over any you had and just carry on working"). tools\Sync-SCRM.ps1 copies it here with
-- a guard line on every file. This copy steps aside when:
--   - another macro add-on is switched on: a separate SuperCleveRoidMacros (any folder name with "cleveroid"),
--     CleverMacro or Roid-Macros. It loads after pfUI, so both would run. A separate SuperCleveRoidMacros has its
--     settings copied into pfUI and is switched off for the next login, once (modules\thirdparty-vanilla.lua);
--     CleverMacro and Roid-Macros are left running;
--   - the client has no ClassicAPI 1.15.8 or newer: SuperCleveRoidMacros cannot finish loading without it.
-- (21 Nov 2026, Lobo: with the separate SuperCleveRoidMacros on, "latest version wont load ... i turned off the
-- original Supercleveroid and it solved it" - both copies had run, sharing one CleveRoids table.) A copy counts as on
-- when it is enabled; only a game's outright "cannot load" (loadable false / 0) leaves it out - a missing answer no
-- longer does. Both the add-on list and the two usual names are asked.
-- (3 Dec 2026, user: "make sure people with SCRM or other addons their addons just carry over seamlessly") any macro
-- add-on that reads [conditions] in /cast counts: a separate SuperCleveRoidMacros / CleveRoidMacros, CleverMacro (Bezz:
-- with both running, Shift never worked) and Roid-Macros. Ours steps aside and theirs runs as it always did.
function pfUIOctoSCRMMacroAddon(lowerName)
  local n = string.gsub(lowerName or "", "[%s%-_]", "")
  return (string.find(n, "cleveroid", 1, true) or string.find(n, "clevermacro", 1, true) or string.find(n, "roidmacro", 1, true)) and true or false
end
local function pfUIOctoSCRMOn(name, enabled, loadable)
  if not name or not enabled or enabled == 0 then return false end
  if loadable == false or loadable == 0 then return false end
  local n = string.lower(name)
  return n ~= "pfui" and pfUIOctoSCRMMacroAddon(n) or false
end
pfUIOctoSCRMOn_ = pfUIOctoSCRMOn
local function pfUIOctoSCRMOther()
  if type(GetAddOnInfo) ~= "function" then return nil end
  for _, known in ipairs({ "SuperCleveRoidMacros", "CleveRoidMacros", "CleverMacro", "Roid-Macros" }) do
    local ok, name, _, _, enabled, loadable = pcall(GetAddOnInfo, known)
    if ok and pfUIOctoSCRMOn(name, enabled, loadable) then return name end
  end
  if type(GetNumAddOns) ~= "function" then return nil end
  local count = GetNumAddOns()
  if type(count) ~= "number" then return nil end
  for i = 1, count do
    local name, _, _, enabled, loadable = GetAddOnInfo(i)
    if pfUIOctoSCRMOn(name, enabled, loadable) then return name end
  end
  return nil
end
-- (safety net) another macro add-on that loads anyway after ours: chat asks for a /reload, after which ours steps
-- aside (the two must never stay mixed); modules\thirdparty-vanilla.lua says it
if type(CreateFrame) == "function" then
  local watch = CreateFrame("Frame")
  watch:RegisterEvent("ADDON_LOADED")
  watch:SetScript("OnEvent", function()
    if not pfUIOctoSCRM or type(arg1) ~= "string" then return end
    local n = string.lower(arg1)
    if n == "pfui" or not pfUIOctoSCRMMacroAddon(n) then return end
    -- (3 Dec 2026) theirs is kept: after a /reload ours sees it switched on and steps aside
    pfUIOctoSCRMClash = arg1
  end)
end
-- (3 Dec 2026) the settings copied from a separate SuperCleveRoidMacros (modules\thirdparty-vanilla.lua) are put
-- back when pfUI's saved file came up without them - before its own files read them (this frame is made first)
function pfUIOctoSCRMImport()
  local imp = type(pfUI_cache) == "table" and pfUI_cache.scrmImport
  if type(imp) ~= "table" then return end
  local have = rawget(_G, "CleveRoidMacros")
  if type(imp.macros) == "table" and (type(have) ~= "table" or next(have) == nil) then CleveRoidMacros = imp.macros end
  pfUI_cache.scrmImport = nil
end
if type(CreateFrame) == "function" then
  local imp = CreateFrame("Frame")
  imp:RegisterEvent("ADDON_LOADED")
  imp:SetScript("OnEvent", function()
    if arg1 ~= UpsiUI_Folder or not pfUIOctoSCRM then return end
    pfUIOctoSCRMImport()
  end)
end
pfUIOctoSCRMStandalone = pfUIOctoSCRMOther()
-- (20 Dec 2026, Lurtzimus, Initial D: "scrm\Utility.lua:81: attempt to call global 'GetUnitGUID' (a nil value)" on every
-- mouseover) nampower was not loaded (its line gone from dlls.txt): SuperCleveRoidMacros only prints a warning then and
-- runs on half dead. GetUnitGUID came with nampower 3.0, the oldest it works with.
pfUIOctoSCRMNoNampower = type(GetUnitGUID) ~= "function"
pfUIOctoSCRMReady = type(CLASSIC_API_VERSION) == "number" and CLASSIC_API_VERSION >= 11508 and not pfUIOctoSCRMNoNampower
if pfUIOctoSCRMStandalone then
  pfUIOctoSCRMWhy = "the separate " .. pfUIOctoSCRMStandalone .. " is switched on"
elseif not (type(CLASSIC_API_VERSION) == "number" and CLASSIC_API_VERSION >= 11508) then
  pfUIOctoSCRMWhy = "it needs ClassicAPI 1.15.8 or newer"
elseif pfUIOctoSCRMNoNampower then
  pfUIOctoSCRMWhy = "nampower is not loaded (or older than 3.0)"
  -- said once at login: macros with [conditions] stop working without it, and nothing else tells why
  if type(CreateFrame) == "function" then
    local say = CreateFrame("Frame")
    say:RegisterEvent("PLAYER_LOGIN")
    say:SetScript("OnEvent", function()
      this:UnregisterAllEvents()
      local cfg = rawget(_G, "pfUI_config")
      if type(cfg) == "table" and type(cfg.disabled) == "table" and cfg.disabled.scrm == "1" then return end
      DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r: the game started without |cffff6060nampower|r, so macros with "
        .. "[conditions] are off. Close the game, run the Octo Installer, check that nampower.dll is in dlls.txt, and "
        .. "start the game through the launcher.")
    end)
  end
else
  pfUIOctoSCRMWhy = nil
end
pfUIOctoSCRMSkip = pfUIOctoSCRMWhy ~= nil
pfUIOctoSCRM = not pfUIOctoSCRMSkip
-- (20 Nov 2026, STAB: one of its files stopped part way while loading) the first error from these files while
-- they load is noted for scrm\check.lua, which puts the game's own error handler back afterwards
-- (23 Nov 2026, DaddyWeeds: "Second error ... none seen") only these files run between here and check.lua, so ANY error
-- counts: Lua 5.0 cuts long file names to "...ns\Tooltip\Generic.lua:12:", which dropped the "scrm" this looked for.
if pfUIOctoSCRM and type(geterrorhandler) == "function" and type(seterrorhandler) == "function" then
  pfUIOctoSCRMHandler = geterrorhandler() or false
  pfUIOctoSCRMCatch = function(msg)
    if not pfUIOctoSCRMLoadErr and type(msg) == "string" then pfUIOctoSCRMLoadErr = msg end
    if pfUIOctoSCRMHandler then return pfUIOctoSCRMHandler(msg) end
  end
  seterrorhandler(pfUIOctoSCRMCatch)
end
-- (23 Nov 2026, DaddyWeeds: "I cant move the spells on the action bar") a copy switched off by check.lua left its
-- replacements in place: its PickupAction calls CleveRoids.ClearSlot from the file that had not loaded, so every drag
-- off a bar errored before the game's own PickupAction. Noted here, before any of its files: the game's functions and
-- slash commands, and every frame its files make (CreateFrame is wrapped until check.lua), so a broken copy can be
-- taken out completely (check.lua pfUIOctoSCRMUndo).
if pfUIOctoSCRM then
  pfUIOctoSCRMBefore = {}
  for k, v in pairs(_G) do
    if type(v) == "function" then pfUIOctoSCRMBefore[k] = v end
  end
  pfUIOctoSCRMSlashBefore = {}
  if type(SlashCmdList) == "table" then
    for k, v in pairs(SlashCmdList) do pfUIOctoSCRMSlashBefore[k] = v end
  end
  pfUIOctoSCRMFrames = {}
  -- (wrapped once: run again, it keeps the game's own)
  if type(CreateFrame) == "function" and CreateFrame ~= pfUIOctoSCRMWrap then
    pfUIOctoSCRMCreateFrame = CreateFrame
    pfUIOctoSCRMWrap = function(a, b, c, d)
      local f = pfUIOctoSCRMCreateFrame(a, b, c, d)
      if pfUIOctoSCRMFrames and f then table.insert(pfUIOctoSCRMFrames, f) end
      return f
    end
    CreateFrame = pfUIOctoSCRMWrap
  end
end
