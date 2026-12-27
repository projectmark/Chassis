---
name: chassis-update-changelog
description: Update Data/changelog.json in end-user Dutch and ask whether to apply an auto-detected SemVer bump (patch/minor/major).
---

# Chassis — Changelog bijwerken (`/chassis-update-changelog`)

`<plugin-root>` is twee mappen boven dit `SKILL.md`-bestand.

## 1. Inventariseer wijzigingen & bepaal SemVer automatisch
- Lees `.chassis.json`, `Directory.Build.props`, `Data/changelog.json`, `AGENTS.md` en `git log` / `git diff` sinds de laatste release.
- Stel eindgebruikers-items op (`Toegevoegd`, `Gewijzigd` of `Opgelost`) — geen stacktraces, hashes, PR-nummers, code-identifiers of doublures.
- Bepaal automatisch de passende SemVer-bump:
  - **Patch (`0.0.X` / `x.y.Z`):** alleen bugfixes (`Opgelost`) of kleine verfijningen.
  - **Minor (`0.X.0` / `x.Y.0`):** nieuwe gebruikersfuncties (`Toegevoegd`) of merkbare uitbreidingen (vóór `1.0.0` ook breaking changes).
  - **Major (`X.0.0`):** breaking changes vanaf `1.0.0+` of expliciete overgang naar `1.0.0`.

## 2. Vraag of de versie gelijk gebumpt moet worden
Gebruik **`ask_question`** (tenzij al expliciet aangegeven) met `<huidige-versie> → <nieuwe-versie>` en bump-soort:
- **(Recommended)** (bij releasewaardige wijzigingen): **Met versie-bump naar `<nieuwe-versie>` (`<patch/minor/major>`)** — nieuwe release bovenaan en 4 plekken synchroniseren.
- **Zonder versie-bump (huidige release `<huidige-versie>` aanvullen)** — items toevoegen aan bovenste release (`"isCurrent": true`) en datum bijwerken naar vandaag (`dd-MM-yyyy`).

## 3. Voer uit & synchroniseer
- Datum altijd `dd-MM-yyyy`; precies **één** release bovenaan met `"isCurrent": true`.
- **Alleen bij versie-bump (4 plekken synchroon):**
  1. `Directory.Build.props` (`VersionPrefix`, `VersionSuffix`, `AssemblyVersion`, `FileVersion`).
  2. `.chassis.json` (`version`).
  3. `src/<AppName>/Data/changelog.json` (nieuwe `"isCurrent": true`, vorige `false`).
  4. Root `AGENTS.md` (versie + *Laatste status & recente wijzigingen*, max. 5 bullets).

## 4. Valideer & commit
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "<plugin-root>\scripts\validate-chassis.ps1" -ProjectDir "<ProjectDir>"
```
Commit als `chore(release): bump versie naar v<nieuwe-versie> en werk changelog bij` (met bump) of `docs(changelog): werk changelog voor v<huidige-versie> bij` (zonder bump).
