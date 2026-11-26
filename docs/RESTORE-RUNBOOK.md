# Restore runbook: Domain Controller (System State)

> Test this in a VM first. A backup you have never restored is only a hope.

## Choose the restore type
| Situation | Type |
|-----------|------|
| DC is broken, another healthy DC exists | **Non-authoritative** (default): the DC catches up via replication |
| Objects were deleted by mistake, and the AD Recycle Bin is not enabled | **Authoritative** (ntdsutil) for those objects |
| Only one DC and it is lost | Non-authoritative restore on rebuilt hardware/VM |

## Non-authoritative restore
1. Reboot into **Directory Services Restore Mode** (`bcdedit /set safeboot dsrepair`, then reboot; use the DSRM password).
2. `wbadmin get versions` and note the version identifier.
3. `wbadmin start systemstaterecovery -version:<version> -backupTarget:D:`
4. Reboot normally (`bcdedit /deletevalue safeboot`).
5. Verify: `dcdiag /v`, `repadmin /replsummary`, `net share` (SYSVOL and NETLOGON present).

## Authoritative restore (specific objects)
After step 3 above, **do not reboot**:
```
ntdsutil
activate instance ntds
authoritative restore
restore object "CN=John Doe,OU=Commercial,DC=contoso,DC=local"
quit
quit
```
Reboot; the restored objects win replication.

## Post-restore checklist
- [ ] `dcdiag` passes, no replication errors
- [ ] A user can log on and Group Policies apply (`gpupdate /force`)
- [ ] DNS zones present
- [ ] Take a fresh backup
