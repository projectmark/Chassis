# Recipe: Overstappen naar MSIX / Microsoft Store

Elke Chassis-app is vanaf dag één voorbereid op latere Store-distributie (`AppPaths` detecteert package identity automatisch, instellingen gaan via `LocalFolder` of `%LOCALAPPDATA%`, en resources zitten netjes onder `Assets/`).

## Stappen om MSIX te activeren

1. **Voeg `Package.appxmanifest` toe** in `src/<AppName>/Package.appxmanifest` met:
   - `Identity Name` (vanuit Partner Center), `Publisher`, `Version="MAJOR.MINOR.PATCH.0"`.
   - `uap:VisualElements` gekoppeld aan Store-assets (`Square44x44Logo.png`, `Square150x150Logo.png`, `StoreLogo.png`, gegenereerd uit `Assets/AppLogo.png`).
   - Minimale capabilities: uitsluitend `runFullTrust` (en `internetClient` alleen als de app echt netwerk gebruikt).

2. **Schakel de projecteigenschappen in `<AppName>.csproj` om** (bijv. via een aparte `ReleaseStore` configuratie of eigenschap `ChassisPackaged=true`):
   ```xml
   <PropertyGroup Condition="'$(ChassisPackaged)' == 'true'">
     <WindowsPackageType>MSIX</WindowsPackageType>
     <AppxPackageSigningEnabled>false</AppxPackageSigningEnabled>
     <GenerateAppInstallerFile>false</GenerateAppInstallerFile>
   </PropertyGroup>
   ```
   Zo blijft lokaal ontwikkelen als snelle `.exe` werken terwijl Store-builds een schoon `.msix` / `.msixupload`-pakket genereren.

3. **Controleer Store-assets & WACK:**
   - Draai de **Windows App Certification Kit (WACK)** op het gegenereerde `.msix`-pakket vóór upload naar Microsoft Partner Center.
   - Verifieer dat `AppPaths.IsPackaged` in de packaged build `true` retourneert en `SettingsPage` *Distributie: MSIX (Packaged)* toont.
