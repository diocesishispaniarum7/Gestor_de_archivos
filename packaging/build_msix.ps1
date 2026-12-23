# Genera un paquete MSIX para la Microsoft Store a partir de la carpeta
# desplegada en dist/.
#
# Uso:
#   powershell -ExecutionPolicy Bypass -File packaging\build_msix.ps1 `
#       -Publisher "CN=xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx" `
#       -IdentityName "12345JuanMiguelMartin.GestordeArchivos"
#
# El valor exacto de Publisher e IdentityName aparece en Partner Center, en
# Identidad de la aplicación. Para la Store no hace falta firmar el MSIX:
# Microsoft lo vuelve a firmar durante la certificación.
#
# Requiere MakeAppx.exe, incluido en el Windows SDK:
#   https://developer.microsoft.com/windows/downloads/windows-sdk/
#
# Para probar el MSIX en tu equipo antes de subirlo, puedes firmarlo con un
# certificado de prueba:
#   -SignPfx C:\ruta\prueba.pfx -SignPassword "contraseña"

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$Publisher,

    [string]$IdentityName = "JuanMiguelMartin.GestordeArchivos",
    [string]$Version,
    [string]$SourceDir,
    [string]$OutputDir,
    [string]$MakeAppx,
    [string]$SignPfx,
    [string]$SignPassword,
    [string]$TimestampUrl = "http://timestamp.digicert.com",
    [string]$SignTool
)

$ErrorActionPreference = "Stop"

$Root = Split-Path -Parent $PSScriptRoot

function Write-Step([string]$Text) {
    Write-Host "==> $Text" -ForegroundColor Cyan
}

function Find-WindowsKitTool([string]$Name) {
    $command = Get-Command $Name -ErrorAction SilentlyContinue
    if ($command) {
        return $command.Source
    }

    $binRoot = "${env:ProgramFiles(x86)}\Windows Kits\10\bin"
    if (-not (Test-Path -LiteralPath $binRoot)) {
        return $null
    }

    $kits = Get-ChildItem -LiteralPath $binRoot -Directory -ErrorAction SilentlyContinue |
        Sort-Object Name -Descending
    foreach ($kit in $kits) {
        $candidate = Join-Path $kit.FullName "x64\$Name"
        if (Test-Path -LiteralPath $candidate) {
            return $candidate
        }
    }
    return $null
}

if (-not $Version) {
    $cmake = Get-Content -LiteralPath (Join-Path $Root "CMakeLists.txt") -Raw
    $match = [regex]::Match($cmake, 'project\([^\)]*\sVERSION\s+([0-9]+(?:\.[0-9]+){1,3})')
    if (-not $match.Success) {
        throw "No se pudo leer la versión de CMakeLists.txt."
    }
    $Version = $match.Groups[1].Value
}

# MSIX exige cuatro componentes: 1.0.0 -> 1.0.0.0
$AppVersion = $Version
$parts = $Version.Split(".")
if ($parts.Count -eq 3) {
    $Version = "$Version.0"
} elseif ($parts.Count -ne 4) {
    throw "La versión debe tener 3 o 4 componentes numéricos: $Version"
}
if ($Version -notmatch '^\d+\.\d+\.\d+\.\d+$') {
    throw "La versión no es válida para MSIX: $Version"
}

if (-not $SourceDir) {
    $SourceDir = Join-Path $Root "dist\Gestor_de_archivos-$AppVersion-win64"
}
if (-not (Test-Path -LiteralPath (Join-Path $SourceDir "appGestor_de_archivos.exe"))) {
    throw "No existe la carpeta desplegada: $SourceDir"
}

if (-not $OutputDir) {
    $OutputDir = Join-Path $Root "dist"
}
if (-not (Test-Path -LiteralPath $OutputDir)) {
    New-Item -ItemType Directory -Path $OutputDir | Out-Null
}

if (-not $MakeAppx) {
    $MakeAppx = Find-WindowsKitTool "makeappx.exe"
}
if (-not $MakeAppx) {
    throw "No se encontró MakeAppx.exe. Instala el Windows SDK:`n  https://developer.microsoft.com/windows/downloads/windows-sdk/"
}

$Staging = Join-Path $Root "build\msix\staging"
if (Test-Path -LiteralPath $Staging) {
    Remove-Item -LiteralPath $Staging -Recurse -Force
}
New-Item -ItemType Directory -Path $Staging -Force | Out-Null

Write-Step "Copiando la aplicación a la carpeta del paquete"
Copy-Item -Path (Join-Path $SourceDir "*") -Destination $Staging -Recurse -Force
foreach ($name in @("uninstall.exe", "LEEME.txt", "portable.txt")) {
    $path = Join-Path $Staging $name
    if (Test-Path -LiteralPath $path) {
        Remove-Item -LiteralPath $path -Force
    }
}
$datos = Join-Path $Staging "datos"
if (Test-Path -LiteralPath $datos) {
    Remove-Item -LiteralPath $datos -Recurse -Force
}

$assetsDestination = Join-Path $Staging "Assets"
New-Item -ItemType Directory -Path $assetsDestination -Force | Out-Null
Copy-Item -Path (Join-Path $Root "store\Assets\*") `
          -Destination $assetsDestination -Force

Write-Step "Generando AppxManifest.xml"
$template = Get-Content -LiteralPath (Join-Path $Root "store\AppxManifest.xml.in") -Raw -Encoding UTF8
$manifest = $template.Replace("@IDENTITY_NAME@", [System.Security.SecurityElement]::Escape($IdentityName))
$manifest = $manifest.Replace("@PUBLISHER@", [System.Security.SecurityElement]::Escape($Publisher))
$manifest = $manifest.Replace("@VERSION@", $Version)

# Se escribe UTF-8 sin BOM, que es lo que espera MakeAppx.
$manifestPath = Join-Path $Staging "AppxManifest.xml"
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($manifestPath, $manifest, $utf8NoBom)

$Output = Join-Path $OutputDir "Gestor_de_archivos-$AppVersion-x64.msix"

Write-Step "Empaquetando MSIX"
& $MakeAppx pack /d $Staging /p $Output /o
if ($LASTEXITCODE -ne 0) {
    throw "MakeAppx falló al crear el paquete."
}

if ($SignPfx) {
    if (-not (Test-Path -LiteralPath $SignPfx)) {
        throw "No existe el certificado: $SignPfx"
    }
    if (-not $SignTool) {
        $SignTool = Find-WindowsKitTool "signtool.exe"
    }
    if (-not $SignTool) {
        throw "No se encontró signtool.exe. Instala el Windows SDK o pásalo con -SignTool."
    }
    Write-Step "Firmando el MSIX de prueba"
    & $SignTool sign /fd SHA256 /f $SignPfx /p $SignPassword /tr $TimestampUrl /td SHA256 $Output
    if ($LASTEXITCODE -ne 0) {
        throw "signtool falló al firmar el MSIX."
    }
}

Write-Step "Paquete MSIX creado"
Get-Item -LiteralPath $Output | Format-List FullName, Length, LastWriteTime
