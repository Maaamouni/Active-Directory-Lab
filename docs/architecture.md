# Lab Architecture

![Lab architecture](images/lab-architecture.png)

The lab recreates a small enterprise network: a Windows domain behind a firewall,
with every host shipping its logs to a central SIEM. An attacker VM sits on the
internal subnet and plays the role of a foothold machine.

## Hosts

| Host | Role | OS | IP | Notes |
|------|------|----|----|-------|
| `ADDC01` | Domain Controller, DNS, KDC | Windows Server 2022 (Build 20348) | `192.168.10.7` | Domain `myAD.local` |
| Splunk | SIEM / log indexer | Ubuntu Server | `192.168.10.10` | Web UI on `:8000`, receives on `:9997` |
| Windows clients | Domain-joined workstations | Windows 10/11 | `192.168.10.x` | Run the Universal Forwarder + Sysmon |
| Kali | Attacker | Kali Linux | `192.168.10.40` / `.8` | Varies per scenario |
| pfSense | Firewall / router / IDS | pfSense + Suricata | `192.168.10.1` | Gateway; sits between the domain and the Internet |

## Network

- Subnet: `192.168.10.0/24`
- Gateway: `192.168.10.1` (pfSense)
- The domain network reaches the Internet **through** pfSense (bridged + NAT),
  so perimeter traffic can be inspected by Suricata.

## Logging pipeline

```
Windows hosts  ──┐
 (Security,      │   Splunk Universal Forwarder
  System,        ├──────────────────────────────►  Splunk  ──►  Search & Reporting
  Application,    │        TCP 9997                 (index =      (detection queries)
  Sysmon)       ──┘                                  endpoint)
```

Every Windows host forwards four channels into the `endpoint` index:
Application, Security, System, and **Microsoft-Windows-Sysmon/Operational**.
Sysmon adds process-creation, network-connection and other high-fidelity events
that the default Windows auditing does not provide. See
[`setup/02-universal-forwarder.md`](../setup/02-universal-forwarder.md) for the
`inputs.conf` used.

## Diagram source

The editable topology diagram is [`Architecture.drawio`](Architecture.drawio)
(open with [draw.io](https://app.diagrams.net/)).
