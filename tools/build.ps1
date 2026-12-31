# Build a sideloadable PRG with the current Windows Connect IQ SDK.
[CmdletBinding()]
param(
    [string]$Device = 'fenix847mm',
    [string]$Key = $env:CIQ_KEY
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$ciq = Join-Path $env:APPDATA 'Garmin\ConnectIQ'
$sdk = (Get-Content -LiteralPath (Join-Path $ciq 'current-sdk.cfg') -Raw).Trim()
$compiler = Join-Path $sdk 'bin\monkeyc.bat'
[xml]$manifest = Get-Content -LiteralPath (Join-Path $root 'manifest.xml') -Raw
if ($manifest.manifest.application.products.product.id -cnotcontains $Device) {
    throw "Unknown target '$Device'. See docs/DEVICES.md for valid IDs."
}
if (!(Test-Path -LiteralPath (Join-Path $ciq "Devices\$Device\compiler.json"))) {
    throw "Install the $Device profile in Connect IQ SDK Manager."
}
if (!$Key) {
    $settings = Join-Path $root '.vscode\settings.json'
    if (Test-Path -LiteralPath $settings) {
        $Key = (Get-Content -LiteralPath $settings -Raw | ConvertFrom-Json).'monkeyC.developerKeyPath'
    }
}
if (!$Key -or !(Test-Path -LiteralPath $Key -PathType Leaf)) {
    throw 'Pass -Key with the path to your local developer key, or set CIQ_KEY.'
}
$Key = (Resolve-Path -LiteralPath $Key).Path
Push-Location $root
try {
    $out = Join-Path $root "bin\$Device"
    New-Item -ItemType Directory -Path $out -Force | Out-Null
    $program = Join-Path $out 'NewYear.prg'
    & $compiler -f monkey.jungle -y $Key -d $Device -r -o $program
    if ($LASTEXITCODE -ne 0) { throw "Build failed for $Device." }
    Write-Output $program
} finally {
    Pop-Location
}
