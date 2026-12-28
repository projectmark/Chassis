---
name: chassis-recipes
description: Add Chassis recipes: SemVer, Git, license, feedback, README, or WinUI 3 tray, startup, MSIX, AV-safe.
---

# Chassis — Projectrecepten (`/chassis-recipes`)

`<plugin-root>` is twee mappen boven dit bestand; recepten staan in `./references/universal/` en `./references/winui3/`.

## Receptenindex (gebruik direct voor het keuzemenu — lees vooraf geen referentiebestanden)

| ID | Scope | Doel |
| :--- | :--- | :--- |
| `semver` | `[Universeel]` | SemVer (`MAJOR.MINOR.PATCH`) + eindgebruikers-changelog |
| `git-workflow` | `[Universeel]` | Git init, `.gitignore` en auto-commit zonder push |
| `set-license` | `[Universeel]` | Licentie kiezen (`LICENSE`), metadata en optionele SPDX-headers |
| `feedback-button` | `[Universeel]` | GitHub-feedbackknop (Issues/Discussions) + optionele issue forms |
| `readme-structure` | `[Universeel]` | Chassis README-indeling met badges en AI-disclaimer |
| `tray-icon` | `[WinUI 3]` | Native Win32 systeemvakicoon (`Shell_NotifyIconW`) |
| `startup-windows` | `[WinUI 3]` | Opstarten met Windows (HKCU Run + MSIX StartupTask) |
| `msix-store-upgrade` | `[WinUI 3]` | Overstap naar MSIX / Microsoft Store |
| `av-safe-release` | `[WinUI 3]` | AV-veilig publiceren zonder false positives |

## Stappen
1. **Detecteer projecttype:** `winui3` (`.chassis.json` `"projectType": "winui3"` of ontbrekend, of `.csproj` met `<UseWinUI>true</UseWinUI>`), anders `generic`.
2. **Keuzemenu (tenzij al genoemd):** gebruik `ask_question` (`is_multi_select: true`) met alle `[Universeel]`-recepten en — alleen bij `winui3` — alle `[WinUI 3]`-recepten uit de index.
3. **Basis (bij `generic` zonder `.chassis.json`/`AGENTS.md`):**
   - Maak `.chassis.json` (`"schema": "chassis/v1"`, `"projectType": "generic"`, `"displayName"`, `"version"` of `"0.1.0"`, `"blueprintVersion": "<versie uit plugin.json>"`, `"recipes": []`).
   - Maak compact project-`AGENTS.md` met doel, stack en lege sectie `## Actieve Chassis-regels`.
4. **Voer alleen gekozen recepten uit:** lees uitsluitend de gekozen `./references/<scope>/<id>.md`-bestanden, pas ze lichtgewicht toe (koppel WinUI 3-opties aan `AppSettings.cs` + `SettingsPage.xaml`) en voeg elke `id` toe aan `"recipes"` in `.chassis.json`.
5. **Valideer & commit:** draai `<plugin-root>\scripts\validate-chassis.ps1 -ProjectDir "<ProjectDir>"` en maak een Conventional Commit (bij WinUI 3 werk zo nodig `Data/changelog.json` / `Data/faq.json` bij).
