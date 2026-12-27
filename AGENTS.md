# Chassis — Projectcontext & Sessie-overdracht

> **Voor nieuwe sessies of een andere computer (token-efficiëntie):**
> Lees eerst dit bestand en draai alleen indien nodig `git log -n 8 --oneline` en `git status --short`. Doorzoek niet onnodig alle submappen van `templates/` tenzij je specifiek aan de template werkt.

## Doel van dit project
**Chassis** (huidige versie: **`0.2.0`**) is zowel de **Git-bronrepository** als de installeerbare **Antigravity-plugin** voor native **Windows 11-desktopapps** op **WinUI 3 + .NET 10 LTS** volgens **Fluent Design 2** (https://fluent2.microsoft.design, Mica Alt).

## Projectkaart (waar staat wat)
- `plugin.json` — Antigravity plugin-manifest (`name: chassis`, `version: 0.2.0`, `logo: assets/logo.png`).
- `rules/AGENTS.md` — Scoped plugin-regels (actief bij `.chassis.json`, WinUI 3 `.csproj` of expliciete Chassis-vraag).
- `skills/chassis-new-app/` — Slash command `/chassis-new-app` (nieuw project scaffolden + Git-init + initiële commit).
- `skills/chassis-update-project/` — Slash command `/chassis-update-project` (SemVer bumpen, `changelog.json`, `faq.json` & project-`AGENTS.md` bijwerken, valideren).
- `skills/chassis-recipes/` — Slash command `/chassis-recipes` (interactief multi-select keuzemenu dat dynamisch alle `.md`-recepten uit `references/` leest).
- `scripts/` — `new-chassis-app.ps1`, `validate-chassis.ps1`, `install-plugin.ps1` (in-place sync via `robocopy /MIR` naar `%USERPROFILE%\.gemini\config\plugins\chassis`).
- `templates/winui3-app/` — Volledige, compileerbare WinUI 3 (.NET 10 LTS) starter-template met 2-laags compacte Mica Alt shell, Kennisbank & Changelog, Instellingen en eigen `AGENTS.md`.
- `assets/` — Definitief Fluent 2 icoon (`logo.png` transparant 512×512 + multi-size `app-icon.ico`).

## Standaard & Guardrails
- **Stack:** WinUI 3 op `.NET 10 LTS` (`net10.0-windows10.0.19041.0`), `Microsoft.WindowsAppSDK 1.8.260416003`, `Microsoft.Windows.SDK.BuildTools 10.0.26100.4654`.
- **Visueel:** Strikt **Fluent Design 2** (https://fluent2.microsoft.design) met **Mica Alt**, Windows 11 systeem-accentkleur, Nederlandse standaard-UI en directe synchrone Licht/Donker/Systeem-wissel zonder flitsen.
- **AV-veilig & Store-ready:** Standaard Unpackaged `.exe` (`WindowsPackageType=None`, `PublishSingleFile=false`, nooit packers/obfuscatoren, volledige PE-metadata in `Directory.Build.props`, `app.manifest` met `asInvoker` + `PerMonitorV2`), met `AppPaths` klaar voor latere MSIX/Store-distributie.
- **Licentie & Versies:** **GNU GPLv3** (`LICENSE`) en **SemVer** zonder `-beta` tenzij expliciet gewenst.
- **Werkwijze bij wijzigingen aan Chassis:**
  1. Werk bij inhoudelijke wijzigingen deze sectie *Recente wijzigingen* kort bij (max. 5–6 bullets).
  2. Maak een gerichte Conventional Commit (`feat(...)`, `fix(...)`, `refactor(...)`, `docs(...)`).
  3. Synchroniseer de live plugin met:
     `powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\install-plugin.ps1`

## Recente wijzigingen
- **0.2.0:** Versienummer gebumpt naar `0.2.0` zonder `-beta` (nieuwe apps starten standaard op `0.1.0`) en sessie-overdracht (`AGENTS.md`) toegevoegd aan zowel Chassis zelf als de starter-template.
- **Fluent 2 aangescherpt:** Bindende Fluent Design 2-richtlijnen met referentie naar https://fluent2.microsoft.design toegevoegd aan `rules/AGENTS.md`.
- **Interactieve recipes:** `/chassis-recipes` toont nu een dynamisch multi-select keuzemenu op basis van `skills/chassis-recipes/references/*.md`.
- **Skills opgeschoond:** `chassis-changelog-faq` hernoemd naar `/chassis-update-project`, alle oude app-specifieke verwijzingen opgeruimd en `install-plugin.ps1` omgezet naar in-place `robocopy /MIR`-sync.
- **Initiële bouw (0.1.0):** Complete compileerbare WinUI 3 (.NET 10 LTS) starter-template geverifieerd op 0 warnings / 0 errors + Fluent 2 icoon verwerkt.
