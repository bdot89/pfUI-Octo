# pfUI Octo :: build pfquest\ from the pfQuest add-ons (9 Nov 2026).
# User: "add the pf database into our addon ... no need for anything else to be
# installed other than our pfUI /db works the same as it should".
# 11 Nov 2026: switched to the versions the OctoWoW launcher installs
# (lightblade's pfQuest 8.x and pfQuest-turtle, octowow.st/git/lightblade):
# world map pins, loot panel, nameplate icons, a bigger config window. They
# bring their own gathering icons, so pfQuest-icons is no longer used.
# Copies pfQuest and pfQuest-turtle into pfUI\pfquest, English data only, and:
#   - puts a guard line on top of every Lua file, so when the standalone
#     pfQuest is still switched on our copy steps aside
#   - lets pfQuest's ADDON_LOADED handlers start on "pfUI" too
#   - points pfQuest's folder, its pictures and its version numbers at pfUI
#   - writes pfquest\pfquest.xml in the add-ons' own load order (read from their
#     .toc and init\*.xml) and the versions / saved variables into pfUI.toc
# 24 Dec 2026 (UpsiUI): the data are not shipped as they come any more. They go to tools\pfquest-src, and tools\pfquest-pack
# packs them into pfquest\db\pack-*.lua (16 MB -> 4 MB of files, 33 MB -> 4 MB of memory). And pfquest\ is edited freely:
# every difference between the plain copy (all of the steps below) and our files is in tools\pfquest.patch, put on again
# at the end of a sync. The whole thing is made in a folder of its own; ours are only replaced when all of it worked.
#   after an edit in pfquest\:  .\tools\Sync-pfQuest.ps1 -Src <pfQuest folder> -Turtle <pfQuest-turtle folder> -MakePatch
#   a newer pfQuest:            .\tools\Sync-pfQuest.ps1 -Src <pfQuest folder> -Turtle <pfQuest-turtle folder>
param(
  [string]$AddOns = (Split-Path -Parent (Split-Path -Parent $PSScriptRoot)),
  [string]$Src = "",
  [string]$Turtle = "",
  [switch]$MakePatch,
  # (for trying it) put the result there, ours stay as they are
  [string]$Out = ""
)
$ErrorActionPreference = "Stop"
$pfui = Split-Path -Parent $PSScriptRoot
$src = if ($Src) { $Src } else { Join-Path $AddOns "pfQuest" }
$turtle = if ($Turtle) { $Turtle } else { Join-Path $AddOns "pfQuest-turtle" }
$work = Join-Path $env:TEMP ("pfquest-sync-" + [Guid]::NewGuid().ToString("N").Substring(0, 8))
$dst = Join-Path $work "pfquest"
$raw = Join-Path $work "tools\pfquest-src"
$ours = Join-Path $pfui "pfquest"
$patchFile = Join-Path $PSScriptRoot "pfquest.patch"
foreach ($p in $src, $turtle) { if (-not (Test-Path $p)) { throw "missing $p" } }
$srcToc = Join-Path $src "pfQuest.toc"
$turtleToc = Join-Path $turtle "pfQuest-turtle.toc"
foreach ($p in $srcToc, $turtleToc) { if (-not (Test-Path $p)) { throw "missing $p" } }

New-Item -ItemType Directory -Force $dst, $raw | Out-Null

$guard = [Text.Encoding]::ASCII.GetBytes("if pfQuestOctoSkip then return end -- pfUI Octo: the standalone pfQuest is loaded`r`n")
$utf8 = New-Object Text.UTF8Encoding($false)
$load = New-Object System.Collections.ArrayList

