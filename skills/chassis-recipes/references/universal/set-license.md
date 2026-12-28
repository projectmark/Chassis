# Recipe: Licentie instellen (Set-License)

Stelt een gekozen licentie in met volledig `LICENSE`-bestand, gesynchroniseerde projectmetadata en optionele SPDX-headers voor nieuwe code.

## Stappen

1. **Vraag altijd welke licentie geldt** via `ask_question` (tenzij de gebruiker al een licentie noemde):
   - **GNU GPLv3** (`GPL-3.0-or-later`)
   - **MIT** (`MIT`)
   - **Apache 2.0** (`Apache-2.0`)
   - **CC BY-SA 4.0** (`CC-BY-SA-4.0`)
   - **CC BY-NC-SA 4.0** (`CC-BY-NC-SA-4.0`)
   - **Alle rechten voorbehouden / Proprietary** (`LicenseRef-Proprietary`)

2. **Bepaal auteur en jaar:**
   - Lees auteur uit `AGENTS.md`, `package.json` of `git config user.name`; vraag kort na als dit onbekend is.
   - Gebruik het actuele jaar (`yyyy`).

3. **Schrijf `LICENSE` in de projectroot:**
   - **GNU GPLv3:** kopieer `<plugin-root>\LICENSE`.
   - **MIT / Apache 2.0 / CC BY-SA 4.0 / CC BY-NC-SA 4.0:** schrijf de volledige, onverkorte officiële licentietekst met `<jaar>` en `<auteur>`.
   - **Proprietary:** schrijf een duidelijke copyrightverklaring (*Copyright (c) `<jaar>` `<auteur>`. Alle rechten voorbehouden. Zonder schriftelijke toestemming mag deze software niet worden gekopieerd, verspreid of gewijzigd.*).

4. **Synchroniseer projectmetadata:**
   - `.chassis.json`: werk `"license"` bij met de gekozen SPDX-ID en voeg `"set-license"` toe aan `"recipes"`.
   - Stack-manifest (indien aanwezig):
     - `package.json` (`"license"`)
     - `pyproject.toml` (`license = { text = "..." }`)
     - `Cargo.toml` (`license = "..."`)
     - `Directory.Build.props` (copyright/licentiemetadata)
   - `README.md` (indien aanwezig): werk de licentiebadge en de sectie `## Licentie` bij.
   - `AGENTS.md`: werk de licentieregel bij en voeg onder `## Actieve Chassis-regels` toe:
     ```markdown
     - **Licentie & SPDX:** dit project valt onder `<SPDX-ID>` (`LICENSE`). Voorzie **nieuwe** bronbestanden bovenaan van de commentaarregel `// Copyright (c) <jaar> <auteur> — <SPDX-ID>` (of het commentaarformaat van de taal, bijv. `#` in Python).
     ```

5. **Bestaande bronbestanden (optioneel):**
   - Vraag kort via `ask_question` of bestaande bronbestanden ook een SPDX-header moeten krijgen (*Alleen nieuwe bestanden (Aanbevolen)* vs. *Ook bestaande bronbestanden voorzien*).

6. **Valideer & commit:**
   - Draai `scripts\validate-chassis.ps1` en commit als `chore(license): stel licentie in op <SPDX-ID>`.
