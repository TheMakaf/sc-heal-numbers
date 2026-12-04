@echo off
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0heal-numbers.ps1" -Uninstall %*
pause
