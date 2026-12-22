@echo off
setlocal
chcp 65001 >nul
cd /d "%~dp0"
echo Starting read-only Geralt Ability Trace v0.2.1...
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Trace_Geralt_Ability_From_Archives.ps1"
set "TRACE_EXIT=%ERRORLEVEL%"
echo.
if not "%TRACE_EXIT%"=="0" (
  echo Trace ended with an error. Check the output folder and FATAL_ERROR.txt.
) else (
  echo Trace completed. A populated result folder and ZIP should be on your Desktop.
)
echo.
pause
exit /b %TRACE_EXIT%
