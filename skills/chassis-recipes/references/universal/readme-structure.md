# Recipe: README-structuur & AI-disclaimer

Legt de Chassis README-indeling vast en werkt `README.md` direct bij.

## Stappen
1. **Registreer:** voeg `"readme-structure"` toe aan `"recipes"` in `.chassis.json`.
2. **Voeg toe aan project-`AGENTS.md` onder `## Actieve Chassis-regels`:**
   ```markdown
   - **README-structuur:** houd `README.md` (en evt. vertaling) bij via `/chassis-update-readme` met gecentreerde kop, dynamische badges en verplichte `> [!IMPORTANT]` AI-disclaimer. Gebruik voor NL de BetterDutchie-skill `dutch-style-guide` indien beschikbaar.
   ```
3. **Uitvoeren:** volg `<plugin-root>\skills\chassis-update-readme\SKILL.md`.
4. **Valideer & commit:** draai `scripts\validate-chassis.ps1` en commit als `docs(readme): activeer Chassis README-structuur`.
