# Recipe: Lichtgewicht Systeemvak-icoon (Tray Icon)

Native Win32 `Shell_NotifyIconW` (0 extra NuGet-packages; gebruik `H.NotifyIcon.WinUI` alleen als rijke XAML-menu's nodig zijn).

## Implementatie
1. Maak `Services/TrayIconService.cs` met `LibraryImport` P/Invoke naar `shell32.dll` (`Shell_NotifyIconW`) en `user32.dll` (`CreatePopupMenu`, `AppendMenuW`, `TrackPopupMenuEx`, `LoadImageW`, `SetWindowLongPtrW`).
2. Hook de bestaande `HWND` van `MainWindow` (`WindowNative.GetWindowHandle(this)`) met callback `WM_APP + 101`:
   - `WM_LBUTTONUP` / `WM_LBUTTONDBLCLK`: herstel venster (`AppWindow.Show()`, `OverlappedPresenter.Restore()`).
   - `WM_RBUTTONUP`: compact menu (*Openen*, scheidingslijn, *Afsluiten*).
   - `RegisterWindowMessageW("TaskbarCreated")`: herregistreer icoon na Explorer-herstart.
3. Ruim op via `NIM_DELETE` in `MainWindow.Closed`.

## Instellingen
- Voeg `public bool MinimizeToTray { get; set; } = false;` toe aan `Models/AppSettings.cs` en een `ToggleSwitch` in `Views/SettingsPage.xaml`.
- Vang `AppWindow.Closing` af: bij `MinimizeToTray` (en niet expliciet *Afsluiten*) zet `args.Cancel = true` en `AppWindow.Hide()`.
- **Registratie:** voeg `"tray-icon"` toe aan `.chassis.json` `"recipes"` (indien nog niet aanwezig).
