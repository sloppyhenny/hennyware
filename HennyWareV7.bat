@echo off
setlocal
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0HennyWareV7.ps1"
if errorlevel 1 pause
endlocal
