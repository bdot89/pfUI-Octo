# Hours of work per add-on, from the times of our own saves in git (25 Dec 2026). Run before a release: it writes CO.HOURS in
# modules\coffee.lua (UpsiUI) and prints the others, for the coffee panels of OctoBG and DMorph.
# Saves less than an hour apart are one stretch of work; each stretch counts from half an hour before its first save.
# "all" = every add-on on one time line, so two worked on at once count once. Rounded down to 10 hours.
param([switch]$NoWrite)
$addons = (Resolve-Path "$PSScriptRoot\..\..").Path
$me = (Resolve-Path "$PSScriptRoot\..").Path
function Get-WorkHours($times) {
  $t = @($times | Sort-Object)
  if ($t.Count -eq 0) { return $null }
  $sec = 1800; $prev = $t[0]; $days = @{}
  foreach ($x in $t) {
    if ($x - $prev -gt 3600) { $sec += 1800 } else { $sec += $x - $prev }
    $prev = $x
    $days[[int][math]::Floor($x / 86400)] = 1
  }
  [pscustomobject]@{ Hours = [math]::Floor($sec / 36000) * 10; Days = $days.Count; First = [DateTimeOffset]::FromUnixTimeSeconds($t[0]).ToString("d MMM yyyy", [cultureinfo]::InvariantCulture) }
}
$all = @(); $own = $null
foreach ($d in Get-ChildItem $addons -Directory) {
  if (-not (Test-Path "$($d.FullName)\.git")) { continue }
  $times = @(git -C $d.FullName log --author=bdot --since=2026-10-01 --format=%at | ForEach-Object { [long]$_ })
  if ($times.Count -eq 0) { continue }
  $all += $times
  $r = Get-WorkHours $times
  if ($d.FullName -eq $me) { $own = $r }
  "{0,-18} about {1,4} hours, {2,3} days, since {3}" -f $d.Name, $r.Hours, $r.Days, $r.First
}
$r = Get-WorkHours $all
"{0,-18} about {1,4} hours, {2,3} days, since {3}" -f "all", $r.Hours, $r.Days, $r.First
if ($own -and -not $NoWrite) {
  $file = "$me\modules\coffee.lua"
  $text = [IO.File]::ReadAllText($file)
  $new = [regex]::Replace($text, 'CO\.HOURS, CO\.SINCE = \d+,', "CO.HOURS, CO.SINCE = $($own.Hours),")
  if ($new -ne $text) { [IO.File]::WriteAllText($file, $new, (New-Object Text.UTF8Encoding $false)); "coffee.lua: $($own.Hours) hours" }
}
