# Chassis — Maintainer Context (`v0.5.0`)

> Lees eerst dit bestand (de Chassis-standaard staat in `rules/AGENTS.md`). Draai zo nodig `git log -n 5 --oneline` en `git status --short`. Open `templates/winui3-app/` alleen bij template-werk.

## Doel & Structuur
Git-bronrepo van **Chassis** (`v0.5.0`): WinUI 3 (.NET 10 LTS / Fluent 2) app-blauwdruk + universele projectrecepten als Antigravity-plugin.
- `plugin.json` — Manifest (`name: chassis`, `version: 0.5.0`, `logo: assets/logo.png`).
- `rules/AGENTS.md` — Compacte, scoped regels (≤ 2,2 KB; WinUI 3 alleen bij `winui3`).
- `skills/` — `/chassis-new-app`, `/chassis-adopt`, `/chassis-recipes` (met ingebouwde receptenindex), `/chassis-update-project`, `/chassis-update-changelog`, `/chassis-update-kb`, `/chassis-update-readme`, `/chassis-check-fluent`.
- `skills/chassis-recipes/references/` — `universal/*.md` (`semver`, `git-workflow`, `set-license`, `feedback-button`, `readme-structure`) en `winui3/*.md` (`tray-icon`, `startup-windows`, `msix-store-upgrade`, `av-safe-release`).
- `scripts/` — `new-chassis-app.ps1` (vult `__CHASSIS_VERSION__`, kopieert `LICENSE` + `assets/`), `check-chassis-state.ps1` (compacte preflight-/idempotentiecheck), `audit-chassis-adopt.ps1` (`ALREADY_CONFORM`), `audit-fluent2.ps1`, `validate-chassis.ps1`, `install-plugin.ps1` (4 self-audits incl. `SKILL.md ≤ 3,5 KB` & Fluent 2-check + `robocopy /MIR`-sync excl. zichzelf).
- `templates/winui3-app/` — Compileerbare starter-template (`WindowsAppSDK 1.8.260416003`, `BuildTools 10.0.26100.4654`; `LICENSE` en `assets/` komen uit repo-root).

## Werkwijze
1. Houd `rules/AGENTS.md` (≤ 2,2 KB) en `SKILL.md`-bestanden (≤ 3,5 KB) compact.
2. Werk *Recente wijzigingen* bij (max. 5 bullets) en maak een Conventional Commit.
3. Synchroniseer de plugin: `powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\install-plugin.ps1`

## Recente wijzigingen
- **0.5.0:** Token-vriendelijke preflight-/idempotentiechecks voor alle 8 commando's via nieuw script `scripts/check-chassis-state.ps1` (`ACTIVE`/`PARTIAL`/`NONE`, git-delta's, `verSync`, 0 extra bytes in `rules/AGENTS.md`), `ALREADY_CONFORM` in `audit-chassis-adopt.ps1` en duplicaat-/artefactchecks in `validate-chassis.ps1`.
- **0.4.1:** Token-optimalisatie (`rules/AGENTS.md ≤ 2,2 KB` incl. Type Ramp/`4/8 px`/`HighContrast`, Progressive Disclosure in `chassis-update-readme`, `SKILL.md ≤ 3,5 KB`-audit), ~916 KB dubbele assets verwijderd, scherpere skill-triggers, verplichte SemVer-keuze in `/chassis-update-project`, `audit-fluent2.ps1` in `/chassis-new-app` & `/chassis-adopt`, `LicenseName` in `set-license`, en `Instellingen → Thema` in `faq.json`.
- **0.4.0:** `/chassis-review-settings` vervangen door `/chassis-check-fluent` (met on-demand `fluent2-windows.md`), nieuwe deterministische scanner `audit-fluent2.ps1`, `templates/winui3-app/` volledig gelijkgetrokken met Fluent 2 (`HighContrast`, Type Ramp, 4 px-raster, 4/8 px hoeken) en Self-audit 4 in `install-plugin.ps1`.
- **0.3.2:** Token-optimalisatie (`rules/AGENTS.md`, 8 skills, 9 recepten, receptenindex zonder pre-reads), dynamische `__CHASSIS_VERSION__`, dubbele template-`LICENSE` weg, fixes in `audit-chassis-adopt.ps1` & `validate-chassis.ps1`, en self-audit in `install-plugin.ps1`.
- **0.3.1:** `/chassis-adopt` en `scripts/audit-chassis-adopt.ps1` toegevoegd voor adoptie van bestaande WinUI 3-apps.
