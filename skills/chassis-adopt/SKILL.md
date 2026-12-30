---
name: chassis-adopt
description: Audit and conform an existing WinUI 3 (.NET 10) app to Chassis, preserving domain logic.
---

# Chassis — Adoptie (`/chassis-adopt`)

`<plugin-root>` = twee mappen omhoog.

## 1. Audit
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "<plugin-root>\scripts\audit-chassis-adopt.ps1" -ProjectDir "<ProjectDir>"
```
- `ALREADY_CONFORM`? Stop zonder wijzigingen (verwijs evt. naar `/chassis-check-fluent` of `/chassis-recipes`).
- Geen WinUI 3? Stop en verwijs naar `/chassis-recipes` of `/chassis-new-app`. `.NET 8/9`: plan upgrade naar `net10.0-windows10.0.19041.0`.
- Lees kort `MainWindow.xaml(.cs)`, `App.xaml(.cs)` en namen van domeinpagina's.

## 2. Plan & akkoord (vóór wijzigingen)
Toon 3 blokken:
1. **Verwijderen:** oude AI-regels (`.cursorrules`, `CLAUDE.md`, `copilot-instructions.md`, `.agent/`, `.antigravity/`, oude `AGENTS.md`), losse `About`/`Help`/`Changelog`/`WhatsNew`-views en sidebar-/thema-code.
2. **Vervangen/Toevoegen:** `.chassis.json` (echte `dataFiles` + `"av-safe-release"`), `Directory.Build.props`, `app.manifest`, AV-veilige `.csproj`, shell via `sync-chassis-shell.ps1`, `Data/*.json`, compact `AGENTS.md`.
3. **Behouden:** structuur, domeinlogica, versie, changelog.

Eén `ask_question`-kaart (relevante keuzes):
- **Uitvoering:** *(Recommended) Branch `chore/chassis-adopt`* / *Huidige branch* / *Annuleren*.
- *(Afwijkende licentie)*: *Huidige (`<ID>`) behouden* / *GNU GPLv3*.
- *(Ontbrekende/oude README)*: *Bijwerken* / *Ongemoeid*.

## 3. Uitvoeren
1. Maak evt. `git checkout -b chore/chassis-adopt`, ruim oude AI-regels op, schrijf compact `AGENTS.md` (model: `templates\winui3-app\AGENTS.md`).
2. Kopieer ontbrekende shell-bestanden:
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File "<plugin-root>\scripts\sync-chassis-shell.ps1" -ProjectDir "<ProjectDir>" -AppName "<RootNamespace>" -DisplayName "<DisplayName>" -LicenseId "<SPDX>" -Version "<Version>"
   ```
3. Werk `Directory.Build.props`, `app.manifest`, `.csproj` (`Content Include` voor `Data\*.json`), `.chassis.json` (incl. `"av-safe-release"`) en `LICENSE` bij.
4. Bouw `MainWindow.xaml(.cs)` om naar 2-laags Mica Alt topbar (`?`/`F1`, `Ctrl+,`), koppel `AppSettings`/`SettingsPage`, vervang vaste kleuren door `ThemeResource`, migreer `Data/*.json`.

## 4. Valideren & committen
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "<plugin-root>\scripts\validate-chassis.ps1" -ProjectDir "<ProjectDir>" -WithFluent
$env:DOTNET_CLI_TELEMETRY_OPTOUT='1'; dotnet build "<SlnOfCsproj>" -c Debug -p:Platform=x64 -nologo -v quiet
```
Commit: `chore(chassis): conformeer project aan Chassis-standaard`.
