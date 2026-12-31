$ErrorActionPreference = "Stop"
Set-Location (Join-Path (Split-Path -Parent $PSScriptRoot) "whatsapp-web")
if (-not (Get-Command node -ErrorAction SilentlyContinue)) { throw "Node.js LTS इंस्टॉल करें।" }
if (-not (Test-Path "node_modules")) { npm install }
npm start
