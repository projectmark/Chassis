<#
.SYNOPSIS
    Auditeert een Windows 11 WinUI 3 front-end op conformatie aan Fluent 2 Design (fluent2.microsoft.design) en Chassis-hygiëne.
#>
[CmdletBinding()]
param(
    [string]$ProjectDir = (Get-Location).Path,
    [int]$MaxFindings = 40,
    [switch]$AsJson,
    [switch]$Strict
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if (-not (Test-Path -LiteralPath $ProjectDir -PathType Container)) {
    Write-Error "Projectmap bestaat niet: $ProjectDir"
    exit 1
}

$root = [System.IO.Path]::GetFullPath($ProjectDir)
$ignoredDirs = @('bin', 'obj', 'publish', '.git', '.vs', 'node_modules')
$findings = New-Object System.Collections.Generic.List[object]

function Add-Finding {
    param(
        [Parameter(Mandatory = $true)][ValidateSet('Critical', 'Warning', 'Suggestion')][string]$Severity,
        [Parameter(Mandatory = $true)][string]$Pillar,
        [Parameter(Mandatory = $true)][string]$File,
        [object]$Line,
        [Parameter(Mandatory = $true)][string]$Rule,
        [Parameter(Mandatory = $true)][string]$Message
    )
    $findings.Add([pscustomobject]@{
        severity = $Severity
        pillar   = $Pillar
        file     = $File
        line     = $Line
        rule     = $Rule
        message  = $Message
    })
}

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

function Find-FilesSafe([string]$baseRoot, [string]$filter) {
    $results = New-Object System.Collections.Generic.List[System.IO.FileInfo]
    $queue = New-Object System.Collections.Generic.Queue[string]
    $queue.Enqueue($baseRoot)

    while ($queue.Count -gt 0) {
        $currentDir = $queue.Dequeue()
        try {
            $files = Get-ChildItem -LiteralPath $currentDir -Filter $filter -File -Force -ErrorAction SilentlyContinue
            foreach ($f in $files) {
                $results.Add($f)
            }
        } catch {
            # negeer ontoegankelijke mappen
        }
        try {
            $dirs = Get-ChildItem -LiteralPath $currentDir -Directory -Force -ErrorAction SilentlyContinue
            foreach ($d in $dirs) {
                if ($ignoredDirs -contains $d.Name.ToLowerInvariant()) {
                    continue
                }
                $queue.Enqueue($d.FullName)
            }
        } catch {
            # negeer ontoegankelijke mappen
        }
    }
    return $results
}

function Get-LineNumber([string]$text, [int]$index) {
    if ($index -le 0) { return 1 }
    if ($index -gt $text.Length) { $index = $text.Length }
    $count = 1
    for ($i = 0; $i -lt $index; $i++) {
        if ($text[$i] -eq "`n") { $count++ }
    }
    return $count
}

function Strip-XmlComments([string]$text) {
    return [regex]::Replace($text, '(?s)<!--.*?-->', {
        param($m)
        $nl = [regex]::Replace($m.Value, '[^\r\n]', ' ')
        return $nl
    })
}

function Strip-CSharpComments([string]$text) {
    # Behoud string-literals en vervang // en /* */ comments door spaties (met behoud van regeleinden)
    $pattern = '(?s)@"(?:""|[^"])*"|"(?:\\.|[^"\\])*"|//[^\r\n]*|/\*.*?\*/'
    return [regex]::Replace($text, $pattern, {
        param($m)
        $val = $m.Value
        if ($val.StartsWith('//') -or $val.StartsWith('/*')) {
            return [regex]::Replace($val, '[^\r\n]', ' ')
        }
        return $val
    })
}

function Test-MultipleOfFour([double]$value) {
    $remainder = [Math]::Abs($value % 4.0)
    return ($remainder -lt 0.0001 -or [Math]::Abs($remainder - 4.0) -lt 0.0001)
}

function Test-AllowedNumber([double]$value, [double[]]$allowed) {
    foreach ($a in $allowed) {
        if ([Math]::Abs($value - $a) -lt 0.0001) {
            return $true
        }
    }
    return $false
}

function Get-OpeningTagName([string]$tagText) {
    $m = [regex]::Match($tagText, '^<([A-Za-z_][A-Za-z0-9_.:]*)')
    if ($m.Success) { return $m.Groups[1].Value }
    return ''
}

function Get-XmlAttributeValue([string]$tagText, [string]$attrName) {
    $escaped = [regex]::Escape($attrName)
    $m = [regex]::Match($tagText, "(?:\s)$escaped\s*=\s*(?:`"([^`"]*)`"|'([^']*)')")
    if ($m.Success) {
        if ($m.Groups[1].Success) { return $m.Groups[1].Value }
        return $m.Groups[2].Value
    }
    return $null
}

# Zoek primair WinUI 3 .csproj
$csprojFiles = @(Find-FilesSafe -baseRoot $root -filter '*.csproj')
$primaryProj = $null
foreach ($proj in $csprojFiles) {
    $xmlText = [System.IO.File]::ReadAllText($proj.FullName, [System.Text.Encoding]::UTF8)
    if ($xmlText -match '<UseWinUI>\s*true\s*</UseWinUI>') {
        $primaryProj = $proj
        break
    }
}

if ($null -eq $primaryProj) {
    Write-Host "[FOUT] Geen WinUI 3-project (<UseWinUI>true</UseWinUI>) gevonden in: $root" -ForegroundColor Red
    exit 1
}

$projDir = $primaryProj.DirectoryName
$xamlFiles = @(Find-FilesSafe -baseRoot $projDir -filter '*.xaml')
$xamlCsFiles = @(Find-FilesSafe -baseRoot $projDir -filter '*.xaml.cs')

$scannedCount = $xamlFiles.Count + $xamlCsFiles.Count

$namedColorPattern = '^(White|Black|Red|Blue|Green|Gray|Grey|Yellow|Orange|Purple|Cyan|Magenta|Silver)$'
$hexColorPattern = '^#[0-9A-Fa-f]{3,8}$'
$allowedFonts = @(
    'Segoe UI Variable',
    'Segoe UI Variable Text',
    'Segoe UI Variable Display',
    'Segoe UI Variable Small',
    'Segoe Fluent Icons',
    'Cascadia Mono',
    'Consolas'
)
$textRamp = [double[]]@(12, 14, 20, 28, 40, 68)
$iconRamp = [double[]]@(12, 14, 16, 20, 24)
$allowedRadii = [double[]]@(0, 2, 4, 8, 12, 16, 999)
$emojiPattern = '[\u2600-\u27BF]|[\uD83C-\uD83E][\uDC00-\uDFFF]'

$invariant = [System.Globalization.CultureInfo]::InvariantCulture

# =========================================================================
# Pijler 1: Materialen & Shell (MainWindow.xaml / MainWindow.xaml.cs)
# =========================================================================
$mainWindowPath = Join-Path $projDir 'MainWindow.xaml'
$mainWindowCsPath = Join-Path $projDir 'MainWindow.xaml.cs'
if (Test-Path -LiteralPath $mainWindowPath -PathType Leaf) {
    $mwRel = Get-RelativeUnixPath $mainWindowPath $root
    $mwRaw = [System.IO.File]::ReadAllText($mainWindowPath, [System.Text.Encoding]::UTF8)
    $mwClean = Strip-XmlComments $mwRaw
    $mwCsRaw = if (Test-Path -LiteralPath $mainWindowCsPath -PathType Leaf) {
        [System.IO.File]::ReadAllText($mainWindowCsPath, [System.Text.Encoding]::UTF8)
    } else { '' }
    $mwCsClean = Strip-CSharpComments $mwCsRaw

    if (-not ($mwClean -match '<MicaBackdrop\b[^>]*Kind\s*=\s*"BaseAlt"')) {
        Add-Finding -Severity 'Critical' -Pillar 'Materialen & Shell' -File $mwRel -Line $null `
            -Rule 'shell-mica-basealt' `
            -Message 'MainWindow.xaml mist <MicaBackdrop Kind="BaseAlt" /> als systeemachtergrond.'
    }

    if ($mwClean -match '<NavigationView\b') {
        $m = [regex]::Match($mwClean, '<NavigationView\b')
        Add-Finding -Severity 'Critical' -Pillar 'Materialen & Shell' -File $mwRel -Line (Get-LineNumber $mwClean $m.Index) `
            -Rule 'shell-no-navigationview' `
            -Message 'NavigationView gevonden in MainWindow.xaml; Chassis gebruikt een 2-laags topbar zonder zijbalk.'
    }

    if (-not (($mwClean -match 'ExtendsContentIntoTitleBar|SetTitleBar') -or ($mwCsClean -match 'ExtendsContentIntoTitleBar|SetTitleBar'))) {
        Add-Finding -Severity 'Warning' -Pillar 'Materialen & Shell' -File $mwRel -Line $null `
            -Rule 'shell-custom-titlebar' `
            -Message 'Custom titlebar (ExtendsContentIntoTitleBar / SetTitleBar) ontbreekt in MainWindow.xaml(.cs).'
    }

    $hasF1 = ($mwClean -match 'Key\s*=\s*"F1"') -or ($mwCsClean -match 'VirtualKey\.F1')
    $hasCtrlComma = ($mwCsClean -match 'VirtualKey\)\s*188|0xBC|VirtualKey\.Comma') -or ($mwClean -match 'Key\s*=\s*"Comma"')
    if (-not ($hasF1 -and $hasCtrlComma)) {
        $missingKeys = New-Object System.Collections.Generic.List[string]
        if (-not $hasF1) { $missingKeys.Add('F1') }
        if (-not $hasCtrlComma) { $missingKeys.Add('Ctrl+,') }
        Add-Finding -Severity 'Warning' -Pillar 'Materialen & Shell' -File $mwRel -Line $null `
            -Rule 'shell-keyboard-accelerators' `
            -Message "Aanbevolen KeyboardAccelerators ontbreken in MainWindow.xaml(.cs): $($missingKeys -join ', ')."
    }

    # Controleer root Grid op ondoorzichtige Background
    $rootGridMatch = [regex]::Match($mwClean, '(?s)<Grid\b(?:[^>"'']|"[^"]*"|''[^'']*'')*>')
    if ($rootGridMatch.Success) {
        $bgVal = Get-XmlAttributeValue $rootGridMatch.Value 'Background'
        if ($null -ne $bgVal -and $bgVal -notin @('Transparent', '{x:Null}', 'Null')) {
            Add-Finding -Severity 'Warning' -Pillar 'Materialen & Shell' -File $mwRel `
                -Line (Get-LineNumber $mwClean $rootGridMatch.Index) -Rule 'material-opaque-root-bg' `
                -Message "Root Grid heeft Background='$bgVal', wat de Mica-achtergrond kan blokkeren."
        }
    }
}

# =========================================================================
# Pijler 2 (deel A): ThemeDictionaries in Themes/ChassisTheme.xaml
# =========================================================================
$themeFilePath = Join-Path $projDir 'Themes\ChassisTheme.xaml'
if (-not (Test-Path -LiteralPath $themeFilePath -PathType Leaf)) {
    Add-Finding -Severity 'Warning' -Pillar 'Kleur, Thema & Contrast' `
        -File (Get-RelativeUnixPath $themeFilePath $root) -Line $null `
        -Rule 'theme-file-missing' `
        -Message 'Themes/ChassisTheme.xaml ontbreekt.'
} else {
    $themeRel = Get-RelativeUnixPath $themeFilePath $root
    $themeRaw = [System.IO.File]::ReadAllText($themeFilePath, [System.Text.Encoding]::UTF8)
    $themeClean = Strip-XmlComments $themeRaw
    foreach ($dictKey in @('Light', 'Dark', 'HighContrast')) {
        if ($themeClean -notmatch "x:Key\s*=\s*`"$dictKey`"") {
            Add-Finding -Severity 'Warning' -Pillar 'Kleur, Thema & Contrast' -File $themeRel -Line $null `
                -Rule 'theme-dictionary-missing' `
                -Message "Themes/ChassisTheme.xaml mist ThemeDictionary x:Key=`"$dictKey`"."
        }
    }
}

# =========================================================================
# Scan alle XAML-bestanden (Pijlers 1-6)
# =========================================================================
$tagRegex = [regex]'(?s)<[A-Za-z_][A-Za-z0-9_.:]*(?:\s+(?:[^>"'']|"[^"]*"|''[^'']*'')*)?/?>'

foreach ($xf in $xamlFiles) {
    $rel = Get-RelativeUnixPath $xf.FullName $root
    $isInThemes = ($rel -match '(^|/)Themes/')
    $isInViews = ($rel -match '(^|/)(Views|Pages)/')
    $raw = [System.IO.File]::ReadAllText($xf.FullName, [System.Text.Encoding]::UTF8)
    $clean = Strip-XmlComments $raw

    # Emoji-detectie (Pijler 5)
    foreach ($em in [regex]::Matches($clean, $emojiPattern)) {
        Add-Finding -Severity 'Critical' -Pillar 'Iconen & Controls' -File $rel `
            -Line (Get-LineNumber $clean $em.Index) -Rule 'icon-no-emoji' `
            -Message "Emoji-teken ('$($em.Value)') gevonden in XAML; gebruik Segoe Fluent Icons (FontIcon/SymbolIcon)."
    }

    foreach ($tm in $tagRegex.Matches($clean)) {
        $tag = $tm.Value
        $tagName = Get-OpeningTagName $tag
        $lineNum = Get-LineNumber $clean $tm.Index
        $isIconTag = ($tagName -in @('FontIcon', 'SymbolIcon'))

        # Pijler 1: Ondoorzichtige Page Background
        if ($isInViews -and $tagName -eq 'Page') {
            $bgVal = Get-XmlAttributeValue $tag 'Background'
            if ($null -ne $bgVal -and $bgVal -notin @('Transparent', '{x:Null}', 'Null')) {
                Add-Finding -Severity 'Warning' -Pillar 'Materialen & Shell' -File $rel -Line $lineNum `
                    -Rule 'material-opaque-page-bg' `
                    -Message "Page heeft Background='$bgVal', wat de Mica-achtergrond kan blokkeren."
            }
        }

        # Pijler 2: Hardcoded RequestedTheme
        $reqTheme = Get-XmlAttributeValue $tag 'RequestedTheme'
        if ($null -ne $reqTheme) {
            Add-Finding -Severity 'Critical' -Pillar 'Kleur, Thema & Contrast' -File $rel -Line $lineNum `
                -Rule 'theme-no-hardcoded-requestedtheme' `
                -Message "Hardcoded RequestedTheme='$reqTheme' breekt synchroon Licht/Donker/Systeem-schakelen."
        }

        # Pijler 2: Hardcoded kleuren buiten Themes/
        if (-not $isInThemes) {
            foreach ($colorAttr in @('Background', 'Foreground', 'Fill', 'Stroke', 'BorderBrush', 'Color')) {
                $val = Get-XmlAttributeValue $tag $colorAttr
                if ($null -eq $val) { continue }
                $trimmed = $val.Trim()
                if ($trimmed.StartsWith('{') -or $trimmed -eq 'Transparent') { continue }
                if ($trimmed -match $hexColorPattern -or $trimmed -match $namedColorPattern) {
                    Add-Finding -Severity 'Critical' -Pillar 'Kleur, Thema & Contrast' -File $rel -Line $lineNum `
                        -Rule 'color-no-hardcoded' `
                        -Message "Hardcoded kleur $colorAttr='$trimmed'; gebruik een {ThemeResource ...}-brush."
                }
            }
        }

        # Pijler 2: Opacity op TextBlock
        if ($tagName -eq 'TextBlock') {
            $opacityVal = Get-XmlAttributeValue $tag 'Opacity'
            if ($null -ne $opacityVal) {
                Add-Finding -Severity 'Warning' -Pillar 'Kleur, Thema & Contrast' -File $rel -Line $lineNum `
                    -Rule 'contrast-no-text-opacity' `
                    -Message "Opacity='$opacityVal' op TextBlock; gebruik {ThemeResource TextFillColorSecondaryBrush}."
            }
        }

        # Pijler 3: 4 px-raster (Padding, Margin, Spacing, ColumnSpacing, RowSpacing)
        foreach ($spaceAttr in @('Padding', 'Margin', 'Spacing', 'ColumnSpacing', 'RowSpacing')) {
            $val = Get-XmlAttributeValue $tag $spaceAttr
            if ($null -eq $val) { continue }
            $trimmed = $val.Trim()
            if ($trimmed.StartsWith('{')) { continue }
            $parts = $trimmed -split '[, ]+'
            $badParts = New-Object System.Collections.Generic.List[string]
            foreach ($p in $parts) {
                if ([string]::IsNullOrWhiteSpace($p)) { continue }
                $num = 0.0
                if ([double]::TryParse($p, [System.Globalization.NumberStyles]::Float, $invariant, [ref]$num)) {
                    if (-not (Test-MultipleOfFour $num)) {
                        $badParts.Add($p)
                    }
                }
            }
            if ($badParts.Count -gt 0) {
                Add-Finding -Severity 'Warning' -Pillar 'Geometrie & 4 px-raster' -File $rel -Line $lineNum `
                    -Rule 'grid-4px' `
                    -Message "$spaceAttr='$trimmed' wijkt af van het 4 px-raster (waarden: $($badParts -join ', '))."
            }
        }

        # Pijler 3: CornerRadius
        $crVal = Get-XmlAttributeValue $tag 'CornerRadius'
        if ($null -ne $crVal) {
            $trimmed = $crVal.Trim()
            if ($trimmed -notmatch '^\{ThemeResource\s+(ControlCornerRadius|OverlayCornerRadius)\}$') {
                if (-not $trimmed.StartsWith('{')) {
                    $parts = $trimmed -split '[, ]+'
                    $badCr = New-Object System.Collections.Generic.List[string]
                    foreach ($p in $parts) {
                        if ([string]::IsNullOrWhiteSpace($p)) { continue }
                        $num = 0.0
                        if ([double]::TryParse($p, [System.Globalization.NumberStyles]::Float, $invariant, [ref]$num)) {
                            if (-not (Test-AllowedNumber $num $allowedRadii)) {
                                $badCr.Add($p)
                            }
                        }
                    }
                    if ($badCr.Count -gt 0) {
                        Add-Finding -Severity 'Warning' -Pillar 'Geometrie & 4 px-raster' -File $rel -Line $lineNum `
                            -Rule 'geometry-corner-radius' `
                            -Message "CornerRadius='$trimmed' valt buiten Fluent 2 (gebruik ControlCornerRadius/OverlayCornerRadius of 0/2/4/8/12/16)."
                    }
                }
            }
        }

        # Pijler 3: Setter Property="CornerRadius" / Padding / Margin / Spacing / FontSize / FontFamily in Styles
        if ($tagName -eq 'Setter') {
            $propName = Get-XmlAttributeValue $tag 'Property'
            $propVal = Get-XmlAttributeValue $tag 'Value'
            if ($null -ne $propName -and $null -ne $propVal) {
                $pv = $propVal.Trim()
                if ($propName -in @('Padding', 'Margin', 'Spacing', 'ColumnSpacing', 'RowSpacing') -and -not $pv.StartsWith('{')) {
                    $badParts = New-Object System.Collections.Generic.List[string]
                    foreach ($p in ($pv -split '[, ]+')) {
                        if ([string]::IsNullOrWhiteSpace($p)) { continue }
                        $num = 0.0
                        if ([double]::TryParse($p, [System.Globalization.NumberStyles]::Float, $invariant, [ref]$num)) {
                            if (-not (Test-MultipleOfFour $num)) { $badParts.Add($p) }
                        }
                    }
                    if ($badParts.Count -gt 0) {
                        Add-Finding -Severity 'Warning' -Pillar 'Geometrie & 4 px-raster' -File $rel -Line $lineNum `
                            -Rule 'grid-4px' `
                            -Message "Style Setter $propName='$pv' wijkt af van het 4 px-raster."
                    }
                } elseif ($propName -eq 'CornerRadius' -and $pv -notmatch '^\{ThemeResource\s+(ControlCornerRadius|OverlayCornerRadius)\}$' -and -not $pv.StartsWith('{')) {
                    $badCr = New-Object System.Collections.Generic.List[string]
                    foreach ($p in ($pv -split '[, ]+')) {
                        if ([string]::IsNullOrWhiteSpace($p)) { continue }
                        $num = 0.0
                        if ([double]::TryParse($p, [System.Globalization.NumberStyles]::Float, $invariant, [ref]$num)) {
                            if (-not (Test-AllowedNumber $num $allowedRadii)) { $badCr.Add($p) }
                        }
                    }
                    if ($badCr.Count -gt 0) {
                        Add-Finding -Severity 'Warning' -Pillar 'Geometrie & 4 px-raster' -File $rel -Line $lineNum `
                            -Rule 'geometry-corner-radius' `
                            -Message "Style Setter CornerRadius='$pv' valt buiten Fluent 2."
                    }
                } elseif ($propName -eq 'FontSize' -and -not $pv.StartsWith('{')) {
                    $fs = 0.0
                    if ([double]::TryParse($pv, [System.Globalization.NumberStyles]::Float, $invariant, [ref]$fs)) {
                        if (-not (Test-AllowedNumber $fs $textRamp)) {
                            Add-Finding -Severity 'Warning' -Pillar 'Typografie' -File $rel -Line $lineNum `
                                -Rule 'typography-type-ramp' `
                                -Message "Style Setter FontSize='$pv' ligt niet op de Windows 11 Type Ramp (12, 14, 20, 28, 40, 68)."
                        }
                    }
                }
            }
        }

        # Pijler 4: FontFamily
        $ffVal = Get-XmlAttributeValue $tag 'FontFamily'
        if ($null -ne $ffVal -and -not $ffVal.Trim().StartsWith('{')) {
            $families = $ffVal -split ','
            foreach ($fam in $families) {
                $cleanFam = $fam.Trim().Trim("'").Trim('"')
                if ([string]::IsNullOrWhiteSpace($cleanFam)) { continue }
                if ($allowedFonts -notcontains $cleanFam) {
                    Add-Finding -Severity 'Warning' -Pillar 'Typografie' -File $rel -Line $lineNum `
                        -Rule 'typography-font-family' `
                        -Message "Afwijkend lettertype '$cleanFam'; gebruik Segoe UI Variable, Segoe Fluent Icons of Cascadia Mono/Consolas."
                }
            }
        }

        # Pijler 4: FontSize
        $fsVal = Get-XmlAttributeValue $tag 'FontSize'
        if ($null -ne $fsVal -and -not $fsVal.Trim().StartsWith('{')) {
            $fs = 0.0
            if ([double]::TryParse($fsVal.Trim(), [System.Globalization.NumberStyles]::Float, $invariant, [ref]$fs)) {
                $ramp = if ($isIconTag) { $iconRamp } else { $textRamp }
                if (-not (Test-AllowedNumber $fs $ramp)) {
                    $rampLabel = if ($isIconTag) { '12, 14, 16, 20, 24' } else { '12, 14, 20, 28, 40, 68' }
                    Add-Finding -Severity 'Warning' -Pillar 'Typografie' -File $rel -Line $lineNum `
                        -Rule 'typography-type-ramp' `
                        -Message "$tagName FontSize='$fsVal' ligt niet op de Windows 11 ramp ($rampLabel)."
                }
            }
        }

        # Pijler 4: Suggestie voor TextBlock styles
        if ($tagName -eq 'TextBlock') {
            $hasStyle = $null -ne (Get-XmlAttributeValue $tag 'Style')
            $hasFontSize = $null -ne $fsVal
            $hasFontWeight = $null -ne (Get-XmlAttributeValue $tag 'FontWeight')
            if ($hasFontSize -and $hasFontWeight -and -not $hasStyle) {
                Add-Finding -Severity 'Suggestion' -Pillar 'Typografie' -File $rel -Line $lineNum `
                    -Rule 'typography-use-textblock-style' `
                    -Message 'Inline FontSize + FontWeight op TextBlock; overweeg een WinUI 3-stijl (bijv. BodyStrongTextBlockStyle, SubtitleTextBlockStyle, TitleTextBlockStyle).'
            }
        }

        # Pijler 6: Toegankelijkheid invoercontrols zonder Header/AutomationProperties.Name/LabeledBy
        if ($tagName -in @('ComboBox', 'ToggleSwitch', 'TextBox', 'Slider', 'ListView')) {
            $hasHeader = $null -ne (Get-XmlAttributeValue $tag 'Header')
            $hasAutoName = $null -ne (Get-XmlAttributeValue $tag 'AutomationProperties.Name')
            $hasLabeledBy = $null -ne (Get-XmlAttributeValue $tag 'AutomationProperties.LabeledBy')
            if (-not ($hasHeader -or $hasAutoName -or $hasLabeledBy)) {
                Add-Finding -Severity 'Warning' -Pillar 'Toegankelijkheid' -File $rel -Line $lineNum `
                    -Rule 'a11y-control-name' `
                    -Message "$tagName mist Header, AutomationProperties.Name of AutomationProperties.LabeledBy."
            }
        }
    }

    # Pijler 6: Icon-only / symbool-only Buttons zonder AutomationProperties.Name
    $buttonRegex = [regex]'(?s)<Button\b((?:[^>"'']|"[^"]*"|''[^'']*'')*)(?:/>|>(.*?)</Button>)'
    foreach ($bm in $buttonRegex.Matches($clean)) {
        $attrs = $bm.Groups[1].Value
        $body = $bm.Groups[2].Value
        $btnLine = Get-LineNumber $clean $bm.Index
        $hasAutoName = $null -ne (Get-XmlAttributeValue "<Button $attrs>" 'AutomationProperties.Name')
        if ($hasAutoName) { continue }

        $contentVal = Get-XmlAttributeValue "<Button $attrs>" 'Content'
        $isSymbolContent = ($null -ne $contentVal) -and ($contentVal.Trim() -match '^[^A-Za-z0-9\s]{1,2}$')
        $isIconOnlyBody = (-not [string]::IsNullOrWhiteSpace($body)) -and ($body -match '<(FontIcon|SymbolIcon)\b') -and ($body -notmatch '<TextBlock\b')
        if ($isSymbolContent -or $isIconOnlyBody) {
            Add-Finding -Severity 'Warning' -Pillar 'Toegankelijkheid' -File $rel -Line $btnLine `
                -Rule 'a11y-icon-button-name' `
                -Message 'Icoon- of symboolknop mist AutomationProperties.Name.'
        }
    }
}

# =========================================================================
# Scan UI code-behind (*.xaml.cs)
# =========================================================================
foreach ($csf in $xamlCsFiles) {
    $rel = Get-RelativeUnixPath $csf.FullName $root
    $raw = [System.IO.File]::ReadAllText($csf.FullName, [System.Text.Encoding]::UTF8)
    $clean = Strip-CSharpComments $raw

    # Pijler 2: Hardcoded Color.FromArgb / Colors.* (anders dan Colors.Transparent)
    foreach ($cm in [regex]::Matches($clean, '\bColor\.FromArgb\s*\(|\bColors\.(?!Transparent\b)[A-Za-z]+\b')) {
        Add-Finding -Severity 'Warning' -Pillar 'Kleur, Thema & Contrast' -File $rel `
            -Line (Get-LineNumber $clean $cm.Index) -Rule 'color-no-hardcoded-cs' `
            -Message "Hardcoded kleur '$($cm.Value.Trim())' in code-behind; gebruik ThemeService.GetThemeBrush."
    }

    # Pijler 5: Emoji in string-literals
    foreach ($sm in [regex]::Matches($clean, '"(?:\\.|[^"\\])*"')) {
        if ($sm.Value -match $emojiPattern) {
            Add-Finding -Severity 'Critical' -Pillar 'Iconen & Controls' -File $rel `
                -Line (Get-LineNumber $clean $sm.Index) -Rule 'icon-no-emoji' `
                -Message "Emoji-teken gevonden in UI string-literal: $($sm.Value)."
        }
    }

    # Pijler 3: new Thickness(...) (negeer BorderThickness)
    foreach ($thm in [regex]::Matches($clean, 'new\s+Thickness\s*\(([^)]*)\)')) {
        $lbStart = [Math]::Max(0, $thm.Index - 32)
        $lbContext = $clean.Substring($lbStart, $thm.Index - $lbStart)
        if ($lbContext -match 'BorderThickness\s*=\s*$') {
            continue
        }
        $argsText = $thm.Groups[1].Value
        $badParts = New-Object System.Collections.Generic.List[string]
        foreach ($p in ($argsText -split ',')) {
            $t = $p.Trim()
            $num = 0.0
            if ([double]::TryParse($t, [System.Globalization.NumberStyles]::Float, $invariant, [ref]$num)) {
                if (-not (Test-MultipleOfFour $num)) { $badParts.Add($t) }
            }
        }
        if ($badParts.Count -gt 0) {
            Add-Finding -Severity 'Warning' -Pillar 'Geometrie & 4 px-raster' -File $rel `
                -Line (Get-LineNumber $clean $thm.Index) -Rule 'grid-4px' `
                -Message "new Thickness($argsText) wijkt af van het 4 px-raster (waarden: $($badParts -join ', '))."
        }
    }

    # Pijler 3: Spacing / ColumnSpacing / RowSpacing
    foreach ($spm in [regex]::Matches($clean, '\b(ColumnSpacing|RowSpacing|Spacing)\s*=\s*(-?\d+(?:\.\d+)?)')) {
        $valText = $spm.Groups[2].Value
        $num = 0.0
        if ([double]::TryParse($valText, [System.Globalization.NumberStyles]::Float, $invariant, [ref]$num)) {
            if (-not (Test-MultipleOfFour $num)) {
                Add-Finding -Severity 'Warning' -Pillar 'Geometrie & 4 px-raster' -File $rel `
                    -Line (Get-LineNumber $clean $spm.Index) -Rule 'grid-4px' `
                    -Message "$($spm.Groups[1].Value) = $valText wijkt af van het 4 px-raster."
            }
        }
    }

    # Pijler 3: new CornerRadius(...)
    foreach ($crm in [regex]::Matches($clean, 'new\s+CornerRadius\s*\(([^)]*)\)')) {
        $argsText = $crm.Groups[1].Value
        $badCr = New-Object System.Collections.Generic.List[string]
        foreach ($p in ($argsText -split ',')) {
            $t = $p.Trim()
            $num = 0.0
            if ([double]::TryParse($t, [System.Globalization.NumberStyles]::Float, $invariant, [ref]$num)) {
                if (-not (Test-AllowedNumber $num $allowedRadii)) { $badCr.Add($t) }
            }
        }
        if ($badCr.Count -gt 0) {
            Add-Finding -Severity 'Warning' -Pillar 'Geometrie & 4 px-raster' -File $rel `
                -Line (Get-LineNumber $clean $crm.Index) -Rule 'geometry-corner-radius' `
                -Message "new CornerRadius($argsText) valt buiten Fluent 2 (0/2/4/8/12/16)."
        }
    }

    # Pijler 4: FontSize = <num> in object initializers
    foreach ($fsm in [regex]::Matches($clean, '\bFontSize\s*=\s*(\d+(?:\.\d+)?)')) {
        $valText = $fsm.Groups[1].Value
        $fs = 0.0
        if ([double]::TryParse($valText, [System.Globalization.NumberStyles]::Float, $invariant, [ref]$fs)) {
            $lookbackStart = [Math]::Max(0, $fsm.Index - 220)
            $context = $clean.Substring($lookbackStart, $fsm.Index - $lookbackStart)
            $isIconInit = ($context -match 'new\s+(FontIcon|SymbolIcon)\s*\{[^}]*$')
            $ramp = if ($isIconInit) { $iconRamp } else { $textRamp }
            if (-not (Test-AllowedNumber $fs $ramp)) {
                $rampLabel = if ($isIconInit) { '12, 14, 16, 20, 24' } else { '12, 14, 20, 28, 40, 68' }
                Add-Finding -Severity 'Warning' -Pillar 'Typografie' -File $rel `
                    -Line (Get-LineNumber $clean $fsm.Index) -Rule 'typography-type-ramp' `
                    -Message "FontSize = $valText in code-behind ligt niet op de Windows 11 ramp ($rampLabel)."
            }
        }
    }

    # Pijler 2: Opacity = ... op new TextBlock
    foreach ($tbm in [regex]::Matches($clean, '(?s)new\s+TextBlock\s*\{([^}]*)\}')) {
        if ($tbm.Groups[1].Value -match '\bOpacity\s*=\s*[\d.]+') {
            Add-Finding -Severity 'Warning' -Pillar 'Kleur, Thema & Contrast' -File $rel `
                -Line (Get-LineNumber $clean $tbm.Index) -Rule 'contrast-no-text-opacity' `
                -Message 'Opacity op TextBlock in code-behind; gebruik ThemeService.GetThemeBrush(this, "TextFillColorSecondaryBrush").'
        }
    }
}

# =========================================================================
# Pijler 7: SettingsPage-hygiëne (alleen indien Views/SettingsPage.xaml bestaat)
# =========================================================================
$settingsXamlPath = Join-Path $projDir 'Views\SettingsPage.xaml'
$settingsCsPath = Join-Path $projDir 'Views\SettingsPage.xaml.cs'
$appSettingsPath = Join-Path $projDir 'Models\AppSettings.cs'

if (Test-Path -LiteralPath $settingsXamlPath -PathType Leaf) {
    $sxRel = Get-RelativeUnixPath $settingsXamlPath $root
    $sxRaw = [System.IO.File]::ReadAllText($settingsXamlPath, [System.Text.Encoding]::UTF8)
    $sxCsRaw = if (Test-Path -LiteralPath $settingsCsPath -PathType Leaf) {
        [System.IO.File]::ReadAllText($settingsCsPath, [System.Text.Encoding]::UTF8)
    } else { '' }

    $requiredSections = @(
        @{ Name = 'Thema'; Pattern = 'Theme|Thema' },
        @{ Name = 'Venstergedrag'; Pattern = 'RememberBounds|Venster|Window' },
        @{ Name = 'Lokale opslag'; Pattern = 'DataFolder|instellingenmap|datamap|Storage|Folder' },
        @{ Name = 'Over & Licentie'; Pattern = 'About|Over' }
    )
    foreach ($sec in $requiredSections) {
        if ($sxRaw -notmatch $sec.Pattern) {
            Add-Finding -Severity 'Warning' -Pillar 'SettingsPage-hygiëne' -File $sxRel -Line $null `
                -Rule 'settings-missing-section' `
                -Message "SettingsPage.xaml lijkt het basisonderdeel '$($sec.Name)' te missen."
        }
    }

    if (Test-Path -LiteralPath $appSettingsPath -PathType Leaf) {
        $asRaw = [System.IO.File]::ReadAllText($appSettingsPath, [System.Text.Encoding]::UTF8)
        $classMatch = [regex]::Match($asRaw, '(?s)class\s+AppSettings\b[^{]*\{([^}]*)\}')
        if ($classMatch.Success) {
            $classBody = $classMatch.Groups[1].Value
            foreach ($pm in [regex]::Matches($classBody, 'public\s+[^\s]+\s+([A-Za-z_][A-Za-z0-9_]*)\s*\{\s*get;')) {
                $propName = $pm.Groups[1].Value
                if ($propName -eq 'LastWindowBounds') { continue }
                if ($sxCsRaw -notmatch "\b$([regex]::Escape($propName))\b") {
                    Add-Finding -Severity 'Warning' -Pillar 'SettingsPage-hygiëne' -File $sxRel -Line $null `
                        -Rule 'settings-orphan-option' `
                        -Message "AppSettings.$propName lijkt niet gekoppeld in Views/SettingsPage.xaml.cs."
                }
            }
        }
    }
}

# =========================================================================
# Rapportage
# =========================================================================
$criticalCount = @($findings | Where-Object { $_.severity -eq 'Critical' }).Count
$warningCount = @($findings | Where-Object { $_.severity -eq 'Warning' }).Count
$suggestionCount = @($findings | Where-Object { $_.severity -eq 'Suggestion' }).Count
$passed = if ($Strict) { ($criticalCount + $warningCount) -eq 0 } else { $criticalCount -eq 0 }

if ($AsJson) {
    $payload = [pscustomobject]@{
        projectDir     = $root
        primaryProject = $primaryProj.BaseName
        scannedFiles   = $scannedCount
        summary        = [pscustomobject]@{
            critical   = $criticalCount
            warning    = $warningCount
            suggestion = $suggestionCount
            passed     = $passed
        }
        findings       = $findings.ToArray()
    }
    $payload | ConvertTo-Json -Depth 6
} else {
    Write-Host "Fluent 2-audit: $root ($($primaryProj.BaseName), $scannedCount UI-bestanden)" -ForegroundColor Cyan

    if ($findings.Count -eq 0) {
        Write-Host "[OK] Geen afwijkingen gevonden — volledig conform Fluent 2." -ForegroundColor Green
    } else {
        $severityOrder = @('Critical', 'Warning', 'Suggestion')
        $ordered = New-Object System.Collections.Generic.List[object]
        foreach ($sev in $severityOrder) {
            foreach ($f in @($findings | Where-Object { $_.severity -eq $sev })) {
                $ordered.Add($f)
            }
        }
        $limit = if ($MaxFindings -gt 0 -and $ordered.Count -gt $MaxFindings) { $MaxFindings } else { $ordered.Count }
        $shown = @($ordered | Select-Object -First $limit)
        $hiddenCount = $ordered.Count - $limit

        foreach ($sev in $severityOrder) {
            $group = @($shown | Where-Object { $_.severity -eq $sev })
            if ($group.Count -eq 0) { continue }
            $color = switch ($sev) {
                'Critical'   { 'Red' }
                'Warning'    { 'Yellow' }
                default      { 'Gray' }
            }
            $label = switch ($sev) {
                'Critical'   { 'KRITIEK' }
                'Warning'    { 'WAARSCHUWING' }
                default      { 'SUGGESTIE' }
            }
            Write-Host "`n[$label] ($($group.Count))" -ForegroundColor $color
            foreach ($f in $group) {
                $loc = if ($null -ne $f.line) { "$($f.file):$($f.line)" } else { $f.file }
                Write-Host "  - [$($f.pillar)] $loc — $($f.message)"
            }
        }
        if ($hiddenCount -gt 0) {
            Write-Host "`n... en $hiddenCount extra bevinding(en) verborgen (gebruik -MaxFindings 0 voor alles)." -ForegroundColor Gray
        }
        Write-Host ""
        $summaryLine = "Samenvatting: $criticalCount kritiek, $warningCount waarschuwing(en), $suggestionCount suggestie(s)."
        if ($passed) {
            Write-Host "[OK] $summaryLine" -ForegroundColor Green
        } else {
            Write-Host "[FOUT] $summaryLine" -ForegroundColor Red
        }
    }
}

if (-not $passed) {
    exit 1
}
exit 0
