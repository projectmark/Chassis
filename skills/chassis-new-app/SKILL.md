---
name: chassis-new-app
description: Scaffold a new WinUI 3 (.NET 10) app or universal/web project with Chassis recipes.
---

# Chassis — Nieuw project (`/chassis-new-app`)

`<plugin-root>` = twee mappen omhoog.

**Preflight:** draai `powershell -NoProfile -ExecutionPolicy Bypass -File "<plugin-root>\scripts\check-chassis-state.ps1" -ProjectDir "<TargetDir>"` (geeft `nonEmpty`, `pluginVer`). Niet leeg zonder `TargetDir`? Stel `.\<AppName>` voor (overschrijf nooit). Verwijs alleen naar `/chassis-adopt` (WinUI 3) of `/chassis-recipes` (overig) bij omzetten.

## 1. Projecttype (tenzij genoemd)
Via `ask_question`:
- **(Recommended) Windows 11 WinUI 3-app (.NET 10 LTS)** — volledige template.
- **Universeel / Web / Overig** — licht `.chassis.json` + `AGENTS.md` met recepten.

## Route A — WinUI 3
1. **Gegevens & opties:** vraag alleen wat ontbreekt: `AppName` (PascalCase), `TargetDir` (of `.\<AppName>`), `Description` (1 zin, NL/EN). Default: `DisplayName = AppName`, `Author = git config user.name` (fallback `Mark Tapking`), `Version = 0.1.0`.
   Vraag via `ask_question` (`is_multi_select: true`) extra recepten (lees geen `.md` vooraf): `feedback-button`, `readme-structure`, `tray-icon`, `startup-windows`, `msix-store-upgrade`, `set-license`. (`semver`, `git-workflow`, GPLv3, `av-safe-release` al in template.)
2. **Scaffold:**
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File "<plugin-root>\scripts\new-chassis-app.ps1" -AppName "<AppName>" -DisplayName "<DisplayName>" -TargetDir "<TargetDir>" -Description "<Description>" -Version "<Version>"
   ```
3. **Extra recepten:** lees en pas alleen gekozen recepten toe (vóór de build).
4. **Domein & check:** vul `Views/HomePage.xaml`, ondersteun NL+EN in UI en `Data/*.json`, draai:
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File "<plugin-root>\scripts\validate-chassis.ps1" -ProjectDir "<TargetDir>" -WithFluent
   $env:DOTNET_CLI_TELEMETRY_OPTOUT='1'; dotnet build "<TargetDir>\<AppName>.sln" -c Debug -p:Platform=x64 -nologo -v quiet
   ```
   Werk `Data/changelog.json` + `AGENTS.md` zo nodig bij en commit.

## Route B — Universeel / Web / Overig
1. **Gegevens:** vraag alleen wat ontbreekt (`DisplayName`, `TargetDir`, `Description`; default `Version = 0.1.0`).
2. **Basis:** maak `.chassis.json` (`chassis/v1`, `projectType: "generic"`, `displayName`, `version`, `blueprintVersion: <pluginVer>`, `recipes: []`) en compact `AGENTS.md` met `## Actieve Chassis-regels`.
3. **Recepten:** gebruik de `[Universeel]`-index uit `skills/chassis-recipes/SKILL.md` via `ask_question` (`is_multi_select: true`). Lees alleen gekozen recepten, valideer met `scripts\validate-chassis.ps1` en commit (indien Git actief).
