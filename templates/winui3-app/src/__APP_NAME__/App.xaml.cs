// Copyright (c) __YEAR__ __AUTHOR__ — GPL-3.0-or-later

using System.Reflection;
using Microsoft.UI.Xaml;
using __APP_NAME__.Services;

namespace __APP_NAME__;

public partial class App : Application
{
    public static SettingsService Settings { get; } = new();
    public static ThemeService Theme { get; } = new();
    public static ContentService Content { get; } = new();

    public static string DisplayName => "__DISPLAY_NAME__";
    public static string Author => "__AUTHOR__";
    public static string LicenseName => "GNU GPLv3";

    public static string VersionDisplay { get; } = ResolveVersionDisplay();

    private MainWindow? _mainWindow;

    public App()
    {
        InitializeComponent();
        Settings.Load();
    }

    protected override void OnLaunched(LaunchActivatedEventArgs args)
    {
        _mainWindow = new MainWindow();
        _mainWindow.Activate();
    }

    private static string ResolveVersionDisplay()
    {
        var info = typeof(App).Assembly
            .GetCustomAttribute<AssemblyInformationalVersionAttribute>()
            ?.InformationalVersion;

        if (!string.IsNullOrWhiteSpace(info))
        {
            int plusIndex = info.IndexOf('+');
            string clean = plusIndex >= 0 ? info[..plusIndex] : info;
            return clean.StartsWith('v') ? clean : $"v{clean}";
        }

        var asmVer = typeof(App).Assembly.GetName().Version;
        return asmVer is not null ? $"v{asmVer.Major}.{asmVer.Minor}.{asmVer.Build}" : "v0.0.0";
    }
}
