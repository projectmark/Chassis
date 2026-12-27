---
name: chassis-update-changelog
description: >-
  Use this skill when the user invokes /chassis-update-changelog or wants to
  update the end-user changelog (Data/changelog.json), optionally with an
  automatically determined SemVer version bump (0.0.X patch, 0.X.0 minor, or
  X.0.0 major) after asking the user.
---

# Chassis — Changelog bijwerken (`/chassis-update-changelog`)

`<plugin-root>` is twee mappen boven dit `SKILL.md`-bestand.

## 1. Inventariseer wijzigingen & bepaal SemVer automatisch
- Lees `.chassis.json`, `Directory.Build.props`, `Data/changelog.json` en `AGENTS.md`, plus recente wijzigingen (`git log` / `git diff` sinds de laatste release of changelog-update).
- Stel voorlopige eindgebruikers-items op met alleen de tags `Toegevoegd`, `Gewijzigd` of `Opgelost` (helder Nederlands — geen stacktraces, commit-hashes, PR-nummers of code-identifiers; geen doublures met items die al in de huidige release staan).
- Bepaal automatisch de passende SemVer-bump op basis van de wijzigingen:
  - **Patch (`0.0.X` / `x.y.Z`):** alleen bugfixes (`Opgelost`) of kleine verfijningen zonder nieuwe gebruikersfuncties.
  - **Minor (`0.X.0` / `x.Y.0`):** nieuwe gebruikersfuncties (`Toegevoegd`) of merkbare functionele uitbreidingen (en vóór `1.0.0` ook breaking changes).
  - **Major (`X.0.0`):** breaking changes vanaf `1.0.0+` (of expliciete overgang naar `1.0.0`).

## 2. Vraag of de versie gelijk gebumpt moet worden
Gebruik **`ask_question`** (tenzij de gebruiker dit al expliciet in de prompt aangaf) en toon het voorgestelde versienummer (`<huidige-versie> → <nieuwe-versie>`, incl. automatisch bepaalde bump-soort):
- **(Recommended)** (als er nieuwe releasewaardige wijzigingen zijn): **Met versie-bump naar `<nieuwe-versie>` (`<patch/minor/major>`)** — nieuwe release bovenaan `Data/changelog.json` (`"isCurrent": true`, vorige op `false`) en versie op 4 plekken synchroniseren.
- **Zonder versie-bump (huidige release `<huidige-versie>` aanvullen)** — voeg de items toe aan de bovenste release (`"isCurrent": true`) en werk de datum bij naar vandaag (`dd-MM-yyyy`).

## 3. Voer de gekozen update uit
- Datum altijd in formaat `dd-MM-yyyy`; precies **één** release bovenaan met `"isCurrent": true`.
- **Alleen bij versie-bump — synchroniseer alle 4 plekken:**
  1. `Directory.Build.props` (`VersionPrefix`, `VersionSuffix`, `AssemblyVersion`, `FileVersion`).
  2. `.chassis.json` (`version`).
  3. `src/<AppName>/Data/changelog.json` (nieuwe release bovenaan `"isCurrent": true`, vorige `"isCurrent": false`).
  4. Root `AGENTS.md` (versienummer + *Laatste status & recente wijzigingen*, max. 5 bullets).

## 4. Valideer & commit
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "<plugin-root>\scripts\validate-chassis.ps1" -ProjectDir "<ProjectDir>"
```
Maak daarna een Conventional Commit:
- Bij versie-bump: `chore(release): bump versie naar v<nieuwe-versie> en werk changelog bij`
- Zonder versie-bump: `docs(changelog): werk changelog voor v<huidige-versie> bij`
