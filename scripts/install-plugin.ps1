<#
.SYNOPSIS
    Installeert of synchroniseert de Chassis Antigravity-plugin naar %USERPROFILE%\.gemini\config\plugins\chassis.
#>
[CmdletBinding()]
param(
    [string]$DestinationDir = (Join-Path $env:USERPROFILE '.gemini\config\plugins\chassis')
)

$ErrorActionPreference = 'Stop'
$sourceRoot = Split-Path -Parent $PSScriptRoot

$manifestPath = Join-Path $sourceRoot 'plugin.json'
if (-not (Test-Path $manifestPath)) {
    throw "plugin.json niet gevonden in $sourceRoot"
}

# Valideer dat plugin.json geldige JSON is
$manifest = Get-Content -Raw -Encoding UTF8 $manifestPath | ConvertFrom-Json
if ([string]::IsNullOrWhiteSpace($manifest.name)) {
    throw "plugin.json mist een geldig 'name'-veld."
}

$includeItems = @(
    'plugin.json',
    'README.md',
    'LICENSE',
    'assets',
    'rules',
    'skills',
    'scripts',
    'templates'
)

if (Test-Path $DestinationDir) {
    Remove-Item -Path $DestinationDir -Recurse -Force
}
New-Item -ItemType Directory -Path $DestinationDir -Force | Out-Null

foreach ($item in $includeItems) {
    $src = Join-Path $sourceRoot $item
    if (Test-Path $src) {
        Copy-Item -Path $src -Destination (Join-Path $DestinationDir $item) -Recurse -Force
    }
}

Write-Host "Antigravity-plugin '$($manifest.displayName)' ($($manifest.version)) geïnstalleerd in:" -ForegroundColor Green
Write-Host "  $DestinationDir" -ForegroundColor Cyan
Write-Host "Tip: open Customizations/Plugins in Antigravity of herstart de app als de nieuwe plugin-map nog niet zichtbaar is." -ForegroundColor Gray
