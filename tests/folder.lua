-- One set of files, two folder names (folder.lua, 24 Dec 2026): both tocs, no fixed path left, and the move of a
-- character's settings from a pfUI folder to an UpsiUI one, played through the way the game does it.
--   ..\DmorphOcto\tools\LuaHost\bin\LuaHost.exe tests\folder.lua
dofile("tests/mock.lua")
local fails, checks = 0, 0
local function ok(c, what) checks = checks + 1 if not c then fails = fails + 1 print("FAIL: " .. what) end end
local function Read(p) local h = io.open(p, "rb") if not h then return "" end local t = h:read("*a") h:close() return (string.gsub(t, "\r", "")) end

-- the tocs
local a, b = Read("pfUI.toc"), Read("UpsiUI.toc")
local want = string.gsub(string.gsub(a, "\nstart%-pfUI%.lua", "\nstart-UpsiUI.lua"), "## OptionalDeps: ", "## OptionalDeps: pfUI, ")
ok(b == want, "UpsiUI.toc is pfUI.toc with its own start file (tools\\MakeToc.pl)")
ok(string.find(b, "## OptionalDeps: pfUI,", 1, true), "the old folder loads first")
ok(string.find(b, "\nstart%-UpsiUI%.lua\nfolder%.lua\npfUI%.lua\n") and string.find(b, "\nfolder%-end%.lua\n$"), "folder.lua is second, folder-end.lua last")

-- no file with the old folder in a path; every one of our files steps aside
local files = Mock.Files(".", "UpsiUI.toc")
for _, x in ipairs({ "guard", "Localization", "helper", "BetterCharacterStats", "Enchants", "InspectStats" }) do table.insert(files, "charstats/" .. x .. ".lua") end
ok(table.getn(files) > 480, "files listed: " .. table.getn(files))
for _, f in ipairs(files) do
  local t = Read(f)
  if not string.find(f, "folder") and not string.find(f, "^start%-") then
    ok(string.find(string.sub(t, 1, 5000), "if UpsiUI_Skip then return end", 1, true) == 1 or string.find(t, "^if %w+S[Kk][Ii][Pp] then return end")
      or string.find(t, "^if ORANK_SKIP then return end"), "steps aside at its first line (tools\\Folder.pl): " .. f)
    for line in string.gfind(t, "[^\n]+") do
      if string.find(line, 'Interface\\\\AddOns\\\\pfUI\\\\', 1, true) and not string.find(line, "^%s*%-%-") and not string.find(line, "-- (another add-on", 1, true) then
        ok(false, "fixed folder in a path (tools\\Folder.pl): " .. f .. ": " .. string.sub(line, 1, 90))
      end
    end
  end
end

local function load50(path)
  local src = string.gsub(Read(path), "\\(.)", function(c) if string.find(c, "^[abfnrtv\\\"'%d\n%[%]]$") then return "\\" .. c end return c end)
  return assert(loadstring(src, "@" .. path))
end
local G = getfenv(0)
local NAMES
local function Clear() for _, l in pairs(NAMES or {}) do for _, k in ipairs(l) do G[k] = nil end end G.pfUI, G.UpsiUI_account, G.UpsiUI_char = nil, nil, nil end
local handlers
local realFrame = CreateFrame
function CreateFrame(a1, a2, a3, a4)
  local f = realFrame(a1, a2, a3, a4)
  table.insert(handlers, f)
  return f
end
local function Fire(ev, a1)
  for _, f in ipairs(handlers) do
    local h = f:GetScript("OnEvent")
    if h and f.events and f.events[ev] then G.this, G.event, G.arg1 = f, ev, a1 h() end
  end
end
local off = {}
function DisableAddOn(n) off[n] = true end
function GetAddOnInfo(n) return n, n, "", 1, 1 end
local shown
StaticPopupDialogs = {}
function StaticPopup_Show(n) shown = n end
DEFAULT_CHAT_FRAME = { AddMessage = function() end }
local function Copy(t) if type(t) ~= "table" then return t end local o = {} for k, v in pairs(t) do o[k] = Copy(v) end return o end
local function Start(me) G.UpsiUI_Starting = me load50("folder.lua")() end

