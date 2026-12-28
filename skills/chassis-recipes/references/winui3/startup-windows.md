# Recipe: Opstarten met Windows (Unpackaged & MSIX-compatibel)

Gebruik een enkelvoudige `Services/StartupService.cs` die automatisch het juiste Windows-mechanisme kiest op basis van `AppPaths.IsPackaged`, zonder administratorrechten nodig te hebben.

## Unpackaged modus (`HKCU\Software\Microsoft\Windows\CurrentVersion\Run`)

- Lees en schrijf onder de huidige gebruiker (`Registry.CurrentUser.OpenSubKey(@"Software\Microsoft\Windows\CurrentVersion\Run", writable: true)`).
- Waardenaam: `<AppName>`.
- Waarde: `"\"<pad-naar-exe>\" --minimized"` (gebruik `Environment.ProcessPath`).
- Verwijder de waarde netjes met `DeleteValue("<AppName>", throwOnMissingValue: false)` bij uitschakelen.
- Voorkom AV-verdenkingen: schrijf **nooit** naar `HKLM`, Scheduled Tasks met SYSTEM-rechten of verborgen opstartmappen.

## MSIX / Microsoft Store modus (`Windows.ApplicationModel.StartupTask`)

- Declareer in `Package.appxmanifest` een `<desktop:Extension Category="windows.startupTask">` met een stabiele `TaskId` (bijv. `<AppName>StartupTask`).
- Gebruik in `StartupService.cs`:
  ```csharp
  var task = await StartupTask.GetAsync("<AppName>StartupTask");
  if (enable)
      await task.RequestEnableAsync();
  else
      task.Disable();
  ```
- Respecteer `StartupTaskState.DisabledByUser`: toon in `Views/SettingsPage.xaml` een korte melding dat de gebruiker opstarten via *Windows Instellingen → Apps → Opstarten* weer kan inschakelen.
