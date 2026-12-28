# Recipe: GitHub Feedback-knop

Bouwt een directe feedbackknop naar GitHub Issues (met vooringevulde versie en systeeminformatie) en/of Discussions in — zonder API-sleutels of backend.

## Stappen

1. **Bepaal de GitHub-repository-URL:**
   - Draai `git remote get-url origin`.
   - Zet SSH-vorm (`git@github.com:org/repo.git`) om naar `https://github.com/org/repo` (strip `.git`).
   - Geen remote of geen GitHub-URL? Vraag de gebruiker kort om de repository-URL (`https://github.com/<org>/<repo>`).

2. **Vraag plaatsing & opties via `ask_question`:**
   - **Plaatsing (`is_multi_select: true`) — pas opties aan op projecttype:**
     - **WinUI 3:** (1) Rechtsboven in de TitleBar naast `?`, (2) in *Kennisbank & Changelog* (`KnowledgeChangelogPage`), (3) op de *Over*-kaart in *Instellingen* (`SettingsPage`).
     - **Web / non-WinUI 3:** (1) Header / navigatiebalk, (2) Footer, (3) Zwevende knop rechtsonder.
   - **Issue-sjablonen (ja/nee):** vraag of `.github/ISSUE_TEMPLATE/bug_report.yml` en `feature_request.yml` ook aangemaakt moeten worden.

3. **Maak optionele GitHub Issue Forms aan (`.github/ISSUE_TEMPLATE/`):**
   - `bug_report.yml`:
     ```yaml
     name: Bug melden
     description: Meld een fout of onverwacht gedrag.
     labels: ["bug"]
     body:
       - type: textarea
         id: description
         attributes:
           label: Wat ging er mis?
         validations:
           required: true
       - type: input
         id: version
         attributes:
           label: Appversie
       - type: input
         id: environment
         attributes:
           label: Omgeving (OS / browser)
     ```
   - `feature_request.yml`:
     ```yaml
     name: Idee voorstellen
     description: Stel een nieuwe functie of verbetering voor.
     labels: ["enhancement"]
     body:
       - type: textarea
         id: idea
         attributes:
           label: Beschrijf je idee
         validations:
           required: true
     ```

4. **Bouw de deep-link-feedbackknop in:**
   - **Bug melden:** `<repo>/issues/new?template=bug_report.yml&version=<URL-encoded versie>&environment=<URL-encoded OS/browser>` (zonder templates: `title=` en `body=` URL-gecodeerd).
   - **Idee voorstellen:** `<repo>/issues/new?template=feature_request.yml` (en optioneel `<repo>/discussions`).
   - **WinUI 3:** gebruik native `Button` met `FontIcon` (`Glyph="&#xED15;"`, Segoe Fluent Icons), `MenuFlyout` (*Bug melden*, *Idee voorstellen*, *Discussions*), `AutomationProperties.Name="Feedback geven"` en `await Windows.System.Launcher.LaunchUriAsync(uri)`. Volg het 4 px-grid en Fluent 2-styling.
   - **Web / non-WinUI 3:** sluit aan op de bestaande componenten en CSS-stijl van het project; stuur appversie, `navigator.userAgent` en viewport (`window.innerWidth × window.innerHeight`) URL-gecodeerd mee.

5. **Registreer, valideer & commit:**
   - Voeg `"feedback-button"` toe aan `"recipes"` in `.chassis.json`.
   - Werk `AGENTS.md` (en bij WinUI 3 `Data/changelog.json`) kort bij, draai `scripts\validate-chassis.ps1` en commit als `feat(feedback): voeg GitHub feedbackknop toe`.
