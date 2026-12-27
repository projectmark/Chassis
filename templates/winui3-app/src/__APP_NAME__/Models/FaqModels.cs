// Copyright (c) __YEAR__ __AUTHOR__ — GPL-3.0-or-later

using System.Text.Json.Serialization;

namespace __APP_NAME__.Models;

public sealed class FaqDocument
{
    public List<string> Categories { get; set; } = [];
    public List<FaqArticle> Articles { get; set; } = [];
}

public sealed class FaqArticle
{
    public string Id { get; set; } = string.Empty;
    public string Title { get; set; } = string.Empty;
    public string Category { get; set; } = "Algemeen";
    public string Summary { get; set; } = string.Empty;
    public string Body { get; set; } = string.Empty;
    public string? ReferenceLabel { get; set; }
    public string? ReferenceValue { get; set; }

    [JsonIgnore]
    public bool HasReference => !string.IsNullOrWhiteSpace(ReferenceValue);
}

[JsonSourceGenerationOptions(
    PropertyNameCaseInsensitive = true,
    PropertyNamingPolicy = JsonKnownNamingPolicy.CamelCase)]
[JsonSerializable(typeof(FaqDocument))]
internal sealed partial class FaqJsonContext : JsonSerializerContext;
