---
name: chassis-update-project
description: Full release: mandatory SemVer bump, changelog, FAQ (WinUI 3), README badge, AGENTS.md, validation.
---

# Chassis — Project bijwerken (`/chassis-update-project`)

`<plugin-root>` is twee mappen boven dit bestand. (Alleen changelog of KB? Gebruik `/chassis-update-changelog` of `/chassis-update-kb`.)

## 1. Detecteer type & SemVer-keuze (VERPLICHT)
- **WinUI 3:** `"projectType": "winui3"` (of ontbrekend met `Data/changelog.json` / `<UseWinUI>true</UseWinUI>`). **Universeel:** overige projecten (`generic`).
- Analyseer wijzigingen sinds de vorige release (`git log` / `git diff`). Volg **SemVer 2.0.0** (`patch` = fixes/verfijning, `minor` = nieuwe backwards-compatibele functies, `major` = brekende wijzigingen vanaf `1.0.0+`).
- Noem altijd `<huidige> → <voorgestelde>` en de reden in 1 zin. Vraag daarna (tenzij al exact opgegeven) via **`ask_question`**: **(Recommended) `<voorgestelde>`**, overige relevante SemVer-bumps, of **Zonder versiebump (`<huidige>` aanvullen)**.

## 2. Changelog & Kennisbank (datum `dd-MM-yyyy`)
- Schrijf eindgebruikers-Nederlands (BetterDutchie `dutch-style-guide` indien aanwezig); geen stacktraces, hashes, PR-nummers of bestandsnamen. Tags/kopjes: `Toegevoegd`, `Gewijzigd`, `Opgelost`.
- **WinUI 3:** `Data/changelog.json` met precies één release bovenaan (`"isCurrent": true`). **Universeel:** `CHANGELOG.md` bovenaan als `## [v<versie>] — dd-MM-yyyy`.
- **Kennisbank (alleen WinUI 3 — `Data/faq.json`):** `"categories"` begint met `"Alle"`; elke `article.category` staat erin; unieke kebab-case `id`; korte `summary` (1 zin); `body` met `\n\n` en `•`; `referenceLabel`/`referenceValue` beide `null` tenzij kopieerbaar pad/commando/endpoint.

## 3. SemVer synchroon houden

| # | WinUI 3 | Universeel (`generic`) |
| :- | :--- | :--- |
| 1 | `Directory.Build.props` (`VersionPrefix`, `VersionSuffix`, `AssemblyVersion`, `FileVersion`) | Stack-manifest (`package.json`, `pyproject.toml`, `Cargo.toml` of `VERSION`) |
| 2 | `.chassis.json` (`version`) | `.chassis.json` (`version`, indien aanwezig) |
| 3 | `Data/changelog.json` (vorige `isCurrent: false`, nieuwe bovenaan `true`) | `CHANGELOG.md` |
| 4 | Root `AGENTS.md` (versie + recente wijzigingen, max. 5 bullets) | Root `AGENTS.md` (versie + recente wijzigingen, max. 5 bullets) |
| 5 | `README.md` versiebadge (indien aanwezig) | `README.md` versiebadge (indien aanwezig) |

## 4. Valideer & commit
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "<plugin-root>\scripts\validate-chassis.ps1" -ProjectDir "<ProjectDir>"
```
Commit als `chore(release): bump versie naar v<versie> en werk changelog bij`.
