$ErrorActionPreference = "Stop"
Set-Location (Split-Path -Parent $PSScriptRoot)
if (-not (Get-Command py -ErrorAction SilentlyContinue)) {
  throw "Python launcher 'py' नहीं मिला। Python 3.11+ इंस्टॉल करके फिर चलाएँ।"
}
py -3.11 -m venv .venv
if ($LASTEXITCODE -ne 0) { throw "Python 3.11 उपलब्ध नहीं है या venv नहीं बन पाया।" }
& .\.venv\Scripts\python.exe -m pip install --upgrade pip
& .\.venv\Scripts\python.exe -m pip install -r requirements.txt
Write-Host "Installation complete. अब scripts\start.ps1 चलाएँ।" -ForegroundColor Green
