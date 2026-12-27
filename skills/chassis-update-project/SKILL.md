---
name: chassis-update-project
description: >-
  Use this skill to update a Chassis Windows 11 project after building features or
  fixes: bump the SemVer version (patch/minor/major/pre-release), update the
  end-user changelog (changelog.json), Knowledge Base / FAQ (faq.json), and
  project AGENTS.md, validate project metadata, and commit cleanly.
---

# Chassis — Project bijwerken (`/chassis-update-project`)

`<plugin-root>` is twee mappen boven dit `SKILL.md`-bestand.

## 1. Eindgebruikers-changelog (`Data/changelog.json`)
- Helder Nederlands voor eindgebruikers — **geen** stacktraces, PR-/issue-nummers, commit-hashes, klassen- of bestandsnamen.
- Alleen categorieën `Toegevoegd`, `Gewijzigd` of `Opgelost`; datum `dd-MM-yyyy`; precies **één** release bovenaan heeft `"isCurrent": true`.

```json
{
  "releases": [
    {
      "version": "0.2.0",
      "date": "27-12-2026",
      "isCurrent": true,
      "items": [
        { "category": "Toegevoegd", "text": "Snelkoppeling toegevoegd om direct een nieuw profiel aan te maken." }
      ]
    }
  ]
}
```

## 2. Kennisbank (`Data/faq.json`)
- `"categories"` begint altijd met `"Alle"`, en elke `article.category` staat in `"categories"`.
- Korte `summary` (1 zin), scanbare `body` (`\n\n` voor alinea's, `•` voor bullets).
- Vul `referenceLabel` + `referenceValue` alleen in voor een kopieerbaar pad/commando/endpoint; anders beide `null`.

## 3. SemVer & sessie-overdracht (4 plekken synchroon)
1. `Directory.Build.props` (`VersionPrefix`, `VersionSuffix`, `AssemblyVersion`, `FileVersion`).
2. `.chassis.json` (`version`).
3. `src/<AppName>/Data/changelog.json` (vorige release `"isCurrent": false`, nieuwe bovenaan `"isCurrent": true`).
4. Root `AGENTS.md` (versienummer + *Laatste status & recente wijzigingen*, max. 5 korte bullets).

## 4. Valideer & commit
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "<plugin-root>\scripts\validate-chassis.ps1" -ProjectDir "<ProjectDir>"
```
Maak daarna een gerichte Conventional Commit (bijv. `chore(release): bump versie naar v0.2.0 en werk changelog bij`).
