@echo off

REM Self-unblock.
set "WUPMC_SELF=%~f0"
powershell -NoProfile -Command "Unblock-File -LiteralPath $env:WUPMC_SELF -ErrorAction SilentlyContinue"

REM Variables.
set "ProgramDir=%~dp0"
set "TargetFileName=WUPMC-Background.ps1"
set "TargetFile=%ProgramDir%%TargetFileName%"

REM Check if the file is blocked.
echo Checking if "%TargetFile%" is blocked...
set "WUPMC_TARGET=%TargetFile%"
powershell -NoProfile -Command "Unblock-File -LiteralPath $env:WUPMC_TARGET -ErrorAction SilentlyContinue"

REM Run main process.
echo Running "%TargetFileName%"...& echo.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%TargetFile%"

REM End.
echo.& echo.& echo.
echo End of process...
pause
