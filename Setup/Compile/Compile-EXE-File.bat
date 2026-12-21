@echo off
setlocal
cd /d "%~dp0"

REM Self-unblock.
set "WUPMC_SELF=%~f0"
powershell -NoProfile -Command "Unblock-File -LiteralPath $env:WUPMC_SELF -ErrorAction SilentlyContinue"

REM Making shortcuts to folders.
set "Compile=%~dp0"

REM Run file.
echo Running "Compile-EXE-File.ps1"... & echo.
powershell.exe -ExecutionPolicy Bypass -File "%Compile%\Compile-EXE-File.ps1"

REM End.
echo. & echo.
