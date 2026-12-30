---
name: chassis-update-kb
description: Analyze app features and update Data/faq.json (NL and EN) with searchable articles.
---

# Chassis — Kennisbank bijwerken (`/chassis-update-kb`)

`<plugin-root>` is twee mappen boven dit bestand.

## 1. Preflight & scopecheck
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "<plugin-root>\scripts\check-chassis-state.ps1" -ProjectDir "<ProjectDir>" -IncludeChanges
```
- `type != winui3`? Stop direct en meld dat `/chassis-update-kb` alleen voor WinUI 3-apps geldt (verwijs evt. naar `/chassis-update-readme`).
- Meldt `kb_ui` `+0 UI-commits, dirty=nee` én is het aantal artikelen logisch dekkend voor het aantal domein-views (bijv. `art >= view + 3`)? Wijzig `Data/faq.json` niet en stop.
- Lees `AGENTS.md`, `Data/faq.json` en gericht alleen relevante `MainWindow.xaml`, `Views/*.xaml(.cs)` en `Models/AppSettings.cs` (sla `bin/`, `obj/`, `publish/` over).

## 2. Werk `Data/faq.json` (en evt. `Data/faq.en.json`) bij
- Helder, actief NL en EN (`dutch-style-guide` voor NL indien beschikbaar), zonder klassen- of bestandsnamen. Verwerk alledaagse trefwoorden en exacte UI-termen in `title` en `summary` (1 zin).
- 1 onderwerp per artikel, korte alinea's (`\n\n`), `•`-bullets, `Instellingen → ...` (EN: `Settings → ...`). `categories` begint met `"Alle"` (NL) of `"All"` (EN) (4–6 categorieën); elke `article.category` staat erin; unieke kebab-case `id`. `referenceLabel`/`referenceValue` alleen voor kopieerbaar pad/commando/endpoint, anders beide `null`.

## 3. Valideer & commit
Draai `scripts\validate-chassis.ps1 -ProjectDir "<ProjectDir>"`, commit als `docs(kb): werk Kennisbank bij voor huidige functies` en vat toegevoegde, bijgewerkte en verwijderde artikelen kort samen.
