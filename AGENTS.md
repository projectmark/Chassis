# Chassis — Maintainer Context (`v0.3.1`)

> **Nieuwe sessie / andere computer (token-efficiëntie):**
> Lees eerst dit bestand (de algemene Chassis-bouwstandaard staat al in `rules/AGENTS.md`). Draai alleen indien nodig `git log -n 6 --oneline` en `git status --short`. Open `templates/winui3-app/` alleen als je aan de starter-template zelf werkt.

## Doel
Git-bronrepository van **Chassis** (`v0.3.1`): de Windows 11 WinUI 3 (.NET 10 LTS / Fluent Design 2) app-blauwdruk én universele projectrecepten voor alle projecttypen (zoals web-, site- en scriptprojecten), verpakt als installeerbare Antigravity-plugin.

## Structuur
- `plugin.json` — Plugin-manifest (`name: chassis`, `version: 0.3.1`, `logo: assets/logo.png`).
- `rules/AGENTS.md` — Compacte, scoped plugin-regels (strikt onder 4 KB; WinUI 3-regels alleen bij `winui3`, bij `generic` gelden alleen `## Actieve Chassis-regels` uit project-`AGENTS.md`).
- `skills/` — Slash commands `/chassis-new-app` (WinUI 3 én universeel), `/chassis-adopt` (bestaande WinUI 3-app conformeren), `/chassis-update-project`, `/chassis-update-kb`, `/chassis-update-changelog`, `/chassis-update-readme` (NL/EN/tweetalig + BetterDutchie-check), `/chassis-review-settings` en `/chassis-recipes`.
- `skills/chassis-recipes/references/` — Gesplitst in `universal/*.md` (`semver`, `git-workflow`, `set-license`, `feedback-button`, `readme-structure`) en `winui3/*.md` (`tray-icon`, `startup-windows`, `msix-store-upgrade`, `av-safe-release`).
- `scripts/` — `new-chassis-app.ps1` (scaffolder), `audit-chassis-adopt.ps1` (audit voor `/chassis-adopt`), `validate-chassis.ps1` (validator voor `winui3` en `generic`, dynamische licentiecontrole), `install-plugin.ps1` (in-place `robocopy /MIR`-sync naar `%USERPROFILE%\.gemini\config\plugins\chassis`).
- `templates/winui3-app/` — Compileerbare starter-template (`Microsoft.WindowsAppSDK 1.8.260416003`, `BuildTools 10.0.26100.4654`).
- `assets/` — `logo.png` (512×512 transparant) en `app-icon.ico` (16–256 px).

## Werkwijze bij wijzigingen aan Chassis
1. Houd `rules/AGENTS.md` en `SKILL.md`-bestanden compact (geen doublures met `README.md`).
2. Werk bij inhoudelijke wijzigingen *Recente wijzigingen* hieronder bij (max. 5 bullets) en maak een Conventional Commit.
3. Synchroniseer direct de geïnstalleerde plugin:
   `powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\install-plugin.ps1`

## Recente wijzigingen
- **0.3.1 (/chassis-adopt):** Nieuw command `/chassis-adopt` en auditscript `scripts/audit-chassis-adopt.ps1` toegevoegd om bestaande WinUI 3 (.NET 10) apps op te schonen (oude AI-regels, build-conflicten, verouderde shell) en te conformeren aan Chassis.
- **0.3.0 (universele recepten & non-WinUI 3):** `.chassis.json` uitgebreid met `projectType` (`winui3`/`generic`) en `recipes`; recepten gesplitst in `universal/` (SemVer, Git-workflow, Set-License, GitHub Feedback-knop, README-structuur) en `winui3/`; `/chassis-new-app`, `/chassis-update-readme` (NL/EN/tweetalig + BetterDutchie-koppeling), `/chassis-update-changelog`, `/chassis-update-project` en `validate-chassis.ps1` universeel gemaakt.
- **Plugin-audit & token-optimalisatie:** `rules/AGENTS.md` onder 4 KB gebracht, alle 7 `SKILL.md` frontmatters & bodies sterk ingekort, validatie aangescherpt (`Directory.Build.props`-sync, top-release, FAQ-id's, skill-frontmatter) en template-consistentie hersteld (`faq.json`-typefout, `SettingsPage.xaml` 4 px-grid + `AutomationProperties.Name`).
- **Nieuw slash command (`/chassis-update-readme`):** Genereert of werkt `README.md` bij in de Chassis-layout (gecentreerde header, verplichte AI-disclaimer, Highlights, Overzicht & Auteurs, Gebruik, Installatie en Feedback).
- **Nieuwe slash commands:** `/chassis-update-kb`, `/chassis-update-changelog` (met optionele automatische SemVer-bump via keuzemenu) en `/chassis-review-settings` toegevoegd.
