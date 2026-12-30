# Hardening — GPO & NTFS Baseline

The defensive baseline the attack scenarios are tested against. Group Policy and
NTFS permissions are the two levers that turn several of the attacks in this lab
from easy wins into dead ends.

## Group Policy Objects (GPOs)

A **GPO** is a set of rules applied to an Organizational Unit (OU). Each GPO has
two halves:

- **Computer policy** — applies to the machine, whoever logs in.
- **User policy** — follows the user, whatever machine they use.

Policies are stored in **SYSVOL** (readable by all domain members) and refreshed
on login, at a periodic interval, or on demand:

```powershell
gpupdate /force
```

Managed from **Group Policy Management** on the DC.

### 1. Account lockout — defence against brute force

Locks an account after a small number of failed logons, so online brute force
and spraying stop almost immediately.

![Account lockout policy](images/gpo-account-lockout.png)

> **Verified in [enumeration](../enumeration/) and [scenario 01](../attacks/01-rdp-bruteforce/):**
> once this policy is active, CrackMapExec and kerbrute report
> `STATUS_ACCOUNT_LOCKED_OUT` after a handful of attempts instead of grinding
> through the wordlist.

![Lockout policy stopping the attack](images/gpo-lockout-test.png)

### 2. Password policy

Enforce length and complexity — the single most effective control against
offline cracking of captured hashes (see
[scenario 02](../attacks/02-llmnr-poisoning/)). The baseline requires passwords
**longer than 14 characters**.

![Password policy](images/gpo-password-policy.png)

### 3. Restrict Control Panel

Reduce the attack surface on workstations by hiding the Control Panel and
settings from standard users.

![Restrict Control Panel](images/gpo-restrict-control-panel.png)

### 4. Mapped network drives

Drive maps can be pushed centrally via GPO (**User Configuration → Preferences →
Drive Maps**) instead of being set by hand on each desktop.

![GPO drive maps](images/gpo-drive-maps.png)

## NTFS permissions & shared folders

NTFS is the modern Windows file system; unlike FAT32 it supports per-object
security, disk quotas (via FSRM), and shadow copies. **Use NTFS for everything in
AD** — FAT32 cannot enforce permissions.

### Principle of least privilege

A shared folder `data` on `ADDC01` demonstrates the model:

1. Share the folder, then set permissions.
2. Grant only what each principal needs — assign to **groups**, not individual
   users (RBAC).

![Share permissions](images/ntfs-permissions.png)

Testing it: one user has read-only access and is denied edits…

![Access denied for a read-only user](images/ntfs-access-denied.png)

…until granted write explicitly:

![Access granted after permission change](images/ntfs-access-granted.png)

**Best practices**

- Never grant *Full Control* to ordinary users.
- Assign permissions to **groups** (role-based), not to individual accounts.
- Disable inheritance deliberately, not by accident, when scoping a folder.
- Keep **shadow copies** enabled on file shares so snapshots exist for recovery.

## Mapping to the attacks

| Control | Blunts |
|---------|--------|
| Account lockout | [01 — RDP brute force](../attacks/01-rdp-bruteforce/), password spraying |
| Strong password policy | [02 — LLMNR poisoning](../attacks/02-llmnr-poisoning/) (offline cracking), [04 — Kerberoasting](../attacks/04-kerberoasting/) |
| Least-privilege NTFS / RBAC | Lateral movement, data access after compromise |
| Disable LLMNR/NBT-NS (via GPO) | [02 — LLMNR poisoning](../attacks/02-llmnr-poisoning/), [03 — SMB relay](../attacks/03-smb-relay/) |
