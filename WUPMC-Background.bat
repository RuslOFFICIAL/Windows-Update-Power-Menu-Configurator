@echo off
setlocal
cd /d "%~dp0"

REM Main process.
set "found="
for %%f in ("%~dp0Program\WUPMC-Background_*.exe") do (
	set "found=1"
	echo Running "%%~nxf"...
	start "" "%%~ff"
)
if not defined found (
	echo No EXE found in Program folder. Running the PowerShell version instead...
	call "%~dp0Program\WUPMC-Background_Launcher.bat"
)
