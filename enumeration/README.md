# Enumeration

Before any attack, the attacker maps the domain from their foothold on the
subnet: what host is the DC, which ports and services are exposed, which
usernames are valid, and whether weak passwords get in. This phase feeds every
scenario that follows.

> Target: `ADDC01` — `192.168.10.7`, domain `myAD.local`.
> MITRE ATT&CK: [T1595](https://attack.mitre.org/techniques/T1595/) (Active
> Scanning), [T1087](https://attack.mitre.org/techniques/T1087/) (Account
> Discovery), [T1110](https://attack.mitre.org/techniques/T1110/) (Brute Force).

## 1. Port & service discovery (nmap)

```bash
nmap -Pn -sV -p- 192.168.10.7
nmap --script nbstat.nse 192.168.10.7
```

The scan immediately fingerprints the host as a Domain Controller — the mix of
open ports is characteristic of AD:

| Port | Service | Why it matters |
|------|---------|----------------|
| 53 | DNS | DC is also the DNS server |
| 88 | kerberos-sec | KDC — enables Kerberoasting / AS-REP roasting |
| 135 / 139 / 445 | msrpc / netbios-ssn / microsoft-ds | SMB — relay, enumeration |
| 389 / 636 / 3268 / 3269 | ldap / ldaps / global catalog | Directory queries |
| 464 | kpasswd | Kerberos password change |
| 5985 | wsman | WinRM — remote execution (see scenario 05) |

![nmap port scan of the DC](images/nmap-ports.png)

## 2. NetBIOS / SMB host info

```bash
nbtscan 192.168.10.7
nmblookup -A 192.168.10.7
crackmapexec smb 192.168.10.7
```

These confirm the NetBIOS name `ADDC01` and the domain `myAD.local`.
CrackMapExec also reports the build and, importantly, **SMB signing status** —
which decides whether the [SMB relay](../attacks/03-smb-relay/) attack is viable.

![nbtscan result](images/nbtscan.png)
![nmblookup NetBIOS names](images/nmblookup.png)
![CrackMapExec host info — Windows Server 2022, signing enabled](images/cme-smb-info.png)

## 3. Username enumeration (kerbrute)

[kerbrute](https://github.com/ropnop/kerbrute) abuses Kerberos pre-authentication
to tell valid usernames from invalid ones **without** generating a failed-logon
event for every guess — quieter than SMB-based guessing.

```bash
git clone https://github.com/ropnop/kerbrute.git
./kerbrute userenum --dc 192.168.10.7 -d myAD.local users.txt
```

Out of 26 candidate names, two came back valid
(`outhmane.mamouni`, `bakrmamouni`):

![kerbrute userenum — 2 valid usernames](images/kerbrute-userenum.png)

## 4. Password spraying

With valid usernames in hand, try one password across all of them (spraying),
which avoids locking accounts as fast as brute-forcing one account would:

```bash
# kerbrute (Kerberos pre-auth)
./kerbrute passwordspray --dc 192.168.10.7 -d myAD.local users.txt 'xyZ123@!'

# CrackMapExec (SMB)
crackmapexec smb 192.168.10.7 -u users.txt -p passwords.txt
```

The spray finds a valid login — `bakrmamouni:xyZ123@!`:

![kerbrute password spray — valid login found](images/kerbrute-passwordspray.png)

## 5. The lockout policy in action

Switching from spraying to **brute-forcing a single account** trips the domain's
account-lockout policy (see [`hardening/`](../hardening/)). Both kerbrute's
`--safe` mode and CrackMapExec surface `STATUS_ACCOUNT_LOCKED_OUT`:

![CrackMapExec spray hitting account lockout](images/cme-spray-lockout.png)
![CrackMapExec bulk spray — failures and lockouts](images/cme-spray.png)

This is the intended behaviour: the hardening baseline turns a noisy brute force
into a dead end, and every attempt is visible in Splunk (see
[scenario 01](../attacks/01-rdp-bruteforce/) for the detection queries).

## Detection summary

| Signal | Splunk query |
|--------|--------------|
| Failed logons spike | `index=endpoint EventCode=4625 \| stats count by Account_Name, src` |
| Account lockouts | `index=endpoint EventCode=4740 \| table _time, Account_Name, src` |
| Kerberos pre-auth failures | `index=endpoint EventCode=4771 \| stats count by Account_Name` |

## Tools used

| Tool | Purpose |
|------|---------|
| `nmap` | Port/service discovery, NetBIOS script |
| `nbtscan` / `nmblookup` | NetBIOS name resolution |
| `crackmapexec` | SMB host info, spraying, signing check |
| `kerbrute` | Kerberos username enumeration & spraying |
