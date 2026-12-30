# Setup 3 — Domain Controller

The Domain Controller `ADDC01` hosts the `myAD.local` domain, DNS, and the
Kerberos KDC. This is the heart of the lab.

## 1. Promote the server

On a fresh Windows Server 2022 install:

1. Set a static IP: `192.168.10.7`, gateway `192.168.10.1`, DNS pointing at
   itself (`127.0.0.1`).
2. **Server Manager → Add Roles and Features** → install **Active Directory
   Domain Services**.
3. Promote the server to a Domain Controller and create a **new forest**:
   `myAD.local`.
4. Reboot.

## 2. Create the organizational structure

Create OUs, users, groups and computer accounts. Rather than clicking through
*Active Directory Users and Computers* for each one, the lab uses PowerShell —
see [`tools/ad-recon.ps1`](../tools/ad-recon.ps1) for the AD cmdlets, and
[`tools/usernames.txt`](../tools/usernames.txt) for the sample user list.

A minimal bulk-create example:

```powershell
Import-Csv .\users.csv | ForEach-Object {
    New-ADUser `
        -SamAccountName $_.sam `
        -GivenName $_.first `
        -Surname $_.last `
        -Name "$($_.first) $($_.last)" `
        -UserPrincipalName "$($_.sam)@myAD.local" `
        -AccountPassword (ConvertTo-SecureString $_.password -AsPlainText -Force) `
        -Enabled $true
}
```

## 3. Apply the hardening baseline

Once the domain exists, apply the GPO and NTFS baseline documented in
[`hardening/`](../hardening/) — the account-lockout policy in particular is what
makes the brute-force and spraying scenarios behave realistically.

## 4. Verify logging

Confirm the host is forwarding to Splunk (see
[setup 2](02-universal-forwarder.md)):

```spl
index=endpoint host=ADDC01 | stats count by sourcetype
```
