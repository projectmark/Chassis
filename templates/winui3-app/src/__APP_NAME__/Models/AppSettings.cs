// Copyright (c) __YEAR__ __AUTHOR__ — GPL-3.0-or-later

using System.Text.Json.Serialization;

namespace __APP_NAME__.Models;

[JsonConverter(typeof(JsonStringEnumConverter<AppThemePreference>))]
public enum AppThemePreference
{
    System = 0,
    Light = 1,
    Dark = 2
}

public sealed class AppSettings
{
    public AppThemePreference Theme { get; set; } = AppThemePreference.System;
    public bool RememberWindowBounds { get; set; } = true;
    public WindowBoundsState? LastWindowBounds { get; set; }
}

public sealed class WindowBoundsState
{
    public int X { get; set; }
    public int Y { get; set; }
    public int Width { get; set; }
    public int Height { get; set; }
    public bool IsMaximized { get; set; }
}

[JsonSourceGenerationOptions(
    WriteIndented = true,
    PropertyNamingPolicy = JsonKnownNamingPolicy.CamelCase)]
[JsonSerializable(typeof(AppSettings))]
internal sealed partial class AppSettingsJsonContext : JsonSerializerContext;
