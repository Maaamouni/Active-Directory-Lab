# Setup 1 — Splunk Server (the SIEM)

Splunk is the central SIEM that indexes logs from every host in the lab. It runs
on an Ubuntu Server VM and is reachable at `http://192.168.10.10:8000`.

## 1. Prepare the VM

1. Download **Splunk Enterprise** from [splunk.com](https://www.splunk.com/) (free trial / dev licence).
2. Download an **Ubuntu Server** ISO and install it on a VM.
3. Install the VirtualBox guest tools so you can share the installer into the VM:

   ```bash
   sudo apt install virtualbox-guest-additions-iso virtualbox-guest-utils
   ```

4. Enable a shared folder in the VM settings pointing to the directory that holds
   the Splunk `.deb` package.

## 2. Install Splunk

Mount the shared folder and install the package:

```bash
cd ~
mkdir share
sudo mount -t vboxsf <share_name> share/
sudo dpkg -i share/splunk_<version>.deb
```

Start Splunk and enable it at boot:

```bash
sudo /opt/splunk/bin/splunk start --accept-license
sudo /opt/splunk/bin/splunk enable boot-start
```

## 3. First login

Open `http://192.168.10.10:8000` and log in with the admin credentials you set
during the first start.

## 4. Create the receiving index and listener

So that forwarders have somewhere to send data:

1. **Settings → Indexes → New Index** → name it `endpoint`.
2. **Settings → Forwarding and receiving → Configure receiving** → add a new
   listener on port **9997**.

The Windows hosts are configured to forward into this index in
[the next step](02-universal-forwarder.md).
