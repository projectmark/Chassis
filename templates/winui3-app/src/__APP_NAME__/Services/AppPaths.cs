// Copyright (c) __YEAR__ __AUTHOR__ — GPL-3.0-or-later

using System.Runtime.InteropServices;

namespace __APP_NAME__.Services;

/// <summary>
/// Lost app-data en installatiemappen consistent op voor zowel Unpackaged (.exe)
/// als latere MSIX / Microsoft Store-distributie.
/// </summary>
public static class AppPaths
{
    private const int AppModelErrorNoPackage = 15700;

    public static bool IsPackaged { get; } = DetectPackageIdentity();

    public static string AppDirectory => AppContext.BaseDirectory;

    public static string DataDirectory
    {
        get
        {
            if (IsPackaged)
            {
                return Windows.Storage.ApplicationData.Current.LocalFolder.Path;
            }

            var path = Path.Combine(
                Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),
                "__APP_NAME__");
            Directory.CreateDirectory(path);
            return path;
        }
    }

    public static string SettingsFilePath => Path.Combine(DataDirectory, "settings.json");

    public static string ChangelogFilePath => Path.Combine(AppDirectory, "Data", "changelog.json");

    public static string FaqFilePath => Path.Combine(AppDirectory, "Data", "faq.json");

    [DllImport("kernel32.dll", EntryPoint = "GetCurrentPackageFullName", ExactSpelling = true, SetLastError = false)]
    private static extern int GetCurrentPackageFullName(ref uint packageFullNameLength, nint packageFullName);

    private static bool DetectPackageIdentity()
    {
        try
        {
            uint length = 0;
            int result = GetCurrentPackageFullName(ref length, nint.Zero);
            return result != AppModelErrorNoPackage;
        }
        catch
        {
            return false;
        }
    }
}
