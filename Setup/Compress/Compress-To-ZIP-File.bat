@echo off
cd /d "%~dp0"
setlocal enabledelayedexpansion

REM Self-unblock.
set "WUPMC_SELF=%~f0"
powershell -NoProfile -Command "Unblock-File -LiteralPath $env:WUPMC_SELF -ErrorAction SilentlyContinue"

REM Variables.
set "VariablesFileName=Variables.conf"
set "VariablesFile=..\..\Configs\%VariablesFileName%"

REM Configs.
if exist "%VariablesFile%" (
	for /f "usebackq eol=# tokens=1,2 delims==" %%A in ("%VariablesFile%") do set "%%A=%%~B"
) else (
	echo Warning: File not found at '%VariablesFile%'! & echo Check if there is that file or download it from GitHub repository! & echo.
)

goto CompressingProc

REM Compressing process.
:CompressingProc

if not defined Version (
	echo ERROR: Version is not set. Cannot name the ZIP file.
	pause & exit /b 1
)
if exist "..\..\TempRelease" rmdir /s /q "..\..\TempRelease"

REM Define paths relative to the script location.
set "SourceDir=..\.."
set "StagingDir=..\..\TempRelease"
set "ConfigsDir=%StagingDir%\Configs"
set "ZipFolder=..\..\Releases"
set "ZipFile=%ZipFolder%\WUPMC_%Version%_Full.zip"

REM Deleting other ZIP files.
echo Deleting old ZIP files...
for %%f in ("%ZipFolder%\WUPMC_*.zip") do (
	echo Removing old ZIP: "%%~nxf"...
	del "%%f" /f /q
)

echo Preparing release folder...
robocopy "%SourceDir%" "%StagingDir%" /E /XF *.conf *.lnk /XD TempRelease Releases .git Configs

echo Including '%VariablesFileName%' in release...
if not exist "%ConfigsDir%" mkdir "%ConfigsDir%"
copy "%VariablesFile%" "%ConfigsDir%"

echo.&echo Compressing into .zip file...
REM Create the output directory if it doesn't exist.
if not exist "%ZipFolder%" mkdir "%ZipFolder%"

REM Use PowerShell to compress the staging contents.
powershell -Command "Compress-Archive -Path '%StagingDir%\*' -DestinationPath '%ZipFile%' -Force"

echo.
echo Cleaning up temporary folders...
rmdir /s /q "%StagingDir%"
goto End

REM End.
:End
endlocal
echo. & echo Done! & echo The release is ready inside the "Releases" folder.
pause