-- the paths
handlers = {}
G.pfUI = nil
Start("UpsiUI")
NAMES = UpsiUI_SAVED
ok(UpsiUI_Folder == "UpsiUI" and pfUI_DIR == "Interface\\AddOns\\UpsiUI\\" and UpsiUI_Skip == false, "started from UpsiUI")
ok(UpsiUI_FixPaths("Interface\\AddOns\\pfUI\\img\\bar") == "Interface\\AddOns\\UpsiUI\\img\\bar", "an old path")
ok(UpsiUI_FixPaths('["x"] = "Interface\\\\AddOns\\\\pfUI\\\\img"') == '["x"] = "Interface\\\\AddOns\\\\UpsiUI\\\\img"', "one inside a shared text (doubled slashes)")
ok(UpsiUI_FixPaths("Interface\\AddOns\\UpsiUI\\img", "pfUI") == "Interface\\AddOns\\pfUI\\img", "and back, for sharing")
ok(UpsiUI_FixPaths("Interface\\AddOns\\pfUI-CustomMedia\\x") == "Interface\\AddOns\\pfUI-CustomMedia\\x", "another add-on's stays")
ok(UpsiUI_FixPaths(nil) == nil and UpsiUI_FixPaths(5) == 5, "anything else as it is")
local loop = { p = "Interface\\AddOns\\pfUI\\a" } loop.me = loop
ok(UpsiUI_FixPaths(loop).p == "Interface\\AddOns\\UpsiUI\\a", "a table that holds itself")
Start("pfUI")
ok(UpsiUI_Folder == "pfUI" and UpsiUI_FixPaths("Interface\\AddOns\\UpsiUI\\a") == "Interface\\AddOns\\pfUI\\a", "started from pfUI: the other way round")

-- the saved variables: folder.lua's lists are the toc's
for key, field in pairs({ account = "SavedVariables", char = "SavedVariablesPerCharacter" }) do
  local _, _, line = string.find(b, "\n## " .. field .. ": ([^\n]+)")
  local have, n = {}, 0
  for v in string.gfind(line or "", "[%w_]+") do have[v] = true n = n + 1 end
  ok(have["UpsiUI_" .. key], field .. " keeps the note of the folder")
  ok(n == table.getn(NAMES[key]) + 1, field .. ": " .. n .. " in the toc")
  for _, v in ipairs(NAMES[key]) do ok(have[v], field .. " has " .. v) end
end

-- ---------------------------------------------------------------- the move. disk = what the game's saved files hold
local BAR = "Interface\\AddOns\\pfUI\\img\\bar"
local disk = {
  pfUI = { account = { pfUI_profiles = { Mine = { bar = BAR } }, pfUI_cache = { gold = 5 } },
    chars = { Anna = { pfUI_config = { font = BAR, size = "12" }, pfQuest_history = { [7] = true } }, Bert = { pfUI_config = { size = "20" } } } },
}
local function Put(folder, who)
  local d = disk[folder]
  if not d then return end
  for k, v in pairs(d.account or {}) do G[k] = Copy(v) end
  for k, v in pairs(d.chars and d.chars[who] or {}) do G[k] = Copy(v) end
end
local function Save(folder, who)
  local d = disk[folder] or { chars = {} }
  disk[folder] = d
  d.account, d.chars[who] = {}, {}
  for _, k in ipairs(NAMES.account) do d.account[k] = Copy(rawget(G, k)) end
  for _, k in ipairs(NAMES.char) do d.chars[who][k] = Copy(rawget(G, k)) end
  d.account.UpsiUI_account, d.chars[who].UpsiUI_char = Copy(rawget(G, "UpsiUI_account")), Copy(rawget(G, "UpsiUI_char"))