function Must([string]$text, [string]$old, [string]$new) {
  if (-not $text.Contains($old)) { throw "pfQuest changed: '$old' not found" }
  return $text.Replace($old, $new)
}
# every code file (not the data): ask pfUI's toc for pfQuest's versions, and
# find pfQuest-turtle's pictures inside pfUI
function Octo([string]$t) {
  $t = $t.Replace("GetAddOnMetadata(", "pfQuestOctoMeta(")
  # the player-arrow search never errors on another add-on's model (guard.lua: pfQuestOctoModel)
  $t = $t.Replace("strlower(v:GetModel())", "pfQuestOctoModel(v)")
  # (17 Nov 2026, Wolfahrt: "tracker.lua:281: attempt to index global 'pfQuestCompat'" over and over -
  # something on his side cleared the global after login) every file that uses it keeps its own copy,
  # taken when it loads; compat\client.lua makes it, so it keeps the global
  if ($t.Contains("pfQuestCompat.") -and -not $t.Contains("pfQuestCompat = {}")) {
    $t = "local pfQuestCompat = pfQuestCompat -- pfUI Octo: kept even if the global goes`r`n" + $t
  }
  return $t.Replace('Interface\\AddOns\\pfQuest-turtle\\img', 'Interface\\AddOns\\pfUI\\pfquest\\turtle-img')
}
function Copy-Lua([string]$from, [string]$rel, [scriptblock]$patch, [bool]$code) {
  # (the data and their fix-ups: only for tools\pfquest-pack)
  $isRaw = ($rel.StartsWith("db\") -and $rel -ne "db\init.lua") -or $rel -eq "overwrites.lua" -or $rel -eq "turtle-overwrites.lua"
  $to = if ($isRaw) { Join-Path $raw ($rel -replace '^db\\', '') } else { Join-Path $dst $rel }
  New-Item -ItemType Directory -Force (Split-Path -Parent $to) | Out-Null
  $bytes = [IO.File]::ReadAllBytes($from)
  $start = 0
  if ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF) { $start = 3 }
  if ($patch -or $code) {
    $text = $utf8.GetString($bytes, $start, $bytes.Length - $start)
    if ($patch) { $text = & $patch $text }
    if ($code) { $text = Octo $text }
    $body = $utf8.GetBytes($text)
  } else {
    $body = New-Object byte[] ($bytes.Length - $start)
    [Array]::Copy($bytes, $start, $body, 0, $body.Length)
  }
  $out = New-Object byte[] ($guard.Length + $body.Length)
  [Array]::Copy($guard, 0, $out, 0, $guard.Length)
  [Array]::Copy($body, 0, $out, $guard.Length, $body.Length)
  [IO.File]::WriteAllBytes($to, $out)
  if (-not $isRaw) { [void]$load.Add($rel) }
}
# the Lua files an init\*.xml includes, relative to the add-on's folder
function Xml-Files([string]$root, [string]$xml) {
  $path = Join-Path $root $xml
  if (-not (Test-Path $path)) { throw "missing $path" }
  $out = @()
  foreach ($m in [regex]::Matches([IO.File]::ReadAllText($path), '(?:Include|Script)\s+file="([^"]+)"')) {
    $f = $m.Groups[1].Value -replace '/', '\'
    if ($f.StartsWith("..\")) { $f = $f.Substring(3) } else { $f = (Join-Path (Split-Path -Parent $xml) $f) }
    $out += $f
  }
  return $out
}
# the files a .toc loads, init\*.xml expanded; other languages' data left out
function Toc-Files([string]$root, [string]$toc) {
  $out = @()
  foreach ($line in [IO.File]::ReadAllLines($toc)) {
    $l = $line.Trim()
    if ($l -eq "" -or $l.StartsWith("#")) { continue }
    $l = $l -replace '/', '\'
    if ($l -match '\\(koKR|frFR|deDE|zhCN|zhTW|esES|ruRU|ptBR)(-\w+)?\.xml$') { continue }
    if ($l.EndsWith(".xml")) { $out += Xml-Files $root $l } else { $out += $l }
  }
  return $out
}
function Toc-Field([string]$toc, [string]$field) {
  foreach ($line in [IO.File]::ReadAllLines($toc)) {
    if ($line -match ('^##\s*' + [regex]::Escape($field) + ':\s*(.+)$')) { return $Matches[1].Trim() }
  }
  return ""
}

$started = { param($t)
  Must $t 'if arg1 == "pfQuest" or arg1 == "pfQuest-tbc" or arg1 == "pfQuest-wotlk" then' 'if arg1 == "pfQuest" or arg1 == "pfQuest-tbc" or arg1 == "pfQuest-wotlk" or arg1 == "pfUI" then'
}
$patches = @{
  # its own folder and version, not a pfQuest folder that may still sit in AddOns
  "config.lua" = { param($t)
    $t = & $started $t
    Must $t 'local tocs = { "", "-master", "-tbc", "-wotlk", "-turtle" }' ("-- pfUI Octo: built into pfUI`r`npfQuestConfig.path = `"Interface\\AddOns\\pfUI\\pfquest`"`r`npfQuestConfig.version = tostring(pfQuestOctoMeta(`"pfQuest`", `"Version`") or `"0`")`r`nlocal tocs = {}")
  }
  # (20 Nov 2026, Lo5t1ncyb3r: with Magnify the map's buttons disappear when zoomed in) Magnify scales and scrolls
  # WorldMapButton with the map, so the quest menu goes on the map frame, at the top right of what is in view
  "quest.lua" = { param($t)
    $t = & $started $t
    # (one line at a time: pfQuest's files end lines with LF, these strings with nothing)
    $t = Must $t 'pfQuest.mapButton = CreateFrame("Frame", "pfQuestMapDropdown", WorldMapButton, "UIDropDownMenuTemplate")' ('-- (pfUI Octo, 20 Nov 2026, Lo5t1ncyb3r: with Magnify the map''s buttons disappear when zoomed in) on the map' + "`n" +
      '  -- frame, not the zoomed map canvas, at the top right of what is in view (Magnify''s WorldMapScrollFrame)' + "`n" +
      '  pfQuest.mapButton = CreateFrame("Frame", "pfQuestMapDropdown", WorldMapFrame, "UIDropDownMenuTemplate")' + "`n" +
      '  pfQuest.mapButton:SetFrameLevel((WorldMapButton:GetFrameLevel() or 1) + 5)')
    $t = Must $t '  pfQuest.mapButton:SetPoint("TOPRIGHT", 0, -10)' ('  pfQuest.mapButton.OctoPlace = function()' + "`n" +
      '    pfQuest.mapButton:ClearAllPoints()' + "`n" +
      '    pfQuest.mapButton:SetPoint("TOPRIGHT", _G.WorldMapScrollFrame or WorldMapButton, "TOPRIGHT", 0, -10)' + "`n" +
      '  end' + "`n" +
      '  pfQuest.mapButton.OctoPlace()')
    $t = Must $t 'pfQuest.mapButton:SetScript("OnShow", function()' ('pfQuest.mapButton:SetScript("OnShow", function()' + "`n" +
      '    pfQuest.mapButton.OctoPlace()')
    return $t
  }
  # (12 Nov 2026, Wolfahrt: "pfquest\map.lua:50: attempt to index global 'pfMap'" twice a second) at load
  # map.lua looks through the world map's models for the player arrow; another add-on's model there with
  # no usable model name made strlower error, the file stopped before pfMap was made and the control-key
  # ticker made above it errored for good. Octo() swaps the call for pfQuestOctoModel(v) in every file;
  # this only makes the sync stop if pfQuest's line ever changes.
  "map.lua" = { param($t)
    $t = Must $t 'strlower(v:GetModel())' 'strlower(v:GetModel())'
    # (17 Nov 2026, /pfperf: pfQuestMap 5 ms a second) the pin highlight / fade pass walked every map and minimap
    # pin every frame while anything moved; now 30 times a second, with its step for 30 fps so pins move as fast
    $t = Must $t 'if pfMap.queue_update or transition or pfMap.highlight ~= hlstate or shiftstate ~= hidecluster then' "if (pfMap.queue_update or transition or pfMap.highlight ~= hlstate or shiftstate ~= hidecluster) and (pfMap.octoAnimAt or 0) <= GetTime() then`r`n    pfMap.octoAnimAt = GetTime() + 1 / 30"
    $t = Must $t 'fps = math.max(0.2, GetFramerate() / 30)' 'fps = math.max(0.2, math.min(GetFramerate(), 30) / 30)'
    # (20 Nov 2026, Javelin: pins outside a round minimap) pfQuest takes pfUI's minimap to be square; ask the
    # map style for its shape (minimap-style.lua PinInside)
    # (26 Nov 2026, Lo5t1ncyb3r: "map.lua:2398: attempt to perform arithmetic on field `queue_update' (a boolean
    # value)") route.lua (and once pfUI's map zoom) set it to true; a true one now draws at the next pass
    $t = $t.Replace('  if pfMap.queue_update and pfMap.queue_update + renderDelay < GetTime() then', '  if pfMap.queue_update and (type(pfMap.queue_update) ~= "number" or pfMap.queue_update + renderDelay < GetTime()) then')
    Must $t '        if pfUI.minimap then'"        if pfUI.minimap and pfUI.minimap.PinInside and Minimap == pfMap.drawlayer then`r`n          -- (pfUI Octo) the map style's own shape: round, diamond... (pins sat outside a round map)`r`n          display = pfUI.minimap.PinInside(xPos, yPos, 8) and true or nil`r`n        elseif pfUI.minimap then"
  }
  # (17 Nov 2026) the route reads your map position every frame: standing still (ClassicAPI's
  # PLAYER_STOPPED_MOVING, pfUI's libclient.moving) it waits for its own 1 s refresh instead
  "route.lua" = { param($t)
    $t = $t.Replace('    pfMap.queue_update = true', '    pfMap.queue_update = GetTime()')
    Must $t "pfQuest.route:SetScript(`"OnUpdate`", function()`n  local xplayer, yplayer = GetPlayerMapPosition(`"player`")" "pfQuest.route:SetScript(`"OnUpdate`", function()`n  -- pfUI Octo: standing still (ClassicAPI PLAYER_STOPPED_MOVING) - no position to read until the 1 s refresh`n  local octoLC = pfUI and pfUI.api and pfUI.api.libclient`n  if octoLC and octoLC.moving == false and (this.tick or 5) > GetTime() then return end`n  local xplayer, yplayer = GetPlayerMapPosition(`"player`")"
  }
  # (16 Nov 2026, Wolfahrt: "pfquest\tracker.lua:313: attempt to call method 'ScheduleLayout' (a nil value)"
  # while splitting stacks at the auction house) the tracker's QUEST_LOG_UPDATE code trusted the game's
  # `this`; called with another frame in it (an add-on passing events on by hand) it errored. It names its
  # own frame now and sets the layout time itself.
  "tracker.lua" = { param($t)
    $t = Must $t 'this.sectionSignature = nil' 'pfQuestMapTracker.sectionSignature = nil'
    # (17 Nov 2026, Wolfahrt: "tracker.lua:282: attempt to index a nil value", every frame) the game's quest
    # watch frame was gone when pfQuest loaded (another add-on); look it up each time and skip it when missing
    $t = Must $t "  if pfQuestCompat.QuestWatchFrame:IsShown() then`n    pfQuestCompat.QuestWatchFrame:Hide()" "  local qwatch = (pfQuestCompat and pfQuestCompat.QuestWatchFrame) or QuestWatchFrame or WatchFrame`n  if qwatch and qwatch.IsShown and qwatch:IsShown() then`n    qwatch:Hide()"
    Must $t 'this:ScheduleLayout()' 'pfQuestMapTracker.layoutAt = GetTime() + 0.05'
  }
  # (21 Nov 2026, user: "when i do a /db it should bring up the database window") plain /db opens and closes the
  # database window; the command list moves to /db help
  # (see the note under it) the search box: a shorter wait, one kind a frame, small letters made once (22 Dec 2026)
  "browser.lua" = { param($t)
    $t = $t.Replace("`r`n", "`n")
    $t = Must $t (@'
local searchPending = false
local searchText = ""
'@.Replace("`r`n", "`n")) (@'
local searchPending = false
local searchText = ""
local searchElapsed = 0
local searchStep -- pfUI Octo: which kind is looked through next
'@.Replace("`r`n", "`n"))
    $t = Must $t (@'
  searchText = text
  searchPending = true
'@.Replace("`r`n", "`n")) (@'
  searchText = text
  searchPending = true
  searchElapsed, searchStep = 0, nil
'@.Replace("`r`n", "`n"))
    $t = Must $t (@'
local searchElapsed = 0
pfBrowser:SetScript(
'@.Replace("`r`n", "`n")) (@'
pfBrowser:SetScript(
'@.Replace("`r`n", "`n"))
    $t = Must $t (@'
    if searchElapsed >= 0.5 then
      searchElapsed = 0
      searchPending = false

      local text = searchText
'@.Replace("`r`n", "`n")) (@'
    if searchElapsed >= 0.2 then
      searchElapsed = 0
      -- pfUI Octo: one kind a frame (all four at once froze the screen for a moment)
      searchStep = (searchStep or 0) + 1
      if searchStep >= 4 then searchPending = false else searchElapsed, this.elapsed = 0.2, 0.1 end

      local text = searchText
'@.Replace("`r`n", "`n"))
    $t = Must $t (@'
      for _, caption in ipairs({ "Units", "Objects", "Items", "Quests" }) do
        local searchType = strlower(caption)
        local data = (
'@.Replace("`r`n", "`n")) (@'
      for _, caption in ipairs({ ({ "Units", "Objects", "Items", "Quests" })[searchStep] }) do
        local searchType = strlower(caption)
        local data = (
'@.Replace("`r`n", "`n"))
    $t
  }
  "database.lua" = { param($t)
    $t = $t.Replace("`r`n", "`n")
    $t = Must $t (@'
  -- Slow path: full scan for partial matches (browser/slash commands) and quests
'@.Replace("`r`n", "`n")) (@'
  -- Slow path: full scan for partial matches (browser/slash commands) and quests
  local lname = name and strlower(name) -- pfUI Octo: once, not for every name
'@.Replace("`r`n", "`n"))
    $t = Must $t (@'
      if partial == true and strfind(strlower(loc), strlower(name), 1, true) and custom then
        ret[id] = loc
      elseif partial == "LOWER" and strlower(loc) == strlower(name) and custom then
'@.Replace("`r`n", "`n")) (@'
      if partial == true and strfind(strlower(loc), lname, 1, true) and custom then
        ret[id] = loc
      elseif partial == "LOWER" and strlower(loc) == lname and custom then
'@.Replace("`r`n", "`n"))
    $t
  }
  "slashcmd.lua" = { param($t)
    $new = @(
      '  -- (pfUI Octo) plain /db opens and closes the database window; the command list is /db help',
      '  if (input == "" or input == nil) and pfBrowser then',
      '    if pfBrowser:IsShown() then pfBrowser:Hide() else pfBrowser:Show() end',
      '    return',
      '  end',
      '  if input == "" or input == nil or string.lower(input) == "help" then'
    ) -join "`r`n"
    # (pfQuest writes it with brackets, the copy built in had none: either one)
    $old = '  if (input == "" or input == nil) then'
    if (-not $t.Contains($old)) { $old = '  if input == "" or input == nil then' }
    Must $t $old $new
  }
  # built in, its version comes from pfUI's toc; another player's VERSION message
  # before ours is known must not error (9 Nov 2026: endless chat errors)
  "updatenotify.lua" = { param($t)
    $t = & $started $t
    $t = Must $t 'GetAddOnMetadata(arg1, "Version")' 'pfQuestOctoMeta("pfQuest", "Version")'
    Must $t 'if remote > version then' 'if version and remote > version then'
  }
  # The chat hook keeps the game's AddMessage under its own name, not pfQuest's.
  # A standalone pfQuest (any folder name, loaded after pfUI) does
  # "pfQuestHookAddMessage = pfQuestHookAddMessage or AddMessage": finding ours
  # there, it went straight to the game's AddMessage past pfUI's chat - no times,
  # short channels or class colours (9 and 11 Nov 2026, Barbeque and dennis).
  # Questing > off finds the hook by pfQuestOctoParse, wherever pfUI's chat put it.
  "compat\client.lua" = { param($t)
    $t = Must $t "pfQuestHookAddMessage" "pfQuestOctoHookAddMessage"
    $t = $t.Replace("pfQuestHookAddMessage", "pfQuestOctoHookAddMessage")
    # (26 Dec 2026) another add-on may hold the hook: switched off, it only passes lines on
    $t = Must $t "    if text then" ("    -- (pfUI Octo: switched off, modules\questing.lua, it only passes the line on)`r`n" +
      "    if text and not (pfUI and pfUI.questing and pfUI.questing.off) then")
    $re = '(?m)^(\s*)(_G\["ChatFrame"\s*\.\.\s*i\]\.AddMessage = ParseQuestLevels)\s*$'
    if (-not [regex]::IsMatch($t, $re)) { throw "pfQuest changed: chat hook line not found" }
    [regex]::Replace($t, $re, "`$1`$2`r`n`$1_G[`"ChatFrame`" .. i].pfQuestOctoParse = ParseQuestLevels")
  }
}

# pfQuest, then pfQuest-turtle, each in its own .toc order. Turtle's files go
# under db\ (data) or get a "turtle-" name where pfQuest has one the same.
foreach ($rel in (Toc-Files $src $srcToc)) {
  $code = -not $rel.StartsWith("db\")
  Copy-Lua (Join-Path $src $rel) $rel $patches[$rel] $code
}
foreach ($rel in (Toc-Files $turtle $turtleToc)) {
  if ($rel.StartsWith("db\")) { $to = $rel; $code = $false }
  else { $to = "turtle-" + ($rel -replace '\\', '-'); $code = $true }
  Copy-Lua (Join-Path $turtle $rel) $to $null $code
}

# art and licences
Copy-Item -Recurse (Join-Path $src "img") (Join-Path $dst "img")
if (Test-Path (Join-Path $src "compat")) {
  New-Item -ItemType Directory -Force (Join-Path $dst "compat") | Out-Null
  Get-ChildItem (Join-Path $src "compat") -File | Where-Object { $_.Extension -ne ".lua" } | ForEach-Object { Copy-Item $_.FullName (Join-Path $dst "compat") }
}
Copy-Item -Recurse (Join-Path $turtle "img") (Join-Path $dst "turtle-img")
Copy-Item (Join-Path $src "LICENSE") (Join-Path $dst "LICENSE-pfQuest")
Copy-Item (Join-Path $turtle "LICENSE") (Join-Path $dst "LICENSE-pfQuest-turtle")

# versions and saved variables into pfUI.toc
$qv = Toc-Field $srcToc "Version"
$tv = Toc-Field $turtleToc "Version"

# where it came from
$readme = @(
  "UpsiQuest: pfQuest built into UpsiUI - made by tools\Sync-pfQuest.ps1 and tools\pfquest.patch.",
  "",
  "pfQuest and pfQuest-turtle as the OctoWoW launcher installs them (octowow.st/git/lightblade),",
  "by Shagu, Rivi, txtsd and contributors (MIT, see the LICENSE files).",
  "English data only. When the standalone pfQuest add-on is switched on this copy steps aside.",
  "",
  ("pfQuest:        " + $qv),
  ("pfQuest-turtle: " + $tv)
)
[IO.File]::WriteAllText((Join-Path $dst "README.txt"), ($readme -join "`r`n") + "`r`n", $utf8)

# the load list; the first file decides whether this copy runs
$skip = @"
-- pfUI Octo: when the standalone pfQuest add-on is on, every file of this copy
-- returns at its first line. pfQuest's toc says "OptionalDeps: pfUI", so the
-- standalone one loads AFTER pfUI and has not made pfDB yet: whether it is
-- switched on decides (9 Nov 2026: both ran, two of everything, and its chat
-- hook went straight to the game's, past pfUI's chat - no times, class colours
-- or links for anyone who still had pfQuest on).
-- (11 Nov 2026, dennis on Discord: two quest menus on the world map.) Any folder
-- name counts - a download unpacks as "pfQuest-master" - but not pfQuest's
-- add-ons (pfQuest-turtle, pfQuest-icons...), which need pfQuest to load.
local function pfQuestOctoMain(name, enabled, loadable, d1, d2, d3, d4)
  -- (21 Nov 2026) enabled is enough; only an outright "cannot load" (false / 0) leaves it out
  if not (name and enabled and enabled ~= 0) or loadable == false or loadable == 0 then return false end
  local n = string.lower(name)
  if n == "pfui" or not string.find(n, "^pfquest") then return false end
  local d = { d1, d2, d3, d4 }
  for i = 1, 4 do
    if d[i] and string.find(string.lower(d[i]), "^pfquest") then return false end
  end
  return true
end
local function pfQuestOctoStandalone()
  if pfDB ~= nil then return true end
  if type(GetAddOnInfo) ~= "function" then return false end
  local ok, name, _, _, enabled, loadable = pcall(GetAddOnInfo, "pfQuest")
  if ok and name and enabled and enabled ~= 0 and loadable ~= false and loadable ~= 0 then return true end
  if type(GetNumAddOns) ~= "function" then return false end
  local count = GetNumAddOns()
  if type(count) ~= "number" then return false end
  for i = 1, count do
    local n, _, _, en, lo = GetAddOnInfo(i)
    local d1, d2, d3, d4
    if GetAddOnDependencies then d1, d2, d3, d4 = GetAddOnDependencies(i) end
    if pfQuestOctoMain(n, en, lo, d1, d2, d3, d4) then return true end
  end
  return false
end
pfQuestOctoSkip = pfQuestOctoStandalone()
-- Built in, pfQuest's own add-on names are not loaded (or are an old copy left
-- in AddOns): their versions come from pfUI's toc. Every GetAddOnMetadata in the
-- copied code calls this instead.
function pfQuestOctoMeta(addon, field)
  if field == "Version" then
    if addon == "pfQuest" or addon == "pfQuest-tbc" or addon == "pfQuest-wotlk" then
      return GetAddOnMetadata("pfUI", "X-pfQuest-Version")
    elseif addon == "pfQuest-turtle" then
      return GetAddOnMetadata("pfUI", "X-pfQuest-Turtle-Version")
    end
  end
  return GetAddOnMetadata(addon, field)
end
-- (16 Nov 2026, Wolfahrt, again: "pfquest\map.lua:50: attempt to index global 'pfMap'") pfQuest looks through
-- the world map's and the minimap's models for the player arrow with strlower(v:GetModel()). A model another
-- add-on put there may answer with something that is not text (nothing, or the model itself), strlower errors,
-- the file stops there and pfMap is never made. Every such call in the copied code asks this instead: always
-- text, never an error.
function pfQuestOctoModel(v)
  local ok, m = pcall(v.GetModel, v)
  if ok and type(m) == "string" then return string.lower(m) end
  return ""
end
-- This copy loads after pfUI's files but before pfUI has its settings, so pfUI
-- is hidden while pfQuest's files run and put back after (restore.lua):
-- pfQuest starts exactly as it does next to the standalone pfUI.
if not pfQuestOctoSkip then
  pfQuestOctoHidden = { pfUI = pfUI, pfUI_config = pfUI_config }
  pfUI = nil
  pfUI_config = nil

  -- the off switch (Questing page, modules\questing.lua): what pfQuest's files
  -- change is noted here and in restore.lua - the game's functions they replace,
  -- the frames they make, their slash commands - so it can all be put back at
  -- login before anything else starts
  local env = getfenv(0)
  local before, slash, frames = {}, {}, {}
  for k, v in pairs(env) do if type(v) == "function" then before[k] = v end end
  for k in pairs(SlashCmdList or {}) do slash[k] = true end
  local make = CreateFrame
  pfQuestOcto = { before = before, slash = slash, frames = frames, make = make }
  CreateFrame = function(a1, a2, a3, a4)
    local f
    if a4 then f = make(a1, a2, a3, a4) elseif a3 then f = make(a1, a2, a3)
    elseif a2 then f = make(a1, a2) else f = make(a1) end
    table.insert(frames, f)
    return f
  end

  -- (23 Nov 2026, Mr_Rosh: "map could not load" + tracker.lua:260 DoLayout, but the error that started it was
  -- never seen - it comes during the loading screen, before chat.) The first errors raised while pfQuest's
  -- files load are noted; restore.lua puts the old handler back and says the first one in chat at login.
  if type(seterrorhandler) == "function" and type(geterrorhandler) == "function" then
    local prev = geterrorhandler()
    local seen = { prev = prev }
    seen.handler = function(msg)
      if table.getn(seen) < 3 then table.insert(seen, tostring(msg)) end
      if prev then return prev(msg) end
    end
    pfQuestOctoErrors = seen
    seterrorhandler(seen.handler)
  end
end
"@
$restore = @"
-- pfUI Octo: pfQuest's files have run (guard.lua): pfUI back under its name
if pfQuestOctoHidden then
  -- (14 Nov 2026, Khijazi: "/db ... clicking on Objects/Items" = browser.lua:532 "attempt to call field
  -- SetButtonFontColor". pfQuest's files ran with a stand-in pfUI (compat\pfUI.lua); what they call later,
  -- on a click, is the real one. Every helper the stand-in has and the real pfUI lacks goes across.)
  local standin, real = pfUI, pfQuestOctoHidden.pfUI
  if type(standin) == "table" and type(standin.api) == "table" and real and type(real.api) == "table" then
    for k, v in pairs(standin.api) do
      if real.api[k] == nil and k ~= "emulated" then real.api[k] = v end
    end
    for _, k in ipairs({ "font_default", "backdrop", "backdrop_small", "backdrop_no_top" }) do
      if real[k] == nil and standin[k] ~= nil then real[k] = standin[k] end
    end
  end
  pfUI = pfQuestOctoHidden.pfUI
  pfUI_config = pfQuestOctoHidden.pfUI_config
  pfQuestOctoHidden = nil
end

-- what pfQuest's files changed, for the off switch (modules\questing.lua)
if pfQuestOcto and pfQuestOcto.make then
  local env = getfenv(0)
  CreateFrame = pfQuestOcto.make
  pfQuestOcto.make = nil
  local changed, newslash = {}, {}
  for k, v in pairs(pfQuestOcto.before) do
    if env[k] ~= v then changed[k] = v end
  end
  for k in pairs(SlashCmdList or {}) do
    if not pfQuestOcto.slash[k] then newslash[k] = true end
  end
  pfQuestOcto.changed, pfQuestOcto.slash, pfQuestOcto.before = changed, newslash, nil
end

-- the error catcher from guard.lua: the handler it found goes back (unless another add-on set its own since)
local loadErrors = pfQuestOctoErrors
pfQuestOctoErrors = nil
if loadErrors and loadErrors.handler and type(seterrorhandler) == "function" and type(geterrorhandler) == "function"
  and geterrorhandler() == loadErrors.handler then
  seterrorhandler(loadErrors.prev)
end

-- (16 Nov 2026) If pfQuest's map still failed to load, its control-key ticker would error twice a second
-- for the whole session. It is stopped, and one chat line at login says so instead.
-- (23 Nov 2026, Mr_Rosh) The same for the quest tracker: a tracker.lua that stopped half way has no DoLayout and
-- its OnUpdate errored ten times a second (tracker.lua:260, before that :282). It is stopped and hidden.
local brokenTracker = type(pfQuestMapTracker) == "table" and rawget(pfQuestMapTracker, "DoLayout") == nil and true or nil
if not pfQuestOctoSkip and brokenTracker and pfQuestMapTracker.SetScript then
  pfQuestMapTracker:SetScript("OnUpdate", nil)
  pfQuestMapTracker:SetScript("OnEvent", nil)
  pfQuestMapTracker:UnregisterAllEvents()
  pfQuestMapTracker:Hide()
end
if not pfQuestOctoSkip and (pfMap == nil or brokenTracker or (loadErrors and loadErrors[1])) then
  if pfMap == nil then
    if pfQuestControlKey and pfQuestControlKey.SetScript then pfQuestControlKey:SetScript("OnUpdate", nil) end
    pfQuestOctoNoMap = true
  end
  local first = loadErrors and loadErrors[1]
  pfQuestOctoLoadError = first
  local tell = CreateFrame("Frame")
  tell:RegisterEvent("PLAYER_ENTERING_WORLD")
  tell:SetScript("OnEvent", function()
    this:UnregisterAllEvents()
    -- kept in pfUI's saved file (WTF\...\SavedVariables\pfUI.lua) so it can be sent in
    if type(pfUI_cache) == "table" then
      pfUI_cache.pfquesterror = first and (date("%Y-%m-%d %H:%M") .. " " .. first) or nil
    end
    if DEFAULT_CHAT_FRAME then
      -- (27 Nov 2026, Kahno: "overwrites.lua:10: attempt to index global pfDB") no database file loaded at all: files
      -- missing from pfUIpfquestdb (a download that stopped, or antivirus) - say what to do, not an error to report
      if pfDB == nil then
        DEFAULT_CHAT_FRAME:AddMessage("|cff33ffccpfUI Octo|r: |cffff6666pfQuest's database files are missing|r from Interface\\AddOns\\pfUI\\pfquest\\db, so quests and map pins are off. "
          .. "Close the game, delete the pfUI folder and install pfUI Octo again (the launcher, or the pfUI.zip download).")
        return
      end
      local what = (pfMap == nil or brokenTracker) and "pfQuest could not fully load, so quest pins or the quest tracker are off."
        or "pfQuest had an error while loading."
      DEFAULT_CHAT_FRAME:AddMessage("|cff33ffccpfUI Octo|r: " .. what .. (first
        and (" Please report this first error: |cffff6666" .. first .. "|r")
        or " Please report the FIRST red error shown right after logging in."))
    end
  end)
end

-- (27 Nov 2026, Lobo's out-of-memory crash) turtle-patchtable.lua copies Turtle's extra tables into pfQuest's own
-- (items, units, quests, objects, zones... and their enUS names); the "-turtle" copies stayed in memory after that.
-- They are emptied here, only where the table they were merged into exists (their entries live on in it). An empty
-- table stays, so "is Turtle data there" checks (/db version) still work. Nothing is removed from the database.
if not pfQuestOctoSkip and type(pfDB) == "table" then
  for _, t in pairs(pfDB) do
    if type(t) == "table" then
      for k, v in pairs(t) do
        if type(k) == "string" and type(v) == "table" then
          local _, _, base = string.find(k, "^(.+)%-turtle$")
          if base and type(t[base]) == "table" then t[k] = {} end
        end
      end
    end
  end
  for _, k in ipairs({ "minimap", "meta" }) do
    if type(pfDB[k .. "-turtle"]) == "table" and type(pfDB[k]) == "table" then pfDB[k .. "-turtle"] = {} end
  end
end
-- (18 Nov 2026) out-of-memory crashes (#132 in DXVK's d3d9.dll at logins and after /reload): reading pfQuest's 32 MB
-- of data leaves its read-in garbage behind; Lua 5.0 would let it pile up to twice the database before cleaning.
-- Cleaned here once, during the loading screen (gcmid.lua does the same after the base database).
if pfUI_LoadMark then pfUI_LoadMark("pfQuest's data read") end
collectgarbage()
if pfUI_LoadMark then pfUI_LoadMark("pfQuest's clean-up") end
"@
$gcmid = @"
if pfQuestOctoSkip then return end
-- pfUI Octo (written by tools\Sync-pfQuest.ps1): the base database is read - clean its read-in garbage now, during
-- the loading screen, before the Turtle data doubles it (out-of-memory crashes in d3d9.dll, 18 Nov 2026)
if pfUI_LoadMark then pfUI_LoadMark("pfQuest's data read") end
collectgarbage()
if pfUI_LoadMark then pfUI_LoadMark("pfQuest's clean-up") end
"@
[IO.File]::WriteAllText((Join-Path $dst "guard.lua"), ($skip -replace "`r?`n", "`r`n"), $utf8)
[IO.File]::WriteAllText((Join-Path $dst "restore.lua"), ($restore -replace "`r?`n", "`r`n"), $utf8)
[IO.File]::WriteAllText((Join-Path $dst "gcmid.lua"), ($gcmid -replace "`r?`n", "`r`n"), $utf8)
$xml = New-Object Text.StringBuilder
[void]$xml.Append("<Ui xmlns=`"http://www.blizzard.com/wow/ui/`">`r`n")
[void]$xml.Append("  <Script file=`"guard.lua`"/>`r`n")
foreach ($rel in $load) {
  [void]$xml.Append("  <Script file=`"$rel`"/>`r`n")
  if ($rel -eq "db\init.lua") {
    foreach ($l in "", "-names", "-items", "-places", "-quests", "-texts") { [void]$xml.Append("  <Script file=`"db\pack$l.lua`"/>`r`n") }
    [void]$xml.Append("  <Script file=`"gcmid.lua`"/>`r`n")
  }
}
[void]$xml.Append("  <Script file=`"restore.lua`"/>`r`n")
[void]$xml.Append("</Ui>`r`n")
[IO.File]::WriteAllText((Join-Path $dst "pfquest.xml"), $xml.ToString(), $utf8)

$perl = (Get-Command perl -ErrorAction SilentlyContinue).Source
if (-not $perl) { $perl = "C:\Program Files\Git\usr\bin\perl.exe" }
$luaHost = Join-Path $pfui "..\DmorphOcto\tools\LuaHost\bin\LuaHost.exe"
if (-not (Test-Path $luaHost)) { throw "LuaHost not built (DmorphOcto\tools\run_tests.ps1): the quest database cannot be packed" }
function Lf([string]$folder) {
  foreach ($f in Get-ChildItem -Recurse -File $folder | Where-Object { $_.Extension -in ".lua", ".xml", ".txt" -and $_.Name -notlike "pack-*" }) {
    $was = [IO.File]::ReadAllBytes($f.FullName)
    $latin = [Text.Encoding]::GetEncoding(28591)
    $text = $latin.GetString($was)
    if ($text.Contains("`r`n")) { [IO.File]::WriteAllBytes($f.FullName, $latin.GetBytes($text.Replace("`r`n", "`n"))) }
  }
}
Push-Location $work
try {
  # (24 Dec 2026) what players read in these files says UpsiUI (tools\Rebrand.pl: texts only), then paths and the add-on's
  # name for either folder name (tools\Folder.pl)
  $lua = @(Get-ChildItem -Recurse -Filter *.lua $dst | ForEach-Object { $_.FullName.Substring($work.Length + 1).Replace("\", "/") } | Where-Object { $_ -notmatch "/db/" })
  & $perl (Join-Path $PSScriptRoot "Rebrand.pl") apply @lua
  if ($LASTEXITCODE -ne 0) { throw "Rebrand.pl failed" }
  & $perl (Join-Path $PSScriptRoot "Folder.pl") @lua
  if ($LASTEXITCODE -ne 0) { throw "Folder.pl failed" }
  Lf $dst
  Lf $raw

  # our own changes
  if ($MakePatch) {
    New-Item -ItemType Directory -Force "a", "b" | Out-Null
    Move-Item "pfquest" "a\pfquest"
    Copy-Item -Recurse $ours "b\pfquest"
    Remove-Item "b\pfquest\db\pack*.lua"
    Lf (Join-Path $work "b")
    & git -c core.autocrlf=false -c core.safecrlf=false -c core.quotepath=false diff --no-index --no-color --no-prefix --no-renames -U3 "--output=$patchFile" a b 2>$null
    $text = [IO.File]::ReadAllLines($patchFile)
    if ($text -match "^Binary files") { throw "a picture of ours differs from pfQuest's: the patch cannot hold it" }
    "tools\pfquest.patch: {0} lines, {1} files" -f $text.Count, @($text -match "^diff --git").Count
    return
  }
  & git -c core.autocrlf=false apply --whitespace=nowarn $patchFile
  if ($LASTEXITCODE -ne 0) { throw "tools\pfquest.patch does not fit this pfQuest: nothing was changed. Put the parts it names in by hand (the plain files are in $dst), then -MakePatch." }

  # the packed database (the bits of text that got a number stay those of the last one: quick)
  Copy-Item (Join-Path $ours "db\pack.lua") (Join-Path $dst "db\pack.lua")
  Copy-Item -Recurse (Join-Path $PSScriptRoot "pfquest-pack") (Join-Path $work "tools\pfquest-pack")
  $env:WORDS = Join-Path $ours "db\pack-texts.lua"
  & $luaHost "tools\pfquest-pack\build.lua"
  $built = $LASTEXITCODE
  Remove-Item Env:WORDS
  if ($built -ne 0) { throw "tools\pfquest-pack\build.lua failed" }

  if ($Out) {
    Copy-Item -Recurse -Force (Join-Path $work "*") $Out
  } else {
    foreach ($p in @(@($dst, $ours), @($raw, (Join-Path $PSScriptRoot "pfquest-src")))) {
      if (Test-Path $p[1]) { Remove-Item -Recurse -Force $p[1] }
      Copy-Item -Recurse $p[0] $p[1]
    }
  }
} finally {
  Pop-Location
  if (Test-Path $work) { Remove-Item -Recurse -Force $work }
}
if ($Out) { return }

# versions and saved variables into pfUI.toc, then the second .toc
$tocPath = Join-Path $pfui "pfUI.toc"
$toc = [IO.File]::ReadAllText($tocPath)
$toc = [regex]::Replace($toc, '(?m)^## X-pfQuest-Version:.*$', "## X-pfQuest-Version: $qv")
if ($toc -match '(?m)^## X-pfQuest-Turtle-Version:') {
  $toc = [regex]::Replace($toc, '(?m)^## X-pfQuest-Turtle-Version:.*$', "## X-pfQuest-Turtle-Version: $tv")
} else {
  $toc = [regex]::Replace($toc, '(?m)^(## X-pfQuest-Version:.*)$', "`$1`r`n## X-pfQuest-Turtle-Version: $tv")
}
foreach ($kind in "SavedVariables", "SavedVariablesPerCharacter") {
  $want = @()
  foreach ($t in $srcToc, $turtleToc) { $f = Toc-Field $t $kind; if ($f) { $want += ($f -split ',\s*') } }
  $m = [regex]::Match($toc, '(?m)^## ' + $kind + ': (.*?)\r?$')
  $have = $m.Groups[1].Value -split ',\s*'
  $add = $want | Where-Object { $_ -and ($have -notcontains $_) }
  if ($add) { $toc = $toc.Replace($m.Value.TrimEnd("`r"), ("## " + $kind + ": " + (($have + $add) -join ", "))) }
}
[IO.File]::WriteAllText($tocPath, $toc, $utf8)
Push-Location $pfui
try {
  & $perl (Join-Path $PSScriptRoot "MakeToc.pl")
  if ($LASTEXITCODE -ne 0) { throw "MakeToc.pl failed" }
} finally { Pop-Location }
$size = (Get-ChildItem -Recurse $ours | Measure-Object -Sum Length).Sum
"pfquest\: {0} files, {1:N1} MB, pfQuest {2}, pfQuest-turtle {3}" -f (Get-ChildItem -Recurse -File $ours).Count, ($size / 1MB), $qv, $tv
