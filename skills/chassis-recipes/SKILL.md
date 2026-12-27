---
name: chassis-recipes
description: >-
  Use this skill when the user invokes /chassis-recipes or wants to browse and add
  optional anti-bloat Windows 11 capabilities (recipes) to a Chassis WinUI 3 app,
  such as system tray icon, start with Windows, MSIX / Microsoft Store upgrade,
  antivirus-safe publishing, or any custom recipe added in references/.
---

# Chassis — Optionele Windows 11 Recipes (`/chassis-recipes`)

`<plugin-root>` is twee mappen boven dit `SKILL.md`-bestand; recepten staan in `./references/*.md` naast dit bestand.

## Stappen

1. **Inventariseer dynamisch `./references/*.md`:**
   - Lijst alle `.md`-bestanden in `./references/` en lees per bestand alleen de `# Titel` en eerste zin (zo verschijnen nieuwe recepten automatisch zonder wijziging aan `SKILL.md`).

2. **Toon keuzemenu (tenzij het recept al genoemd is):**
   - Noemde de gebruiker nog geen specifiek recept? Gebruik **`ask_question`** met `is_multi_select: true` en één optie per gevonden recept (titel + korte uitleg).

3. **Implementeer alleen de gekozen recepten:**
   - Lees uitsluitend de gekozen `.md`-bestanden uit `./references/` en voer ze anti-bloat uit.
   - Koppel zichtbare gebruikersopties aan `Models/AppSettings.cs` en `Views/SettingsPage.xaml`.

4. **Werk bij, valideer & commit:**
   - Werk `Data/changelog.json` (en zo nodig `Data/faq.json` + `AGENTS.md`) bij in eindgebruikerstaal.
   - Draai `<plugin-root>\scripts\validate-chassis.ps1 -ProjectDir "<ProjectDir>"` en maak een Conventional Commit.
