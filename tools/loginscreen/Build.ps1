# pfUI Octo login screen account panel: checks + tests AccountLogin.lua, then packs it with AccountLogin.xml into
# img\login\patch-l.mpq (put in the game by tools\Sync-LoginScreen.ps1). AccountLogin.xml is Patch-c.mpq's file with
# its old 4-button list swapped for the panel. Never ship anything from WTF: account names / passwords stay on each PC.
#   powershell -ExecutionPolicy Bypass -File tools\loginscreen\Build.ps1
$ErrorActionPreference = "Stop"
$pfui = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
& (Join-Path $pfui "..\OctoBG\tools\LuaCheck.ps1") -Files @((Join-Path $PSScriptRoot "AccountLogin.lua"), (Join-Path $pfui "modules\octo-accounts.lua"))
[xml](Get-Content (Join-Path $PSScriptRoot "AccountLogin.xml") -Raw) | Out-Null
Push-Location $PSScriptRoot
try {
  $out = & (Join-Path $pfui "..\DmorphOcto\tools\LuaHost\bin\LuaHost.exe") "tests/glue.lua"
  $out | Select-Object -Last 3
  if (-not ($out -match "ALL PASSED")) { throw "login screen tests failed" }
} finally { Pop-Location }
dotnet run --project (Join-Path $PSScriptRoot "MakeLoginMpq") -c Release -- $PSScriptRoot (Join-Path $pfui "img\login\patch-l.mpq")
if ($LASTEXITCODE -ne 0) { throw "MakeLoginMpq failed" }
