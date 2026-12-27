<div align="center">

<img src="assets/logo.png" alt="Logo van Chassis" width="108" height="108" />

# Chassis

**De compacte, lichte Windows 11-appblauwdruk en Antigravity-plugin.**  
Native **WinUI 3** op **.NET 10 LTS**, strikt volgens **Fluent Design 2** met **Mica Alt**.

<p>
  <img src="https://img.shields.io/badge/versie-0.2.0-0078D4?style=flat-square" alt="Versie 0.2.0" />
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

**Chassis** helpt je snel lichte Windows 11-desktopapps te bouwen zonder zware frameworks of overbodige standaardcode.

> [!IMPORTANT]
> **Disclaimer AI-ontwikkeling:** **Chassis** en de apps die je ermee bouwt, komen hoofdzakelijk tot stand met AI (**Antigravity**). Door AI gegenereerde code kan onvoorziene fouten, logicafouten of beveiligingsrisico's bevatten. Test alle functies eerst in een veilige omgeving voordat je ze in productie gebruikt. De ontwikkelaar aanvaardt geen aansprakelijkheid voor systeeminstabiliteit of gegevensverlies door gebruik van deze software.

## 🌟 Highlights

- **Tweelaagse, compacte Mica Alt-shell** — Aangepaste titelbalk met app-icoon, versie- en statusbadge, `?`-knop (`F1`), navigatieknoppen en directe schakeling tussen licht, donker en systeemthema zonder flitsen.
- **Kennisbank, Changelog en Instellingen standaard inbegrepen** — Doorzoekbare artikelen, een verticale versietijdlijn in helder Nederlands voor eindgebruikers en basisinstellingen inclusief vensterpositie en -grootte.
- **Zeven gerichte slashcommando's** — Volledige werkwijzen van projectopzet tot Kennisbank, changelog met semantische versienummering (SemVer), README, controle van de instellingenpagina en optionele Windows 11-recepten.
- **Veilig voor virusscanners en klaar voor de Store** — Standaard een los uitvoerbaar bestand (`.exe`) zonder verpakking in één bestand of versluiering (obfuscatie), met volledige bestandsgegevens (PE-metadata) en klaar voor latere verspreiding via **MSIX en de Microsoft Store**.
- **Zuinig tokengebruik** — Afgebakende Antigravity-regels (alleen actief in Chassis- en WinUI 3-projecten) en een compact overdrachtsbestand (`AGENTS.md`) per app.

## ℹ️ Overzicht

Wie een native Windows 11-app wil bouwen, verliest vaak tijd aan projectopzet, themasynchronisatie, titelbalkindeling en versiebeheer. **Chassis** bundelt één vast, direct te compileren startsjabloon voor WinUI 3 (`templates/winui3-app/`), afgebakende Antigravity-regels (`rules/AGENTS.md`), zeven skills (`skills/`) en PowerShell-scripts (`scripts/`). Zo start elk nieuw project meteen met een kloppende basis.

| Commando | Doel |
| :--- | :--- |
| **`/chassis-new-app`** | Zet een nieuw Windows 11-project op met Git-repository, GPLv3-licentie en eerste commit. |
| **`/chassis-update-project`** | Voert een volledige release uit: verhoogt het versienummer (SemVer), werkt `changelog.json`, `faq.json` en `AGENTS.md` bij en controleert het project. |
| **`/chassis-update-kb`** | Analyseert de app-functies en werkt `faq.json` bij in leesbaar, doorzoekbaar Nederlands. |
| **`/chassis-update-changelog`** | Werkt `changelog.json` bij en vraagt vooraf of je het versienummer (SemVer) automatisch wilt verhogen. |
| **`/chassis-update-readme`** | Schrijft of werkt `README.md` bij in de Chassis-indeling met gecentreerde kop en AI-disclaimer. |
| **`/chassis-review-settings`** | Loopt `SettingsPage.xaml` na op categorieën, uitlijning op het 4 px-raster, toegankelijkheid en Fluent 2. |
| **`/chassis-recipes`** | Toont een keuzemenu met optionele bouwblokken (systeemvakicoon, opstarten met Windows, MSIX/Store en veilig publiceren voor virusscanners). |

### ✍️ Auteurs

- [Mark Tapking](https://github.com/projectmark)

## 🚀 Gebruik

Vraag in Antigravity om een nieuwe app met `/chassis-new-app` (of in gewone taal):

> *'Maak met Chassis een nieuwe Windows 11-app met de naam MijnApp.'*

Of start het opzetscript direct in PowerShell:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\new-chassis-app.ps1 -AppName MijnApp -DisplayName "Mijn App" -TargetDir "C:\Pad\Naar\MijnApp"
```

## ⬇️ Installatie

Voer vanuit de Chassis-map het installatiescript uit om de plugin in Antigravity te installeren of bij te werken:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\install-plugin.ps1
```

Zie je de plugin niet meteen? Heropen dan de weergave Plugins in Antigravity.

**Systeemvereisten:** Windows 11 (x64), Antigravity en de .NET 10 SDK (voor het bouwen van WinUI 3-apps).

## 💭 Feedback en bijdragen

Vragen, ideeën of een fout gevonden? Deel ze via [Discussions](https://github.com/projectmark/Chassis-Antigravity/discussions) of open een melding in [Issues](https://github.com/projectmark/Chassis-Antigravity/issues). Bijdragen zijn welkom via een wijzigingsverzoek (pull request).

## Licentie

Dit project valt onder de **GNU GPLv3**-licentie — zie [LICENSE](LICENSE) voor de volledige tekst.
