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

# Valideer alle skills: aanwezige SKILL.md, name gelijk aan mapnaam en korte description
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
        if ($content -notmatch '(?m)^description:\s*([^\r\n]+)') {
            throw "SKILL.md in '$($_.Name)' mist een 'description:'-veld in de frontmatter."
        }
        $declaredDesc = $Matches[1].Trim()
        if ([string]::IsNullOrWhiteSpace($declaredDesc)) {
            throw "SKILL.md in '$($_.Name)' heeft een lege 'description:'."
        }
        if ($declaredDesc.Length -gt 130) {
            throw "SKILL.md in '$($_.Name)' heeft een description van $($declaredDesc.Length) tekens (max 130)."
        }
        $skillBytes = (Get-Item -LiteralPath $skillFile).Length
        if ($skillBytes -gt 2800) {
            throw "SKILL.md in '$($_.Name)' is $skillBytes bytes (max 2800 bytes; gebruik references/ voor Progressive Disclosure)."
        }
    }
}

# Self-audit 1: rules/AGENTS.md onder tokenbudget (<= 1.650 bytes)
$rulesPath = Join-Path $sourceRoot 'rules\AGENTS.md'
if (-not (Test-Path $rulesPath)) {
    throw "Ontbrekend bestand: rules\AGENTS.md"
}
$rulesBytes = (Get-Item -LiteralPath $rulesPath).Length
if ($rulesBytes -gt 1650) {
    throw "rules\AGENTS.md is $rulesBytes bytes (max 1650 bytes voor laag tokenverbruik)."
}

# Self-audit 2: alle recepten onder references/ staan in de index van chassis-recipes/SKILL.md
$recipesSkillPath = Join-Path $sourceRoot 'skills\chassis-recipes\SKILL.md'
if (Test-Path $recipesSkillPath) {
    $recipesIndexText = Get-Content -Raw -Encoding UTF8 $recipesSkillPath
    foreach ($scopeDir in @('universal', 'winui3')) {
        $refDir = Join-Path $sourceRoot "skills\chassis-recipes\references\$scopeDir"
        if (Test-Path $refDir) {
            Get-ChildItem -Path $refDir -Filter '*.md' -File | ForEach-Object {
                $recipeId = $_.BaseName
                if ($recipesIndexText -notmatch [regex]::Escape($recipeId)) {
                    throw "Recept '$scopeDir/$recipeId.md' ontbreekt in de index van skills\chassis-recipes\SKILL.md."
                }
            }
        }
    }
}

# Self-audit 3: versiesynchronisatie in README.md, README.en.md, .chassis.json en AGENTS.md
$pluginVer = [string]$manifest.version
$readmePath = Join-Path $sourceRoot 'README.md'
if (Test-Path $readmePath) {
    $readmeText = Get-Content -Raw -Encoding UTF8 $readmePath
    if ($readmeText -notmatch [regex]::Escape("versie-$pluginVer")) {
        throw "README.md versiebadge bevat 'versie-$pluginVer' niet (plugin.json heeft '$pluginVer')."
    }
}
$readmeEnPath = Join-Path $sourceRoot 'README.en.md'
if (Test-Path $readmeEnPath) {
    $readmeEnText = Get-Content -Raw -Encoding UTF8 $readmeEnPath
    if ($readmeEnText -notmatch [regex]::Escape("version-$pluginVer")) {
        throw "README.en.md versiebadge bevat 'version-$pluginVer' niet (plugin.json heeft '$pluginVer')."
    }
}
$rootChassisPath = Join-Path $sourceRoot '.chassis.json'
if (Test-Path $rootChassisPath) {
    $rootChassis = Get-Content -Raw -Encoding UTF8 $rootChassisPath | ConvertFrom-Json
    if ([string]$rootChassis.version -ne $pluginVer) {
        throw ".chassis.json version ('$($rootChassis.version)') komt niet overeen met plugin.json ('$pluginVer')."
    }
}
$agentsPath = Join-Path $sourceRoot 'AGENTS.md'
if (Test-Path $agentsPath) {
    $agentsText = Get-Content -Raw -Encoding UTF8 $agentsPath
    if ($agentsText -notmatch [regex]::Escape("v$pluginVer")) {
        throw "AGENTS.md bevat 'v$pluginVer' niet (plugin.json heeft '$pluginVer')."
    }
}

# Self-audit 4: Fluent 2-conformatie van templates/winui3-app
$fluentAuditScript = Join-Path $sourceRoot 'scripts\audit-fluent2.ps1'
$templateDir = Join-Path $sourceRoot 'templates\winui3-app'
if ((Test-Path $fluentAuditScript) -and (Test-Path $templateDir)) {
    & powershell -NoProfile -ExecutionPolicy Bypass -File $fluentAuditScript -ProjectDir $templateDir -Strict
    if ($LASTEXITCODE -ne 0) {
        throw "Fluent 2 self-audit op templates\winui3-app is mislukt (exit code $LASTEXITCODE)."
    }
}

# Self-audit 5: Chassis-validatie op de plugin-repo zelf
$validateScript = Join-Path $sourceRoot 'scripts\validate-chassis.ps1'
if (Test-Path $validateScript) {
    & powershell -NoProfile -ExecutionPolicy Bypass -File $validateScript -ProjectDir $sourceRoot
    if ($LASTEXITCODE -ne 0) {
        throw "Chassis-validatie op plugin-repo is mislukt (exit code $LASTEXITCODE)."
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
        if ($item -eq 'scripts') {
            $null = robocopy $src $dst /MIR /XF install-plugin.ps1 /NFL /NDL /NJH /NJS /NP /R:2 /W:1
        } else {
            $null = robocopy $src $dst /MIR /NFL /NDL /NJH /NJS /NP /R:2 /W:1
        }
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
Write-Host "Tip: open Customizations/Plugins -> chassis in Antigravity (herstart de app als een nieuwe plugin-map nog niet zichtbaar is)." -ForegroundColor Gray
