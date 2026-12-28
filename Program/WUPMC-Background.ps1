param(
	[switch]$BackgroundMode
)

$currentAppPath = if ($PSCommandPath) { $PSCommandPath } else { ([Environment]::GetCommandLineArgs()[0]) }
if (-not $currentAppPath) { throw "Cannot find this program's own path." }

# Configuration.
$baseDir = if ($null -ne $ScriptRoot) { $ScriptRoot } else { if ($null -ne $PSScriptRoot) { $PSScriptRoot } else { [System.AppDomain]::CurrentDomain.BaseDirectory } }

# Configs.
$configFileName = "Variables.conf"
$pathsToCheck = @(
	(Join-Path -Path $baseDir -ChildPath "..\Configs\${configFileName}"),
	(Join-Path -Path $env:ProgramData -ChildPath "R&C\WUPMC\${configFileName}")
)
$configFile = $pathsToCheck | Where-Object { $_ -and (Test-Path $_) } | Select-Object -First 1

$isConfig = $false
$version = "Unknown"
$regPath = "HKLM:\SOFTWARE\Microsoft\WindowsUpdate\Orchestrator"
$regName = "ShutdownFlyoutOptions"
$regNameEnh = "EnhancedShutdownEnabled"
$targetValue = $null
$enhTargetValue = $null
$maxFileSize = 512000	# Bytes.

# Configs.
if ($configFile -and (Test-Path $configFile)) {
	Get-Content -Path $configFile | ForEach-Object {
		$line = $_.Trim()
		
		# Skip empty lines and comments.
		if (-not $line -or $line.StartsWith('#')) { return }
		
		# Split by the first '=' character.
		if ($line -match '^([^=]+)=(.*)$') {
			$key = $Matches[1].Trim()
			$value = $Matches[2].Trim()
			$value = $value -replace '^"|"$', ''
			
			# Automatically parse hex and decimal formats.
			if ($value -match '^0x[0-9a-fA-F]+$') {
				try { $value = [convert]::ToInt32($value, 16) } catch {}
			}
			elseif ($value -match '^[0-9a-fA-F]+$' -and $value -match '[a-fA-F]') {
				try { $value = [convert]::ToInt32($value, 16) } catch {}
			}
			elseif ($value -match '^\d+$') {
				try { $value = [convert]::ToInt32($value, 10) } catch {}
			}
			
			switch ($key) {
				'Version' { $version = $value }
				'TargetValue' { $targetValue = $value }
				'enhTargetValue' { $enhTargetValue = $value }
				default { Write-Host "Warning: ignoring unknown setting '$key'." -ForegroundColor Yellow }
			}
		}
	}
	$isConfig = $true
}
else {
	Write-Host "Warning: '${configFileName}' not found in: $($pathsToCheck -join '; ')" -ForegroundColor Yellow
	Write-Host "Check if there is that file or download it from GitHub repository!" -ForegroundColor Yellow
	Write-Host
}

# Defaults.
if ($isConfig -and $version -eq "Unknown") {
	Write-Host "Warning: 'Version' not found in '${configFileName}'." -ForegroundColor Yellow
}
if ($null -eq $targetValue -or $targetValue -isnot [int] -or $targetValue -lt 0 -or $targetValue -gt 15) {
	Write-Host "Warning: 'TargetValue' missing or invalid (0-15). Defaulting to 5." -ForegroundColor Yellow
	$targetValue = 5
}
if ($null -eq $enhTargetValue -or $enhTargetValue -isnot [int] -or $enhTargetValue -lt 0 -or $enhTargetValue -gt 1) {
	Write-Host "Warning: 'enhTargetValue' missing or invalid. Defaulting to 0." -ForegroundColor Yellow
	$enhTargetValue = 0
}
Write-Host

# Admin check.
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
	Write-Host "CRITICAL ERROR: This file must be run as an Administrator!" -ForegroundColor Red
	Write-Host "Please run the file as an Administrator." -ForegroundColor Yellow
	Write-Host; pause; exit 1
}

# Log file location.
$basePath = Join-Path $env:ProgramData "R&C\WUPMC"
if (-not (Test-Path $basePath)) {
	New-Item -Path $basePath -ItemType Directory -Force | Out-Null
}

