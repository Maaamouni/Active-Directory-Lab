# Setup 2 — Universal Forwarder & Sysmon

Each Windows host ships its logs to Splunk with the **Universal Forwarder**, and
runs **Sysmon** for high-fidelity telemetry (process creation, network
connections, etc.) that the default Windows auditing does not provide.

## 1. Install the Universal Forwarder

1. Download the **Splunk Universal Forwarder** for Windows and install it.
2. Point it at the Splunk indexer as the receiving server:

   ```
   192.168.10.10:9997
   ```

## 2. Install and configure Sysmon

1. Download **Sysmon** (Sysinternals).
2. Install it with a configuration (a community config such as SwiftOnSecurity's
   is a good starting point):

   ```powershell
   sysmon64.exe -accepteula -i sysmonconfig.xml
   ```

## 3. Tell the forwarder which logs to send

Create `inputs.conf` in:

```
C:\Program Files\SplunkUniversalForwarder\etc\system\local\
```

with the following contents. This forwards the Application, Security and System
channels plus the Sysmon operational log into the `endpoint` index:

```ini
[WinEventLog://Application]
index = endpoint
disabled = false

[WinEventLog://Security]
index = endpoint
disabled = false

[WinEventLog://System]
index = endpoint
disabled = false

[WinEventLog://Microsoft-Windows-Sysmon/Operational]
index = endpoint
disabled = false
renderXml = true
source = XmlWinEventLog:Microsoft-Windows-Sysmon/Operational
```

## 4. Restart and verify

Restart the forwarder service, then confirm data is arriving in Splunk:

```spl
index=endpoint | stats count by host
```

Every forwarding host should appear in the results.
