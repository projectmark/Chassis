---
name: chassis-update-readme
description: >-
  Use this skill when the user invokes /chassis-update-readme or wants to create
  or rewrite a project's README.md in the hybrid Chassis layout: centered header
  with logo/badges/anchor links, intro + mandatory AI development disclaimer,
  Highlights, Overview + Authors, Usage, Installation, Feedback & Contributing,
  and GPLv3 License.
---

# Chassis — README bijwerken (`/chassis-update-readme`)

`<plugin-root>` is twee mappen boven dit `SKILL.md`-bestand.

## 1. Verzamel projectgegevens (token-efficiënt)
- Lees eerst `AGENTS.md`, de huidige `README.md` (als die bestaat) en projectmetadata:
  - Chassis-app: `.chassis.json`, `Directory.Build.props`, `Data/changelog.json` (huidige release) en `Data/faq.json` (hoofdfuncties/sneltoetsen).
  - Plugin/tooling-repo: `plugin.json` en `git remote get-url origin` (voor GitHub-links naar Issues, Discussions en auteur).
- Bepaal het juiste logopad (bijv. `assets/logo.png` of `src/<AppName>/Assets/AppLogo.png`).
- Verzin geen versienummers, links, repo-URL's of auteursgegevens die niet in het project staan. Vraag alleen kort door als de repo-URL of licentie echt ontbreekt.

## 2. Schrijf `README.md` in de hybride Chassis-layout
Hanteer de volgende opbouw in helder, beknopt en natuurlijk Nederlands (geen jargon of code-uitleg voor eindgebruikers):

1. **Gecentreerde header** (zoals de standaard Chassis-README):
   - Logo (`108×108`, `<img src="..." alt="..." width="108" height="108" />`)
   - `# <DisplayName>`
   - Korte tagline (1–2 zinnen met vetgedrukte kernwoorden)
   - `flat-square` Shields.io-badges (versie, Windows 11, WinUI 3 / .NET 10 LTS, Fluent 2, GPLv3 — pas aan als het project een andere stack heeft)
   - Compacte ankerlinks (`Highlights · Overzicht · Gebruik · Installatie · Licentie`)
2. **Korte intro-alinea** — 1–2 zinnen over wat het project doet.
3. **Verplichte AI-disclaimer (`> [!IMPORTANT]`)** — behoud altijd de disclosure over AI-ontwikkeling (**Antigravity**): mogelijke fouten/bugs/beveiligingsrisico's, eerst testen in een veilige omgeving vóór productiegebruik, en geen aansprakelijkheid voor systeeminstabiliteit of gegevensverlies.
4. **Hybride secties:**
   - **`## 🌟 Highlights`** — 3–6 korte bullets met de belangrijkste voordelen voor de eindgebruiker.
   - **`## ℹ️ Overzicht`** — korte alinea over wat het project is, waarom het gemaakt is en voor wie.
     - **`### ✍️ Auteurs`** — maker(s) met link naar GitHub-profiel of website.
   - **`## 🚀 Gebruik`** — beknopt praktijkvoorbeeld (bij voorkeur één-liners of korte start-/gebruiksstappen zonder diepe API-details).
   - **`## ⬇️ Installatie`** — eenvoudige installatiestappen voor eindgebruikers + minimale systeemvereisten (bijv. Windows 11, x64). Zet hier **geen** uitgebreide ontwikkel- of build-instructies.
   - **`## 💭 Feedback en bijdragen`** — links naar GitHub **Discussions** en **Issues** (alleen als de remote bekend is) voor vragen, bugs en ideeën, plus uitnodiging om bij te dragen (verwijs naar `CONTRIBUTING.md` of `DEVELOPMENT.md` als die bestaan).
   - **`## Licentie`** — korte verwijzing naar `[LICENSE](LICENSE)` (**GNU GPLv3**).

## 3. Controleer & commit
- Controleer dat alle interne ankerlinks en relatieve bestandspaden (logo, `LICENSE`, evt. `CONTRIBUTING.md`) kloppen en dat het versienummer in de badge overeenkomt met `.chassis.json` / `plugin.json`.
- Maak een gerichte Conventional Commit (bijv. `docs(readme): werk README bij in hybride Chassis-layout`).

## Sjabloon

```markdown
<div align="center">

<img src="<logopad>" alt="<DisplayName> logo" width="108" height="108" />

# <DisplayName>

**<Korte pakkende tagline.>**  
<Optionele tweede regel met kernstack, bijv. Native **WinUI 3** op **.NET 10 LTS**, strikt volgens **Fluent Design 2**.>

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

<Korte intro van 1–2 zinnen over het doel en gebruik van het project.>

> [!IMPORTANT]
> **AI-ontwikkeling Disclaimer:** <DisplayName> wordt hoofdzakelijk ontwikkeld met behulp van AI (**Antigravity**). AI-gegenereerde code kan onvoorziene fouten, logische bugs of beveiligingsrisico's bevatten. Test alle functionaliteit altijd eerst zorgvuldig in een veilige omgeving voordat je deze in productie gebruikt. De ontwikkelaar aanvaardt geen aansprakelijkheid voor eventuele systeeminstabiliteit of gegevensverlies door het gebruik van deze software.

## 🌟 Highlights

- <Belangrijkste voordeel 1>
- <Belangrijkste voordeel 2>
- <Belangrijkste voordeel 3>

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

<Eenvoudige installatiestappen voor eindgebruikers.>

```powershell
<installatiecommando>
```

**Systeemvereisten:** Windows 11 (x64) <en evt. andere minimale vereisten>.

## 💭 Feedback en bijdragen

Vragen, ideeën of een bug gevonden? Deel ze via [Discussions](<repo-URL>/discussions) of open een ticket in [Issues](<repo-URL>/issues).

Bijdragen zijn welkom — open gerust een pull request of neem eerst even contact op via Discussions.

## Licentie

Dit project valt onder de **GNU GPLv3**-licentie — zie [LICENSE](LICENSE) voor de volledige tekst.
```
