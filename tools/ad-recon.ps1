<#
    ad-recon.ps1 — Active Directory enumeration & administration cheatsheet
    Run on a domain-joined Windows host (requires the ActiveDirectory module /
    RSAT). Lab domain: myAD.local

    These are the PowerShell building blocks used to populate and inspect the
    lab domain. Review before running — do not pipe blindly.
#>

# --- Host / domain context -------------------------------------------------

# Domain this machine belongs to
(Get-CimInstance Win32_ComputerSystem).Domain

# This machine's hostname (handy when access is denied by name)
hostname

# Show environment variables, including USERDOMAIN / USERNAME
Get-ChildItem Env: | Where-Object Name -match 'USER|DOMAIN'

# --- Discover the AD cmdlets -----------------------------------------------

Get-Command *ADUser
Get-Command *ADComputer
Get-Command *ADGroup

# --- Inventory -------------------------------------------------------------

Get-ADUser     -Filter *          # all users
Get-ADComputer -Filter *          # all computers
Get-ADGroup    -Filter *          # all groups

# Details about a single account
Get-ADUser -Identity <username> -Properties *

# --- Create / modify accounts ----------------------------------------------

# Create a new user (prompts for the password securely)
New-ADUser `
    -SamAccountName <username> `
    -GivenName <firstname> `
    -Surname <lastname> `
    -UserPrincipalName "<username>@myAD.local" `
    -AccountPassword (Read-Host -AsSecureString "Enter the password") `
    -Enabled $true

# Update an existing user's attribute
Set-ADUser <username> -GivenName <new_givenname>

# Reset a user's password
Set-ADAccountPassword <username> -Reset `
    -NewPassword (Read-Host -AsSecureString -Prompt 'New Password') -Verbose

# --- Lockout handling (ties into the account-lockout GPO) ------------------

Search-ADAccount -LockedOut       # list currently locked-out accounts
Unlock-ADAccount <username>       # unlock one
