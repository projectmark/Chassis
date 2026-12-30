<#
.SYNOPSIS
    Kopieert deterministisch uitsluitend ontbrekende Chassis-shellbestanden naar een bestaande WinUI 3-app.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$ProjectDir,

    [Parameter(Mandatory = $true)]
    [ValidatePattern('^[A-Za-z_][A-Za-z0-9_.]*$')]
    [string]$AppName,

    [string]$DisplayName = '',

    [string]$Author = '',

    [string]$LicenseId = 'GPL-3.0-or-later',

    [string]$Version = '0.1.0',

    [string]$ProjectSubDir = ''
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$root = [System.IO.Path]::GetFullPath($ProjectDir)
if (-not (Test-Path -LiteralPath $root -PathType Container)) {
    throw "Projectmap bestaat niet: $root"
}

$pluginRoot = Split-Path -Parent $PSScriptRoot
$templateSrc = Join-Path $pluginRoot 'templates\winui3-app\src\__APP_NAME__'
if (-not (Test-Path -LiteralPath $templateSrc -PathType Container)) {
    throw "Template-bronmap niet gevonden: $templateSrc"
}

# Bepaal doelmap van het primaire WinUI 3-project
$targetProjDir = ''
if (-not [string]::IsNullOrWhiteSpace($ProjectSubDir)) {
    $targetProjDir = [System.IO.Path]::GetFullPath((Join-Path $root $ProjectSubDir))
} else {
    $ignoredDirs = @('bin', 'obj', 'publish', '.git', '.vs', 'node_modules')
    $queue = New-Object System.Collections.Generic.Queue[string]
    $queue.Enqueue($root)
    while ($queue.Count -gt 0 -and [string]::IsNullOrEmpty($targetProjDir)) {
        $dir = $queue.Dequeue()
        $csprojs = @(Get-ChildItem -LiteralPath $dir -Filter '*.csproj' -File -ErrorAction SilentlyContinue)
        foreach ($cf in $csprojs) {
            $txt = [System.IO.File]::ReadAllText($cf.FullName, [System.Text.Encoding]::UTF8)
            if ($txt -match '<UseWinUI>\s*true\s*</UseWinUI>') {
                $targetProjDir = $cf.DirectoryName
                break
            }
        }
        if (-not [string]::IsNullOrEmpty($targetProjDir)) { break }
        $subDirs = @(Get-ChildItem -LiteralPath $dir -Directory -Force -ErrorAction SilentlyContinue)
        foreach ($sd in $subDirs) {
            if ($ignoredDirs -contains $sd.Name.ToLowerInvariant()) { continue }
            $queue.Enqueue($sd.FullName)
        }
    }
}

if ([string]::IsNullOrEmpty($targetProjDir) -or -not (Test-Path -LiteralPath $targetProjDir -PathType Container)) {
    throw "Geen WinUI 3-project (<UseWinUI>true</UseWinUI>) gevonden in: $root"
}

if ([string]::IsNullOrWhiteSpace($DisplayName)) {
    $DisplayName = $AppName
}

if ([string]::IsNullOrWhiteSpace($Author)) {
    $prevEap = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $gitUser = & git -C $root config user.name 2>$null
        if ($LASTEXITCODE -eq 0 -and -not [string]::IsNullOrWhiteSpace("$gitUser")) {
            $Author = "$gitUser".Trim()
        }
    } catch { } finally {
        $ErrorActionPreference = $prevEap
    }
    if ([string]::IsNullOrWhiteSpace($Author)) {
        $Author = 'Mark Tapking'
    }
}

function Format-TokenValue([string]$value, [string]$ext, [string]$key) {
    if ($key -notin @('__DISPLAY_NAME__', '__AUTHOR__')) {
        return $value
    }
    switch ($ext) {
        { $_ -in @('.xaml', '.props', '.csproj', '.manifest', '.xml') } {
            return [System.Security.SecurityElement]::Escape($value)
        }
        '.json' {
            return ($value -replace '\\', '\\' -replace '"', '\"' -replace "`r", '\r' -replace "`n", '\n' -replace "`t", '\t')
        }
        '.cs' {
            return ($value -replace '\\', '\\' -replace '"', '\"' -replace "`r", '\r' -replace "`n", '\n' -replace "`t", '\t')
        }
        default {
            return $value
        }
    }
}

