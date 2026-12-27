---
name: chassis-new-app
description: Scaffold a new Chassis Windows 11 desktop app (WinUI 3, .NET 10 LTS, Fluent 2 Mica Alt, GPLv3, Git).
---

# Chassis — Nieuw Windows 11-project opzetten

`<plugin-root>` is twee mappen boven dit `SKILL.md`-bestand.

## Stappen

1. **Verzamel ontbrekende parameters** (vraag alleen door wat ontbreekt):
   - `AppName`: geldige C#-identifier in PascalCase (bijv. `FocusTimer`).
   - `DisplayName`: weergavenaam (bijv. `Focus Timer`).
   - `TargetDir`: doelmap voor het nieuwe project.
   - `Description`: korte Nederlandse omschrijving (1 zin).
   - Optioneel: `Author` (standaard `Mark Tapking`), `Version` (standaard `0.1.0`).

2. **Scaffold het project** (tokens, Git-repo + initiële commit):
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File "<plugin-root>\scripts\new-chassis-app.ps1" `
     -AppName "<AppName>" -DisplayName "<DisplayName>" -TargetDir "<TargetDir>" `
     -Description "<Description>" -Author "<Author>" -Version "<Version>"
   ```

3. **Valideer metadata & build:**
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File "<plugin-root>\scripts\validate-chassis.ps1" -ProjectDir "<TargetDir>"
   dotnet build "<TargetDir>\<AppName>.sln" -c Debug -p:Platform=x64
   ```

4. **Bouw domeinlogica:** vervang de placeholder in `Views/HomePage.xaml`, voeg zo nodig tabs toe in `MainWindow.xaml`, werk `Data/changelog.json` + `AGENTS.md` bij en maak een Conventional Commit.
