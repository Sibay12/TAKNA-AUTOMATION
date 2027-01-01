param([switch]$StartServer)
$ErrorActionPreference = "Stop"
$Root = $PSScriptRoot
Set-Location $Root
function Test-Command { param([string]$Name) return [bool](Get-Command $Name -ErrorAction SilentlyContinue) }
function Refresh-ProcessPath {
    $MachinePath = [Environment]::GetEnvironmentVariable("Path","Machine")
    $UserPath = [Environment]::GetEnvironmentVariable("Path","User")
    $env:Path = "$MachinePath;$UserPath;$env:Path"
}
function Install-NodeLts {
    Write-Host "Installing Node.js LTS..." -ForegroundColor Cyan
    $WingetOK = $false
    if (Test-Command "winget") {
        try {
            winget install --id OpenJS.NodeJS.LTS -e --source winget --accept-package-agreements --accept-source-agreements --disable-interactivity
            Refresh-ProcessPath
            $WingetOK = (Test-Command "node") -and (Test-Command "npm")
        } catch { Write-Warning "winget Node.js install failed; trying official Node.js installer." }
    }
    if ($WingetOK) { return }
    $Arch = $env:PROCESSOR_ARCHITECTURE
    if ($env:PROCESSOR_ARCHITEW6432) { $Arch = $env:PROCESSOR_ARCHITEW6432 }
    if ($Arch -eq "ARM64") { $NodeArch = "arm64" }
    elseif ([Environment]::Is64BitOperatingSystem) { $NodeArch = "x64" }
    else { throw "Automatic Node.js installation supports 64-bit Windows only. Install Node.js LTS manually." }
    $TempMsi = Join-Path $env:TEMP ("node-lts-" + [Guid]::NewGuid().ToString("N") + ".msi")
    try {
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        $Index = Invoke-RestMethod -Uri "https://nodejs.org/dist/index.json" -TimeoutSec 60
        $Release = $Index | Where-Object { $_.lts } | Select-Object -First 1
        if (-not $Release) { throw "Could not identify the current Node.js LTS release." }
        $Version = $Release.version
        $MsiUrl = "https://nodejs.org/dist/$Version/node-$Version-$NodeArch.msi"
        Invoke-WebRequest -Uri $MsiUrl -OutFile $TempMsi -UseBasicParsing -TimeoutSec 180
        if (-not (Test-Path $TempMsi) -or (Get-Item $TempMsi).Length -lt 10000000) { throw "Node.js installer download was incomplete." }
        $MsiArgs = "/i `"$TempMsi`" /qn /norestart"
        $Process = Start-Process -FilePath "msiexec.exe" -ArgumentList $MsiArgs -Wait -PassThru
        if ($Process.ExitCode -notin @(0,3010)) { throw "Node.js MSI installation failed with exit code $($Process.ExitCode)." }
        Refresh-ProcessPath
        $NodeDir = Join-Path $env:ProgramFiles "nodejs"
        if (Test-Path $NodeDir) { $env:Path = "$NodeDir;$env:Path" }
        if (-not ((Test-Command "node") -and (Test-Command "npm"))) { throw "Node.js installed but node/npm are not available in PATH. Sign out and back in, then rerun." }
        Write-Host "Node.js LTS $Version installed successfully." -ForegroundColor Green
    } finally {
        if (Test-Path $TempMsi) { Remove-Item $TempMsi -Force -ErrorAction SilentlyContinue }
    }
}
function Invoke-WithRetry {
    param([string]$Label,[scriptblock]$Action,[int]$Attempts=3)
    for ($Attempt=1; $Attempt -le $Attempts; $Attempt++) {
        Write-Host "$Label (attempt $Attempt/$Attempts)..." -ForegroundColor Cyan
        try {
            & $Action
            if ($LASTEXITCODE -eq 0) { return }
            throw "$Label exited with code $LASTEXITCODE"
        } catch {
            if ($Attempt -ge $Attempts) { throw "$Label failed after $Attempts attempts. Last error: $($_.Exception.Message)" }
            $Delay = [Math]::Min(15 * $Attempt,45)
            Write-Warning "$Label failed. Retrying in $Delay seconds. $($_.Exception.Message)"
            Start-Sleep -Seconds $Delay
        }
    }
}
Write-Host "TAKNA AI - Fresh Windows Setup" -ForegroundColor Cyan
$pythonReady = $false
if (Test-Command "py") { & py -3.11 --version *> $null; $pythonReady = ($LASTEXITCODE -eq 0) }
$nodeReady = (Test-Command "node") -and (Test-Command "npm")
if (-not $pythonReady -or -not $nodeReady) {
    if (-not (Test-Command "winget")) { throw "Install Python 3.11 and Node.js LTS manually, then rerun this setup file." }
    if (-not $pythonReady) {
        winget install --id Python.Python.3.11 -e --scope user --accept-package-agreements --accept-source-agreements
        if ($LASTEXITCODE -ne 0) { throw "Python installation failed." }
        Refresh-ProcessPath
    }
    if (-not $nodeReady) { Install-NodeLts }
    Refresh-ProcessPath
    $pythonReady = $false
    if (Test-Command "py") { & py -3.11 --version *> $null; $pythonReady = ($LASTEXITCODE -eq 0) }
    $nodeReady = (Test-Command "node") -and (Test-Command "npm")
    if (-not $pythonReady -or -not $nodeReady) {
        throw "Python 3.11 or Node.js LTS is not available yet. Check the installer output; no restart should be needed unless Windows requested sign-out."
    }
    Write-Host "Prerequisites are ready. Continuing setup without restarting..." -ForegroundColor Green
}
py -3.11 --version
node --version
npm --version
if (-not (Test-Path (Join-Path $Root ".venv\Scripts\python.exe"))) {
    py -3.11 -m venv .venv
    if ($LASTEXITCODE -ne 0) { throw "Could not create Python virtual environment." }
}
$VenvPython = Join-Path $Root ".venv\Scripts\python.exe"
Invoke-WithRetry "Upgrade pip" { & $VenvPython -m pip install --upgrade pip }
Invoke-WithRetry "Install Python requirements" { & $VenvPython -m pip install -r requirements.txt }
Push-Location (Join-Path $Root "web")
try {
    Invoke-WithRetry "Install frontend packages" { npm install }
    Invoke-WithRetry "Build production frontend" { npm run build }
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

    Write-Host "Optional: enter an OpenRouter API key if you already have one. Press Enter to skip." -ForegroundColor Cyan
    $ApiSecure = Read-Host "OpenRouter API key (optional)" -AsSecureString
    $ApiKey = ""
    if ($ApiSecure.Length -gt 0) {
        $ApiBstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($ApiSecure)
        try { $ApiKey = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($ApiBstr) } finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ApiBstr) }
    }
    $EscapedApiKey = $ApiKey.Replace('\','\\').Replace('"','\"')
    $ApiKey = $null

    $SecretBytes = New-Object byte[] 48
    $Rng = New-Object Security.Cryptography.RNGCryptoServiceProvider
    try { $Rng.GetBytes($SecretBytes) } finally { $Rng.Dispose() }
    $Secret = [Convert]::ToBase64String($SecretBytes).TrimEnd([char]61)
    $Secret = $Secret.Replace([string][char]43, [string][char]45)
    $Secret = $Secret.Replace([string][char]47, [string][char]95)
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
OPENROUTER_API_KEY="$EscapedApiKey"
TAKNA_DATA_DIR=
"@
    $Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($EnvPath,$EnvContent,$Utf8NoBom)
    $EscapedPassword = $null
    $EscapedApiKey = $null
    $Secret = $null
    Write-Host "Private .env created. Do not upload it." -ForegroundColor Green
} else { Write-Host "Existing .env found. Preserving existing credentials and settings." -ForegroundColor Yellow }

# Add missing OmniRoute defaults without overwriting any existing local setting.
$EnvLines = @(Get-Content -LiteralPath $EnvPath -ErrorAction Stop)
$Defaults = [ordered]@{
    "OPENROUTER_BASE_URL" = "http://127.0.0.1:20128/v1"
    "OPENROUTER_API_KEY" = ""
    "OPENROUTER_MODEL" = "auto"
}
foreach ($Key in $Defaults.Keys) {
    $Existing = $EnvLines | Where-Object { $_ -match ("^" + [regex]::Escape($Key) + "=") } | Select-Object -First 1
    if (-not $Existing) {
        Add-Content -LiteralPath $EnvPath -Value ($Key + "=" + $Defaults[$Key]) -Encoding UTF8
        $EnvLines += ($Key + "=" + $Defaults[$Key])
        Write-Host ("Added missing setting: " + $Key) -ForegroundColor Green
    }
}
$KeyLine = $EnvLines | Where-Object { $_ -match '^OPENROUTER_API_KEY=' } | Select-Object -Last 1
if ($KeyLine -match '^OPENROUTER_API_KEY=["'']?["'']?
Write-Host "Start server: .\scripts\start.ps1"
Write-Host "Open: http://127.0.0.1:8000"
Write-Host "Use the LAN URL printed by start.ps1 on your phone."
Write-Host "Do not create router port-forwarding for port 8000."
if ($StartServer) { & (Join-Path $Root "scripts\start.ps1") }
) {
    Write-Host "OmniRoute local gateway key is not set. You can enter it now or skip and configure .env later." -ForegroundColor Cyan
    $GatewaySecure = Read-Host "OmniRoute API key (optional)" -AsSecureString
    if ($GatewaySecure.Length -gt 0) {
        $GatewayBstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($GatewaySecure)
        try { $GatewayKey = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($GatewayBstr) } finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($GatewayBstr) }
        $EscapedGatewayKey = $GatewayKey.Replace('\\','\\\\').Replace('"','\\"')
        $UpdatedLines = @(Get-Content -LiteralPath $EnvPath) | ForEach-Object {
            if ($_ -match '^OPENROUTER_API_KEY=') { 'OPENROUTER_API_KEY="' + $EscapedGatewayKey + '"' } else { $_ }
        }
        $Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
        [System.IO.File]::WriteAllLines($EnvPath, [string[]]$UpdatedLines, $Utf8NoBom)
        $GatewayKey = $null
        $EscapedGatewayKey = $null
        Write-Host "OmniRoute key saved locally in .env." -ForegroundColor Green
    }
}
Write-Host "OmniRoute endpoint: http://127.0.0.1:20128/v1 (change OPENROUTER_BASE_URL if your gateway uses another port)." -ForegroundColor Cyan
Write-Host "Free upstream models still require an active provider/model connection in OmniRoute." -ForegroundColor Yellow
Write-Host "Setup and production frontend build completed." -ForegroundColor Green
Write-Host "Start server: .\scripts\start.ps1"
Write-Host "Open: http://127.0.0.1:8000"
Write-Host "Use the LAN URL printed by start.ps1 on your phone."
Write-Host "Do not create router port-forwarding for port 8000."
if ($StartServer) { & (Join-Path $Root "scripts\start.ps1") }
