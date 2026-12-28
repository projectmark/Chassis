---
name: chassis-update-kb
description: Analyze app features and update Data/faq.json with searchable Dutch articles.
---

# Chassis — Kennisbank bijwerken (`/chassis-update-kb`)

`<plugin-root>` is twee mappen boven dit bestand.

## 1. Preflight & functies analyseren (token-efficiënt)
- Draai `powershell -NoProfile -ExecutionPolicy Bypass -File "<plugin-root>\scripts\check-chassis-state.ps1" -ProjectDir "<ProjectDir>"`. Meldt `kb_ui` geen nieuwe/gewijzigde UI- of instellingenbestanden (`+0 UI-commits, dirty=nee`) en ontbreekt er niets in `Data/faq.json`? Wijzig `Data/faq.json` niet (geen cosmetische herschrijving) en stop.
- Lees `AGENTS.md`, `.chassis.json` (`dataFiles.faq`) en huidige `Data/faq.json`.
- Inspecteer gericht `MainWindow.xaml`, `Views/*.xaml(.cs)` en `Models/AppSettings.cs` (navigatie, hoofdacties, `KeyboardAccelerators`, instellingen, kopieerbare paden/commando's). Sla `bin/`, `obj/` en `publish/` over.
- Noteer ontbrekende, verouderde en verwijderde functies.

## 2. Werk `Data/faq.json` bij
- **Taal & zoeken:** helder, actief Nederlands zonder klassen-/bestandsnamen. Verwerk alledaagse trefwoorden en exacte UI-termen in `title` en `summary` (1 korte zin).
- **Schema:** 1 onderwerp per artikel, korte alinea's (`\n\n`), `•`-bullets, `Instellingen → ...` voor menupaden. `"categories"` begint met `"Alle"` (4–6 categorieën); elke `article.category` staat erin; unieke kebab-case `id`. `referenceLabel` + `referenceValue` alleen voor kopieerbaar pad/commando/endpoint, anders beide `null`.

## 3. Valideer & commit
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "<plugin-root>\scripts\validate-chassis.ps1" -ProjectDir "<ProjectDir>"
```
Commit als `docs(kb): werk Kennisbank bij voor huidige functies` en vat toegevoegde, bijgewerkte en verwijderde artikelen kort samen.
