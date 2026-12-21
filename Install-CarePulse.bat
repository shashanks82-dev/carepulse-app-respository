@echo off
setlocal
cd /d "%~dp0"
title CarePulse Installer
echo.
echo CarePulse setup
echo ===============
echo.

where node >nul 2>nul
if not errorlevel 1 goto node_ready
echo Node.js is required.
where winget >nul 2>nul
if errorlevel 1 goto node_help
choice /C YN /M "Install Node.js LTS using Windows Package Manager"
if errorlevel 2 goto node_help
winget install --id OpenJS.NodeJS.LTS --exact
if errorlevel 1 goto node_help
set "PATH=%ProgramFiles%\nodejs;%PATH%"
where node >nul 2>nul
if errorlevel 1 goto node_help

:node_ready
where npm.cmd >nul 2>nul
if errorlevel 1 goto node_help
echo Installing app dependencies...
call npm.cmd install
if errorlevel 1 goto failed
echo.
echo Building CarePulse...
call npm.cmd run build
if errorlevel 1 goto failed
node check-running.js
if errorlevel 2 goto port_busy
if not errorlevel 1 goto running
echo.
echo Starting CarePulse at http://localhost:3000
echo Keep this window open while using the app.
start "" /min cmd /c "timeout /t 3 /nobreak >nul & start http://localhost:3000"
call npm.cmd start
if errorlevel 1 goto failed
goto end

:running
echo CarePulse is already running. Opening it in your browser.
start "" http://localhost:3000
goto end

:port_busy
echo Port 3000 is in use by another application. Close it and run setup again.
goto end

:node_help
echo.
echo Install Node.js LTS from https://nodejs.org/ and run this file again.
goto end

:failed
echo.
echo Setup or startup failed. Check the message above.
echo If CarePulse is already running, open http://localhost:3000.

:end
echo.
pause
endlocal
