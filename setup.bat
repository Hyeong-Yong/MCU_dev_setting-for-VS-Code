@echo off
rem Double-click this file to start. Keep this file ASCII: cmd.exe reads it in the PC code page.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\setup_windows.ps1" %*
echo.
pause
