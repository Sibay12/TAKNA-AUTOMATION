[CmdletBinding()]
param(
    [string]$ProjectRoot = (Split-Path -Parent $PSScriptRoot),
    [switch]$CheckOnly
)
$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"
$Repo = "Sibay12/TAKNA-AUTOMATION"
$ManifestUrl = "https://raw.githubusercontent.com/$Repo/main/release-channel.json"
$ArchiveUrl = "https://codeload.github.com/$Repo/zip/refs/heads/main"
$Temp = Join-Path $env:TEMP ("TAKNA-UPDATE-" + [Guid]::NewGuid().ToString("N"))
$Zip = Join-Path $Temp "source.zip"
$Extract = Join-Path $Temp "extract"
$Backup = Join-Path $Temp "preserved-local-data"
New-Item -ItemType Directory -Path $Temp,$Extract,$Backup -Force | Out-Null
function Copy-Preserved([string]$RelativePath) {
    $Source = Join-Path $ProjectRoot $RelativePath
    if (Test-Path -LiteralPath $Source) {
        $Destination = Join-Path $Backup $RelativePath
        $Parent = Split-Path -Parent $Destination
        New-Item -ItemType Directory -Path $Parent -Force | Out-Null
        Copy-Item -LiteralPath $Source -Destination $Destination -Recurse -Force
    }
}
try {
    Write-Host "Checking TAKNA FINAL release on GitHub..." -ForegroundColor Cyan
    $Manifest = Invoke-RestMethod -Uri $ManifestUrl -TimeoutSec 30
    if ($Manifest.status -ne "FINAL" -or $Manifest.update_policy -ne "final-only") {
        Write-Host "No published FINAL update. Current TAKNA AI files will be kept." -ForegroundColor DarkGray
        return
    }
    $LocalManifestPath = Join-Path $ProjectRoot "release-channel.json"
    if (Test-Path $LocalManifestPath) {
        try {
            $LocalManifest = Get-Content $LocalManifestPath -Raw | ConvertFrom-Json
            if ($LocalManifest.version -eq $Manifest.version) {
                Write-Host ("TAKNA AI is already current: " + $Manifest.version) -ForegroundColor Green
                return
            }
        } catch { Write-Warning "Could not read installed version; continuing with update check." }
    }
    Write-Host ("FINAL update available: " + $Manifest.version) -ForegroundColor Green
    if ($CheckOnly) { return }
    Invoke-WebRequest -Uri $ArchiveUrl -OutFile $Zip -UseBasicParsing -TimeoutSec 180
    if (-not (Test-Path $Zip) -or (Get-Item $Zip).Length -lt 10000) { throw "GitHub source archive download was incomplete." }
    Expand-Archive -Path $Zip -DestinationPath $Extract -Force
    $Source = Get-ChildItem $Extract -Directory | Select-Object -First 1
    if (-not $Source -or -not (Test-Path (Join-Path $Source.FullName "SETUP-TAKNA-WINDOWS.ps1"))) { throw "Downloaded source is not a valid TAKNA project." }

    # Keep private settings, customer data and linked-device session outside the update.
    Copy-Preserved ".env"
    Copy-Preserved "data"
    Copy-Preserved "whatsapp-web\.session"

    # Stop only the local TAKNA Python server if this project is running.
    $Listeners = Get-NetTCPConnection -LocalPort 8000 -State Listen -ErrorAction SilentlyContinue
    foreach ($Listener in $Listeners) {
        $Process = Get-CimInstance Win32_Process -Filter ("ProcessId = " + $Listener.OwningProcess) -ErrorAction SilentlyContinue
        if ($Process -and $Process.CommandLine -match "uvicorn app.main:app") {
            Stop-Process -Id $Listener.OwningProcess -Force -ErrorAction SilentlyContinue
        }
    }

    Get-ChildItem -LiteralPath $Source.FullName -Force | ForEach-Object {
        Copy-Item -LiteralPath $_.FullName -Destination $ProjectRoot -Recurse -Force
    }
    foreach ($RelativePath in @(".env","data","whatsapp-web\.session")) {
        $Saved = Join-Path $Backup $RelativePath
        if (Test-Path -LiteralPath $Saved) {
            $Destination = Join-Path $ProjectRoot $RelativePath
            $Parent = Split-Path -Parent $Destination
            if ($Parent) { New-Item -ItemType Directory -Path $Parent -Force | Out-Null }
            Copy-Item -LiteralPath $Saved -Destination $Destination -Recurse -Force
        }
    }

    Write-Host "Installing dependencies and rebuilding TAKNA AI..." -ForegroundColor Cyan
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $ProjectRoot "SETUP-TAKNA-WINDOWS.ps1")
    if ($LASTEXITCODE -ne 0) { throw "Setup/build failed. Local .env and data were preserved; rerun the updater after reviewing the error." }
    Write-Host ("TAKNA FINAL " + $Manifest.version + " installed. Start with scripts\start.ps1.") -ForegroundColor Green
}
catch {
    Write-Error $_
    exit 1
}
finally {
    Remove-Item $Temp -Recurse -Force -ErrorAction SilentlyContinue
}
