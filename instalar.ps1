param(
    [switch]$AutoYes
)

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

function Show-ConfirmDialog {
    param([string]$Message, [string]$Title)
    try {
        Add-Type -AssemblyName System.Windows.Forms -ErrorAction Stop
        $owner = New-Object System.Windows.Forms.Form -Property @{ TopMost = $true }
        try {
            $result = [System.Windows.Forms.MessageBox]::Show(
                $owner,
                $Message,
                $Title,
                [System.Windows.Forms.MessageBoxButtons]::YesNo,
                [System.Windows.Forms.MessageBoxIcon]::Question
            )
            return ($result -eq [System.Windows.Forms.DialogResult]::Yes)
        } finally {
            $owner.Dispose()
        }
    } catch {
        $ans = Read-Host "$Message [S/N]"
        return ($ans -match '^(s|si|sí|y|yes)$')
    }
}

function Show-InfoDialog {
    param([string]$Message, [string]$Title)
    Write-Host "`n$Message" -ForegroundColor Green
    try {
        Add-Type -AssemblyName System.Windows.Forms -ErrorAction Stop
        $owner = New-Object System.Windows.Forms.Form -Property @{ TopMost = $true }
        try {
            [System.Windows.Forms.MessageBox]::Show(
                $owner,
                $Message,
                $Title,
                [System.Windows.Forms.MessageBoxButtons]::OK,
                [System.Windows.Forms.MessageBoxIcon]::Information
            ) | Out-Null
        } finally {
            $owner.Dispose()
        }
    } catch { }
}

function Show-ErrorDialog {
    param([string]$Message, [string]$Title)
    Write-Host "`nERROR: $Message" -ForegroundColor Red
    try {
        Add-Type -AssemblyName System.Windows.Forms -ErrorAction Stop
        $owner = New-Object System.Windows.Forms.Form -Property @{ TopMost = $true }
        try {
            [System.Windows.Forms.MessageBox]::Show(
                $owner,
                $Message,
                $Title,
                [System.Windows.Forms.MessageBoxButtons]::OK,
                [System.Windows.Forms.MessageBoxIcon]::Error
            ) | Out-Null
        } finally {
            $owner.Dispose()
        }
    } catch { }
}

function Select-RomFileDialog {
    Add-Type -AssemblyName System.Windows.Forms -ErrorAction Stop
    $owner = New-Object System.Windows.Forms.Form -Property @{ TopMost = $true }
    try {
        $dlg = New-Object System.Windows.Forms.OpenFileDialog
        $dlg.Title = "Selecciona tu archivo ROM de Super Mario 64 (.z64)"
        $dlg.Filter = "ROM de Nintendo 64 (*.z64)|*.z64|Todos los archivos (*.*)|*.*"
        $dlg.InitialDirectory = Join-Path $env:USERPROFILE "Downloads"
        $dlg.ShowHelp = $true
        if ($dlg.ShowDialog($owner) -eq [System.Windows.Forms.DialogResult]::OK) {
            return $dlg.FileName
        }
        return $null
    } finally {
        $owner.Dispose()
    }
}

Write-Host "============================================================" -ForegroundColor Cyan
Write-Host " Instalador Automático: Super Mario 64 Coop Deluxe (Online)" -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan

if (-not $AutoYes) {
    $confirmed = Show-ConfirmDialog `
        -Title "Instalador SM64 Coop Deluxe" `
        -Message "¿Deseas instalar Super Mario 64 Coop Deluxe (port de PC + mod online), buscar tu archivo ROM (.z64) ya descargado y abrir el juego?"
    if (-not $confirmed) {
        Write-Host "Instalación cancelada por el usuario." -ForegroundColor Yellow
        exit 0
    }
}

# 1. Cerrar sm64coopdx si está abierto
$proc = Get-Process -Name "sm64coopdx" -ErrorAction SilentlyContinue
if ($proc) {
    Write-Host "[1/4] Cerrando sm64coopdx..." -ForegroundColor Yellow
    $proc | Stop-Process -Force
    Start-Sleep -Seconds 1
} else {
    Write-Host "[1/4] Verificando procesos... OK" -ForegroundColor Gray
}

# 2. Descargar e instalar sm64coopdx (port + mod online) desde GitHub
$installDir = Join-Path $env:USERPROFILE "sm64coopdx"
$exePath = Join-Path $installDir "sm64coopdx.exe"

