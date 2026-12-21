@echo off
setlocal
cd /d "%~dp0"

REM Self-unblock.
set "WUPMC_SELF=%~f0"
powershell -NoProfile -Command "Unblock-File -LiteralPath $env:WUPMC_SELF -ErrorAction SilentlyContinue"

REM Main process.
set "found="
for %%f in ("%~dp0Program\WUPMC-Background_*.exe") do (
	set "found=1"
	echo Processing file: "%%~nxf"...
	set "WUPMC_TARGET=%%~ff"
	powershell -NoProfile -Command "Unblock-File -LiteralPath $env:WUPMC_TARGET -ErrorAction SilentlyContinue"
	echo. & echo Running "%%~nxf"...
	start "" "%%~ff"
)
if not defined found (
	echo No EXE found in Program folder. Running the PowerShell version instead...
	call "%~dp0Program\WUPMC_Launcher.bat"
)
