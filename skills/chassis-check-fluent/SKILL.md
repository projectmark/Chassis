---
name: chassis-check-fluent
description: Audit and align the full WinUI 3 front-end with Fluent 2 Design (fluent2.microsoft.design, 4 px grid, a11y).
---

# Chassis — Fluent 2-check (`/chassis-check-fluent`)

`<plugin-root>` is twee mappen boven dit bestand. **Scope:** alleen WinUI 3 (geen `<UseWinUI>true</UseWinUI>`? Stop en meld dit).

## 1. Automatische scan
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "<plugin-root>\scripts\audit-fluent2.ps1" -ProjectDir "<ProjectDir>"
```

## 2. Gerichte beoordeling
- Lees alleen door de scan geraakte UI-bestanden + `MainWindow.xaml` en `Themes/ChassisTheme.xaml`. Open `./references/fluent2-windows.md` alleen bij twijfel over een norm.
- Beoordeel kort op `fluent2.microsoft.design`: rustige oppervlakken (`strokes` boven schaduwen), hiërarchie, contrast (WCAG AA in licht/donker/hoog contrast), toetsenbordnavigatie, heldere NL+EN UI-teksten (`dutch-style-guide` voor NL indien aanwezig) en categorievolgorde in `SettingsPage.xaml` (*Weergave*, *Venster & Gedrag*, domeinopties, *Gegevens & Opslag*, *Over & Licentie*).

## 3. Rapport & keuze (VERPLICHT vóór wijzigingen)
- 0 bevindingen en `MainWindow.xaml`/`ChassisTheme.xaml` akkoord? Rond direct af als *reeds conform* zonder wijzigingen of commit.
- Anders: toon compact per pijler (**Kritiek**, **Waarschuwing**, **Suggestie**) met bestand, regel en fix. Vraag via `ask_question`:
  - **(Recommended) Kritiek & Waarschuwingen oplossen**
  - **Alles oplossen (incl. Suggesties)**
  - **Alleen rapport (niets wijzigen)**

## 4. Uitvoeren & controleren
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "<plugin-root>\scripts\validate-chassis.ps1" -ProjectDir "<ProjectDir>" -WithFluent
$env:DOTNET_CLI_TELEMETRY_OPTOUT='1'; dotnet build "<SlnOfCsproj>" -c Debug -p:Platform=x64 -nologo -v quiet
```
Werk bij zichtbare wijzigingen `Data/changelog.json` (evt. `Data/faq.json`) bij en commit als `refactor(ui): conformeer front-end aan Fluent 2 Design`.
