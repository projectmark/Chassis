---
name: chassis-new-app
description: >-
  Use this skill whenever the user wants to create, scaffold, or initialize a new
  Windows 11 desktop app using the Chassis blueprint (WinUI 3 on .NET 10 LTS,
  Fluent Design 2 with Mica Alt, compact 2-row shell, Kennisbank & Changelog, GPLv3,
  and Git initialization).
---

# Chassis — Nieuw Windows 11-project opzetten

`<plugin-root>` is de hoofdmap van deze plugin (twee mappen boven dit `SKILL.md`-bestand — zoek er niet naar op schijf).

## Stappen

1. **Verzamel ontbrekende parameters** (vraag alleen kort door wat niet uit de prompt blijkt):
   - `AppName`: geldige C#-identifier in PascalCase (bijv. `FocusTimer`).
   - `DisplayName`: weergavenaam (bijv. `Focus Timer`).
   - `TargetDir`: doelmap voor het nieuwe project.
   - `Description`: korte Nederlandse omschrijving (1 zin).
   - Optioneel: `Author` (standaard `Mark Tapking`), `Version` (standaard `0.1.0`).

2. **Scaffold het project** (kopieert `templates/winui3-app/`, vervangt tokens, maakt Git-repo + initiële commit):
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File "<plugin-root>\scripts\new-chassis-app.ps1" `
     -AppName "<AppName>" -DisplayName "<DisplayName>" -TargetDir "<TargetDir>" `
     -Description "<Description>" -Author "Mark Tapking" -Version "0.1.0"
   ```

3. **Valideer metadata & build:**
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File "<plugin-root>\scripts\validate-chassis.ps1" -ProjectDir "<TargetDir>"
   dotnet build "<TargetDir>\<AppName>.sln" -c Debug -p:Platform=x64
   ```

4. **Bouw domeinlogica:** vervang de placeholder in `Views/HomePage.xaml`, voeg zo nodig navigatie-tabs toe in `MainWindow.xaml`, werk `Data/changelog.json` + `AGENTS.md` bij en maak een Conventional Commit.
