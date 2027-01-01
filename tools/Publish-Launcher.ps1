<#
  UpsiUI :: Publish-Launcher.ps1 (27 Nov 2026)
  (24 Dec 2026, UpsiUI) the same commit goes to TWO addresses: bdot89/UpsiUI (the link everyone gets now; the launcher
  names the folder after it) and bdot89/pfUI (players who added it before: the launcher updates the folder it has and never
  renames it, and needs pfUI.toc in there). Keep both, for good: an old copy stops updating when bdot89/pfUI goes.
  bdot89/pfUI is the copy OctoLauncher installs ("Add custom git addon"). The launcher deletes the old pfUI folder,
  then clones the repo with a JavaScript git library; a friend's fresh install failed and left an empty folder (the
  full repo is 130 MB / 2,170 files). This publishes a GAME-FILES-ONLY commit there: the octo branch's files minus
  what only development uses (docs, tests, tools - except tools\install_dlls.ps1, which the DLL .bat runs - and the
  notes files). Nothing the game loads is left out.
  The launcher copy keeps its own straight history (each publish is a child of the last one), so players' existing
  launcher copies update with a normal pull.
  Run by .git\hooks\pre-push on every "git push bdot octo"; by hand:
    powershell -ExecutionPolicy Bypass -File tools\Publish-Launcher.ps1 [-DryRun]
#>
param([switch]$DryRun, [string]$Source = "HEAD")
$ErrorActionPreference = "Continue"
$repo = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$url = "https://github.com/bdot89/pfUI.git"        # its history is the one both share
$urls = @("https://github.com/bdot89/UpsiUI.git", $url)
# what the game never loads
# (25 Dec 2026) lang and these env files are the sources of the language add-ons (ondemand\UpsiUI_<lang>, tools\MakeLangPack.pl)
$drop = @("docs", "tests", "tools", "lang", "env/game_names.lua", "env/game_ruRU.lua", "env/world_ruRU.lua", "env/octo6_ruRU.lua", "env/octo6_huHU.lua", "env/octo7_huHU.lua", "env/emotes_ruRU.lua",
  "env/octo7_ruRU.lua", "env/octo8_ruRU.lua", "env/octo8_huHU.lua", ".github", "CLAUDE.md", "TODO.md")
# (12 Dec 2026, Big Ouwl: "tools\Sync-RaidMarks.ps1 isn't in your pfUI folder") install_dlls.ps1 runs it at the end
$keep = @("tools/install_dlls.ps1", "tools/Sync-RaidMarks.ps1", "tools/Sync-LoginScreen.ps1", "tools/Link-OnDemand.ps1", "tools/link-ondemand.sh")

Push-Location $repo
try {
  $srcCommit = (& git rev-parse $Source).Trim()
  $index = Join-Path $env:TEMP ("pfui-launcher-index-" + [Guid]::NewGuid().ToString("N"))
  $env:GIT_INDEX_FILE = $index
  & git read-tree $srcCommit
  foreach ($d in $drop) { & git rm -r -q --cached --ignore-unmatch -- $d | Out-Null }
  foreach ($k in $keep) {
    $line = & git ls-tree $srcCommit -- $k
    if ($line -match '^(\d+) blob ([0-9a-f]+)\t') { & git update-index --add --cacheinfo ("{0},{1},{2}" -f $Matches[1], $Matches[2], $k) }
  }
  $tree = (& git write-tree).Trim()
  Remove-Item Env:\GIT_INDEX_FILE
  Remove-Item $index -Force -ErrorAction SilentlyContinue

  # the launcher copy's newest commit (its parent)
  & git fetch -q $url "+octo:refs/launcher/octo" 2>&1 | Out-Null
  $parent = (& git rev-parse -q --verify refs/launcher/octo 2>$null)
  if ($parent) { $parent = $parent.Trim() }
  if ($parent -and ((& git rev-parse "$parent^{tree}").Trim() -eq $tree)) {
    # (the new address may still miss it: a push that failed half way, or its first one)
    $there = "$(& git ls-remote $urls[0] refs/heads/octo 2>$null)" -split "\s+" | Select-Object -First 1
    if ($there -eq $parent) { Write-Host "Launcher copy: already up to date."; return }
    if ($DryRun) { Write-Host "Launcher copy (dry run): $($urls[0]) would get $($parent.Substring(0, 8))"; return }
    & git push -q $urls[0] ("{0}:refs/heads/octo" -f $parent) 2>&1 | ForEach-Object { Write-Host $_ }
    if ($LASTEXITCODE -ne 0) { Write-Host "Launcher copy: push to $($urls[0]) FAILED"; exit 1 }
    Write-Host "Launcher copy: $($urls[0]) caught up."; return
  }

  $version = ""
  $toc = & git show "${srcCommit}:pfUI.toc"
  foreach ($l in $toc) { if ($l -match '^## X-Octo-Version:\s*(\S+)') { $version = $Matches[1] } }
  $short = $srcCommit.Substring(0, 8)
  $msg = "UpsiUI $version (game files of $short)"
  $args2 = @("commit-tree", $tree, "-m", $msg)
  if ($parent) { $args2 = @("commit-tree", $tree, "-p", $parent, "-m", $msg) }
  $commit = (& git @args2).Trim()
  $count = @(& git ls-tree -r --name-only $tree).Count
  if ($DryRun) { Write-Host ("Launcher copy (dry run): {0} files, commit {1} on {2}" -f $count, $commit.Substring(0, 8), $(if ($parent) { $parent.Substring(0, 8) } else { "nothing" })); return }
  # (a URL, not the "bdot" remote: the pre-push hook only acts on "bdot")
  foreach ($u in $urls) {
    & git push -q $u ("{0}:refs/heads/octo" -f $commit) 2>&1 | ForEach-Object { Write-Host $_ }
    if ($LASTEXITCODE -ne 0) { Write-Host "Launcher copy: push to $u FAILED"; exit 1 }
  }
  & git update-ref refs/launcher/octo $commit
  Write-Host ("Launcher copy: published {0} ({1} files) - {2}" -f $commit.Substring(0, 8), $count, $msg)
} finally { Pop-Location }
