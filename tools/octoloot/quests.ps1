# OctoLoot builder: each instance's quests (26 Nov 2026) as FACTS from Atlas-CFM's quest data (which quest ids belong to
# which instance for which side, and the item ids each rewards; "Pick One" = a choice). Its notes and descriptions are
# its own writing and are not taken: names, objectives, givers, places and chains come from pfQuest's database at run time.
# Writes quests.tsv in the work folder: instance key, side (A / H), quest id, pick (1 = choose one), reward ids.
$ErrorActionPreference = "Stop"
$here = $(if ($env:OCTOLOOT_WORK) { $env:OCTOLOOT_WORK } else { Join-Path $env:TEMP "octoloot-work" })
$atlas = $(if ($env:OCTOLOOT_ATLAS) { $env:OCTOLOOT_ATLAS } else { Join-Path $PSScriptRoot "..\..\..\Atlas-CFM" })
$src = Join-Path $atlas "Locales\enUS\QuestData.lua"
$t = [IO.File]::ReadAllText((Resolve-Path $src))
$out = New-Object System.Collections.ArrayList
$rx = [regex]'kQuestInstanceData\.(\w+)\.(Alliance|Horde)\[(\d+)\]\s*=\s*\{'
$ms = $rx.Matches($t)
for ($i = 0; $i -lt $ms.Count; $i++) {
  $m = $ms[$i]
  $end = $(if ($i + 1 -lt $ms.Count) { $ms[$i + 1].Index } else { $t.Length })
  $blk = $t.Substring($m.Index, $end - $m.Index)
  $id = [regex]::Match($blk, '\bId\s*=\s*(\d+)')
  if (-not $id.Success) { continue }
  $pick = $(if ($blk -match 'Text\s*=\s*"[^"]*Pick One') { 1 } else { 0 })
  $rw = ""
  $r = [regex]::Match($blk, 'Rewards\s*=\s*\{([\s\S]*?)\n\s*\}')
  if ($r.Success) { $rw = (([regex]::Matches($r.Groups[1].Value, '\bid\s*=\s*(\d+)') | % { $_.Groups[1].Value }) -join ",") }
  [void]$out.Add(("{0}`t{1}`t{2}`t{3}`t{4}" -f $m.Groups[1].Value, $m.Groups[2].Value.Substring(0, 1), $id.Groups[1].Value, $pick, $rw))
}
# (16 Dec 2026, exotico: "it has more quests") a quest both sides share is written once and pointed at:
# kQuestInstanceData.X.Horde[1] = kQuestInstanceData.X.Alliance[1] - those were skipped before
$seen = @{}
foreach ($line in $out) { $f = $line -split "`t"; $seen["$($f[0])`t$($f[1])`t$($f[2])"] = 1 }
$ax = [regex]'kQuestInstanceData\.(\w+)\.(Alliance|Horde)\[(\d+)\]\s*=\s*kQuestInstanceData\.(\w+)\.(Alliance|Horde)\[(\d+)\]'
# the index of each block: instance.side.n -> its fields
$idx = @{}
for ($i = 0; $i -lt $ms.Count; $i++) {
  $m = $ms[$i]
  $end = $(if ($i + 1 -lt $ms.Count) { $ms[$i + 1].Index } else { $t.Length })
  $blk = $t.Substring($m.Index, $end - $m.Index)
  $id = [regex]::Match($blk, '\bId\s*=\s*(\d+)')
  if ($id.Success) { $idx["$($m.Groups[1].Value).$($m.Groups[2].Value).$($m.Groups[3].Value)"] = $id.Groups[1].Value }
}
foreach ($a in $ax.Matches($t)) {
  $qid = $idx["$($a.Groups[4].Value).$($a.Groups[5].Value).$($a.Groups[6].Value)"]
  if (-not $qid) { continue }
  $src2 = $out | Where-Object { ($_ -split "`t")[2] -eq $qid } | Select-Object -First 1
  if (-not $src2) { continue }
  $f = $src2 -split "`t"
  $side = $a.Groups[2].Value.Substring(0, 1)
  $k = "$($a.Groups[1].Value)`t$side`t$qid"
  if ($seen[$k]) { continue }
  $seen[$k] = 1
  [void]$out.Add(("{0}`t{1}`t{2}`t{3}`t{4}" -f $a.Groups[1].Value, $side, $qid, $f[3], $f[4]))
}
# Atlas-CFM's battleground keys are OctoLoot's PvP pages
$out = [System.Collections.ArrayList]@($out | % { $_ -replace '^BGAlteracValleyNorth\t', "p-StormpikeFrostwolf`t" -replace '^BGArathiBasin\t', "p-ArathorDefilers`t" })
# (16 Dec 2026, user: "every single quest") then every quest pfQuest's database ties to an instance (allquests.lua: a
# mob, a drop, an object or the giver inside it) that Atlas-CFM does not list; these have no reward list (pick 0)
$pf = Join-Path $PSScriptRoot "..\.."
$lh = Join-Path $pf "..\DmorphOcto\tools\LuaHost\bin\LuaHost.exe"
$env:OCTOLOOT_WORK = $here
Push-Location $pf
try { & $lh "tools/octoloot/allquests.lua" | Write-Host } finally { Pop-Location }
$have = @{}
foreach ($line in $out) { $f = $line -split "`t"; $have["$($f[0])`t$($f[1])`t$($f[2])"] = 1 }
$added = 0
foreach ($line in (Get-Content (Join-Path $here "allquests.txt"))) {
  if (-not $line -or $have[$line]) { continue }
  $have[$line] = 1
  [void]$out.Add("$line`t0`t")
  $added++
}
"$added more quests from pfQuest"
$out | Set-Content -Encoding utf8 (Join-Path $here "quests.tsv")
"$($out.Count) instance quests"
