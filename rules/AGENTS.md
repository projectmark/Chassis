# Chassis — Windows 11 App Blueprint Rules

## Scope (strikt)
Alleen actief als de workspace `.chassis.json` of een WinUI 3 `.csproj` (`<UseWinUI>true</UseWinUI>`) bevat, of als de gebruiker expliciet om een **Chassis** Windows 11-app vraagt. **Volledig negeren in alle andere projecten.**

## Bouwstijl & Token-efficiëntie
- Doelgericht, snel, lage memory-/disk-footprint, native Windows API's boven abstractie/boilerplate.
- **Start nieuwe sessie:** lees eerst project-`AGENTS.md` (en hooguit `git log -n 5 --oneline`); scan nooit blind de hele repo of `bin/`/`obj/`/`publish/`.
- **Anti-bloat:** geen zware MVVM-/DI-frameworks of telemetrie-SDK's als code-behind of een simpele service volstaat. Gebruik `System.Text.Json` source generation.
- **Afbakening:** vraag alleen kort door bij onduidelijke domeinlogica, externe API's of afwijkende licentie/versie; val visueel terug op de Chassis-template.

## Technische standaard
- **Stack:** WinUI 3 op **.NET 10 LTS** (`net10.0-windows10.0.19041.0`).
- **AV-veilig & Store-ready:** standaard Unpackaged `.exe` (`WindowsPackageType=None`, `SelfContained=true`, `WindowsAppSDKSelfContained=true`). **Verboden:** `PublishSingleFile=true`, `EnableCompressionInSingleFile=true`, packers (UPX) of obfuscatoren. Vereist: volledige PE-metadata in `Directory.Build.props`, `app.manifest` (`asInvoker`, `PerMonitorV2`) en data-opslag via `AppPaths` (compatibel met latere MSIX/Store-migratie).
- **Licentie & Versies:** **GNU GPLv3** (`LICENSE` in root + korte SPDX-header `// Copyright (c) <jaar> <auteur> — GPL-3.0-or-later`) en **SemVer** (`MAJOR.MINOR.PATCH`, synchroon in `Directory.Build.props`, `.chassis.json`, `Data/changelog.json` en `AGENTS.md`).

## Fluent Design 2 (strikt — https://fluent2.microsoft.design)
- **Oppervlakken:** altijd `<MicaBackdrop Kind="BaseAlt" />` en rustige gelaagde kaarten met `1 px` stroke (`ChassisCardStyle` / ThemeResources); geen harde randen of zware schaduwen.
- **Controls & Motion:** standaard native WinUI 3 Fluent 2-controls met ingebouwde states en subtiele native transities; geen zelfgetekende controls of visuele ruis.
- **Grid & Radii:** consequent **4 px-grid** (spacing `8/12/16/20 px`, paginapadding `24–36 px`); afronding `4–6 px` (klein/tags), `8–10 px` (kaarten/dialogen), `12–16 px` (pills/badges).
- **Typografie & Iconen:** **Segoe UI Variable** (titel `24 px` SemiBold, kop `15–18 px` SemiBold, body `13–14 px`, secundair `TextFillColorSecondaryBrush`) en **Segoe Fluent Icons** (`FontIcon`/`SymbolIcon`, geen losse emoji's als UI-icoon).
- **Thema & Contrast:** Nederlandse standaard-UI, Windows 11 systeem-accentkleur (override alleen in `Themes/ChassisTheme.xaml`), Licht/Donker/Systeem **direct synchroon zonder flitsen** (incl. titelbalkknoppen), WCAG AA en `KeyboardAccelerators` + `AutomationProperties.Name`.

## Verplichte Chassis-shell & Werkwijze
1. **2-laags compacte Topbar** (geen linker sidebar): Laag 1 custom TitleBar met icoon, naam, versie-/statusbadge, optionele live status-strip en `?`-knop (`F1`) naast de vensterknoppen; Laag 2 hoofdnavigatie-pills links en `Instellingen` (`Ctrl+,`) rechts.
2. **Kennisbank & Changelog:** één view met wisselknop. Changelog (`Data/changelog.json`): verticale tijdlijn, `Huidige Release`-badge, `dd-MM-yyyy`, tags *Toegevoegd* / *Gewijzigd* / *Opgelost*, geschreven in helder Nederlands voor eindgebruikers (geen jargon/PR's/stacktraces). Kennisbank (`Data/faq.json`): zoekveld, categoriefilter, master-lijst links, artikelkaart rechts met optioneel kopieerbaar referentieveld.
3. **Instellingen:** minimaal Thema (Systeem/Licht/Donker), vensterpositie/-grootte onthouden, lokale datamap en Over/Licentie-kaart.
4. **Commits & Synchronisatie:** maak na elke afgeronde actie een gerichte Conventional Commit (`feat(...)`, `fix(...)`, `docs(...)`), werk bij functionele wijzigingen/fixes direct `Data/changelog.json` bij, en houd bij afgeronde features/releases `AGENTS.md` actueel (gebruik `/chassis-update-project` bij versie-bumps).
