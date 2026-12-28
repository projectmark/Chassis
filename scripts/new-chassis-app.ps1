<#
.SYNOPSIS
    Scaffold een nieuw Windows 11 WinUI 3 (.NET 10 LTS) project vanuit de Chassis-blauwdruk.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidatePattern('^[A-Za-z][A-Za-z0-9_]*$')]
    [string]$AppName,

    [string]$DisplayName = '',

    [Parameter(Mandatory = $true)]
    [string]$TargetDir,

    [string]$Description = 'Native Windows 11 desktopapp gebouwd met Chassis.',

    [string]$Author = '',

    [ValidatePattern('^\d+\.\d+\.\d+(-[0-9A-Za-z.-]+)?$')]
    [string]$Version = '0.1.0',

    [switch]$SkipGitInit
)

$ErrorActionPreference = 'Stop'

if ([string]::IsNullOrWhiteSpace($DisplayName)) {
    $DisplayName = $AppName
}

if ([string]::IsNullOrWhiteSpace($Author)) {
    $prevEap = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $gitUser = & git config user.name 2>$null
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
    if ($key -notin @('__DISPLAY_NAME__', '__APP_DESCRIPTION__', '__AUTHOR__')) {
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

$pluginRoot = Split-Path -Parent $PSScriptRoot
$templateRoot = Join-Path $pluginRoot 'templates\winui3-app'

if (-not (Test-Path $templateRoot)) {
    throw "Chassis starter-template niet gevonden op: $templateRoot"
}

$resolvedTarget = [System.IO.Path]::GetFullPath($TargetDir)
if ((Test-Path $resolvedTarget) -and ((Get-ChildItem -Force $resolvedTarget | Measure-Object).Count -gt 0)) {
    throw "Doelmap bestaat al en is niet leeg: $resolvedTarget"
}

New-Item -ItemType Directory -Path $resolvedTarget -Force | Out-Null

# Splits SemVer in VersionPrefix + optionele VersionSuffix
$dashIndex = $Version.IndexOf('-')
if ($dashIndex -gt 0) {
    $versionCore = $Version.Substring(0, $dashIndex)
    $versionSuffix = $Version.Substring($dashIndex + 1)
} else {
    $versionCore = $Version
    $versionSuffix = ''
}

$pluginManifestPath = Join-Path $pluginRoot 'plugin.json'
$chassisVersion = ''
if (Test-Path $pluginManifestPath) {
    $pluginManifest = Get-Content -Raw -Encoding UTF8 $pluginManifestPath | ConvertFrom-Json
    $chassisVersion = [string]$pluginManifest.version
}

$tokens = @{
    '__APP_NAME__'           = $AppName
    '__DISPLAY_NAME__'       = $DisplayName
    '__APP_DESCRIPTION__'    = $Description
    '__AUTHOR__'             = $Author
    '__APP_VERSION__'        = $Version
    '__APP_VERSION_CORE__'   = $versionCore
    '__APP_VERSION_SUFFIX__' = $versionSuffix
    '__CHASSIS_VERSION__'    = $chassisVersion
    '__YEAR__'               = (Get-Date).ToString('yyyy')
    '__RELEASE_DATE__'       = (Get-Date).ToString('dd-MM-yyyy')
    '__PROJECT_GUID__'       = ([guid]::NewGuid().ToString().ToUpperInvariant())
}

$textExtensions = @(
    '.cs', '.xaml', '.csproj', '.sln', '.props', '.manifest',
    '.json', '.md', '.txt', '.gitignore', '.xml', '.ps1'
)

# Kopieer alle mappen & bestanden met naam- en tokenvervanging
$items = Get-ChildItem -Path $templateRoot -Recurse -Force
foreach ($item in $items) {
    $relative = $item.FullName.Substring($templateRoot.Length).TrimStart('\', '/')
    $mappedRelative = $relative.Replace('__APP_NAME__', $AppName)
    $destPath = Join-Path $resolvedTarget $mappedRelative

    if ($item.PSIsContainer) {
        New-Item -ItemType Directory -Path $destPath -Force | Out-Null
        continue
    }

    $destParent = Split-Path -Parent $destPath
    if (-not (Test-Path $destParent)) {
        New-Item -ItemType Directory -Path $destParent -Force | Out-Null
    }

    $ext = $item.Extension.ToLowerInvariant()
    $isText = ($textExtensions -contains $ext) -or ($item.Name -eq 'LICENSE') -or ($item.Name -eq '.gitignore') -or ($item.Name -eq '.chassis.json')

    if ($isText) {
        $content = [System.IO.File]::ReadAllText($item.FullName, [System.Text.Encoding]::UTF8)
        foreach ($key in $tokens.Keys) {
            $replacement = Format-TokenValue -value $tokens[$key] -ext $ext -key $key
            $content = $content.Replace($key, $replacement)
        }
        $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
        [System.IO.File]::WriteAllText($destPath, $content, $utf8NoBom)
    } else {
        Copy-Item -Path $item.FullName -Destination $destPath -Force
    }
}

# Kopieer root LICENSE (GPLv3) als template er nog geen bevat
$targetLicense = Join-Path $resolvedTarget 'LICENSE'
$rootLicense = Join-Path $pluginRoot 'LICENSE'
if ((-not (Test-Path $targetLicense)) -and (Test-Path $rootLicense)) {
    Copy-Item -Path $rootLicense -Destination $targetLicense -Force
}

# Kopieer gedeelde plugin-assets (logo & app-icoon) naar src\<AppName>\Assets
$targetAssetsDir = Join-Path $resolvedTarget "src\$AppName\Assets"
$assetMap = @{
    'logo.png'     = 'AppLogo.png'
    'app-icon.ico' = 'AppIcon.ico'
}
foreach ($srcName in $assetMap.Keys) {
    $srcAsset = Join-Path $pluginRoot "assets\$srcName"
    $dstAsset = Join-Path $targetAssetsDir $assetMap[$srcName]
    if ((Test-Path $srcAsset) -and (-not (Test-Path $dstAsset))) {
        New-Item -ItemType Directory -Path $targetAssetsDir -Force | Out-Null
        Copy-Item -Path $srcAsset -Destination $dstAsset -Force
    }
}

Write-Host "Chassis-project aangemaakt in: $resolvedTarget" -ForegroundColor Green

if (-not $SkipGitInit) {
    $gitCmd = Get-Command git -ErrorAction SilentlyContinue
    if ($gitCmd) {
        Push-Location $resolvedTarget
        try {
            git init -b main | Out-Null
            git add -A | Out-Null
            git commit -m "chore(init): initialiseer $DisplayName vanuit Chassis-blauwdruk" | Out-Null
            Write-Host "Git-repository geïnitialiseerd en initiële commit gemaakt." -ForegroundColor Cyan
        } finally {
            Pop-Location
        }
    } else {
        Write-Warning "Git niet gevonden in PATH; Git-initialisatie overgeslagen."
    }
}
