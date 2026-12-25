# UpsiUI: puts the raid mark set picked on Settings > Art > Raid marks into the game as Data\patch-!.mpq.
#
# (6 Dec 2026, user: "make sure they change to the ones we have selected in the menu everytime ? even if it needs a
# reload") The mark over a head with nameplates off is drawn by the game itself from
# Interface\TargetingFrame\UI-RaidTargetingIcons.blp, which an addon can't change. img\marks\mpq\<set>.mpq holds each
# set as that file (tools\MakeMarkMpq, one per img\marks\<set>.tga). The game reads Data only when it starts, so this
# runs BEFORE the game: from the "Play OctoWoW" shortcut (Octo Installer), "Install UpsiUI DLLs.bat" and the Octo
# Installer.
#
# Which set: pfUI_config.art.marks in the per-character pfUI.lua written last (the character played last; the game
# writes it at logout / reload). "The game's" and "pfUI's own" have no file: ours is taken out, so the game's own show.
# A patch-!.mpq that isn't ours is left alone. Ours = the hash written to Data\patch-!.octo, or any set's file here.
#
#   powershell -ExecutionPolicy Bypass -File tools\Sync-RaidMarks.ps1 [-GameDir C:\path\to\OctoWoW] [-Check] [-Quiet]
param([string]$GameDir = "", [switch]$Check, [switch]$Quiet)
$ErrorActionPreference = "Stop"

function Say([string]$text, [string]$colour = "") {
  if ($Quiet) { return }
  if ($colour) { Write-Host ("  " + $text) -ForegroundColor $colour } else { Write-Host ("  " + $text) }
}

# (11 Dec 2026) the login screen account panel rides along: this script already runs before every game start from the
# Play OctoWoW shortcut, "Install UpsiUI DLLs.bat" and the Octo Installer (its output goes to the same window).
$login = Join-Path $PSScriptRoot "Sync-LoginScreen.ps1"
if (Test-Path -LiteralPath $login) {
  try { & $login -GameDir $GameDir -Check:$Check -Quiet:$Quiet } catch { Say ("Login screen: could not be put in ({0})." -f $_.Exception.Message) "Yellow" }
}

# (25 Dec 2026) the languages and the chat translator, inside UpsiUI, get their links beside it
$links = Join-Path $PSScriptRoot "Link-OnDemand.ps1"
if (Test-Path -LiteralPath $links) {
  try { & $links -Check:$Check -Quiet:$Quiet } catch { Say ("Languages: could not be added ({0})." -f $_.Exception.Message) "Yellow" }
}

$here = [IO.Path]::GetFullPath($PSScriptRoot)
$pfui = Split-Path $here -Parent
if (-not $GameDir) {
  $dir = $pfui
  while ($dir -and -not (Test-Path (Join-Path $dir "WoW.exe"))) { $dir = Split-Path $dir -Parent }
  $GameDir = $dir
}
if (-not $GameDir -or -not (Test-Path (Join-Path $GameDir "Data"))) { Say "Raid marks over heads: no game folder with a Data folder found - skipped." "Yellow"; exit 0 }
$mpqDir = Join-Path $pfui "img\marks\mpq"
if (-not (Test-Path $mpqDir)) { Say "Raid marks over heads: img\marks\mpq is missing (update UpsiUI) - skipped." "Yellow"; exit 0 }

# the set picked by the character played last
$key, $who = $null, $null
$wtf = Join-Path $GameDir "WTF\Account"
if (Test-Path $wtf) {
  $files = Get-ChildItem -Path $wtf -Recurse -Include "UpsiUI.lua", "pfUI.lua" -ErrorAction SilentlyContinue |
    Where-Object { $_.Directory.Name -eq "SavedVariables" -and $_.Directory.Parent.Parent.Parent.Name -ne "Account" -and
      $_.Directory.Parent.Parent.Parent.Parent -and $_.Directory.Parent.Parent.Parent.Parent.Name -eq "Account" } |
    Sort-Object LastWriteTime -Descending
  foreach ($f in $files) {
    $inArt = $false
    foreach ($l in [IO.File]::ReadLines($f.FullName)) {
      if (-not $inArt) { if ($l -match '^\t\["art"\] = \{') { $inArt = $true } ; continue }
      if ($l -match '^\t\}') { break }
      if ($l -match '^\t\t\["marks"\] = "([^"]*)"') { $key = $Matches[1]; break }
    }
    $who = $f.Directory.Parent.Name
    break
  }
}

$dst = Join-Path $GameDir "Data\patch-!.mpq"
$note = Join-Path $GameDir "Data\patch-!.octo"
$ours = @{}
foreach ($m in Get-ChildItem $mpqDir -Filter *.mpq) { $ours[(Get-FileHash $m.FullName -Algorithm SHA256).Hash] = $true }
if (Test-Path -LiteralPath $note) { $ours[([IO.File]::ReadAllText($note)).Trim()] = $true }
$have = $null
if (Test-Path -LiteralPath $dst) { $have = (Get-FileHash -LiteralPath $dst -Algorithm SHA256).Hash }
if ($have -and -not $ours[$have]) { Say "Raid marks over heads: Data\patch-!.mpq is there but isn't ours - left alone." "Yellow"; exit 0 }

if (-not $key) {
  # nothing picked yet (or no character played): the Relics set, as the installers put in before
  $key = "relics"
}
$src = Join-Path $mpqDir ($key + ".mpq")
$label = $key + $(if ($who) { " (picked by $who)" } else { "" })
if (-not (Test-Path -LiteralPath $src)) {
  # "The game's" / "pfUI's own" (no file): the game's own marks
  if (-not $have) { exit 0 }
  if ($Check) { Say "Raid marks over heads: $label - ours would be taken out, so the game's own show." "Cyan"; exit 0 }
  Remove-Item -LiteralPath $dst -Force
  Remove-Item -LiteralPath $note -Force -ErrorAction SilentlyContinue
  Say "Raid marks over heads: $label - ours taken out, the game's own show from its next start." "Green"
  exit 0
}
$want = (Get-FileHash -LiteralPath $src -Algorithm SHA256).Hash
if ($have -eq $want) { Say "Raid marks over heads: $label - already in."; exit 0 }
if ($Check) { Say "Raid marks over heads: $label would be put in (Data\patch-!.mpq)." "Cyan"; exit 0 }
Copy-Item -LiteralPath $src -Destination $dst -Force
[IO.File]::WriteAllText($note, $want)
Say "Raid marks over heads: $label put in (Data\patch-!.mpq) - the game shows them from its next start." "Green"
exit 0
