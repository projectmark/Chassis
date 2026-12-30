# Recipe: SemVer & Changelog

Voegt semantische versienummering (`MAJOR.MINOR.PATCH`) en een eindgebruikers-changelog toe.

## Stappen
1. **Versiebestand (volgorde):** `Directory.Build.props` (`VersionPrefix`/`VersionSuffix`), `package.json`, `pyproject.toml`, `Cargo.toml`, of maak `VERSION` (`0.1.0`) in de root.
2. **Changelog:**
   - **WinUI 3:** behoud `src/<AppName>/Data/changelog.json`.
   - **Universeel:** maak `CHANGELOG.md` in eindgebruikerstaal (NL: `Toegevoegd`/`Gewijzigd`/`Opgelost` met `dutch-style-guide`, of EN: `Added`/`Changed`/`Fixed`; datum `dd-MM-yyyy`):
     ```markdown
     # Changelog

     ## [v0.1.0] — dd-MM-yyyy

     ### Toegevoegd
     - Initiële versie van het project.
     ```
3. **Registreer:** synchroniseer `"version"` en voeg `"semver"` toe aan `"recipes"` in `.chassis.json`.
4. **Voeg toe aan project-`AGENTS.md` onder `## Actieve Chassis-regels`:**
   ```markdown
   - **SemVer & Changelog:** houd `MAJOR.MINOR.PATCH` synchroon in `<versiebestand>`, `.chassis.json`, `<changelog-bestand>`, `AGENTS.md` en de `README.md`-badge. Gebruik `/chassis-update-changelog` voor updates en bumps (`patch`/`minor`/`major`).
   ```
5. **Valideer & commit:** draai `scripts\validate-chassis.ps1` en commit als `chore(semver): activeer SemVer en changelog`.
