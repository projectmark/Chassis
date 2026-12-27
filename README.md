<div align="center">

<img src="assets/logo.png" alt="Chassis logo" width="108" height="108" />

# Chassis

**De strakke, anti-bloat Windows 11 app-blauwdruk & Antigravity-plugin.**  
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

**Chassis** helpt je om razendsnel lichte, verzorgde native Windows 11-desktopapps op te zetten zonder zware frameworks of overbodige boilerplate.

> [!IMPORTANT]
> **AI-ontwikkeling Disclaimer:** Zowel **Chassis** als de apps die hiermee worden gebouwd, worden hoofdzakelijk ontwikkeld met behulp van AI (**Antigravity**). AI-gegenereerde code kan onvoorziene fouten, logische bugs of beveiligingsrisico's bevatten. Test alle functionaliteit altijd eerst zorgvuldig in een veilige omgeving voordat je deze in productie gebruikt. De ontwikkelaar aanvaardt geen aansprakelijkheid voor eventuele systeeminstabiliteit of gegevensverlies door het gebruik van deze software.

## 🌟 Highlights

- **2-laags compacte Mica Alt-shell** — Custom TitleBar met app-icoon, versie-/statusbadge, `?`-knop (`F1`), navigatie-pills en direct synchrone Licht/Donker/Systeem-schakeling zonder flitsen.
- **Kennisbank, Changelog & Instellingen uit de doos** — Doorzoekbare artikelen, verticale release-tijdlijn in eindgebruikers-Nederlands en basisinstellingen inclusief vensterpositie/-grootte.
- **Zeven gerichte slash commands** — Volledige workflows van scaffolding tot Kennisbank, SemVer-changelog, README, Instellingen-audit en optionele Windows 11-recepten.
- **AV-veilig & Store-ready** — Standaard unpackaged `.exe` zonder single-file packers of obfuscatie, met volledige PE-metadata en klaar voor latere **MSIX / Microsoft Store**-distributie.
- **Token-efficiënte samenwerking** — Scoped Antigravity-regels (alleen actief in Chassis/WinUI 3-projecten) en een compacte `AGENTS.md`-overdracht per app.

## ℹ️ Overzicht

Wie een nette native Windows 11-app wil bouwen, verliest vaak veel tijd aan projectopzet, thema-synchronisatie, titelbalk-layout en releasebeheer. **Chassis** bundelt één vaste, compileerbare WinUI 3 starter-template (`templates/winui3-app/`), scoped Antigravity-regels (`rules/AGENTS.md`), zeven skills (`skills/`) en PowerShell-scripts (`scripts/`) zodat elk nieuw project direct klopt.

| Command | Doel |
| :--- | :--- |
| **`/chassis-new-app`** | Zet een nieuw Windows 11-project op inclusief Git-repo, GPLv3-licentie en initiële commit. |
| **`/chassis-update-project`** | Volledige release-update: SemVer-bump, `changelog.json`, `faq.json`, `AGENTS.md` en validatie. |
| **`/chassis-update-kb`** | Analyseert aanwezige app-functies en werkt `faq.json` bij in leesbaar, doorzoekbaar Nederlands. |
| **`/chassis-update-changelog`** | Werkt `changelog.json` bij en vraagt vooraf of de SemVer-versie automatisch mee gebumpt moet worden. |
| **`/chassis-update-readme`** | Schrijft of werkt `README.md` bij in de hybride Chassis-layout met header en AI-disclaimer. |
| **`/chassis-review-settings`** | Loopt `SettingsPage.xaml` na op categorieën, 4 px-grid uitlijning, toegankelijkheid en Fluent 2. |
| **`/chassis-recipes`** | Keuzemenu voor optionele bouwblokken (tray-icoon, opstarten met Windows, MSIX/Store, AV-veilig publiceren). |

### ✍️ Auteurs

- [Mark Tapking](https://github.com/projectmark)

## 🚀 Gebruik

Vraag in Antigravity om een nieuwe app met `/chassis-new-app` (of in gewone taal):

> *"Maak een nieuwe Windows 11 app genaamd MijnApp met Chassis"*

Of start het scaffolder-script direct vanuit PowerShell:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\new-chassis-app.ps1 -AppName MijnApp -DisplayName "Mijn App" -TargetDir "C:\Pad\Naar\MijnApp"
```

## ⬇️ Installatie

Voer vanuit de Chassis-map het installatiescript uit om de plugin in Antigravity te installeren of bij te werken:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\install-plugin.ps1
```

Heropen eventueel de Antigravity Plugins-weergave als de nieuwe of bijgewerkte plugin nog niet direct zichtbaar is.

**Systeemvereisten:** Windows 11 (x64), Antigravity en de .NET 10 SDK (voor het bouwen van WinUI 3-apps).

## 💭 Feedback en bijdragen

Vragen, ideeën of een bug gevonden? Deel ze via [Discussions](https://github.com/projectmark/Chassis-Antigravity/discussions) of open een ticket in [Issues](https://github.com/projectmark/Chassis-Antigravity/issues). Bijdragen zijn welkom via een pull request.

## Licentie

Dit project valt onder de **GNU GPLv3**-licentie — zie [LICENSE](LICENSE) voor de volledige tekst.
