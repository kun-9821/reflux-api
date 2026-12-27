@echo off
rem Recompress the result screenshots (screenshots\*.png) at zlib level 9: lossless, names and timestamps kept. See Recompress-PNG-ScreenShots.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Recompress-PNG-ScreenShots.ps1" %*
pause
