# Recipe: README-structuur & AI-disclaimer

Legt de Chassis README-indeling (inclusief taalkeuze, dynamische badges, optioneel logo en verplichte AI-disclaimer) vast en werkt `README.md` direct bij.

## Stappen

1. **Registreer in `.chassis.json`:**
   - Voeg `"readme-structure"` toe aan `"recipes"` in `.chassis.json`.

2. **Voeg de README-regel toe aan project-`AGENTS.md` onder `## Actieve Chassis-regels`:**
   ```markdown
   - **README-structuur:** houd `README.md` (en eventuele vertaling) bij via `/chassis-update-readme` in de Chassis-indeling met gecentreerde kop, dynamische badges en de verplichte `> [!IMPORTANT]` AI-disclaimer. Gebruik voor Nederlandse teksten altijd de BetterDutchie-skill `dutch-style-guide` als die beschikbaar is.
   ```

3. **Voer direct `/chassis-update-readme` uit:**
   - Lees en volg volledig `<plugin-root>\skills\chassis-update-readme\SKILL.md` (taalkeuze NL / EN / beide, BetterDutchie-check, logo alleen indien aanwezig, stack-passende badges en verplichte AI-disclaimer).

4. **Valideer & commit:**
   - Draai `scripts\validate-chassis.ps1` en commit als `docs(readme): activeer Chassis README-structuur`.
