# Recipe: GitHub Feedback-knop

Directe feedbackknop naar GitHub Issues (met versie + systeeminformatie) en/of Discussions, zonder API-sleutels of backend.

## Stappen
1. **Repo-URL:** gebruik `remote` uit `check-chassis-state.ps1`. Alleen als terugvaloptie: draai `git remote get-url origin` en zet SSH (`git@github.com:org/repo.git`) om naar `https://github.com/org/repo`. Geen GitHub-remote? Vraag kort de URL.
2. **Keuzes via `ask_question`:**
   - **Plaatsing (`is_multi_select: true`):** WinUI 3: TitleBar naast `?`, *Kennisbank & Changelog*, *Over*-kaart in *Instellingen*. Web/overig: header/nav, footer, zwevende knop rechtsonder.
   - **Issue-sjablonen (ja/nee):** `.github/ISSUE_TEMPLATE/bug_report.yml` en `feature_request.yml`.
3. **Optionele Issue Forms (`.github/ISSUE_TEMPLATE/`):**
   - `bug_report.yml`:
     ```yaml
     name: Bug melden
     description: Meld een fout of onverwacht gedrag.
     labels: ["bug"]
     body:
       - { type: textarea, id: description, attributes: { label: Wat ging er mis? }, validations: { required: true } }
       - { type: input, id: version, attributes: { label: Appversie } }
       - { type: input, id: environment, attributes: { label: Omgeving (OS / browser) } }
     ```
   - `feature_request.yml`:
     ```yaml
     name: Idee voorstellen
     description: Stel een nieuwe functie of verbetering voor.
     labels: ["enhancement"]
     body:
       - { type: textarea, id: idea, attributes: { label: Beschrijf je idee }, validations: { required: true } }
     ```
4. **Deep-link-knop:**
   - Bug: `<repo>/issues/new?template=bug_report.yml&version=<URL-enc>&environment=<URL-enc>` (zonder template: URL-enc `title=`/`body=`). Idee: `<repo>/issues/new?template=feature_request.yml` (optioneel `<repo>/discussions`).
   - **WinUI 3:** native `Button`, `FontIcon` (`Glyph="&#xED15;"`), `MenuFlyout` (*Bug melden*, *Idee voorstellen*, *Discussions*), `AutomationProperties.Name="Feedback geven"`, `await Windows.System.Launcher.LaunchUriAsync(uri)`.
   - **Web/overig:** sluit aan op bestaande componenten/CSS; stuur versie, `navigator.userAgent` en viewport (`innerWidth × innerHeight`) URL-gecodeerd mee.
5. **Afronden:** voeg `"feedback-button"` toe aan `.chassis.json` `"recipes"`, werk `AGENTS.md` (WinUI 3: ook `Data/changelog.json`) bij, draai `scripts\validate-chassis.ps1` en commit als `feat(feedback): voeg GitHub feedbackknop toe`.
