---
name: chassis-update-project
description: Full Chassis release update: bump SemVer, update changelog.json, faq.json, and AGENTS.md, validate, and commit.
---

# Chassis — Project bijwerken (`/chassis-update-project`)

`<plugin-root>` is twee mappen boven dit `SKILL.md`-bestand.

> Gebruik dit command voor een volledige release-update. Voor alleen de changelog of Kennisbank: gebruik `/chassis-update-changelog` of `/chassis-update-kb`.

## 1. Eindgebruikers-changelog (`Data/changelog.json`)
- Helder Nederlands voor eindgebruikers — geen stacktraces, PR-/issue-nummers, commit-hashes of bestandsnamen.
- Tags: `Toegevoegd`, `Gewijzigd` of `Opgelost`; datum `dd-MM-yyyy`; precies **één** release bovenaan met `"isCurrent": true`.

## 2. Kennisbank (`Data/faq.json`)
- `"categories"` begint altijd met `"Alle"`; elke `article.category` staat exact in `"categories"`.
- Unieke kebab-case `id`, korte `summary` (1 zin), scanbare `body` (`\n\n` voor alinea's, `•` voor bullets).
- `referenceLabel` + `referenceValue` alleen voor een kopieerbaar pad/commando/endpoint; anders beide `null`.

## 3. SemVer synchroon op 4 plekken
1. `Directory.Build.props` (`VersionPrefix`, `VersionSuffix`, `AssemblyVersion`, `FileVersion`).
2. `.chassis.json` (`version`).
3. `src/<AppName>/Data/changelog.json` (vorige `"isCurrent": false`, nieuwe bovenaan `"isCurrent": true`).
4. Root `AGENTS.md` (versienummer + *Laatste status & recente wijzigingen*, max. 5 bullets).

## 4. Valideer & commit
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "<plugin-root>\scripts\validate-chassis.ps1" -ProjectDir "<ProjectDir>"
```
Maak daarna een Conventional Commit (bijv. `chore(release): bump versie naar v0.2.0 en werk changelog bij`).
