---
name: chassis-new-app
description: >-
  Use this skill whenever the user wants to create, scaffold, or initialize a new
  Windows 11 desktop app using the Chassis blueprint (WinUI 3 on .NET 10 LTS,
  Fluent Design 2 with Mica Alt, compact 2-row shell, Kennisbank & Changelog, GPLv3,
  and Git initialization).
---

# Chassis — Nieuw Windows 11-project opzetten

Gebruik deze procedure om een nieuw, direct compileerbaar WinUI 3 (.NET 10 LTS) project aan te maken vanuit de Chassis starter-template.

## Stappen

1. **Verzamel de minimale parameters** (vraag alleen kort door als ze ontbreken):
   - `AppName`: geldige C#-namespace/identifier (PascalCase zonder spaties, bijv. `FocusTimer`).
   - `DisplayName`: weergavenaam voor de gebruiker (bijv. `Focus Timer`).
   - `TargetDir`: doelmap voor het nieuwe project.
   - `Description`: korte Nederlandse omschrijving van 1 zin voor PE-metadata en de startpagina.
   - Optioneel: `Author` (standaard `Mark Tapking`), `Version` (standaard `0.1.0-beta`).

2. **Voer het scaffolder-script uit** vanuit deze plugin-map:
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File "<plugin-root>\scripts\new-chassis-app.ps1" `
     -AppName "<AppName>" `
     -DisplayName "<DisplayName>" `
     -TargetDir "<TargetDir>" `
     -Description "<Description>" `
     -Author "Mark Tapking" `
     -Version "0.1.0-beta"
   ```
   Het script:
   - Kopieert de volledige starter-template uit `templates/winui3-app/`.
   - Vervangt alle `__APP_NAME__`, `__DISPLAY_NAME__`, `__APP_VERSION__`, `__AUTHOR__`, `__YEAR__`, `__RELEASE_DATE__` en `__PROJECT_GUID__` placeholders.
   - Voegt `LICENSE` (GPLv3), `.gitignore`, `.chassis.json`, `Data/changelog.json` en `Data/faq.json` toe.
   - Initialiseert een Git-repository (`git init -b main`) en maakt direct de initiële commit (`chore(init): initialiseer <DisplayName> vanuit Chassis-blauwdruk`).

3. **Valideer het nieuwe project:**
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File "<plugin-root>\scripts\validate-chassis.ps1" -ProjectDir "<TargetDir>"
   ```

4. **Verifieer de build (wanneer NuGet beschikbaar is):**
   ```powershell
   dotnet build "<TargetDir>\<AppName>.sln" -c Debug -p:Platform=x64
   ```

5. **Bouw daarna pas de domeinlogica:**
   - Vervang de placeholder-inhoud in `Views/HomePage.xaml` (en voeg eventueel extra compacte navigatieknoppen toe naast `HomeNavButton` in `MainWindow.xaml`).
   - Werk bij elke afgeronde feature of fix direct `Data/changelog.json` bij en maak een gerichte Git-commit (`feat(...): ...` / `fix(...): ...`).
