# Tools

Helper scripts and wordlists used across the lab scenarios.

| File | Purpose | Used by |
|------|---------|---------|
| [`ad-recon.ps1`](ad-recon.ps1) | PowerShell cheatsheet for AD enumeration & admin (inventory users/computers/groups, create/modify accounts, handle lockouts) | [setup](../setup/03-domain-controller.md), [enumeration](../enumeration/) |
| [`ntlm_passwordspray.py`](ntlm_passwordspray.py) | HTTP NTLM password-spraying script (one password across a user list) | [enumeration](../enumeration/) |
| [`usernames.txt`](usernames.txt) | Sample domain usernames for enumeration / spraying | [enumeration](../enumeration/) |

## ntlm_passwordspray.py

Sprays a single password against a list of users over HTTP NTLM auth.

```bash
python3 ntlm_passwordspray.py -u usernames.txt -f myAD.local \
    -p 'Password1' -a http://192.168.10.7/
```

| Flag | Meaning |
|------|---------|
| `-u` | user list file |
| `-f` | FQDN / domain |
| `-p` | password to spray |
| `-a` | target URL |

> Lab use only. Spraying trips the account-lockout policy — see
> [`hardening/`](../hardening/).
