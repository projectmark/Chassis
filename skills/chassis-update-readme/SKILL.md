---
name: chassis-update-readme
description: Create or rewrite README.md in the hybrid Chassis layout (centered header, AI disclaimer, Highlights, Overview, Usage, Installation, Feedback, GPLv3).
---

# Chassis — README bijwerken (`/chassis-update-readme`)

`<plugin-root>` is twee mappen boven dit `SKILL.md`-bestand.

## 1. Verzamel metadata (token-efficiënt)
- Lees `AGENTS.md`, bestaande `README.md` en projectmetadata:
  - Chassis-app: `.chassis.json`, `Directory.Build.props`, `Data/changelog.json`, `Data/faq.json`.
  - Plugin/tooling: `plugin.json` en `git remote get-url origin`.
- Bepaal het juiste logopad (`assets/logo.png` of `src/<AppName>/Assets/AppLogo.png`). Verzin geen URL's, versies of auteurs; vraag alleen kort door als iets essentieels ontbreekt.

## 2. Richtlijnen
- Helder, beknopt Nederlands voor eindgebruikers (geen jargon of dev-/build-instructies onder *Installatie*).
- Behoud altijd de gecentreerde header en de `> [!IMPORTANT]` **AI-ontwikkeling Disclaimer**.
- Gebruik alleen GitHub-links (*Discussions*, *Issues*, *Auteurs*) als de remote bekend is; verwijs naar `CONTRIBUTING.md` alleen als die bestaat.
- Controleer vóór het committen alle ankerlinks (GitHub stript emoji's uit ankers), relatieve paden en versienummer-badges. Commit als `docs(readme): werk README bij in hybride Chassis-layout`.

## 3. Sjabloon
```markdown
<div align="center">

<img src="<logopad>" alt="<DisplayName> logo" width="108" height="108" />

# <DisplayName>

**<Korte pakkende tagline.>**  
<Kernstack, bijv. Native **WinUI 3** op **.NET 10 LTS**, strikt volgens **Fluent Design 2**.>

<p>
  <img src="https://img.shields.io/badge/versie-<VERSIE>-0078D4?style=flat-square" alt="Versie <VERSIE>" />
  <img src="https://img.shields.io/badge/Windows-11-0078D4?style=flat-square&logo=windows11&logoColor=white" alt="Windows 11" />
  <img src="https://img.shields.io/badge/WinUI_3-.NET_10_LTS-512BD4?style=flat-square&logo=dotnet&logoColor=white" alt="WinUI 3 .NET 10 LTS" />
  <img src="https://img.shields.io/badge/Design-Fluent_2-00B7C3?style=flat-square" alt="Fluent Design 2" />
  <img src="https://img.shields.io/badge/Licentie-GPLv3-2EA44F?style=flat-square" alt="Licentie GPLv3" />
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
> **AI-ontwikkeling Disclaimer:** <DisplayName> wordt hoofdzakelijk ontwikkeld met behulp van AI (**Antigravity**). AI-gegenereerde code kan onvoorziene fouten, logische bugs of beveiligingsrisico's bevatten. Test alle functionaliteit altijd eerst zorgvuldig in een veilige omgeving voordat je deze in productie gebruikt. De ontwikkelaar aanvaardt geen aansprakelijkheid voor eventuele systeeminstabiliteit of gegevensverlies door het gebruik van deze software.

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

```powershell
<korte één-liner of startvoorbeeld>
```

## ⬇️ Installatie

<Eenvoudige installatiestappen voor eindgebruikers — geen build-instructies.>

```powershell
<installatiecommando>
```

**Systeemvereisten:** Windows 11 (x64) <en evt. minimale vereisten>.

## 💭 Feedback en bijdragen

Vragen, ideeën of een bug? Deel ze via [Discussions](<repo-URL>/discussions) of open een ticket in [Issues](<repo-URL>/issues). Bijdragen zijn welkom via een pull request.

## Licentie

Dit project valt onder de **GNU GPLv3**-licentie — zie [LICENSE](LICENSE) voor de volledige tekst.
```
