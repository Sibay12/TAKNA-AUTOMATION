$ErrorActionPreference = "Stop"
Set-Location (Join-Path (Split-Path -Parent $PSScriptRoot) "web")
if (-not (Get-Command npm -ErrorAction SilentlyContinue)) { throw "Node.js LTS और npm इंस्टॉल करें।" }
if (-not (Test-Path "node_modules")) { npm install }
npm run build
if ($LASTEXITCODE -ne 0) { throw "UI build failed." }
Write-Host "Production UI build complete: web\dist" -ForegroundColor Green
