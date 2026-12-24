# pfUI Octo :: copy the newest raid times into octorank\RaidTimes.lua (12 Dec 2026).
# Javelin on Discord: "I keep getting these msgs even tho i update the pfui regularly" - pfUI's built-in OctoRanks
# said its raid times were 12 days old, because only Sync-OctoRank.ps1 copied them, and only from the OctoRank
# add-on's folder, which nobody refreshes. WhoDidIt's tools\Publish-RaidTimes.ps1 writes WhoDidIt\RaidTimes.lua
# daily: this takes that file (or OctoRank's, whichever is newer) when it is newer than pfUI's.
# Run before every pfUI Octo release:
#   powershell -ExecutionPolicy Bypass -File tools\Sync-RaidTimes.ps1
param([string]$AddOns = (Split-Path -Parent (Split-Path -Parent $PSScriptRoot)))
$ErrorActionPreference = "Stop"
$utf8 = New-Object Text.UTF8Encoding($false)
$dst = Join-Path (Split-Path -Parent $PSScriptRoot) "octorank\RaidTimes.lua"
$skip = "if ORANK_SKIP then return end "

function Read-Synced($path) {
  if (-not (Test-Path -LiteralPath $path)) { return 0 }
  $m = [regex]::Match([IO.File]::ReadAllText($path, $utf8), 'WDI_RAIDTIMES = \{ synced = (\d+)')
  if ($m.Success) { return [long]$m.Groups[1].Value } else { return 0 }
}

$have = Read-Synced $dst
$best, $bestAt = $null, $have
foreach ($cand in @((Join-Path $AddOns "WhoDidIt\RaidTimes.lua"), (Join-Path $AddOns "OctoRank\RaidTimes.lua"))) {
  $at = Read-Synced $cand
  if ($at -gt $bestAt) { $best, $bestAt = $cand, $at }
}
$when = { param($t) if ($t -gt 0) { [DateTimeOffset]::FromUnixTimeSeconds($t).ToString("yyyy-MM-dd HH:mm") + " UTC" } else { "none" } }
if (-not $best) {
  "Raid times already the newest ($(& $when $have))."
  return
}
$text = [IO.File]::ReadAllText($best, $utf8)
if (-not $text.StartsWith($skip)) { $text = $skip + $text }
[IO.File]::WriteAllText($dst, $text, $utf8)
"Raid times: $(& $when $have) -> $(& $when $bestAt) (from $best)"
