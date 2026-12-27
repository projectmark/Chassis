# Recipe: Lichtgewicht Systeemvak-icoon (Tray Icon)

Voeg systeemvak-ondersteuning toe met minimale memory-footprint door direct Win32 `Shell_NotifyIconW` (of het compacte `H.NotifyIcon.WinUI` indien rijke XAML-contextmenu's vereist zijn) te gebruiken.

## Aanbevolen aanpak (native Win32, 0 extra NuGet-packages)

1. Maak `Services/TrayIconService.cs` aan met `LibraryImport` P/Invoke naar `shell32.dll` (`Shell_NotifyIconW`) en `user32.dll` (`CreatePopupMenu`, `AppendMenuW`, `TrackPopupMenuEx`, `LoadImageW`, `SetWindowLongPtrW`).
2. Koppel een subtiele message-hook op de bestaande `HWND` van `MainWindow` (`WinRT.Interop.WindowNative.GetWindowHandle(this)`) met een eigen bericht-ID (`WM_APP + 101`).
3. Reageer op:
   - `WM_LBUTTONUP` / `WM_LBUTTONDBLCLK`: herstel en breng het venster naar voren (`AppWindow.Show()`, `OverlappedPresenter.Restore()`).
   - `WM_RBUTTONUP`: toon een compact native contextmenu (*Openen*, scheidingslijn, *Afsluiten*).
   - `WM_TASKBARCREATED` (geregistreerd via `RegisterWindowMessageW("TaskbarCreated")`): herregistreer het icoon automatisch als Windows Verkenner herstart.
4. Ruim het icoon altijd op via `NIM_DELETE` in `MainWindow.Closed` zodat er nooit een spook-icoon in het systeemvak achterblijft.

## Instellingen-koppeling

- Voeg `public bool MinimizeToTray { get; set; } = false;` toe aan `Models/AppSettings.cs`.
- Vang `AppWindow.Closing` af: wanneer `MinimizeToTray` actief is (en de gebruiker niet expliciet *Afsluiten* in het traymenu koos), zet `args.Cancel = true` en roep `AppWindow.Hide()` aan.
- Voeg een nette `ToggleSwitch` toe aan `Views/SettingsPage.xaml` onder de vensterkaart.
