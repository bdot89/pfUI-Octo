# UpsiUI: env\game_<lang>.lua and env\game_names.lua from the client's own files (25 Dec 2026; see MakeGameWords.pl).
#   powershell -ExecutionPolicy Bypass -File tools\MakeGameWords.ps1 [-Langs ruRU,deDE,...] [-Work <folder>]
# Reads the client's MPQs (read only, OctoBG\tools\MpqRead.ps1), the highest patch wins. After a client patch: run again.
param([string[]]$Langs = @("ruRU"), [string]$Work = (Join-Path $env:TEMP "upsiui-gamewords"))
$ErrorActionPreference = "Stop"
$Langs = $Langs -split ","
$root = Split-Path -Parent $PSScriptRoot
$mpq = Join-Path $root "..\OctoBG\tools\MpqRead.ps1"
$cur = Join-Path $Work "cur"
New-Item -ItemType Directory -Force $Work, $cur | Out-Null
$order = "interface", "patch", "patch-1", "patch-2", "patch-3", "patch-4", "patch-5"
$addons = "AuctionUI", "BattlefieldMinimap", "BindingUI", "CombatText", "CraftUI", "GMSurveyUI", "InspectUI", "MacroUI", "RaidUI", "TalentUI", "TradeSkillUI", "TrainerUI" | ForEach-Object { "Blizzard_$_" }
$addons += "Turtle_General", "Turtle_GroupUI"
$tocs = @{ "Interface\FrameXML\FrameXML.toc" = "Interface\FrameXML" }
foreach ($a in $addons) { $tocs["Interface\AddOns\$a\$a.toc"] = "Interface\AddOns\$a" }
& $mpq -OutDir (Join-Path $Work "toc") -Names @($tocs.Keys) | Out-Null
$names = @()
foreach ($t in $tocs.Keys) {
  $file = $null
  foreach ($d in $order) { $p = Join-Path $Work ("toc\$d\" + $t.Replace("\", "_")); if (Test-Path $p) { $file = $p } }
  if (-not $file) { Write-Host "not in the client: $t"; continue }
  foreach ($line in Get-Content $file) {
    $l = $line.Trim()
    if ($l -eq "" -or $l.StartsWith("#")) { continue }
    $names += $tocs[$t] + "\" + $l
    if ($l -like "*.xml") { $names += $tocs[$t] + "\" + ($l -replace '\.xml$', '.lua') }
  }
}
& $mpq -OutDir (Join-Path $Work "all") -Names @($names | Select-Object -Unique) | Out-Null
foreach ($d in $order) { $p = Join-Path $Work "all\$d"; if (Test-Path $p) { Copy-Item (Join-Path $p "*") $cur -Force } }
Push-Location $root
$perl = (Get-Command perl -ErrorAction SilentlyContinue).Source
if (-not $perl) { $perl = "C:\Program Files\Git\usr\bin\perl.exe" }
try { & $perl tools/MakeGameWords.pl ($cur -replace '\\', '/') @Langs } finally { Pop-Location }
