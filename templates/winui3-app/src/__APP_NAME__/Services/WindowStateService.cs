// Copyright (c) __YEAR__ __AUTHOR__ — GPL-3.0-or-later

using Microsoft.UI.Windowing;
using Windows.Graphics;
using __APP_NAME__.Models;

namespace __APP_NAME__.Services;

/// <summary>
/// Herstelt en bewaart vensterpositie en -grootte veilig binnen het zichtbare werkgebied
/// van aangesloten beeldschermen.
/// </summary>
public static class WindowStateService
{
    private const int DefaultWidth = 1180;
    private const int DefaultHeight = 760;
    private const int MinWidth = 860;
    private const int MinHeight = 560;

    public static void ApplyInitialBounds(AppWindow appWindow, AppSettings settings)
    {
        if (appWindow.Presenter is OverlappedPresenter presenter)
        {
            presenter.PreferredMinimumWidth = MinWidth;
            presenter.PreferredMinimumHeight = MinHeight;
        }

        var saved = settings.RememberWindowBounds ? settings.LastWindowBounds : null;
        if (saved is not null && saved.Width >= MinWidth && saved.Height >= MinHeight)
        {
            var desired = new RectInt32(saved.X, saved.Y, saved.Width, saved.Height);
            var display = DisplayArea.GetFromRect(desired, DisplayAreaFallback.Primary);
            var work = display.WorkArea;

            int width = Math.Min(saved.Width, work.Width);
            int height = Math.Min(saved.Height, work.Height);
            int x = Math.Clamp(saved.X, work.X, Math.Max(work.X, work.X + work.Width - width));
            int y = Math.Clamp(saved.Y, work.Y, Math.Max(work.Y, work.Y + work.Height - height));

            appWindow.MoveAndResize(new RectInt32(x, y, width, height));

            if (saved.IsMaximized && appWindow.Presenter is OverlappedPresenter maxPresenter)
            {
                maxPresenter.Maximize();
            }

            return;
        }

        // Eerste start: gecentreerd op het hoofdscherm
        var primary = DisplayArea.Primary.WorkArea;
        int initWidth = Math.Min(DefaultWidth, primary.Width - 64);
        int initHeight = Math.Min(DefaultHeight, primary.Height - 64);
        int centerX = primary.X + (primary.Width - initWidth) / 2;
        int centerY = primary.Y + (primary.Height - initHeight) / 2;

        appWindow.MoveAndResize(new RectInt32(centerX, centerY, initWidth, initHeight));
    }

    public static void CaptureBounds(AppWindow appWindow, AppSettings settings)
    {
        if (!settings.RememberWindowBounds)
        {
            return;
        }

        bool isMaximized = appWindow.Presenter is OverlappedPresenter { State: OverlappedPresenterState.Maximized };

        if (isMaximized)
        {
            settings.LastWindowBounds ??= new WindowBoundsState
            {
                X = appWindow.Position.X,
                Y = appWindow.Position.Y,
                Width = DefaultWidth,
                Height = DefaultHeight
            };
            settings.LastWindowBounds.IsMaximized = true;
            return;
        }

        if (appWindow.Presenter is OverlappedPresenter { State: OverlappedPresenterState.Minimized })
        {
            return;
        }

        settings.LastWindowBounds = new WindowBoundsState
        {
            X = appWindow.Position.X,
            Y = appWindow.Position.Y,
            Width = Math.Max(MinWidth, appWindow.Size.Width),
            Height = Math.Max(MinHeight, appWindow.Size.Height),
            IsMaximized = false
        };
    }
}
