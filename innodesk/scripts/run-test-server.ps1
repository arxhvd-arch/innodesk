<#
.SYNOPSIS
  Runs a LAN-only InnoDesk TEST server (RustDesk Server OSS 1.1.16 hbbs + hbbr) on this Windows PC.

.DESCRIPTION
  For testing development builds before the VPS exists. Not for production: the production server
  is the Docker deployment in innodesk/server.

  - Downloads rustdesk-server-windows-x86_64-unsigned.zip from the official GitHub release and
    verifies its SHA-256 (pinned below) before running anything.
  - Keeps its data (including the TEST private key) in %LOCALAPPDATA%\InnoDesk-TestServer, outside
    the repository.
  - Runs hbbs and hbbr with "-k _", like production, and prints the public key and LAN address
    to enter in a development build (Settings > Network > ID/Relay server).

  Other PCs can reach it only if Windows Firewall allows TCP 21115-21117 and UDP 21116. Adding
  those rules needs an administrator PowerShell. They are printed, not applied.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File innodesk\scripts\run-test-server.ps1
  (Ctrl+C stops both services.)
#>
[CmdletBinding()]
param(
  [string]$DataDir = (Join-Path $env:LOCALAPPDATA 'InnoDesk-TestServer')
)
$ErrorActionPreference = 'Stop'

$Version = '1.1.16'
$ZipName = 'rustdesk-server-windows-x86_64-unsigned.zip'
$ZipUrl  = "https://github.com/rustdesk/rustdesk-server/releases/download/$Version/$ZipName"
$ZipSha256 = 'B865A3A62FC8755B45480C508F1C4871C3338590408DDA8C58C7E9C373B7ADB0'

New-Item -ItemType Directory -Force $DataDir | Out-Null
$zip = Join-Path $DataDir $ZipName
$bin = Join-Path $DataDir "bin-$Version"

if (-not (Test-Path (Join-Path $bin 'x86_64\hbbs.exe'))) {
  Write-Host "Downloading $ZipUrl"
  Invoke-WebRequest -Uri $ZipUrl -OutFile $zip -UseBasicParsing
  $hash = (Get-FileHash $zip -Algorithm SHA256).Hash
  if ($hash -ne $ZipSha256) {
    Remove-Item $zip -Force
    throw "SHA-256 mismatch for $ZipName (got $hash). Not running it."
  }
  Expand-Archive -Path $zip -DestinationPath $bin -Force
}
$hbbs = Join-Path $bin 'x86_64\hbbs.exe'
$hbbr = Join-Path $bin 'x86_64\hbbr.exe'

$lan = Get-NetIPAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue |
  Where-Object { $_.IPAddress -notmatch '^(127\.|169\.254\.)' -and $_.PrefixOrigin -ne 'WellKnown' } |
  Select-Object -First 1 -ExpandProperty IPAddress
if (-not $lan) { $lan = '127.0.0.1' }

Write-Host ''
Write-Host 'Windows Firewall rules other PCs need (run once, in an ADMINISTRATOR PowerShell):'
Write-Host '  New-NetFirewallRule -DisplayName "InnoDesk test server TCP" -Direction Inbound -Protocol TCP -LocalPort 21115-21117 -Action Allow -Profile Private'
Write-Host '  New-NetFirewallRule -DisplayName "InnoDesk test server UDP" -Direction Inbound -Protocol UDP -LocalPort 21116 -Action Allow -Profile Private'
Write-Host ''

# Both processes run in $DataDir so they share id_ed25519 / id_ed25519.pub and db_v2.sqlite3.
$relay = Start-Process -FilePath $hbbr -ArgumentList '-k','_' -WorkingDirectory $DataDir -NoNewWindow -PassThru
$id    = Start-Process -FilePath $hbbs -ArgumentList '-r',"$($lan):21117",'-k','_' -WorkingDirectory $DataDir -NoNewWindow -PassThru

$pub = Join-Path $DataDir 'id_ed25519.pub'
for ($i = 0; $i -lt 30 -and -not (Test-Path $pub); $i++) { Start-Sleep -Milliseconds 500 }

Write-Host ''
Write-Host '================ InnoDesk TEST server running ================'
Write-Host "  ID server : $lan"
Write-Host "  Relay     : $($lan):21117"
if (Test-Path $pub) { Write-Host "  Key       : $((Get-Content $pub -Raw).Trim())" } else { Write-Host '  Key       : (not created yet; see output above)' }
Write-Host "  Data      : $DataDir   (contains the TEST private key; do not share)"
Write-Host '  Ctrl+C to stop.'
Write-Host '==============================================================='

try {
  Wait-Process -Id $relay.Id, $id.Id
} finally {
  foreach ($p in @($id, $relay)) { if ($p -and -not $p.HasExited) { Stop-Process -Id $p.Id -Force } }
}
