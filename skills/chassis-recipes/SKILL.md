---
name: chassis-recipes
description: >-
  Use this skill when adding optional Windows 11 capabilities to a Chassis WinUI 3
  app without adding framework bloat: system tray icon, start with Windows,
  upgrading an unpackaged exe to MSIX / Microsoft Store, or publishing an
  antivirus-safe Windows release.
---

# Chassis — Optionele Windows 11 Recipes (Anti-Bloat)

Chassis houdt nieuwe projecten bewust slank. Voeg onderstaande bouwblokken pas toe wanneer de app ze echt nodig heeft. Lees alleen de relevante reference uit `./references/`:

- **Systeemvak (Tray Icon) & minimaliseren naar tray:**
  Lees [tray-icon.md](./references/tray-icon.md) voor een lichtgewicht native Win32 `Shell_NotifyIconW` implementatie zonder zware third-party UI-pakketten.
- **Opstarten met Windows (Autostart):**
  Lees [startup-windows.md](./references/startup-windows.md) voor een schone implementatie die zowel Unpackaged (`HKCU\...\Run`) als MSIX (`StartupTask`) ondersteunt.
- **Overstappen naar MSIX / Microsoft Store:**
  Lees [msix-store-upgrade.md](./references/msix-store-upgrade.md) voor het pijnloos activeren van MSIX-packaging zodra een app rijp is voor officiële distributie.
- **AV-veilig publiceren & ondertekenen:**
  Lees [av-safe-release.md](./references/av-safe-release.md) voor release-builds zonder antivirus false positives en optionele Authenticode-ondertekening.

## Na implementatie van een recipe
1. Voeg de bijbehorende instelling (indien zichtbaar voor de gebruiker) toe aan `Views/SettingsPage.xaml` en `Models/AppSettings.cs`.
2. Werk `Data/changelog.json` (en zo nodig `Data/faq.json`) bij in gewone eindgebruikerstaal.
3. Draai `validate-chassis.ps1` en maak een gerichte Git-commit.
