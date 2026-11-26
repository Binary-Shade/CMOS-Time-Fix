# Synchronize the Windows clock after sign-in.
# This is intended to run from a Scheduled Task with highest privileges.

$ErrorActionPreference = 'SilentlyContinue'

# Give Wi-Fi/Ethernet a moment to become available after logon.
Start-Sleep -Seconds 30

Set-Service -Name W32Time -StartupType Automatic
Start-Service -Name W32Time

# Use reliable public NTP servers.
w32tm.exe /config /manualpeerlist:"time.windows.com,0x9 pool.ntp.org,0x9" /syncfromflags:manual /update | Out-Null

# Retry because networking may still be initializing.
for ($attempt = 1; $attempt -le 5; $attempt++) {
    w32tm.exe /resync /force | Out-Null
    if ($LASTEXITCODE -eq 0) { break }
    Start-Sleep -Seconds 15
}
