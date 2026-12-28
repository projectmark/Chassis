---
name: chassis-review-settings
description: Audit and refine SettingsPage.xaml(.cs) for 4 px-grid, accessibility, and Fluent 2.
---

# Chassis — Instellingenscherm nalopen (`/chassis-review-settings`)

`<plugin-root>` is twee mappen boven dit bestand.

## 1. Inventariseer
- Lees `Views/SettingsPage.xaml(.cs)`, `Models/AppSettings.cs` en `Themes/ChassisTheme.xaml`.
- Controleer dat alle opties uit `AppSettings` aanwezig zijn (geen verweesde of dubbele instellingen).

## 2. Toets op 4 pijlers
- **Categorieën:** *Weergave*, *Venster & Gedrag*, domeinopties, *Gegevens & Opslag*, *Over & Licentie* onderaan. Scheiding binnen kaarten: `<Rectangle Height="1" Fill="{ThemeResource ChassisSubtleDividerBrush}" />`. Basis: Thema (*Systeem*/*Licht*/*Donker*), vensterpositie/-grootte, lokale datamap, Over/Licentie-kaart.
- **4 px-grid & uitlijning:** `ScrollViewer` padding `36,24,36,32` (`24–36 px`), `MaxWidth="820"`, `Spacing` in `4/8/12/16/20 px`. Rijen: `Grid ColumnDefinitions="*,Auto" ColumnSpacing="16"`, `VerticalAlignment="Center"`, tekst links (`TextWrapping="Wrap"`), controls rechts (`ToggleSwitch` `OnContent="Aan"`, `OffContent="Uit"`, `MinWidth="0"`, `HorizontalAlignment="Right"`).
- **Fluent 2:** `ChassisCardStyle`, native controls, Segoe UI Variable (`24`/`14–16`/`12–13 px`), Segoe Fluent Icons (geen emoji's), alleen `ThemeResource`-brushes.
- **Taal & a11y:** helder Nederlands, WCAG AA (licht en donker), `AutomationProperties.Name` waar label niet automatisch gekoppeld is.

## 3. Rapporteer, verbeter & verifieer
- Meld eerst kort bevindingen; voer eenduidige fixes direct door (vraag alleen door bij nieuwe/verwijderde opties).
```powershell
dotnet build "<AppName>.sln" -c Debug -p:Platform=x64
powershell -NoProfile -ExecutionPolicy Bypass -File "<plugin-root>\scripts\validate-chassis.ps1" -ProjectDir "<ProjectDir>"
```
Werk bij merkbare wijzigingen `Data/changelog.json` (evt. `Data/faq.json`) bij en commit als `refactor(settings): stroomlijn categorieën, uitlijning en Fluent 2-opmaak`.
