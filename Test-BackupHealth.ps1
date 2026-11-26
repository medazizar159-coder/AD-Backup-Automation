<#
.SYNOPSIS  Monitoring check: is the last successful backup recent enough?
.OUTPUTS   Exit 0 = OK, 1 = too old / never ran (usable by Nagios/Zabbix-style monitors).
#>
param([int]$MaxAgeDays = 35)

$summary = Get-WBSummary
$last = $summary.LastSuccessfulBackupTime
if (-not $last) { Write-Output "CRITICAL: no successful backup found"; exit 1 }
$age = [int]((Get-Date) - $last).TotalDays
if ($age -gt $MaxAgeDays) { Write-Output "CRITICAL: last backup $age days ago ($last)"; exit 1 }
Write-Output "OK: last backup $age days ago ($last)"
exit 0
