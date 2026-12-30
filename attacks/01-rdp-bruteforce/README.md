# Scenario 01 — RDP Brute Force

Brute-force a user's password over **RDP**, then find the attack in Splunk from
the burst of failed-logon events it generates.

| | |
|---|---|
| **Technique** | Credential brute force over RDP |
| **MITRE ATT&CK** | [T1110](https://attack.mitre.org/techniques/T1110/) — Brute Force |
| **Attacker** | Kali — `192.168.10.40` |
| **Target** | `192.168.10.100` |
| **Tool** | [`crowbar`](https://github.com/galkan/crowbar) |
| **Key signal** | `EventCode=4625` (failed logon) burst |

## Context

RDP exposed to an attacker on the subnet is a classic entry point. With a valid
username (from [enumeration](../../enumeration/)) and a wordlist, an attacker can
try passwords until one works — unless an account-lockout policy stops them.

## Attack

**1. Set the attacker's static IP** (`/etc/netplan/01-network-manager-all.yaml`):

```yaml
network:
  version: 2
  ethernets:
    enp0s3:
      addresses:
        - 192.168.10.40/24
      gateway4: 192.168.10.1
      nameservers:
        addresses: [8.8.8.8]
```

**2. Confirm reachability.** On the target, allow inbound ICMP (Windows Defender
Firewall → Advanced settings → Inbound Rules → *File and Printer Sharing (Echo
Request – ICMPv4-In)*), then ping it from Kali.

**3. Run the brute force:**

```bash
git clone https://github.com/galkan/crowbar.git
nano passwords.txt          # candidate passwords
python3 crowbar.py -b rdp -u <username> -C passwords.txt -s 192.168.10.100/32
```

![crowbar finding valid RDP credentials](images/crowbar-success.png)

## Detection in Splunk

Splunk centralises the logs from every host. Open the Splunk web UI
(`192.168.10.10:8000`) → **Search & Reporting**, and query the `endpoint` index
over the last 15 minutes:

```spl
index=endpoint EventCode=4625
```

**Event ID 4625** means *"an account failed to log on."* A brute force produces a
tight cluster of them — here, 22 failures for one account in a short window:

![Splunk showing EventCode 4625 with a high count](images/splunk-4625.png)

Drill into an event to pull the **source IP** of the attacker:

![Splunk event detail revealing the attacker IP](images/splunk-source-ip.png)

A tighter detection query:

```spl
index=endpoint EventCode=4625
| stats count by Account_Name, src_ip
| where count > 10
| sort - count
```

## Mitigation

- **Account lockout policy** — the GPO in [`hardening/`](../../hardening/) stops
  the brute force after a few attempts.
- **Don't expose RDP** to untrusted networks; put it behind a VPN / bastion.
- **Network Level Authentication (NLA)** and MFA where possible.
- **Alert** on 4625 bursts in Splunk (saved search → alert).
