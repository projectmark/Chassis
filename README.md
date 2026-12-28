<div align="center">

<img src="assets/logo.png" alt="Logo van Chassis" width="108" height="108" />

# Chassis

<p>Nederlands · <a href="README.en.md">English</a></p>

**De Windows 11-appblauwdruk en universele projectrecepten voor Antigravity.**  
Native **WinUI 3** op **.NET 10 LTS** (Fluent 2 met Mica Alt) én herbruikbare bouwblokken voor elk web-, site- of scriptproject.

<p>
  <img src="https://img.shields.io/badge/versie-0.4.1-0078D4?style=flat-square" alt="Versie 0.4.1" />
  <img src="https://img.shields.io/badge/Windows-11-0078D4?style=flat-square&logo=windows11&logoColor=white" alt="Windows 11" />
  <img src="https://img.shields.io/badge/WinUI_3-.NET_10_LTS-512BD4?style=flat-square&logo=dotnet&logoColor=white" alt="WinUI 3 .NET 10 LTS" />
  <img src="https://img.shields.io/badge/Recepten-Universeel-00B7C3?style=flat-square" alt="Universele recepten" />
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

**Chassis** helpt je snel lichte Windows 11-desktopapps én strak georganiseerde web- of scriptprojecten op te zetten en bij te houden.

> [!IMPORTANT]
> **Disclaimer AI-ontwikkeling:** **Chassis** en de apps die je ermee bouwt, komen hoofdzakelijk tot stand met AI (**Antigravity**). Door AI gegenereerde code kan onvoorziene fouten, logicafouten of beveiligingsrisico's bevatten. Test alle functies eerst in een veilige omgeving voordat je ze in productie gebruikt. De ontwikkelaar aanvaardt geen aansprakelijkheid voor systeeminstabiliteit of gegevensverlies door gebruik van deze software.

## 🌟 Highlights

- **Windows 11 én universele projecten** — Kies met `/chassis-new-app` een volledig WinUI 3-sjabloon (Mica Alt, Kennisbank, Changelog en Instellingen). Voor web-, site- en scriptprojecten zet je een lichte opzet neer zonder dat WinUI 3-regels meelekken.
- **Vijf universele projectrecepten** — Voeg via `/chassis-recipes` losse bouwblokken toe aan elk project: semantische versienummering (`SemVer`), lokale Git-commits, licentiebeheer (`Set-License`), een GitHub-feedbackknop en de vaste README-indeling.
- **Slimme README's in Nederlands, Engels of beide** — `/chassis-update-readme` past badges en logo aan de projectstack aan en behoudt de verplichte AI-disclaimer. Voor Nederlands schakelt Chassis automatisch **[BetterDutchie](https://github.com/projectmark/BetterDutchie)** in zodra die plugin aanwezig is.
- **Veilig voor virusscanners en klaar voor de Store** — WinUI 3-apps bouwen als los uitvoerbaar bestand (`.exe`) zonder verpakking in één bestand of versluiering (obfuscatie). Ze bevatten volledige bestandsgegevens (PE-metadata) en zijn klaar voor **MSIX en de Microsoft Store**.
- **Zuinig tokengebruik** — Afgebakende Antigravity-regels en een compact overdrachtsbestand (`AGENTS.md`) met actieve projectregels per map.

## ℹ️ Overzicht

Wie een nieuwe app of website bouwt, verliest vaak tijd aan herhaalde randzaken: versiebeheer, changelog, licentie, Git-werkwijze, feedbacklinks en een verzorgde README. **Chassis** bundelt één vast WinUI 3-startsjabloon (`templates/winui3-app/`), afgebakende Antigravity-regels (`rules/AGENTS.md`), acht commando's (`skills/`) en PowerShell-scripts (`scripts/`).

| Commando | Doel | Projecttype |
| :--- | :--- | :--- |
| **`/chassis-new-app`** | Zet een nieuwe Windows 11 WinUI 3-app of een universeel/webproject op met gekozen recepten. | Alle projecten |
| **`/chassis-adopt`** | Scant een bestaande Windows 11 WinUI 3-app, ruimt oude AI-regels en buildconflicten op en brengt de shell in lijn met Chassis. | WinUI 3 |
| **`/chassis-recipes`** | Toont een keuzemenu met universele recepten en (alleen bij WinUI 3) Windows 11-recepten. | Alle projecten |
| **`/chassis-update-readme`** | Schrijft of werkt `README.md` (en optioneel `README.en.md`) bij met dynamische badges en AI-disclaimer. | Alle projecten |
| **`/chassis-update-changelog`** | Werkt `Data/changelog.json` of `CHANGELOG.md` bij met automatische SemVer-detectie en keuze voor versieverhoging. | Alle projecten |
| **`/chassis-update-project`** | Voert een volledige release uit: versieverhoging, changelog, README-badge, `AGENTS.md` (en `faq.json` bij WinUI 3) en validatie. | Alle projecten |
| **`/chassis-update-kb`** | Analyseert de appfuncties en werkt `faq.json` bij in leesbaar, doorzoekbaar Nederlands. | WinUI 3 |
| **`/chassis-check-fluent`** | Controleert de volledige WinUI 3-front-end op Fluent 2 Design (`fluent2.microsoft.design`), 4 px-raster, toegankelijkheid en Chassis-shell. | WinUI 3 |

### Beschikbare recepten (`/chassis-recipes`)

- **Universeel:** `SemVer & Changelog`, `Git-workflow & automatisch committen`, `Licentie instellen (Set-License)`, `GitHub Feedback-knop` en `README-structuur & AI-disclaimer`.
- **Windows 11 / WinUI 3:** `Systeemvakicoon`, `Opstarten met Windows`, `MSIX / Microsoft Store-upgrade` en `Veilig publiceren voor virusscanners`.

### ✍️ Auteurs

- [Mark Tapking](https://github.com/projectmark)

## 🚀 Gebruik

Start in Antigravity met `/chassis-new-app` voor een nieuw project, `/chassis-adopt` om een bestaande WinUI 3-app over te zetten, of `/chassis-recipes` om bouwblokken toe te voegen aan een bestaand project:

> *'Voeg met /chassis-recipes SemVer, Git-workflow en README-structuur toe aan deze webapp.'*

Of zet direct een nieuwe Windows 11 WinUI 3-app op met PowerShell:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\new-chassis-app.ps1 -AppName MijnApp -DisplayName "Mijn App" -TargetDir "C:\Pad\Naar\MijnApp"
```

## ⬇️ Installatie

Voer vanuit de Chassis-map het installatiescript uit om de plugin in Antigravity te installeren of bij te werken:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\install-plugin.ps1
```

Zie je de plugin niet meteen? Heropen dan de weergave Plugins in Antigravity.

**Aanbevolen voor Nederlandse teksten:** installeer ook [BetterDutchie](https://github.com/projectmark/BetterDutchie) zodat Chassis de 37 Nederlandse schrijfregels automatisch kan toepassen.

**Systeemvereisten:** Windows 11 (x64) en Antigravity. Voor het compileren van WinUI 3-apps heb je de .NET 10 SDK nodig.

## 💭 Feedback en bijdragen

Vragen, ideeën of een fout gevonden? Deel ze via [Discussions](https://github.com/projectmark/Chassis-Antigravity/discussions) of open een melding in [Issues](https://github.com/projectmark/Chassis-Antigravity/issues). Bijdragen zijn welkom via een wijzigingsverzoek (pull request).

## Licentie

Dit project valt onder de **GNU GPLv3**-licentie — zie [LICENSE](LICENSE) voor de volledige tekst.
