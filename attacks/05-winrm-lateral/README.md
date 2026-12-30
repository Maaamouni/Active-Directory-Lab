# Scenario 05 — WinRM Lateral Movement

With valid credentials in hand, move laterally by executing commands remotely
over **WinRM / PowerShell Remoting**.

| | |
|---|---|
| **Technique** | Remote execution over WinRM (PSRemoting) |
| **MITRE ATT&CK** | [T1021.006](https://attack.mitre.org/techniques/T1021/006/) — Remote Services: WinRM |
| **Attacker** | `192.168.10.8` |
| **Target** | `ADDC01` — `192.168.10.7` |
| **Ports** | 5985 (HTTP) / 5986 (HTTPS) |
| **Key signal** | `4624` logon + WinRM service activity |

## Context

**WinRM** (Windows Remote Management) is the service behind PowerShell Remoting —
it lets admins run commands on remote hosts. The same mechanism is a lateral-movement
highway for an attacker who already holds valid credentials (from
[spraying](../../enumeration/), [poisoning](../02-llmnr-poisoning/) or
[Kerberoasting](../04-kerberoasting/)). WinRM listens on **5985** (HTTP) and
**5986** (HTTPS).

## Setup (lab target configuration)

To make the target accept remote commands, enable PSRemoting on it:

```powershell
Enable-PSRemoting -Force
Get-Service WinRM            # verify it's running
```

Example WinRM configuration used in the lab:

```powershell
winrm quickconfig -transport:https
Set-Item wsman:\localhost\client\trustedhosts *
Restart-Service WinRM
net localgroup "Remote Management Users" /add Administrator
```

## Attack

**1. Confirm the auth method** the domain uses (e.g. via a Metasploit WinRM
module or `crackmapexec winrm`).

> Note: online **brute forcing fails by design** here — the account-lockout GPO
> locks the account after 5 failed attempts (see [`hardening/`](../../hardening/)).
> Lateral movement needs *already-valid* credentials, not guessing.

**2. Open a remote session** with valid credentials:

```powershell
# From Windows
Enter-PSSession -ComputerName ADDC01 -Credential myAD\<user>
```

```bash
# From Kali, with CrackMapExec / Evil-WinRM
crackmapexec winrm 192.168.10.7 -u <user> -p <password>
evil-winrm -i 192.168.10.7 -u <user> -p <password>
```

A successful session gives command execution on the target as that user.

## Detection in Splunk

```spl
index=endpoint (EventCode=4624 Logon_Type=3) OR EventCode=4672
| search Source_Network_Address=192.168.10.8
| table _time, Account_Name, Logon_Type, Source_Network_Address
```

Plus WinRM-specific signals:

- Sysmon **Event ID 1** (process creation): `wsmprovhost.exe` spawning children
  (`cmd.exe`, `powershell.exe`) — the hallmark of a remote WinRM session.
- Network connections to **5985/5986** from an unusual source.

```spl
index=endpoint EventCode=1 ParentImage="*wsmprovhost.exe"
| table _time, host, Image, CommandLine
```

## Mitigation

- **Restrict WinRM** to management subnets / jump hosts via firewall and
  `TrustedHosts`; never leave `TrustedHosts *` in production.
- **Tiered administration** — don't let one credential reach every host.
- **Strong credentials + account lockout** so the credentials can't be guessed
  in the first place.
- **Monitor** `wsmprovhost.exe` child processes and 5985/5986 connections.
