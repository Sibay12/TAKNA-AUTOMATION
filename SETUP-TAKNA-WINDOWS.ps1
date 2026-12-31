param([switch]$StartServer)
$ErrorActionPreference = "Stop"
$Root = $PSScriptRoot
Set-Location $Root
function Test-Command { param([string]$Name) return [bool](Get-Command $Name -ErrorAction SilentlyContinue) }
Write-Host "TAKNA AI - Fresh Windows Setup" -ForegroundColor Cyan
$pythonReady = $false
if (Test-Command "py") { & py -3.11 --version *> $null; $pythonReady = ($LASTEXITCODE -eq 0) }
$nodeReady = (Test-Command "node") -and (Test-Command "npm")
if (-not $pythonReady -or -not $nodeReady) {
    if (-not (Test-Command "winget")) { throw "Python 3.11 और Node.js LTS इंस्टॉल करें। winget नहीं मिला; फिर यह setup file दोबारा चलाएँ।" }
    if (-not $pythonReady) { winget install --id Python.Python.3.11 -e --scope user --accept-package-agreements --accept-source-agreements; if ($LASTEXITCODE -ne 0) { throw "Python installation failed." } }
    if (-not $nodeReady) { winget install --id OpenJS.NodeJS.LTS -e --scope user --accept-package-agreements --accept-source-agreements; if ($LASTEXITCODE -ne 0) { throw "Node.js installation failed." } }
    Write-Host "Prerequisites installed. Close PowerShell, open a new window, and rerun this file." -ForegroundColor Green
    exit 0
}
py -3.11 --version
node --version
npm --version
if (-not (Test-Path (Join-Path $Root ".venv\Scripts\python.exe"))) {
    py -3.11 -m venv .venv
    if ($LASTEXITCODE -ne 0) { throw "Could not create Python virtual environment." }
}
$VenvPython = Join-Path $Root ".venv\Scripts\python.exe"
& $VenvPython -m pip install --upgrade pip
if ($LASTEXITCODE -ne 0) { throw "pip upgrade failed." }
& $VenvPython -m pip install -r requirements.txt
if ($LASTEXITCODE -ne 0) { throw "Python requirements installation failed." }
Push-Location (Join-Path $Root "web")
try {
    npm install
    if ($LASTEXITCODE -ne 0) { throw "npm install failed." }
    npm run build
    if ($LASTEXITCODE -ne 0) { throw "Frontend production build failed." }
} finally { Pop-Location }
$EnvPath = Join-Path $Root ".env"
if (-not (Test-Path $EnvPath)) {
    Write-Host "Create your private owner login. These values stay on this PC." -ForegroundColor Cyan
    $LoginId = Read-Host "Choose Owner Login ID"
    if ([string]::IsNullOrWhiteSpace($LoginId) -or $LoginId.Contains([char]10) -or $LoginId.Contains([char]13)) { throw "Login ID cannot be empty or contain line breaks." }
    $SecurePassword = Read-Host "Choose Owner Password (minimum 12 characters)" -AsSecureString
    if ($SecurePassword.Length -lt 12) { throw "Use a password with at least 12 characters." }
    $Bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($SecurePassword)
    try { $PlainPassword = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($Bstr) } finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($Bstr) }
    $EscapedPassword = $PlainPassword.Replace('\','\\').Replace('"','\"')
    $PlainPassword = $null
    $SecretBytes = New-Object byte[] 48
    $Rng = New-Object Security.Cryptography.RNGCryptoServiceProvider
    try { $Rng.GetBytes($SecretBytes) } finally { $Rng.Dispose() }
    $Secret = [Convert]::ToBase64String($SecretBytes).TrimEnd('=').Replace('+','-').Replace('/','_')
    [Array]::Clear($SecretBytes,0,$SecretBytes.Length)
    $EnvContent = @"
TAKNA_LOGIN_ID=$LoginId
TAKNA_LOGIN_PASSWORD="$EscapedPassword"
TAKNA_AUTH_SECRET=$Secret
TAKNA_COOKIE_SECURE=false
OLLAMA_BASE_URL=http://127.0.0.1:11434
OLLAMA_MODEL=
GOOGLE_CLIENT_ID=
GOOGLE_CLIENT_SECRET=
GOOGLE_REDIRECT_URI=http://127.0.0.1:8000/oauth/google/callback
META_APP_ID=
META_APP_SECRET=
META_REDIRECT_URI=http://127.0.0.1:8000/oauth/meta/callback
WHATSAPP_TARGET_NUMBER=
WHATSAPP_BRIDGE_PORT=3031
WHATSAPP_VIDEO_DIR=
OPENROUTER_API_KEY=
TAKNA_DATA_DIR=
"@
    $Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($EnvPath,$EnvContent,$Utf8NoBom)
    $EscapedPassword = $null
    $Secret = $null
    Write-Host "Private .env created. Do not upload it." -ForegroundColor Green
} else { Write-Host "Existing .env found. It was left unchanged." -ForegroundColor Yellow }
Write-Host "Setup and production frontend build completed." -ForegroundColor Green
Write-Host "Start server: .\scripts\start.ps1"
Write-Host "Open: http://127.0.0.1:8000"
Write-Host "Use the LAN URL printed by start.ps1 on your phone."
Write-Host "Do not create router port-forwarding for port 8000."
if ($StartServer) { & (Join-Path $Root "scripts\start.ps1") }
