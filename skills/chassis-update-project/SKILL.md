---
name: chassis-update-project
description: Full release: mandatory SemVer bump, changelog, FAQ (WinUI 3), README badge, AGENTS.md, validation.
---

# Chassis — Project bijwerken (`/chassis-update-project`)

`<plugin-root>` is twee mappen boven dit bestand. (Alleen changelog of KB? Gebruik `/chassis-update-changelog` of `/chassis-update-kb`.)

## 1. Preflight & verplichte SemVer-keuze
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "<plugin-root>\scripts\check-chassis-state.ps1" -ProjectDir "<ProjectDir>" -IncludeChanges
```
- `+0 commits`, `dirty=nee` en `verSync=ja`? Stop direct met 1 melding.
- Alleen `verSync=nee` zonder codewijzigingen? Herstel alleen de synchronisatie zonder nep-release.
- **SemVer 2.0.0:** `patch` = fixes/verfijning; `minor` = nieuwe functies (vóór `1.0.0` ook brekende wijzigingen); `major` = brekende wijzigingen vanaf `1.0.0+` (of overgang naar `1.0.0`).
- Bij `dirty=ja`: geef aan dat open release-wijzigingen mee kunnen in de releasecommit (of eerst los gecommit worden).
- Toon de voorgestelde NL changelog-items + `<huidige> → <voorgestelde>` en de reden in 1 zin. Vraag daarna (tenzij exact opgegeven) via `ask_question`: **(Recommended) `<voorgestelde>`**, overige relevante SemVer-opties, of **Zonder versiebump (`<huidige>` aanvullen)**.

## 2. Changelog & Kennisbank (datum `dd-MM-yyyy`)
- Eindgebruikers-Nederlands (`dutch-style-guide` indien beschikbaar); geen hashes, PR-nummers of code-identifiers. Tags: `Toegevoegd`, `Gewijzigd`, `Opgelost`.
- **WinUI 3:** `Data/changelog.json` (bovenste `isCurrent: true`). **Universeel:** `CHANGELOG.md` als `## [v<versie>] — dd-MM-yyyy`.
- **Kennisbank (alleen WinUI 3 — `Data/faq.json`):** `categories` begint met `"Alle"`; elke `article.category` staat erin; unieke kebab-case `id`; korte `summary` (1 zin); `body` met `\n\n` en `•`; `referenceLabel`/`referenceValue` beide `null` tenzij kopieerbaar pad/commando/endpoint.

## 3. Versie synchroon houden

| WinUI 3 | Universeel (`generic`) |
| :--- | :--- |
| `Directory.Build.props` (`VersionPrefix`/`Suffix`/`Assembly`/`File`) | `package.json`, `pyproject.toml`, `Cargo.toml`, `VERSION` of `plugin.json` |
| `.chassis.json` (`version`) | `.chassis.json` (`version`, indien aanwezig) |
| `Data/changelog.json` | `CHANGELOG.md` |
| Root `AGENTS.md` (versie + max. 5 bullets) | Root `AGENTS.md` (versie + max. 5 bullets) |
| `README.md` (en `README.en.md`) versiebadge | `README.md` (en `README.en.md`) versiebadge |

## 4. Valideer & commit
Draai `scripts\validate-chassis.ps1 -ProjectDir "<ProjectDir>"` en commit als `chore(release): bump versie naar v<versie> en werk changelog bij`.