if (Test-Path $exePath) {
    Write-Host "[2/4] sm64coopdx ya está instalado en: $installDir" -ForegroundColor Green
} else {
    Write-Host "[2/4] Descargando sm64coopdx_Windows.zip (port + mod online) desde GitHub..." -ForegroundColor Cyan
    if (-not (Test-Path $installDir)) {
        New-Item -ItemType Directory -Path $installDir -Force | Out-Null
    }
    $zipPath = Join-Path $env:TEMP "sm64coopdx_Windows.zip"
    $downloadUrl = "https://github.com/coop-deluxe/sm64coopdx/releases/latest/download/sm64coopdx_Windows.zip"
    Invoke-WebRequest -Uri $downloadUrl -OutFile $zipPath -UseBasicParsing -TimeoutSec 180

    Write-Host "  -> Extrayendo archivos en $installDir..." -ForegroundColor Cyan
    Expand-Archive -Path $zipPath -DestinationPath $installDir -Force
    Remove-Item $zipPath -Force -ErrorAction SilentlyContinue

    if (-not (Test-Path $exePath)) {
        Show-ErrorDialog -Title "Error de instalación" -Message "No se encontró sm64coopdx.exe después de extraer el archivo."
        exit 1
    }
    Write-Host "  -> [OK] sm64coopdx instalado correctamente." -ForegroundColor Green
}

# 3. Buscar el archivo ROM (.z64) ya descargado y copiarlo como baserom.us.z64
Write-Host "[3/4] Buscando tu archivo ROM (.z64)..." -ForegroundColor Cyan
$targetRom = Join-Path $installDir "baserom.us.z64"
$romFound = $null

if (Test-Path $targetRom) {
    $romFound = $targetRom
    Write-Host "  -> [OK] baserom.us.z64 ya existe en $installDir" -ForegroundColor Green
} else {
    $scriptDir = if ($PSScriptRoot) { $PSScriptRoot } elseif ($MyInvocation.MyCommand.Path) { Split-Path -Parent $MyInvocation.MyCommand.Path } else { "" }
    $desktopDir = [Environment]::GetFolderPath("Desktop")
    $docsDir = [Environment]::GetFolderPath("MyDocuments")
    $searchDirs = @(
        (Get-Location).Path,
        $scriptDir,
        (Join-Path $env:USERPROFILE "Downloads"),
        (Join-Path $env:USERPROFILE "Downloads\roms"),
        $desktopDir,
        (Join-Path $desktopDir "roms"),
        $docsDir,
        (Join-Path $docsDir "roms"),
        (Join-Path $env:USERPROFILE "Desktop"),
        (Join-Path $env:USERPROFILE "Desktop\roms"),
        (Join-Path $env:USERPROFILE "Documents"),
        (Join-Path $env:USERPROFILE "Documents\roms"),
        (Join-Path $env:USERPROFILE "roms")
    ) | Where-Object { $_ -and (Test-Path $_) } | Select-Object -Unique

    $preferredNames = @("Super Mario 64 (USA).z64", "baserom.us.z64")

    foreach ($dir in $searchDirs) {
        foreach ($name in $preferredNames) {
            $candidate = Join-Path $dir $name
            if (Test-Path $candidate) {
                $romFound = $candidate
                break
            }
        }
        if ($romFound) { break }
    }

    if (-not $romFound) {
        foreach ($dir in $searchDirs) {
            $z64 = Get-ChildItem -Path $dir -Filter "*.z64" -File -ErrorAction SilentlyContinue |
                Where-Object { $_.Length -ge 8000000 -and $_.Length -le 9000000 } |
                Sort-Object { if ($_.Name -match "Mario") { 0 } else { 1 } } |
                Select-Object -First 1
            if ($z64) {
                $romFound = $z64.FullName
                break
            }
        }
    }

    if (-not $romFound) {
        Write-Host "  -> No se encontró automáticamente en Descargas/Escritorio. Abriendo selector de archivo..." -ForegroundColor Yellow
        $romFound = Select-RomFileDialog
    }

    if (-not $romFound -or -not (Test-Path $romFound)) {
        Show-ErrorDialog -Title "ROM no encontrada" -Message "No se seleccionó ningún archivo ROM (.z64). Coloca tu ROM en Descargas o Descargas\roms y vuelve a ejecutar el instalador."
        exit 1
    }

    Copy-Item -Path $romFound -Destination $targetRom -Force
    Write-Host "  -> [OK] ROM copiada desde: $romFound" -ForegroundColor Green
}

# 4. Lanzar el juego completamente independiente de la consola
Write-Host "[4/4] Iniciando Super Mario 64 Coop Deluxe..." -ForegroundColor Cyan
Start-Process -FilePath "cmd.exe" -ArgumentList "/c start `"`" /D `"$installDir`" `"$exePath`"" -WindowStyle Hidden

Show-InfoDialog `
    -Title "Listo para jugar" `
    -Message "¡Todo instalado y configurado!`n`n- Juego: $exePath`n- ROM: $targetRom`n`nPara jugar con tus amigos: entra en 'Unirse' (o 'Crear') > 'CoopNet'."
