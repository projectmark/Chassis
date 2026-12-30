// Copyright (c) __YEAR__ __AUTHOR__ — GPL-3.0-or-later

using Microsoft.UI.Text;
using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Controls;
using Microsoft.UI.Xaml.Media;
using Microsoft.UI.Xaml.Shapes;
using Windows.ApplicationModel.DataTransfer;
using __APP_NAME__.Models;
using __APP_NAME__.Services;

namespace __APP_NAME__.Views;

public sealed partial class KnowledgeChangelogPage : Page
{
    private readonly FaqDocument _faq;
    private readonly ChangelogDocument _changelog;
    private string _selectedCategory = "Alle";
    private bool _showingChangelog;
    private FaqArticle? _selectedArticle;

    public KnowledgeChangelogPage()
    {
        InitializeComponent();

        _faq = App.Content.GetFaq();
        _changelog = App.Content.GetChangelog();

        Loaded += OnPageLoaded;
        ActualThemeChanged += (_, _) => RefreshThemeDependentVisuals();
    }

    private void OnPageLoaded(object sender, RoutedEventArgs e)
    {
        if (_faq.Categories.Count > 0)
        {
            _selectedCategory = _faq.Categories[0];
        }

        BuildCategoryFilters();
        ApplyFaqFilter();
        BuildChangelogTimeline();
        SetActiveMode(showChangelog: _showingChangelog);
    }

    private void RefreshThemeDependentVisuals()
    {
        UpdateModeButtons();
        BuildCategoryFilters();
        BuildChangelogTimeline();
    }

    private void SetActiveMode(bool showChangelog)
    {
        _showingChangelog = showChangelog;
        KnowledgeView.Visibility = showChangelog ? Visibility.Collapsed : Visibility.Visible;
        ChangelogView.Visibility = showChangelog ? Visibility.Visible : Visibility.Collapsed;
        UpdateModeButtons();
    }

    private void UpdateModeButtons()
    {
        StyleSegmentButton(KnowledgeTabButton, !_showingChangelog);
        StyleSegmentButton(ChangelogTabButton, _showingChangelog);
    }

    private void StyleSegmentButton(Button button, bool isActive)
    {
        if (isActive)
        {
            button.Background = ThemeService.GetThemeBrush(this, "ChassisActivePillBackgroundBrush");
            button.BorderBrush = ThemeService.GetThemeBrush(this, "ChassisActivePillBorderBrush");
            button.Foreground = ThemeService.GetThemeBrush(this, "ChassisActivePillForegroundBrush");
            button.FontWeight = FontWeights.SemiBold;
        }
        else
        {
            button.Background = ThemeService.GetThemeBrush(this, "ChassisPillBackgroundBrush");
            button.BorderBrush = ThemeService.GetThemeBrush(this, "ChassisPillBorderBrush");
            button.ClearValue(Control.ForegroundProperty);
            button.FontWeight = FontWeights.Normal;
        }
    }

    private void BuildCategoryFilters()
    {
        CategoryFilterPanel.Children.Clear();

        var categories = _faq.Categories.Count > 0
            ? _faq.Categories
            : ["Alle"];

        foreach (string category in categories)
        {
            var pill = new Button
            {
                Content = category,
                CornerRadius = new CornerRadius(16),
                Padding = new Thickness(12, 4, 12, 4),
                MinHeight = 32,
                FontSize = 12,
                Tag = category
            };

            StyleSegmentButton(pill, string.Equals(category, _selectedCategory, StringComparison.OrdinalIgnoreCase));
            pill.Click += (_, _) =>
            {
                _selectedCategory = category;
                BuildCategoryFilters();
                ApplyFaqFilter();
            };

            CategoryFilterPanel.Children.Add(pill);
        }
    }

    private void ApplyFaqFilter()
    {
        string query = (FaqSearchBox.Text ?? string.Empty).Trim();

        var filtered = _faq.Articles.Where(article =>
        {
            bool categoryOk = string.Equals(_selectedCategory, "Alle", StringComparison.OrdinalIgnoreCase)
                || string.Equals(_selectedCategory, "All", StringComparison.OrdinalIgnoreCase)
                || string.Equals(article.Category, _selectedCategory, StringComparison.OrdinalIgnoreCase);

            if (!categoryOk)
            {
                return false;
            }

            if (string.IsNullOrEmpty(query))
            {
                return true;
            }

            return article.Title.Contains(query, StringComparison.OrdinalIgnoreCase)
                || article.Summary.Contains(query, StringComparison.OrdinalIgnoreCase)
                || article.Body.Contains(query, StringComparison.OrdinalIgnoreCase)
                || article.Category.Contains(query, StringComparison.OrdinalIgnoreCase);
        }).ToList();

        ArticlesListView.ItemsSource = filtered;
        EmptyFaqHint.Visibility = filtered.Count == 0 ? Visibility.Visible : Visibility.Collapsed;

        if (filtered.Count > 0)
        {
            var next = _selectedArticle is not null && filtered.Contains(_selectedArticle)
                ? _selectedArticle
                : filtered[0];

            ArticlesListView.SelectedItem = next;
            ShowArticle(next);
        }
        else
        {
            _selectedArticle = null;
            ArticleDetailPanel.Visibility = Visibility.Collapsed;
        }
    }

