---
name: chassis-update-kb
description: >-
  Use this skill when the user invokes /chassis-update-kb or wants to analyze
  existing app features and update the Knowledge Base (Data/faq.json) with clear,
  concise, easy-to-scan, and searchable end-user articles.
---

# Chassis — Kennisbank bijwerken (`/chassis-update-kb`)

`<plugin-root>` is twee mappen boven dit `SKILL.md`-bestand.

## 1. Analyseer aanwezige functies (token-efficiënt)
- Lees eerst `AGENTS.md`, `.chassis.json` (voor `dataFiles.faq`) en de huidige `Data/faq.json`.
- Inspecteer gericht gebruikersfuncties in `MainWindow.xaml`, `Views/*.xaml(.cs)` en `Models/AppSettings.cs`:
  - navigatie-onderdelen en schermen,
  - belangrijkste acties en knoppen,
  - `KeyboardAccelerators` / sneltoetsen,
  - instellingen en kopieerbare paden, commando's of endpoints.
- Sla `bin/`, `obj/` en `publish/` over.
- Vergelijk met de bestaande artikelen: noteer ontbrekende functies, verouderde teksten en artikelen voor verwijderde functies.

## 2. Werk `Data/faq.json` bij (leesbaar & doorzoekbaar)
- **Eindgebruikerstaal:** helder, beknopt en actief Nederlands — geen klassen-, bestandsnamen of technisch jargon.
- **Doorzoekbaarheid:** de Kennisbank zoekt in `title`, `summary`, `body` en `category`; verwerk alledaagse trefwoorden en exacte UI-termen in `title` en `summary` (1 korte zin).
- **Overzichtelijke opmaak:** één onderwerp per artikel, korte alinea's met `\n\n`, concrete stappen of opties met `•`-bullets en `Instellingen → ...` voor menupaden.
- **Schema:**
  - `"categories"` begint altijd met `"Alle"` (houd het overzichtelijk, bijv. 4–6 categorieën).
  - Elke `article.category` staat exact in `"categories"`.
  - Unieke kebab-case `id`.
  - Vul `referenceLabel` + `referenceValue` alleen in voor een nuttig kopieerbaar pad, commando of endpoint; anders beide `null`.

## 3. Valideer & commit
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "<plugin-root>\scripts\validate-chassis.ps1" -ProjectDir "<ProjectDir>"
```
Maak daarna een Conventional Commit (bijv. `docs(kb): werk Kennisbank bij voor huidige functies`) en geef een korte samenvatting van toegevoegde, bijgewerkte en verwijderde artikelen.
