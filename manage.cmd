@echo off
chcp 65001 >nul
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\start-and-check.ps1" -Menu
set "exitCode=%errorlevel%"
exit /b %exitCode%
