---
name: chassis-update-changelog
description: Update changelog.json or CHANGELOG.md (NL/EN), following SemVer with a mandatory version suggestion.
---

# Chassis — Changelog bijwerken (`/chassis-update-changelog`)

`<plugin-root>` is twee mappen boven dit bestand.

## 1. Preflight & wijzigingen (1 aanroep)
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "<plugin-root>\scripts\check-chassis-state.ps1" -ProjectDir "<ProjectDir>" -IncludeChanges
```
- `+0 commits`, `dirty=nee` en `verSync=ja`? Meld dat de changelog al bij is en stop zonder wijzigingen of commit.
- Gebruik `[Changes]` (en alleen gericht `git diff` indien nodig) om eindgebruikers-items op te stellen in NL én EN (`Toegevoegd`/`Gewijzigd`/`Opgelost` voor NL, `Added`/`Changed`/`Fixed` voor EN; geen hashes, PR-nummers of code-identifiers; `dutch-style-guide` voor NL indien beschikbaar).

## 2. Verplichte SemVer-keuze
- **Patch (`x.y.Z+1`):** bugfixes, tekst- of kleine verfijningen.
- **Minor (`x.Y+1.0`):** backwards-compatibele functies/uitbreidingen (vóór `1.0.0` ook brekende wijzigingen).
- **Major (`X+1.0.0`):** brekende wijzigingen vanaf `1.0.0+` (of overgang naar `1.0.0`).

Toon **direct** de voorgestelde changelog-items plus `<huidige> → <voorgestelde>` en de reden in 1 zin. Vraag daarna (tenzij exact opgegeven) via `ask_question`:
- **(Recommended) `<voorgestelde>` (`<patch/minor/major>`)** — nieuwe release + synchrone versiebump.
- Overige relevante SemVer-opties (zonder duplicaat).
- **Zonder versiebump (`<huidige>` aanvullen)** — items toevoegen, datum naar vandaag (`dd-MM-yyyy`).

## 3. Bijwerken & synchroniseren (datum `dd-MM-yyyy`)
- **WinUI 3:** `Data/changelog.json` (en `Data/changelog.en.json` indien tweetalig; bovenste release `isCurrent: true`). **Universeel:** `CHANGELOG.md` als `## [v<versie>] — dd-MM-yyyy`.
- Synchroniseer bij bump:

| WinUI 3 | Universeel |
| :--- | :--- |
| `Directory.Build.props` (`VersionPrefix`/`Suffix`/`Assembly`/`File`) | `package.json`, `pyproject.toml`, `Cargo.toml`, `VERSION` of `plugin.json` |
| `.chassis.json` (`version`) | `.chassis.json` (`version`, indien aanwezig) |
| `Data/changelog.json` | `CHANGELOG.md` |
| Root `AGENTS.md` (versie + max. 5 bullets) | Root `AGENTS.md` (versie + max. 5 bullets) |
| `README.md` (en `README.en.md`) versiebadge | `README.md` (en `README.en.md`) versiebadge |

## 4. Valideer & commit
Draai `scripts\validate-chassis.ps1 -ProjectDir "<ProjectDir>"` (indien `.chassis.json` bestaat). Commit als `chore(release): bump versie naar v<nieuwe> en werk changelog bij` of `docs(changelog): werk changelog voor v<huidige> bij`.
