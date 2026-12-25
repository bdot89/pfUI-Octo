-- UpsiUI: one set of files, two folder names (24 Dec 2026, user: "our folder everything should work from UpsiUI").
-- OctoLauncher updates an add-on inside the folder it already has, so everyone who added it as "pfUI" keeps that folder;
-- a new install is called UpsiUI. pfUI.toc and UpsiUI.toc load the same files, and this one works out which it is:
--   UpsiUI_Folder   "pfUI" or "UpsiUI"
--   pfUI_DIR        "Interface\\AddOns\\<that folder>\\" - every picture, font and sound path starts with it
--                   (tools\Folder.pl writes it into copied files; tests\folder.lua fails on a fixed path)
-- The saved settings belong to a folder too (WTF\...\SavedVariables\<folder>.lua). With both folders switched on, the
-- old one (any version, Shagu's pfUI too) loads first (UpsiUI.toc: OptionalDeps) and runs one last time. The new one
-- steps aside (UpsiUI_Skip: every file returns at its first line), but its .toc names the same saved variables, so the
-- game writes this character's settings into its file as well. The old folder is switched off for the next login; after
-- one reload everything runs from UpsiUI with the same settings. Every character goes through it once.
local G = getfenv(0)
local me = rawget(G, "UpsiUI_Starting") or "pfUI"
UpsiUI_Starting = nil

-- a path (or a table full of them) that names either folder, for the folder in use
local OLD, NEW = "[Aa]dd[Oo]ns(\\+)pfUI(\\+)", "[Aa]dd[Oo]ns(\\+)UpsiUI(\\+)"
local function Path(s, to)
  if not string.find(s, "ddOns\\", 1, true) and not string.find(s, "ddons\\", 1, true) then return s end
  if to ~= "pfUI" then s = string.gsub(s, OLD, "AddOns%1" .. to .. "%2") end
  if to ~= "UpsiUI" then s = string.gsub(s, NEW, "AddOns%1" .. to .. "%2") end
  return s
end
local function Walk(t, to, seen)
  if seen[t] then return 0 end
  seen[t] = true
  local n, keys = 0, nil
  for k, v in pairs(t) do
    if type(v) == "table" then
      n = n + Walk(v, to, seen)
    elseif type(v) == "string" then
      local p = Path(v, to)
      if p ~= v then t[k] = p n = n + 1 end
    end
    if type(k) == "string" and Path(k, to) ~= k then keys = keys or {} table.insert(keys, k) end
  end
  for _, k in ipairs(keys or {}) do
    local p = Path(k, to)
    if t[p] == nil then t[p] = t[k] end
    t[k] = nil
    n = n + 1
  end
  return n
end

-- what the .toc files save (tests\folder.lua compares)
local ACCOUNT = { "pfUI_profiles", "pfUI_addon_profiles", "pfUI_cache", "pfQuest_questcache", "pfQuest_turtlecount",
  "pfQuest_global", "CleveRoidMacros", "CleveRoids_LearnedDurations", "CleveRoids_AuraTextures", "CleveRoids_ImmunityData",
  "CleveRoids_ComboDurations", "CleveRoids_SpellSchools", "OctoRankDB", "OctoRankChronDB" }
local CHAR = { "pfUI_config", "pfUI_init", "pfUI_playerDB", "BCSConfig", "pfQuest_config", "pfBrowser_fav", "pfQuest_history",
  "pfQuest_colors", "pfQuest_server", "pfQuest_track", "OctoRankChronCharDB", "pfUI_meterDB" }

-- (25 Dec 2026, LockStar: "keeps giving me this error, i keep reloading AND NOTHING") the standalone pfQuest loads before
-- UpsiUI (P before U, and its toc only waits for a folder called pfUI) and makes a plain table called pfUI for itself
-- (its compat\pfUI.lua). That was taken for the old folder: UpsiUI stepped aside at every login. Every real pfUI is a frame.
-- The stand-in goes out of the way here; folder-end.lua gives what pfQuest calls later to the real one.
local running = rawget(G, "pfUI")
local function Stub(c)
  if type(c) ~= "table" or type(c.appearance) ~= "table" or type(c.global) ~= "table" then return end
  for k in pairs(c) do if k ~= "appearance" and k ~= "global" and k ~= "disabled" then return end end
  for k in pairs(c.appearance) do if k ~= "border" then return end end
  for k in pairs(c.global) do if k ~= "font_size" then return end end
  return true
end
if type(running) == "table" and type(running.RegisterEvent) ~= "function" then
  UpsiUI_StandIn = running
  G.pfUI = nil
  if Stub(rawget(G, "pfUI_config")) then G.pfUI_config = nil end
  running = nil
end
if type(running) == "table" then
  -- the other folder is already running
  UpsiUI_Skip = me
  local keep = { "pfQuestOctoSkip", "pfUIOctoSCRMSkip", "ORANK_SKIP" }
  local was, frames = {}, {}
  for _, k in ipairs(keep) do was[k] = rawget(G, k) G[k] = true end
  -- (charstats.xml makes its frames whatever we say: the running copy's names are put back in folder-end.lua)
  for k, v in pairs(G) do
    if type(k) == "string" and (string.find(k, "^PlayerStat") or k == "BCSFrame") then frames[k] = v end
  end
  UpsiUI_SkipEnd = function()
    local mine = rawget(G, "BCSFrame")
    if mine and mine ~= frames.BCSFrame then
      if mine.UnregisterAllEvents then mine:UnregisterAllEvents() end
      if mine.SetScript then mine:SetScript("OnShow", nil) mine:SetScript("OnEvent", nil) end
      mine:Hide()
    end
    if frames.BCSFrame then for k, v in pairs(frames) do G[k] = v end end
    for _, k in ipairs(keep) do G[k] = was[k] end
    UpsiUI_Skip, UpsiUI_SkipEnd = false, nil
  end
  local other = me == "pfUI" and "UpsiUI" or "pfUI"
  local f = CreateFrame("Frame")
  f:RegisterEvent("PLAYER_ENTERING_WORLD")
  f:SetScript("OnEvent", function()
    this:UnregisterAllEvents()
    if me == "pfUI" then
      -- (UpsiUI runs already: this old folder has nothing left to do)
      if DisableAddOn then DisableAddOn("pfUI") end
      return
    end
    if DisableAddOn then DisableAddOn(other) end
    -- asked at the last login already and it is still on: a reload does not do it, so say what does
    local again = type(rawget(G, "UpsiUI_char")) == "table" and UpsiUI_char.asked
    -- the paths inside are the old folder's: put right at the next start (folder below ~= this one)
    UpsiUI_account = { folder = other }
    UpsiUI_char = { folder = other, asked = 1 }
    if again then
      DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r is waiting: the old pfUI folder is still switched on. "
        .. "Log out to the character screen, click AddOns, untick the one called pfUI and log in again. Your settings are safe.")
      return
    end
    local text = "|cff33b3ffUpsi|cffffffffUI|r has a folder of its own now and has taken over this character's settings.\n\n"
      .. "Reload once to finish. The old folder (pfUI) is switched off for this character; delete it when all your characters have been in."
    DEFAULT_CHAT_FRAME:AddMessage((string.gsub(text, "\n+", " ")))
    if StaticPopupDialogs and StaticPopup_Show then
      StaticPopupDialogs["UPSIUI_FOLDER"] = { text = text, button1 = "Reload now", button2 = "Later",
        OnAccept = function() ReloadUI() end, timeout = 0, whileDead = 1, hideOnEscape = 1 }
      StaticPopup_Show("UPSIUI_FOLDER")
    end
  end)
else
  UpsiUI_Skip = false
  UpsiUI_Folder = me
  pfUI_DIR = "Interface\\AddOns\\" .. me .. "\\"
  -- to: another folder's name; shared texts always say pfUI, which every version understands
  function UpsiUI_FixPaths(v, to)
    if type(v) == "string" then return Path(v, to or me) end
    if type(v) == "table" then Walk(v, to or me, {}) end
    return v
  end
  -- the first to hear that the settings are here (this frame is made before any other): paths saved under the other
  -- folder's name follow, once
  local f = CreateFrame("Frame")
  f:RegisterEvent("ADDON_LOADED")
  f:SetScript("OnEvent", function()
    if arg1 ~= me then return end
    this:UnregisterAllEvents()
    for i, list in ipairs({ ACCOUNT, CHAR }) do
      local name = i == 1 and "UpsiUI_account" or "UpsiUI_char"
      local note = rawget(G, name)
      if type(note) ~= "table" then note = { } G[name] = note end
      if (note.folder or "pfUI") ~= me then
        for _, k in ipairs(list) do
          local v = rawget(G, k)
          if type(v) == "table" then Walk(v, me, {}) end
        end
      end
      note.folder, note.asked = me, nil
    end
    -- (a new player who had that loop: pfQuest's own three settings were saved as his, map switched off)
    if Stub(rawget(G, "pfUI_config")) then G.pfUI_config = {} end
  end)
end
UpsiUI_SAVED = { account = ACCOUNT, char = CHAR }
