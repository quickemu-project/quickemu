$ErrorActionPreference = 'SilentlyContinue'
$os = Get-CimInstance Win32_OperatingSystem
"OS: $($os.Caption) $($os.Version) lang=$($os.OSLanguage) locale=$((Get-Culture).Name) ui=$((Get-UICulture).Name)"
"User: $env:USERNAME"
"--- VirtIO and display devices"
Get-PnpDevice -PresentOnly | Where-Object { $_.FriendlyName -match 'VirtIO|Red Hat|QEMU|Balloon|Display|Ethernet|e1000|Intel\(R\) PRO|Basic' } |
  Sort-Object FriendlyName | ForEach-Object { "{0} | {1} | {2}" -f $_.Status, $_.Class, $_.FriendlyName }
"--- Problem devices"
Get-PnpDevice -PresentOnly | Where-Object { $_.Status -ne 'OK' } | ForEach-Object { "{0} | {1} | {2}" -f $_.Status, $_.Class, $_.FriendlyName }
"--- Services"
Get-Service QEMU-GA, spice-agent, spice-webdavd, VirtioFsSvc, BalloonService -ErrorAction SilentlyContinue | ForEach-Object { "{0} {1}" -f $_.Name, $_.Status }
"--- Network"
Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.IPAddress -ne '127.0.0.1' } | ForEach-Object { "{0} {1}" -f $_.InterfaceAlias, $_.IPAddress }
try { $r = Invoke-WebRequest -UseBasicParsing -TimeoutSec 20 http://www.msftconnecttest.com/connecttest.txt; "Internet: $($r.StatusCode) $($r.Content)" } catch { "Internet: FAIL $($_.Exception.Message)" }
"--- Drives"
Get-CimInstance Win32_LogicalDisk | ForEach-Object { "{0} {1} {2}" -f $_.DeviceID, $_.DriveType, $_.VolumeName }
"--- Share"
"Share: $(Get-PSDrive -PSProvider FileSystem | ForEach-Object { Get-Content (Join-Path $_.Root 'share-test.txt') -TotalCount 1 } | Select-Object -First 1)"
"--- Activation/edition"
(Get-CimInstance SoftwareLicensingProduct -Filter "ApplicationID = '55c92734-d682-4d71-983e-d6ec3f16059f' AND PartialProductKey IS NOT NULL" | Select-Object -First 1 | ForEach-Object { "{0} status={1}" -f $_.Name, $_.LicenseStatus })
