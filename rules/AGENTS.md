# Chassis — WinUI 3 Blueprint & Universal Recipes

## Scope (strikt)
- **WinUI 3 / `.NET 10` / Fluent 2 / 2-laags topbar:** alleen actief bij `.chassis.json` met `"projectType": "winui3"` (of zonder `projectType`), `<UseWinUI>true</UseWinUI>` in `.csproj`, of expliciete WinUI 3-vraag.
- **Universeel (`"projectType": "generic"`):** negeer alle WinUI 3-/Fluent 2-regels; volg alleen `## Actieve Chassis-regels` in project-`AGENTS.md` + het aangeroepen command.
- **Overige projecten:** negeer volledig tenzij een Chassis-command wordt aangeroepen.

## Bouwstijl & Tokens (WinUI 3)
- Lage memory-/disk-footprint, native Windows API's; geen zware MVVM-/DI-frameworks of telemetrie-SDK's als code-behind/simpele service volstaat. Gebruik `System.Text.Json` source generation.
- **Sessie-start:** lees eerst project-`AGENTS.md` (+ max `git log -n 5 --oneline`); scan nooit `bin/`/`obj/`/`publish/`.
- Vraag alleen door bij onduidelijke domeinlogica, externe API's of afwijkende licentie/versie.

## Stack, AV & Licentie (WinUI 3)
- **.NET 10 LTS** (`net10.0-windows10.0.19041.0`), unpackaged `.exe` (`WindowsPackageType=None`, `SelfContained=true`, `WindowsAppSDKSelfContained=true`).
- **Verboden:** `PublishSingleFile=true`, `EnableCompressionInSingleFile=true`, packers (UPX), obfuscatoren.
- **Vereist:** PE-metadata in `Directory.Build.props`, `app.manifest` (`asInvoker`, `PerMonitorV2`), data via `AppPaths`.
- **Licentie & SemVer:** standaard **GNU GPLv3** (`LICENSE` + SPDX-header) tenzij via `Set-License` anders in `.chassis.json`. Houd `MAJOR.MINOR.PATCH` synchroon in `Directory.Build.props`, `.chassis.json`, `Data/changelog.json` en `AGENTS.md`.

## Fluent 2 & Shell (WinUI 3 — fluent2.microsoft.design)
- `<MicaBackdrop Kind="BaseAlt" />`, rustige gelaagde kaarten (`ChassisCardStyle` / `ThemeResource`), native controls, **4 px-grid**, **Segoe UI Variable** + **Segoe Fluent Icons** (geen emoji-UI-iconen).
- NL UI, Windows-accent (override alleen in `Themes/ChassisTheme.xaml`), Licht/Donker/Systeem **direct synchroon zonder flitsen** (incl. titelbalk), WCAG AA, `KeyboardAccelerators`, `AutomationProperties.Name`.
- **Shell:** 2-laags topbar (geen sidebar), gecombineerde Kennisbank (`Data/faq.json`) & Changelog (`Data/changelog.json`), Instellingen (Thema, vensterpositie/-grootte, lokale datamap, Over/Licentie).
- **Commits:** Conventional Commits; gebruik `/chassis-update-project` bij volledige releases.
