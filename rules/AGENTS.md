# Chassis — WinUI 3 Blueprint & Universal Recipes

## Scope (strikt)
- **WinUI 3 / `.NET 10` / Fluent 2:** alleen bij `"projectType": "winui3"` (of ontbrekend), `<UseWinUI>true</UseWinUI>` in `.csproj`, of expliciete WinUI 3-vraag.
- **Universeel (`"generic"`):** negeer WinUI 3-/Fluent 2-regels; volg `## Actieve Chassis-regels` in project-`AGENTS.md` + het command.
- **Overige projecten:** negeer tenzij een Chassis-command wordt aangeroepen.

## Bouwstijl & Tokens (WinUI 3)
- Lage footprint, native Windows API's, `System.Text.Json` source gen; geen zware MVVM-/DI-/telemetrie-frameworks.
- **Sessie:** lees `AGENTS.md` (+ max `git log -n 5 --oneline`); negeer `bin/`/`obj/`/`publish/`. Vraag alleen door bij onduidelijke domeinlogica, API's of afwijkende licentie/versie.

## Stack, AV & Licentie (WinUI 3)
- **.NET 10 LTS** (`net10.0-windows10.0.19041.0`), unpackaged `.exe` (`WindowsPackageType=None`, `SelfContained=true`, `WindowsAppSDKSelfContained=true`). Verboden: `PublishSingleFile=true`, `EnableCompressionInSingleFile=true`, packers, obfuscatoren.
- **Vereist:** PE-metadata (`Directory.Build.props`), `app.manifest` (`asInvoker`, `PerMonitorV2`), `AppPaths`.
- **Licentie & SemVer:** standaard **GPL-3.0-or-later** (`LICENSE` + SPDX). Synchroniseer `MAJOR.MINOR.PATCH` in `Directory.Build.props`, `.chassis.json`, `Data/changelog.json` en `AGENTS.md`.

## Fluent 2 & Shell (WinUI 3 — fluent2.microsoft.design)
- `<MicaBackdrop Kind="BaseAlt" />`, 2-laags topbar (geen sidebar), `ChassisCardStyle`, **4 px-raster**, **`4/8 px` hoeken** (`ControlCornerRadius`/`OverlayCornerRadius`), **Type Ramp** (`*TextBlockStyle`), **Segoe UI Variable** + **Segoe Fluent Icons** (geen emoji's).
- NL UI, `Light`/`Dark`/`HighContrast` in `ChassisTheme.xaml`, `TextFillColorSecondaryBrush` (geen `Opacity`-hack), synchroon thema + titelbalk, WCAG AA, `KeyboardAccelerators`, `AutomationProperties.Name`.
- **Shell:** Kennisbank/Changelog (`faq.json` + `changelog.json`), Instellingen (Thema, vensterbounds, datamap, Over/Licentie). Gebruik `/chassis-check-fluent` en `/chassis-update-project`.
