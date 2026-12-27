# Chassis — Windows 11 App Blueprint (Antigravity Plugin)

**Chassis** is een strakke, anti-bloat blauwdruk en Antigravity-plugin voor native **Windows 11-desktopapps** gebouwd met **WinUI 3 op .NET 10 LTS** en strikt volgens **Fluent Design 2** (https://fluent2.microsoft.design) met **Mica Alt**.

## Wat zit erin?

- **Compileerbare WinUI 3 starter-template (`templates/winui3-app/`):**
  - 2-laags compacte **Mica Alt** topbar met app-icoon, versie-/statusbadge, optionele live status-strip, `?`-knop en hoofdnavigatie met `Instellingen` rechts.
  - Geïntegreerd **Kennisbank & Changelog**-scherm met wisselknop, verticale release-tijdlijn (*Toegevoegd*, *Gewijzigd*, *Opgelost*), zoekveld, categoriefilter, master-detail kaart en kopieerbare referentie-/endpointvelden.
  - **Instellingen**-scherm met direct synchroon thema (*Systeem*, *Licht*, *Donker* — inclusief titelbalkknoppen, zonder flitsen), vensterpositie/-grootte onthouden, lokale `settings.json` en Over/Licentie-kaart.
  - **AV-veilige standaard:** Unpackaged `.exe` (`WindowsPackageType=None`), zonder single-file packers of obfuscatie, met volledige PE-metadata en `app.manifest`, en volledig voorbereid op latere **MSIX / Microsoft Store**-distributie.
  - **Token-efficiënte sessie-overdracht (`AGENTS.md`):** Elk project krijgt een compacte `AGENTS.md` met doel, projectkaart, standaard en laatste wijzigingen zodat een nieuwe sessie of andere computer direct zonder onnodig scannen verder kan.
- **Scoped Antigravity Rules (`rules/AGENTS.md`):** Geldt automatisch in Chassis/WinUI 3-projecten (herkenbaar aan `.chassis.json` of WinUI `.csproj`) zonder andere projecttypen te beïnvloeden.
- **3 gerichte Skills (`skills/`):**
  - `chassis-new-app` — Nieuw Windows 11-project opzetten inclusief Git-repo, GPLv3 `LICENSE`, basis-`changelog.json` / `faq.json` en initiële commit.
  - `chassis-update-project` — SemVer-versie bumpen (bijv. patch/minor), eindgebruikers-changelog (`changelog.json`) en Kennisbank (`faq.json`) bijwerken en valideren.
  - `chassis-recipes` — Interactief keuzemenu om optionele anti-bloat bouwblokken toe te voegen (systeemvak/tray, opstarten met Windows, MSIX/Store-upgrade, AV-veilig publiceren — eenvoudig uitbreidbaar met eigen `.md`-recepten in `skills/chassis-recipes/references/`).
- **PowerShell-scripts (`scripts/`):**
  - `new-chassis-app.ps1` — Scaffolder voor nieuwe apps.
  - `validate-chassis.ps1` — Valideert `.chassis.json`, `changelog.json`, `faq.json`, `LICENSE` en AV-veilige `.csproj`-instellingen.
  - `install-plugin.ps1` — Installeert of synchroniseert deze plugin naar `%USERPROFILE%\.gemini\config\plugins\chassis`.

## Installeren in Antigravity

Voer vanuit deze repository het installatiescript uit:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\install-plugin.ps1
```

Heropen daarna eventueel de Antigravity Plugins-weergave als de nieuwe map nog niet in de UI-cache staat.

## Nieuw project starten (CLI of via Antigravity)

Vraag in Antigravity simpelweg:
> *"Maak een nieuwe Windows 11 app genaamd MijnApp met Chassis"*

Of draai het scaffolder-script direct:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\new-chassis-app.ps1 -AppName MijnApp -DisplayName "Mijn App" -TargetDir "C:\Pad\Naar\MijnApp"
```

## Licentie

Dit project valt onder **GNU GPLv3** (`LICENSE`).
