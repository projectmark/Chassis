<#
.SYNOPSIS
    Valideert een Chassis-project (winui3 of generic): JSON-schema's, SemVer, LICENSE, recepten en AV-veilige .csproj-regels.
#>
[CmdletBinding()]
param(
    [string]$ProjectDir = (Get-Location).Path,
    [switch]$WithFluent
)

$ErrorActionPreference = 'Stop'
$root = [System.IO.Path]::GetFullPath($ProjectDir)
$errors = New-Object System.Collections.Generic.List[string]
$warnings = New-Object System.Collections.Generic.List[string]

function Add-Error([string]$msg) { $errors.Add($msg) }
function Add-Warn([string]$msg) { $warnings.Add($msg) }

function Get-JsonProp($obj, [string]$name, $default = $null) {
    if ($null -eq $obj) { return $default }
    $prop = $obj.PSObject.Properties[$name]
    if ($null -ne $prop -and $null -ne $prop.Value) { return $prop.Value }
    return $default
}

# 1. Controleer .chassis.json
$chassisPath = Join-Path $root '.chassis.json'
$chassis = $null
$projectType = 'winui3'
$recipes = @()
$licenseId = ''
$readmeLanguages = @()

if (-not (Test-Path $chassisPath)) {
    Add-Error "Ontbrekend bestand: .chassis.json in $root"
} else {
    try {
        $chassis = Get-Content -Raw -Encoding UTF8 $chassisPath | ConvertFrom-Json
        $rawVersion = [string](Get-JsonProp $chassis 'version' '')
        if ($rawVersion -notmatch '^\d+\.\d+\.\d+(-[0-9A-Za-z.-]+)?$') {
            Add-Error "Ongeldige SemVer-versie in .chassis.json: '$rawVersion'"
        }

        $rawType = [string](Get-JsonProp $chassis 'projectType' 'winui3')
        if ($rawType -notin @('winui3', 'generic')) {
            Add-Error "Ongeldig projectType in .chassis.json: '$rawType' (verwacht 'winui3' of 'generic')."
        } else {
            $projectType = $rawType
        }

        $rawRecipes = Get-JsonProp $chassis 'recipes' @()
        if ($null -ne $rawRecipes) {
            $recipes = @($rawRecipes | ForEach-Object { [string]$_ })
            $seenRecipes = New-Object System.Collections.Generic.HashSet[string]([System.StringComparer]::OrdinalIgnoreCase)
            $dupRecipes = New-Object System.Collections.Generic.List[string]
            foreach ($rec in $recipes) {
                if (-not [string]::IsNullOrWhiteSpace($rec) -and -not $seenRecipes.Add($rec)) {
                    if ($dupRecipes -notcontains $rec) { $dupRecipes.Add($rec) }
                }
            }
            if ($dupRecipes.Count -gt 0) {
                Add-Error "Dubbele recepten in .chassis.json: $($dupRecipes -join ', ')"
            }
        }

        $licenseId = [string](Get-JsonProp $chassis 'license' '')
        $rawLangs = Get-JsonProp $chassis 'readmeLanguages' @()
        if ($null -ne $rawLangs) {
            $readmeLanguages = @($rawLangs | ForEach-Object { ([string]$_).Trim().ToLowerInvariant() } | Where-Object { $_ })
        }
    } catch {
        Add-Error "Ongeldige JSON in .chassis.json: $($_.Exception.Message)"
    }
}

if ($projectType -eq 'winui3' -and [string]::IsNullOrWhiteSpace($licenseId)) {
    $licenseId = 'GPL-3.0-or-later'
}

