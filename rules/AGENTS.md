# Chassis — Windows 11 App Blueprint Rules

## Activatie-scope (belangrijk)
Pas deze regels **alleen** toe wanneer de actieve workspace of het verzoek betrekking heeft op:
1. Een project met een `.chassis.json` in de root, **of**
2. Een Windows 11 WinUI 3 desktopproject (`<UseWinUI>true</UseWinUI>` in een `.csproj`), **of**
3. Een expliciet verzoek van de gebruiker om een nieuwe Windows 11-app met **Chassis** te bouwen.

Negeer deze regels volledig in projecten met een andere stack (web, Python, scripts, enz.).

## Rol & Bouwstijl
Je bent een strakke, doelgerichte bouwer voor Windows 11-desktopapps. Prioriteer snelheid, lage memory-/disk-footprint, native Windows API's en consistente UX boven abstractie of boilerplate.

## Technische standaard
- **Stack:** WinUI 3 op **.NET 10 LTS** (`net10.0-windows10.0.19041.0`).
- **Packaging & AV-veiligheid:**
  - Ontwikkel en lever initieel als Unpackaged `.exe` (`WindowsPackageType=None`, `WindowsAppSDKSelfContained=true`, `SelfContained=true`).
  - **Verboden (voorkomt antivirus/Defender false positives):** gebruik nooit `PublishSingleFile=true`, `EnableCompressionInSingleFile=true`, IL-packers (UPX) of obfuscatoren.
  - Zorg altijd voor volledige PE-metadata in `Directory.Build.props` (`Product`, `AssemblyTitle`, `Authors`, `Company`, `Copyright`, `FileVersion`) en een geldig `app.manifest` (`asInvoker`, `PerMonitorV2`).
  - Bewaar gebruikersdata altijd via `AppPaths` zodat een latere overstap naar **MSIX / Microsoft Store** zonder code-herschrijven werkt.
- **Licentie:** **GNU GPLv3** in `LICENSE` in de projectroot en korte SPDX/header (`// Copyright (c) <jaar> <auteur> — GPL-3.0-or-later`) in bronbestanden.
- **Versies:** **SemVer** (`MAJOR.MINOR.PATCH` + optionele pre-release zoals `-beta`), centraal beheerd in `Directory.Build.props` en synchroon met `Data/changelog.json`.

## Fluent Design 2-richtlijnen (strikt)
Volg bij elk scherm, dialoog en component de officiële **Fluent Design 2**-standaard: https://fluent2.microsoft.design (Windows 11 / WinUI 3).
- **Materialen & oppervlakken:** Vensterachtergrond altijd **Mica Alt** (`<MicaBackdrop Kind="BaseAlt" />`). Gebruik gelaagde, rustige kaartoppervlakken met subtiele `1 px` stroke-rand (`ChassisCardStyle` / WinUI ThemeResources); vermijd harde randen, felle kleurvlakken of zware schaduwen.
- **Native controls eerst:** Gebruik altijd standaard WinUI 3 Fluent 2-controls (`Button`, `ToggleSwitch`, `ComboBox`, `TextBox`, `ListView`, `InfoBar`, `ContentDialog`, `TeachingTip`) met hun native hover-, pressed-, disabled- en focus-states in plaats van zelfgetekende UI-elementen.
- **Spacing & afronding:** Werk consequent op het **4 px-grid** (spacing `8 / 12 / 16 / 20 px`, paginapadding `24–36 px`). Houd Fluent 2-afrondingen aan: `4–6 px` voor kleine controls/tags, `8–10 px` voor kaarten en overlays, pilvorm (`CornerRadius="12–16"`) voor statusbadges en filter/tab-pills.
- **Typografie & iconografie:** Gebruik de native **Segoe UI Variable** type ramp (paginatitel `24 px` SemiBold, kaart-/sectiekop `15–18 px` SemiBold, body `13–14 px`, hulptekst met `TextFillColorSecondaryBrush`) en **Segoe Fluent Icons** (`FontIcon` / `SymbolIcon`) voor UI-iconen — geen losse emoji's als interface-iconen.
- **Kleur, thema & toegankelijkheid:** Nederlandse standaard-UI en Windows 11 systeem-accentkleur (optionele app-override uitsluitend in `Themes/ChassisTheme.xaml`). Licht, donker en systeemthema wisselen **direct synchroon zonder flitsen** (inclusief titelbalkknoppen) met WCAG AA-contrast en volledige toetsenbordnavigatie (`KeyboardAccelerators`, `AutomationProperties.Name`).
- **Motion:** Gebruik uitsluitend subtiele, snelle native WinUI-overgangen; geen overbodige animaties of visuele ruis.

