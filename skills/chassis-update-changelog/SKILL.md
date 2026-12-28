---
name: chassis-update-changelog
description: Update changelog.json or CHANGELOG.md in Dutch, following SemVer with a mandatory version suggestion.
---

# Chassis — Changelog bijwerken (`/chassis-update-changelog`)

`<plugin-root>` is twee mappen boven dit bestand.

## 1. Preflight, projecttype & wijzigingen
- Draai `powershell -NoProfile -ExecutionPolicy Bypass -File "<plugin-root>\scripts\check-chassis-state.ps1" -ProjectDir "<ProjectDir>"`. Meldt `[Deltas]` geen nieuwe commits en `dirty=nee` sinds de laatste changelog-update (en `verSync=ja`)? Meld dat de changelog al bij is en stop zonder wijzigingen of commit.
- Lees `.chassis.json` (indien aanwezig), `AGENTS.md` en `git log` / `git diff` sinds de laatste release.
- **WinUI 3:** `Directory.Build.props` + `Data/changelog.json`. **Universeel:** manifest (`package.json`, `pyproject.toml`, `Cargo.toml` of `VERSION`) + `CHANGELOG.md`.
- Stel eindgebruikers-items op (`Toegevoegd`, `Gewijzigd`, `Opgelost`) — geen stacktraces, hashes, PR-nummers of code-identifiers. Pas BetterDutchie `dutch-style-guide` toe indien beschikbaar.

## 2. Bepaal SemVer & doe ALTIJD een concrete versiesuggestie (VERPLICHT)
Volg strikt **Semantic Versioning 2.0.0** (`MAJOR.MINOR.PATCH`):
- **Patch (`x.y.Z+1`):** alleen bugfixes (`Opgelost`), tekst- of kleine verfijningen zonder nieuwe functies.
- **Minor (`x.Y+1.0`):** backwards-compatibele nieuwe functies (`Toegevoegd`) of merkbare uitbreidingen (vóór `1.0.0` ook brekende wijzigingen).
- **Major (`X+1.0.0`):** brekende wijzigingen vanaf `1.0.0+` of expliciete overgang naar `1.0.0`.

Noem **altijd** kort het huidige versienummer, het voorgestelde nieuwe versienummer (`<huidige> → <voorgestelde>`) en de SemVer-reden in 1 zin.
Vraag daarna (tenzij de gebruiker zelf al een exact versienummer opgaf) via **`ask_question`**:
- **(Recommended) `<voorgestelde>` (`<patch/minor/major>`)** — nieuwe release bovenaan en alle versiebestanden synchroon bijwerken.
- De overige relevante SemVer-opties (bijv. **Patch `<x.y.z>`** / **Minor `<x.y.0>`** / **Major `<x.0.0>`**, laat de aanbevolen optie niet dubbel staan).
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