end
-- a login: the folders that are on, in the game's order; the old one is any version, so it is only its settings and a table
local disabled = {}
local function Login(who, folders)
  Clear()
  handlers, shown, off = {}, nil, {}
  local loaded = {}
  for _, f in ipairs(folders) do
    if not disabled[who .. f] then
      if f == "pfUI" then
        G.pfUI = { old = true }
        G.pfQuestOctoSkip = false
      else
        Start("UpsiUI")
        local skipped = UpsiUI_Skip
        local before = {}
        if skipped then for k, v in pairs(G) do before[k] = v end end
        if skipped then
          for _, file in ipairs(files) do
            if not string.find(file, "folder") and not string.find(file, "^start%-") then
              local fn = load50(file)
              local good, e = pcall(fn)
              if not good then ok(false, "steps aside without an error: " .. file .. " " .. tostring(e)) end
            end
          end
          local new = {}
          for k, v in pairs(G) do if before[k] ~= v then table.insert(new, tostring(k)) end end
          ok(table.getn(new) == 0, "stepping aside leaves nothing behind: " .. table.concat(new, ", "))
          load50("folder-end.lua")()
          ok(G.pfQuestOctoSkip == false and UpsiUI_Skip == false, "the running one's switches are back")
        else
          G.pfUI = { new = true }
          G.pfUI_config, G.pfUI_cache, G.pfUI_profiles = {}, {}, {}
        end
      end
      table.insert(loaded, f)
      Put(f, who)
      Fire("ADDON_LOADED", f)
    end
  end
  Fire("PLAYER_ENTERING_WORLD")
  local ran = pfUI
  for _, f in ipairs(loaded) do Save(f, who) end
  for n in pairs(off) do disabled[who .. n] = true end
  return ran
end
local BOTH = { "pfUI", "UpsiUI" }
local ran = Login("Anna", BOTH)
ok(ran.old and shown == "UPSIUI_FOLDER" and off.pfUI, "Anna, both folders: the old one runs once more, a reload is asked, the old one goes off")
ran = Login("Anna", BOTH)
ok(ran.new and not shown, "after it UpsiUI runs, nothing asked")
ok(pfUI_config.size == "12" and pfUI_config.font == "Interface\\AddOns\\UpsiUI\\img\\bar" and pfQuest_history[7], "with Anna's settings, pictures from the new folder")
ok(pfUI_profiles.Mine.bar == "Interface\\AddOns\\UpsiUI\\img\\bar" and pfUI_cache.gold == 5, "and the account's")
ok(pfUI_config ~= nil and UpsiUI_char.folder == "UpsiUI" and UpsiUI_account.folder == "UpsiUI", "noted")
pfUI_cache.gold = 9 Save("UpsiUI", "Anna")
ran = Login("Bert", BOTH)
ok(ran.old and shown and pfUI_cache.gold == 9, "Bert later: the same once, with what the account has now")
ran = Login("Bert", BOTH)
ok(ran.new and pfUI_config.size == "20" and pfUI_cache.gold == 9 and pfUI_profiles.Mine, "Bert's settings, the account's newest")
disk.pfUI = nil
ran = Login("Anna", { "UpsiUI" })
ok(ran.new and pfUI_config.size == "12" and pfUI_cache.gold == 9, "the old folder deleted: all still there")
ran = Login("Cleo", { "UpsiUI" })
ok(ran.new and not shown and next(pfUI_config) == nil, "a new character starts new, nothing asked")
-- the Octo Installer copies the old saved files to the new name: only the paths are left to do
disk = { UpsiUI = { account = { pfUI_profiles = { Mine = { bar = BAR } } }, chars = { Dora = { pfUI_config = { font = BAR } } } } }
ran = Login("Dora", { "UpsiUI" })
ok(ran.new and pfUI_config.font == "Interface\\AddOns\\UpsiUI\\img\\bar" and pfUI_profiles.Mine.bar == pfUI_config.font, "saved files copied by the Installer: the paths follow")
print(checks .. " checks, " .. fails .. " failed")
if fails > 0 then os.exit(1) end
