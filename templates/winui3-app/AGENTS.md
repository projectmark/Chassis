# __DISPLAY_NAME__ — Projectcontext (`v__APP_VERSION__`)

> **Nieuwe sessie / andere computer (token-efficiëntie):**
> Lees eerst dit bestand en draai hooguit `git log -n 5 --oneline` + `git status --short`. Open alleen bestanden die direct nodig zijn voor de taak; negeer `bin/`, `obj/` en `publish/`. De algemene bouw-, Fluent 2- en AV-regels komen uit de **Chassis**-plugin (zie `.chassis.json`).

## Doel & Metadata
- **App:** __DISPLAY_NAME__ (`__APP_NAME__`) — __APP_DESCRIPTION__
- **Versie:** `__APP_VERSION__` (synchroon in `Directory.Build.props`, `.chassis.json`, `Data/changelog.json` en dit bestand)
- **Auteur & Licentie:** __AUTHOR__ — GNU GPLv3 (`LICENSE`)

## Projectkaart
- `Directory.Build.props` — Centrale SemVer-versie en PE-metadata.
- `src/__APP_NAME__/MainWindow.xaml(.cs)` — 2-laags compacte Mica Alt topbar (`F1` Kennisbank/Changelog, `Ctrl+,` Instellingen, `Alt+1` Overzicht).
- `src/__APP_NAME__/Themes/ChassisTheme.xaml` — Fluent 2 tokens & enige plek voor een eventuele accent-override.
- `src/__APP_NAME__/Views/` — `HomePage` (domeinscherm), `KnowledgeChangelogPage`, `SettingsPage`.
- `src/__APP_NAME__/Services/` — `AppPaths` (Unpackaged + MSIX-ready), `SettingsService`, `ThemeService`, `WindowStateService`, `ContentService`.
- `src/__APP_NAME__/Data/` — `changelog.json` (eindgebruikers-Nederlands) en `faq.json` (Kennisbank).

## Domeinnotities
- *(Noteer hier kort app-specifieke keuzes, services of API's zodra de domeinlogica groeit.)*

## Laatste status & recente wijzigingen
- **__APP_VERSION__ (__RELEASE_DATE__):** Initiële opzet vanuit Chassis `__CHASSIS_VERSION__` (Mica Alt shell, Kennisbank & Changelog, Instellingen).
