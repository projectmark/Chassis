---
name: chassis-update-changelog
description: Update Data/changelog.json (WinUI 3) or CHANGELOG.md (universal projects) in end-user Dutch and ask whether to apply an auto-detected SemVer bump (patch/minor/major).
---

# Chassis — Changelog bijwerken (`/chassis-update-changelog`)

`<plugin-root>` is twee mappen boven dit `SKILL.md`-bestand.

## 1. Detecteer projecttype & inventariseer wijzigingen
- Lees `.chassis.json` (indien aanwezig), `AGENTS.md` en `git log` / `git diff` sinds de laatste release.
- **WinUI 3 (`projectType: "winui3"` of ontbrekend met `Data/changelog.json`):** lees `Directory.Build.props` en `Data/changelog.json`.
- **Universeel (`projectType: "generic"` of overig):** lees het gedetecteerde versiebestand (`package.json`, `pyproject.toml`, `Cargo.toml` of `VERSION`) en `CHANGELOG.md`.
- Stel eindgebruikers-items op (`Toegevoegd`, `Gewijzigd` of `Opgelost`) — geen stacktraces, hashes, PR-nummers, code-identifiers of doublures. Pas bij Nederlands de skill `dutch-style-guide` (BetterDutchie) toe als die beschikbaar is.
- Bepaal automatisch de passende SemVer-bump:
  - **Patch (`0.0.X` / `x.y.Z`):** alleen bugfixes (`Opgelost`) of kleine verfijningen.
  - **Minor (`0.X.0` / `x.Y.0`):** nieuwe gebruikersfuncties (`Toegevoegd`) of merkbare uitbreidingen (vóór `1.0.0` ook brekende wijzigingen).
  - **Major (`X.0.0`):** brekende wijzigingen vanaf `1.0.0+` of expliciete overgang naar `1.0.0`.

## 2. Vraag of de versie direct verhoogd moet worden
Gebruik **`ask_question`** (tenzij al expliciet aangegeven) met `<huidige-versie> → <nieuwe-versie>` en bump-soort:
- **(Recommended)** (bij releasewaardige wijzigingen): **Met versiebump naar `<nieuwe-versie>` (`<patch/minor/major>`)** — nieuwe release bovenaan en alle versieplekken synchroniseren.
- **Zonder versiebump (huidige release `<huidige-versie>` aanvullen)** — items toevoegen aan de bovenste release en datum bijwerken naar vandaag (`dd-MM-yyyy`).

## 3. Voer uit & synchroniseer
- Datum altijd `dd-MM-yyyy`.
- **WinUI 3 (`Data/changelog.json`):** precies **één** release bovenaan met `"isCurrent": true`. Bij versiebump synchroon:
  1. `Directory.Build.props` (`VersionPrefix`, `VersionSuffix`, `AssemblyVersion`, `FileVersion`).
  2. `.chassis.json` (`version`).
  3. `src/<AppName>/Data/changelog.json` (nieuwe `"isCurrent": true`, vorige `false`).
  4. Root `AGENTS.md` (versie + *Laatste status & recente wijzigingen*, max. 5 bullets).
  5. `README.md` versiebadge (indien aanwezig).
- **Universeel (`CHANGELOG.md`):** nieuwste release bovenaan als `## [v<versie>] — dd-MM-yyyy` met subkopjes `### Toegevoegd`, `### Gewijzigd`, `### Opgelost`. Bij versiebump synchroon:
  1. Stack-manifest (`package.json`, `pyproject.toml`, `Cargo.toml` of `VERSION`).
  2. `.chassis.json` (`version`, indien aanwezig).
  3. `CHANGELOG.md`.
  4. Root `AGENTS.md` (versie + recente wijzigingen, max. 5 bullets).
  5. `README.md` versiebadge (indien aanwezig).

## 4. Valideer & commit
- Bestaat `.chassis.json`? Draai dan:
  ```powershell
  powershell -NoProfile -ExecutionPolicy Bypass -File "<plugin-root>\scripts\validate-chassis.ps1" -ProjectDir "<ProjectDir>"
  ```
- Commit als `chore(release): bump versie naar v<nieuwe-versie> en werk changelog bij` (met bump) of `docs(changelog): werk changelog voor v<huidige-versie> bij` (zonder bump).
