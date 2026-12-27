// Copyright (c) __YEAR__ __AUTHOR__ — GPL-3.0-or-later

using System.Text.Json;
using __APP_NAME__.Models;

namespace __APP_NAME__.Services;

public sealed class ContentService
{
    private ChangelogDocument? _changelog;
    private FaqDocument? _faq;

    public ChangelogDocument GetChangelog()
    {
        if (_changelog is not null)
        {
            return _changelog;
        }

        try
        {
            if (File.Exists(AppPaths.ChangelogFilePath))
            {
                string json = File.ReadAllText(AppPaths.ChangelogFilePath);
                _changelog = JsonSerializer.Deserialize(json, ChangelogJsonContext.Default.ChangelogDocument);
            }
        }
        catch
        {
            _changelog = null;
        }

        return _changelog ??= new ChangelogDocument();
    }

    public FaqDocument GetFaq()
    {
        if (_faq is not null)
        {
            return _faq;
        }

        try
        {
            if (File.Exists(AppPaths.FaqFilePath))
            {
                string json = File.ReadAllText(AppPaths.FaqFilePath);
                _faq = JsonSerializer.Deserialize(json, FaqJsonContext.Default.FaqDocument);
            }
        }
        catch
        {
            _faq = null;
        }

        return _faq ??= new FaqDocument();
    }
}
