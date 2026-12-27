---
name: chassis-recipes
description: >-
  Use this skill when the user invokes /chassis-recipes or wants to browse and add
  optional anti-bloat Windows 11 capabilities (recipes) to a Chassis WinUI 3 app,
  such as system tray icon, start with Windows, MSIX / Microsoft Store upgrade,
  antivirus-safe publishing, or any custom recipe added in references/.
---

# Chassis — Optionele Windows 11 Recipes (Interactief Keuzemenu)

Chassis houdt nieuwe projecten bewust slank. Met `/chassis-recipes` kan de gebruiker op elk moment een of meerdere optionele bouwblokken kiezen en direct laten toevoegen aan het huidige project.

## Stappen

1. **Inventariseer alle beschikbare recepten in `./references/`:**
   - Bekijk alle `.md`-bestanden in de map `references/` naast deze `SKILL.md` (zo worden later toegevoegde recepten automatisch meegenomen).
   - Lees van elk recept de titel (`# ...`) en eerste regel om een korte, duidelijke omschrijving te hebben.

2. **Laat de gebruiker kiezen (tenzij al expliciet genoemd):**
   - Heeft de gebruiker nog geen specifiek recept genoemd (bijv. alleen `/chassis-recipes` getypt)?
     Roep dan **`ask_question`** aan met `is_multi_select: true` en één optie per beschikbaar recept in `./references/` (korte naam + korte uitleg van wat het toevoegt).
   - Noemde de gebruiker al direct één of meer recepten (bijv. `/chassis-recipes tray-icoon`), sla stap 2 over en ga direct door naar stap 3.

3. **Pas de gekozen recepten toe:**
   - Lees uitsluitend de gekozen `.md`-bestanden uit `./references/`.
   - Implementeer elk gekozen recept strak en anti-bloat volgens de instructies in dat recept.
   - Koppel zichtbare gebruikersopties netjes aan `Models/AppSettings.cs` en `Views/SettingsPage.xaml`.

4. **Afronden, valideren & committen:**
   - Werk `Data/changelog.json` (en indien nuttig voor de gebruiker `Data/faq.json`) bij in helder eindgebruikers-Nederlands.
   - Draai de validator vanuit de Chassis-plugin:
     ```powershell
     powershell -NoProfile -ExecutionPolicy Bypass -File "<plugin-root>\scripts\validate-chassis.ps1" -ProjectDir "<ProjectDir>"
     ```
   - Maak een gerichte Git-commit (bijv. `feat(tray): voeg lichtgewicht systeemvak-icoon toe`).

## Standaard meegeleverde recepten (`./references/`)

- [tray-icon.md](./references/tray-icon.md) — **Systeemvak-icoon (Tray):** native Win32 `Shell_NotifyIconW` zonder framework-bloat + optie *Minimaliseren naar systeemvak*.
- [startup-windows.md](./references/startup-windows.md) — **Opstarten met Windows:** schone autostart die zowel Unpackaged (`HKCU\...\Run`) als MSIX (`StartupTask`) ondersteunt.
- [msix-store-upgrade.md](./references/msix-store-upgrade.md) — **MSIX / Microsoft Store-upgrade:** pijnloos omschakelen van Unpackaged `.exe` naar Store-pakket.
- [av-safe-release.md](./references/av-safe-release.md) — **AV-veilig publiceren & ondertekenen:** schone Release-publish zonder single-file packers + Authenticode signing.

## Zelf nieuwe recepten toevoegen

Voeg een nieuw `.md`-bestand toe in `skills/chassis-recipes/references/` (bijv. `global-hotkeys.md` of `auto-updater.md`) met bovenaan een `# Titel` en een korte eerste alinea, en draai opnieuw `scripts/install-plugin.ps1`. Het nieuwe recept verschijnt daarna automatisch in het `/chassis-recipes` keuzemenu.
