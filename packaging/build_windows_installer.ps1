# Genera el instalador de Windows (setup.exe) desde la carpeta desplegada.
#
# Uso normal, en Windows 11:
#   powershell -ExecutionPolicy Bypass -File packaging\build_windows_installer.ps1
#
# Requiere NSIS. Si no está instalado:
#   winget install -e --id NSIS.NSIS
#
# Para firmar el instalador y todos los .exe/.dll del programa (necesario para
# enviar un instalador MSI/EXE a la Microsoft Store):
#   powershell -ExecutionPolicy Bypass -File packaging\build_windows_installer.ps1 `
#       -SignPfx C:\ruta\certificado.pfx -SignPassword "contraseña"

[CmdletBinding()]
param(
    [string]$Version,
    [string]$SourceDir,
    [string]$OutputDir,
    [string]$Makensis,
    [string]$SignPfx,
    [string]$SignPassword,
    [string]$TimestampUrl = "http://timestamp.digicert.com",
    [string]$SignTool,
    [switch]$SkipPayloadSigning
)

$ErrorActionPreference = "Stop"

$Root = Split-Path -Parent $PSScriptRoot

function Write-Step([string]$Text) {
    Write-Host "==> $Text" -ForegroundColor Cyan
}

function Find-Executable([string]$Name, [string[]]$Candidates) {
    $command = Get-Command $Name -ErrorAction SilentlyContinue
    if ($command) {
        return $command.Source
    }
    foreach ($candidate in $Candidates) {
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

if (-not $SourceDir) {
    $SourceDir = Join-Path $Root "dist\Gestor_de_archivos-$Version-win64"
}
if (-not $OutputDir) {
    $OutputDir = Join-Path $Root "dist"
}

if (-not (Test-Path -LiteralPath (Join-Path $SourceDir "appGestor_de_archivos.exe"))) {
    throw "No existe la carpeta desplegada: $SourceDir`nCompila y despliega primero la versión de Windows (windeployqt)."
}

if (-not $Makensis) {
    $Makensis = Find-Executable "makensis.exe" @(
        "$env:ProgramFiles\NSIS\makensis.exe",
        "${env:ProgramFiles(x86)}\NSIS\makensis.exe"
    )
}
if (-not $Makensis) {
    throw "No se encontró NSIS (makensis.exe). Instálalo con:`n  winget install -e --id NSIS.NSIS"
}

$SetupPath = Join-Path $OutputDir "Gestor_de_archivos-$Version-win64-setup.exe"
$NsiPath = Join-Path $Root "installer\gestor-de-archivos.nsi"

function Invoke-SignFile([string]$FilePath) {
    if (-not $SignPfx) {
        return
    }
    if (-not $script:SigntoolPath) {
        throw "No se encontró signtool.exe. Instala el Windows SDK o pásalo con -SignTool."
    }
    Write-Host "    Firmando $(Split-Path -Leaf $FilePath)"
    & $script:SigntoolPath sign /fd SHA256 /f $SignPfx /p $SignPassword /tr $TimestampUrl /td SHA256 $FilePath | Out-Null
    if ($LASTEXITCODE -ne 0) {
        throw "signtool falló al firmar: $FilePath"
    }
}

if ($SignPfx) {
    if (-not (Test-Path -LiteralPath $SignPfx)) {
        throw "No existe el certificado: $SignPfx"
    }
    if (-not $SignTool) {
        $SignTool = Find-Executable "signtool.exe" @(
            "$env:ProgramFiles(x86)\Windows Kits\10\bin\10.0.22621.0\x64\signtool.exe",
            "$env:ProgramFiles(x86)\Windows Kits\10\bin\10.0.26100.0\x64\signtool.exe"
        )
        if (-not $SignTool) {
            $kits = Get-ChildItem "${env:ProgramFiles(x86)}\Windows Kits\10\bin" -Directory -ErrorAction SilentlyContinue |
                Sort-Object Name -Descending
            foreach ($kit in $kits) {
                $candidate = Join-Path $kit.FullName "x64\signtool.exe"
                if (Test-Path -LiteralPath $candidate) {
                    $SignTool = $candidate
                    break
                }
            }
        }
    }
    $script:SigntoolPath = $SignTool

    if (-not $SkipPayloadSigning) {
        Write-Step "Firmando los ejecutables y bibliotecas del programa"
        Get-ChildItem -LiteralPath $SourceDir -Recurse -File |
            Where-Object { $_.Extension -in @(".exe", ".dll") } |
            ForEach-Object { Invoke-SignFile $_.FullName }
    }
}

Write-Step "Generando el instalador para la versión $Version"
& $Makensis /V2 `
    "/DAPP_VERSION=$Version" `
    "/DSOURCE_DIR=$SourceDir" `
    $NsiPath
if ($LASTEXITCODE -ne 0) {
    throw "NSIS falló al generar el instalador."
}

if (-not (Test-Path -LiteralPath $SetupPath)) {
    throw "No se generó el instalador esperado: $SetupPath"
}

if ($SignPfx) {
    Write-Step "Firmando el instalador"
    Invoke-SignFile $SetupPath
}

Write-Step "Instalador creado"
Get-Item -LiteralPath $SetupPath | Format-List FullName, Length, LastWriteTime
