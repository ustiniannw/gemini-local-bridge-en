@echo off
chcp 65001 >nul
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0start-and-check.ps1" -Verify
set "exitCode=%errorlevel%"
echo.
pause

exit /b %exitCode%
