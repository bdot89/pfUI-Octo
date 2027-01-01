# Runs tests\run.lua through DmorphOcto's LuaHost (LuaJIT from OBS Studio with
# Lua 5.0 shims). LuaJIT accepts #, % and ... that 5.0 does not: run
# OctoBG\tools\LuaCheck.ps1 as well.
#   powershell -ExecutionPolicy Bypass -File tests\run.ps1
$ErrorActionPreference = "Stop"
$root = Resolve-Path (Join-Path $PSScriptRoot "..")
$exe = Join-Path $root "..\DmorphOcto\tools\LuaHost\bin\LuaHost.exe"
if (-not (Test-Path $exe)) { throw "LuaHost not built: run DmorphOcto\tools\run_tests.ps1 once" }
Push-Location $root
try {
  & $exe "tests/run.lua"
  $main = $LASTEXITCODE
  # the character stats (charstats\, EvenBetterCharacterStats merged in) run on their own mock
  & $exe "tests/charstats.lua" | Select-Object -Last 1
  $stats = $LASTEXITCODE
  # OctoShare death / crit feeds: their own tiny host (combat-log patterns)
  & $exe "tests/octoshare-deaths.lua" | Select-Object -Last 1
  $deaths = $LASTEXITCODE
  # Proc check: the internal-cooldown maths, on fake buffs (1 Jan 2027)
  & $exe "tests/procwatch.lua" | Select-Object -Last 1
  if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
  # Rare tracker: pfQuest rare list, nameplate detection, alert gating, respawn timers, map/arrow (1 Jan 2027)
  & $exe "tests/rares.lua" | Select-Object -Last 1
  if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
  # the quest part at work: a made-up character's quests, the map after every step (24 Dec 2026)
  & $exe "tests/questlife.lua" | Select-Object -Last 3
  if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
  # a name that nothing sets (a local used outside its function), in every file the game loads (25 Dec 2026)
  & $exe "tests/globals.lua"
  if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
  # every check with frames as ClassicAPI makes them (a HookScript of their own): 2.0.1's action buttons were dead there
  $env:PFUI_CAPIHOOK = "1"
  & $exe "tests/run.lua" | Select-Object -Last 1
  $capi = $LASTEXITCODE
  Remove-Item Env:PFUI_CAPIHOOK
  if ($capi -ne 0) { exit $capi }
  # the translator on its own, with every Russian word file (25 Dec 2026)
  & $exe "tests/lang.lua" | Select-Object -Last 3
  if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
  # "What to translate": everything, only UpsiUI, only names besides (26 Dec 2026)
  foreach ($w in "all", "ui", "names") {
    $env:LANGWHAT = $w
    & $exe "tests/langwhat.lua"
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
  }
  Remove-Item Env:LANGWHAT
  # the packed names, spells and quest texts of the Russian add-ons beside this folder
  & $exe "tests/langpack.lua" | Select-Object -Last 3
  if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
  # the Hungarian quests (30 Dec 2026)
  & $exe "tests/hungarian.lua" | Select-Object -Last 3
  if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
  # ... and the whole add-on in Russian: nothing translated is kept as data or sent to other players
  $env:PFUI_LANG = "ruRU"
  & $exe "tests/run.lua" | Select-Object -Last 5
  $russian = $LASTEXITCODE
  Remove-Item Env:PFUI_LANG
  if ($russian -ne 0) { exit $russian }
  $env:PFUI_LANG = "huHU"
  & $exe "tests/run.lua" | Select-Object -Last 5
  $hungarian = $LASTEXITCODE
  Remove-Item Env:PFUI_LANG
  if ($hungarian -ne 0) { exit $hungarian }
  # UpsiQuest switched off with its own chat hook, in English and in Russian: every chat line still comes (26 Dec 2026)
  $env:PFUI_QUESTOFF = "1"
  & $exe "tests/run.lua" | Select-Object -Last 3
  $off = $LASTEXITCODE
  $env:PFUI_LANG = "ruRU"
  & $exe "tests/run.lua" | Select-Object -Last 3
  $offru = $LASTEXITCODE
  Remove-Item Env:PFUI_LANG
  Remove-Item Env:PFUI_QUESTOFF
  if ($off -ne 0) { exit $off }
  if ($offru -ne 0) { exit $offru }
  # one set of files, two folder names (folder.lua): both tocs, the move of the settings, and every check above once more from UpsiUI
  & $exe "tests/folder.lua" | Select-Object -Last 5
  if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
  $env:PFUI_FOLDER = "UpsiUI"
  & $exe "tests/run.lua" | Select-Object -Last 5
  $renamed = $LASTEXITCODE
  Remove-Item Env:PFUI_FOLDER
  if ($renamed -ne 0) { exit $renamed }
  # modules\search-index.lua ("Find a setting") is up to date, and a search builds no page
  $env:PFUI_SEARCHINDEX = "check"
  & $exe "tests/run.lua" | Select-Object -Last 11
  $index = $LASTEXITCODE
  Remove-Item Env:PFUI_SEARCHINDEX
  if ($index -ne 0) { exit $index }
  if ($main -ne 0) { exit $main } elseif ($stats -ne 0) { exit $stats } else { exit $deaths }
} finally { Pop-Location }
