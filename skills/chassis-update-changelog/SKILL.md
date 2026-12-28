---
name: chassis-update-changelog
description: Update changelog.json or CHANGELOG.md in Dutch and optionally bump SemVer.
---

# Chassis — Changelog bijwerken (`/chassis-update-changelog`)

`<plugin-root>` is twee mappen boven dit bestand.

## 1. Detecteer projecttype & inventariseer
- Lees `.chassis.json` (indien aanwezig), `AGENTS.md` en `git log` / `git diff` sinds de laatste release.
- **WinUI 3:** `Directory.Build.props` + `Data/changelog.json`. **Universeel:** manifest (`package.json`, `pyproject.toml`, `Cargo.toml` of `VERSION`) + `CHANGELOG.md`.
- Stel eindgebruikers-items op (`Toegevoegd`, `Gewijzigd`, `Opgelost`) — geen stacktraces, hashes, PR-nummers of code-identifiers. Pas BetterDutchie `dutch-style-guide` toe indien beschikbaar.
- Bepaal automatische SemVer-bump:
  - **Patch:** alleen bugfixes (`Opgelost`) of kleine verfijningen.
  - **Minor:** nieuwe functies (`Toegevoegd`) / merkbare uitbreidingen (vóór `1.0.0` ook brekend).
  - **Major:** brekende wijzigingen vanaf `1.0.0+` of overgang naar `1.0.0`.

## 2. Vraag versiebump (tenzij al genoemd)
Gebruik `ask_question` met `<huidige> → <nieuwe>` en bump-soort:
- **(Recommended)** (bij releasewaardige wijzigingen): **Met versiebump naar `<nieuwe>` (`<patch/minor/major>`)** — nieuwe release bovenaan en synchroon bijwerken.
- **Zonder versiebump (`<huidige>` aanvullen)** — items toevoegen aan bovenste release, datum naar vandaag (`dd-MM-yyyy`).

## 3. Bijwerken & synchroniseren (datum altijd `dd-MM-yyyy`)
- **WinUI 3:** precies één release bovenaan met `"isCurrent": true`. **Universeel:** bovenaan als `## [v<versie>] — dd-MM-yyyy` met `### Toegevoegd` / `### Gewijzigd` / `### Opgelost`.
- Bij versiebump synchroon:

| # | WinUI 3 | Universeel |
| :- | :--- | :--- |
| 1 | `Directory.Build.props` (`VersionPrefix`, `VersionSuffix`, `AssemblyVersion`, `FileVersion`) | Stack-manifest (`package.json`, `pyproject.toml`, `Cargo.toml`, `VERSION`) |
| 2 | `.chassis.json` (`version`) | `.chassis.json` (`version`, indien aanwezig) |
| 3 | `Data/changelog.json` (vorige `false`, nieuwe `true`) | `CHANGELOG.md` |
| 4 | Root `AGENTS.md` (versie + max. 5 bullets) | Root `AGENTS.md` (versie + max. 5 bullets) |
| 5 | `README.md` versiebadge (indien aanwezig) | `README.md` versiebadge (indien aanwezig) |

## 4. Valideer & commit
- Bestaat `.chassis.json`? Draai `<plugin-root>\scripts\validate-chassis.ps1 -ProjectDir "<ProjectDir>"`.
- Commit als `chore(release): bump versie naar v<nieuwe> en werk changelog bij` of `docs(changelog): werk changelog voor v<huidige> bij`.
