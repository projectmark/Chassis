# Recipe: AV-veilig Publiceren (Unpackaged .exe zonder False Positives)

Antivirus- en Defender-meldingen op eigen Windows `.exe`-bestanden worden vrijwel altijd veroorzaakt door self-extracting bundles, ontbrekende PE-metadata of packers — niet door WinUI 3 zelf.

## Verplichte build-regels (door `validate-chassis.ps1` gecontroleerd)

- **Wel doen:**
  - Publiceer als reguliere self-contained map (`dotnet publish -c Release -r win-x64 --self-contained true -p:PublishSingleFile=false`).
  - Vul altijd volledige PE-metadata in `Directory.Build.props` (`Product`, `AssemblyTitle`, `Description`, `Authors`, `Company`, `Copyright`, `FileVersion`).
  - Behoud `app.manifest` met `<requestedExecutionLevel level="asInvoker" uiAccess="false" />`.
  - Lever uit als een schone `.zip` (portable) of een standaard **Inno Setup / WiX** installer.
- **Nooit doen:**
  - Geen `PublishSingleFile=true` of `EnableCompressionInSingleFile=true` (triggert vaak heuristische packers-detectie).
  - Geen UPX, geen IL-obfuscatoren, geen runtime-downloaders die executables uit `%TEMP%` starten.

## Aanbevolen publish-commando

```powershell
dotnet publish ".\src\<AppName>\<AppName>.csproj" `
  -c Release `
  -r win-x64 `
  -p:Platform=x64 `
  -p:SelfContained=true `
  -p:WindowsAppSDKSelfContained=true `
  -p:PublishSingleFile=false `
  -o ".\publish\win-x64"
```

## Wanneer klaar voor bredere distributie

1. **SmartScreen-reputatie wegnemen:** onderteken de `.exe` (en eventuele installer) met **Azure Trusted Signing** of een regulier EV/OV Authenticode-certificaat met RFC 3161 timestamp (`signtool sign /fd SHA256 /tr http://timestamp.digicert.com /td SHA256`).
2. **Definitieve distributie:** schakel via [msix-store-upgrade.md](./msix-store-upgrade.md) over op Microsoft Store (Microsoft ondertekent Store-pakketten automatisch, zodat SmartScreen-waarschuwingen volledig verdwijnen).
