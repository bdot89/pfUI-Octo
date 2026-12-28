-- SuperCleveRoidMacros built in (20 Nov 2026, user: "merge the SCRM into this version so it works across all it will
-- fetch over any you had and just carry on working"): scrm\ from tools\Sync-SCRM.ps1, guarded; pfUI's bars leave
-- its macros to it; a separate copy is switched off once.
local ok = octo_ok
local DIR = "."
local function read(p)
  local h = io.open(DIR .. "/" .. p, "rb")
  if not h then return nil end
  local s = h:read("*a")
  h:close()
  return s
end

-- the test client has no ClassicAPI: the copy stays out of the way
ok(pfUIOctoSCRMSkip == true and string.find(pfUIOctoSCRMWhy or "", "ClassicAPI", 1, true) ~= nil,
  "no ClassicAPI 1.15.8: the built-in SuperCleveRoidMacros steps aside (" .. tostring(pfUIOctoSCRMWhy) .. ")")
ok(rawget(_G, "CleveRoids") == nil and rawget(_G, "SRCM_LOADED") ~= true and not (pfUI.bars and pfUI.bars.skip_macro), "and none of it ran: the bars still read macros")

-- the guard's choices
do
  local guard = read("scrm/guard.lua")
  local keep = { GetNumAddOns = _G.GetNumAddOns, GetAddOnInfo = _G.GetAddOnInfo, v = rawget(_G, "CLASSIC_API_VERSION") }
  local list = {}
  _G.GetNumAddOns = function() return table.getn(list) end
  _G.GetAddOnInfo = function(i) local a = list[i] return a[1], a[1], "", a[2], a[3] end
  -- (check.lua puts CreateFrame and the error handler back in the game; here each run does)
  local wrapped
  local function Run()
    local cf, eh = CreateFrame, geterrorhandler and geterrorhandler()
    assert(loadstring(guard))()
    wrapped = CreateFrame ~= cf
    if wrapped and pfUIOctoSCRMFrames then
      local f = CreateFrame("Frame")
      wrapped = pfUIOctoSCRMFrames[1] == f
    end
    CreateFrame, pfUIOctoSCRMWrap = cf, nil
    if eh and seterrorhandler then seterrorhandler(eh) end
  end
  rawset(_G, "CLASSIC_API_VERSION", 11508)
  list = { { "pfUI", 1, 1 }, { "Cursive", 1, 1 } }
  Run()
  ok(pfUIOctoSCRM and not pfUIOctoSCRMSkip, "ClassicAPI 1.15.8 and no other copy: ours runs")
  ok(wrapped and type(pfUIOctoSCRMBefore) == "table" and pfUIOctoSCRMBefore.GetNumAddOns == _G.GetNumAddOns,
    "and the game's functions are noted first, and the frames its files make")
  -- (20 Dec 2026, Lurtzimus) nampower not loaded: no half-dead copy calling GetUnitGUID on every mouseover
  local gug = _G.GetUnitGUID
  _G.GetUnitGUID = nil
  Run()
  ok(pfUIOctoSCRMSkip and not pfUIOctoSCRMReady and string.find(pfUIOctoSCRMWhy or "", "nampower", 1, true), "no nampower: ours steps aside and says why")
  _G.GetUnitGUID = gug
  list = { { "pfUI", 1, 1 }, { "SuperCleveRoidMacros-main", 1, 1 } }
  Run()
  ok(pfUIOctoSCRMSkip and pfUIOctoSCRMStandalone == "SuperCleveRoidMacros-main", "a separate copy (any folder name) is on: ours steps aside")
  list = { { "pfUI", 1, 1 }, { "SuperCleveRoidMacros", nil, 1 } }
  Run()
  ok(pfUIOctoSCRM, "a separate copy switched off does not count")
  rawset(_G, "CLASSIC_API_VERSION", 11507)
  list = {}
  Run()
  ok(pfUIOctoSCRMSkip and not pfUIOctoSCRMReady, "ClassicAPI older than 1.15.8: steps aside")
  -- (21 Nov 2026, Lobo: both copies ran with the separate one on) enabled is enough to count; only an outright
  -- "cannot load" leaves it out
  local On = pfUIOctoSCRMOn_
  ok(On and On("SuperCleveRoidMacros", 1, nil) and On("SuperCleveRoidMacros", true, true) and not On("SuperCleveRoidMacros", nil, 1)
    and not On("SuperCleveRoidMacros", 1, false) and not On("pfUI", 1, 1) and not On("Cursive", 1, 1),
    "a separate copy counts when enabled, even without a 'loadable' answer")
  ok(On("CleverMacro", 1, 1) and On("Roid-Macros", 1, 1) and On("CleveRoidMacros", 1, 1) and not On("pfQuest", 1, 1),
    "CleverMacro and Roid-Macros count too: ours steps aside for them")
  rawset(_G, "CLASSIC_API_VERSION", 11508)
  list = { { "pfUI", 1, 1 }, { "SuperCleveRoidMacros", 1, nil } }
  Run()
  ok(pfUIOctoSCRMSkip and pfUIOctoSCRMStandalone == "SuperCleveRoidMacros", "so ours steps aside for it")
  rawset(_G, "CLASSIC_API_VERSION", keep.v)
  _G.GetNumAddOns, _G.GetAddOnInfo = keep.GetNumAddOns, keep.GetAddOnInfo
  Run()
end

-- the copy: every file guarded, the patches in, the .toc loads it with its saved variables
do
  local xml = read("scrm/scrm.xml") or ""
  local n, bad = 0, {}
  for f in string.gfind(xml, 'Script file="([^"]+)"') do
    if f ~= "guard.lua" and f ~= "check.lua" then
      n = n + 1
      local src = read("scrm/" .. string.gsub(f, "\\", "/")) or ""
      if string.sub(src, 1, 33) ~= "if pfUIOctoSCRMSkip then return e" then table.insert(bad, f) end
    end
  end
  ok(n > 30 and table.getn(bad) == 0, "every built-in SuperCleveRoidMacros file starts with the guard (" .. n .. " files, "
    .. table.concat(bad, ", ") .. ")")
  local core, init = read("scrm/Core.lua") or "", read("scrm/Init.lua") or ""
  ok(string.find(core, 'pfUIOctoSCRM and arg1 == UpsiUI_Folder', 1, true) and string.find(core, "if not pfUIOctoSCRM then pcall(DisableAddOn", 1, true)
    and string.find(core, 'pfUIOctoSCRM and addon == UpsiUI_Folder', 1, true), "it starts on UpsiUI's load and never switches UpsiUI off")
  ok(string.find(init, "and not pfUIOctoSCRM then", 1, true), "no folder-name warning about UpsiUI's macrotweak")
  local toc = read("pfUI.toc") or ""
  ok(string.find(toc, "scrm\\scrm.xml", 1, true) and string.find(toc, "CleveRoidMacros, CleveRoids_LearnedDurations", 1, true),
    "pfUI.toc loads it and keeps its saved variables")
  ok(read("scrm/LICENSE-SuperCleveRoidMacros") ~= nil, "its licence goes with it")
  -- (20 Nov 2026, STAB: "scrm\Core.lua:5312: attempt to call field 'IndexActionSlot' (a nil value)" over and over)
  -- check.lua runs last: a copy that did not load fully is switched off and says what is missing, once
  local last
  for f in string.gfind(xml, 'Script file="([^"]+)"') do last = f end
  ok(last == "check.lua", "check.lua is the last file it loads")
  do
    local keep = { skip = rawget(_G, "pfUIOctoSCRMSkip"), on = rawget(_G, "pfUIOctoSCRM"), cr = rawget(_G, "CleveRoids"),
      broken = rawget(_G, "pfUIOctoSCRMBroken") }
    local unreg = 0
    rawset(_G, "pfUIOctoSCRMSkip", false)
    rawset(_G, "pfUIOctoSCRM", true)
    rawset(_G, "CleveRoids", { Frame = { UnregisterAllEvents = function() unreg = unreg + 1 end } })
    -- (23 Nov 2026, DaddyWeeds: "I cant move the spells on the action bar") what guard.lua noted before its files ran
    -- is put back: its PickupAction (which called a function from the file that did not load), slash commands, frames
    local keepPick, keepSlash = rawget(_G, "PickupAction"), {}
    SlashCmdList = SlashCmdList or {}
    for k, v in pairs(SlashCmdList) do keepSlash[k] = v end
    local gamePick, gameCast = function() return "game" end, function() return "game cast" end
    local fr = { ev = 1, shown = 1 }
    function fr:UnregisterAllEvents() self.ev = nil end
    function fr:SetScript() end
    function fr:Hide() self.shown = nil end
    local before = {}
    for k, v in pairs(_G) do if type(v) == "function" then before[k] = v end end
    before.PickupAction = gamePick
    pfUIOctoSCRMBefore = before
    pfUIOctoSCRMSlashBefore = { CAST = gameCast }
    pfUIOctoSCRMFrames = { fr }
    _G.PickupAction = function() error("CleveRoids.ClearSlot is nil") end
    SlashCmdList.CAST, SlashCmdList.CLEVEROID = function() end, function() end
    rawset(_G, "SRCM_LOADED", true)
    assert(loadfile("scrm/check.lua"))()
    ok(string.find(tostring(pfUIOctoSCRMBroken), "IndexActionSlot", 1, true) and unreg == 1 and pfUIOctoSCRMSkip == true,
      "half loaded: switched off, its events stopped, the missing parts named (" .. tostring(pfUIOctoSCRMBroken) .. ")")
    ok(_G.PickupAction == gamePick and SlashCmdList.CAST == gameCast and SlashCmdList.CLEVEROID == nil,
      "half loaded: the game's PickupAction and /cast are back, its own /cleveroid gone")
    ok(fr.ev == nil and fr.shown == nil and rawget(_G, "SRCM_LOADED") == nil and pfUIOctoSCRMBefore == nil,
      "half loaded: its frames stop listening, its loaded flag is off, the notes are freed")
    _G.PickupAction = keepPick
    for k in pairs(SlashCmdList) do SlashCmdList[k] = nil end
    for k, v in pairs(keepSlash) do SlashCmdList[k] = v end
    local full = {}
    for _, n in ipairs(pfUIOctoSCRMNEED) do full[n] = function() end end
    ok(pfUIOctoSCRMCheck(full) == nil, "fully loaded: nothing missing")
    rawset(_G, "pfUIOctoSCRMSkip", keep.skip)
    rawset(_G, "pfUIOctoSCRM", keep.on)
    rawset(_G, "CleveRoids", keep.cr)
    rawset(_G, "pfUIOctoSCRMBroken", keep.broken)
  end
end

-- (Wolfahrt, 20 Nov 2026: "the newest SCRM does not work with this version of PFui") pfUI's bars stop reading
-- its macros, and a scan made before it loaded is dropped
do
  local S = pfUI.scrm
  ok(S and S.Apply and S.Login, "UpsiUI's side of it is there")
  if S and pfUI.bars then
    local keepSkip, keepFlag = pfUI.bars.skip_macro, rawget(_G, "SRCM_LOADED")
    pfUI.bars.skip_macro = nil
    local b
    for _, button in pairs(pfUI.bars.buttons or {}) do b = button break end
    if b then b.spellslot = 5 end
    rawset(_G, "SRCM_LOADED", true)
    S.Apply()
    ok(pfUI.bars.skip_macro and (not b or b.spellslot == nil), "with it loaded the bars leave macros to it")
    -- (3 Dec 2026) a separate SuperCleveRoidMacros: its settings are copied into pfUI, then it is switched off, once;
    -- CleverMacro is left running
    local off = 0
    local keep = { d = _G.DisableAddOn, s = rawget(_G, "pfUIOctoSCRMStandalone"), r = rawget(_G, "pfUIOctoSCRMReady"),
                   t = pfUI_cache.scrmTakeover, m = rawget(_G, "CleveRoidMacros"), on = rawget(_G, "pfUIOctoSCRM") }
    _G.DisableAddOn = function() off = off + 1 end
    rawset(_G, "pfUIOctoSCRMReady", true)
    rawset(_G, "pfUIOctoSCRMStandalone", "CleverMacro")
    pfUI_cache.scrmTakeover = nil
    S.Login()
    ok(off == 0, "CleverMacro is left running")
    rawset(_G, "pfUIOctoSCRMStandalone", "SuperCleveRoidMacros")
    rawset(_G, "CleveRoidMacros", { realtime = 1, nested = { a = 2 } })
    S.Login()
    S.Login()
    local imp = pfUI_cache.scrmImport
    ok(off == 1 and pfUI_cache.scrmTakeover == "SuperCleveRoidMacros" and imp and imp.macros and imp.macros.nested.a == 2
      and imp.macros ~= CleveRoidMacros, "their SuperCleveRoidMacros settings are copied, then it is switched off once (" .. off .. ")")
    -- next login: pfUI's file came up empty - the copy goes back before SCRM reads it
    rawset(_G, "CleveRoidMacros", nil)
    pfUIOctoSCRMImport()
    ok(type(CleveRoidMacros) == "table" and CleveRoidMacros.realtime == 1 and pfUI_cache.scrmImport == nil,
      "the copied settings are put back when UpsiUI's saved file has none")
    pfUI_cache.scrmImport = { macros = { realtime = 9 } }
    pfUIOctoSCRMImport()
    ok(CleveRoidMacros.realtime == 1, "settings already there are kept")
    rawset(_G, "CleveRoidMacros", keep.m)
    _G.DisableAddOn = keep.d
    rawset(_G, "pfUIOctoSCRMStandalone", keep.s)
    rawset(_G, "pfUIOctoSCRMReady", keep.r)
    pfUI_cache.scrmTakeover = keep.t
    pfUI.bars.skip_macro = keepSkip
    rawset(_G, "SRCM_LOADED", keepFlag)
  end
end

-- (3 Dec 2026, Bezz: "[mod:shift,@cursor] Rain of Fire; Shadowburn" never cast Rain of Fire) CleverMacro's @cursor
-- is SCRM's [cursor] modifier, not a unit; the patch is in Core.lua and in tools\Sync-SCRM.ps1 so a new sync keeps it
do
  local core, sync = read("scrm/Core.lua") or "", read("tools/Sync-SCRM.ps1") or ""
  ok(string.find(core, 'if string.lower(target) == "@cursor" then conditionals.cursor = true', 1, true) ~= nil,
    "SCRM reads @cursor as [cursor], not as a unit called cursor")
  ok(string.find(sync, 'if string.lower(target) == "@cursor" then conditionals.cursor = true', 1, true) ~= nil,
    "Sync-SCRM.ps1 puts the @cursor patch back on every sync")
end

-- (4 Dec 2026, Javelin: ClearResistState nil on every target change - Utility.lua cut short in his client) check.lua
-- names every file's LAST function, so a file stopped anywhere switches the copy off instead of flooding chat
do
  local chk = read("scrm/check.lua") or ""
  for _, f in ipairs({ "Init", "Utility", "Core", "Conditionals", "Console", "ExtensionsManager", "ComboPointTracker", "MacroErrorChecker" }) do
    local src, last = read("scrm/" .. f .. ".lua") or "", nil
    for name in string.gfind(src, "\nfunction CleveRoids%.([%w_]+)") do last = name end
    ok(last ~= nil and string.find(chk, '"' .. last .. '"', 1, true) ~= nil,
      "check.lua checks " .. f .. ".lua's last function (" .. tostring(last) .. ")")
  end
end

-- (24 Dec 2026, /pfperf parts: macros 12 ms a frame in a raid) every unit nearby made it test all macros again on every
-- frame. Other units' news now waits for the refresh rate; yours is at once. The same patches are in Sync-SCRM.ps1.
do
  local core, util, sync = read("scrm/Core.lua") or "", read("scrm/Utility.lua") or "", read("tools/Sync-SCRM.ps1") or ""
  local a = string.find(core, "function CleveRoids.QueueSoftUpdate()", 1, true)
  local _, b = string.find(core, "function CleveRoids.QueueActionUpdate().-\nend", a or 1)
  local c = string.find(core, "function CleveRoids.Frame:UNIT_AURA()", 1, true)
  local d = string.find(core, "CleveRoids.Frame.UNIT_MANA_GUID = OnPowerGuidEvent", 1, true)
  ok(a and b and c and d, "the macro refresh code is where the patch put it")
  if a and b and c and d then
    local keep = { rawget(_G, "CleveRoids"), rawget(_G, "CleveRoidMacros"), GetTime, rawget(_G, "arg1") }
    local now = 100
    _G.GetTime = function() return now end
    rawset(_G, "CleveRoidMacros", { realtime = 0 })
    local CR = { Frame = {}, EVENT_THROTTLE = .1, lastUnitAuraUpdate = 0, lastUnitHealthUpdate = 0, lastUnitPowerUpdate = 0,
      GetGUID = function(u) return u == "player" and "0xME" or nil end }
    rawset(_G, "CleveRoids", CR)
    assert(loadstring(string.sub(core, a, b) .. "\n" .. string.sub(core, c, d - 1) .. "\nCleveRoids.Frame.POWER = OnPowerGuidEvent"))()
    local function Say(ev, who)
      CR.isActionUpdateQueued, CR.isActionUpdateSoft, now = nil, nil, now + 1
      _G.arg1 = who
      CR.Frame[ev](CR.Frame)
      return CR.isActionUpdateQueued and "now" or CR.isActionUpdateSoft and "soon" or "no"
    end
    ok(Say("UNIT_HEALTH_GUID", "0xMOB") == "soon" and Say("UNIT_AURA_GUID", "0xMOB") == "soon" and Say("POWER", "0xMOB") == "soon",
      "another unit's health, auras and mana wait for the refresh rate")
    ok(Say("UNIT_AURA_GUID", "0xME") == "now" and Say("UNIT_AURA", "player") == "now", "your own auras change the macro icons at once")
    CleveRoidMacros.realtime = 1
    ok(Say("UNIT_HEALTH_GUID", "0xMOB") == "no", "realtime mode asks for nothing")
    rawset(_G, "CleveRoids", keep[1])
    rawset(_G, "CleveRoidMacros", keep[2])
    _G.GetTime, _G.arg1 = keep[3], keep[4]
  end
  ok(string.find(core, "if CR.isActionUpdateQueued or CR.isActionUpdateSoft then", 1, true)
    and string.find(core, "local bypassThrottle = CR.isActionUpdateQueued and CRM.realtime == 0", 1, true),
    "only your own events skip the refresh rate, both end in a test")
  ok(not string.find(util, '\nimmunityFrame:RegisterEvent("RAW_COMBATLOG")', 1, true)
    and string.find(util, "ParseImmunityCombatLog()\n    end\n\n    -- 3.", 1, true) or string.find(util, "ParseImmunityCombatLog()\r\n    end\r\n\r\n    -- 3.", 1, true),
    "each combat log line is read once for immunities")
  ok(string.find(sync, "QueueSoftUpdate", 1, true) and string.find(sync, "it was read twice", 1, true), "Sync-SCRM.ps1 keeps the speed patches")
end

-- (28 Dec 2026, Clank: past the buff cap "sometimes it judges but not re seal") a seal without a slot is forgotten when
-- Judgement uses it up or another seal replaces it. The real code of Conditionals.lua, 32 buffs on.
do
  local cond, sync = read("scrm/Conditionals.lua") or "", read("tools/Sync-SCRM.ps1") or ""
  local a = string.find(cond, "function CleveRoids.IsSeal(id)", 1, true)
  local b = string.find(cond, "local function OnAuraCastOther(", 1, true)
  local c = string.find(cond, '    elseif event == "SPELL_GO_SELF" then', 1, true)
  local d = string.find(cond, '    elseif event == "AURA_CAST_ON_OTHER" then', 1, true)
  ok(a and b and c and d and a < b and c < d, "the seal code is where it was put")
  if a and b and c and d then
    local keep = { rawget(_G, "CleveRoids"), rawget(_G, "C_Spell"), GetTime, rawget(_G, "GetPlayerAuraDuration"), rawget(_G, "GetSpellRecField") }
    local names = { [20293] = "Seal of Righteousness", [20308] = "Seal of the Crusader", [23930] = "Seal of the Dawn", [10938] = "Power Word: Fortitude" }
    local asked = 0
    local CR = { OverflowBuffs = {}, AuraCapStatus = {}, QueueActionUpdate = function() asked = asked + 1 end }
    rawset(_G, "CleveRoids", CR)
    rawset(_G, "C_Spell", { GetSpellName = function(id) return names[id] end })
    rawset(_G, "GetPlayerAuraDuration", function(slot) return slot < 32 and 1000 + slot or 0 end)
    rawset(_G, "GetSpellRecField", function() return 0 end)
    _G.GetTime = function() return 50 end
    local cast, go = assert(loadstring("local HasHitFlag, AURA_CAP_BUFF_FULL, AURA_CAP_DEBUFF_FULL = function(v, f) return v == f end, 1, 2\n"
      .. string.sub(cond, a, b - 1) .. "\nreturn OnAuraCastSelf, function(event, arg2)\n if false then\n" .. string.sub(cond, c, d - 1) .. " end end"))()
    local function Cast(id) cast(id, "me", "me", 6, 42, 0, 0, 30000, 1) end
    local OB = CR.OverflowBuffs
    Cast(10938) Cast(23930) Cast(20293)
    ok(OB[20293] and OB[10938] and OB[23930], "past the cap the seal is remembered")
    go("SPELL_GO_SELF", 25902)
    ok(OB[20293], "another spell of yours leaves it")
    go("SPELL_GO_SELF", 20271)
    ok(not OB[20293] and asked == 1, "Judgement uses it up: [nomybuff] is true again at once, the macro is tested again")
    ok(OB[10938] and OB[23930], "...the other buffs past the cap stay, Seal of the Dawn (a trinket) too")
    Cast(20293) Cast(20308)
    ok(OB[20308] and not OB[20293], "a new seal replaces the old one")
    Cast(20308)
    ok(OB[20308] and OB[20308].stacks == 1, "the same seal again stays")
    rawset(_G, "CleveRoids", keep[1]) rawset(_G, "C_Spell", keep[2]) _G.GetTime = keep[3]
    rawset(_G, "GetPlayerAuraDuration", keep[4]) rawset(_G, "GetSpellRecField", keep[5])
  end
  ok(string.find(cond, 'if class == "PALADIN" then this:RegisterEvent("SPELL_GO_SELF") end', 1, true), "only paladins listen for it")
  ok(string.find(sync, "DropOverflowSeals", 1, true), "Sync-SCRM.ps1 keeps the seal patch")
end
