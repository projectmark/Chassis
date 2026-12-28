---
name: chassis-check-fluent
description: Audit and align the full WinUI 3 front-end with Fluent 2 Design (fluent2.microsoft.design, 4 px grid, a11y).
---

# Chassis — Fluent 2-conformatiecheck (`/chassis-check-fluent`)

`<plugin-root>` is twee mappen boven dit bestand. **Scope:** alleen WinUI 3-apps (geen `<UseWinUI>true</UseWinUI>`? Stop en meld dat dit commando uitsluitend voor WinUI 3 geldt).

## 1. Automatische scan
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "<plugin-root>\scripts\audit-fluent2.ps1" -ProjectDir "<ProjectDir>"
```

## 2. Gerichte UX/UI-beoordeling
- Lees uitsluitend de door de scan geraakte UI-bestanden + `MainWindow.xaml` en `Themes/ChassisTheme.xaml`. Open `./references/fluent2-windows.md` alleen bij twijfel over een specifieke Fluent 2-norm.
- Beoordeel kwalitatief op `fluent2.microsoft.design`:
  - Rustige gelaagde oppervlakken (strokes boven schaduwen), heldere visuele hiërarchie en scanbaarheid.
  - Contrast (WCAG AA in licht, donker én hoog contrast), toetsenbordnavigatie en logische tabvolgorde.
  - Helder Nederlands (pas BetterDutchie `dutch-style-guide` toe indien aanwezig).
  - Indien `Views/SettingsPage.xaml` bestaat: categorievolgorde *Weergave*, *Venster & Gedrag*, domeinopties, *Gegevens & Opslag*, *Over & Licentie*.

## 3. Conformatierapport & fix-plan (VERPLICHT vóór wijzigingen)
- Geeft `audit-fluent2.ps1` 0 bevindingen en voldoen `MainWindow.xaml` en `Themes/ChassisTheme.xaml`? Rond direct af als *reeds conform* zonder wijzigingen of commit.
- Anders: toon compact per Fluent 2-pijler de bevindingen gegroepeerd als **Kritiek**, **Waarschuwing** en **Suggestie** met bestand, regel en concrete fix.
- **Wacht op expliciet akkoord vóór je bestanden wijzigt.**

## 4. Uitvoeren, hercontroleren & committen
Voer na akkoord de fixes door en verifieer:
```powershell
dotnet build "<SlnOfCsproj>" -c Debug -p:Platform=x64
powershell -NoProfile -ExecutionPolicy Bypass -File "<plugin-root>\scripts\audit-fluent2.ps1" -ProjectDir "<ProjectDir>"
powershell -NoProfile -ExecutionPolicy Bypass -File "<plugin-root>\scripts\validate-chassis.ps1" -ProjectDir "<ProjectDir>"
```
Werk bij zichtbare wijzigingen `Data/changelog.json` (evt. `Data/faq.json`) bij en commit als `refactor(ui): conformeer front-end aan Fluent 2 Design`.
