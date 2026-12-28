---
name: chassis-update-project
description: Full Chassis release update for WinUI 3 or generic projects: bump SemVer, update changelog (and faq.json on WinUI 3), README badge, and AGENTS.md, validate, and commit.
---

# Chassis — Project bijwerken (`/chassis-update-project`)

`<plugin-root>` is twee mappen boven dit `SKILL.md`-bestand.

> Gebruik dit command voor een volledige release-update. Voor alleen de changelog of Kennisbank: gebruik `/chassis-update-changelog` of `/chassis-update-kb`.

## 1. Detecteer projecttype
- **WinUI 3:** `.chassis.json` heeft `"projectType": "winui3"` (of ontbreekt met `Data/changelog.json` / `<UseWinUI>true</UseWinUI>`).
- **Universeel (`generic`):** alle overige projecten (web, site, script, Python, Rust, enz.).

## 2. Eindgebruikers-changelog
- Helder Nederlands voor eindgebruikers — geen stacktraces, PR-/issue-nummers, commit-hashes of bestandsnamen. Gebruik `dutch-style-guide` (BetterDutchie) indien beschikbaar.
- Tags/kopjes: `Toegevoegd`, `Gewijzigd` of `Opgelost`; datum `dd-MM-yyyy`.
- **WinUI 3 (`Data/changelog.json`):** precies **één** release bovenaan met `"isCurrent": true`.
- **Universeel (`CHANGELOG.md`):** nieuwste release bovenaan als `## [v<versie>] — dd-MM-yyyy`.

## 3. Kennisbank (`Data/faq.json` — alleen WinUI 3)
- `"categories"` begint altijd met `"Alle"`; elke `article.category` staat exact in `"categories"`.
- Unieke kebab-case `id`, korte `summary` (1 zin), scanbare `body` (`\n\n` voor alinea's, `•` voor bullets).
- `referenceLabel` + `referenceValue` alleen voor een kopieerbaar pad/commando/endpoint; anders beide `null`.

## 4. SemVer synchroon houden
- **WinUI 3:**
  1. `Directory.Build.props` (`VersionPrefix`, `VersionSuffix`, `AssemblyVersion`, `FileVersion`).
  2. `.chassis.json` (`version`).
  3. `src/<AppName>/Data/changelog.json` (vorige `"isCurrent": false`, nieuwe bovenaan `"isCurrent": true`).
  4. Root `AGENTS.md` (versienummer + *Laatste status & recente wijzigingen*, max. 5 bullets).
  5. `README.md` versiebadge (indien aanwezig).
- **Universeel:**
  1. Stack-manifest (`package.json`, `pyproject.toml`, `Cargo.toml` of `VERSION`).
  2. `.chassis.json` (`version`, indien aanwezig).
  3. `CHANGELOG.md`.
  4. Root `AGENTS.md` (versienummer + recente wijzigingen, max. 5 bullets).
  5. `README.md` versiebadge (indien aanwezig).

## 5. Valideer & commit
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "<plugin-root>\scripts\validate-chassis.ps1" -ProjectDir "<ProjectDir>"
```
Maak daarna een Conventional Commit (bijv. `chore(release): bump versie naar v0.3.0 en werk changelog bij`).
