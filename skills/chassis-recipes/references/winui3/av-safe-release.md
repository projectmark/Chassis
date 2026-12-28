# Recipe: AV-veilig Publiceren (Unpackaged .exe)

Voorkom Defender/AV false positives: gebruik self-contained mappen, volledige PE-metadata en geen packers/single-file bundles.

## Regels (gecontroleerd door `validate-chassis.ps1`)
- **Wel:** `SelfContained=true`, `WindowsAppSDKSelfContained=true`, `PublishSingleFile=false`; PE-metadata in `Directory.Build.props` (`Product`, `AssemblyTitle`, `Description`, `Authors`, `Company`, `Copyright`, `FileVersion`); `app.manifest` met `asInvoker`; distribueren als `.zip` of **Inno Setup / WiX**.
- **Nooit:** `PublishSingleFile=true`, `EnableCompressionInSingleFile=true`, UPX, obfuscatoren of runtime-downloaders uit `%TEMP%`.

## Publish-commando
```powershell
dotnet publish ".\src\<AppName>\<AppName>.csproj" -c Release -r win-x64 -p:Platform=x64 -p:SelfContained=true -p:WindowsAppSDKSelfContained=true -p:PublishSingleFile=false -o ".\publish\win-x64"
```

## Bredere distributie
1. **Authenticode:** teken `.exe`/installer via **Azure Trusted Signing** of EV/OV-certificaat met RFC 3161 timestamp (`signtool sign /fd SHA256 /tr http://timestamp.digicert.com /td SHA256`).
2. **Store:** schakel via [msix-store-upgrade.md](./msix-store-upgrade.md) over op Microsoft Store.
3. **Registratie:** voeg `"av-safe-release"` toe aan `.chassis.json` `"recipes"` (indien nog niet aanwezig).
