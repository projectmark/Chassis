# Chassis — Maintainer Context (`v0.2.0`)

> **Nieuwe sessie / andere computer (token-efficiëntie):**
> Lees eerst dit bestand (de algemene Chassis-bouwstandaard staat al in `rules/AGENTS.md`). Draai alleen indien nodig `git log -n 6 --oneline` en `git status --short`. Open `templates/winui3-app/` alleen als je aan de starter-template zelf werkt.

## Doel
Git-bronrepository van **Chassis** (`v0.2.0`): de Windows 11 WinUI 3 (.NET 10 LTS / Fluent Design 2) app-blauwdruk en installeerbare Antigravity-plugin.

## Structuur
- `plugin.json` — Plugin-manifest (`name: chassis`, `version: 0.2.0`, `logo: assets/logo.png`).
- `rules/AGENTS.md` — Compacte, scoped plugin-regels (wordt globaal geladen; houd onder ~4 KB voor laag tokenverbruik).
- `skills/` — Slash commands `/chassis-new-app`, `/chassis-update-project`, `/chassis-update-kb`, `/chassis-update-changelog`, `/chassis-update-readme`, `/chassis-review-settings` en `/chassis-recipes` (`references/*.md` vormt dynamisch het keuzemenu).
- `scripts/` — `new-chassis-app.ps1` (scaffolder), `validate-chassis.ps1` (projectvalidator), `install-plugin.ps1` (in-place `robocopy /MIR`-sync naar `%USERPROFILE%\.gemini\config\plugins\chassis`).
- `templates/winui3-app/` — Compileerbare starter-template (`Microsoft.WindowsAppSDK 1.8.260416003`, `BuildTools 10.0.26100.4654`).
- `assets/` — `logo.png` (512×512 transparant) en `app-icon.ico` (16–256 px).

## Werkwijze bij wijzigingen aan Chassis
1. Houd `rules/AGENTS.md` en `SKILL.md`-bestanden compact (geen doublures met `README.md`).
2. Werk bij inhoudelijke wijzigingen *Recente wijzigingen* hieronder bij (max. 5 bullets) en maak een Conventional Commit.
3. Synchroniseer direct de geïnstalleerde plugin:
   `powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\install-plugin.ps1`

## Recente wijzigingen
- **Plugin-audit & token-optimalisatie:** `rules/AGENTS.md` onder 4 KB gebracht, alle 7 `SKILL.md` frontmatters & bodies sterk ingekort, validatie aangescherpt (`Directory.Build.props`-sync, top-release, FAQ-id's, skill-frontmatter) en template-consistentie hersteld (`faq.json`-typefout, `SettingsPage.xaml` 4 px-grid + `AutomationProperties.Name`).
- **Nieuw slash command (`/chassis-update-readme`):** Genereert of werkt `README.md` bij in de hybride Chassis-layout (gecentreerde header, verplichte AI-disclaimer, Highlights, Overzicht & Auteurs, Gebruik, Installatie en Feedback).
- **Nieuwe slash commands:** `/chassis-update-kb`, `/chassis-update-changelog` (met optionele automatische SemVer-bump via keuzemenu) en `/chassis-review-settings` toegevoegd.
- **0.2.0 (token-optimalisatie):** Overlap tussen `rules/AGENTS.md`, project-`AGENTS.md` en skills geschrapt (~50% minder always-on tokens met behoud van alle strikte richtlijnen) en plugin-padresolutie direct in skills verankerd.
- **0.2.0:** Versie gebumpt naar `0.2.0` zonder `-beta` (nieuwe apps starten op `0.1.0`) en `AGENTS.md` sessie-overdracht toegevoegd aan Chassis en starter-template.
