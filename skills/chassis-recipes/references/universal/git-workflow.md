# Recipe: Git-workflow & automatisch committen

Initialiseert Git met een passende `.gitignore` en legt vast dat de agent wijzigingen na elke afgeronde prompt lokaal commit zonder automatisch te pushen.

## Stappen

1. **Controleer Git-status in de projectroot:**
   - Bestaat `.git/` nog niet? Draai dan `git init -b main`.
   - Maak (indien afwezig of onvolledig) een stack-passende `.gitignore`:
     - **Algemeen:** `.env`, `.env.*`, `!.env.example`, `*.pem`, `*.key`, `.DS_Store`, `Thumbs.db`.
     - **Node / Web:** `node_modules/`, `dist/`, `build/`, `.next/`, `.nuxt/`, `.vite/`, `coverage/`.
     - **Python:** `__pycache__/`, `*.py[cod]`, `.venv/`, `venv/`, `dist/`, `*.egg-info/`.
     - **Rust:** `target/`.
     - **.NET / WinUI 3:** `bin/`, `obj/`, `publish/`, `.vs/`.

2. **Registreer in `.chassis.json`:**
   - Voeg `"git-workflow"` toe aan `"recipes"` in `.chassis.json`.

3. **Voeg de Git-regel toe aan project-`AGENTS.md` onder `## Actieve Chassis-regels`:**
   ```markdown
   - **Git-workflow (auto-commit):** commit na elke afgeronde prompt met bestandswijzigingen direct alle relevante wijzigingen lokaal met een Conventional Commit (`feat:`, `fix:`, `docs:`, `chore:`, `refactor:`). Commit nooit geheimen (`.env`, API-sleutels, certificaten) of build-mappen (`node_modules/`, `dist/`, `.next/`, `bin/`, `obj/`). Push **nooit** automatisch naar `origin`, tenzij de gebruiker daar expliciet om vraagt.
   ```

4. **Eerste commit (alleen bij nieuwe Git-repo of openstaande wijzigingen):**
   - Stage relevante bestanden en commit:
     - Nieuwe repo: `chore(init): initialiseer project en Git-workflow`.
     - Bestaande repo: `chore(git): activeer Chassis Git-workflow`.
