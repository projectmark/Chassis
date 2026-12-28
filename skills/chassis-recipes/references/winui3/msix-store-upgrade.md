# Recipe: Overstappen naar MSIX / Microsoft Store

Chassis is voorbereid op Store-distributie (`AppPaths` detecteert package identity en houdt data in `LocalFolder` of `%LOCALAPPDATA%`).

## Stappen
1. **Voeg `Package.appxmanifest` toe** in `src/<AppName>/`: `Identity Name`, `Publisher`, `Version="MAJOR.MINOR.PATCH.0"`, Store-assets (`Square44x44Logo.png`, `Square150x150Logo.png`, `StoreLogo.png` uit `Assets/AppLogo.png`) en minimale capabilities (`runFullTrust`; `internetClient` alleen indien nodig).
2. **Conditionele MSIX-config in `<AppName>.csproj`:**
   ```xml
   <PropertyGroup Condition="'$(ChassisPackaged)' == 'true'">
     <WindowsPackageType>MSIX</WindowsPackageType>
     <AppxPackageSigningEnabled>false</AppxPackageSigningEnabled>
     <GenerateAppInstallerFile>false</GenerateAppInstallerFile>
   </PropertyGroup>
   ```
3. **Verifieer:** draai **Windows App Certification Kit (WACK)** vóór upload naar Partner Center en controleer dat `AppPaths.IsPackaged` `true` geeft (*Distributie: MSIX (Packaged)* in `SettingsPage`).
4. **Registratie:** voeg `"msix-store-upgrade"` toe aan `.chassis.json` `"recipes"` (indien nog niet aanwezig).