$tokens = @{
    '__APP_NAME__'     = $AppName
    '__DISPLAY_NAME__' = $DisplayName
    '__AUTHOR__'       = $Author
    '__APP_VERSION__'  = $Version
    '__YEAR__'         = (Get-Date).ToString('yyyy')
    '__RELEASE_DATE__' = (Get-Date).ToString('dd-MM-yyyy')
}

$shellFiles = @(
    'Themes/ChassisTheme.xaml',
    'Models/AppSettings.cs',
    'Models/ChangelogModels.cs',
    'Models/FaqModels.cs',
    'Services/AppPaths.cs',
    'Services/ContentService.cs',
    'Services/SettingsService.cs',
    'Services/ThemeService.cs',
    'Services/WindowStateService.cs',
    'Views/KnowledgeChangelogPage.xaml',
    'Views/KnowledgeChangelogPage.xaml.cs',
    'Views/SettingsPage.xaml',
    'Views/SettingsPage.xaml.cs',
    'Data/changelog.json',
    'Data/faq.json'
)

$assetMap = [ordered]@{
    'Assets/AppLogo.png' = (Join-Path $pluginRoot 'assets\logo.png')
    'Assets/AppIcon.ico' = (Join-Path $pluginRoot 'assets\app-icon.ico')
}

$copied = New-Object System.Collections.Generic.List[string]
$skipped = 0
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)

foreach ($rel in $shellFiles) {
    $srcPath = Join-Path $templateSrc ($rel -replace '/', '\')
    $dstPath = Join-Path $targetProjDir ($rel -replace '/', '\')
    if (Test-Path -LiteralPath $dstPath -PathType Leaf) {
        $skipped++
        continue
    }
    if (-not (Test-Path -LiteralPath $srcPath -PathType Leaf)) {
        continue
    }
    $dstParent = Split-Path -Parent $dstPath
    if (-not (Test-Path -LiteralPath $dstParent -PathType Container)) {
        New-Item -ItemType Directory -Path $dstParent -Force | Out-Null
    }
    $ext = [System.IO.Path]::GetExtension($dstPath).ToLowerInvariant()
    $content = [System.IO.File]::ReadAllText($srcPath, [System.Text.Encoding]::UTF8)
    foreach ($key in $tokens.Keys) {
        $val = Format-TokenValue -value $tokens[$key] -ext $ext -key $key
        $content = $content.Replace($key, $val)
    }
    if ($LicenseId -and $LicenseId -ne 'GPL-3.0-or-later') {
        $content = $content.Replace('GPL-3.0-or-later', $LicenseId)
    }
    [System.IO.File]::WriteAllText($dstPath, $content, $utf8NoBom)
    $copied.Add($rel)
}

foreach ($rel in $assetMap.Keys) {
    $srcPath = $assetMap[$rel]
    $dstPath = Join-Path $targetProjDir ($rel -replace '/', '\')
    if (Test-Path -LiteralPath $dstPath -PathType Leaf) {
        $skipped++
        continue
    }
    if (-not (Test-Path -LiteralPath $srcPath -PathType Leaf)) {
        continue
    }
    $dstParent = Split-Path -Parent $dstPath
    if (-not (Test-Path -LiteralPath $dstParent -PathType Container)) {
        New-Item -ItemType Directory -Path $dstParent -Force | Out-Null
    }
    Copy-Item -LiteralPath $srcPath -Destination $dstPath -Force
    $copied.Add($rel)
}

Write-Host "[OK] Gekopieerd: $($copied.Count) | Overgeslagen (bestond al): $skipped" -ForegroundColor Green
if ($copied.Count -gt 0) {
    Write-Host "  Nieuw: $($copied -join ', ')" -ForegroundColor Cyan
}
exit 0
