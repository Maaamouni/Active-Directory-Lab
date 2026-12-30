# Active Directory Attack & Detection Lab

A self-built lab for practising common **Active Directory attacks** and, just as
importantly, **detecting them** in a SIEM. Every scenario follows the same loop:
run the attack from a Kali box, watch the events land in **Splunk**, identify the
tell-tale signature, then harden the domain so the attack no longer works.

The goal is not only to *perform* attacks, but to understand the **log evidence**
each one leaves behind — the view a blue team actually works from.

![Lab architecture](docs/images/lab-architecture.png)

---

## Lab at a glance

| | |
|---|---|
| **Domain** | `myAD.local` |
| **Domain Controller** | `ADDC01` — Windows Server 2022 (`192.168.10.7`) |
| **SIEM** | Splunk Enterprise on Ubuntu Server (`192.168.10.10:8000`), index `endpoint` |
| **Log sources** | Splunk Universal Forwarder + **Sysmon** on every Windows host |
| **Perimeter** | pfSense firewall / router with Suricata IDS |
| **Attacker** | Kali Linux on the internal subnet |
| **Network** | `192.168.10.0/24`, gateway `192.168.10.1` |

> IP addresses may change slightly from one scenario to the next; each scenario
> states the addresses it uses.

---

## Repository layout

```
.
├── docs/            Architecture, network topology and diagrams
├── setup/           Build the lab: Splunk, forwarders, pfSense, the domain
├── enumeration/     Recon of the domain from an unauthenticated foothold
├── hardening/       Defensive baseline — GPOs and NTFS permissions
├── attacks/         The scenarios (attack → detection → mitigation)
└── tools/           Helper scripts (recon, password spraying, wordlists)
```

---

## Attack scenarios

Each scenario is self-contained and follows the same template:
**Context → Attack → Detection in Splunk → Mitigation**.

| # | Scenario | Technique | MITRE ATT&CK | Key detection |
|---|----------|-----------|--------------|---------------|
| 01 | [RDP brute force](attacks/01-rdp-bruteforce/) | Credential brute force over RDP (`crowbar`) | [T1110](https://attack.mitre.org/techniques/T1110/) | `EventCode=4625` burst |
| 02 | [LLMNR / NBT-NS poisoning](attacks/02-llmnr-poisoning/) | Spoof name resolution, capture & crack NetNTLMv2 (`responder`, `hashcat`) | [T1557.001](https://attack.mitre.org/techniques/T1557/001/) | NTLMv2 auth to attacker host |
| 03 | [SMB relay](attacks/03-smb-relay/) | Relay NTLM auth without SMB signing (`ntlmrelayx`) | [T1557.001](https://attack.mitre.org/techniques/T1557/001/) | Anomalous network logon `4624` type 3 |
| 04 | [Kerberoasting](attacks/04-kerberoasting/) | Request & crack service tickets (`kerbrute`, SPN roasting) | [T1558.003](https://attack.mitre.org/techniques/T1558/003/) | `EventCode=4769` RC4 tickets |
| 05 | [WinRM lateral movement](attacks/05-winrm-lateral/) | Remote execution over WinRM / PSRemoting | [T1021.006](https://attack.mitre.org/techniques/T1021/006/) | `4624` logon + WinRM `5985` activity |

Supporting phases: [**Enumeration**](enumeration/) (what the attacker learns first)
and [**Hardening**](hardening/) (the GPO baseline the attacks are tested against).

---

## Building the lab

Start-to-finish build instructions live in [`setup/`](setup/):

1. [Splunk server](setup/01-splunk-server.md) — the SIEM
2. [Universal Forwarder & Sysmon](setup/02-universal-forwarder.md) — ship Windows logs
3. [Domain Controller](setup/03-domain-controller.md) — `myAD.local`, users and groups
4. [pfSense firewall](setup/04-pfsense-firewall.md) — perimeter and IDS

---

## What this lab demonstrates

- Standing up a Windows AD domain with a realistic logging pipeline (Sysmon + forwarders + Splunk)
- Executing and, crucially, **reading** the forensic trail of common AD attacks
- Mapping each attack to **MITRE ATT&CK** and to concrete Windows Event IDs
- Applying a **defensive baseline** (GPOs, NTFS, protocol hardening) and verifying it works

> ⚠️ **Scope & ethics.** Everything here runs in an isolated, self-owned virtual
> lab for learning blue- and red-team fundamentals. The captured hashes,
> wordlists and credentials in this repo are throwaway lab artifacts. Never run
> these techniques against systems you do not own or are not explicitly
> authorised to test.
