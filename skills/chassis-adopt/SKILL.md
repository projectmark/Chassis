---
name: chassis-adopt
description: Audit and conform an existing Windows 11 WinUI 3 (.NET 10) app to Chassis standards, removing legacy AI rules and outdated shell/build configs while preserving domain logic.
---

# Chassis — Bestaande WinUI 3-app conformeren (`/chassis-adopt`)

`<plugin-root>` is twee mappen boven dit `SKILL.md`-bestand.

## 1. Audit draaien & inventariseren
- Voer eerst de deterministische scan uit:
  ```powershell
  powershell -NoProfile -ExecutionPolicy Bypass -File "<plugin-root>\scripts\audit-chassis-adopt.ps1" -ProjectDir "<ProjectDir>"
  ```
- Controleer of het project WinUI 3 op `.NET 10` is:
  - `.NET 8/9`: meld dit expliciet in het adoptieplan en neem de upgrade naar `net10.0-windows10.0.19041.0` op.
  - Geen WinUI 3: stop en verwijs naar `/chassis-recipes` of `/chassis-new-app`.
- Lees kort `MainWindow.xaml(.cs)`, `App.xaml(.cs)` en de bestandsnamen van bestaande domeinpagina's.

## 2. Adoptieplan voorleggen & akkoord vragen (VERPLICHT)
Presenteer een compact overzicht in 3 blokken vóórdat je bestanden verwijdert of wijzigt:
1. **Verwijderen:** gevonden oude AI-regels (`.cursorrules`, `CLAUDE.md`, `copilot-instructions.md`, `.agent/`, `.antigravity/`, oude `AGENTS.md`, enz.) en verouderde shell-code of losse `About`/`Help`/`Changelog`/`WhatsNew`-views.
2. **Vervangen / Toevoegen:** `.chassis.json` (met echte relatieve `dataFiles`-paden), `Directory.Build.props`, `app.manifest`, AV-veilige `.csproj`-instellingen, Chassis-shell (`MicaBackdrop Kind="BaseAlt"`, 2-laags topbar, `ChassisTheme.xaml`, `AppPaths`, `ThemeService`, `WindowStateService`, `SettingsService`, `ContentService`, `KnowledgeChangelogPage`, `SettingsPage`), `Data/changelog.json`, `Data/faq.json` en compact `AGENTS.md`.
3. **Behouden:** huidige mapstructuur (geen verhuizing naar `src/<AppName>/` forceren), bestaande domeinlogica, huidig versienummer en changelog-historie.

- **Git:** stel een aparte branch `chore/chassis-adopt` voor als Git aanwezig is; waarschuw bij openstaande wijzigingen.
- **Alleen doorvragen bij:**
  - Afwijkende bestaande licentie (behouden en vastleggen in `.chassis.json` vs. overstappen op standaard GPLv3).
  - Verouderde `README.md` (bijwerken via `/chassis-update-readme` vs. nu ongemoeid laten).
- **Wacht op expliciet akkoord** voordat je wijzigingen doorvoert.

## 3. Oude regels & build-config opschonen
1. Maak indien afgesproken branch `chore/chassis-adopt` aan (`git checkout -b chore/chassis-adopt`).
2. Verwijder goedgekeurde oude AI-regelbestanden en schrijf een compact project-`AGENTS.md` (model: `<plugin-root>\templates\winui3-app\AGENTS.md`, met de echte projectpaden).
3. Zorg voor `Directory.Build.props` (centrale SemVer + PE-metadata met overgenomen versie), `app.manifest` (`asInvoker`, `PerMonitorV2`), AV-veilige `.csproj` (`WindowsPackageType=None`, `SelfContained=true`, `WindowsAppSDKSelfContained=true`, `PublishSingleFile=false`, geen `EnableCompressionInSingleFile=true`, `Content Include` voor `Data\changelog.json` en `Data\faq.json`).
4. Maak of werk `.chassis.json` (`projectType: "winui3"`, `blueprintVersion: "0.3.1"`, echte relatieve `dataFiles`-paden, gekozen `license`, overgenomen `version`) en `LICENSE` bij.

## 4. Chassis-shell conformeren & domeinpagina's inhangen
- Neem ontbrekende kernbestanden over uit `<plugin-root>\templates\winui3-app\src\__APP_NAME__\` en pas namespaces en app-namen aan (`Themes/ChassisTheme.xaml`, `Models/*`, `Services/*`, `Views/KnowledgeChangelogPage.*`, `Views/SettingsPage.*`). Neem bestaande app-instellingen op in `Models/AppSettings.cs` en `Views/SettingsPage.xaml`.
- Bouw `MainWindow.xaml(.cs)` om naar de 2-laags topbar (`MicaBackdrop Kind="BaseAlt"`, custom TitleBar met icoon, naam, versiebadge en `?`/`F1`; laag 2 met navigatie-pills links voor de domeinpagina's en `Instellingen` (`Ctrl+,`) rechts). Verwijder verouderde sidebar-/thema-code en losse About-/Changelog-schermen.
- Schoon bestaande domeinpagina's licht op: vervang hardcoded kleuren/achtergronden door `ThemeResource`-brushes zodat Licht/Donker direct zonder flitsen werkt; laat domeinlogica en indeling intact.
- Migreer bestaande `CHANGELOG.md`- of release-historie naar `Data/changelog.json` (helder eindgebruikers-Nederlands, `dd-MM-yyyy`, tags `Toegevoegd`/`Gewijzigd`/`Opgelost`, bovenste release `isCurrent: true`) en genereer een eerste `Data/faq.json` op basis van de echte app-functies.

## 5. Valideren, bouwen & committen
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "<plugin-root>\scripts\validate-chassis.ps1" -ProjectDir "<ProjectDir>"
dotnet build "<SlnOfCsproj>" -c Debug -p:Platform=x64
```
Los eventuele validatie- of buildfouten op en maak een Conventional Commit (`chore(chassis): conformeer project aan Chassis-standaard`).