    private void ShowArticle(FaqArticle article)
    {
        _selectedArticle = article;
        ArticleDetailPanel.Visibility = Visibility.Visible;

        ArticleCategoryText.Text = article.Category;
        ArticleTitleText.Text = article.Title;
        ArticleSummaryText.Text = article.Summary;
        ArticleBodyText.Text = article.Body;

        if (article.HasReference)
        {
            ArticleReferenceLabel.Text = string.IsNullOrWhiteSpace(article.ReferenceLabel)
                ? "Referentie"
                : article.ReferenceLabel;
            ArticleReferenceValue.Text = article.ReferenceValue;
            CopyReferenceButtonText.Text = "Kopieer";
            ArticleReferenceBox.Visibility = Visibility.Visible;
        }
        else
        {
            ArticleReferenceBox.Visibility = Visibility.Collapsed;
        }
    }

    private void BuildChangelogTimeline()
    {
        ChangelogTimelinePanel.Children.Clear();

        for (int i = 0; i < _changelog.Releases.Count; i++)
        {
            var release = _changelog.Releases[i];
            bool isLast = i == _changelog.Releases.Count - 1;

            var row = new Grid
            {
                ColumnDefinitions =
                {
                    new ColumnDefinition { Width = new GridLength(28) },
                    new ColumnDefinition { Width = new GridLength(1, GridUnitType.Star) }
                }
            };

            // Linker tijdlijnkolom (bolletje + verticale lijn)
            var rail = new Grid
            {
                RowDefinitions =
                {
                    new RowDefinition { Height = GridLength.Auto },
                    new RowDefinition { Height = new GridLength(1, GridUnitType.Star) }
                },
                Margin = new Thickness(0, 12, 0, 0)
            };

            var dot = new Ellipse
            {
                Width = 8,
                Height = 8,
                HorizontalAlignment = HorizontalAlignment.Center,
                Fill = release.IsCurrent
                    ? ThemeService.GetThemeBrush(this, "ChassisAccentBrush")
                    : ThemeService.GetThemeBrush(this, "ChassisTimelineDotIdleBrush")
            };
            Grid.SetRow(dot, 0);
            rail.Children.Add(dot);

            if (!isLast)
            {
                var line = new Rectangle
                {
                    Width = 2,
                    HorizontalAlignment = HorizontalAlignment.Center,
                    Margin = new Thickness(0, 8, 0, -24),
                    Fill = ThemeService.GetThemeBrush(this, "ChassisTimelineLineBrush")
                };
                Grid.SetRow(line, 1);
                rail.Children.Add(line);
            }

            Grid.SetColumn(rail, 0);
            row.Children.Add(rail);

            // Rechter releasekaart
            var card = new Border
            {
                Background = ThemeService.GetThemeBrush(this, "ChassisCardBackgroundBrush"),
                BorderBrush = ThemeService.GetThemeBrush(this, "ChassisCardBorderBrush"),
                BorderThickness = new Thickness(1),
                CornerRadius = new CornerRadius(8),
                Padding = new Thickness(20)
            };

            var cardContent = new StackPanel { Spacing = 12 };

            // Kopregel: versie + optionele 'Huidige Release'-badge + datum
            var header = new StackPanel
            {
                Orientation = Orientation.Horizontal,
                Spacing = 12,
                VerticalAlignment = VerticalAlignment.Center
            };

            string versionText = release.Version.StartsWith('v') ? release.Version : $"v{release.Version}";
            var versionTextBlock = new TextBlock
            {
                Text = versionText,
                VerticalAlignment = VerticalAlignment.Center
            };
            if (Application.Current.Resources.TryGetValue("SubtitleTextBlockStyle", out object? subtitleStyleObj)
                && subtitleStyleObj is Style subtitleStyle)
            {
                versionTextBlock.Style = subtitleStyle;
            }
            else
            {
                versionTextBlock.FontSize = 20;
                versionTextBlock.FontWeight = FontWeights.SemiBold;
            }
            header.Children.Add(versionTextBlock);

            if (release.IsCurrent)
            {
                header.Children.Add(new Border
                {
                    Background = ThemeService.GetThemeBrush(this, "ChassisActivePillBackgroundBrush"),
                    BorderBrush = ThemeService.GetThemeBrush(this, "ChassisActivePillBorderBrush"),
                    BorderThickness = new Thickness(1),
                    CornerRadius = new CornerRadius(12),
                    Padding = new Thickness(8, 4, 8, 4),
                    VerticalAlignment = VerticalAlignment.Center,
                    Child = new TextBlock
                    {
                        Text = "Huidige Release",
                        FontSize = 12,
                        FontWeight = FontWeights.SemiBold,
                        Foreground = ThemeService.GetThemeBrush(this, "ChassisActivePillForegroundBrush")
                    }
                });
            }

            header.Children.Add(new TextBlock
            {
                Text = release.Date,
                FontSize = 12,
                Foreground = ThemeService.GetThemeBrush(this, "TextFillColorSecondaryBrush"),
                VerticalAlignment = VerticalAlignment.Center
            });

            cardContent.Children.Add(header);

            // Items met gekleurde categorie-tags (Toegevoegd / Gewijzigd / Opgelost)
            var itemsPanel = new StackPanel { Spacing = 8 };
            foreach (var item in release.Items)
            {
                var itemGrid = new Grid
                {
                    ColumnDefinitions =
                    {
                        new ColumnDefinition { Width = new GridLength(96) },
                        new ColumnDefinition { Width = new GridLength(1, GridUnitType.Star) }
                    },
                    ColumnSpacing = 12
                };

                var (fgKey, borderKey, bgKey) = ResolveCategoryBrushes(item.Category);
                var tagBadge = new Border
                {
                    Background = ThemeService.GetThemeBrush(this, bgKey),
                    BorderBrush = ThemeService.GetThemeBrush(this, borderKey),
                    BorderThickness = new Thickness(1),
                    CornerRadius = new CornerRadius(4),
                    Padding = new Thickness(8, 4, 8, 4),
                    HorizontalAlignment = HorizontalAlignment.Left,
                    VerticalAlignment = VerticalAlignment.Top,
                    Child = new TextBlock
                    {
                        Text = item.Category,
                        FontSize = 12,
                        FontWeight = FontWeights.SemiBold,
                        Foreground = ThemeService.GetThemeBrush(this, fgKey)
                    }
                };
                Grid.SetColumn(tagBadge, 0);
                itemGrid.Children.Add(tagBadge);

                var description = new TextBlock
                {
                    Text = item.Text,
                    FontSize = 14,
                    LineHeight = 20,
                    TextWrapping = TextWrapping.Wrap,
                    VerticalAlignment = VerticalAlignment.Center
                };
                Grid.SetColumn(description, 1);
                itemGrid.Children.Add(description);

                itemsPanel.Children.Add(itemGrid);
            }

            cardContent.Children.Add(itemsPanel);
            card.Child = cardContent;

            Grid.SetColumn(card, 1);
            row.Children.Add(card);

            ChangelogTimelinePanel.Children.Add(row);
        }
    }

