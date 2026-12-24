# UpsiUI: the login screen account panel (11 Dec 2026). Runs BEFORE the game (Play OctoWoW shortcut,
# "Install UpsiUI DLLs.bat", Octo Installer): the game reads Data only when it starts.
#
# 1. Puts img\login\patch-l.mpq in as Data\patch-l.mpq (Interface\GlueXML\AccountLogin.lua/.xml; sources in
#    tools\loginscreen\, built by tools\loginscreen\Build.ps1). Settings > General "Login Screen Account Panel" off
#    (pfUI_config.global.loginpanel = "0" for the character played last) takes ours out again: the game's own list.
#    A patch-l.mpq that isn't ours is left alone. Ours = the hash in Data\patch-l.octo or the shipped file's hash.
# 2. Keeps the saved accounts for good: the game writes WTF\Config.wtf only when it closes normally, so a crash can lose
#    the accountName line. Its last good copy is kept in WTF\OctoAccounts.bak (this PC only, never shipped); when the
#    line is gone or empty and the copy has accounts, the copy is put back. Accounts are only ever removed with the
#    panel's Remove button (that writes the shorter list, which then becomes the copy).
#
#   powershell -ExecutionPolicy Bypass -File tools\Sync-LoginScreen.ps1 [-GameDir C:\path\to\OctoWoW] [-Check] [-Quiet]
param([string]$GameDir = "", [switch]$Check, [switch]$Quiet)
$ErrorActionPreference = "Stop"

function Say([string]$text, [string]$colour = "") {
  if ($Quiet) { return }
  if ($colour) { Write-Host ("  " + $text) -ForegroundColor $colour } else { Write-Host ("  " + $text) }
}

$here = [IO.Path]::GetFullPath($PSScriptRoot)
$pfui = Split-Path $here -Parent
if (-not $GameDir) {
  $dir = $pfui
  while ($dir -and -not (Test-Path (Join-Path $dir "WoW.exe"))) { $dir = Split-Path $dir -Parent }
  $GameDir = $dir
}
if (-not $GameDir -or -not (Test-Path (Join-Path $GameDir "Data"))) { Say "Login screen: no game folder with a Data folder found - skipped." "Yellow"; exit 0 }
if (Get-Process -Name WoW -ErrorAction SilentlyContinue) { Say "Login screen: the game is running - nothing changed." "Yellow"; exit 0 }

# --- 2. saved accounts backup / restore (before anything else) ---
$cfg = Join-Path $GameDir "WTF\Config.wtf"
$bak = Join-Path $GameDir "WTF\OctoAccounts.bak"
if (Test-Path -LiteralPath $cfg) {
  $lines = [IO.File]::ReadAllLines($cfg)
  $at = -1
  for ($i = 0; $i -lt $lines.Length; $i++) { if ($lines[$i] -match '^SET accountName ') { $at = $i; break } }
  $value = if ($at -ge 0 -and $lines[$at] -match '^SET accountName "(.*)"\s*$') { $Matches[1] } else { "" }
  if ($value -match '\S+ \S+') {
    if (-not $Check) { [IO.File]::WriteAllText($bak, $value) }
  } elseif ((Test-Path -LiteralPath $bak) -and ([IO.File]::ReadAllText($bak) -match '\S+ \S+')) {
    $saved = ([IO.File]::ReadAllText($bak)).Trim()
    if ($Check) { Say "Login screen: saved accounts are missing from Config.wtf - they would be put back." "Cyan" }
    else {
      $line = 'SET accountName "' + $saved + '"'
      if ($at -ge 0) { $lines[$at] = $line } else { $lines += $line }
      [IO.File]::WriteAllLines($cfg, $lines)
      Say "Login screen: saved accounts were lost by the game (crash?) - put back from WTF\OctoAccounts.bak." "Green"
    }
  }
}

# --- 1. the panel itself ---
$src = Join-Path $pfui "img\login\patch-l.mpq"
if (-not (Test-Path -LiteralPath $src)) { Say "Login screen: img\login\patch-l.mpq is missing (update UpsiUI) - skipped." "Yellow"; exit 0 }

$on, $who = $true, $null
$wtf = Join-Path $GameDir "WTF\Account"
if (Test-Path $wtf) {
  $files = Get-ChildItem -Path $wtf -Recurse -Include "UpsiUI.lua", "pfUI.lua" -ErrorAction SilentlyContinue |
    Where-Object { $_.Directory.Name -eq "SavedVariables" -and $_.Directory.Parent.Parent.Parent.Parent -and
      $_.Directory.Parent.Parent.Parent.Parent.Name -eq "Account" } | Sort-Object LastWriteTime -Descending
  foreach ($f in $files) {
    $inGlobal = $false
    foreach ($l in [IO.File]::ReadLines($f.FullName)) {
      if (-not $inGlobal) { if ($l -match '^\t\["global"\] = \{') { $inGlobal = $true }; continue }
      if ($l -match '^\t\}') { break }
      if ($l -match '^\t\t\["loginpanel"\] = "0"') { $on = $false; break }
    }
    $who = $f.Directory.Parent.Name
    break
  }
}

$dst = Join-Path $GameDir "Data\patch-l.mpq"
$note = Join-Path $GameDir "Data\patch-l.octo"
$want = (Get-FileHash -LiteralPath $src -Algorithm SHA256).Hash
$ours = @{ $want = $true }
if (Test-Path -LiteralPath $note) { $ours[([IO.File]::ReadAllText($note)).Trim()] = $true }
$have = $null
if (Test-Path -LiteralPath $dst) { $have = (Get-FileHash -LiteralPath $dst -Algorithm SHA256).Hash }
if ($have -and -not $ours[$have]) { Say "Login screen: Data\patch-l.mpq is there but isn't ours - left alone." "Yellow"; exit 0 }

if (-not $on) {
  if (-not $have) { exit 0 }
  if ($Check) { Say "Login screen: switched off ($who) - ours would be taken out." "Cyan"; exit 0 }
  Remove-Item -LiteralPath $dst -Force
  Remove-Item -LiteralPath $note -Force -ErrorAction SilentlyContinue
  Say "Login screen: switched off ($who) - ours taken out, the game's own list shows from its next start." "Green"
  exit 0
}
if ($have -eq $want) { Say "Login screen: account panel already in."; exit 0 }
if ($Check) { Say "Login screen: account panel would be put in (Data\patch-l.mpq)." "Cyan"; exit 0 }
Copy-Item -LiteralPath $src -Destination $dst -Force
[IO.File]::WriteAllText($note, $want)
Say "Login screen: account panel put in (Data\patch-l.mpq) - shows from the next game start." "Green"
exit 0
