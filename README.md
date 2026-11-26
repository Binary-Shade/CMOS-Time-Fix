# CMOS Time Fix

Automatically synchronizes the Windows system clock after every user logon.

This is useful when a dead or weak CMOS/RTC battery causes the computer clock to reset while powered off. The scheduled task waits for the network, starts the Windows Time service, and synchronizes with public NTP servers.

> The CMOS battery should still be replaced. This tool corrects the clock after Windows starts; it does not repair the BIOS/RTC clock.

## Requirements

- Windows 10 or Windows 11
- Administrator access
- An internet connection at logon

## Installation

1. Download or clone this repository.
2. Open **Windows PowerShell as Administrator**.
3. Change to the repository directory. For example:

   ```powershell
   cd C:\Path\To\CMOS-Time-Fix
   ```

4. Create the scheduled task:

   ```powershell
   schtasks.exe /Create /TN "Sync time at logon" /TR "powershell.exe -NoProfile -ExecutionPolicy Bypass -File `"$PWD\sync-time-at-logon.ps1`"" /SC ONLOGON /RU SYSTEM /RL HIGHEST /DELAY 0000:30 /F
   ```

The task runs 30 seconds after each logon with the privileges needed to update the system clock.

## Test immediately

Run the task without logging out:

```powershell
schtasks.exe /Run /TN "Sync time at logon"
```

To check the Windows Time status:

```powershell
w32tm.exe /query /status
```

## Uninstall

Remove the scheduled task:

```powershell
schtasks.exe /Delete /TN "Sync time at logon" /F
```

Deleting the task does not remove or change the PowerShell script.

## How it works

The script:

1. Waits for the network to become available.
2. Sets the Windows Time service to start automatically.
3. Configures `time.windows.com` and `pool.ntp.org` as NTP peers.
4. Attempts synchronization up to five times.
