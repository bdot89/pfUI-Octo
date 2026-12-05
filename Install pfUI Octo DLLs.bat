@echo off
title pfUI Octo: install / update the client DLLs
echo Installs or updates DucielPerf, ClassicAPI, SuperWoW, nampower and UnitXP_SP3
echo from their authors' release pages: the versions tested with pfUI Octo, each checked by its SHA-256.
echo.
echo DucielPerf goes hand in hand with BigWigs: it draws BigWigs' danger areas on the ground
echo (fire, cones, bombs) - without it BigWigs draws nothing. It also replaces WeirdUtils, world
echo markers, the transmog fix and Interact, so those leave dlls.txt (the files stay in the folder).
echo.
echo It lists them and asks before changing anything. pfUI Octo works without them - they make it better.
echo With DXVK it also adds d3d9.textureMemory = 0 to dxvk.conf: stops the white textures + error #132 crash.
echo AuctionQueryThrottle (no wait between auction house searches) is only installed if you ask:
echo   powershell -ExecutionPolicy Bypass -File tools\install_dlls.ps1 -AuctionQueryThrottle
echo Close the game first if it is running.
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\install_dlls.ps1"
echo.
pause
