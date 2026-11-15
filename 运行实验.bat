@echo off
rem ============================================================
rem  Course experiment launcher (ASCII only, calls the PowerShell menu)
rem ============================================================
setlocal
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run-experiments.ps1" %*
echo.
pause
endlocal
