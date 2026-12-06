@echo off
setlocal
cd /d "%~dp0"
title Student Recipe Local Server

where py >nul 2>nul
if not errorlevel 1 (
  py -3 -c "import sys; assert sys.version_info.major == 3" >nul 2>nul
)
if not errorlevel 1 (
  py -3 server.py
  goto :check_exit
)
where python >nul 2>nul
if not errorlevel 1 (
  python -c "import sys; assert sys.version_info.major == 3" >nul 2>nul
)
if not errorlevel 1 (
  python server.py
  goto :check_exit
)

where powershell.exe >nul 2>nul
if not errorlevel 1 (
  powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0server.ps1"
  goto :check_exit
)

echo ERROR: Neither Python 3 nor Windows PowerShell was found.
pause
exit /b 1

:check_exit
if errorlevel 1 (
  echo.
  echo Unable to start the local server. Please review the message above.
  pause
)
endlocal
