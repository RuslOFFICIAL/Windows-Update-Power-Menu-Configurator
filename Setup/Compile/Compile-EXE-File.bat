@echo off
setlocal
cd /d "%~dp0"

REM Making shortcuts to folders.
set "Compile=%~dp0"

REM Run file.
echo Running "Compile-EXE-File.ps1"... && echo.
powershell.exe -ExecutionPolicy Bypass -File "%Compile%\Compile-EXE-File.ps1"

REM End.
echo. && echo.
