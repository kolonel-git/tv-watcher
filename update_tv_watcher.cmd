@echo off
rem Builds the release and (re)installs the desktop "TV Watcher" shortcut.
rem Run after source changes; the shortcut itself never builds.
title TV Watcher (install release)
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File tools\install_windows.ps1 %*
echo.
echo Finished (exit code %ERRORLEVEL%). Press any key to close this window.
pause >nul
