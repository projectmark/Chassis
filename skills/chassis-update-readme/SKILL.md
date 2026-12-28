---
name: chassis-update-readme
description: Create or update README.md (and README.en.md) with dynamic badges and AI disclaimer.
---

# Chassis — README bijwerken (`/chassis-update-readme`)

`<plugin-root>` is twee mappen boven dit bestand.

## 1. Metadata & taalkeuze
- Lees `AGENTS.md`, bestaande `README.md`, `.chassis.json` (indien aanwezig), `git remote get-url origin` en passend manifest (`Directory.Build.props` + `Data/*.json`, `plugin.json`, of `package.json`/`pyproject.toml`/`Cargo.toml`/`VERSION` + `CHANGELOG.md`).
- Staat `"readmeLanguages"` niet in `.chassis.json` en is geen taal genoemd? Vraag via `ask_question`: **(Recommended) Nederlands (`README.md`)**, **Engels (`README.md`)** of **Beide (`README.md` + `README.en.md`)**. Sla op in `.chassis.json` (`["nl"]`, `["en"]` of `["nl", "en"]`).
- Verzin nooit URL's, versies of auteurs.

## 2. BetterDutchie (bij `"nl"`)
- Is skill `dutch-style-guide` beschikbaar? Pas die altijd toe op Nederlandse tekst. **Conflictregel:** de verplichte Chassis AI-disclaimer blijft altijd staan (boven BetterDutchie regel 36).
- Niet beschikbaar? Meld kort en bied aan om **BetterDutchie** te installeren via `https://github.com/projectmark/BetterDutchie`.

## 3. Regels
- **Logo:** alleen `<img src="..." />` als het bestand echt bestaat (bijv. `assets/logo.png`, `public/logo.png`, `Assets/AppLogo.png`).
- **Badges:** versie (indien bekend) + licentie + alleen echte stackbadges (geen WinUI 3/Windows 11 op web-/scriptprojecten).
- **Tweetalig:** headerlink `Nederlands · [English](README.en.md)` in `README.md` en `[Nederlands](README.md) · English` in `README.en.md`.
- **Links & controle:** GitHub-links (*Discussions*, *Issues*, *Auteurs*) alleen bij bekende remote. Controleer ankerlinks (GitHub stript emoji's), paden en versiebadge. Commit als `docs(readme): werk README bij in Chassis-layout`.

## 4. Sjabloon (NL; vertaal koppen voor EN)
```markdown
<div align="center">
<!-- Alleen als logobestand bestaat: -->
<img src="<logopad>" alt="Logo van <DisplayName>" width="108" height="108" />

# <DisplayName>
<!-- Alleen tweetalig: --><p>Nederlands · <a href="README.en.md">English</a></p>

**<Tagline.>**  
<Kernstack in 1 regel.>

<p>
  <img src="https://img.shields.io/badge/versie-<VERSIE>-0078D4?style=flat-square" alt="Versie <VERSIE>" />
  <!-- Alleen echte stackbadges -->
  <img src="https://img.shields.io/badge/Licentie-<LICENTIE_LABEL>-2EA44F?style=flat-square" alt="Licentie <LICENTIE_LABEL>" />
</p>
<p><a href="#-highlights">Highlights</a> · <a href="#-overzicht">Overzicht</a> · <a href="#-gebruik">Gebruik</a> · <a href="#-installatie">Installatie</a> · <a href="#licentie">Licentie</a></p>
</div>

---

<Intro van 1–2 zinnen.>

> [!IMPORTANT]
> **Disclaimer AI-ontwikkeling:** <DisplayName> komt hoofdzakelijk tot stand met AI (**Antigravity**). Door AI gegenereerde code kan onvoorziene fouten, logicafouten of beveiligingsrisico's bevatten. Test alle functies eerst in een veilige omgeving voordat je ze in productie gebruikt. De ontwikkelaar aanvaardt geen aansprakelijkheid voor systeeminstabiliteit of gegevensverlies door gebruik van deze software.

## 🌟 Highlights
- <Voordeel 1–3>

## ℹ️ Overzicht
<Wat het project oplost, wie het maakt en waarom.>

### ✍️ Auteurs
- [<Auteur>](<URL>)

## 🚀 Gebruik
<1 zin + kort voorbeeld.>

## ⬇️ Installatie
<Kortste bruikbare stappen (geen dev-jargon voor eindgebruikers-apps) + **Vereisten:** ...>

## 💭 Feedback en bijdragen
Vragen, ideeën of een fout gevonden? Deel ze via [Discussions](<repo>/discussions) of open een melding in [Issues](<repo>/issues). Bijdragen zijn welkom via een wijzigingsverzoek (pull request).

## Licentie
Dit project valt onder de **<Licentienaam>**-licentie — zie [LICENSE](LICENSE) voor de volledige tekst.
```

**Engelse AI-disclaimer (`en` / `README.en.md`):**
```markdown
> [!IMPORTANT]
> **AI Development Disclaimer:** <DisplayName> is primarily developed with AI assistance (**Antigravity**). AI-generated code may contain unexpected errors, logic bugs, or security risks. Always test all features in a safe environment before using them in production. The developer accepts no liability for system instability or data loss resulting from using this software.
```
