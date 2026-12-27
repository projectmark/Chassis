// Copyright (c) __YEAR__ __AUTHOR__ — GPL-3.0-or-later

using System.Text.Json;
using __APP_NAME__.Models;

namespace __APP_NAME__.Services;

public sealed class SettingsService
{
    private readonly object _sync = new();

    public AppSettings Current { get; private set; } = new();

    public void Load()
    {
        lock (_sync)
        {
            try
            {
                if (!File.Exists(AppPaths.SettingsFilePath))
                {
                    Current = new AppSettings();
                    return;
                }

                string json = File.ReadAllText(AppPaths.SettingsFilePath);
                Current = JsonSerializer.Deserialize(json, AppSettingsJsonContext.Default.AppSettings)
                          ?? new AppSettings();
            }
            catch
            {
                // Corrupt of onleesbaar bestand mag opstarten nooit blokkeren.
                Current = new AppSettings();
            }
        }
    }

    public void Save()
    {
        lock (_sync)
        {
            try
            {
                Directory.CreateDirectory(AppPaths.DataDirectory);
                string tempPath = AppPaths.SettingsFilePath + ".tmp";
                string json = JsonSerializer.Serialize(Current, AppSettingsJsonContext.Default.AppSettings);
                File.WriteAllText(tempPath, json);
                File.Move(tempPath, AppPaths.SettingsFilePath, overwrite: true);
            }
            catch
            {
                // Bewust stil bij schrijfbeperking; app blijft bruikbaar.
            }
        }
    }
}
