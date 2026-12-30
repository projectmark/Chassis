# Chassis — Maintainer Context (`v0.6.2`)

> Lees eerst dit bestand (de Chassis-standaard staat in `rules/AGENTS.md`). Draai zo nodig `git log -n 5 --oneline` en `git status --short`. Open `templates/winui3-app/` alleen bij template-werk.

## Doel & Structuur
Git-bronrepo van **Chassis** (`v0.6.2`): WinUI 3 (.NET 10 LTS / Fluent 2) app-blauwdruk + universele projectrecepten als Antigravity-plugin.
- `plugin.json` — Manifest (`name: chassis`, `version: 0.6.2`, `logo: assets/logo.png`).
- `rules/AGENTS.md` — Compacte, scoped regels (≤ 1,65 KB; WinUI 3 alleen bij `winui3`).
- `skills/` — `/chassis-new-app`, `/chassis-adopt`, `/chassis-recipes` (met ingebouwde receptenindex), `/chassis-update-project`, `/chassis-update-changelog`, `/chassis-update-kb`, `/chassis-update-readme`, `/chassis-check-fluent`.
- `skills/chassis-recipes/references/` — `universal/*.md` (`semver`, `git-workflow`, `set-license`, `feedback-button`, `readme-structure`) en `winui3/*.md` (`tray-icon`, `startup-windows`, `msix-store-upgrade`, `av-safe-release`).
- `scripts/` — `new-chassis-app.ps1` (XML/JSON/C#-escaping, `git config user.name`, `__CHASSIS_VERSION__`), `sync-chassis-shell.ps1` (deterministische shell-kopie bij adoptie), `check-chassis-state.ps1` (`-IncludeChanges`, `pluginVer`, `remote`, `readmeLangs`, `kb_ui`-aantallen), `audit-chassis-adopt.ps1` (`ALREADY_CONFORM`), `audit-fluent2.ps1` (`-MaxFindings`), `validate-chassis.ps1` (`-WithFluent`, `plugin.json`), `install-plugin.ps1` (5 self-audits incl. `rules/AGENTS.md ≤ 1,65 KB`, `SKILL.md ≤ 2,8 KB`, repo-validatie & Fluent 2-check + `robocopy /MIR`-sync excl. zichzelf).
- `templates/winui3-app/` — Compileerbare starter-template (`WindowsAppSDK 1.8.260416003`, `BuildTools 10.0.26100.4654`; `LICENSE` en `assets/` komen uit repo-root).

## Actieve Chassis-regels
- **Git-workflow:** commit na elke afgeronde prompt met wijzigingen lokaal met een Conventional Commit; push nooit automatisch.
- **Licentie:** valt onder `GPL-3.0-or-later` (`LICENSE`).
- **README-structuur:** houd `README.md` en `README.en.md` bij via `/chassis-update-readme` met verplichte AI-disclaimer.

## Werkwijze
1. Houd `rules/AGENTS.md` (≤ 1,65 KB) en `SKILL.md`-bestanden (≤ 2,8 KB) compact.
2. Werk *Recente wijzigingen* bij (max. 5 bullets) en maak een Conventional Commit.
3. Synchroniseer de plugin: `powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\install-plugin.ps1`

## Recente wijzigingen
- **0.6.2:** Verplichte ondersteuning voor **Nederlands én Engels (NL+EN)** in `rules/AGENTS.md`, `chassis-adopt`, `chassis-new-app`, `chassis-check-fluent`, `chassis-update-changelog`, `chassis-update-kb`, `chassis-update-project`, `semver.md`, validatie-/auditscripts (`Added`/`Changed`/`Fixed`, `All`, EN-secties in `SettingsPage`), WinUI 3-template (`.chassis.json` `languages`, `ChangelogModels`, `KnowledgeChangelogPage`) en beide README's.
- **0.6.1:** Volledige adoptieshell in `sync-chassis-shell.ps1` (incl. `AppSettings`, `SettingsPage`, `Data/*.json` en `-Version`), scherpere `validate-chassis.ps1`-checks (`feedback-button`, `AssemblyVersion`/`FileVersion`, `LicenseName`, altijd `generic` manifest-sync en `README.md`/`README.en.md`), `readmeEnCommits` en geen valse `PARTIAL` voor `semver` in `check-chassis-state.ps1`, Hoog Contrast + `LibraryImport` + gesplitste `SettingsPage`-kaarten + `LineHeight="20"` in WinUI 3-template, aangescherpte scope in `rules/AGENTS.md`, `DOTNET_CLI_TELEMETRY_OPTOUT=1` + preflight in skills en gelijke GitHub-URL (`Chassis`).
- **0.6.0:** Token-efficiëntie over alle lagen (`rules/AGENTS.md ≤ 1,65 KB`, `SKILL.md ≤ 2,8 KB`, compact template-`AGENTS.md`), nieuw `sync-chassis-shell.ps1`, uitgebreid `check-chassis-state.ps1` (`-IncludeChanges`, `pluginVer`, `remote`, `readmeLangs`, `readmeEn`, `kb_ui`-aantallen), `validate-chassis.ps1 -WithFluent`, `audit-fluent2.ps1 -MaxFindings`, XML/JSON/C#-escaping in `new-chassis-app.ps1`, `av-safe-release` + dynamische versie in template, schema-conform `.chassis.json` in repo-root, scherpere `ask_question`-flows en 5 self-audits in `install-plugin.ps1`.
- **0.5.0:** Token-vriendelijke preflight-/idempotentiechecks voor alle 8 commando's via nieuw script `scripts/check-chassis-state.ps1` (`ACTIVE`/`PARTIAL`/`NONE`, git-delta's, `verSync`, 0 extra bytes in `rules/AGENTS.md`), `ALREADY_CONFORM` in `audit-chassis-adopt.ps1` en duplicaat-/artefactchecks in `validate-chassis.ps1`.
- **0.4.1:** Token-optimalisatie (`rules/AGENTS.md ≤ 2,2 KB` incl. Type Ramp/`4/8 px`/`HighContrast`, Progressive Disclosure in `chassis-update-readme`, `SKILL.md ≤ 3,5 KB`-audit), ~916 KB dubbele assets verwijderd, scherpere skill-triggers, verplichte SemVer-keuze in `/chassis-update-project`, `audit-fluent2.ps1` in `/chassis-new-app` & `/chassis-adopt`, `LicenseName` in `set-license`, en `Instellingen → Thema` in `faq.json`.