    private static (string fg, string border, string bg) ResolveCategoryBrushes(string category)
    {
        return category.Trim().ToLowerInvariant() switch
        {
            "toegevoegd" or "added" => ("TagAddedForegroundBrush", "TagAddedBorderBrush", "TagAddedBackgroundBrush"),
            "opgelost" or "fixed" => ("TagFixedForegroundBrush", "TagFixedBorderBrush", "TagFixedBackgroundBrush"),
            _ => ("TagChangedForegroundBrush", "TagChangedBorderBrush", "TagChangedBackgroundBrush")
        };
    }

    private void OnKnowledgeTabClick(object sender, RoutedEventArgs e) => SetActiveMode(showChangelog: false);
    private void OnChangelogTabClick(object sender, RoutedEventArgs e) => SetActiveMode(showChangelog: true);
    private void OnSearchTextChanged(object sender, TextChangedEventArgs e) => ApplyFaqFilter();

    private void OnArticleSelectionChanged(object sender, SelectionChangedEventArgs e)
    {
        if (ArticlesListView.SelectedItem is FaqArticle article)
        {
            ShowArticle(article);
        }
    }

    private async void OnCopyReferenceClick(object sender, RoutedEventArgs e)
    {
        if (_selectedArticle is null || string.IsNullOrWhiteSpace(_selectedArticle.ReferenceValue))
        {
            return;
        }

        var package = new DataPackage();
        package.SetText(_selectedArticle.ReferenceValue);
        Clipboard.SetContent(package);

        CopyReferenceButtonText.Text = "Gekopieerd!";
        await Task.Delay(1600);
        CopyReferenceButtonText.Text = "Kopieer";
    }
}
