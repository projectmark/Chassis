<#
.SYNOPSIS
    Auditeert een bestaand Windows 11 WinUI 3 (.NET 10) project voor adoptie in Chassis.
#>
[CmdletBinding()]
param(
    [string]$ProjectDir = (Get-Location).Path,
    [switch]$AsJson
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if (-not (Test-Path -LiteralPath $ProjectDir -PathType Container)) {
    Write-Error "Projectmap bestaat niet: $ProjectDir"
    exit 1
}

$root = [System.IO.Path]::GetFullPath($ProjectDir)
$ignoredDirs = @('bin', 'obj', 'publish', '.git', '.vs', 'node_modules')

function Get-RelativeUnixPath([string]$fullPath, [string]$baseRoot) {
    $normRoot = $baseRoot.TrimEnd('\', '/')
    $normPath = $fullPath.TrimEnd('\', '/')
    if ($normPath.Equals($normRoot, [System.StringComparison]::OrdinalIgnoreCase)) {
        return '.'
    }
    if ($normPath.StartsWith($normRoot, [System.StringComparison]::OrdinalIgnoreCase)) {
        $rel = $normPath.Substring($normRoot.Length).TrimStart('\', '/')
        return ($rel -replace '\\', '/')
    }
    return ($fullPath -replace '\\', '/')
}

function Get-XmlInnerText($xmlDoc, [string]$xpath) {
    if ($null -eq $xmlDoc) { return '' }
    $node = $xmlDoc.SelectSingleNode($xpath)
    if ($null -ne $node -and -not [string]::IsNullOrWhiteSpace($node.InnerText)) {
        return $node.InnerText.Trim()
    }
    return ''
}

function Find-FilesSafe([string]$baseRoot, [string]$filter, [int]$maxDepth = -1) {
    $results = New-Object System.Collections.Generic.List[System.IO.FileInfo]
    $queue = New-Object System.Collections.Generic.Queue[object]
    $queue.Enqueue(@{ Path = $baseRoot; Depth = 0 })

    while ($queue.Count -gt 0) {
        $item = $queue.Dequeue()
        $currentDir = $item.Path
        $depth = $item.Depth

        try {
            $files = Get-ChildItem -LiteralPath $currentDir -Filter $filter -File -Force -ErrorAction SilentlyContinue
            foreach ($f in $files) {
                $results.Add($f)
            }
        } catch {
            # negeer ontoegankelijke mappen
        }

        if ($maxDepth -ge 0 -and $depth -ge $maxDepth) {
            continue
        }

        try {
            $dirs = Get-ChildItem -LiteralPath $currentDir -Directory -Force -ErrorAction SilentlyContinue
            foreach ($d in $dirs) {
                if ($ignoredDirs -contains $d.Name.ToLowerInvariant()) {
                    continue
                }
                $queue.Enqueue(@{ Path = $d.FullName; Depth = $depth + 1 })
            }
        } catch {
            # negeer ontoegankelijke mappen
        }
    }

    return $results
}

# 1. Git-status
$isGitRepo = $false
$gitBranch = $null
$gitDirtyCount = 0

if (Test-Path -LiteralPath (Join-Path $root '.git')) {
    $isGitRepo = $true
} else {
    $prevEap = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $gitCheck = & git -C $root rev-parse --is-inside-work-tree 2>$null
        if ($LASTEXITCODE -eq 0 -and "$gitCheck".Trim() -eq 'true') {
            $isGitRepo = $true
        }
    } catch {
        $isGitRepo = $false
    } finally {
        $ErrorActionPreference = $prevEap
    }
}

if ($isGitRepo) {
    $prevEap = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $branchOut = & git -C $root rev-parse --abbrev-ref HEAD 2>$null
        if ($LASTEXITCODE -eq 0) {
            $gitBranch = "$branchOut".Trim()
        }
        $statusOut = @(& git -C $root status --porcelain 2>$null)
        if ($LASTEXITCODE -eq 0) {
            $gitDirtyCount = @($statusOut | Where-Object { -not [string]::IsNullOrWhiteSpace($_) }).Count
        }
    } catch {
        # git niet beschikbaar
    } finally {
        $ErrorActionPreference = $prevEap
    }
}

# 2. Project- & .NET-detectie
$slnFiles = @(Find-FilesSafe -baseRoot $root -filter '*.sln' -maxDepth 2 | ForEach-Object { Get-RelativeUnixPath $_.FullName $root })
$csprojInfos = @(Find-FilesSafe -baseRoot $root -filter '*.csproj' -maxDepth -1)

$projects = New-Object System.Collections.Generic.List[object]
foreach ($projFile in $csprojInfos) {
    $xmlText = Get-Content -Raw -Encoding UTF8 -LiteralPath $projFile.FullName
    $projDir = $projFile.DirectoryName
    $relDir = Get-RelativeUnixPath $projDir $root
    $useWinUI = ($xmlText -match '<UseWinUI>\s*true\s*</UseWinUI>')
    $targetFramework = ''
    if ($xmlText -match '<TargetFramework>([^<]+)</TargetFramework>') {
        $targetFramework = $Matches[1].Trim()
    }
    $isNet10 = ($targetFramework -match '^net10\.0-windows')

    $manifestAttr = ''
    if ($xmlText -match '<ApplicationManifest>([^<]+)</ApplicationManifest>') {
        $manifestAttr = $Matches[1].Trim()
    }
    $defaultManifestPath = Join-Path $projDir 'app.manifest'
    $manifestPath = $null
    if (-not [string]::IsNullOrWhiteSpace($manifestAttr)) {
        $candidate = Join-Path $projDir $manifestAttr
        if (Test-Path -LiteralPath $candidate -PathType Leaf) {
            $manifestPath = $candidate
        }
    }
    if ($null -eq $manifestPath -and (Test-Path -LiteralPath $defaultManifestPath -PathType Leaf)) {
        $manifestPath = $defaultManifestPath
    }
    $hasAppManifest = ($null -ne $manifestPath)

    $projects.Add([pscustomobject]@{
        name            = $projFile.BaseName
        path            = Get-RelativeUnixPath $projFile.FullName $root
        fullPath        = $projFile.FullName
        projectDir      = $projDir
        projectRelDir   = $relDir
        useWinUI        = $useWinUI
        targetFramework = $targetFramework
        isNet10         = $isNet10
        hasAppManifest  = $hasAppManifest
        manifestPath    = $manifestPath
        xmlText         = $xmlText
    })
}

$primaryProject = $null
if ($projects.Count -gt 0) {
    $winuiMatch = @($projects | Where-Object { $_.useWinUI })
    if ($winuiMatch.Count -gt 0) {
        $primaryProject = $winuiMatch[0]
    } else {
        $primaryProject = $projects[0]
    }
}

# Lees .chassis.json indien aanwezig
$chassisPath = Join-Path $root '.chassis.json'
$hasChassisJson = (Test-Path -LiteralPath $chassisPath -PathType Leaf)
$chassisVersion = $null
if ($hasChassisJson) {
    try {
        $chassisObj = Get-Content -Raw -Encoding UTF8 -LiteralPath $chassisPath | ConvertFrom-Json
        $verProp = $chassisObj.PSObject.Properties['version']
        if ($null -ne $verProp -and -not [string]::IsNullOrWhiteSpace([string]$verProp.Value)) {
            $chassisVersion = ([string]$verProp.Value).Trim()
        }
    } catch {
        # ongeldige JSON wordt genegeerd bij versiedetectie
    }
}

# Lees Directory.Build.props (root of projectmap)
$propsPath = $null
$rootProps = Join-Path $root 'Directory.Build.props'
if (Test-Path -LiteralPath $rootProps -PathType Leaf) {
    $propsPath = $rootProps
} elseif ($null -ne $primaryProject) {
    $projProps = Join-Path $primaryProject.projectDir 'Directory.Build.props'
    if (Test-Path -LiteralPath $projProps -PathType Leaf) {
        $propsPath = $projProps
    }
}

$propsXml = $null
$propsVersion = $null
if ($null -ne $propsPath) {
    try {
        [xml]$propsXml = Get-Content -Raw -Encoding UTF8 -LiteralPath $propsPath
        $prefix = Get-XmlInnerText $propsXml '//*[local-name()="VersionPrefix"]'
        $suffix = Get-XmlInnerText $propsXml '//*[local-name()="VersionSuffix"]'
        if (-not [string]::IsNullOrEmpty($prefix)) {
            if (-not [string]::IsNullOrEmpty($suffix)) {
                $propsVersion = "$prefix-$suffix"
            } else {
                $propsVersion = $prefix
            }
        }
    } catch {
        $propsXml = $null
    }
}

# Versie uit primair .csproj als fallback
$csprojVersion = $null
if ($null -ne $primaryProject) {
    if ($primaryProject.xmlText -match '<Version>([^<]+)</Version>') {
        $csprojVersion = $Matches[1].Trim()
    } elseif ($primaryProject.xmlText -match '<VersionPrefix>([^<]+)</VersionPrefix>') {
        $prefix = $Matches[1].Trim()
        $suffix = ''
        if ($primaryProject.xmlText -match '<VersionSuffix>([^<]+)</VersionSuffix>') {
            $suffix = $Matches[1].Trim()
        }
        if (-not [string]::IsNullOrEmpty($suffix)) {
            $csprojVersion = "$prefix-$suffix"
        } else {
            $csprojVersion = $prefix
        }
    }
}

$detectedVersion = $null
if (-not [string]::IsNullOrEmpty($chassisVersion)) {
    $detectedVersion = $chassisVersion
} elseif (-not [string]::IsNullOrEmpty($propsVersion)) {
    $detectedVersion = $propsVersion
} elseif (-not [string]::IsNullOrEmpty($csprojVersion)) {
    $detectedVersion = $csprojVersion
}

# 3. Oude AI-regels & standaarden
$legacyCandidates = @(
    '.cursorrules',
    '.cursor\rules',
    '.windsurfrules',
    '.clinerules',
    'CLAUDE.md',
    '.github\copilot-instructions.md',
    '.agent',
    '.antigravity',
    'RULES.md',
    '.aider.conf.yml',
    '.roo',
    '.roorules'
)

$legacyRuleFiles = New-Object System.Collections.Generic.List[string]
foreach ($rel in $legacyCandidates) {
    $full = Join-Path $root $rel
    if (Test-Path -LiteralPath $full) {
        $legacyRuleFiles.Add(($rel -replace '\\', '/'))
    }
}

$agentsPath = Join-Path $root 'AGENTS.md'
$existingAgentsMd = (Test-Path -LiteralPath $agentsPath -PathType Leaf)
$agentsMdIsChassis = $false
if ($existingAgentsMd) {
    $agentsContent = Get-Content -Raw -Encoding UTF8 -LiteralPath $agentsPath
    if ($agentsContent -match 'Chassis-plugin|\.chassis\.json|Actieve Chassis-regels') {
        $agentsMdIsChassis = $true
    }
}

# 4. Build- & AV-conflicten
$buildIssues = New-Object System.Collections.Generic.List[string]
if ($null -eq $primaryProject) {
    $buildIssues.Add('Geen .csproj-bestand gevonden.')
} else {
    $px = $primaryProject.xmlText
    if ($px -match '<PublishSingleFile>\s*true\s*</PublishSingleFile>') {
        $buildIssues.Add("$($primaryProject.name).csproj: verboden instelling PublishSingleFile=true.")
    }
    if ($px -match '<EnableCompressionInSingleFile>\s*true\s*</EnableCompressionInSingleFile>') {
        $buildIssues.Add("$($primaryProject.name).csproj: verboden instelling EnableCompressionInSingleFile=true.")
    }
    if ($px -notmatch '<WindowsPackageType>\s*None\s*</WindowsPackageType>') {
        $buildIssues.Add("$($primaryProject.name).csproj: WindowsPackageType=None ontbreekt of wijkt af.")
    }
    if ($px -notmatch '<SelfContained>\s*true\s*</SelfContained>') {
        $buildIssues.Add("$($primaryProject.name).csproj: SelfContained=true ontbreekt of wijkt af.")
    }
    if ($px -notmatch '<WindowsAppSDKSelfContained>\s*true\s*</WindowsAppSDKSelfContained>') {
        $buildIssues.Add("$($primaryProject.name).csproj: WindowsAppSDKSelfContained=true ontbreekt of wijkt af.")
    }

    if ($null -eq $propsPath) {
        $buildIssues.Add('Directory.Build.props ontbreekt (nodig voor centrale SemVer en PE-metadata).')
    } elseif ($null -eq $propsXml) {
        $buildIssues.Add('Directory.Build.props kan niet als geldige XML worden gelezen.')
    } else {
        $missingMeta = New-Object System.Collections.Generic.List[string]
        foreach ($metaField in @('Product', 'Description', 'Authors', 'Copyright')) {
            $val = Get-XmlInnerText $propsXml "//*[local-name()='$metaField']"
            if ([string]::IsNullOrEmpty($val)) {
                $missingMeta.Add($metaField)
            }
        }
        if ($missingMeta.Count -gt 0) {
            $buildIssues.Add("Directory.Build.props: ontbrekende PE-metadata: $($missingMeta -join ', ').")
        }
    }

    if (-not $primaryProject.hasAppManifest) {
        $buildIssues.Add('app.manifest ontbreekt.')
    } else {
        $manifestText = Get-Content -Raw -Encoding UTF8 -LiteralPath $primaryProject.manifestPath
        if ($manifestText -notmatch 'asInvoker') {
            $buildIssues.Add('app.manifest: requestedExecutionLevel asInvoker ontbreekt.')
        }
        if ($manifestText -notmatch 'PerMonitorV2') {
            $buildIssues.Add('app.manifest: dpiAwareness PerMonitorV2 ontbreekt.')
        }
    }
}

# 5. Licentie & documentatie
$licensePath = Join-Path $root 'LICENSE'
$hasLicense = (Test-Path -LiteralPath $licensePath -PathType Leaf)
$detectedLicense = $null
if ($hasLicense) {
    $licText = Get-Content -Raw -Encoding UTF8 -LiteralPath $licensePath
    if ($licText -match 'GNU GENERAL PUBLIC LICENSE|GPLv3|GPL-3\.0') {
        $detectedLicense = 'GPL-3.0-or-later'
    } elseif ($licText -match 'MIT License|Permission is hereby granted, free of charge') {
        $detectedLicense = 'MIT'
    } elseif ($licText -match 'Apache License') {
        $detectedLicense = 'Apache-2.0'
    } elseif ($licText -match 'NonCommercial|CC BY-NC|CC-BY-NC') {
        $detectedLicense = 'CC-BY-NC-SA-4.0'
    } elseif ($licText -match 'Creative Commons|CC BY') {
        $detectedLicense = 'CC-BY-SA-4.0'
    } else {
        $detectedLicense = 'Onbekend'
    }
}

$hasChangelogMd = (Test-Path -LiteralPath (Join-Path $root 'CHANGELOG.md') -PathType Leaf)
$readmePath = Join-Path $root 'README.md'
$hasReadmeMd = (Test-Path -LiteralPath $readmePath -PathType Leaf)
$readmeHasAiDisclaimer = $false
if ($hasReadmeMd) {
    $readmeText = Get-Content -Raw -Encoding UTF8 -LiteralPath $readmePath
    if ($readmeText -match '> \[!IMPORTANT\]') {
        $readmeHasAiDisclaimer = $true
    }
}

# 6. Chassis-shell & componenten (relatief t.o.v. primaire projectmap)
$requiredComponents = @(
    'Data/changelog.json',
    'Data/faq.json',
    'Themes/ChassisTheme.xaml',
    'Services/AppPaths.cs',
    'Services/SettingsService.cs',
    'Services/ThemeService.cs',
    'Services/WindowStateService.cs',
    'Services/ContentService.cs',
    'Views/KnowledgeChangelogPage.xaml',
    'Views/SettingsPage.xaml'
)

$presentComponents = New-Object System.Collections.Generic.List[string]
$missingComponents = New-Object System.Collections.Generic.List[string]
$hasNavigationView = $false
$hasMicaBaseAlt = $false
$hasCustomTitleBar = $false
$existingDomainPages = New-Object System.Collections.Generic.List[string]
$cleanupCandidatePages = New-Object System.Collections.Generic.List[string]

if ($null -ne $primaryProject) {
    $baseProjDir = $primaryProject.projectDir
    foreach ($comp in $requiredComponents) {
        $compPath = Join-Path $baseProjDir ($comp -replace '/', '\')
        if (Test-Path -LiteralPath $compPath -PathType Leaf) {
            $presentComponents.Add($comp)
        } else {
            $missingComponents.Add($comp)
        }
    }

    $mainWindowPath = Join-Path $baseProjDir 'MainWindow.xaml'
    $mainWindowCsPath = Join-Path $baseProjDir 'MainWindow.xaml.cs'
    $mwText = ''
    $mwCsText = ''
    if (Test-Path -LiteralPath $mainWindowPath -PathType Leaf) {
        $mwText = Get-Content -Raw -Encoding UTF8 -LiteralPath $mainWindowPath
        $hasNavigationView = ($mwText -match '<NavigationView\b')
        $hasMicaBaseAlt = (($mwText -match 'MicaBackdrop') -and ($mwText -match 'BaseAlt'))
    }
    if (Test-Path -LiteralPath $mainWindowCsPath -PathType Leaf) {
        $mwCsText = Get-Content -Raw -Encoding UTF8 -LiteralPath $mainWindowCsPath
    }
    $hasCustomTitleBar = (($mwText -match 'ExtendsContentIntoTitleBar|SetTitleBar|TitleBar') -or ($mwCsText -match 'ExtendsContentIntoTitleBar|SetTitleBar|TitleBar'))

    foreach ($pageFolder in @('Views', 'Pages')) {
        $folderPath = Join-Path $baseProjDir $pageFolder
        if (Test-Path -LiteralPath $folderPath -PathType Container) {
            $pageFiles = Get-ChildItem -LiteralPath $folderPath -Filter '*.xaml' -File -ErrorAction SilentlyContinue
            foreach ($pf in $pageFiles) {
                if ($pf.Name -in @('KnowledgeChangelogPage.xaml', 'SettingsPage.xaml')) {
                    continue
                }
                $relPage = "$pageFolder/$($pf.Name)"
                $existingDomainPages.Add($relPage)
                if ($pf.BaseName -match '^(About|Help|Changelog|WhatsNew)') {
                    $cleanupCandidatePages.Add($relPage)
                }
            }
        }
    }
} else {
    foreach ($comp in $requiredComponents) {
        $missingComponents.Add($comp)
    }
}

$publicProjects = @(
    foreach ($p in $projects) {
        [pscustomobject]@{
            name            = $p.name
            path            = $p.path
            projectRelDir   = $p.projectRelDir
            useWinUI        = $p.useWinUI
            targetFramework = $p.targetFramework
            isNet10         = $p.isNet10
            hasAppManifest  = $p.hasAppManifest
        }
    }
)

$alreadyConform = (
    $hasChassisJson -and
    ($null -ne $primaryProject) -and
    $primaryProject.useWinUI -and
    $primaryProject.isNet10 -and
    ($legacyRuleFiles.Count -eq 0) -and
    $agentsMdIsChassis -and
    ($buildIssues.Count -eq 0) -and
    ($missingComponents.Count -eq 0) -and
    $hasMicaBaseAlt -and
    $hasCustomTitleBar -and
    (-not $hasNavigationView)
)

$result = [pscustomobject]@{
    projectDir     = $root
    alreadyConform = $alreadyConform
    git            = [pscustomobject]@{
        isGitRepo  = $isGitRepo
        branch     = $gitBranch
        dirtyCount = $gitDirtyCount
    }
    project    = [pscustomobject]@{
        solutions       = $slnFiles
        projects        = $publicProjects
        primaryProject  = if ($null -ne $primaryProject) { $primaryProject.name } else { $null }
        primaryRelDir   = if ($null -ne $primaryProject) { $primaryProject.projectRelDir } else { $null }
        isWinUI3        = if ($null -ne $primaryProject) { $primaryProject.useWinUI } else { $false }
        targetFramework = if ($null -ne $primaryProject) { $primaryProject.targetFramework } else { $null }
        isNet10         = if ($null -ne $primaryProject) { $primaryProject.isNet10 } else { $false }
        detectedVersion = $detectedVersion
    }
    legacyRules = [pscustomobject]@{
        legacyRuleFiles   = $legacyRuleFiles.ToArray()
        existingAgentsMd  = $existingAgentsMd
        agentsMdIsChassis = $agentsMdIsChassis
    }
    buildAndAv = [pscustomobject]@{
        hasDirectoryBuildProps = ($null -ne $propsPath)
        issues                 = $buildIssues.ToArray()
    }
    docsAndLicense = [pscustomobject]@{
        hasChassisJson        = $hasChassisJson
        hasLicense            = $hasLicense
        detectedLicense       = $detectedLicense
        hasChangelogMd        = $hasChangelogMd
        hasReadmeMd           = $hasReadmeMd
        readmeHasAiDisclaimer = $readmeHasAiDisclaimer
    }
    shell = [pscustomobject]@{
        hasNavigationView     = $hasNavigationView
        hasMicaBaseAlt        = $hasMicaBaseAlt
        hasCustomTitleBar     = $hasCustomTitleBar
        presentComponents     = $presentComponents.ToArray()
        missingComponents     = $missingComponents.ToArray()
        existingDomainPages   = $existingDomainPages.ToArray()
        cleanupCandidatePages = $cleanupCandidatePages.ToArray()
    }
}

if ($AsJson) {
    $result | ConvertTo-Json -Depth 6
    exit 0
}

Write-Host "Chassis-adopt audit: $root" -ForegroundColor Cyan
$gitInfo = if ($isGitRepo) { "ja (branch=$(if ($gitBranch) { $gitBranch } else { '?' }), dirty=$gitDirtyCount)" } else { 'nee' }
Write-Host "[Git] $gitInfo" -ForegroundColor Yellow

$slnText = if ($slnFiles.Count -gt 0) { $slnFiles -join ', ' } else { 'geen' }
if ($null -ne $primaryProject) {
    $verText = if ($detectedVersion) { $detectedVersion } else { '?' }
    $tfText = if ($primaryProject.targetFramework) { $primaryProject.targetFramework } else { '?' }
    Write-Host "[Project] $($primaryProject.name) ($($primaryProject.path)) | sln=$slnText | WinUI3=$($primaryProject.useWinUI) | TFM=$tfText (.NET10=$($primaryProject.isNet10)) | ver=$verText" -ForegroundColor Yellow
} else {
    Write-Host "[Project] Geen .csproj gevonden | sln=$slnText" -ForegroundColor Yellow
}

$legacyText = if ($legacyRuleFiles.Count -gt 0) { $legacyRuleFiles -join ', ' } else { 'geen' }
$agentsText = if ($existingAgentsMd) { if ($agentsMdIsChassis) { 'Chassis' } else { 'niet-Chassis' } } else { 'ontbreekt' }
Write-Host "[AI-regels] verwijderen: $legacyText | AGENTS.md: $agentsText" -ForegroundColor Yellow

if ($buildIssues.Count -gt 0) {
    Write-Host "[Build & AV]" -ForegroundColor Yellow
    foreach ($issue in $buildIssues) {
        Write-Host "  - $issue"
    }
} else {
    Write-Host "[Build & AV] OK" -ForegroundColor Yellow
}

$readmeText = if ($hasReadmeMd) { if ($readmeHasAiDisclaimer) { 'ja (met AI-disclaimer)' } else { 'ja (zonder AI-disclaimer)' } } else { 'nee' }
$licLabel = if ($hasLicense) { "ja ($detectedLicense)" } else { 'nee' }
Write-Host "[Docs & Licentie] .chassis.json=$hasChassisJson | LICENSE=$licLabel | CHANGELOG.md=$hasChangelogMd | README.md=$readmeText" -ForegroundColor Yellow

$missingText = if ($missingComponents.Count -gt 0) { $missingComponents -join ', ' } else { 'geen' }
$domainItems = foreach ($dp in $existingDomainPages) {
    if ($cleanupCandidatePages -contains $dp) { "$dp (opruimen?)" } else { $dp }
}
$domainText = if ($domainItems) { ($domainItems -join ', ') } else { 'geen' }
Write-Host "[Shell] NavView=$hasNavigationView | MicaBaseAlt=$hasMicaBaseAlt | CustomTitleBar=$hasCustomTitleBar | componenten=$($presentComponents.Count)/$($requiredComponents.Count)" -ForegroundColor Yellow
if ($missingComponents.Count -gt 0) { Write-Host "  Ontbrekend: $missingText" }
if ($existingDomainPages.Count -gt 0) { Write-Host "  Domeinpagina's: $domainText" }
if ($alreadyConform) {
    Write-Host "[Status] ALREADY_CONFORM" -ForegroundColor Green
} else {
    Write-Host "[Status] NEEDS_ADOPTION" -ForegroundColor Yellow
}
exit 0
