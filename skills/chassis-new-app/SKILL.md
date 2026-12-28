---
name: chassis-new-app
description: Scaffold a new WinUI 3 (.NET 10) app or universal/web project with Chassis recipes.
---

# Chassis — Nieuw project (`/chassis-new-app`)

`<plugin-root>` is twee mappen boven dit bestand.

**Preflight:** bestaat `TargetDir` al en is die niet leeg (of bevat die al `.chassis.json`)? Overschrijf niets, stop direct en verwijs naar `/chassis-adopt` (WinUI 3) of `/chassis-recipes` (overig).

## 1. Kies projecttype (tenzij expliciet genoemd)
Gebruik `ask_question`:
- **(Recommended) Windows 11 WinUI 3-app (.NET 10 LTS)** — volledige Chassis-template.
- **Universeel / Web / Overig project** — licht `.chassis.json` + `AGENTS.md` met keuze-recepten.

## Route A — WinUI 3-app
1. **Verzamel ontbrekende gegevens:** `AppName` (PascalCase C#-identifier), `DisplayName`, `TargetDir`, `Description` (1 NL zin), optioneel `Author` (standaard `Mark Tapking`) en `Version` (standaard `0.1.0`).
2. **Scaffold** (tokens, assets, `LICENSE`, Git-repo + initiële commit):
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File "<plugin-root>\scripts\new-chassis-app.ps1" -AppName "<AppName>" -DisplayName "<DisplayName>" -TargetDir "<TargetDir>" -Description "<Description>" -Author "<Author>" -Version "<Version>"
   ```
3. **Valideer & build:**
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File "<plugin-root>\scripts\validate-chassis.ps1" -ProjectDir "<TargetDir>"
   dotnet build "<TargetDir>\<AppName>.sln" -c Debug -p:Platform=x64
   ```
4. **Optionele recepten:** bied via `ask_question` (`is_multi_select: true`) eventueel extra recepten aan uit de index van `<plugin-root>\skills\chassis-recipes\SKILL.md` (lees vooraf geen referentiebestanden): `feedback-button`, `readme-structure`, `tray-icon`, `startup-windows`, `msix-store-upgrade`, `av-safe-release` of andere licentie via `set-license`.
5. **Domeinlogica & check:** vervang placeholder in `Views/HomePage.xaml`, voeg tabs toe in `MainWindow.xaml`, draai `powershell -NoProfile -ExecutionPolicy Bypass -File "<plugin-root>\scripts\audit-fluent2.ps1" -ProjectDir "<TargetDir>"`, werk `Data/changelog.json` + `AGENTS.md` bij en commit.

## Route B — Universeel / Web / Overig
1. **Verzamel:** `DisplayName`, `TargetDir`, `Description`, optioneel `Author` en `Version` (standaard `0.1.0`).
2. **Basisbestanden in `TargetDir`:**
   - `.chassis.json` (`"schema": "chassis/v1"`, `"projectType": "generic"`, `"displayName"`, `"version"`, `"blueprintVersion": "<versie uit plugin.json>"`, `"recipes": []`).
   - Compact `AGENTS.md` met doel, stack en `## Actieve Chassis-regels`.
3. **Bied universele recepten aan:** gebruik direct de `[Universeel]`-index uit `<plugin-root>\skills\chassis-recipes\SKILL.md` (lees vooraf geen referentiebestanden) via `ask_question` (`is_multi_select: true`).
4. **Uitvoeren, valideren & committen:** lees en volg alleen de gekozen `.md`-recepten, valideer met `scripts\validate-chassis.ps1 -ProjectDir "<TargetDir>"` en commit (indien `git-workflow` actief of Git aanwezig).
