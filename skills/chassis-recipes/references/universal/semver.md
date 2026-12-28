# Recipe: SemVer & Changelog

Voegt semantische versienummering (`MAJOR.MINOR.PATCH`) en een eindgebruikers-changelog toe aan elk type project.

## Stappen

1. **Detecteer het versiebestand automatisch (op volgorde):**
   - `Directory.Build.props` (`VersionPrefix` / `VersionSuffix`) — WinUI 3 / .NET.
   - `package.json` (`"version"`) — Node / Web / JavaScript / TypeScript.
   - `pyproject.toml` (`version = "..."`) — Python.
   - `Cargo.toml` (`version = "..."`) — Rust.
   - Terugvaloptie: maak een `VERSION`-bestand in de projectroot (bijv. `0.1.0`).

2. **Bepaal en maak de changelog aan:**
   - **WinUI 3 (`projectType: "winui3"`):** behoud `src/<AppName>/Data/changelog.json`.
   - **Universeel (`projectType: "generic"`):** maak `CHANGELOG.md` in de projectroot in helder eindgebruikers-Nederlands (datum `dd-MM-yyyy`, kopjes `Toegevoegd`, `Gewijzigd`, `Opgelost`), bijv.:
     ```markdown
     # Changelog

     Alle merkbare wijzigingen in dit project staan hieronder in duidelijke taal.

     ## [v0.1.0] — dd-MM-yyyy

     ### Toegevoegd
     - Initiële versie van het project.
     ```
   - Gebruik voor Nederlandse changelogteksten de skill `dutch-style-guide` (BetterDutchie) als die beschikbaar is.

3. **Registreer in `.chassis.json`:**
   - Zorg dat `"version"` in `.chassis.json` overeenkomt met het gedetecteerde versiebestand (of `0.1.0`).
   - Voeg `"semver"` toe aan `"recipes"` in `.chassis.json`.

4. **Voeg de SemVer-regel toe aan project-`AGENTS.md` onder `## Actieve Chassis-regels`:**
   ```markdown
   - **SemVer & Changelog:** houd `MAJOR.MINOR.PATCH` synchroon in `<versiebestand>`, `.chassis.json`, `<changelog-bestand>`, `AGENTS.md` en de versiebadge in `README.md` (indien aanwezig). Gebruik `/chassis-update-changelog` voor nieuwe release-items en versiebumps (`patch`: bugfixes, `minor`: nieuwe functies, `major`: brekende wijzigingen).
   ```

5. **Valideer & commit:**
   - Controleer met `scripts\validate-chassis.ps1` en maak een commit (`chore(semver): activeer SemVer en changelog`).
