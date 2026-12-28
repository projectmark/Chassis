---
name: chassis-recipes
description: Add Chassis recipes: SemVer, Git, license, feedback, README, or WinUI 3 tray, startup, MSIX, AV-safe.
---

# Chassis — Projectrecepten (`/chassis-recipes`)

`<plugin-root>` is twee mappen boven dit bestand; recepten staan in `./references/universal/` en `./references/winui3/`.

## Receptenindex (lees vooraf geen referentiebestanden)

| ID | Scope | Doel |
| :--- | :--- | :--- |
| `semver` | `[Universeel]` | SemVer (`MAJOR.MINOR.PATCH`) + changelog |
| `git-workflow` | `[Universeel]` | Git init, `.gitignore`, auto-commit zonder push |
| `set-license` | `[Universeel]` | Licentie (`LICENSE`), metadata, SPDX |
| `feedback-button` | `[Universeel]` | GitHub-feedbackknop + optionele issue forms |
| `readme-structure` | `[Universeel]` | Chassis README-indeling met AI-disclaimer |
| `tray-icon` | `[WinUI 3]` | Native Win32 systeemvakicoon |
| `startup-windows` | `[WinUI 3]` | Opstarten met Windows (HKCU / MSIX) |
| `msix-store-upgrade` | `[WinUI 3]` | Overstap naar MSIX / Microsoft Store |
| `av-safe-release` | `[WinUI 3]` | AV-veilig publiceren zonder false positives |

## Stappen
1. **Preflight (1 aanroep):** draai `powershell -NoProfile -ExecutionPolicy Bypass -File "<plugin-root>\scripts\check-chassis-state.ps1" -ProjectDir "<ProjectDir>"` voor `type`, `pluginVer`, `remote` en receptstatus (`ACTIVE`/`PARTIAL`/`NONE`).
2. **Keuze of directe aanroep:**
   - **Direct genoemd:** is het recept `ACTIVE`? Lees het `.md`-bestand niet, meld in 1 zin dat het al actief is en stop (uitzondering `set-license`: noem huidige licentie en ga alleen door bij wissel).
   - **Alle recepten voor dit `type` al `ACTIVE`:** stop direct met 1 melding (noem huidige licentie + tip `/chassis-recipes set-license`); toon geen leeg menu.
   - **Anders:** gebruik `ask_question` (`is_multi_select: true`) met alleen `NONE`/`PARTIAL` (`PARTIAL` als *(aanvullen)*) voor `type`. Noem in 1 zin welke al `ACTIVE` zijn.
3. **Basis (`generic` zonder `.chassis.json`/`AGENTS.md`):** maak `.chassis.json` (`schema: "chassis/v1"`, `projectType: "generic"`, `displayName`, `version`, `blueprintVersion: <pluginVer>`, `recipes: []`) en compact `AGENTS.md` met `## Actieve Chassis-regels`.
4. **Alleen gekozen recepten (upsert):** lees uitsluitend de gekozen `./references/<scope>/<id>.md`-bestanden. Bundel alle vervolgvragen uit meerdere gekozen recepten in **één `ask_question`-kaart**. Gebruik `remote` uit stap 1. Vul bij `PARTIAL` alleen aan; maak geen duplicaten in `"recipes"` of `AGENTS.md`. Koppel WinUI 3-opties aan `AppSettings.cs` + `SettingsPage.xaml`.
5. **Valideer & commit:** draai `scripts\validate-chassis.ps1 -ProjectDir "<ProjectDir>"` en maak een Conventional Commit (WinUI 3: werk zo nodig `Data/*.json` bij).
