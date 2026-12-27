# __DISPLAY_NAME__ — Projectcontext & Sessie-overdracht

> **Voor nieuwe sessies of een andere computer (token-efficiëntie):**
> Lees eerst dit bestand en draai hooguit `git log -n 5 --oneline` + `git status --short`. Open daarna alleen de bestanden die direct nodig zijn voor de gevraagde taak; sla `bin/`, `obj/` en `publish/` altijd over.

## Doel & Metadata
- **App:** __DISPLAY_NAME__ (`__APP_NAME__`)
- **Omschrijving:** __APP_DESCRIPTION__
- **Huidige versie:** `__APP_VERSION__` (SemVer — synchroon met `Directory.Build.props`, `.chassis.json` en `Data/changelog.json`)
- **Auteur & Licentie:** __AUTHOR__ — GNU GPLv3 (`LICENSE`)
- **Blauwdruk:** Chassis (Windows 11 WinUI 3 op `.NET 10 LTS`, Fluent Design 2 / Mica Alt)

## Projectkaart
- `Directory.Build.props` — Centrale SemVer-versie, PE-metadata en compilerinstellingen.
- `src/__APP_NAME__/__APP_NAME__.csproj` — WinUI 3 projectconfiguratie (Unpackaged `.exe`, AV-veilig, `PublishSingleFile=false`).
- `src/__APP_NAME__/MainWindow.xaml(.cs)` — 2-laags compacte Mica Alt topbar, sneltoetsen (`F1`, `Ctrl+,`, `Alt+1`) en paginanavigatie.
- `src/__APP_NAME__/Themes/ChassisTheme.xaml` — Fluent 2 theme tokens (standaard Windows 11 systeem-accentkleur; optionele override op één plek).
- `src/__APP_NAME__/Views/` — `HomePage` (hoofdscherm), `KnowledgeChangelogPage` (Kennisbank & Changelog), `SettingsPage` (Instellingen).
- `src/__APP_NAME__/Services/` — `AppPaths` (Unpackaged + MSIX-ready), `SettingsService`, `ThemeService` (synchroon zonder flitsen), `WindowStateService`, `ContentService`.
- `src/__APP_NAME__/Data/` — `changelog.json` (eindgebruikers-changelog) en `faq.json` (Kennisbank).

## Standaard & Werkwijze
- Volg strikt **Fluent Design 2** (https://fluent2.microsoft.design) met **Mica Alt**, native WinUI 3 controls, 4 px-grid, Segoe UI Variable en Segoe Fluent Icons.
- **Anti-bloat & AV-veiligheid:** geen zware frameworks, geen telemetrie, nooit `PublishSingleFile=true` of packers/obfuscatoren.
- **Commits & Bijwerken:** na iedere afgeronde actie een gerichte Conventional Commit + `Data/changelog.json` bijwerken in helder eindgebruikers-Nederlands. Gebruik `/chassis-update-project` voor SemVer-bumps en het synchroon bijwerken van `changelog.json`, `faq.json` en de sectie *Laatste status* hieronder.

## Laatste status & recente wijzigingen
- **__APP_VERSION__ (__RELEASE_DATE__):** Initiële opzet vanuit de Chassis-blauwdruk (Mica Alt shell, Kennisbank & Changelog, Instellingen en lokale `settings.json`).
