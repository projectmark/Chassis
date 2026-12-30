// Copyright (c) __YEAR__ __AUTHOR__ — GPL-3.0-or-later

using System.Text.Json.Serialization;

namespace __APP_NAME__.Models;

public sealed class ChangelogDocument
{
    public List<ChangelogRelease> Releases { get; set; } = [];
}

public sealed class ChangelogRelease
{
    public string Version { get; set; } = string.Empty;
    public string Date { get; set; } = string.Empty;
    public bool IsCurrent { get; set; }
    public List<ChangelogItem> Items { get; set; } = [];
}

public sealed class ChangelogItem
{
    /// <summary>Verwachte eindgebruikerstags: Toegevoegd/Gewijzigd/Opgelost (NL) of Added/Changed/Fixed (EN).</summary>
    public string Category { get; set; } = "Gewijzigd";
    public string Text { get; set; } = string.Empty;
}

[JsonSourceGenerationOptions(
    PropertyNameCaseInsensitive = true,
    PropertyNamingPolicy = JsonKnownNamingPolicy.CamelCase)]
[JsonSerializable(typeof(ChangelogDocument))]
internal sealed partial class ChangelogJsonContext : JsonSerializerContext;
