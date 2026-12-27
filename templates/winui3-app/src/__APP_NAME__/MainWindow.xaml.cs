// Copyright (c) __YEAR__ __AUTHOR__ — GPL-3.0-or-later

using Microsoft.UI.Windowing;
using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Controls;
using Microsoft.UI.Xaml.Input;
using Microsoft.UI.Xaml.Media;
using Microsoft.UI.Xaml.Media.Animation;
using __APP_NAME__.Services;
using __APP_NAME__.Views;

namespace __APP_NAME__;

public sealed partial class MainWindow : Window
{
    private string _currentSection = "home";

    public MainWindow()
    {
        InitializeComponent();

        // Venstericoon, afmetingen en custom titlebar instellen vóór eerste render
        ConfigureWindowChrome();
        VersionBadgeText.Text = FormatBadgeVersion(App.VersionDisplay);

        // Thema direct synchroon toepassen op RootGrid + TitleBar zonder flitsen
        App.Theme.Attach(RootGrid, AppWindow, App.Settings.Current.Theme);
        App.Theme.ActualThemeChanged += (_, _) => UpdateNavigationVisuals();

        RootGrid.Loaded += OnRootLoaded;
        SizeChanged += (_, _) => UpdateRightTitleBarInset();
        Closed += OnWindowClosed;

        // Ctrl+, voor Instellingen (VK_OEM_COMMA = 0xBC / 188 in WinRT VirtualKey)
        var settingsAccelerator = new KeyboardAccelerator
        {
            Modifiers = Windows.System.VirtualKeyModifiers.Control,
            Key = (Windows.System.VirtualKey)188
        };
        settingsAccelerator.Invoked += OnSettingsAcceleratorInvoked;
        RootGrid.KeyboardAccelerators.Add(settingsAccelerator);

        NavigateTo("home", suppressTransition: true);
    }

    public void SetLiveStatus(string? statusText)
    {
        if (string.IsNullOrWhiteSpace(statusText))
        {
            LiveStatusStrip.Visibility = Visibility.Collapsed;
            LiveStatusText.Text = string.Empty;
        }
        else
        {
            LiveStatusText.Text = statusText;
            LiveStatusStrip.Visibility = Visibility.Visible;
        }
    }

    public void NavigateTo(string section, bool suppressTransition = false)
    {
        _currentSection = section;

        Type targetPage = section switch
        {
            "help" => typeof(KnowledgeChangelogPage),
            "settings" => typeof(SettingsPage),
            _ => typeof(HomePage)
        };

        if (ContentFrame.CurrentSourcePageType != targetPage)
        {
            NavigationTransitionInfo transition = suppressTransition
                ? new SuppressNavigationTransitionInfo()
                : new EntranceNavigationTransitionInfo();

            ContentFrame.Navigate(targetPage, null, transition);
        }

        UpdateNavigationVisuals();
    }

    private void ConfigureWindowChrome()
    {
        Title = App.DisplayName;

        string iconPath = Path.Combine(AppPaths.AppDirectory, "Assets", "AppIcon.ico");
        if (File.Exists(iconPath))
        {
            AppWindow.SetIcon(iconPath);
        }

        WindowStateService.ApplyInitialBounds(AppWindow, App.Settings.Current);

        if (AppWindowTitleBar.IsCustomizationSupported())
        {
            ExtendsContentIntoTitleBar = true;
            AppWindow.TitleBar.PreferredHeightOption = TitleBarHeightOption.Standard;
            SetTitleBar(TitleBarDragArea);
        }
    }

    private void OnRootLoaded(object sender, RoutedEventArgs e)
    {
        UpdateRightTitleBarInset();
        UpdateNavigationVisuals();
    }

    private void UpdateRightTitleBarInset()
    {
        if (!AppWindowTitleBar.IsCustomizationSupported())
        {
            RightTitleBarInset.Width = 0;
            return;
        }

        double scale = RootGrid.XamlRoot?.RasterizationScale ?? 1.0;
        if (scale <= 0)
        {
            scale = 1.0;
        }

        double rightInsetDip = AppWindow.TitleBar.RightInset / scale;
        RightTitleBarInset.Width = rightInsetDip > 0 ? rightInsetDip : 138;
    }

    private void UpdateNavigationVisuals()
    {
        ApplyNavButtonState(HomeNavButton, _currentSection == "home");
        ApplyNavButtonState(SettingsNavButton, _currentSection == "settings");
        ApplyHelpButtonState(_currentSection == "help");
    }

    private void ApplyNavButtonState(Button button, bool isActive)
    {
        if (isActive)
        {
            button.Background = ResolveThemeBrush("ChassisActivePillBackgroundBrush");
            button.BorderBrush = ResolveThemeBrush("ChassisActivePillBorderBrush");
            button.Foreground = ResolveThemeBrush("ChassisActivePillForegroundBrush");
            button.FontWeight = Microsoft.UI.Text.FontWeights.SemiBold;
        }
        else
        {
            button.Background = new SolidColorBrush(Microsoft.UI.Colors.Transparent);
            button.BorderBrush = new SolidColorBrush(Microsoft.UI.Colors.Transparent);
            button.ClearValue(Control.ForegroundProperty);
            button.FontWeight = Microsoft.UI.Text.FontWeights.Normal;
        }
    }

    private void ApplyHelpButtonState(bool isActive)
    {
        if (isActive)
        {
            HelpNavButton.Background = ResolveThemeBrush("ChassisActivePillBackgroundBrush");
            HelpNavButton.BorderBrush = ResolveThemeBrush("ChassisActivePillBorderBrush");
            HelpNavButton.Foreground = ResolveThemeBrush("ChassisActivePillForegroundBrush");
        }
        else
        {
            HelpNavButton.Background = ResolveThemeBrush("ChassisPillBackgroundBrush");
            HelpNavButton.BorderBrush = ResolveThemeBrush("ChassisPillBorderBrush");
            HelpNavButton.ClearValue(Control.ForegroundProperty);
        }
    }

    private Brush ResolveThemeBrush(string key) => ThemeService.GetThemeBrush(RootGrid, key);

    private static string FormatBadgeVersion(string version)
    {
        // Toon prerelease compact in de topbar, bijv. "v0.1.0 (beta)" net als Dial
        int dash = version.IndexOf('-');
        if (dash > 0 && dash < version.Length - 1)
        {
            return $"{version[..dash]} ({version[(dash + 1)..]})";
        }

        return version;
    }

    private void OnHomeClick(object sender, RoutedEventArgs e) => NavigateTo("home");
    private void OnSettingsClick(object sender, RoutedEventArgs e) => NavigateTo("settings");
    private void OnHelpClick(object sender, RoutedEventArgs e) => NavigateTo("help");

    private void OnHomeAcceleratorInvoked(KeyboardAccelerator sender, KeyboardAcceleratorInvokedEventArgs args)
    {
        NavigateTo("home");
        args.Handled = true;
    }

    private void OnSettingsAcceleratorInvoked(KeyboardAccelerator sender, KeyboardAcceleratorInvokedEventArgs args)
    {
        NavigateTo("settings");
        args.Handled = true;
    }

    private void OnHelpAcceleratorInvoked(KeyboardAccelerator sender, KeyboardAcceleratorInvokedEventArgs args)
    {
        NavigateTo("help");
        args.Handled = true;
    }

    private void OnWindowClosed(object sender, WindowEventArgs args)
    {
        WindowStateService.CaptureBounds(AppWindow, App.Settings.Current);
        App.Settings.Save();
    }
}
