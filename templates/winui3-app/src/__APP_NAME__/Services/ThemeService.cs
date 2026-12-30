// Copyright (c) __YEAR__ __AUTHOR__ — GPL-3.0-or-later

using Microsoft.UI;
using Microsoft.UI.Windowing;
using Microsoft.UI.Xaml;
using Windows.UI;
using Windows.UI.ViewManagement;
using __APP_NAME__.Models;

namespace __APP_NAME__.Services;

/// <summary>
/// Past licht, donker en systeemthema direct synchroon toe op zowel het XAML-venster
/// als de native Windows 11-titelbalkknoppen zonder flitsen.
/// </summary>
public sealed class ThemeService
{
    private static readonly AccessibilitySettings Accessibility = new();

    private FrameworkElement? _rootElement;
    private AppWindow? _appWindow;

    public AppThemePreference CurrentPreference { get; private set; } = AppThemePreference.System;

    public event EventHandler<ElementTheme>? ActualThemeChanged;

    public void Attach(FrameworkElement rootElement, AppWindow appWindow, AppThemePreference initialPreference)
    {
        if (_rootElement is not null)
        {
            _rootElement.ActualThemeChanged -= OnRootActualThemeChanged;
        }

        _rootElement = rootElement;
        _appWindow = appWindow;
        _rootElement.ActualThemeChanged += OnRootActualThemeChanged;

        Accessibility.HighContrastChanged -= OnHighContrastChanged;
        Accessibility.HighContrastChanged += OnHighContrastChanged;

        Apply(initialPreference);
    }

    public void Apply(AppThemePreference preference)
    {
        CurrentPreference = preference;

        if (_rootElement is null)
        {
            return;
        }

        _rootElement.RequestedTheme = preference switch
        {
            AppThemePreference.Light => ElementTheme.Light,
            AppThemePreference.Dark => ElementTheme.Dark,
            _ => ElementTheme.Default
        };

        SyncTitleBarColors(_rootElement.ActualTheme);
        ActualThemeChanged?.Invoke(this, _rootElement.ActualTheme);
    }

    public static Microsoft.UI.Xaml.Media.Brush GetThemeBrush(FrameworkElement scope, string resourceKey)
    {
        bool isHighContrast = Accessibility.HighContrast;
        string fallbackThemeKey = scope.ActualTheme == ElementTheme.Dark ? "Dark" : "Light";
        string[] candidateKeys = isHighContrast
            ? ["HighContrast", fallbackThemeKey]
            : [fallbackThemeKey];

        foreach (string themeKey in candidateKeys)
        {
            foreach (var dict in Application.Current.Resources.MergedDictionaries)
            {
                if (TryFindInThemeDictionaries(dict, themeKey, resourceKey, out var brush))
                {
                    return brush;
                }
            }
        }

        if (Application.Current.Resources.TryGetValue(resourceKey, out object? fallback)
            && fallback is Microsoft.UI.Xaml.Media.Brush fallbackBrush)
        {
            return fallbackBrush;
        }

        return new Microsoft.UI.Xaml.Media.SolidColorBrush(Colors.Transparent);
    }

    private static bool TryFindInThemeDictionaries(
        ResourceDictionary dictionary,
        string themeKey,
        string resourceKey,
        out Microsoft.UI.Xaml.Media.Brush brush)
    {
        if (dictionary.ThemeDictionaries.TryGetValue(themeKey, out object? themeObj)
            && themeObj is ResourceDictionary themeDict
            && themeDict.TryGetValue(resourceKey, out object? value)
            && value is Microsoft.UI.Xaml.Media.Brush found)
        {
            brush = found;
            return true;
        }

        foreach (var nested in dictionary.MergedDictionaries)
        {
            if (TryFindInThemeDictionaries(nested, themeKey, resourceKey, out brush))
            {
                return true;
            }
        }

        brush = null!;
        return false;
    }

    private void OnHighContrastChanged(AccessibilitySettings sender, object args)
    {
        _rootElement?.DispatcherQueue?.TryEnqueue(() =>
        {
            if (_rootElement is not null)
            {
                SyncTitleBarColors(_rootElement.ActualTheme);
                ActualThemeChanged?.Invoke(this, _rootElement.ActualTheme);
            }
        });
    }

    private void OnRootActualThemeChanged(FrameworkElement sender, object args)
    {
        SyncTitleBarColors(sender.ActualTheme);
        ActualThemeChanged?.Invoke(this, sender.ActualTheme);
    }

    private void SyncTitleBarColors(ElementTheme actualTheme)
    {
        if (_appWindow is null || !AppWindowTitleBar.IsCustomizationSupported())
        {
            return;
        }

        var titleBar = _appWindow.TitleBar;
        titleBar.ButtonBackgroundColor = Colors.Transparent;
        titleBar.ButtonInactiveBackgroundColor = Colors.Transparent;

        if (Accessibility.HighContrast)
        {
            titleBar.ButtonForegroundColor = null;
            titleBar.ButtonHoverForegroundColor = null;
            titleBar.ButtonHoverBackgroundColor = null;
            titleBar.ButtonPressedForegroundColor = null;
            titleBar.ButtonPressedBackgroundColor = null;
            titleBar.ButtonInactiveForegroundColor = null;
            return;
        }

        if (actualTheme == ElementTheme.Dark)
        {
            titleBar.ButtonForegroundColor = Color.FromArgb(255, 243, 243, 243);
            titleBar.ButtonHoverForegroundColor = Colors.White;
            titleBar.ButtonHoverBackgroundColor = Color.FromArgb(20, 255, 255, 255);
            titleBar.ButtonPressedForegroundColor = Color.FromArgb(200, 255, 255, 255);
            titleBar.ButtonPressedBackgroundColor = Color.FromArgb(12, 255, 255, 255);
            titleBar.ButtonInactiveForegroundColor = Color.FromArgb(130, 255, 255, 255);
        }
        else
        {
            titleBar.ButtonForegroundColor = Color.FromArgb(255, 26, 26, 26);
            titleBar.ButtonHoverForegroundColor = Colors.Black;
            titleBar.ButtonHoverBackgroundColor = Color.FromArgb(14, 0, 0, 0);
            titleBar.ButtonPressedForegroundColor = Color.FromArgb(180, 0, 0, 0);
            titleBar.ButtonPressedBackgroundColor = Color.FromArgb(8, 0, 0, 0);
            titleBar.ButtonInactiveForegroundColor = Color.FromArgb(120, 0, 0, 0);
        }
    }
}
