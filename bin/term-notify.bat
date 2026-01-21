@echo off
REM Terminal Notify - Batch Wrapper for cmd.exe
REM Usage: term-notify.bat

setlocal enabledelayedexpansion

REM Get username
for /f "delims=" %%A in ('whoami /user /fo csv /nh') do set "USERINFO=%%A"
for /f "tokens=3 delims=\" %%A in ('echo %USERNAME%') do set "USERNAME=%%A"
if "!USERNAME!"=="" set "USERNAME=%USERNAME%"

REM Build path to notify script
set "SCRIPT_PATH=%USERPROFILE%\terminal-notify\src\notify.js"

REM Check if Node.js is available
where node >nul 2>&1
if errorlevel 1 (
    echo Error: Node.js not found in PATH6
    exit /b 1
)

REM Check if script exists
if not exist "!SCRIPT_PATH!" (
    echo Error: notify.js not found at !SCRIPT_PATH!
    exit /b 1
)

REM Execute notification
node "!SCRIPT_PATH!" 2>nul
exit /b %errorlevel%
