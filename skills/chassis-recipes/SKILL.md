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
1. **Preflight (status & projecttype):** draai `powershell -NoProfile -ExecutionPolicy Bypass -File "<plugin-root>\scripts\check-chassis-state.ps1" -ProjectDir "<ProjectDir>"` voor `type` (`winui3`/`generic`) en receptstatus (`ACTIVE`/`PARTIAL`/`NONE`).
2. **Keuzemenu / directe aanroep:**
   - **Direct genoemd** (bijv. `/chassis-recipes git`): is het recept `ACTIVE`? **Lees het referentiebestand niet**, meld kort dat het al actief is en stop (uitzondering `set-license`: meld de huidige licentie en ga alleen door als de gebruiker een andere wil).
   - **Keuzemenu:** gebruik `ask_question` (`is_multi_select: true`) met alleen `NONE`- en `PARTIAL`-recepten (`PARTIAL` labelen als *(aanvullen)*) voor het gedetecteerde projecttype; noem in 1 zin welke recepten al `ACTIVE` zijn.
3. **Basis (bij `generic` zonder `.chassis.json`/`AGENTS.md`):**
   - Maak `.chassis.json` (`"schema": "chassis/v1"`, `"projectType": "generic"`, `"displayName"`, `"version"` of `"0.1.0"`, `"blueprintVersion": "<versie uit plugin.json>"`, `"recipes": []`).
   - Maak compact project-`AGENTS.md` met doel, stack en lege sectie `## Actieve Chassis-regels`.
4. **Alleen gekozen `NONE`/`PARTIAL`-recepten (upsert):** lees uitsluitend de gekozen `./references/<scope>/<id>.md`-bestanden. Vul bij `PARTIAL` alleen ontbrekende bestanden/secties aan; overschrijf bestaande bestanden niet blind en voeg nooit dubbele entries toe aan `.chassis.json` `"recipes"` of `AGENTS.md`. Koppel WinUI 3-opties aan `AppSettings.cs` + `SettingsPage.xaml`.
5. **Valideer & commit:** draai `<plugin-root>\scripts\validate-chassis.ps1 -ProjectDir "<ProjectDir>"` en maak een Conventional Commit (bij WinUI 3 werk zo nodig `Data/changelog.json` / `Data/faq.json` bij).
