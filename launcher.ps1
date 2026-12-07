# Mudi Dokan Simulator - launcher + auto-update
# Prottek bar game kholar age GitHub theke notun version thakle nijei namiye ney.
$ErrorActionPreference = "Stop"
$Repo   = "__REPO__"
$Branch = "main"
$Dir    = Join-Path $env:LOCALAPPDATA "MudiDokan"
$Game   = Join-Path $Dir "game"
$Engine = Join-Path $Dir "engine"
$VerF   = Join-Path $Dir "version.txt"
$EngF   = Join-Path $Dir "engine_version.txt"
$Log    = Join-Path $Dir "launcher_log.txt"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$Hdr = @{ "User-Agent" = "MudiDokanLauncher" }
New-Item -ItemType Directory -Force -Path $Dir | Out-Null
function Say($m) { Write-Host $m; Add-Content -Path $Log -Value ("[" + (Get-Date -Format s) + "] " + $m) }

function Get-Engine($ver) {
    Say "Godot $ver namano hocche (prothom bar ~90 MB)..."
    $zip = Join-Path $env:TEMP "godot_$ver.zip"
    $url = "https://github.com/godotengine/godot/releases/download/$ver/Godot_v$ver" + "_win64.exe.zip"
    Invoke-WebRequest -Uri $url -OutFile $zip -Headers $Hdr -UseBasicParsing
    if (Test-Path $Engine) { Remove-Item $Engine -Recurse -Force }
    Expand-Archive -Path $zip -DestinationPath $Engine -Force
    Remove-Item $zip -Force
    Set-Content -Path $EngF -Value $ver
}

function Find-Exe($console) {
    $all = Get-ChildItem -Path $Engine -Recurse -Filter "Godot_v*_win64*.exe"
    foreach ($f in $all) {
        $isCon = $f.Name -like "*_console.exe"
        if ($isCon -eq $console) { return $f.FullName }
    }
    return $null
}

$updated = $false
try {
    Say "Notun update khujchi..."
    $c = Invoke-RestMethod -Uri "https://api.github.com/repos/$Repo/commits/$Branch" -Headers $Hdr
    $sha = $c.sha
    $cur = if (Test-Path $VerF) { (Get-Content $VerF -Raw).Trim() } else { "" }
    if ($sha -ne $cur -or -not (Test-Path (Join-Path $Game "project.godot"))) {
        Say "Notun version paowa geche, namano hocche..."
        $zip = Join-Path $env:TEMP "mudidokan_$sha.zip"
        $tmp = Join-Path $env:TEMP "mudidokan_$sha"
        Invoke-WebRequest -Uri "https://codeload.github.com/$Repo/zip/$sha" -OutFile $zip -Headers $Hdr -UseBasicParsing
        if (Test-Path $tmp) { Remove-Item $tmp -Recurse -Force }
        Expand-Archive -Path $zip -DestinationPath $tmp -Force
        $root = Get-ChildItem $tmp | Select-Object -First 1
        $newGame = Join-Path $root.FullName "game"
        # purono file muche notun boshano (.godot cache rekhe)
        if (Test-Path $Game) {
            Get-ChildItem $Game -Force | Where-Object { $_.Name -ne ".godot" } | Remove-Item -Recurse -Force
        } else { New-Item -ItemType Directory -Force -Path $Game | Out-Null }
        Copy-Item -Path (Join-Path $newGame "*") -Destination $Game -Recurse -Force
        $wantEng = (Get-Content (Join-Path $root.FullName "engine.txt") -Raw).Trim()
        $haveEng = if (Test-Path $EngF) { (Get-Content $EngF -Raw).Trim() } else { "" }
        if ($wantEng -ne $haveEng -or -not (Find-Exe $false)) { Get-Engine $wantEng }
        $newL = Join-Path $root.FullName "launcher.ps1"
        if (Test-Path $newL) { Copy-Item $newL (Join-Path $Dir "launcher.ps1") -Force }
        Remove-Item $zip -Force; Remove-Item $tmp -Recurse -Force
        Set-Content -Path $VerF -Value $sha
        $updated = $true
        Say "Update shesh!"
    } else { Say "Game up to date." }
} catch {
    Say ("Update check kora gelo na (internet nai?): " + $_.Exception.Message)
}

if (-not (Find-Exe $false)) {
    if (Test-Path (Join-Path $Game "project.godot")) { Get-Engine "4.7.2-stable" }
    else { Say "Game file nai. Internet chalu kore abar chalan."; Start-Sleep 6; exit 1 }
}
if ($updated -or -not (Test-Path (Join-Path $Game ".godot"))) {
    Say "Game prostut kora hocche (import)..."
    $con = Find-Exe $true
    if ($con) { & $con --headless --path $Game --import *> (Join-Path $Dir "import_log.txt") }
}
Say "Mudi Dokan chalu hocche..."
Start-Process -FilePath (Find-Exe $false) -ArgumentList @("--path", "`"$Game`"")
