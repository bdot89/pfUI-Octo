@echo off
title UpsiUI: languages and chat translator
echo Adds UpsiUI's languages (German, French, Spanish, Russian, Hungarian, Chinese, Korean) and the chat translator
echo to the game. Needed once, only if you want one of them. English players do not need this.
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\Link-OnDemand.ps1" -All
echo.
echo Now start the game again and pick your language in UpsiUI (Settings).
pause
