<div align="center">

<img src="assets/logo.png" alt="Chassis logo" width="108" height="108" />

# Chassis

<p><a href="README.md">Nederlands</a> · English</p>

**The Windows 11 app blueprint and universal project recipes for Antigravity.**  
Native **WinUI 3** on **.NET 10 LTS** (Fluent 2 with Mica Alt) plus reusable building blocks for any web, site, or script project.

<p>
  <img src="https://img.shields.io/badge/version-0.4.1-0078D4?style=flat-square" alt="Version 0.4.1" />
  <img src="https://img.shields.io/badge/Windows-11-0078D4?style=flat-square&logo=windows11&logoColor=white" alt="Windows 11" />
  <img src="https://img.shields.io/badge/WinUI_3-.NET_10_LTS-512BD4?style=flat-square&logo=dotnet&logoColor=white" alt="WinUI 3 .NET 10 LTS" />
  <img src="https://img.shields.io/badge/Recipes-Universal-00B7C3?style=flat-square" alt="Universal recipes" />
  <img src="https://img.shields.io/badge/License-GPLv3-2EA44F?style=flat-square" alt="License GPLv3" />
</p>

<p>
  <a href="#-highlights">Highlights</a> ·
  <a href="#-overview">Overview</a> ·
  <a href="#-usage">Usage</a> ·
  <a href="#-installation">Installation</a> ·
  <a href="#license">License</a>
</p>

</div>

---

**Chassis** helps you scaffold and maintain lightweight Windows 11 desktop apps as well as well-structured web and script projects.

> [!IMPORTANT]
> **AI Development Disclaimer:** **Chassis** and the apps built with it are primarily developed with AI assistance (**Antigravity**). AI-generated code may contain unexpected errors, logic bugs, or security risks. Always test all features in a safe environment before using them in production. The developer accepts no liability for system instability or data loss resulting from using this software.

## 🌟 Highlights

- **Windows 11 and universal projects** — Use `/chassis-new-app` to scaffold a full WinUI 3 starter app (Mica Alt, Knowledge Base, Changelog, and Settings) or a lightweight setup for web, site, and script projects without leaking WinUI 3 rules.
- **Five universal project recipes** — Add standalone building blocks to any project with `/chassis-recipes`: semantic versioning (`SemVer`), local Git commits, license management (`Set-License`), a GitHub feedback button, and the standard README structure.
- **Smart READMEs in Dutch, English, or both** — `/chassis-update-readme` matches badges and logos to your actual stack and keeps the mandatory AI disclaimer. For Dutch, it automatically applies **[BetterDutchie](https://github.com/projectmark/BetterDutchie)** when installed.
- **Antivirus-safe and Store-ready** — WinUI 3 apps build as unpackaged `.exe` binaries without single-file bundling or obfuscation, with full PE metadata and a clean path to **MSIX and the Microsoft Store**.
- **Low token footprint** — Scoped Antigravity rules and a compact handoff file (`AGENTS.md`) containing only the active project rules.

## ℹ️ Overview

Building a new app or website often means repeating the same boilerplate: versioning, changelog, license, Git workflow, feedback links, and a clean README. **Chassis** bundles one fixed WinUI 3 starter template (`templates/winui3-app/`), scoped Antigravity rules (`rules/AGENTS.md`), eight commands (`skills/`), and PowerShell scripts (`scripts/`).

| Command | Purpose | Project type |
| :--- | :--- | :--- |
| **`/chassis-new-app`** | Scaffolds a new Windows 11 WinUI 3 app or a universal/web project with selected recipes. | All projects |
| **`/chassis-adopt`** | Audits an existing Windows 11 WinUI 3 app, cleans up legacy AI rules and build conflicts, and aligns the shell with Chassis. | WinUI 3 |
| **`/chassis-recipes`** | Shows an interactive menu of universal recipes and (for WinUI 3 only) Windows 11 recipes. | All projects |
| **`/chassis-update-readme`** | Creates or updates `README.md` (and optionally `README.en.md`) with dynamic badges and the AI disclaimer. | All projects |
| **`/chassis-update-changelog`** | Updates `Data/changelog.json` or `CHANGELOG.md` with automatic SemVer detection and a version bump prompt. | All projects |
| **`/chassis-update-project`** | Runs a full release: version bump, changelog, README badge, `AGENTS.md` (plus `faq.json` for WinUI 3), and validation. | All projects |
| **`/chassis-update-kb`** | Analyzes app features and updates `faq.json` in readable, searchable Dutch. | WinUI 3 |
| **`/chassis-check-fluent`** | Audits the full WinUI 3 front-end against Fluent 2 Design (`fluent2.microsoft.design`), the 4 px grid, accessibility, and the Chassis shell. | WinUI 3 |

### Available recipes (`/chassis-recipes`)

- **Universal:** `SemVer & Changelog`, `Git workflow & auto-commit`, `Set License`, `GitHub Feedback button`, and `README structure & AI disclaimer`.
- **Windows 11 / WinUI 3:** `System tray icon`, `Start with Windows`, `MSIX / Microsoft Store upgrade`, and `AV-safe release`.

### ✍️ Authors

- [Mark Tapking](https://github.com/projectmark)

## 🚀 Usage

In Antigravity, start with `/chassis-new-app` for a new project, `/chassis-adopt` to migrate an existing WinUI 3 app, or `/chassis-recipes` to add building blocks to an existing project:

> *"Add SemVer, Git workflow, and README structure to this web app using /chassis-recipes."*

Or scaffold a new Windows 11 WinUI 3 app directly with PowerShell:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\new-chassis-app.ps1 -AppName MyApp -DisplayName "My App" -TargetDir "C:\Path\To\MyApp"
```

## ⬇️ Installation

Run the installation script from the Chassis directory to install or update the plugin in Antigravity:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\install-plugin.ps1
```

If the plugin does not appear immediately, reopen the Plugins view in Antigravity.

**Recommended for Dutch copy:** also install [BetterDutchie](https://github.com/projectmark/BetterDutchie) so Chassis can automatically apply the 37 Dutch style guide rules.

**System requirements:** Windows 11 (x64) and Antigravity. Compiling WinUI 3 apps requires the .NET 10 SDK.

## 💭 Feedback & contributing

Questions, ideas, or found a bug? Share them in [Discussions](https://github.com/projectmark/Chassis-Antigravity/discussions) or open an [Issue](https://github.com/projectmark/Chassis-Antigravity/issues). Contributions are welcome via pull request.

## License

This project is licensed under the **GNU GPLv3** license — see [LICENSE](LICENSE) for the full text.
