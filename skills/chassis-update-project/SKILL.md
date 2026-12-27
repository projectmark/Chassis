---
name: chassis-update-project
description: >-
  Use this skill to update a Chassis Windows 11 project after building features or
  fixes: bump the SemVer version (patch/minor/major/pre-release), update the
  end-user changelog (changelog.json) and Knowledge Base / FAQ (faq.json),
  validate project metadata, and commit cleanly.
---

# Chassis — Project bijwerken (SemVer, Changelog & Kennisbank)

Gebruik deze procedure bij elke functionele wijziging, bugfix, nieuwe Kennisbank-uitleg of SemVer-versiesprong in een Chassis-project.

## 1. Eindgebruikers-changelog (`Data/changelog.json`)

- Schrijf **altijd voor eindgebruikers** in helder, natuurlijk Nederlands.
- **Verboden in changelog-teksten:** stacktraces, PR-/issue-nummers, commit-hashes, interne klassennamen, bestandsnamen of ontwikkelaarsjargon.
- Gebruik uitsluitend de 3 categorie-tags:
  - `Toegevoegd` — nieuwe zichtbare functionaliteit of instelling.
  - `Gewijzigd` — verbeterde werking, verfijnd ontwerp of aangepaste standaardwaarde.
  - `Opgelost` — zichtbare bugfix of stabiliteitsverbetering.
- Datumformaat: `dd-MM-yyyy` (bijv. `27-12-2026`).
- Precies **één** release bovenaan heeft `"isCurrent": true`.

### Schema-voorbeeld
```json
{
  "releases": [
    {
      "version": "0.2.0-beta",
      "date": "27-12-2026",
      "isCurrent": true,
      "items": [
        { "category": "Toegevoegd", "text": "Snelkoppeling toegevoegd om direct een nieuw profiel aan te maken." },
        { "category": "Opgelost", "text": "Vensterpositie blijft nu behouden na het wisselen van beeldscherm." }
      ]
    }
  ]
}
```

## 2. Kennisbank (`Data/faq.json`)

- Houd artikelen scanbaar met een korte `summary` (1 zin) en heldere `body` (gebruik `\n\n` voor alinea's en `•` voor korte opsommingen).
- Zorg dat elke `article.category` voorkomt in de `categories`-lijst (met `"Alle"` altijd op positie 0).
- Vul `referenceLabel` + `referenceValue` alleen in wanneer de gebruiker daadwerkelijk een pad, sneltoetsreeks, commando of endpoint wil kunnen kopiëren. Laat beide anders `null`.

## 3. SemVer-release bumpen & sessie-overdracht bijwerken

Werk bij een nieuwe versie of afgeronde wijzigingsronde altijd **vier plekken synchroon** bij:
1. `Directory.Build.props` (`VersionPrefix`, `VersionSuffix`, `AssemblyVersion`, `FileVersion`).
2. `.chassis.json` (`version`).
3. `src/<AppName>/Data/changelog.json` (zet vorige release op `"isCurrent": false`, voeg nieuwe release bovenaan toe met `"isCurrent": true`).
4. `AGENTS.md` in de projectroot: werk de huidige versie en de korte sectie *Laatste status & recente wijzigingen* (max. 5 bullets) bij zodat een volgende sessie of andere computer direct zonder onnodig tokenverbruik verder kan.

## 4. Validatie & Commit

1. Draai het validatiescript vanuit de Chassis-plugin:
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File "<plugin-root>\scripts\validate-chassis.ps1" -ProjectDir "<ProjectDir>"
   ```
2. Maak een gerichte Git-commit (bijv. `docs(changelog): werk changelog bij voor v0.2.0-beta` of samen met de feature-commit).
