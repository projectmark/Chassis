---
name: chassis-update-readme
description: Create or rewrite README.md (and optional README.en.md) in the universal Chassis layout with dynamic stack badges, optional logo, BetterDutchie Dutch style, and mandatory AI disclaimer.
---

# Chassis — README bijwerken (`/chassis-update-readme`)

`<plugin-root>` is twee mappen boven dit `SKILL.md`-bestand.

## 1. Verzamel metadata & kies taal
- Lees `AGENTS.md`, bestaande `README.md`, `.chassis.json` (indien aanwezig) en `git remote get-url origin`.
- Verzamel projectmetadata passend bij de stack:
  - **WinUI 3:** `Directory.Build.props`, `Data/changelog.json`, `Data/faq.json`.
  - **Plugin/tooling:** `plugin.json`.
  - **Overig / Web:** `package.json`, `pyproject.toml`, `Cargo.toml`, `VERSION`, `CHANGELOG.md`.
- **Taalkeuze:** staat `"readmeLanguages"` nog niet in `.chassis.json` en noemde de gebruiker geen taal? Vraag dan via **`ask_question`**:
  - **(Recommended) Nederlands (`README.md`)**
  - **Engels (`README.md`)**
  - **Beide — Nederlands en Engels (`README.md` + `README.en.md` met taalswitcher)**
- Bestaat `.chassis.json`? Sla de keuze op als `"readmeLanguages": ["nl"]`, `["en"]` of `["nl", "en"]`.
- Verzin nooit URL's, versies of auteurs; vraag alleen kort na als iets essentieels ontbreekt.

## 2. Nederlandse stijlgids (BetterDutchie)
Zodra je Nederlandse README-tekst schrijft (`"nl"`):
- Controleer of de skill **`dutch-style-guide`** (BetterDutchie-plugin) beschikbaar is.
- **Beschikbaar:** lees en pas `dutch-style-guide` altijd toe op alle Nederlandse teksten. **Conflictregel:** de verplichte Chassis AI-disclaimer blijft altijd staan en gaat boven BetterDutchie regel 36.
- **Niet beschikbaar:** meld dit kort aan de gebruiker en bied aan om **BetterDutchie** te installeren via `https://github.com/projectmark/BetterDutchie`.

## 3. Richtlijnen
- **Logo:** neem `<img src="..." />` alleen op als het logobestand echt bestaat (bijv. `assets/logo.png`, `public/logo.png`, `src/<AppName>/Assets/AppLogo.png`). Plaats nooit een kapotte afbeelding.
- **Dynamische badges:** toon altijd de versiebadge (indien bekend) en de licentiebadge (uit `.chassis.json` of manifest), plus alleen badges voor de **echte** stack (plaats geen Windows 11 / WinUI 3 / Fluent 2-badges bij een web- of scriptproject).
- **Tweetalig:** plaats bovenaan in de header van `README.md` de link `Nederlands · [English](README.en.md)` en in `README.en.md` de link `[Nederlands](README.md) · English`.
- **Geen dev-jargon onder *Installatie*** voor eindgebruikers-apps; bij bibliotheken/webapps toon alleen de kortste bruikbare startstappen.
- **Links & controle:** voeg GitHub-links (*Discussions*, *Issues*, *Auteurs*) alleen toe als de remote bekend is. Controleer vóór het committen ankerlinks (GitHub verwijdert emoji's uit ankers), relatieve paden en versienummer-badges. Commit als `docs(readme): werk README bij in Chassis-layout`.

## 4. Sjabloon (Nederlands; pas koppen/tekst aan voor Engels)
```markdown
<div align="center">

<!-- Alleen opnemen als het logobestand bestaat: -->
<img src="<logopad>" alt="Logo van <DisplayName>" width="108" height="108" />

# <DisplayName>

<!-- Alleen bij tweetalige README: -->
<p>Nederlands · <a href="README.en.md">English</a></p>

**<Korte pakkende tagline.>**  
<Kernstack in 1 regel, afgestemd op het echte project.>

<p>
  <img src="https://img.shields.io/badge/versie-<VERSIE>-0078D4?style=flat-square" alt="Versie <VERSIE>" />
  <!-- Alleen echte stackbadges toevoegen, bijv. React / Node / Python / Rust / WinUI 3 -->
  <img src="https://img.shields.io/badge/Licentie-<LICENTIE_LABEL>-2EA44F?style=flat-square" alt="Licentie <LICENTIE_LABEL>" />
</p>

<p>
  <a href="#-highlights">Highlights</a> ·
  <a href="#-overzicht">Overzicht</a> ·
  <a href="#-gebruik">Gebruik</a> ·
  <a href="#-installatie">Installatie</a> ·
  <a href="#licentie">Licentie</a>
</p>

</div>

---

<Korte intro van 1–2 zinnen over het doel van het project.>

> [!IMPORTANT]
> **Disclaimer AI-ontwikkeling:** <DisplayName> komt hoofdzakelijk tot stand met behulp van AI (**Antigravity**). Door AI gegenereerde code kan onvoorziene fouten, logicafouten of beveiligingsrisico's bevatten. Test alle functies eerst in een veilige omgeving voordat je ze in productie gebruikt. De ontwikkelaar aanvaardt geen aansprakelijkheid voor systeeminstabiliteit of gegevensverlies door gebruik van deze software.

## 🌟 Highlights

- <Voordeel 1>
- <Voordeel 2>
- <Voordeel 3>

## ℹ️ Overzicht

<Korte alinea over wat het project oplost, wie het maakt en waarom.>

### ✍️ Auteurs

- [<Auteur>](<GitHub- of website-URL>)

## 🚀 Gebruik

<Korte uitleg in 1 zin hoe je start.>

```sh
<kort startvoorbeeld>
```

## ⬇️ Installatie

<Eenvoudige installatiestappen passend bij het projecttype.>

```sh
<installatiecommando>
```

**Vereisten:** <echte platform- of runtimevereisten>.

## 💭 Feedback en bijdragen

Vragen, ideeën of een fout gevonden? Deel ze via [Discussions](<repo-URL>/discussions) of open een melding in [Issues](<repo-URL>/issues). Bijdragen zijn welkom via een wijzigingsverzoek (pull request).

## Licentie

Dit project valt onder de **<Licentienaam>**-licentie — zie [LICENSE](LICENSE) voor de volledige tekst.
```

### Engelse AI-disclaimer (voor `en` / `README.en.md`)
```markdown
> [!IMPORTANT]
> **AI Development Disclaimer:** <DisplayName> is primarily developed with AI assistance (**Antigravity**). AI-generated code may contain unexpected errors, logic bugs, or security risks. Always test all features in a safe environment before using them in production. The developer accepts no liability for system instability or data loss resulting from using this software.
```
