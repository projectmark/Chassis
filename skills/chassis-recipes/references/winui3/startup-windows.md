# Recipe: Opstarten met Windows (Unpackaged & MSIX)

Eén `Services/StartupService.cs` die automatisch kiest op basis van `AppPaths.IsPackaged`, zonder admin-rechten.

- **Unpackaged (`HKCU\Software\Microsoft\Windows\CurrentVersion\Run`):** schrijf waarde `<AppName>` = `"\"<Environment.ProcessPath>\" --minimized"`; verwijder via `DeleteValue("<AppName>", throwOnMissingValue: false)`. Schrijf **nooit** naar `HKLM`, SYSTEM-tasks of verborgen opstartmappen.
- **MSIX (`Windows.ApplicationModel.StartupTask`):** declareer `<desktop:Extension Category="windows.startupTask">` met `TaskId="<AppName>StartupTask"` in `Package.appxmanifest` en gebruik:
  ```csharp
  var task = await StartupTask.GetAsync("<AppName>StartupTask");
  if (enable) await task.RequestEnableAsync(); else task.Disable();
  ```
  Respecteer `StartupTaskState.DisabledByUser` met een korte melding in `SettingsPage.xaml` (*Windows Instellingen → Apps → Opstarten*).
- **Registratie:** voeg `"startup-windows"` toe aan `.chassis.json` `"recipes"` (indien nog niet aanwezig).
