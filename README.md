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
  <a href="#wat-zit-erin">Wat zit erin</a> ·
  <a href="#installeren-in-antigravity">Installeren</a> ·
  <a href="#nieuw-project-starten">Nieuw project</a> ·
  <a href="#licentie">Licentie</a>
</p>

</div>

---

**Chassis** helpt je om razendsnel lichte, verzorgde native Windows 11-desktopapps op te zetten zonder zware frameworks of overbodige boilerplate. De plugin bundelt een compileerbare WinUI 3 starter-template, scoped Antigravity-regels, zeven gerichte skills en handige PowerShell-scripts.

> [!IMPORTANT]
> **AI-ontwikkeling Disclaimer:** Zowel **Chassis** als de apps die hiermee worden gebouwd, worden hoofdzakelijk ontwikkeld met behulp van AI (**Antigravity**). AI-gegenereerde code kan onvoorziene fouten, logische bugs of beveiligingsrisico's bevatten. Test alle functionaliteit altijd eerst zorgvuldig in een veilige omgeving voordat je deze in productie gebruikt. De ontwikkelaar aanvaardt geen aansprakelijkheid voor eventuele systeeminstabiliteit of gegevensverlies door het gebruik van deze software.

## Wat zit erin?

| Onderdeel | Pad | Omschrijving |
| :--- | :--- | :--- |
| **Starter-template** | `templates/winui3-app/` | Compileerbare WinUI 3 (.NET 10 LTS) app met 2-laags Mica Alt shell, Kennisbank, Changelog en Instellingen. |
| **Scoped Rules** | `rules/AGENTS.md` | Geldt automatisch in Chassis/WinUI 3-projecten (`.chassis.json` of WinUI `.csproj`), zonder andere repo's te beïnvloeden. |
| **Skills** | `skills/` | Zeven gerichte workflows: `/chassis-new-app`, `/chassis-update-project`, `/chassis-update-kb`, `/chassis-update-changelog`, `/chassis-update-readme`, `/chassis-review-settings` en `/chassis-recipes`. |
| **Scripts** | `scripts/` | PowerShell-tooling voor scaffolding, projectvalidatie en plugin-synchronisatie. |

### Starter-template (`templates/winui3-app/`)
- **2-laags compacte Mica Alt topbar:** custom TitleBar met app-icoon, versie-/statusbadge, optionele live status-strip, `?`-knop (`F1`) en hoofdnavigatie met `Instellingen` (`Ctrl+,`) rechts.
- **Kennisbank & Changelog:** één scherm met wisselknop, verticale release-tijdlijn (*Toegevoegd*, *Gewijzigd*, *Opgelost*), zoekveld, categoriefilter, master-detail kaart en kopieerbare referentievelden.
- **Instellingen:** direct synchroon thema (*Systeem*, *Licht*, *Donker* — inclusief titelbalkknoppen, zonder flitsen), vensterpositie/-grootte onthouden, lokale `settings.json` en Over/Licentie-kaart.
- **AV-veilige standaard:** Unpackaged `.exe` (`WindowsPackageType=None`), zonder single-file packers of obfuscatie, met volledige PE-metadata en `app.manifest`, en klaar voor latere **MSIX / Microsoft Store**-distributie.
- **Token-efficiënte sessie-overdracht (`AGENTS.md`):** elk nieuw project krijgt een compacte `AGENTS.md` zodat een nieuwe sessie of andere computer direct zonder onnodig scannen verder kan.

### Skills (`skills/`)
- **`/chassis-new-app`** — Zet een nieuw Windows 11-project op inclusief Git-repo, GPLv3 `LICENSE`, basis-`changelog.json` / `faq.json` en initiële commit.
- **`/chassis-update-project`** — Bumpt de SemVer-versie (bijv. patch/minor), werkt de eindgebruikers-changelog (`changelog.json`) en Kennisbank (`faq.json`) bij en valideert het project.
- **`/chassis-update-kb`** — Analyseert de aanwezige app-functies en werkt de Kennisbank (`faq.json`) bij in overzichtelijk, beknopt en goed doorzoekbaar eindgebruikers-Nederlands.
- **`/chassis-update-changelog`** — Werkt `changelog.json` bij en vraagt vooraf of het SemVer-versienummer automatisch mee gebumpt moet worden (`0.0.X` patch, `0.X.0` minor of `X.0.0` major).
- **`/chassis-update-readme`** — Schrijft of werkt `README.md` bij in de hybride Chassis-layout (gecentreerde header, AI-disclaimer, Highlights, Overzicht & Auteurs, Gebruik, Installatie, Feedback en bijdragen).
- **`/chassis-review-settings`** — Loopt het Instellingenscherm (`SettingsPage.xaml`) na op categorieën, logische indeling, 4 px-grid uitlijning en strikt Fluent Design 2-gebruik.
- **`/chassis-recipes`** — Interactief keuzemenu om optionele anti-bloat bouwblokken toe te voegen (systeemvak/tray, opstarten met Windows, MSIX/Store-upgrade, AV-veilig publiceren — eenvoudig uitbreidbaar met eigen `.md`-recepten in `skills/chassis-recipes/references/`).

### PowerShell-scripts (`scripts/`)
- **`new-chassis-app.ps1`** — Scaffolder voor nieuwe apps.
- **`validate-chassis.ps1`** — Valideert `.chassis.json`, `Directory.Build.props` (SemVer-sync), `changelog.json`, `faq.json`, `LICENSE` en AV-veilige `.csproj`-instellingen.
- **`install-plugin.ps1`** — Installeert of synchroniseert deze plugin naar `%USERPROFILE%\.gemini\config\plugins\chassis`.

## Installeren in Antigravity

Voer vanuit deze repository het installatiescript uit:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\install-plugin.ps1
```

Heropen daarna eventueel de Antigravity Plugins-weergave als de nieuwe map nog niet in de UI-cache staat.

## Nieuw project starten

Vraag in Antigravity simpelweg:

> *"Maak een nieuwe Windows 11 app genaamd MijnApp met Chassis"*

Of draai het scaffolder-script direct vanuit PowerShell:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\new-chassis-app.ps1 -AppName MijnApp -DisplayName "Mijn App" -TargetDir "C:\Pad\Naar\MijnApp"
```

## Licentie

Dit project valt onder de **GNU GPLv3**-licentie — zie [LICENSE](LICENSE) voor de volledige tekst.