if ((Get-Item -LiteralPath $basePath -Force).Attributes -band [IO.FileAttributes]::ReparsePoint) {
	Write-Host "CRITICAL ERROR: '$basePath' is a link. Delete it and run again." -ForegroundColor Red
	Write-Host; pause; exit 1
}
& icacls.exe "$basePath" /setowner "*S-1-5-32-544" /T /L /Q | Out-Null
& icacls.exe "$basePath" /reset /T /L /Q | Out-Null
& icacls.exe "$basePath" /inheritance:r /grant:r "*S-1-5-18:(OI)(CI)F" "*S-1-5-32-544:(OI)(CI)F" | Out-Null

$logPath = Join-Path -Path $basePath -ChildPath "WUPMC.log"

# UTC timestamp in 'YYYY.MM.DD HH:mm:ss' format.
function Get-Timestamp {
	(Get-Date).ToUniversalTime().ToString("yyyy.MM.dd HH:mm:ss", [System.Globalization.CultureInfo]::InvariantCulture) + " UTC"
}

function Write-Log {
	param([string]$Message)
	
	$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	
	# Convert CRLF to LF and ensure a trailing newline.
	if (Test-Path $logPath) {
		$raw = [System.IO.File]::ReadAllText($logPath)
		if ($raw.Contains("`r") -or ($raw.Length -gt 0 -and -not $raw.EndsWith("`n"))) {
			$raw = $raw -replace "`r`n", "`n" -replace "`r", "`n"
			if ($raw.Length -gt 0 -and -not $raw.EndsWith("`n")) { $raw += "`n" }
			[System.IO.File]::WriteAllText($logPath, $raw, $utf8NoBom)
		}
	}
	
	# Fast chunk-trimming log cleaner.
	if ((Test-Path $logPath) -and ((Get-Item $logPath).Length -gt $maxFileSize)) {
		$fileContent = [System.IO.File]::ReadAllText($logPath).TrimEnd("`n").Split("`n")
		while ($fileContent.Count -gt 1) {
			$dropCount = [Math]::Max(1, [int]($fileContent.Count * 0.2))
			if ($fileContent.Count -gt $dropCount) {
				$fileContent = $fileContent[$dropCount..($fileContent.Count - 1)]
			}
			else {
				$fileContent = $null
				break
			}
			[System.IO.File]::WriteAllText($logPath, (($fileContent -join "`n") + "`n"), $utf8NoBom)
			if ((Get-Item $logPath).Length -le $maxFileSize) { break }
		}
		if ((Test-Path $logPath) -and ((Get-Item $logPath).Length -gt $maxFileSize)) {
			[System.IO.File]::WriteAllText($logPath, "", $utf8NoBom)
		}
	}

	# Append with LF only.
	[System.IO.File]::AppendAllText($logPath, ($Message -replace "`r`n", "`n") + "`n", $utf8NoBom)
}

# Initialize variables.
$actionTaken = "Unknown"

Write-Host "`nWindows-Update-Power-Menu-Configurator (WUPMC) v${version}-Background" -ForegroundColor Green
Write-Host "Press 'Ctrl+C' to stop monitoring." -ForegroundColor Cyan
Write-Host "Please wait..."

# Task scheduler.
$taskPath = "\R&C\"
$taskName = "WUPMC-Background"

