// Copyright (c) __YEAR__ __AUTHOR__ — GPL-3.0-or-later

using System.Diagnostics;
using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Controls;
using __APP_NAME__.Models;
using __APP_NAME__.Services;

namespace __APP_NAME__.Views;

public sealed partial class SettingsPage : Page
{
    private bool _isInitializing = true;

    public SettingsPage()
    {
        InitializeComponent();

        ThemeComboBox.SelectedIndex = App.Settings.Current.Theme switch
        {
            AppThemePreference.Light => 1,
            AppThemePreference.Dark => 2,
            _ => 0
        };

        RememberBoundsToggle.IsOn = App.Settings.Current.RememberWindowBounds;
        DataFolderText.Text = AppPaths.DataDirectory;

        AboutTitleText.Text = App.DisplayName;
        AboutVersionText.Text = App.VersionDisplay;
        string mode = AppPaths.IsPackaged ? "MSIX (Packaged)" : "Unpackaged (.exe)";
        AboutMetaText.Text = $"Auteur: {App.Author}  •  Licentie: {App.LicenseName}  •  Distributie: {mode}";

        _isInitializing = false;
    }

    private void OnThemeSelectionChanged(object sender, SelectionChangedEventArgs e)
    {
        if (_isInitializing)
        {
            return;
        }

        var preference = ThemeComboBox.SelectedIndex switch
        {
            1 => AppThemePreference.Light,
            2 => AppThemePreference.Dark,
            _ => AppThemePreference.System
        };

        App.Settings.Current.Theme = preference;
        App.Settings.Save();
        App.Theme.Apply(preference);
    }

    private void OnRememberBoundsToggled(object sender, RoutedEventArgs e)
    {
        if (_isInitializing)
        {
            return;
        }

        App.Settings.Current.RememberWindowBounds = RememberBoundsToggle.IsOn;
        if (!RememberBoundsToggle.IsOn)
        {
            App.Settings.Current.LastWindowBounds = null;
        }

        App.Settings.Save();
    }

    private void OnOpenDataFolderClick(object sender, RoutedEventArgs e)
    {
        try
        {
            Directory.CreateDirectory(AppPaths.DataDirectory);
            Process.Start(new ProcessStartInfo
            {
                FileName = "explorer.exe",
                Arguments = $"\"{AppPaths.DataDirectory}\"",
                UseShellExecute = true
            });
        }
        catch
        {
            // Bewust stil als Explorer niet kan starten.
        }
    }
}
