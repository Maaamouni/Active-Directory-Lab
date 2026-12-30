# Setup 4 — pfSense Firewall & IDS

pfSense sits in front of the domain network, acting as the router/firewall
between the lab and the Internet. It also runs **Suricata** as an IDS so
perimeter traffic can be inspected.

## 1. Interfaces

The pfSense VM uses two network adapters:

| Adapter | Type | Purpose |
|---------|------|---------|
| WAN | Bridged | Uplink to the physical network / Internet |
| LAN | Internal / NAT network (`myAD`) | The `192.168.10.0/24` domain subnet |

pfSense is the gateway for the domain: `192.168.10.1`.

## 2. Firewall rules

Place the firewall **in front of** the DC network so all traffic to and from the
domain passes through it. Start from default-deny on WAN and allow only what the
lab needs outbound.

If you need to temporarily disable packet filtering while troubleshooting
connectivity:

```sh
pfctl -d    # disable the firewall (re-enable with: pfctl -e)
```

> Only disable the firewall for short, deliberate troubleshooting — re-enable it
> before running any scenario, otherwise the IDS sees nothing.

## 3. Suricata (IDS)

Install **Suricata** from **System → Package Manager**, enable it on the WAN (and
optionally LAN) interface, and enable a ruleset (e.g. ET Open). Suricata gives a
network-level view that complements the host logs Splunk collects — useful for
spotting scanning and exploitation traffic that never reaches a Windows event
log.
