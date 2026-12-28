---
name: chassis-recipes
description: Browse and add universal project recipes (SemVer, Git-Workflow, Set-License, GitHub Feedback-button, README-structure) and optional Windows 11 / WinUI 3 recipes.
---

# Chassis — Projectrecepten (`/chassis-recipes`)

`<plugin-root>` is twee mappen boven dit `SKILL.md`-bestand; recepten staan in `./references/universal/*.md` (altijd) en `./references/winui3/*.md` (alleen WinUI 3).

## Stappen

1. **Detecteer projecttype & inventariseer dynamisch recepten:**
   - **WinUI 3 (`winui3`):** `.chassis.json` heeft `"projectType": "winui3"` (of mist `projectType`), of er bestaat een `.csproj` met `<UseWinUI>true</UseWinUI>`.
   - **Universeel (`generic`):** alle overige projecten (web, site, script, Python, Rust, enz.).
   - Lijst alle `.md`-bestanden in `./references/universal/` (altijd) en `./references/winui3/` (alleen bij `winui3`). Lees per bestand alleen `# Titel` en eerste zin.

2. **Toon keuzemenu (tenzij het recept al genoemd is):**
   - Gebruik **`ask_question`** met `is_multi_select: true` en één optie per gevonden recept, voorzien van voorvoegsel `[Universeel]` of `[WinUI 3]` plus korte uitleg.

3. **Zorg voor lichtgewicht projectbasis (bij `generic` zonder `.chassis.json` of `AGENTS.md`):**
   - Maak een compact `.chassis.json` aan:
     ```json
     {
       "schema": "chassis/v1",
       "projectType": "generic",
       "displayName": "<Projectnaam>",
       "version": "<gedetecteerde versie of 0.1.0>",
       "blueprintVersion": "0.3.1",
       "recipes": []
     }
     ```
   - Maak indien afwezig een compact project-`AGENTS.md` aan met doel, stack en een lege sectie `## Actieve Chassis-regels`.

4. **Implementeer alleen de gekozen recepten:**
   - Lees uitsluitend de gekozen `.md`-bestanden en voer ze lichtgewicht uit.
   - Koppel zichtbare WinUI 3-gebruikersopties aan `Models/AppSettings.cs` en `Views/SettingsPage.xaml`.
   - Registreer elke toegepaste recept-id (bestandsnaam zonder `.md`) in `.chassis.json` onder `"recipes"`.

5. **Valideer & commit:**
   - Draai `<plugin-root>\scripts\validate-chassis.ps1 -ProjectDir "<ProjectDir>"`.
   - Maak een Conventional Commit (bij WinUI 3 werk zo nodig ook `Data/changelog.json` / `Data/faq.json` bij).
