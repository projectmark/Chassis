# Recipe: Git-workflow & automatisch committen

Initialiseert Git met stack-passende `.gitignore` en legt lokale auto-commits (zonder push) vast.

## Stappen
1. **Git & `.gitignore`:** geen `.git/`? Draai `git init -b main`. Zorg dat `.gitignore` de stack dekt:
   - Algemeen: `.env`, `.env.*`, `!.env.example`, `*.pem`, `*.key`, `.DS_Store`, `Thumbs.db`.
   - Node/Web: `node_modules/`, `dist/`, `build/`, `.next/`, `.nuxt/`, `.vite/`, `coverage/`.
   - Python: `__pycache__/`, `*.py[cod]`, `.venv/`, `venv/`, `dist/`, `*.egg-info/`.
   - Rust: `target/`. `.NET/WinUI 3`: `bin/`, `obj/`, `publish/`, `.vs/`.
2. **Registreer:** voeg `"git-workflow"` toe aan `"recipes"` in `.chassis.json`.
3. **Voeg toe aan project-`AGENTS.md` onder `## Actieve Chassis-regels`:**
   ```markdown
   - **Git-workflow (auto-commit):** commit na elke afgeronde prompt met wijzigingen lokaal met een Conventional Commit (`feat:`, `fix:`, `docs:`, `chore:`, `refactor:`). Commit nooit geheimen (`.env`, keys, certs) of build-mappen. Push **nooit** automatisch naar `origin`.
   ```
4. **Commit:** nieuwe repo `chore(init): initialiseer project en Git-workflow`; bestaande repo `chore(git): activeer Chassis Git-workflow`.
