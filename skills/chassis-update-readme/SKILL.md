---
name: chassis-update-readme
description: Create or update README.md (and README.en.md) with dynamic badges and AI disclaimer.
---

# Chassis — README bijwerken (`/chassis-update-readme`)

`<plugin-root>` is twee mappen boven dit bestand. Open `./references/readme-template.md` alleen bij een **nieuwe** `README.md` of `README.en.md` (niet bij kleine updates aan een bestaande README).

## 1. Preflight, metadata & taalkeuze
- Draai `powershell -NoProfile -ExecutionPolicy Bypass -File "<plugin-root>\scripts\check-chassis-state.ps1" -ProjectDir "<ProjectDir>"`. Is `README.md` al Chassis-conform (`disclaimer=ja`, `verMatch=ja`) en zijn er geen projectwijzigingen (`+0 commits`)? Stop zonder herschrijven. Alleen versie/licentie gewijzigd? Patch gericht zonder `./references/readme-template.md` te openen.
- Lees `AGENTS.md`, bestaande `README.md`, `.chassis.json` (indien aanwezig), `git remote get-url origin` en passend manifest (`Directory.Build.props` + `Data/*.json`, `plugin.json`, of `package.json`/`pyproject.toml`/`Cargo.toml`/`VERSION` + `CHANGELOG.md`).
- Staat `"readmeLanguages"` niet in `.chassis.json` en is geen taal genoemd? Vraag via `ask_question`: **(Recommended) Nederlands (`README.md`)**, **Engels (`README.md`)** of **Beide (`README.md` + `README.en.md`)**. Sla op in `.chassis.json` (`["nl"]`, `["en"]` of `["nl", "en"]`).
- Verzin nooit URL's, versies of auteurs.

## 2. BetterDutchie (bij `"nl"`)
- Is skill `dutch-style-guide` beschikbaar? Pas die altijd toe op Nederlandse tekst. **Conflictregel:** de verplichte Chassis AI-disclaimer blijft altijd staan (boven BetterDutchie regel 36).
- Niet beschikbaar? Meld kort en bied aan om **BetterDutchie** te installeren via `https://github.com/projectmark/BetterDutchie`.

## 3. Regels & afronden
- **Logo:** alleen `<img src="..." />` als het bestand echt bestaat (bijv. `assets/logo.png`, `public/logo.png`, `Assets/AppLogo.png`).
- **Badges:** versie (indien bekend) + licentie + alleen echte stackbadges (geen WinUI 3/Windows 11 op web-/scriptprojecten).
- **Tweetalig:** headerlink `Nederlands · [English](README.en.md)` in `README.md` en `[Nederlands](README.md) · English` in `README.en.md`.
- **Controle:** GitHub-links (*Discussions*, *Issues*, *Auteurs*) alleen bij bekende remote. Controleer ankerlinks (GitHub stript emoji's), paden en versiebadge.
- **Commit:** `docs(readme): werk README bij in Chassis-layout`.
