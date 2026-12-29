# Identity and Endpoint Lab

A small Active Directory lab I built at home to practice help desk and junior sysadmin work: creating and disabling user accounts, applying Group Policy, and checking what happens on the network when someone signs in.

## The setup

Two virtual machines in VMware Workstation, on a private NAT network:

| Machine | Role |
|---|---|
| DC01 | Windows Server 2025 domain controller and DNS server for `alexlab.local` |
| PC01 | Windows client joined to the domain, using DC01 for DNS |

The domain has separate OUs for Staff, IT, Lab Computers and Disabled Users. All names in this repo are made up.

![Domain details for alexlab.local](active-directory/screenshots/01-domain-promoted.png)

![OUs, users and groups](active-directory/screenshots/02-ous-and-groups.png)

## Scripts

### Onboard-Users.ps1

Reads new hires from a CSV and, for each person:

- creates an account in the Staff OU, with a username made from their first initial and last name
- adds them to All Staff, plus Finance if that is their department
- makes them change their password the first time they sign in
- skips anyone whose username already exists

It asks for the temporary password when it runs, so there is no password saved in the script.

![Group membership of a user created by the script](active-directory/screenshots/04-onboard-output.png)

### Offboard-User.ps1

Takes a username and:

- disables the account
- removes it from every group except Domain Users
- writes the date and time it was disabled in the description
- moves it to the Disabled Users OU

If the account is already in Disabled Users, it stops, so the original date isn't overwritten.

### Running them

Run these on the domain controller, in PowerShell as an administrator. The onboarding script expects the CSV at `C:\Scripts\new_hires.csv`.

```powershell
.\Onboard-Users.ps1
.\Offboard-User.ps1 -username jsmith
```

## Group Policy

A policy called Staff Desktop is linked to the Staff OU and blocks Control Panel and Settings. This is what a Staff user sees on PC01:

![Control Panel blocked by Group Policy](active-directory/screenshots/03-gpo-blocked.png)

## Network traffic in Wireshark

**DNS:** PC01 asks DC01 for the address of `dc01.alexlab.local` and gets `10.0.2.10`.

![DNS query and response](active-directory/screenshots/05-wireshark-dns.png)

**Kerberos:** PC01 gets the user's main ticket (AS-REQ and AS-REP), then uses it to ask for a ticket to a specific service (TGS-REQ and TGS-REP). The "preauth required" error is normal. It is the domain controller asking for proof of the password first.

![Kerberos ticket exchange](active-directory/screenshots/06-wireshark-kerberos.png)

## What I learned

- **Running a script twice matters.** My first offboarding script replaced the original disabled date when I ran it again. Now it checks whether the person was already offboarded.
- **Check for the last step, not the first.** Disabling the account happens early, so a disabled account might be only partly offboarded. Moving it to Disabled Users happens last, so that is what the script checks.
- **Timeouts in `tracert` don't always mean a problem.** The hops in the middle timed out, but 8.8.8.8 still replied at the end, so the connection was fine.
- **Keep passwords out of scripts.** My first version had the temporary password written in it. I changed that before putting it on GitHub.

More detail is in [notes.md](active-directory/notes.md).
