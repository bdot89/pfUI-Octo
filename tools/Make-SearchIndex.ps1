# Writes modules\search-index.lua: every setting of the options window, for "Find a setting" (see octo-options.lua
# O:SearchReady). Run after adding, renaming or moving a setting; tests\run.ps1 fails when the file is out of date.
#   powershell -ExecutionPolicy Bypass -File tools\Make-SearchIndex.ps1
$ErrorActionPreference = "Stop"
$root = Resolve-Path (Join-Path $PSScriptRoot "..")
$exe = Join-Path $root "..\DmorphOcto\tools\LuaHost\bin\LuaHost.exe"
Push-Location $root
try {
  $env:PFUI_SEARCHINDEX = "write"
  & $exe "tests/run.lua" | Select-Object -Last 1
  if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
} finally { Remove-Item Env:PFUI_SEARCHINDEX -ErrorAction SilentlyContinue; Pop-Location }
