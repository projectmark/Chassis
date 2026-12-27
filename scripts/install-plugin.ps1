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

# Valideer alle skills: aanwezige SKILL.md en frontmatter name gelijk aan mapnaam
$skillsRoot = Join-Path $sourceRoot 'skills'
if (Test-Path $skillsRoot) {
    Get-ChildItem -Path $skillsRoot -Directory | ForEach-Object {
        $skillFile = Join-Path $_.FullName 'SKILL.md'
        if (-not (Test-Path $skillFile)) {
            throw "Ontbrekende SKILL.md in skill-map: $($_.Name)"
        }
        $content = Get-Content -Raw -Encoding UTF8 $skillFile
        if ($content -notmatch '(?m)^name:\s*([^\r\n]+)') {
            throw "SKILL.md in '$($_.Name)' mist een 'name:'-veld in de frontmatter."
        }
        $declaredName = $Matches[1].Trim()
        if ($declaredName -ne $_.Name) {
            throw "Frontmatter name '$declaredName' komt niet overeen met mapnaam '$($_.Name)'."
        }
    }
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

New-Item -ItemType Directory -Path $DestinationDir -Force | Out-Null

# Synchroniseer in-place (zonder $DestinationDir zelf te verwijderen, zodat een actieve Antigravity file-watcher niet blokkeert)
foreach ($item in $includeItems) {
    $src = Join-Path $sourceRoot $item
    $dst = Join-Path $DestinationDir $item
    if (-not (Test-Path $src)) {
        continue
    }

    if (Test-Path $src -PathType Container) {
        New-Item -ItemType Directory -Path $dst -Force | Out-Null
        $null = robocopy $src $dst /MIR /NFL /NDL /NJH /NJS /NP /R:2 /W:1
        if ($LASTEXITCODE -ge 8) {
            throw "Robocopy-fout ($LASTEXITCODE) bij synchroniseren van '$item'."
        }
    } else {
        Copy-Item -Path $src -Destination $dst -Force
    }
}

# Ruim eventuele top-level restbestanden op die niet meer in $includeItems staan
Get-ChildItem -Path $DestinationDir -Force | Where-Object { $includeItems -notcontains $_.Name } | ForEach-Object {
    Remove-Item -Path $_.FullName -Recurse -Force -ErrorAction SilentlyContinue
}

Write-Host "Antigravity-plugin '$($manifest.displayName)' ($($manifest.version)) geïnstalleerd in:" -ForegroundColor Green
Write-Host "  $DestinationDir" -ForegroundColor Cyan
Write-Host "Tip: open Customizations/Plugins in Antigravity of herstart de app als de nieuwe plugin-map nog niet zichtbaar is." -ForegroundColor Gray