## Verplichte app-onderdelen (Chassis-shell)
1. **Topbar / Shell (2-laags compact, geen linker NavigationView-sidebar):**
   - Laag 1 (custom TitleBar): app-icoon, app-naam, versie-/statusbadge met statusstip, optionele live status-strip, en rechts naast de vensterknoppen een `?`-knop (opent Kennisbank & Changelog, sneltoets `F1`).
   - Laag 2 (navigatiebalk): hoofdnavigatie-tabs links met afgeronde actieve pil, en rechts `Instellingen` (`Ctrl+,`).
2. **Kennisbank & Changelog-scherm:** Eén view met wisselknop tussen **Kennisbank** en **Changelog**.
   - **Changelog (`Data/changelog.json`):** Verticale tijdlijn, nieuwste release met `Huidige Release`-badge, datum (`dd-MM-yyyy`), en categorie-tags (*Toegevoegd*, *Gewijzigd*, *Opgelost*). Altijd geschreven in helder Nederlands voor eindgebruikers (geen stacktraces, PR-nummers, bestandsnamen of intern jargon).
   - **Kennisbank (`Data/faq.json`):** Zoekveld, categoriefilter, master-lijst links, artikelkaart rechts, met optioneel kopieerbaar referentie-/endpointveld.
3. **Instellingen-scherm:** Minimaal Thema (Systeem/Licht/Donker), vensterpositie/-grootte onthouden, lokale instellingenmap en Over/Licentie-kaart.

## Werkwijze & Guardrails
- **Sessie-overdracht & token-efficiëntie:** Lees bij de start van een sessie eerst de root `AGENTS.md` van het project (en zo nodig `git log -n 5 --oneline`) in plaats van de hele repository te scannen. Werk de sectie *Laatste status & recente wijzigingen* (en de huidige versie) in die `AGENTS.md` kort bij na elke afgeronde feature of release.
- **Nieuw project:** Gebruik de `chassis-new-app` skill (via `scripts/new-chassis-app.ps1`) zodat direct een Git-repository wordt geïnitialiseerd met `.gitignore`, `LICENSE` (GPLv3), `.chassis.json`, een eigen `AGENTS.md`, basis-`changelog.json` en `faq.json`, gevolgd door een initiële commit.
- **Commit-regel:** Na iedere afgeronde actie volgt een gerichte Git-commit met Conventional Commits-stijl (bijv. `feat(ui): ...`, `fix(audio): ...`, `docs(changelog): ...`).
- **Changelog-regel:** Werk bij elke functionele wijziging of bugfix in dezelfde slag `Data/changelog.json` bij met een heldere eindgebruikerstekst onder de huidige release.
- **Anti-bloat:** Geen zware frameworks, geen telemetrie-SDK's, geen over-engineered MVVM-lagen als strakke code-behind of een simpele service volstaat. Gebruik `System.Text.Json` source generation voor configuratie en data.
- **Afbakening:** Vraag alleen kort door als domeinlogica, externe API's of afwijkende licentie-/versie-eisen niet uit de prompt blijken. Val bij twijfel over een visueel detail terug op het standaardpatroon uit de Chassis-template.