# Only administrators can write here, so nobody else can swap what SYSTEM runs.
$installDir = Join-Path $env:ProgramFiles "R&C\WUPMC"
$installedApp = Join-Path $installDir ("Program\" + (Split-Path $currentAppPath -Leaf))

function Stop-OtherInstances {
	Stop-ScheduledTask -TaskName $taskName -TaskPath $taskPath -ErrorAction SilentlyContinue
	Get-CimInstance Win32_Process | Where-Object {
		$_.ProcessId -ne $PID -and (
			$_.Name -match '^WUPMC(-Background)?(_[\w.-]+)?\.exe$' -or
			($_.Name -like "powershell*" -and $_.CommandLine -match '-File\s+"?[^"]*\\WUPMC(-Background)?\.ps1')
		)
	} | ForEach-Object {
		Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue
		Wait-Process -Id $_.ProcessId -Timeout 5 -ErrorAction SilentlyContinue
	}
}

if (-not $BackgroundMode) {
	# A task made by an older version may run a file that any program can replace.
	$oldTask = Get-ScheduledTask -TaskName $taskName -TaskPath $taskPath -ErrorAction SilentlyContinue
	if ($oldTask) {
		$oldAction = $oldTask.Actions | Select-Object -First 1
		if ("$($oldAction.Execute) $($oldAction.Arguments)" -notlike "*$installDir\*") {
			Stop-OtherInstances
			Unregister-ScheduledTask -TaskName $taskName -TaskPath $taskPath -Confirm:$false -ErrorAction Stop
			Write-Host "`nRemoved an unsafe startup task left by an older version. Choose 2 to reinstall it safely." -ForegroundColor Yellow
		}
	}

	Write-Host "`nChoose an option:" -ForegroundColor Cyan
	Write-Host "[1] Monitor in this window only. Nothing is installed."
	Write-Host "[2] Install: copy to '$installDir', run now and at every startup as SYSTEM."
	Write-Host "[3] Uninstall: remove the startup task and the installed copy."
	do { $choice = Read-Host "Enter the choice (1, 2 or 3)" } while ($choice -notin @('1','2','3'))

	Write-Host "`nStopping any running WUPMC processes..." -ForegroundColor Yellow
	Stop-OtherInstances

	if ($choice -eq '3') {
		if (Get-ScheduledTask -TaskName $taskName -TaskPath $taskPath -ErrorAction SilentlyContinue) {
			Unregister-ScheduledTask -TaskName $taskName -TaskPath $taskPath -Confirm:$false -ErrorAction Stop
		}
		if (Test-Path -LiteralPath $installDir) { Remove-Item -LiteralPath $installDir -Recurse -Force -ErrorAction Stop }
		Write-Host "Uninstalled. The registry values stay as they are now." -ForegroundColor Green
		exit 0
	}

	if ($choice -eq '2') {
		if ($currentAppPath -ne $installedApp) {
			if (Test-Path -LiteralPath $installDir) { Remove-Item -LiteralPath $installDir -Recurse -Force -ErrorAction Stop }
			New-Item -Path "$installDir\Program", "$installDir\Configs" -ItemType Directory -Force -ErrorAction Stop | Out-Null
			Copy-Item -LiteralPath $currentAppPath -Destination $installedApp -ErrorAction Stop
			if ($configFile) { Copy-Item -LiteralPath $configFile -Destination "$installDir\Configs\$configFileName" -ErrorAction Stop }
		}

		if ($installedApp -like "*.ps1") {
			$action = New-ScheduledTaskAction -Execute "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe" -Argument "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$installedApp`" -BackgroundMode"
		} else {
			$action = New-ScheduledTaskAction -Execute "`"$installedApp`"" -Argument "-BackgroundMode"
		}
		$trigger = New-ScheduledTaskTrigger -AtStartup
		$principal = New-ScheduledTaskPrincipal -UserId "NT AUTHORITY\SYSTEM" -LogonType ServiceAccount -RunLevel Highest
		$settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit (New-TimeSpan -Hours 0)

		Register-ScheduledTask -TaskName $taskName -TaskPath $taskPath -Action $action -Trigger $trigger -Principal $principal -Settings $settings -Force -ErrorAction Stop | Out-Null
		Start-ScheduledTask -TaskName $taskName -TaskPath $taskPath -ErrorAction Stop
		Write-Host "Installed and started. Run this again and choose 3 to remove it." -ForegroundColor Green
		exit 0
	}

	Write-Host "`nChecking for incorrect or missing value..."
}

# Main process.
Write-Host
while ($true) {
	try {
		# Ensure the Registry Path exists.
		if (-not (Test-Path $regPath)) {
			New-Item -Path $regPath -Force | Out-Null
		}
		
		# Check property existence, type, and current value.
		$regKey = Get-Item -Path $regPath
		$propertyExists = $regKey.Property -contains $regName
		$isDWord = $false
		$currentVal = $null
	
		if ($propertyExists) {
			$valKind = $regKey.GetValueKind($regName)
			if ($valKind -eq [Microsoft.Win32.RegistryValueKind]::DWord) {
				$isDWord = $true
				$currentVal = $regKey.GetValue($regName)
			}
		}
		
		# If it exists but is not a DWORD, delete it.
		if ($propertyExists -and -not $isDWord) {
			Write-Host "[$(Get-Timestamp)] '${regName}' exists as type '${valKind}' instead of DWORD. Deleting..." -ForegroundColor Yellow
			Remove-ItemProperty -Path $regPath -Name $regName -Force
			$propertyExists = $false
		}
		
		if ($propertyExists -and $isDWord -and $currentVal -eq $targetValue) {
			# Value is correct, do nothing silently.
		}
		else {
			Write-Host "[$(Get-Timestamp)] Setting '${regName}' to '${targetValue}' as DWORD..." -ForegroundColor Yellow
			$oldValue = if ($propertyExists) { $currentVal } else { "N/A" }
			
			# Create or Set as DWORD.
			if ($propertyExists) {
				Set-ItemProperty -Path $regPath -Name $regName -Value $targetValue -Type DWord -Force -ErrorAction Stop | Out-Null
			}
			else {
				New-ItemProperty -Path $regPath -Name $regName -Value $targetValue -PropertyType DWord -Force -ErrorAction Stop | Out-Null
			}
			$actionTaken = "'${regName}': Updated from ${oldValue} to ${targetValue}"
			
			# Log success.
			$logEntry = "$(Get-Timestamp) - Action: ${actionTaken}"
			Write-Log -Message $logEntry
			Write-Host "Log written: ${logEntry}" -ForegroundColor Gray
			Write-Host "Log file is at: " -NoNewLine -ForegroundColor Gray; Write-Host $logPath -ForegroundColor Cyan
			
			Write-Host
		}
		
		# EnhancedShutdownEnabled.
		$enhKey = Get-Item -Path $regPath
		$enhExists = $enhKey.Property -contains $regNameEnh
		$enhOld = if ($enhExists) { $enhKey.GetValue($regNameEnh) } else { "N/A" }

		if (-not ($enhExists -and $enhKey.GetValueKind($regNameEnh) -eq [Microsoft.Win32.RegistryValueKind]::DWord -and $enhOld -eq $enhTargetValue)) {
			Write-Host "[$(Get-Timestamp)] Setting '${regNameEnh}' to '${enhTargetValue}' as DWORD..." -ForegroundColor Yellow
			New-ItemProperty -Path $regPath -Name $regNameEnh -Value $enhTargetValue -PropertyType DWord -Force -ErrorAction Stop | Out-Null

			$enhLogEntry = "$(Get-Timestamp) - Action: '${regNameEnh}': Updated from ${enhOld} to ${enhTargetValue}"
			Write-Log -Message $enhLogEntry
			Write-Host "Log written: ${enhLogEntry}" -ForegroundColor Gray
			Write-Host "Log file is at: " -NoNewLine -ForegroundColor Gray; Write-Host $logPath -ForegroundColor Cyan
			Write-Host
		}
	}
	catch {
		$errorMsg = "[$(Get-Timestamp)] CRITICAL ERROR: $($_.Exception.Message)"
		
		# Try to write error log.
		try {
			Write-Log -Message $errorMsg
			Write-Host "Error log written: ${errorMsg}" -ForegroundColor Red
			Write-Host "Log file is at: " -NoNewLine -ForegroundColor Gray; Write-Host $logPath -ForegroundColor Cyan
		}
		catch {
			# Fallback to Windows Event Log.
			Write-Host "Failed to write to log file. Writing to Event Log instead..." -ForegroundColor Red
			try {
				if (-not [System.Diagnostics.EventLog]::SourceExists("WUPMC_Error-Log")) {
					New-EventLog -LogName Application -Source "WUPMC_Error-Log" -ErrorAction SilentlyContinue
				}
				Write-EventLog -LogName Application -Source "WUPMC_Error-Log" -EntryType Error -EventId 1000 -Message "Script Error: ${errorMsg}"
				Write-Host "Error written to Windows Event Viewer." -ForegroundColor Red
				Write-Host "Event log is named: WUPMC_Error-Log"
			}
			catch {
				Write-Host "CRITICAL: Could not write to file OR Event Log. Error: $($_.Exception.Message)" -ForegroundColor DarkRed
			}
		}
		Write-Host
	}

	# Check once a minute.
	Start-Sleep -Seconds 60
}
