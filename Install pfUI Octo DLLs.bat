@echo off
title pfUI Octo: install / update the client DLLs
echo Installs or updates DucielPerf, ClassicAPI, SuperWoW, nampower and UnitXP_SP3
echo from their authors' release pages: the versions tested with pfUI Octo, each checked by its SHA-256.
echo.
echo PRIORITY: DucielPerf, installed first. It is the speed DLL for OctoWoW: loading screens in about
echo a second, no freezes when panels open, faster add-ons and nameplates, no memory clean-up stops in
echo fights, crash fixes (pfUI Octo: Settings - Performance - DucielPerf). It also goes hand in hand
echo with BigWigs: it draws BigWigs' danger areas on the ground - without it BigWigs draws nothing.
echo It replaces the old world markers, transmog fix, Interact and PerfBoost DLLs, so those leave
echo dlls.txt (the files stay in the folder).
echo WeirdUtils is optional: it asks (minimap tracking, big cursor, PNG screenshots, per-day logs...).
echo.
echo It lists them and asks before changing anything. pfUI Octo works without them - they make it better.
echo With DXVK it also adds d3d9.textureMemory = 0 to dxvk.conf: stops the white textures + error #132 crash.
echo It also puts pfUI Octo's raid marks over heads in (Data\patch-!.mpq), so they show without nameplates too.
echo AuctionQueryThrottle (no wait between auction house searches) is only installed if you ask:
echo   powershell -ExecutionPolicy Bypass -File tools\install_dlls.ps1 -AuctionQueryThrottle
echo Close the game first if it is running.
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\install_dlls.ps1"
echo.
pause
