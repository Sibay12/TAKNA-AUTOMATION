$ErrorActionPreference = "Stop"
Set-Location (Split-Path -Parent $PSScriptRoot)
if (-not (Test-Path ".\.venv\Scripts\python.exe")) {
  throw "पहले scripts\install.ps1 चलाएँ।"
}

Write-Host ""
Write-Host "TAKNA AI local server starting..." -ForegroundColor Cyan
Write-Host "This server is reachable from this PC and your trusted home LAN."
Write-Host "Do not use router port-forwarding for port 8000."
try {
  $addresses = Get-NetIPAddress -AddressFamily IPv4 -ErrorAction Stop |
    Where-Object { $_.IPAddress -notlike "127.*" -and $_.IPAddress -notlike "169.254.*" -and $_.PrefixOrigin -ne "WellKnown" }
  foreach ($address in $addresses) {
    Write-Host ("Phone/LAN URL: http://{0}:8000" -f $address.IPAddress) -ForegroundColor Green
  }
} catch {
  Write-Host "Find this PC's IPv4 address with ipconfig, then open http://PC-IP:8000 on a phone connected to the same Wi-Fi."
}
Write-Host "Computer URL: http://127.0.0.1:8000" -ForegroundColor Green
Write-Host ""

& .\.venv\Scripts\python.exe -m uvicorn app.main:app --host 0.0.0.0 --port 8000
