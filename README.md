# AD-Backup-Automation

![CI](https://github.com/medazizar159-coder/AD-Backup-Automation/actions/workflows/ci.yml/badge.svg)

Reliable, monitored **System State backups for Active Directory Domain Controllers** on Windows Server 2012 R2+, with retention, logging, health monitoring and a tested restore runbook.

## Why
A DC without a verified backup is a business risk. This toolkit makes the backup **automatic, verified and observable**, with no external tooling beyond Windows Server Backup.

```mermaid
flowchart LR
    T[Scheduled task monthly] --> P{Pre-checks: target + free space}
    P -- fail --> E[Event Log error + exit code]
    P -- ok --> B[wbadmin System State backup]
    B --> V{New version exists?}
    V -- no --> E
    V -- yes --> R[Retention: keep last N versions]
    R --> L[Log file + Event Log]
    M[Weekly health check] --> H[Get-WBSummary age check]
```

## Features
| Feature | Detail |
|---|---|
| Pre-flight checks | Target exists, minimum free space |
| Verification | Confirms a new backup version was created |
| Retention | Keeps the last *N* versions (default 6) |
| Observability | Log file + Windows Event Log (IDs 1000/2000/3000) |
| Monitoring | `Test-BackupHealth.ps1` returns OK/CRITICAL exit codes |
| Scheduling | `schtasks` workaround for the missing `-Monthly` trigger on 2012 R2 |
| Runbook | Authoritative / non-authoritative restore in `docs/` |

## Quick start
```powershell
Install-WindowsFeature Windows-Server-Backup
Copy-Item *.ps1 C:\Scripts\
.\Backup-SystemState.ps1 -Target D: -KeepVersions 6 -MinFreeGB 20
.\Register-MonthlyTask.cmd      # as Administrator
```

## Exit codes
`0` OK, `1` target missing, `2` low disk space, `3` backup failed, `4` verification failed.

## Limitations & roadmap
- Backups stay on the same host by default: **add an off-host copy** (robocopy to a share or removable media)
- Email alerting (Send-MailMessage) on failure
- Pester tests

## License
MIT
