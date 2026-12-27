---
name: chassis-update-kb
description: Analyze app features and update Data/faq.json with concise, searchable end-user Knowledge Base articles.
---

# Chassis — Kennisbank bijwerken (`/chassis-update-kb`)

`<plugin-root>` is twee mappen boven dit `SKILL.md`-bestand.

## 1. Analyseer aanwezige functies (token-efficiënt)
- Lees eerst `AGENTS.md`, `.chassis.json` (`dataFiles.faq`) en de huidige `Data/faq.json`.
- Inspecteer gericht `MainWindow.xaml`, `Views/*.xaml(.cs)` en `Models/AppSettings.cs`: navigatie, hoofdacties, `KeyboardAccelerators`/sneltoetsen, instellingen en kopieerbare paden/commando's. Sla `bin/`, `obj/` en `publish/` over.
- Noteer ontbrekende functies, verouderde teksten en artikelen voor verwijderde functies.

## 2. Werk `Data/faq.json` bij (leesbaar & doorzoekbaar)
- **Eindgebruikerstaal:** helder, actief Nederlands — geen klassen-, bestandsnamen of jargon.
- **Doorzoekbaarheid:** de Kennisbank zoekt in `title`, `summary`, `body` en `category`; verwerk alledaagse trefwoorden en exacte UI-termen in `title` en `summary` (1 korte zin).
- **Opmaak & schema:** één onderwerp per artikel, korte alinea's (`\n\n`), `•`-bullets, `Instellingen → ...` voor menupaden. `"categories"` begint met `"Alle"` (4–6 categorieën), elke `article.category` staat erin, unieke kebab-case `id`. `referenceLabel` + `referenceValue` alleen voor een nuttig kopieerbaar pad/commando/endpoint; anders beide `null`.

## 3. Valideer & commit
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "<plugin-root>\scripts\validate-chassis.ps1" -ProjectDir "<ProjectDir>"
```
Maak een Conventional Commit (`docs(kb): werk Kennisbank bij voor huidige functies`) en vat toegevoegde, bijgewerkte en verwijderde artikelen kort samen.
