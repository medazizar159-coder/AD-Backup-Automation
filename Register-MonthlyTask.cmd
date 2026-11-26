@echo off
REM Windows Server 2012 R2: the scheduled-task cmdlets have no -Monthly trigger,
REM so schtasks is used instead.
schtasks /create /tn "AD-SystemState-Monthly" ^
  /tr "powershell.exe -NoProfile -ExecutionPolicy Bypass -File C:\Scripts\Backup-SystemState.ps1" ^
  /sc monthly /d 1 /st 02:00 /ru SYSTEM /rl HIGHEST /f
schtasks /create /tn "AD-Backup-HealthCheck" ^
  /tr "powershell.exe -NoProfile -ExecutionPolicy Bypass -File C:\Scripts\Test-BackupHealth.ps1" ^
  /sc weekly /d MON /st 08:00 /ru SYSTEM /f
