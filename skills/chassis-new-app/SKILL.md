---
name: chassis-new-app
description: Scaffold a new Chassis project — either a Windows 11 WinUI 3 (.NET 10 LTS) desktop app or a universal/web project with selectable Chassis recipes.
---

# Chassis — Nieuw project opzetten (`/chassis-new-app`)

`<plugin-root>` is twee mappen boven dit `SKILL.md`-bestand.

## 1. Kies projecttype (tenzij al expliciet genoemd)
Gebruik **`ask_question`** met:
- **(Recommended) Windows 11 WinUI 3-app (.NET 10 LTS)** — volledige Chassis-template (Mica Alt, Kennisbank & Changelog, Instellingen, GPLv3, Git).
- **Universeel / Web / Overig project** — lichtgewicht `AGENTS.md` + `.chassis.json` (`projectType: "generic"`) met vrij te kiezen universele recepten.

---

## Route A — Windows 11 WinUI 3-app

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

---

## Route B — Universeel / Web / Overig project

1. **Verzamel ontbrekende parameters:** `DisplayName`, `TargetDir`, `Description` (en optioneel `Author`, `Version` standaard `0.1.0`).
2. **Maak basisbestanden in `TargetDir`:**
   - `.chassis.json` met `"schema": "chassis/v1"`, `"projectType": "generic"`, `"displayName"`, `"version"`, `"blueprintVersion": "0.3.1"`, `"recipes": []`.
   - Compact `AGENTS.md` met doel, stack en sectie `## Actieve Chassis-regels`.
3. **Bied universele recepten aan:** scan `<plugin-root>\skills\chassis-recipes\references\universal\*.md` (lees per bestand `# Titel` + eerste zin) en vraag via **`ask_question`** (`is_multi_select: true`) welke recepten direct ingericht moeten worden (SemVer, Git-Workflow, Set-License, README-structure, Feedback-button).
4. **Voer gekozen recepten uit, valideer & commit:** draai de gekozen `.md`-recepten uit, valideer met `scripts\validate-chassis.ps1 -ProjectDir "<TargetDir>"` en leg vast in Git (indien `git-workflow` actief of Git aanwezig is).
