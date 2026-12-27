<#
.SYNOPSIS
    Valideert een Chassis Windows 11-project (JSON-schema's, SemVer, LICENSE en AV-veilige .csproj-regels).
#>
[CmdletBinding()]
param(
    [string]$ProjectDir = (Get-Location).Path
)

$ErrorActionPreference = 'Stop'
$root = [System.IO.Path]::GetFullPath($ProjectDir)
$errors = New-Object System.Collections.Generic.List[string]
$warnings = New-Object System.Collections.Generic.List[string]

function Add-Error([string]$msg) { $errors.Add($msg) }
function Add-Warn([string]$msg) { $warnings.Add($msg) }

# 1. Controleer .chassis.json
$chassisPath = Join-Path $root '.chassis.json'
$chassis = $null
if (-not (Test-Path $chassisPath)) {
    Add-Error "Ontbrekend bestand: .chassis.json in $root"
} else {
    try {
        $chassis = Get-Content -Raw -Encoding UTF8 $chassisPath | ConvertFrom-Json
        if ($chassis.version -notmatch '^\d+\.\d+\.\d+(-[0-9A-Za-z.-]+)?$') {
            Add-Error "Ongeldige SemVer-versie in .chassis.json: '$($chassis.version)'"
        }
    } catch {
        Add-Error "Ongeldige JSON in .chassis.json: $($_.Exception.Message)"
    }
}

# 2. Controleer LICENSE (GPLv3) en project-AGENTS.md
$licensePath = Join-Path $root 'LICENSE'
if (-not (Test-Path $licensePath)) {
    Add-Error "Ontbrekend bestand: LICENSE (GPLv3 vereist)"
} else {
    $licText = Get-Content -Raw -Encoding UTF8 $licensePath
    if ($licText -notmatch 'GNU GENERAL PUBLIC LICENSE' -and $licText -notmatch 'GPLv3' -and $licText -notmatch 'GPL-3\.0') {
        Add-Warn "LICENSE lijkt geen GNU GPLv3-licentie te bevatten."
    }
}

$projectAgentsPath = Join-Path $root 'AGENTS.md'
if (-not (Test-Path $projectAgentsPath)) {
    Add-Warn "Ontbrekend bestand: AGENTS.md in projectroot (aanbevolen voor token-efficiënte sessie-overdracht)."
}

# 3. Controleer changelog.json
$changelogRel = if ($chassis -and $chassis.dataFiles.changelog) { $chassis.dataFiles.changelog } else { '' }
$changelogPath = if ($changelogRel) { Join-Path $root $changelogRel } else { '' }
if (-not $changelogPath -or -not (Test-Path $changelogPath)) {
    Add-Error "changelog.json niet gevonden ($changelogPath)"
} else {
    try {
        $cl = Get-Content -Raw -Encoding UTF8 $changelogPath | ConvertFrom-Json
        if (-not $cl.releases -or $cl.releases.Count -eq 0) {
            Add-Error "changelog.json moet minstens één release bevatten."
        } else {
            $currentCount = @($cl.releases | Where-Object { $_.isCurrent -eq $true }).Count
            if ($currentCount -ne 1) {
                Add-Error "changelog.json moet precies één release met isCurrent=true hebben (gevonden: $currentCount)."
            } elseif ($cl.releases[0].isCurrent -ne $true) {
                Add-Error "changelog.json moet de bovenste release als isCurrent=true hebben."
            }

            $allowedTags = @('Toegevoegd', 'Gewijzigd', 'Opgelost')
            foreach ($rel in $cl.releases) {
                if ($rel.version -notmatch '^v?\d+\.\d+\.\d+(-[0-9A-Za-z.-]+)?$') {
                    Add-Error "Ongeldige SemVer in changelog release: '$($rel.version)'"
                }
                if ($rel.date -notmatch '^\d{2}-\d{2}-\d{4}$') {
                    Add-Warn "Datumformaat in release '$($rel.version)' wijkt af van dd-MM-yyyy: '$($rel.date)'"
                }
                foreach ($item in $rel.items) {
                    if ($allowedTags -notcontains $item.category) {
                        Add-Error "Onbekende changelog-categorie '$($item.category)' in release '$($rel.version)'. Gebruik: Toegevoegd, Gewijzigd of Opgelost."
                    }
                    if ([string]::IsNullOrWhiteSpace($item.text)) {
                        Add-Error "Lege changelog-beschrijving in release '$($rel.version)'."
                    }
                }
            }

            if ($chassis -and $cl.releases[0].version.TrimStart('v') -ne $chassis.version) {
                Add-Warn "Nieuwste changelog-release ($($cl.releases[0].version)) komt niet overeen met .chassis.json ($($chassis.version))."
            }
        }
    } catch {
        Add-Error "Ongeldige JSON in changelog.json: $($_.Exception.Message)"
    }
}

# 4. Controleer faq.json
$faqRel = if ($chassis -and $chassis.dataFiles.faq) { $chassis.dataFiles.faq } else { '' }
$faqPath = if ($faqRel) { Join-Path $root $faqRel } else { '' }
if (-not $faqPath -or -not (Test-Path $faqPath)) {
    Add-Error "faq.json niet gevonden ($faqPath)"
} else {
    try {
        $faq = Get-Content -Raw -Encoding UTF8 $faqPath | ConvertFrom-Json
        if (-not $faq.categories -or $faq.categories.Count -eq 0) {
            Add-Error "faq.json moet minstens één categorie bevatten (met 'Alle' vooraan)."
        } elseif ($faq.categories[0] -ne 'Alle') {
            Add-Warn "Eerste categorie in faq.json is bij voorkeur 'Alle'."
        }
        $seenIds = New-Object System.Collections.Generic.HashSet[string]([System.StringComparer]::OrdinalIgnoreCase)
        foreach ($art in $faq.articles) {
            if ([string]::IsNullOrWhiteSpace($art.id)) {
                Add-Error "Een artikel in faq.json mist een geldig 'id'."
            } elseif (-not $seenIds.Add($art.id)) {
                Add-Error "Dubbel artikel-id in faq.json: '$($art.id)'"
            }
            if ([string]::IsNullOrWhiteSpace($art.summary)) {
                Add-Warn "Artikel '$($art.id)' in faq.json mist een korte 'summary'."
            }
            if ([string]::IsNullOrWhiteSpace($art.title) -or [string]::IsNullOrWhiteSpace($art.body)) {
                Add-Error "Artikel '$($art.id)' in faq.json mist title of body."
            }
            if ($faq.categories -and ($faq.categories -notcontains $art.category)) {
                Add-Error "Artikel '$($art.id)' gebruikt categorie '$($art.category)' die ontbreekt in faq.categories."
            }
        }
    } catch {
        Add-Error "Ongeldige JSON in faq.json: $($_.Exception.Message)"
    }
}

# 5. Controleer Directory.Build.props SemVer-synchronisatie
$propsPath = Join-Path $root 'Directory.Build.props'
if ($chassis -and (Test-Path $propsPath)) {
    try {
        [xml]$propsXml = Get-Content -Raw -Encoding UTF8 $propsPath
        $prefix = ($propsXml.Project.PropertyGroup.VersionPrefix | Where-Object { $_ } | Select-Object -First 1)
        $suffix = ($propsXml.Project.PropertyGroup.VersionSuffix | Where-Object { $null -ne $_ } | Select-Object -First 1)
        if ($prefix) {
            $prefix = $prefix.Trim()
            $suffix = if ($suffix) { $suffix.Trim() } else { '' }
            $propsVersion = if ($suffix) { "$prefix-$suffix" } else { $prefix }
            if ($propsVersion -ne $chassis.version) {
                Add-Warn "Directory.Build.props versie ($propsVersion) komt niet overeen met .chassis.json ($($chassis.version))."
            }
        }
    } catch {
        Add-Warn "Kon Directory.Build.props niet lezen: $($_.Exception.Message)"
    }
}

# 6. Controleer .csproj (WinUI 3, .NET 10, AV-veiligheid)
$csprojFiles = Get-ChildItem -Path $root -Filter '*.csproj' -Recurse -ErrorAction SilentlyContinue
if ($csprojFiles.Count -eq 0) {
    Add-Error "Geen .csproj-bestand gevonden in $root"
} else {
    foreach ($proj in $csprojFiles) {
        $xmlText = Get-Content -Raw -Encoding UTF8 $proj.FullName
        if ($xmlText -notmatch '<TargetFramework>net10\.0-windows') {
            Add-Warn "$($proj.Name) target geen net10.0-windows*"
        }
        if ($xmlText -match '<PublishSingleFile>\s*true\s*</PublishSingleFile>') {
            Add-Error "$($proj.Name) heeft PublishSingleFile=true aanstaan (verboden i.v.m. AV false positives)."
        }
        if ($xmlText -match '<EnableCompressionInSingleFile>\s*true\s*</EnableCompressionInSingleFile>') {
            Add-Error "$($proj.Name) heeft EnableCompressionInSingleFile=true aanstaan (verboden i.v.m. AV false positives)."
        }
    }
}

# Rapportage
foreach ($w in $warnings) {
    Write-Warning $w
}

if ($errors.Count -gt 0) {
    foreach ($e in $errors) {
        Write-Host "[FOUT] $e" -ForegroundColor Red
    }
    exit 1
}

Write-Host "[OK] Chassis-validatie geslaagd voor: $root" -ForegroundColor Green
exit 0
