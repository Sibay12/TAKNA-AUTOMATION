$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"
$Project = Join-Path $env:USERPROFILE "TAKNA-AUTOMATION"
$TempRoot = Join-Path $env:TEMP ("TAKNA-BOOTSTRAP-" + [Guid]::NewGuid().ToString("N"))
$ZipPath = Join-Path $TempRoot "source.zip"
$ExtractPath = Join-Path $TempRoot "source"
New-Item -ItemType Directory -Path $TempRoot -Force | Out-Null

function Invoke-DownloadRetry {
    param([string]$Url,[string]$OutFile,[int]$Attempts=3)
    for ($i=1; $i -le $Attempts; $i++) {
        try {
            Write-Host "Downloading project (attempt $i/$Attempts)..." -ForegroundColor Cyan
            Invoke-WebRequest -Uri $Url -OutFile $OutFile -UseBasicParsing -TimeoutSec 180
            if ((Test-Path $OutFile) -and (Get-Item $OutFile).Length -gt 10000) { return }
            throw "Downloaded archive is missing or unexpectedly small."
        } catch {
            if ($i -eq $Attempts) { throw "GitHub download failed after $Attempts attempts: $($_.Exception.Message)" }
            Start-Sleep -Seconds (10 * $i)
        }
    }
}

try {
    Write-Host "TAKNA AI - Automatic Windows Bootstrap" -ForegroundColor Cyan
    Invoke-DownloadRetry "https://codeload.github.com/Sibay12/TAKNA-AUTOMATION/zip/refs/heads/main" $ZipPath
    Expand-Archive -Path $ZipPath -DestinationPath $ExtractPath -Force
    $Source = Get-ChildItem $ExtractPath -Directory | Select-Object -First 1
    if (-not $Source -or -not (Test-Path (Join-Path $Source.FullName "SETUP-TAKNA-WINDOWS.ps1"))) {
        throw "GitHub archive did not contain the expected TAKNA setup file."
    }
    New-Item -ItemType Directory -Path $Project -Force | Out-Null

    # Preserve local credentials, user data and WhatsApp linked-device session while refreshing source.
    $PreserveRoot = Join-Path $TempRoot "preserved-local"
    New-Item -ItemType Directory -Path $PreserveRoot -Force | Out-Null
    foreach ($Relative in @(".env", "data", "whatsapp-web\.session")) {
        $LocalPath = Join-Path $Project $Relative
        if (Test-Path -LiteralPath $LocalPath) {
            $SavedPath = Join-Path $PreserveRoot $Relative
            $SavedParent = Split-Path -Parent $SavedPath
            if ($SavedParent) { New-Item -ItemType Directory -Path $SavedParent -Force | Out-Null }
            Copy-Item -LiteralPath $LocalPath -Destination $SavedPath -Recurse -Force
        }
    }

    Get-ChildItem -LiteralPath $Source.FullName -Force | ForEach-Object {
        Copy-Item -LiteralPath $_.FullName -Destination $Project -Recurse -Force
    }
    foreach ($Relative in @(".env", "data", "whatsapp-web\.session")) {
        $SavedPath = Join-Path $PreserveRoot $Relative
        if (Test-Path -LiteralPath $SavedPath) {
            $LocalPath = Join-Path $Project $Relative
            $LocalParent = Split-Path -Parent $LocalPath
            if ($LocalParent) { New-Item -ItemType Directory -Path $LocalParent -Force | Out-Null }
            Copy-Item -LiteralPath $SavedPath -Destination $LocalPath -Recurse -Force
        }
    }
    Write-Host "Project source refreshed; .env, data and WhatsApp session preserved: $Project" -ForegroundColor Green

    $Setup = Join-Path $Project "SETUP-TAKNA-WINDOWS.ps1"
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $Setup
    if ($LASTEXITCODE -ne 0) { throw "The project setup script reported a failure." }

    # Refresh PATH after winget package installation.
    $env:Path = [Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [Environment]::GetEnvironmentVariable("Path","User")
    $PythonOK = $false
    if (Get-Command py -ErrorAction SilentlyContinue) { & py -3.11 --version *> $null; $PythonOK = ($LASTEXITCODE -eq 0) }
    $NodeOK = [bool](Get-Command node -ErrorAction SilentlyContinue) -and [bool](Get-Command npm -ErrorAction SilentlyContinue)

    if (-not $PythonOK -or -not $NodeOK) {
        throw "Prerequisite installer ran but Python 3.11 or Node.js is not yet available in PATH. Restart Windows, then paste the same bootstrap command again."
    }

    # If prerequisites were installed in the first pass, complete setup now.
    if (-not (Test-Path (Join-Path $Project "web\dist\index.html")) -or -not (Test-Path (Join-Path $Project ".venv\Scripts\python.exe"))) {
        & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $Setup
        if ($LASTEXITCODE -ne 0) { throw "Setup retry failed. Review the last error above and rerun the same bootstrap command." }
    }

    $FirewallScript = Join-Path $Project "scripts\allow-lan-firewall.ps1"
    if (Test-Path $FirewallScript) {
        try {
            Write-Host "Configuring Windows Firewall for trusted Private LAN (TCP 8000)..." -ForegroundColor Cyan
            & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $FirewallScript
            if ($LASTEXITCODE -ne 0) { Write-Warning "Firewall rule was not applied. You can rerun scripts\\allow-lan-firewall.ps1 as Administrator." }
        } catch { Write-Warning "Could not configure LAN firewall: $($_.Exception.Message)" }
    }

    Write-Host "Starting TAKNA AI local server..." -ForegroundColor Green
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $Project "scripts\start.ps1")
}
catch {
    Write-Host ""
    Write-Host "TAKNA setup stopped: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "Fix the indicated prerequisite/network issue, then paste the same bootstrap command again." -ForegroundColor Yellow
    exit 1
}
finally {
    if (Test-Path $TempRoot) { Remove-Item $TempRoot -Recurse -Force -ErrorAction SilentlyContinue }
}
