# Fluent 2 Referentiekaart — Windows 11 / WinUI 3

Bron: `fluent2.microsoft.design` (Windows). Alleen openen bij twijfel over een specifieke norm.

## 1. Windows 11 Type Ramp (Segoe UI Variable)
| WinUI 3-stijl | Grootte / Regelhoogte | Gewicht | Gebruik |
| :--- | :--- | :--- | :--- |
| `CaptionTextBlockStyle` | 12 / 16 px | Regular | Badges, metadata, voetteksten, bijschriften |
| `BodyTextBlockStyle` | 14 / 20 px | Regular | Lopende tekst, beschrijvingen |
| `BodyStrongTextBlockStyle` | 14 / 20 px | SemiBold | Kaartlabels, instellingstitels, lijstkoppen |
| `SubtitleTextBlockStyle` | 20 / 28 px | SemiBold | Sectiekoppen, artikel-/releasekoppen |
| `TitleTextBlockStyle` | 28 / 36 px | SemiBold | Paginatitels |
| `TitleLargeTextBlockStyle` | 40 / 52 px | SemiBold | Grote hero-koppen |
| `DisplayTextBlockStyle` | 68 / 92 px | SemiBold | Cijfers / display |

- Monospace (`Cascadia Mono, Consolas`) alleen voor paden, commando's en code.
- Gebruik geen `Opacity` op `TextBlock` voor gedempte tekst; gebruik `{ThemeResource TextFillColorSecondaryBrush}`.

## 2. Geometrie & Corner Radius
| Token | Waarde | Toepassing |
| :--- | :--- | :--- |
| `ControlCornerRadius` | 4 px | Knoppen, invoervelden, tags, compacte controls |
| `OverlayCornerRadius` | 8 px | Kaarten, panelen, flyouts, dialogen |
| `0 px` | 0 px | Strak aansluitende / gesplitste randen |
| Pill | 12–16 px | Statusbadges en afgeronde segment-/filter-pills |

## 3. 4 px-raster & Spacing
- Alle `Padding`, `Margin`, `Spacing`, `ColumnSpacing` en `RowSpacing` op veelvouden van **4 px** (0 toegestaan).
- Richtwaarden: `8 px` tussen gerelateerde controls, `12 px` label-control / compacte kaarten, `16 px` sectie-afstand, `20–24 px` kaartpadding, `24–36 px` paginamarge.
- Scheidingslijnen binnen kaarten: `<Rectangle Height="1" Fill="{ThemeResource ChassisSubtleDividerBrush}" />`.

## 4. Materialen & Elevatie
- **Mica Alt:** `<MicaBackdrop Kind="BaseAlt" />` op `MainWindow` (geen ondoorzichtige root-/pagina-achtergrond).
- **Acrylic:** tijdelijke overlays/flyouts. **Smoke:** modale dialogen.
- **Elevatie op Windows:** `1 px` randen (`strokes`) in plaats van zware schaduwen.

## 5. Kleur, Thema & Contrast
- Uitsluitend `{ThemeResource ...}`-brushes (voorkeur voor native alias-tokens: `TextFillColorPrimaryBrush`, `TextFillColorSecondaryBrush`, `CardBackgroundFillColorDefaultBrush`, `DividerStrokeColorDefaultBrush`).
- `Themes/ChassisTheme.xaml` bevat altijd `Light`, `Dark` én `HighContrast` `ThemeDictionaries`.
- Geen hardcoded `RequestedTheme` op pagina's of controls.

## 6. Iconen & Toegankelijkheid
- **Segoe Fluent Icons** (`FontIcon`/`SymbolIcon`, ramp `12/14/16/20/24 px`); nooit emoji's als UI-iconen.
- **WCAG 2.1 AA:** voldoende contrast in licht, donker en hoog contrast.
- Alle invoercontrols hebben `Header`, `AutomationProperties.Name` of `AutomationProperties.LabeledBy`.
- Icoon- of symboolknoppen hebben altijd `AutomationProperties.Name`.
- Sneltoetsen (`KeyboardAccelerators`, o.a. `F1` en `Ctrl+,`) en logische tabvolgorde.