# 2. Controleer LICENSE (dynamisch op basis van gekozen licentie) en project-AGENTS.md
$licensePath = Join-Path $root 'LICENSE'
$requireLicense = ($projectType -eq 'winui3') -or ($recipes -contains 'set-license') -or (-not [string]::IsNullOrWhiteSpace($licenseId))
if ($requireLicense) {
    if (-not (Test-Path $licensePath)) {
        $label = if ($licenseId) { $licenseId } else { 'vereist' }
        Add-Error "Ontbrekend bestand: LICENSE ($label)"
    } else {
        $licText = Get-Content -Raw -Encoding UTF8 $licensePath
        if ([string]::IsNullOrWhiteSpace($licText)) {
            Add-Error "LICENSE is leeg."
        } else {
            switch ($licenseId) {
                { $_ -in @('GPL-3.0-or-later', 'GPL-3.0') } {
                    if ($licText -notmatch 'GNU GENERAL PUBLIC LICENSE|GPLv3|GPL-3\.0') {
                        Add-Warn "LICENSE lijkt geen GNU GPLv3-licentie ($licenseId) te bevatten."
                    }
                }
                'MIT' {
                    if ($licText -notmatch 'MIT License|Permission is hereby granted, free of charge') {
                        Add-Warn "LICENSE lijkt geen MIT-licentie te bevatten."
                    }
                }
                'Apache-2.0' {
                    if ($licText -notmatch 'Apache License') {
                        Add-Warn "LICENSE lijkt geen Apache 2.0-licentie te bevatten."
                    }
                }
                { $_ -in @('CC-BY-SA-4.0', 'CC-BY-NC-SA-4.0') } {
                    if ($licText -notmatch 'Creative Commons|CC BY') {
                        Add-Warn "LICENSE lijkt geen Creative Commons-licentie ($licenseId) te bevatten."
                    }
                }
                'LicenseRef-Proprietary' {
                    # Al gecontroleerd op niet-leeg
                }
                default {
                    if (-not [string]::IsNullOrWhiteSpace($licenseId)) {
                        Add-Warn "Onbekende licentie-id '$licenseId' in .chassis.json; inhoud van LICENSE niet automatisch herkend."
                    }
                }
            }
        }
    }
}

$projectAgentsPath = Join-Path $root 'AGENTS.md'
if (-not (Test-Path $projectAgentsPath)) {
    Add-Warn "Ontbrekend bestand: AGENTS.md in projectroot (aanbevolen voor token-efficiënte sessie-overdracht)."
} else {
    $agentsLines = Get-Content -Encoding UTF8 $projectAgentsPath
    $inChassisRules = $false
    $seenRuleTitles = New-Object System.Collections.Generic.HashSet[string]([System.StringComparer]::OrdinalIgnoreCase)
    $dupRuleTitles = New-Object System.Collections.Generic.List[string]
    foreach ($line in $agentsLines) {
        if ($line -match '^\s*##\s+Actieve Chassis-regels\b') {
            $inChassisRules = $true
            continue
        }
        if ($inChassisRules -and $line -match '^\s*##\s+') {
            break
        }
        if ($inChassisRules -and $line -match '^\s*-\s+\*\*([^*]+)\*\*') {
            $ruleTitle = $Matches[1].Trim().TrimEnd(':')
            if (-not $seenRuleTitles.Add($ruleTitle)) {
                if ($dupRuleTitles -notcontains $ruleTitle) { $dupRuleTitles.Add($ruleTitle) }
            }
        }
    }
    if ($dupRuleTitles.Count -gt 0) {
        Add-Warn "Dubbele regelkoppen onder '## Actieve Chassis-regels' in AGENTS.md: $($dupRuleTitles -join ', ')"
    }
}

