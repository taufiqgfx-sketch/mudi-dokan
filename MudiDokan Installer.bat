<# : batch
@echo off
title Mudi Dokan Simulator - Installer
powershell -NoProfile -ExecutionPolicy Bypass -Command "iex ((Get-Content -LiteralPath '%~f0' -Raw))"
pause
exit /b
#>
# ---------- PowerShell ----------
$ErrorActionPreference = "Stop"
$Repo = "__REPO__"
$Dir  = Join-Path $env:LOCALAPPDATA "MudiDokan"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
Write-Host "=== Mudi Dokan Simulator install hocche ===" -ForegroundColor Green
New-Item -ItemType Directory -Force -Path $Dir | Out-Null
$L = Join-Path $Dir "launcher.ps1"
Invoke-WebRequest -Uri "https://raw.githubusercontent.com/$Repo/main/launcher.ps1" -OutFile $L -Headers @{ "User-Agent" = "MudiDokanInstaller" } -UseBasicParsing
# Desktop ar Start Menu shortcut
$ws = New-Object -ComObject WScript.Shell
$targets = @([Environment]::GetFolderPath("Desktop"), (Join-Path ([Environment]::GetFolderPath("Programs")) ""))
foreach ($t in $targets) {
    $s = $ws.CreateShortcut((Join-Path $t "Mudi Dokan.lnk"))
    $s.TargetPath = "powershell.exe"
    $s.Arguments = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Minimized -File `"$L`""
    $s.WorkingDirectory = $Dir
    $s.Description = "Mudi Dokan Simulator (auto-update)"
    $s.Save()
}
Write-Host "Shortcut banano holo: Desktop e 'Mudi Dokan'" -ForegroundColor Green
Write-Host "Prothom bar game ar Godot namano hocche, ektu somoy lagbe..."
& powershell -NoProfile -ExecutionPolicy Bypass -File $L
Write-Host ""
Write-Host "Install shesh! Ekhon theke Desktop er 'Mudi Dokan' icon e double-click korlei khela, update nijei hobe." -ForegroundColor Green
