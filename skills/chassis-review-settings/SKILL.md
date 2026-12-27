---
name: chassis-review-settings
description: Audit and improve Views/SettingsPage.xaml(.cs) for categories, 4 px-grid alignment, accessibility, and strict Fluent 2 compliance.
---

# Chassis — Instellingenscherm nalopen (`/chassis-review-settings`)

`<plugin-root>` is twee mappen boven dit `SKILL.md`-bestand.

## 1. Inventariseer
- Lees `Views/SettingsPage.xaml(.cs)`, `Models/AppSettings.cs` en `Themes/ChassisTheme.xaml`.
- Controleer of alle gebruikersopties uit `AppSettings` aanwezig zijn (geen verweesde of dubbele instellingen).

## 2. Toets op 4 vaste pijlers
- **Categorieën & indeling:** logische secties (*Weergave*, *Venster & Gedrag*, domeinopties, *Gegevens & Opslag*, *Over & Licentie* onderaan). Groepeer gerelateerde opties in één kaart met `<Rectangle Height="1" Fill="{ThemeResource ChassisSubtleDividerBrush}" />`. Basis aanwezig: Thema (*Systeem*/*Licht*/*Donker*), vensterpositie/-grootte, lokale datamap en Over/Licentie-kaart.
- **Uitlijning & 4 px-grid:** `ScrollViewer` padding `24–36 px` (`36,24,36,32`), `MaxWidth="820"`, `Spacing` in `4/8/12/16/20 px`. Elke rij als `Grid ColumnDefinitions="*,Auto" ColumnSpacing="16"` met `VerticalAlignment="Center"`, tekst links (`TextWrapping="Wrap"`), controls rechts strak uitgelijnd (`MinWidth` consequent; `ToggleSwitch` met `OnContent="Aan"`, `OffContent="Uit"`, `MinWidth="0"`, `HorizontalAlignment="Right"`).
- **Fluent Design 2:** `ChassisCardStyle`, native WinUI 3-controls, **Segoe UI Variable** (`24 px` titel, `14–16 px` kop, `12–13 px` secundair), **Segoe Fluent Icons** (geen emoji's) en uitsluitend `ThemeResource`-brushes (geen hardcoded kleuren).
- **Taal & toegankelijkheid:** helder Nederlands, WCAG AA in licht en donker, `AutomationProperties.Name` waar het label niet automatisch gekoppeld is.

## 3. Rapporteer, verbeter & verifieer
- Geef eerst kort de bevindingen (wat klopt + concrete verbeterpunten).
- Voer eenduidige verbeteringen direct door met behoud van werking; vraag alleen door bij nieuwe of te verwijderen opties.
```powershell
dotnet build "<AppName>.sln" -c Debug -p:Platform=x64
powershell -NoProfile -ExecutionPolicy Bypass -File "<plugin-root>\scripts\validate-chassis.ps1" -ProjectDir "<ProjectDir>"
```
Werk bij merkbare wijzigingen `Data/changelog.json` (en evt. `Data/faq.json`) bij en commit als `refactor(settings): stroomlijn categorieën, uitlijning en Fluent 2-opmaak`.
