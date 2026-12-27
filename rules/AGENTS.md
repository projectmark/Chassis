# Chassis — Windows 11 App Blueprint Rules

## Scope (strikt)
Alleen actief bij `.chassis.json`, een WinUI 3 `.csproj` (`<UseWinUI>true</UseWinUI>`) of een expliciete **Chassis**-appvraag. **Negeer volledig in alle andere projecten.**

## Bouwstijl & Token-efficiëntie
- Doelgericht, lage memory-/disk-footprint, native Windows API's boven abstractie/boilerplate.
- **Sessie-start:** lees eerst project-`AGENTS.md` (en hooguit `git log -n 5 --oneline`); scan nooit blind `bin/`/`obj/`/`publish/`.
- **Anti-bloat:** geen zware MVVM-/DI-frameworks of telemetrie-SDK's als code-behind of een simpele service volstaat. Gebruik `System.Text.Json` source generation.
- **Afbakening:** vraag alleen door bij onduidelijke domeinlogica, externe API's of afwijkende licentie/versie; val visueel terug op de Chassis-template.

## Technische standaard
- **Stack:** WinUI 3 op **.NET 10 LTS** (`net10.0-windows10.0.19041.0`).
- **AV-veilig & Store-ready:** Unpackaged `.exe` (`WindowsPackageType=None`, `SelfContained=true`, `WindowsAppSDKSelfContained=true`). **Verboden:** `PublishSingleFile=true`, `EnableCompressionInSingleFile=true`, packers (UPX), obfuscatoren. Vereist: PE-metadata in `Directory.Build.props`, `app.manifest` (`asInvoker`, `PerMonitorV2`) en data via `AppPaths`.
- **Licentie & SemVer:** **GNU GPLv3** (`LICENSE` + SPDX-header `// Copyright (c) <jaar> <auteur> — GPL-3.0-or-later`). Houd `MAJOR.MINOR.PATCH` synchroon in `Directory.Build.props`, `.chassis.json`, `Data/changelog.json` en `AGENTS.md`.

## Fluent Design 2 (strikt — https://fluent2.microsoft.design)
- **Oppervlakken:** `<MicaBackdrop Kind="BaseAlt" />` + rustige gelaagde kaarten met `1 px` stroke (`ChassisCardStyle` / ThemeResources); geen harde randen of zware schaduwen.
- **Controls & Grid:** native WinUI 3-controls (geen zelfgetekende UI/ruis); consequent **4 px-grid** (`4/8/12/16/20 px`, paginapadding `24–36 px`); radii `4–6` (tags), `8–10` (kaarten/dialogen), `12–16` (pills/badges).
- **Typografie & Iconen:** **Segoe UI Variable** (titel `24 px` SemiBold, kop `15–18 px` SemiBold, body `13–14 px`, secundair `TextFillColorSecondaryBrush`) en **Segoe Fluent Icons** (`FontIcon`/`SymbolIcon`, geen emoji's als UI-icoon).
- **Thema & Toegankelijkheid:** Nederlandse UI, Windows 11 systeem-accent (override alleen in `Themes/ChassisTheme.xaml`), Licht/Donker/Systeem **direct synchroon zonder flitsen** (incl. titelbalkknoppen), WCAG AA, `KeyboardAccelerators` en `AutomationProperties.Name`.

## Verplichte Chassis-shell & Werkwijze
1. **2-laags topbar** (geen sidebar): Laag 1 custom TitleBar (icoon, naam, versie-/statusbadge, optionele status-strip, `?`/`F1` naast vensterknoppen); Laag 2 navigatie-pills links, `Instellingen` (`Ctrl+,`) rechts.
2. **Kennisbank & Changelog:** één view met wisselknop. Changelog (`Data/changelog.json`): tijdlijn, `Huidige Release`, `dd-MM-yyyy`, tags *Toegevoegd* / *Gewijzigd* / *Opgelost*, helder eindgebruikers-Nederlands. Kennisbank (`Data/faq.json`): zoekveld, categoriefilter, master-detail kaart met optioneel kopieerbaar referentieveld.
3. **Instellingen:** minimaal Thema (Systeem/Licht/Donker), vensterpositie/-grootte onthouden, lokale datamap en Over/Licentie-kaart.
4. **Commits & Sync:** Conventional Commits (`feat`, `fix`, `docs`), werk bij functies/fixes `Data/changelog.json` en bij releases `AGENTS.md` bij (gebruik `/chassis-update-project` bij volledige releases).
