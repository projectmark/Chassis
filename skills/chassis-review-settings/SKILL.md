---
name: chassis-review-settings
description: >-
  Use this skill when the user invokes /chassis-review-settings or wants to
  audit and improve a Chassis app's Settings screen (Views/SettingsPage.xaml(.cs))
  for categories, logical grouping, alignment, accessibility, and strict Fluent
  Design 2 compliance.
---

# Chassis — Instellingenscherm nalopen (`/chassis-review-settings`)

`<plugin-root>` is twee mappen boven dit `SKILL.md`-bestand.

## 1. Inventariseer het Instellingenscherm
- Lees `Views/SettingsPage.xaml`, `Views/SettingsPage.xaml.cs`, `Models/AppSettings.cs` en `Themes/ChassisTheme.xaml`.
- Controleer of alle relevante gebruikersopties uit `AppSettings` aanwezig zijn en of er geen verweesde of dubbele instellingen staan.

## 2. Toets op 4 vaste pijlers
- **Categorieën & logische indeling:**
  - Groepeer gerelateerde opties onder heldere sectiekoppen in logische volgorde (bijv. *Weergave*, *Venster & Gedrag*, domeinspecifieke categorieën, *Gegevens & Opslag*, en *Over & Licentie* altijd onderaan).
  - Voeg bij elkaar horende opties samen in één kaart met `<Rectangle Height="1" Fill="{ThemeResource ChassisSubtleDividerBrush}" />` ertussen; splits overladen kaarten.
  - Controleer of de Chassis-basis aanwezig is: Thema (*Systeem* / *Licht* / *Donker*), vensterpositie/-grootte onthouden, lokale datamap en Over/Licentie-kaart.
- **Uitlijning & 4 px-grid:**
  - `ScrollViewer` met paginapadding `24–36 px` (standaard `36,24,36,32`) en leesbreedte `MaxWidth="820"`.
  - Consistente `Spacing` op het 4 px-grid (`4/8/12/16/20 px`).
  - Elke instellingsrij als `Grid ColumnDefinitions="*,Auto" ColumnSpacing="16"` met `VerticalAlignment="Center"`, tekst links met `TextWrapping="Wrap"`, en controls rechts strak uitgelijnd.
  - Consistente `MinWidth` voor `ComboBox`/invoervelden; bij `ToggleSwitch` `OnContent="Aan"`, `OffContent="Uit"` en `MinWidth="0"` + `HorizontalAlignment="Right"` om overtollige rechterwitruimte te voorkomen.
- **Fluent Design 2 (strikt — https://fluent2.microsoft.design):**
  - `ChassisCardStyle` (`1 px` stroke, `CornerRadius="10"`, rustige gelaagdheid op Mica Alt, geen harde randen of zware schaduwen).
  - Uitsluitend native WinUI 3-controls en **Segoe UI Variable** typografiehiërarchie (paginatitel `24 px` SemiBold, sectiekop/titel `14–16 px` SemiBold, omschrijving `12–13 px` in `TextFillColorSecondaryBrush`).
  - **Segoe Fluent Icons** (`FontIcon`/`SymbolIcon`, geen losse emoji's) en uitsluitend `ThemeResource`-brushes (geen hardcoded kleuren, zodat Licht/Donker/Systeem direct synchroon meeschakelt zonder flitsen).
- **Taal & toegankelijkheid:**
  - Helder Nederlands zonder jargon, WCAG AA-contrast in licht en donker thema.
  - `AutomationProperties.Name` op icon-only knoppen en controls waar het label niet automatisch gekoppeld is.

## 3. Rapporteer & voer verbeteringen door
- Geef eerst een beknopt overzicht van bevindingen (wat al klopt + concrete verbeterpunten).
- Voer eenduidige verbeteringen direct door in `Views/SettingsPage.xaml` (en zo nodig `.xaml.cs` / `Themes/ChassisTheme.xaml`) met behoud van bestaande werking; vraag alleen kort door bij inhoudelijke keuzes over nieuwe of te verwijderen opties.

## 4. Bouw, valideer & commit
```powershell
dotnet build "<AppName>.sln" -c Debug -p:Platform=x64
powershell -NoProfile -ExecutionPolicy Bypass -File "<plugin-root>\scripts\validate-chassis.ps1" -ProjectDir "<ProjectDir>"
```
Werk bij merkbare verbeteringen `Data/changelog.json` (en zo nodig `Data/faq.json`) kort bij en maak een Conventional Commit (bijv. `refactor(settings): stroomlijn categorieën, uitlijning en Fluent 2-opmaak`).
