---
name: chassis-new-app
description: Scaffold a new WinUI 3 (.NET 10) app or universal/web project with Chassis recipes.
---

# Chassis — Nieuw project (`/chassis-new-app`)

`<plugin-root>` = twee mappen omhoog.

**Preflight:** huidige map niet leeg en geen `TargetDir` genoemd? Stel `.\<AppName>` voor. Verwijs alleen naar `/chassis-adopt` (WinUI 3) of `/chassis-recipes` (overig) als de gebruiker het bestaande project wil omzetten. Overschrijf nooit een niet-lege map.

## 1. Projecttype (tenzij genoemd)
Via `ask_question`:
- **(Recommended) Windows 11 WinUI 3-app (.NET 10 LTS)** — volledige template.
- **Universeel / Web / Overig** — licht `.chassis.json` + `AGENTS.md` met recepten.

## Route A — WinUI 3
1. **Gegevens & opties:** vraag alleen wat ontbreekt: `AppName` (PascalCase), `TargetDir` (of `.\<AppName>`), `Description` (1 NL zin). Defaults: `DisplayName = AppName`, `Author = git config user.name` (fallback `Mark Tapking`), `Version = 0.1.0`.
   Vraag via `ask_question` (`is_multi_select: true`) eventuele extra recepten (lees geen `.md`-bestanden vooraf): `feedback-button`, `readme-structure`, `tray-icon`, `startup-windows`, `msix-store-upgrade`, `set-license`. (`semver`, `git-workflow`, GPLv3 en `av-safe-release` zitten al in de template.)
2. **Scaffold:**
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File "<plugin-root>\scripts\new-chassis-app.ps1" -AppName "<AppName>" -DisplayName "<DisplayName>" -TargetDir "<TargetDir>" -Description "<Description>" -Version "<Version>"
   ```
3. **Extra recepten:** lees en pas alleen gekozen recepten toe (vóór de build).
4. **Domein & check:** vervang placeholder in `Views/HomePage.xaml`, draai:
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File "<plugin-root>\scripts\validate-chassis.ps1" -ProjectDir "<TargetDir>" -WithFluent
   dotnet build "<TargetDir>\<AppName>.sln" -c Debug -p:Platform=x64 -nologo -v quiet
   ```
   Werk `Data/changelog.json` + `AGENTS.md` zo nodig bij en commit.

## Route B — Universeel / Web / Overig
1. **Gegevens:** vraag alleen wat ontbreekt (`DisplayName`, `TargetDir`, `Description`; default `Version = 0.1.0`).
2. **Basis:** maak `.chassis.json` (`chassis/v1`, `projectType: "generic"`, `displayName`, `version`, `blueprintVersion` uit `check-chassis-state.ps1` `pluginVer`, `recipes: []`) en compact `AGENTS.md` met `## Actieve Chassis-regels`.
3. **Recepten:** gebruik de `[Universeel]`-index uit `skills/chassis-recipes/SKILL.md` via `ask_question` (`is_multi_select: true`). Lees alleen gekozen recepten, valideer met `scripts\validate-chassis.ps1` en commit (indien Git actief).
