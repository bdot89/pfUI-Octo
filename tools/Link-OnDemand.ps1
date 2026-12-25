<#
  UpsiUI :: Link-OnDemand.ps1 (25 Dec 2026)
  The languages and the chat translator are small add-ons inside UpsiUI (ondemand\UpsiUI_deDE, UpsiUI_Translate ...), so an
  update of the one UpsiUI folder brings them along. The game only looks at direct children of Interface\AddOns, so each
  gets a link there (a junction: no admin rights, no second copy; BigWigs' raid packs work the same way). The game reads
  one only when its language is picked / the translator is on: nobody else pays anything.
  Run by "Add languages.bat", and by tools\Sync-RaidMarks.ps1 (= "Play OctoWoW" shortcut, "Install UpsiUI DLLs.bat", Octo Installer).
  A folder of that name that is not ours is left alone. Where links are not possible the files are copied.
    powershell -ExecutionPolicy Bypass -File tools\Link-OnDemand.ps1 [-Check] [-Quiet]
#>
param([switch]$Check, [switch]$Quiet)
$ErrorActionPreference = "Stop"
function Say([string]$text) { if (-not $Quiet) { Write-Host "  $text" } }
$root = Split-Path ([IO.Path]::GetFullPath($PSScriptRoot)) -Parent
$addons = Split-Path $root -Parent
$from = Join-Path $root "ondemand"
if (-not (Test-Path -LiteralPath $from)) { Say "Languages: this UpsiUI copy has no ondemand folder - skipped."; exit 0 }
$new = 0; $bad = 0; $all = 0
foreach ($d in Get-ChildItem -LiteralPath $from -Directory) {
  if (-not (Test-Path -LiteralPath (Join-Path $d.FullName ($d.Name + ".toc")))) { continue }
  $all++
  $to = Join-Path $addons $d.Name
  $it = Get-Item -LiteralPath $to -Force -ErrorAction SilentlyContinue
  if ($it -and $it.LinkType -eq "Junction") {
    if ("$(@($it.Target)[0])".TrimEnd("\") -ieq $d.FullName) { continue }
    if ($Check) { Say "$($d.Name): the link would be renewed."; $new++; continue }
    [IO.Directory]::Delete($to)   # (only the link goes, never what it points to)
    $it = $null
  }
  if ($it) {
    # a real folder: ours (from a zip) is brought up to date, anybody else's stays
    $toc = Join-Path $to ($d.Name + ".toc")
    if (-not (Test-Path -LiteralPath $toc) -or -not ([IO.File]::ReadAllText($toc) -match '(?m)^## Author: Bdot89')) { Say "$($d.Name): another folder has that name - left as it is."; $bad++; continue }
  } else {
    if ($Check) { Say "$($d.Name): would be added."; $new++; continue }
    try { New-Item -ItemType Junction -Path $to -Target $d.FullName | Out-Null; $new++; Say "$($d.Name): added."; continue } catch { }
    New-Item -ItemType Directory -Path $to -Force | Out-Null
  }
  $n = 0
  foreach ($f in Get-ChildItem -LiteralPath $d.FullName -File) {
    $t = Join-Path $to $f.Name
    if ((Test-Path -LiteralPath $t) -and (Get-FileHash -LiteralPath $t).Hash -eq (Get-FileHash -LiteralPath $f.FullName).Hash) { continue }
    $n++
    if (-not $Check) { Copy-Item -LiteralPath $f.FullName -Destination $t -Force }
  }
  if ($n) { $new++; Say "$($d.Name): $(if ($Check) { 'would be brought' } else { 'brought' }) up to date." }
}
if ($bad) { exit 1 }
if (-not $new) { Say "Languages and chat translator: all $all are in place." }
elseif (-not $Check) { Say "Languages and chat translator: ready. Start the game again if it is running." }
exit 0
