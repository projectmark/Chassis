# Recipe: Licentie instellen (Set-License)

Stelt een gekozen licentie in met `LICENSE`, metadata-sync en optionele SPDX-headers.

## Stappen
1. **Kies licentie via `ask_question`** (tenzij genoemd): `GNU GPLv3` (`GPL-3.0-or-later`), `MIT`, `Apache 2.0` (`Apache-2.0`), `CC BY-SA 4.0` (`CC-BY-SA-4.0`), `CC BY-NC-SA 4.0` (`CC-BY-NC-SA-4.0`) of `Proprietary` (`LicenseRef-Proprietary`).
2. **Auteur & jaar:** lees auteur uit `AGENTS.md`, `package.json` of `git config user.name` (vraag na indien onbekend); gebruik jaar `yyyy`.
3. **Schrijf `LICENSE`:** GPLv3 = kopieer `<plugin-root>\LICENSE`. MIT/Apache/CC = volledige officiële tekst met `<jaar>`/`<auteur>`. Proprietary = `Copyright (c) <jaar> <auteur>. Alle rechten voorbehouden.` + verbod op kopiëren/verspreiden/wijzigen zonder toestemming.
4. **Synchroniseer:**
   - `.chassis.json`: `"license"` (SPDX-ID) + `"set-license"` in `"recipes"`.
   - Manifest (indien aanwezig): `package.json`, `pyproject.toml`, `Cargo.toml` of `Directory.Build.props` (WinUI 3: werk ook `LicenseName` in `App.xaml.cs` bij).
   - `README.md` (indien aanwezig): badge + `## Licentie`.
   - `AGENTS.md` onder `## Actieve Chassis-regels`:
     ```markdown
     - **Licentie & SPDX:** valt onder `<SPDX-ID>` (`LICENSE`). Zet bovenaan **nieuwe** bronbestanden `// Copyright (c) <jaar> <auteur> — <SPDX-ID>` (of `#` in Python e.d.).
     ```
5. **Bestaande bestanden:** vraag via `ask_question`: **(Recommended) Alleen nieuwe bestanden** vs. **Ook bestaande bronbestanden voorzien**.
6. **Valideer & commit:** draai `scripts\validate-chassis.ps1` en commit als `chore(license): stel licentie in op <SPDX-ID>`.
