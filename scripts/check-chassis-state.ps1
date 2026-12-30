<#
.SYNOPSIS
    Compacte preflight- en idempotentiecheck voor Chassis-commando's (winui3 en generic).
#>
[CmdletBinding()]
param(
    [string]$ProjectDir = (Get-Location).Path,
    [switch]$IncludeChanges,
    [switch]$AsJson
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if (-not (Test-Path -LiteralPath $ProjectDir -PathType Container)) {
    [pscustomobject]@{
        projectDir = [System.IO.Path]::GetFullPath($ProjectDir)
        exists     = $false
        nonEmpty   = $false
    } | ForEach-Object {
        if ($AsJson) { $_ | ConvertTo-Json -Depth 4; exit 0 }
        Write-Host "[Project] exists=nee | nonEmpty=nee | path=$($_.projectDir)" -ForegroundColor Yellow
        exit 0
    }
}

$root = [System.IO.Path]::GetFullPath($ProjectDir)
$ignoredDirs = @('bin', 'obj', 'publish', '.git', '.vs', 'node_modules', '.next', '.nuxt', 'dist', 'build', 'coverage', '.venv', 'venv', 'target', 'out')

function Get-JsonProp($obj, [string]$name, $default = $null) {
    if ($null -eq $obj) { return $default }
    $prop = $obj.PSObject.Properties[$name]
    if ($null -ne $prop -and $null -ne $prop.Value) { return $prop.Value }
    return $default
}

function Get-RelUnixPath([string]$fullPath, [string]$baseRoot) {
    $normRoot = $baseRoot.TrimEnd('\', '/')
    $normPath = $fullPath.TrimEnd('\', '/')
    if ($normPath.Equals($normRoot, [System.StringComparison]::OrdinalIgnoreCase)) { return '.' }
    if ($normPath.StartsWith($normRoot, [System.StringComparison]::OrdinalIgnoreCase)) {
        return ($normPath.Substring($normRoot.Length).TrimStart('\', '/') -replace '\\', '/')
    }
    return ($fullPath -replace '\\', '/')
}

function Find-FilesSafe([string]$baseRoot, [string[]]$patterns, [int]$maxDepth = -1) {
    $results = New-Object System.Collections.Generic.List[System.IO.FileInfo]
    $queue = New-Object System.Collections.Generic.Queue[object]
    $queue.Enqueue(@{ Path = $baseRoot; Depth = 0 })

    while ($queue.Count -gt 0) {
        $item = $queue.Dequeue()
        $currentDir = $item.Path
        $depth = $item.Depth

        try {
            $files = Get-ChildItem -LiteralPath $currentDir -File -Force -ErrorAction SilentlyContinue
            foreach ($f in $files) {
                foreach ($pat in $patterns) {
                    if ($f.Name -like $pat) {
                        $results.Add($f)
                        break
                    }
                }
            }
        } catch { }

        if ($maxDepth -ge 0 -and $depth -ge $maxDepth) { continue }

        try {
            $dirs = Get-ChildItem -LiteralPath $currentDir -Directory -Force -ErrorAction SilentlyContinue
            foreach ($d in $dirs) {
                if ($ignoredDirs -contains $d.Name.ToLowerInvariant()) { continue }
                $queue.Enqueue(@{ Path = $d.FullName; Depth = $depth + 1 })
            }
        } catch { }
    }
    return $results
}

function Invoke-GitSafe([string[]]$gitArgs) {
    $prevEap = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $out = @(& git -C $root @gitArgs 2>$null)
        return [pscustomobject]@{
            ExitCode = $LASTEXITCODE
            Output   = $out
        }
    } catch {
        return [pscustomobject]@{
            ExitCode = 1
            Output   = @()
        }
    } finally {
        $ErrorActionPreference = $prevEap
    }
}

# 0. Eigen Chassis-pluginversie
$pluginVer = ''
$pluginManifestPath = Join-Path (Split-Path -Parent $PSScriptRoot) 'plugin.json'
if (Test-Path -LiteralPath $pluginManifestPath -PathType Leaf) {
    try {
        $pmObj = Get-Content -Raw -Encoding UTF8 -LiteralPath $pluginManifestPath | ConvertFrom-Json
        $pluginVer = ([string](Get-JsonProp $pmObj 'version' '')).Trim()
    } catch { }
}

# 1. Project, .chassis.json & nonEmpty
$nonEmpty = (@(Get-ChildItem -LiteralPath $root -Force -ErrorAction SilentlyContinue).Count -gt 0)
$chassisPath = Join-Path $root '.chassis.json'
$hasChassisJson = (Test-Path -LiteralPath $chassisPath -PathType Leaf)
$chassis = $null
$chassisVersion = ''
$licenseId = ''
$rawType = ''
$readmeLanguages = @()
$readmeLangsLabel = 'onbekend'
$recipes = New-Object System.Collections.Generic.List[string]
$duplicateRecipes = New-Object System.Collections.Generic.List[string]
$dataFiles = $null

if ($hasChassisJson) {
    try {
        $chassis = Get-Content -Raw -Encoding UTF8 -LiteralPath $chassisPath | ConvertFrom-Json
        $chassisVersion = ([string](Get-JsonProp $chassis 'version' '')).Trim()
        $licenseId = ([string](Get-JsonProp $chassis 'license' '')).Trim()
        $rawType = ([string](Get-JsonProp $chassis 'projectType' '')).Trim()
        $dataFiles = Get-JsonProp $chassis 'dataFiles' $null
        $rawLangs = Get-JsonProp $chassis 'readmeLanguages' $null
        if ($null -ne $rawLangs) {
            $readmeLanguages = @($rawLangs | ForEach-Object { ([string]$_).Trim().ToLowerInvariant() } | Where-Object { $_ })
            if ($readmeLanguages.Count -gt 0) {
                $readmeLangsLabel = $readmeLanguages -join ','
            }
        }

        $seenRec = New-Object System.Collections.Generic.HashSet[string]([System.StringComparer]::OrdinalIgnoreCase)
        $rawRec = Get-JsonProp $chassis 'recipes' @()
        if ($null -ne $rawRec) {
            foreach ($r in @($rawRec)) {
                $rid = ([string]$r).Trim()
                if ([string]::IsNullOrWhiteSpace($rid)) { continue }
                if (-not $seenRec.Add($rid)) {
                    if ($duplicateRecipes -notcontains $rid) { $duplicateRecipes.Add($rid) }
                } else {
                    $recipes.Add($rid)
                }
            }
        }
    } catch {
        $chassis = $null
    }
}

$csprojFiles = @(Find-FilesSafe -baseRoot $root -patterns @('*.csproj'))
$primaryCsproj = $null
$primaryCsprojText = ''
foreach ($cf in $csprojFiles) {
    $txt = Get-Content -Raw -Encoding UTF8 -LiteralPath $cf.FullName
    if ($txt -match '<UseWinUI>\s*true\s*</UseWinUI>') {
        $primaryCsproj = $cf
        $primaryCsprojText = $txt
        break
    }
}
if ($null -eq $primaryCsproj -and $csprojFiles.Count -gt 0) {
    $primaryCsproj = $csprojFiles[0]
    $primaryCsprojText = Get-Content -Raw -Encoding UTF8 -LiteralPath $primaryCsproj.FullName
}
$hasWinUiCsproj = ($null -ne $primaryCsproj -and $primaryCsprojText -match '<UseWinUI>\s*true\s*</UseWinUI>')

$projectType = 'generic'
if ($rawType -eq 'winui3') {
    $projectType = 'winui3'
} elseif ($rawType -eq 'generic') {
    $projectType = 'generic'
} elseif ($hasWinUiCsproj) {
    $projectType = 'winui3'
} elseif ($hasChassisJson -and [string]::IsNullOrWhiteSpace($rawType)) {
    $projectType = 'winui3'
}

if ($projectType -eq 'winui3' -and [string]::IsNullOrWhiteSpace($licenseId)) {
    $licenseId = 'GPL-3.0-or-later'
}

# 2. AGENTS.md (## Actieve Chassis-regels)
$agentsPath = Join-Path $root 'AGENTS.md'
$hasAgentsSection = $false
$agentRuleTitles = New-Object System.Collections.Generic.List[string]
$duplicateAgentRules = New-Object System.Collections.Generic.List[string]
if (Test-Path -LiteralPath $agentsPath -PathType Leaf) {
    $agentsLines = Get-Content -Encoding UTF8 -LiteralPath $agentsPath
    $inSection = $false
    $seenTitles = New-Object System.Collections.Generic.HashSet[string]([System.StringComparer]::OrdinalIgnoreCase)
    foreach ($line in $agentsLines) {
        if ($line -match '^\s*##\s+Actieve Chassis-regels\b') {
            $inSection = $true
            $hasAgentsSection = $true
            continue
        }
        if ($inSection -and $line -match '^\s*##\s+') {
            break
        }
        if ($inSection -and $line -match '^\s*-\s+\*\*([^*:]+?):?\*\*') {
            $title = $Matches[1].Trim().TrimEnd(':')
            if (-not $seenTitles.Add($title)) {
                if ($duplicateAgentRules -notcontains $title) { $duplicateAgentRules.Add($title) }
            } else {
                $agentRuleTitles.Add($title)
            }
        }
    }
}

function Test-AgentRule([string]$keyword) {
    foreach ($t in $agentRuleTitles) {
        if ($t -match [regex]::Escape($keyword)) { return $true }
    }
    return $false
}

# 3. Git-status
$hasGitDir = (Test-Path -LiteralPath (Join-Path $root '.git'))
$isGitRepo = $hasGitDir
if (-not $isGitRepo) {
    $gitRes = Invoke-GitSafe @('rev-parse', '--is-inside-work-tree')
    if ($gitRes.ExitCode -eq 0 -and $gitRes.Output.Count -gt 0 -and "$($gitRes.Output[0])".Trim() -eq 'true') {
        $isGitRepo = $true
    }
}

$gitClean = $true
$remoteUrl = 'geen'
$dirtyFiles = New-Object System.Collections.Generic.List[string]
$dirtyStatusLines = New-Object System.Collections.Generic.List[string]
if ($isGitRepo) {
    $st = Invoke-GitSafe @('status', '--porcelain')
    if ($st.ExitCode -eq 0) {
        foreach ($line in $st.Output) {
            if ([string]::IsNullOrWhiteSpace($line)) { continue }
            $gitClean = $false
            $dirtyStatusLines.Add($line)
            if ($line.Length -gt 3) {
                $rawPath = $line.Substring(3).Trim()
                if ($rawPath -match ' -> (.+)$') { $rawPath = $Matches[1].Trim() }
                $rawPath = $rawPath.Trim('"') -replace '\\', '/'
                $dirtyFiles.Add($rawPath)
            }
        }
    }
    $rmOut = Invoke-GitSafe @('remote', 'get-url', 'origin')
    if ($rmOut.ExitCode -eq 0 -and $rmOut.Output.Count -gt 0 -and -not [string]::IsNullOrWhiteSpace("$($rmOut.Output[0])")) {
        $u = "$($rmOut.Output[0])".Trim()
        if ($u -match '^git@github\.com:(.+?)(?:\.git)?$') {
            $u = "https://github.com/$($Matches[1])"
        } elseif ($u -match '^ssh://git@github\.com/(.+?)(?:\.git)?$') {
            $u = "https://github.com/$($Matches[1])"
        } elseif ($u -match '\.git$') {
            $u = $u.Substring(0, $u.Length - 4)
        }
        $remoteUrl = $u
    }
}

# 4. Versiebestand & manifest-versie
$manifestPath = $null
$manifestVersion = ''
$primaryDir = if ($null -ne $primaryCsproj) { $primaryCsproj.DirectoryName } else { $null }

$propsCandidates = @(Join-Path $root 'Directory.Build.props')
if ($null -ne $primaryDir) { $propsCandidates += (Join-Path $primaryDir 'Directory.Build.props') }
foreach ($pc in $propsCandidates) {
    if (Test-Path -LiteralPath $pc -PathType Leaf) {
        $manifestPath = $pc
        try {
            [xml]$px = Get-Content -Raw -Encoding UTF8 -LiteralPath $pc
            $prefNode = $px.SelectSingleNode('//*[local-name()="VersionPrefix"]')
            $suffNode = $px.SelectSingleNode('//*[local-name()="VersionSuffix"]')
            $pref = if ($null -ne $prefNode) { $prefNode.InnerText.Trim() } else { '' }
            $suff = if ($null -ne $suffNode) { $suffNode.InnerText.Trim() } else { '' }
            if ($pref) { $manifestVersion = if ($suff) { "$pref-$suff" } else { $pref } }
        } catch { }
        break
    }
}

if ($null -eq $manifestPath) {
    $pkgPath = Join-Path $root 'package.json'
    $pyPath = Join-Path $root 'pyproject.toml'
    $cargoPath = Join-Path $root 'Cargo.toml'
    $verFile = Join-Path $root 'VERSION'
    $pluginJson = Join-Path $root 'plugin.json'

    if (Test-Path -LiteralPath $pkgPath -PathType Leaf) {
        $manifestPath = $pkgPath
        try { $manifestVersion = ([string](Get-JsonProp (Get-Content -Raw -Encoding UTF8 -LiteralPath $pkgPath | ConvertFrom-Json) 'version' '')).Trim() } catch { }
    } elseif (Test-Path -LiteralPath $pyPath -PathType Leaf) {
        $manifestPath = $pyPath
        $t = Get-Content -Raw -Encoding UTF8 -LiteralPath $pyPath
        if ($t -match '(?m)^version\s*=\s*"([^"]+)"') { $manifestVersion = $Matches[1].Trim() }
    } elseif (Test-Path -LiteralPath $cargoPath -PathType Leaf) {
        $manifestPath = $cargoPath
        $t = Get-Content -Raw -Encoding UTF8 -LiteralPath $cargoPath
        if ($t -match '(?m)^version\s*=\s*"([^"]+)"') { $manifestVersion = $Matches[1].Trim() }
    } elseif (Test-Path -LiteralPath $verFile -PathType Leaf) {
        $manifestPath = $verFile
        $manifestVersion = (Get-Content -Raw -Encoding UTF8 -LiteralPath $verFile).Trim().TrimStart('v')
    } elseif (Test-Path -LiteralPath $pluginJson -PathType Leaf) {
        $manifestPath = $pluginJson
        try { $manifestVersion = ([string](Get-JsonProp (Get-Content -Raw -Encoding UTF8 -LiteralPath $pluginJson | ConvertFrom-Json) 'version' '')).Trim() } catch { }
    }
}

$activeVersion = if ($chassisVersion) { $chassisVersion } elseif ($manifestVersion) { $manifestVersion } else { '' }

# 5. Changelog, FAQ en README
$changelogPath = $null
$changelogRel = ''
$changelogVersion = ''
$clPropRel = ([string](Get-JsonProp $dataFiles 'changelog' '')).Trim()
if ($clPropRel) {
    $cand = Join-Path $root ($clPropRel -replace '/', '\')
    if (Test-Path -LiteralPath $cand -PathType Leaf) { $changelogPath = $cand }
}
if ($null -eq $changelogPath -and $projectType -eq 'winui3') {
    $foundCl = @(Find-FilesSafe -baseRoot $root -patterns @('changelog.json'))
    if ($foundCl.Count -gt 0) { $changelogPath = $foundCl[0].FullName }
}
if ($null -eq $changelogPath) {
    $mdCl = Join-Path $root 'CHANGELOG.md'
    if (Test-Path -LiteralPath $mdCl -PathType Leaf) { $changelogPath = $mdCl }
}
if ($null -ne $changelogPath) {
    $changelogRel = Get-RelUnixPath $changelogPath $root
    if ($changelogPath.EndsWith('.json', [System.StringComparison]::OrdinalIgnoreCase)) {
        try {
            $clObj = Get-Content -Raw -Encoding UTF8 -LiteralPath $changelogPath | ConvertFrom-Json
            $rels = Get-JsonProp $clObj 'releases' $null
            if ($null -ne $rels -and @($rels).Count -gt 0) {
                $changelogVersion = ([string](Get-JsonProp @($rels)[0] 'version' '')).Trim().TrimStart('v')
            }
        } catch { }
    } else {
        $clText = Get-Content -Raw -Encoding UTF8 -LiteralPath $changelogPath
        if ($clText -match '(?m)^##\s+\[?v?(\d+\.\d+\.\d+(-[0-9A-Za-z.-]+)?)\]?') {
            $changelogVersion = $Matches[1].Trim()
        }
    }
}

$faqPath = $null
$faqRel = ''
$faqCount = 0
$domainViewCount = 0
if ($projectType -eq 'winui3') {
    $faqPropRel = ([string](Get-JsonProp $dataFiles 'faq' '')).Trim()
    if ($faqPropRel) {
        $cand = Join-Path $root ($faqPropRel -replace '/', '\')
        if (Test-Path -LiteralPath $cand -PathType Leaf) { $faqPath = $cand }
    }
    if ($null -eq $faqPath) {
        $foundFaq = @(Find-FilesSafe -baseRoot $root -patterns @('faq.json'))
        if ($foundFaq.Count -gt 0) { $faqPath = $foundFaq[0].FullName }
    }
    if ($null -ne $faqPath) {
        $faqRel = Get-RelUnixPath $faqPath $root
        try {
            $faqObj = Get-Content -Raw -Encoding UTF8 -LiteralPath $faqPath | ConvertFrom-Json
            $arts = Get-JsonProp $faqObj 'articles' $null
            if ($null -ne $arts) { $faqCount = @($arts).Count }
        } catch { }
    }
    if ($null -ne $primaryDir) {
        $viewsDir = Join-Path $primaryDir 'Views'
        if (Test-Path -LiteralPath $viewsDir -PathType Container) {
            $domainViewCount = @(Get-ChildItem -LiteralPath $viewsDir -Filter '*.xaml' -File -ErrorAction SilentlyContinue | Where-Object {
                $_.Name -notin @('KnowledgeChangelogPage.xaml', 'SettingsPage.xaml')
            }).Count
        }
    }
}

$readmePath = Join-Path $root 'README.md'
$hasReadme = (Test-Path -LiteralPath $readmePath -PathType Leaf)
$readmeHasDisclaimer = $false
$readmeVerMatch = 'n.v.t.'
if ($hasReadme) {
    $readmeText = Get-Content -Raw -Encoding UTF8 -LiteralPath $readmePath
    $readmeHasDisclaimer = ($readmeText -match '> \[!IMPORTANT\]')
    if ($activeVersion) {
        $badgePat = "(?i)(versie|version)-$([regex]::Escape($activeVersion))-"
        $readmeVerMatch = if ($readmeText -match $badgePat) { 'ja' } else { 'nee' }
    }
}

$readmeEnPath = Join-Path $root 'README.en.md'
$hasReadmeEn = (Test-Path -LiteralPath $readmeEnPath -PathType Leaf)
$trackReadmeEn = ($hasReadmeEn -or ($readmeLanguages -contains 'en'))
$readmeEnHasDisclaimer = $false
$readmeEnVerMatch = 'n.v.t.'
if ($hasReadmeEn) {
    $readmeEnText = Get-Content -Raw -Encoding UTF8 -LiteralPath $readmeEnPath
    $readmeEnHasDisclaimer = ($readmeEnText -match '> \[!IMPORTANT\]')
    if ($activeVersion) {
        $badgePatEn = "(?i)(versie|version)-$([regex]::Escape($activeVersion))-"
        $readmeEnVerMatch = if ($readmeEnText -match $badgePatEn) { 'ja' } else { 'nee' }
    }
}

# Versie-synchronisatie
$verSync = 'n.v.t.'
$knownVers = New-Object System.Collections.Generic.List[string]
if ($chassisVersion) { $knownVers.Add($chassisVersion) }
if ($manifestVersion) { $knownVers.Add($manifestVersion) }
if ($changelogVersion) { $knownVers.Add($changelogVersion) }
if ($knownVers.Count -ge 2) {
    $uniqueVers = @($knownVers | Sort-Object -Unique)
    $verSync = if ($uniqueVers.Count -eq 1) { 'ja' } else { 'nee' }
} elseif ($knownVers.Count -eq 1) {
    $verSync = 'ja'
}

# 6. Git delta's
$changelogCommits = $null
$changelogDirtyOther = $false
$lastClHash = ''
$kbUiCommits = $null
$kbUiDirty = $false
$readmeCommits = $null
$readmeEnCommits = $null
$changeLogLines = New-Object System.Collections.Generic.List[string]

if ($isGitRepo) {
    if ($changelogRel) {
        $lastCl = Invoke-GitSafe @('log', '-n', '1', '--format=%H', '--', $changelogRel)
        if ($lastCl.ExitCode -eq 0 -and $lastCl.Output.Count -gt 0 -and -not [string]::IsNullOrWhiteSpace("$($lastCl.Output[0])")) {
            $lastClHash = "$($lastCl.Output[0])".Trim()
            $cnt = Invoke-GitSafe @('rev-list', '--count', "$lastClHash..HEAD")
            if ($cnt.ExitCode -eq 0 -and $cnt.Output.Count -gt 0) {
                $changelogCommits = [int]("$($cnt.Output[0])".Trim())
            }
        }
        $changelogDirtyOther = (@($dirtyFiles | Where-Object { $_ -ne $changelogRel }).Count -gt 0)
    }

    if ($IncludeChanges) {
        $logArgs = if ($lastClHash) {
            @('log', "$lastClHash..HEAD", '--oneline', '-n', '20')
        } else {
            @('log', '--oneline', '-n', '10')
        }
        $logOut = Invoke-GitSafe $logArgs
        if ($logOut.ExitCode -eq 0) {
            foreach ($ll in $logOut.Output) {
                if (-not [string]::IsNullOrWhiteSpace($ll)) { $changeLogLines.Add("$ll".Trim()) }
            }
        }
    }

    if ($projectType -eq 'winui3' -and $faqRel -and $null -ne $primaryDir) {
        $uiPaths = New-Object System.Collections.Generic.List[string]
        foreach ($relSub in @('MainWindow.xaml', 'MainWindow.xaml.cs', 'Views', 'Models/AppSettings.cs')) {
            $fullSub = Join-Path $primaryDir ($relSub -replace '/', '\')
            if (Test-Path -LiteralPath $fullSub) {
                $uiPaths.Add((Get-RelUnixPath $fullSub $root))
            }
        }
        if ($uiPaths.Count -gt 0) {
            $lastFaq = Invoke-GitSafe @('log', '-n', '1', '--format=%H', '--', $faqRel)
            if ($lastFaq.ExitCode -eq 0 -and $lastFaq.Output.Count -gt 0 -and -not [string]::IsNullOrWhiteSpace("$($lastFaq.Output[0])")) {
                $hash = "$($lastFaq.Output[0])".Trim()
                $logArgs = @('rev-list', '--count', "$hash..HEAD", '--') + $uiPaths.ToArray()
                $cnt = Invoke-GitSafe $logArgs
                if ($cnt.ExitCode -eq 0 -and $cnt.Output.Count -gt 0) {
                    $kbUiCommits = [int]("$($cnt.Output[0])".Trim())
                }
            }
            foreach ($df in $dirtyFiles) {
                foreach ($up in $uiPaths) {
                    if ($df -eq $up -or $df.StartsWith("$up/")) {
                        $kbUiDirty = $true
                        break
                    }
                }
                if ($kbUiDirty) { break }
            }
        }
    }

    if ($hasReadme) {
        $lastRm = Invoke-GitSafe @('log', '-n', '1', '--format=%H', '--', 'README.md')
        if ($lastRm.ExitCode -eq 0 -and $lastRm.Output.Count -gt 0 -and -not [string]::IsNullOrWhiteSpace("$($lastRm.Output[0])")) {
            $hash = "$($lastRm.Output[0])".Trim()
            $cnt = Invoke-GitSafe @('rev-list', '--count', "$hash..HEAD")
            if ($cnt.ExitCode -eq 0 -and $cnt.Output.Count -gt 0) {
                $readmeCommits = [int]("$($cnt.Output[0])".Trim())
            }
        }
    }

    if ($hasReadmeEn) {
        $lastRmEn = Invoke-GitSafe @('log', '-n', '1', '--format=%H', '--', 'README.en.md')
        if ($lastRmEn.ExitCode -eq 0 -and $lastRmEn.Output.Count -gt 0 -and -not [string]::IsNullOrWhiteSpace("$($lastRmEn.Output[0])")) {
            $hash = "$($lastRmEn.Output[0])".Trim()
            $cnt = Invoke-GitSafe @('rev-list', '--count', "$hash..HEAD")
            if ($cnt.ExitCode -eq 0 -and $cnt.Output.Count -gt 0) {
                $readmeEnCommits = [int]("$($cnt.Output[0])".Trim())
            }
        }
    }
}

# 7. Receptstatus (ACTIVE / PARTIAL / NONE)
$recipeStates = New-Object System.Collections.Generic.List[object]

function Add-RecipeState([string]$id, [string]$label, [hashtable]$checks, [bool]$ForceNone = $false) {
    $present = 0
    $missing = New-Object System.Collections.Generic.List[string]
    foreach ($k in $checks.Keys) {
        if ($checks[$k]) { $present++ } else { $missing.Add($k) }
    }
    $status = if ($ForceNone) { 'NONE' } elseif ($missing.Count -eq 0) { 'ACTIVE' } elseif ($present -gt 0) { 'PARTIAL' } else { 'NONE' }
    $recipeStates.Add([pscustomobject]@{
        id      = $id
        label   = $label
        status  = $status
        missing = $missing.ToArray()
    })
}

function Has-Recipe([string]$id) {
    foreach ($r in $recipes) {
        if ($r.Equals($id, [System.StringComparison]::OrdinalIgnoreCase)) { return $true }
    }
    return $false
}

# Universeel: semver
$semverChecks = [ordered]@{
    'recipes'   = (Has-Recipe 'semver')
    'versie'    = ($null -ne $manifestPath)
    'changelog' = ($null -ne $changelogPath)
}
if ($projectType -eq 'generic') { $semverChecks['AGENTS'] = (Test-AgentRule 'SemVer') }
$hasSemverSignal = (Has-Recipe 'semver') -or ($null -ne $changelogPath) -or ($projectType -eq 'generic' -and (Test-AgentRule 'SemVer'))
Add-RecipeState 'semver' 'semver' $semverChecks -ForceNone (-not $hasSemverSignal)

# Universeel: git-workflow
$gitChecks = [ordered]@{
    'recipes'    = (Has-Recipe 'git-workflow')
    '.git'       = $isGitRepo
    '.gitignore' = (Test-Path -LiteralPath (Join-Path $root '.gitignore') -PathType Leaf)
}
if ($projectType -eq 'generic') { $gitChecks['AGENTS'] = (Test-AgentRule 'Git-workflow') }
Add-RecipeState 'git-workflow' 'git-workflow' $gitChecks

# Universeel: set-license
$licensePath = Join-Path $root 'LICENSE'
$hasLicenseFile = ((Test-Path -LiteralPath $licensePath -PathType Leaf) -and -not [string]::IsNullOrWhiteSpace((Get-Content -Raw -Encoding UTF8 -LiteralPath $licensePath)))
$licChecks = [ordered]@{
    'recipes' = (Has-Recipe 'set-license')
    'LICENSE' = $hasLicenseFile
    'spdx'    = (-not [string]::IsNullOrWhiteSpace($licenseId))
}
if ($projectType -eq 'generic') { $licChecks['AGENTS'] = (Test-AgentRule 'Licentie') }
$licLabel = if ($licenseId) { "set-license($licenseId)" } else { 'set-license' }
Add-RecipeState 'set-license' $licLabel $licChecks

# Universeel: feedback-button
$issueTemplateDir = Join-Path $root '.github\ISSUE_TEMPLATE'
$hasIssueTemplates = ((Test-Path -LiteralPath $issueTemplateDir -PathType Container) -and (@(Get-ChildItem -LiteralPath $issueTemplateDir -File -ErrorAction SilentlyContinue).Count -gt 0))
$hasFeedbackLink = $false
if (-not $hasIssueTemplates) {
    $srcCandidates = @(Find-FilesSafe -baseRoot $root -patterns @('*.cs', '*.xaml', '*.js', '*.ts', '*.jsx', '*.tsx', '*.html', '*.vue', '*.svelte'))
    foreach ($sf in $srcCandidates) {
        if ($sf.Length -gt 524288) { continue }
        $stxt = Get-Content -Raw -Encoding UTF8 -LiteralPath $sf.FullName
        if ($stxt -match 'issues/new') { $hasFeedbackLink = $true; break }
    }
}
Add-RecipeState 'feedback-button' 'feedback-button' ([ordered]@{
    'recipes'   = (Has-Recipe 'feedback-button')
    'template'  = ($hasIssueTemplates -or $hasFeedbackLink)
})

# Universeel: readme-structure
$rmChecks = [ordered]@{
    'recipes'    = (Has-Recipe 'readme-structure')
    'README+AI'  = ($hasReadme -and $readmeHasDisclaimer)
}
if ($projectType -eq 'generic') { $rmChecks['AGENTS'] = (Test-AgentRule 'README-structuur') }
Add-RecipeState 'readme-structure' 'readme-structure' $rmChecks

# WinUI 3 recepten
if ($projectType -eq 'winui3') {
    $hasTray = (@(Find-FilesSafe -baseRoot $root -patterns @('TrayIconService.cs')).Count -gt 0)
    Add-RecipeState 'tray-icon' 'tray-icon' ([ordered]@{
        'recipes'            = (Has-Recipe 'tray-icon')
        'TrayIconService.cs' = $hasTray
    })

    $hasStartup = (@(Find-FilesSafe -baseRoot $root -patterns @('StartupService.cs')).Count -gt 0)
    Add-RecipeState 'startup-windows' 'startup-windows' ([ordered]@{
        'recipes'           = (Has-Recipe 'startup-windows')
        'StartupService.cs' = $hasStartup
    })

    $hasAppx = (@(Find-FilesSafe -baseRoot $root -patterns @('Package.appxmanifest')).Count -gt 0)
    Add-RecipeState 'msix-store-upgrade' 'msix-store-upgrade' ([ordered]@{
        'recipes'              = (Has-Recipe 'msix-store-upgrade')
        'Package.appxmanifest' = $hasAppx
    })

    $avCsprojOk = ($null -ne $primaryCsproj -and
        $primaryCsprojText -match '<SelfContained>\s*true\s*</SelfContained>' -and
        $primaryCsprojText -match '<WindowsAppSDKSelfContained>\s*true\s*</WindowsAppSDKSelfContained>' -and
        $primaryCsprojText -notmatch '<PublishSingleFile>\s*true\s*</PublishSingleFile>' -and
        $primaryCsprojText -notmatch '<EnableCompressionInSingleFile>\s*true\s*</EnableCompressionInSingleFile>')
    $hasProps = ($null -ne $manifestPath -and $manifestPath.EndsWith('Directory.Build.props', [System.StringComparison]::OrdinalIgnoreCase))
    $hasAppManifest = (@(Find-FilesSafe -baseRoot $root -patterns @('app.manifest')).Count -gt 0)
    Add-RecipeState 'av-safe-release' 'av-safe-release' ([ordered]@{
        'recipes'               = (Has-Recipe 'av-safe-release')
        'csproj-av-veilig'      = $avCsprojOk
        'Directory.Build.props' = $hasProps
        'app.manifest'          = $hasAppManifest
    })
}

$activeList = @($recipeStates | Where-Object { $_.status -eq 'ACTIVE' })
$partialList = @($recipeStates | Where-Object { $_.status -eq 'PARTIAL' })
$noneList = @($recipeStates | Where-Object { $_.status -eq 'NONE' })

if ($AsJson) {
    $jsonObj = [ordered]@{
        projectDir      = $root
        exists          = $true
        nonEmpty        = $nonEmpty
        hasChassisJson  = $hasChassisJson
        projectType     = $projectType
        pluginVer       = $pluginVer
        version         = $activeVersion
        license         = $licenseId
        remote          = $remoteUrl
        readmeLangs     = $readmeLanguages
        git             = [pscustomobject]@{
            isGitRepo = $isGitRepo
            isClean   = $gitClean
        }
        deltas          = [pscustomobject]@{
            changelogFile       = $changelogRel
            changelogCommits    = $changelogCommits
            changelogDirtyOther = $changelogDirtyOther
            verSync             = $verSync
            faqFile             = $faqRel
            faqCount            = $faqCount
            domainViewCount     = $domainViewCount
            kbUiCommits         = $kbUiCommits
            kbUiDirty           = $kbUiDirty
            hasReadme           = $hasReadme
            readmeDisclaimer    = $readmeHasDisclaimer
            readmeVerMatch      = $readmeVerMatch
            readmeCommits       = $readmeCommits
            hasReadmeEn         = $hasReadmeEn
            readmeEnDisclaimer  = $readmeEnHasDisclaimer
            readmeEnVerMatch    = $readmeEnVerMatch
            readmeEnCommits     = $readmeEnCommits
        }
        recipes         = $recipeStates.ToArray()
        duplicates      = [pscustomobject]@{
            recipes    = $duplicateRecipes.ToArray()
            agentRules = $duplicateAgentRules.ToArray()
        }
    }
    if ($IncludeChanges) {
        $jsonObj['changes'] = [pscustomobject]@{
            commits = $changeLogLines.ToArray()
            dirty   = @($dirtyStatusLines | Select-Object -First 15)
        }
    }
    [pscustomobject]$jsonObj | ConvertTo-Json -Depth 6
    exit 0
}

# Compacte tekstoutput (~7-10 regels)
$cjStr = if ($hasChassisJson) { 'ja' } else { 'nee' }
$neStr = if ($nonEmpty) { 'ja' } else { 'nee' }
$verStr = if ($activeVersion) { $activeVersion } else { '?' }
$licStr = if ($licenseId) { $licenseId } else { 'geen' }
$gitStr = if ($isGitRepo) { "ja (clean=$(if ($gitClean) { 'ja' } else { 'nee' }))" } else { 'nee' }
$pvStr = if ($pluginVer) { $pluginVer } else { '?' }
Write-Host "[Project] type=$projectType | chassisJson=$cjStr | nonEmpty=$neStr | ver=$verStr | license=$licStr | git=$gitStr"
Write-Host "[Meta] pluginVer=$pvStr | remote=$remoteUrl | readmeLangs=$readmeLangsLabel"

$clDelta = if (-not $changelogPath) { 'ontbreekt' } elseif (-not $isGitRepo) { "$changelogRel (git=nee)" } elseif ($null -ne $changelogCommits) { "$changelogRel (+$changelogCommits commits, dirty=$(if ($changelogDirtyOther) { 'ja' } else { 'nee' }))" } else { "$changelogRel (geen commit)" }
$kbDelta = if ($projectType -ne 'winui3') { 'n.v.t.' } elseif (-not $faqPath) { 'ontbreekt' } elseif (-not $isGitRepo) { "$faqRel ($faqCount art, $domainViewCount view, git=nee)" } elseif ($null -ne $kbUiCommits) { "$faqRel ($faqCount art, $domainViewCount view, +$kbUiCommits UI-commits, dirty=$(if ($kbUiDirty) { 'ja' } else { 'nee' }))" } else { "$faqRel ($faqCount art, $domainViewCount view, geen commit)" }
$rmDelta = if (-not $hasReadme) { 'ontbreekt' } else {
    $dStr = if ($readmeHasDisclaimer) { 'ja' } else { 'nee' }
    $cStr = if ($isGitRepo -and $null -ne $readmeCommits) { ", +$readmeCommits commits" } else { '' }
    "disclaimer=$dStr, verMatch=$readmeVerMatch$cStr"
}
$rmEnPart = ''
if ($trackReadmeEn) {
    $rmEnDelta = if (-not $hasReadmeEn) { 'ontbreekt' } else {
        $deStr = if ($readmeEnHasDisclaimer) { 'ja' } else { 'nee' }
        $ceStr = if ($isGitRepo -and $null -ne $readmeEnCommits) { ", +$readmeEnCommits commits" } else { '' }
        "disclaimer=$deStr, verMatch=$readmeEnVerMatch$ceStr"
    }
    $rmEnPart = " | readmeEn=$rmEnDelta"
}
Write-Host "[Deltas] changelog=$clDelta | verSync=$verSync | kb_ui=$kbDelta | readme=$rmDelta$rmEnPart"

if ($activeList.Count -gt 0) {
    Write-Host "[Recipes ACTIVE] $(($activeList | ForEach-Object { $_.label }) -join ', ')"
}
if ($partialList.Count -gt 0) {
    $pStr = ($partialList | ForEach-Object { "$($_.label) (mist: $($_.missing -join ', '))" }) -join '; '
    Write-Host "[Recipes PARTIAL] $pStr"
}
if ($noneList.Count -gt 0) {
    Write-Host "[Recipes NONE] $(($noneList | ForEach-Object { $_.id }) -join ', ')"
}
if ($duplicateRecipes.Count -gt 0 -or $duplicateAgentRules.Count -gt 0) {
    $dupParts = New-Object System.Collections.Generic.List[string]
    if ($duplicateRecipes.Count -gt 0) { $dupParts.Add("recipes=$($duplicateRecipes -join ', ')") }
    if ($duplicateAgentRules.Count -gt 0) { $dupParts.Add("AGENTS=$($duplicateAgentRules -join ', ')") }
    Write-Host "[Duplicates] $($dupParts -join ' | ')"
}
if ($IncludeChanges -and $isGitRepo) {
    $hasAnyChange = ($changeLogLines.Count -gt 0 -or $dirtyStatusLines.Count -gt 0)
    if ($hasAnyChange) {
        Write-Host "[Changes]"
        foreach ($cl in $changeLogLines) { Write-Host "  $cl" }
        foreach ($dl in ($dirtyStatusLines | Select-Object -First 15)) { Write-Host "  dirty: $dl" }
        if ($dirtyStatusLines.Count -gt 15) {
            Write-Host "  dirty: ... en $($dirtyStatusLines.Count - 15) extra bestand(en)"
        }
    }
}
exit 0
