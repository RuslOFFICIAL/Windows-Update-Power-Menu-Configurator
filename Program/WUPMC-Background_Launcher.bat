@echo off
setlocal
cd /d "%~dp0"

REM Variables.
set "ProgramDir=%~dp0"
set "TargetFileName=WUPMC-Background.ps1"
set "TargetFile=%ProgramDir%%TargetFileName%"

REM Run main process.
echo Running "%TargetFileName%"... & echo.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%TargetFile%"

REM End.
echo. & echo. & echo.
echo End of process...
pause
