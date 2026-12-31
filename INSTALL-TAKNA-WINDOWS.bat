@echo off
setlocal EnableExtensions
title TAKNA AI - Automatic Windows Installer

REM Relaunch this installer with Administrator rights when needed.
fltmc >nul 2>&1
if not "%errorlevel%"=="0" (
  echo Requesting Administrator permission...
  powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
  exit /b
)

echo =====================================================
echo   TAKNA AI - GitHub download and Windows setup
echo =====================================================
echo.
set "BOOTSTRAP=%TEMP%\BOOTSTRAP-TAKNA.ps1"
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; $u='https://raw.githubusercontent.com/Sibay12/TAKNA-AUTOMATION/main/BOOTSTRAP-TAKNA.ps1'; $p=$env:TEMP+'\BOOTSTRAP-TAKNA.ps1'; for($i=1;$i -le 3;$i++){try{Write-Host ('Downloading installer, attempt '+$i+'/3'); Invoke-WebRequest -Uri $u -OutFile $p -UseBasicParsing -TimeoutSec 90; if((Get-Item $p).Length -gt 1000){break}; throw 'Downloaded installer is empty'}catch{if($i -eq 3){throw}; Start-Sleep -Seconds (10*$i)}}; & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $p; exit $LASTEXITCODE"

if errorlevel 1 (
  echo.
  echo Setup did not finish. Read the error above, fix the network or prerequisite issue,
  echo then run this BAT file again. It is safe to rerun; an existing .env is preserved.
) else (
  echo.
  echo Setup completed. The TAKNA AI server should now be running.
)
echo.
pause