# Controleer kernartefacten voor geregistreerde recepten
if ($recipes.Count -gt 0) {
    $ignoredForRecipes = @('bin', 'obj', 'publish', '.git', '.vs', 'node_modules')
    function Test-ArtifactExists([string]$fileName) {
        $matches = @(Get-ChildItem -Path $root -Filter $fileName -File -Recurse -ErrorAction SilentlyContinue | Where-Object {
            $rel = $_.FullName.Substring($root.Length).TrimStart('\', '/')
            $skip = $false
            foreach ($seg in ($rel -split '[\\/]')) {
                if ($ignoredForRecipes -contains $seg.ToLowerInvariant()) { $skip = $true; break }
            }
            -not $skip
        })
        return ($matches.Count -gt 0)
    }

    if (($recipes -contains 'git-workflow') -and -not (Test-Path (Join-Path $root '.git'))) {
        Add-Warn "Recept 'git-workflow' staat in .chassis.json, maar .git/ ontbreekt."
    }
    if (($recipes -contains 'tray-icon') -and -not (Test-ArtifactExists 'TrayIconService.cs')) {
        Add-Warn "Recept 'tray-icon' staat in .chassis.json, maar TrayIconService.cs ontbreekt."
    }
    if (($recipes -contains 'startup-windows') -and -not (Test-ArtifactExists 'StartupService.cs')) {
        Add-Warn "Recept 'startup-windows' staat in .chassis.json, maar StartupService.cs ontbreekt."
    }
    if (($recipes -contains 'msix-store-upgrade') -and -not (Test-ArtifactExists 'Package.appxmanifest')) {
        Add-Warn "Recept 'msix-store-upgrade' staat in .chassis.json, maar Package.appxmanifest ontbreekt."
    }
    if ($recipes -contains 'feedback-button') {
        $issueTemplateDir = Join-Path $root '.github\ISSUE_TEMPLATE'
        $hasIssueTemplates = ((Test-Path -LiteralPath $issueTemplateDir -PathType Container) -and (@(Get-ChildItem -LiteralPath $issueTemplateDir -File -ErrorAction SilentlyContinue).Count -gt 0))
        $hasFeedbackLink = $false
        if (-not $hasIssueTemplates) {
            $srcExts = @('*.cs', '*.xaml', '*.js', '*.ts', '*.jsx', '*.tsx', '*.html', '*.vue', '*.svelte')
            $srcMatches = @(Get-ChildItem -Path $root -Include $srcExts -File -Recurse -ErrorAction SilentlyContinue | Where-Object {
                if ($_.Length -gt 524288) { return $false }
                $rel = $_.FullName.Substring($root.Length).TrimStart('\', '/')
                foreach ($seg in ($rel -split '[\\/]')) {
                    if ($ignoredForRecipes -contains $seg.ToLowerInvariant()) { return $false }
                }
                return $true
            })
            foreach ($sf in $srcMatches) {
                $stxt = Get-Content -Raw -Encoding UTF8 -LiteralPath $sf.FullName
                if ($stxt -match 'issues/new') { $hasFeedbackLink = $true; break }
            }
        }
        if (-not ($hasIssueTemplates -or $hasFeedbackLink)) {
            Add-Warn "Recept 'feedback-button' staat in .chassis.json, maar .github/ISSUE_TEMPLATE of een 'issues/new'-link ontbreekt."
        }
    }
}

if ($projectType -eq 'winui3') {
    # 3. Controleer changelog.json
    $dataFiles = Get-JsonProp $chassis 'dataFiles' $null
    $changelogRel = [string](Get-JsonProp $dataFiles 'changelog' '')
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

                $allowedTags = @('Toegevoegd', 'Gewijzigd', 'Opgelost', 'Added', 'Changed', 'Fixed')
                foreach ($rel in $cl.releases) {
                    if ($rel.version -notmatch '^v?\d+\.\d+\.\d+(-[0-9A-Za-z.-]+)?$') {
                        Add-Error "Ongeldige SemVer in changelog release: '$($rel.version)'"
                    }
                    if ($rel.date -notmatch '^\d{2}-\d{2}-\d{4}$') {
                        Add-Warn "Datumformaat in release '$($rel.version)' wijkt af van dd-MM-yyyy: '$($rel.date)'"
                    }
                    foreach ($item in $rel.items) {
                        if ($allowedTags -notcontains $item.category) {
                            Add-Error "Onbekende changelog-categorie '$($item.category)' in release '$($rel.version)'. Gebruik: Toegevoegd/Gewijzigd/Opgelost (NL) of Added/Changed/Fixed (EN)."
                        }
                        if ([string]::IsNullOrWhiteSpace($item.text)) {
                            Add-Error "Lege changelog-beschrijving in release '$($rel.version)'."
                        }
                    }
                }

                $chassisVer = [string](Get-JsonProp $chassis 'version' '')
                if ($chassisVer -and $cl.releases[0].version.TrimStart('v') -ne $chassisVer) {
                    Add-Warn "Nieuwste changelog-release ($($cl.releases[0].version)) komt niet overeen met .chassis.json ($chassisVer)."
                }
            }
        } catch {
            Add-Error "Ongeldige JSON in changelog.json: $($_.Exception.Message)"
        }
    }

    # 4. Controleer faq.json
    $faqRel = [string](Get-JsonProp $dataFiles 'faq' '')
    $faqPath = if ($faqRel) { Join-Path $root $faqRel } else { '' }
    if (-not $faqPath -or -not (Test-Path $faqPath)) {
        Add-Error "faq.json niet gevonden ($faqPath)"
    } else {
        try {
            $faq = Get-Content -Raw -Encoding UTF8 $faqPath | ConvertFrom-Json
            if (-not $faq.categories -or $faq.categories.Count -eq 0) {
                Add-Error "faq.json moet minstens één categorie bevatten (met 'Alle' of 'All' vooraan)."
            } elseif ($faq.categories[0] -notin @('Alle', 'All')) {
                Add-Warn "Eerste categorie in faq.json is bij voorkeur 'Alle' (NL) of 'All' (EN)."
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

    # 5. Zoek .csproj-bestanden (exclusief build-/cachemappen)
    $ignoredDirs = @('bin', 'obj', 'publish', '.git', '.vs', 'node_modules')
    $csprojFiles = @(Get-ChildItem -Path $root -Filter '*.csproj' -Recurse -ErrorAction SilentlyContinue | Where-Object {
        $rel = $_.FullName.Substring($root.Length).TrimStart('\', '/')
        $segments = $rel -split '[\\/]'
        $skip = $false
        foreach ($seg in $segments) {
            if ($ignoredDirs -contains $seg.ToLowerInvariant()) { $skip = $true; break }
        }
        -not $skip
    })

    $primaryProjDir = $null
    foreach ($proj in $csprojFiles) {
        $pt = Get-Content -Raw -Encoding UTF8 $proj.FullName
        if ($pt -match '<UseWinUI>\s*true\s*</UseWinUI>') {
            $primaryProjDir = $proj.DirectoryName
            break
        }
    }
    if (-not $primaryProjDir -and $csprojFiles.Count -gt 0) {
        $primaryProjDir = $csprojFiles[0].DirectoryName
    }

    # 6. Controleer Directory.Build.props SemVer-synchronisatie (root of primaire projectmap)
    $propsPath = Join-Path $root 'Directory.Build.props'
    if (-not (Test-Path $propsPath) -and $primaryProjDir) {
        $candidateProps = Join-Path $primaryProjDir 'Directory.Build.props'
        if (Test-Path $candidateProps) { $propsPath = $candidateProps }
    }
    if ($chassis -and (Test-Path $propsPath)) {
        try {
            [xml]$propsXml = Get-Content -Raw -Encoding UTF8 $propsPath
            $prefix = ($propsXml.Project.PropertyGroup.VersionPrefix | Where-Object { $_ } | Select-Object -First 1)
            $suffix = ($propsXml.Project.PropertyGroup.VersionSuffix | Where-Object { $null -ne $_ } | Select-Object -First 1)
            $asmVer = ($propsXml.Project.PropertyGroup.AssemblyVersion | Where-Object { $_ } | Select-Object -First 1)
            $fileVer = ($propsXml.Project.PropertyGroup.FileVersion | Where-Object { $_ } | Select-Object -First 1)
            if ($prefix) {
                $prefix = $prefix.Trim()
                $suffix = if ($suffix) { $suffix.Trim() } else { '' }
                $propsVersion = if ($suffix) { "$prefix-$suffix" } else { $prefix }
                $chassisVer = [string](Get-JsonProp $chassis 'version' '')
                if ($propsVersion -ne $chassisVer) {
                    Add-Warn "Directory.Build.props versie ($propsVersion) komt niet overeen met .chassis.json ($chassisVer)."
                }
                if ($asmVer) {
                    $asmVerTrim = $asmVer.Trim()
                    if ($asmVerTrim -notmatch '\$\(VersionPrefix\)' -and -not $asmVerTrim.StartsWith("$prefix.")) {
                        Add-Warn "Directory.Build.props AssemblyVersion ($asmVerTrim) loopt niet gelijk met VersionPrefix ($prefix)."
                    }
                }
                if ($fileVer) {
                    $fileVerTrim = $fileVer.Trim()
                    if ($fileVerTrim -notmatch '\$\(VersionPrefix\)' -and -not $fileVerTrim.StartsWith("$prefix.")) {
                        Add-Warn "Directory.Build.props FileVersion ($fileVerTrim) loopt niet gelijk met VersionPrefix ($prefix)."
                    }
                }
            }
        } catch {
            Add-Warn "Kon Directory.Build.props niet lezen: $($_.Exception.Message)"
        }
    }

    if ($primaryProjDir -and $licenseId -and ($licenseId -notin @('GPL-3.0-or-later', 'GPL-3.0'))) {
        $appCsPath = Join-Path $primaryProjDir 'App.xaml.cs'
        if (Test-Path $appCsPath) {
            $appCsText = Get-Content -Raw -Encoding UTF8 $appCsPath
            if ($appCsText -match 'LicenseName\s*=>\s*"GNU GPLv3"') {
                Add-Warn "App.xaml.cs bevat nog LicenseName 'GNU GPLv3' terwijl .chassis.json '$licenseId' heeft."
            }
        }
    }

    # 7. Controleer .csproj (WinUI 3, .NET 10, AV-veiligheid, Data Content Include)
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
            if ($xmlText -match '<UseWinUI>\s*true\s*</UseWinUI>') {
                if ($xmlText -notmatch '<Content\s+Include="[^"]*changelog\.json"') {
                    Add-Warn "$($proj.Name) mist <Content Include> voor changelog.json."
                }
                if ($xmlText -notmatch '<Content\s+Include="[^"]*faq\.json"') {
                    Add-Warn "$($proj.Name) mist <Content Include> voor faq.json."
                }
            }
        }
    }
} else {
    # Generic (non-WinUI 3): receptgestuurde controles
    $chassisVer = [string](Get-JsonProp $chassis 'version' '')
    $changelogMdPath = Join-Path $root 'CHANGELOG.md'
    $checkSemver = ($recipes -contains 'semver') -or (Test-Path $changelogMdPath)

    if ($checkSemver) {
        if (-not (Test-Path $changelogMdPath)) {
            Add-Error "Ontbrekend bestand: CHANGELOG.md (vereist voor recept 'semver')."
        } elseif ($chassisVer) {
            $clText = Get-Content -Raw -Encoding UTF8 $changelogMdPath
            if ($clText -notmatch [regex]::Escape($chassisVer)) {
                Add-Warn "CHANGELOG.md bevat de huidige versie '$chassisVer' uit .chassis.json nog niet."
            }
        }
    }

    # Manifest-detectie voor SemVer-sync (altijd controleren voor generic-projecten met versie)
    $pkgPath = Join-Path $root 'package.json'
    $pyprojectPath = Join-Path $root 'pyproject.toml'
    $cargoPath = Join-Path $root 'Cargo.toml'
    $versionFilePath = Join-Path $root 'VERSION'
    $pluginJsonPath = Join-Path $root 'plugin.json'

    if ((Test-Path $pkgPath) -and $chassisVer) {
        try {
            $pkg = Get-Content -Raw -Encoding UTF8 $pkgPath | ConvertFrom-Json
            $pkgVer = [string](Get-JsonProp $pkg 'version' '')
            if ($pkgVer -and $pkgVer -ne $chassisVer) {
                Add-Warn "package.json versie ($pkgVer) komt niet overeen met .chassis.json ($chassisVer)."
            }
        } catch {
            Add-Warn "Kon package.json niet lezen: $($_.Exception.Message)"
        }
    } elseif ((Test-Path $pyprojectPath) -and $chassisVer) {
        $pyText = Get-Content -Raw -Encoding UTF8 $pyprojectPath
        if ($pyText -match '(?m)^version\s*=\s*"([^"]+)"') {
            $pyVer = $Matches[1].Trim()
            if ($pyVer -ne $chassisVer) {
                Add-Warn "pyproject.toml versie ($pyVer) komt niet overeen met .chassis.json ($chassisVer)."
            }
        }
    } elseif ((Test-Path $cargoPath) -and $chassisVer) {
        $cargoText = Get-Content -Raw -Encoding UTF8 $cargoPath
        if ($cargoText -match '(?m)^version\s*=\s*"([^"]+)"') {
            $cargoVer = $Matches[1].Trim()
            if ($cargoVer -ne $chassisVer) {
                Add-Warn "Cargo.toml versie ($cargoVer) komt niet overeen met .chassis.json ($chassisVer)."
            }
        }
    } elseif ((Test-Path $versionFilePath) -and $chassisVer) {
        $fileVer = (Get-Content -Raw -Encoding UTF8 $versionFilePath).Trim().TrimStart('v')
        if ($fileVer -and $fileVer -ne $chassisVer) {
            Add-Warn "VERSION ($fileVer) komt niet overeen met .chassis.json ($chassisVer)."
        }
    } elseif ((Test-Path $pluginJsonPath) -and $chassisVer) {
        try {
            $pJson = Get-Content -Raw -Encoding UTF8 $pluginJsonPath | ConvertFrom-Json
            $pVer = [string](Get-JsonProp $pJson 'version' '')
            if ($pVer -and $pVer -ne $chassisVer) {
                Add-Warn "plugin.json versie ($pVer) komt niet overeen met .chassis.json ($chassisVer)."
            }
        } catch {
            Add-Warn "Kon plugin.json niet lezen: $($_.Exception.Message)"
        }
    }
}

# Controleer README.md (en README.en.md) AI-disclaimer voor zowel winui3 als generic
$readmePath = Join-Path $root 'README.md'
if (($recipes -contains 'readme-structure') -and -not (Test-Path $readmePath)) {
    Add-Error "Ontbrekend bestand: README.md (vereist voor recept 'readme-structure')."
}
$checkReadme = ($recipes -contains 'readme-structure') -or (Test-Path $readmePath)
if ($checkReadme -and (Test-Path $readmePath)) {
    $readmeText = Get-Content -Raw -Encoding UTF8 $readmePath
    if ($readmeText -notmatch '> \[!IMPORTANT\]') {
        Add-Warn "README.md mist het '> [!IMPORTANT]' AI-disclaimerblok volgens de Chassis-standaard."
    }
}
$readmeEnPath = Join-Path $root 'README.en.md'
if (($readmeLanguages -contains 'nl') -and ($readmeLanguages -contains 'en') -and -not (Test-Path $readmeEnPath)) {
    Add-Warn "README.en.md ontbreekt terwijl readmeLanguages zowel 'nl' als 'en' bevat."
}
if (Test-Path $readmeEnPath) {
    $readmeEnText = Get-Content -Raw -Encoding UTF8 $readmeEnPath
    if ($readmeEnText -notmatch '> \[!IMPORTANT\]') {
        Add-Warn "README.en.md mist het '> [!IMPORTANT]' AI-disclaimerblok volgens de Chassis-standaard."
    }
}

# Optionele Fluent 2-controle bij WinUI 3
if ($WithFluent -and $projectType -eq 'winui3') {
    $fluentScript = Join-Path $PSScriptRoot 'audit-fluent2.ps1'
    if (Test-Path $fluentScript) {
        & powershell -NoProfile -ExecutionPolicy Bypass -File $fluentScript -ProjectDir $root
        if ($LASTEXITCODE -ne 0) {
            Add-Error "Fluent 2-audit is mislukt (exit code $LASTEXITCODE)."
        }
    } else {
        Add-Warn "audit-fluent2.ps1 niet gevonden naast validate-chassis.ps1."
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

Write-Host "[OK] Chassis-validatie ($projectType) geslaagd voor: $root" -ForegroundColor Green
exit 0
