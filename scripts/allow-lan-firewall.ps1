$ErrorActionPreference = "Stop"
$ProjectRoot = Split-Path -Parent $PSScriptRoot
Set-Location $ProjectRoot
# Run PowerShell as Administrator. This allows port 8000 only on the Private
# Windows network profile; it does not create any router port-forwarding.
$ruleName = "TAKNA AI - Private LAN TCP 8000"
$existing = Get-NetFirewallRule -DisplayName $ruleName -ErrorAction SilentlyContinue
if ($existing) {
  Write-Host "Firewall rule already exists." -ForegroundColor Yellow
  exit 0
}
New-NetFirewallRule -DisplayName $ruleName -Direction Inbound -Action Allow -Protocol TCP -LocalPort 8000 -Profile Private -Program (Resolve-Path ".\.venv\Scripts\python.exe").Path | Out-Null
Write-Host "Allowed TCP 8000 on Private network profile only." -ForegroundColor Green
Write-Host "Keep your Wi-Fi network set to Private. Do not enable router port forwarding."
