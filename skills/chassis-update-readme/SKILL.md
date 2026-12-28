---
name: chassis-update-readme
description: Create or update README.md (and README.en.md) with dynamic badges and AI disclaimer.
---

# Chassis — README bijwerken (`/chassis-update-readme`)

`<plugin-root>` is twee mappen boven dit bestand. Open `./references/readme-template.md` alleen bij een **nieuwe** `README.md` of `README.en.md`.

## 1. Preflight & taalkeuze (1 aanroep)
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "<plugin-root>\scripts\check-chassis-state.ps1" -ProjectDir "<ProjectDir>" -IncludeChanges
```
- `readme` (en evt. `readmeEn`) al conform (`disclaimer=ja`, `verMatch=ja`) en `+0 commits`? Stop zonder herschrijven. Alleen versie/licentie gewijzigd? Patch gericht zonder `./references/readme-template.md`.
- Gebruik `remote` en `readmeLangs` uit de preflight (geen losse `git remote`-call). Lees `AGENTS.md`, bestaande `README.md` (en `README.en.md`) en passend manifest.
- Is `readmeLangs=onbekend` en staat geen taal genoemd? Leid af uit aanwezige `README.en.md` (dan `nl,en`), of vraag via `ask_question`: **(Recommended) Nederlands (`README.md`)**, **Engels (`README.md`)** of **Beide (`README.md` + `README.en.md`)**. Sla `"readmeLanguages"` **alleen** op in `.chassis.json` als dat bestand al bestaat.
- Verzin nooit URL's, versies of auteurs.

## 2. BetterDutchie (bij `"nl"`)
- `dutch-style-guide` beschikbaar? Altijd toepassen. **Conflictregel:** de verplichte Chassis AI-disclaimer blijft altijd staan (boven regel 36).
- Niet beschikbaar? Meld kort en bied installatie aan via `https://github.com/projectmark/BetterDutchie`.

## 3. Regels & afronden
- **Logo:** alleen `<img src="..." />` als het bestand echt bestaat.
- **Badges:** versie (indien bekend) + licentie + alleen echte stackbadges.
- **Tweetalig:** `Nederlands · [English](README.en.md)` en `[Nederlands](README.md) · English`.
- **Links:** GitHub-links (*Discussions*, *Issues*, *Auteurs*) alleen bij bekende `remote`. Check ankerlinks (GitHub stript emoji's), paden en badge.
- **Commit:** `docs(readme): werk README bij in Chassis-layout`.
