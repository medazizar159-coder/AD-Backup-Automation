<#
.SYNOPSIS
  Production-style System State backup for a Domain Controller (Windows Server 2012 R2+).
.DESCRIPTION
  Pre-checks free space, runs wbadmin, verifies a new backup version exists,
  applies a retention policy, logs to file AND the Windows Event Log.
  Exit codes: 0 OK, 1 target missing, 2 not enough space, 3 backup failed, 4 verification failed.
#>
[CmdletBinding()]
param(
    [string]$Target       = "D:",
    [string]$LogDir       = "D:\BackupLogs",
    [int]   $KeepVersions = 6,
    [int]   $MinFreeGB    = 20
)

$Source = "ADBackupAutomation"
if (-not [System.Diagnostics.EventLog]::SourceExists($Source)) {
    New-EventLog -LogName Application -Source $Source
}
function Write-Log([string]$Message, [string]$Level = "Information") {
    $line = "{0:s} [{1}] {2}" -f (Get-Date), $Level, $Message
    Add-Content -Path $script:LogFile -Value $line
    Write-Output $line
    $id = @{ Information = 1000; Warning = 2000; Error = 3000 }[$Level]
    Write-EventLog -LogName Application -Source $Source -EventId $id -EntryType $Level -Message $Message
}
function Get-VersionCount {
    (wbadmin get versions 2>&1 | Select-String "Version identifier").Count
}

if (-not (Test-Path $LogDir)) { New-Item -ItemType Directory -Path $LogDir -Force | Out-Null }
$script:LogFile = Join-Path $LogDir ("systemstate_{0:yyyyMMdd_HHmm}.log" -f (Get-Date))

if (-not (Test-Path $Target)) { Write-Log "Target $Target not found" "Error"; exit 1 }

$disk = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='$($Target.TrimEnd('\'))'"
$freeGB = [math]::Round($disk.FreeSpace / 1GB, 1)
if ($freeGB -lt $MinFreeGB) { Write-Log "Only $freeGB GB free on $Target (need $MinFreeGB)" "Error"; exit 2 }

$before = Get-VersionCount
Write-Log "Starting System State backup to $Target ($freeGB GB free, $before versions present)"
wbadmin start systemstatebackup -backupTarget:$Target -quiet 2>&1 | Add-Content $script:LogFile
if ($LASTEXITCODE -ne 0) { Write-Log "wbadmin failed with exit code $LASTEXITCODE" "Error"; exit 3 }

$after = Get-VersionCount
if ($after -le $before -and $before -lt $KeepVersions) { Write-Log "No new version detected after backup" "Error"; exit 4 }

wbadmin delete systemstatebackup -keepVersions:$KeepVersions -quiet 2>&1 | Add-Content $script:LogFile
Write-Log "Backup completed. Retention: last $KeepVersions versions kept."
exit 0
