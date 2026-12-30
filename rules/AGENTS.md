# Chassis — Rules

## Scope (strikt)
- **WinUI 3 / `.NET 10` / Fluent 2:** alleen bij `.chassis.json` (`"winui3"`/zonder type), `<UseWinUI>true</UseWinUI>`, of WinUI 3-vraag.
- **`"generic"`:** negeer WinUI 3/Fluent 2; volg `## Actieve Chassis-regels` in `AGENTS.md` + command.
- **Overig:** negeer tenzij een Chassis-command wordt aangeroepen.

## Stijl & Tokens (WinUI 3)
- Native Windows API's, `System.Text.Json` source gen; geen zware MVVM-/DI-/telemetrie-frameworks.
- Lees `AGENTS.md` (+ max `git log -n 5 --oneline`); negeer `bin/`/`obj/`/`publish/`. Vraag alleen bij onduidelijke domeinlogica, API's, licentie of versie.

## Stack, AV & Licentie (WinUI 3)
- `net10.0-windows10.0.19041.0`, unpackaged (`WindowsPackageType=None`, `SelfContained=true`, `WindowsAppSDKSelfContained=true`). Geen `PublishSingleFile=true`, `EnableCompressionInSingleFile=true`, packers, obfuscatoren.
- Vereist: PE-metadata (`Directory.Build.props`), `app.manifest` (`asInvoker`, `PerMonitorV2`), `AppPaths`.
- **GPL-3.0-or-later** (`LICENSE` + SPDX). Sync `MAJOR.MINOR.PATCH` in `Directory.Build.props`, `.chassis.json`, `changelog.json`, `AGENTS.md`.

## Fluent 2 & Shell (WinUI 3)
- `<MicaBackdrop Kind="BaseAlt" />`, 2-laags topbar (geen sidebar), `ChassisCardStyle`, **4 px-raster**, **`4/8 px` hoeken**, **Type Ramp**, **Segoe UI Variable** + **Segoe Fluent Icons** (geen emoji's).
- NL+EN UI, `Light`/`Dark`/`HighContrast`, `TextFillColorSecondaryBrush`, synchroon thema+titelbalk, WCAG AA, `KeyboardAccelerators`, `AutomationProperties.Name`.
- Shell: Kennisbank/Changelog (`faq.json`+`changelog.json`), Instellingen.
