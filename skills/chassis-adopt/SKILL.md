---
name: chassis-adopt
description: Audit and conform an existing WinUI 3 (.NET 10) app to Chassis, preserving domain logic.
---

# Chassis — Bestaande WinUI 3-app conformeren (`/chassis-adopt`)

`<plugin-root>` is twee mappen boven dit bestand.

## 1. Audit
- Draai de scan:
  ```powershell
  powershell -NoProfile -ExecutionPolicy Bypass -File "<plugin-root>\scripts\audit-chassis-adopt.ps1" -ProjectDir "<ProjectDir>"
  ```
- `.NET 8/9`: meld expliciet en neem upgrade naar `net10.0-windows10.0.19041.0` op in het plan. Geen WinUI 3: stop en verwijs naar `/chassis-recipes` of `/chassis-new-app`.
- Lees kort `MainWindow.xaml(.cs)`, `App.xaml(.cs)` en namen van bestaande domeinpagina's.

## 2. Adoptieplan & akkoord (VERPLICHT vóór wijzigingen)
Toon compact 3 blokken:
1. **Verwijderen:** oude AI-regels (`.cursorrules`, `CLAUDE.md`, `copilot-instructions.md`, `.agent/`, `.antigravity/`, oude `AGENTS.md`, enz.) en losse `About`/`Help`/`Changelog`/`WhatsNew`-views of oude sidebar-/thema-code.
2. **Vervangen / Toevoegen:** `.chassis.json` (echte relatieve `dataFiles`-paden), `Directory.Build.props`, `app.manifest`, AV-veilige `.csproj`, Chassis-shell + services/views uit template, `Data/changelog.json`, `Data/faq.json`, compact `AGENTS.md`.
3. **Behouden:** huidige mapstructuur (geen verhuizing naar `src/<AppName>/` forceren), domeinlogica, huidige versie en changelog-historie.

- **Git:** stel branch `chore/chassis-adopt` voor; waarschuw bij openstaande wijzigingen.
- **Alleen doorvragen bij:** afwijkende licentie (behouden vs. GPLv3) en verouderde `README.md` (`/chassis-update-readme` vs. laten staan).
- **Wacht op expliciet akkoord.**

## 3. Opschonen & configureren
1. Maak indien afgesproken `git checkout -b chore/chassis-adopt`.
2. Verwijder goedgekeurde oude AI-regels en schrijf compact `AGENTS.md` (model: `templates\winui3-app\AGENTS.md`, echte paden).
3. Zorg voor `Directory.Build.props` (centrale SemVer + PE-metadata), `app.manifest` (`asInvoker`, `PerMonitorV2`) en AV-veilige `.csproj` (met `Content Include` voor `Data\changelog.json` en `Data\faq.json`).
4. Werk `.chassis.json` (`projectType: "winui3"`, `blueprintVersion: "<versie uit plugin.json>"`, echte `dataFiles`-paden, `license`, `version`) en `LICENSE` bij.

## 4. Shell conformeren & inhoud migreren
- Neem ontbrekende kernbestanden over uit `templates\winui3-app\src\__APP_NAME__\` en pas namespaces aan (ontbrekende `Assets/AppLogo.png` of `AppIcon.ico` komen uit `<plugin-root>\assets\`). Neem bestaande instellingen op in `Models/AppSettings.cs` en `Views/SettingsPage.xaml`.
- Bouw `MainWindow.xaml(.cs)` om naar de Chassis 2-laags topbar (`MicaBackdrop Kind="BaseAlt"`, `?`/`F1`, `Ctrl+,`, domein-pills links).
- Vervang hardcoded kleuren op bestaande domeinpagina's door `ThemeResource`-brushes; laat domeinlogica intact.
- Migreer bestaande release-historie naar `Data/changelog.json` (`dd-MM-yyyy`, `Toegevoegd`/`Gewijzigd`/`Opgelost`, bovenste `isCurrent: true`) en maak `Data/faq.json` op basis van echte functies.

## 5. Valideren, bouwen & committen
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "<plugin-root>\scripts\validate-chassis.ps1" -ProjectDir "<ProjectDir>"
powershell -NoProfile -ExecutionPolicy Bypass -File "<plugin-root>\scripts\audit-fluent2.ps1" -ProjectDir "<ProjectDir>"
dotnet build "<SlnOfCsproj>" -c Debug -p:Platform=x64
```
Los fouten op en commit als `chore(chassis): conformeer project aan Chassis-standaard`.
