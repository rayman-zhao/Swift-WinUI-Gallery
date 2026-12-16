import ControlsModule
import RsUI
import UWP
import WinUI
import WindowsFoundation

/// 示例用的是原生 ItemsView，不是 RsUI 里改进过的同名控件。
private typealias ItemsView = WinUI.ItemsView

/// Iconography 的示例，对应上游 Samples/Iconography/IconographyPage.xaml。上游这一页没有 ControlExample：搜索框、图标网格和侧栏
/// 直接排在页面上，这一页自己滚动，示例撑满页面。图标表上游放在 IconsData.json 里，这里原样带进资源包。
/// 上游用 x:Bind 把图标数据绑到模板和侧栏，这里在代码里赋值；上游的标签列表是 ItemsView 加 Community Toolkit 的 WrapLayout，
/// WinUI 没有按内容宽度折行的布局，这里量出每个标签的宽度后排进几行 StackPanel。侧栏里上游的两段 C# 代码换成 Swift 写法。
/// TODO: 上游筛选后用 UIHelper.AnnounceActionForAccessibility 向屏幕阅读器播报找到的图标数（"N icons found." / "No icons found."）；
/// 这里没有播报（投影有 `AutomationPeer.raiseNotificationEvent`）。
enum IconographySample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [page()]
    }

    /// 侧栏里随选中图标变化的元素。
    private typealias SidePanel = (
        glyph: FontIcon, note: StackPanel, name: TextBlock, textGlyph: TextBlock, codeGlyph: TextBlock, fontIconXAML: TextBlock,
        fontIconSwift: TextBlock, symbolRows: StackPanel, symbolXAML: TextBlock, symbolSwift: TextBlock, tags: ContentPresenter,
        noTags: TextBlock, search: AutoSuggestBox
    )

    private static func page() -> ControlExample {
        ControlExample(
            header: "",
            xaml: """
                <Grid RowDefinitions="Auto,*" RowSpacing="8">
                    <AutoSuggestBox Name="IconsAutoSuggestBox" MinWidth="304" MaxWidth="320" HorizontalAlignment="Left" Margin="0,16,0,0"
                                    PlaceholderText="Search icons by name, code, or tags" QueryIcon="Find"/>
                    <Grid Grid.Row="1" Background="{ThemeResource SolidBackgroundFillColorBaseBrush}" BorderBrush="{ThemeResource CardStrokeColorDefaultBrush}"
                          BorderThickness="1" CornerRadius="{StaticResource OverlayCornerRadius}" ColumnDefinitions="*,334">
                        <ItemsView Name="IconsItemsView" MinWidth="100" Padding="16" TabFocusNavigation="Once">
                            <ItemsView.Layout>
                                <UniformGridLayout MinColumnSpacing="8" MinRowSpacing="8" Orientation="Horizontal"/>
                            </ItemsView.Layout>
                            <ItemsView.ItemTemplate>
                                <DataTemplate>
                                    <ItemContainer Width="96" Height="96" CornerRadius="{StaticResource ControlCornerRadius}">
                                        <Grid Background="{ThemeResource CardBackgroundFillColorDefaultBrush}" BorderBrush="{ThemeResource CardStrokeColorDefaultBrush}"
                                              BorderThickness="1" CornerRadius="{StaticResource ControlCornerRadius}">
                                            <Viewbox Width="28" Height="28" Margin="0,0,0,16">
                                                <FontIcon Name="IconGlyph" FontFamily="{StaticResource SymbolThemeFontFamily}"/>
                                            </Viewbox>
                                            <TextBlock Name="IconName" Margin="8,0,8,8" HorizontalAlignment="Center" VerticalAlignment="Bottom"
                                                       Foreground="{ThemeResource TextFillColorSecondaryBrush}" Style="{StaticResource CaptionTextBlockStyle}"
                                                       TextTrimming="CharacterEllipsis" TextWrapping="NoWrap"/>
                                        </Grid>
                                    </ItemContainer>
                                </DataTemplate>
                            </ItemsView.ItemTemplate>
                        </ItemsView>
                        <Grid Name="SidePanel" Grid.Column="1" Visibility="Collapsed" Background="{ThemeResource CardBackgroundFillColorDefaultBrush}"
                              BorderBrush="{ThemeResource DividerStrokeColorDefaultBrush}" BorderThickness="1,0,0,0" CornerRadius="0,8,8,0">
                            <ScrollViewer>
                                <StackPanel Margin="16,16,8,16" Spacing="2">
                                    <Grid Margin="0,0,0,24" ColumnDefinitions="Auto,*">
                                        <Border Margin="0,0,8,0" Padding="8" HorizontalAlignment="Left" Background="{ThemeResource ControlFillColorDefaultBrush}"
                                                BorderBrush="{ThemeResource ControlStrokeColorDefaultBrush}" BorderThickness="1" CornerRadius="{StaticResource ControlCornerRadius}">
                                            <FontIcon Name="SelectedIconGlyph" FontFamily="{StaticResource SymbolThemeFontFamily}" FontSize="48"/>
                                        </Border>
                                        <StackPanel Name="FluentOnlyNote" Grid.Column="1" Margin="0,4,0,0" Spacing="8" VerticalAlignment="Top"
                                                    ToolTipService.ToolTip="This icon is only available in Segoe Fluent Icons (the default icon font on Windows 11). On Windows 10, Segoe MDL2 Assets is used by default, so the icon may not appear unless Segoe Fluent Icons is installed.">
                                            <FontIcon FontSize="12" VerticalAlignment="Center" Foreground="{ThemeResource SystemFillColorCautionBrush}" Glyph="&#xE7BA;"/>
                                            <TextBlock FontSize="12" VerticalAlignment="Center" TextWrapping="Wrap" Foreground="{ThemeResource SystemFillColorCautionBrush}" Text="Only supported in Segoe Fluent Icons"/>
                                        </StackPanel>
                                    </Grid>
                                    <TextBlock Foreground="{ThemeResource TextFillColorSecondaryBrush}" Style="{StaticResource CaptionTextBlockStyle}" Text="Icon name"/>
                                    <Grid Margin="0,0,0,8" ColumnDefinitions="*,Auto">
                                        <TextBlock Name="IconNameValue" MinHeight="32" VerticalAlignment="Center" FontFamily="Consolas, Cascadia Code" IsTextSelectionEnabled="True" TextWrapping="Wrap"/>
                                        <Button Name="CopyIconName" Grid.Column="1" Margin="0,0,8,0" Padding="6" HorizontalAlignment="Right" VerticalAlignment="Top" FontFamily="{ThemeResource SymbolThemeFontFamily}"
                                            AutomationProperties.Name="Copy to clipboard" ToolTipService.ToolTip="Copy to clipboard">
                                            <FontIcon FontSize="16" Glyph="&#xE8C8;"/>
                                        </Button>
                                    </Grid>
                                    <TextBlock Foreground="{ThemeResource TextFillColorSecondaryBrush}" Style="{StaticResource CaptionTextBlockStyle}" Text="Text glyph"/>
                                    <Grid Margin="0,0,0,8" ColumnDefinitions="*,Auto">
                                        <TextBlock Name="TextGlyphValue" MinHeight="32" VerticalAlignment="Center" FontFamily="Consolas, Cascadia Code" IsTextSelectionEnabled="True" TextWrapping="Wrap"/>
                                        <Button Name="CopyTextGlyph" Grid.Column="1" Margin="0,0,8,0" Padding="6" HorizontalAlignment="Right" VerticalAlignment="Top" FontFamily="{ThemeResource SymbolThemeFontFamily}"
                                            AutomationProperties.Name="Copy to clipboard" ToolTipService.ToolTip="Copy to clipboard">
                                            <FontIcon FontSize="16" Glyph="&#xE8C8;"/>
                                        </Button>
                                    </Grid>
                                    <TextBlock Foreground="{ThemeResource TextFillColorSecondaryBrush}" Style="{StaticResource CaptionTextBlockStyle}" Text="Code glyph"/>
                                    <Grid Margin="0,0,0,8" ColumnDefinitions="*,Auto">
                                        <TextBlock Name="CodeGlyphValue" MinHeight="32" VerticalAlignment="Center" FontFamily="Consolas, Cascadia Code" IsTextSelectionEnabled="True" TextWrapping="Wrap"/>
                                        <Button Name="CopyCodeGlyph" Grid.Column="1" Margin="0,0,8,0" Padding="6" HorizontalAlignment="Right" VerticalAlignment="Top" FontFamily="{ThemeResource SymbolThemeFontFamily}"
                                            AutomationProperties.Name="Copy to clipboard" ToolTipService.ToolTip="Copy to clipboard">
                                            <FontIcon FontSize="16" Glyph="&#xE8C8;"/>
                                        </Button>
                                    </Grid>
                                    <TextBlock Foreground="{ThemeResource TextFillColorSecondaryBrush}" Style="{StaticResource CaptionTextBlockStyle}" Text="FontIcon XAML"/>
                                    <Grid Margin="0,0,0,8" ColumnDefinitions="*,Auto">
                                        <TextBlock Name="FontIconXAMLValue" MinHeight="32" VerticalAlignment="Center" FontFamily="Consolas, Cascadia Code" IsTextSelectionEnabled="True" TextWrapping="Wrap"/>
                                        <Button Name="CopyFontIconXAML" Grid.Column="1" Margin="0,0,8,0" Padding="6" HorizontalAlignment="Right" VerticalAlignment="Top" FontFamily="{ThemeResource SymbolThemeFontFamily}"
                                            AutomationProperties.Name="Copy to clipboard" ToolTipService.ToolTip="Copy to clipboard">
                                            <FontIcon FontSize="16" Glyph="&#xE8C8;"/>
                                        </Button>
                                    </Grid>
                                    <TextBlock Foreground="{ThemeResource TextFillColorSecondaryBrush}" Style="{StaticResource CaptionTextBlockStyle}" Text="FontIcon Swift"/>
                                    <Grid Margin="0,0,0,8" ColumnDefinitions="*,Auto">
                                        <TextBlock Name="FontIconSwiftValue" MinHeight="32" VerticalAlignment="Center" FontFamily="Consolas, Cascadia Code" IsTextSelectionEnabled="True" TextWrapping="Wrap"/>
                                        <Button Name="CopyFontIconSwift" Grid.Column="1" Margin="0,0,8,0" Padding="6" HorizontalAlignment="Right" VerticalAlignment="Top" FontFamily="{ThemeResource SymbolThemeFontFamily}"
                                            AutomationProperties.Name="Copy to clipboard" ToolTipService.ToolTip="Copy to clipboard">
                                            <FontIcon FontSize="16" Glyph="&#xE8C8;"/>
                                        </Button>
                                    </Grid>
                                    <StackPanel Name="SymbolRows" Spacing="2">
                                        <TextBlock Foreground="{ThemeResource TextFillColorSecondaryBrush}" Style="{StaticResource CaptionTextBlockStyle}" Text="SymbolIcon XAML"/>
                                        <Grid Margin="0,0,0,8" ColumnDefinitions="*,Auto">
                                            <TextBlock Name="SymbolXAMLValue" MinHeight="32" VerticalAlignment="Center" FontFamily="Consolas, Cascadia Code" IsTextSelectionEnabled="True" TextWrapping="Wrap"/>
                                            <Button Name="CopySymbolXAML" Grid.Column="1" Margin="0,0,8,0" Padding="6" HorizontalAlignment="Right" VerticalAlignment="Top" FontFamily="{ThemeResource SymbolThemeFontFamily}"
                                            AutomationProperties.Name="Copy to clipboard" ToolTipService.ToolTip="Copy to clipboard">
                                                <FontIcon FontSize="16" Glyph="&#xE8C8;"/>
                                            </Button>
                                        </Grid>
                                        <TextBlock Foreground="{ThemeResource TextFillColorSecondaryBrush}" Style="{StaticResource CaptionTextBlockStyle}" Text="SymbolIcon Swift"/>
                                        <Grid Margin="0,0,0,8" ColumnDefinitions="*,Auto">
                                            <TextBlock Name="SymbolSwiftValue" MinHeight="32" VerticalAlignment="Center" FontFamily="Consolas, Cascadia Code" IsTextSelectionEnabled="True" TextWrapping="Wrap"/>
                                            <Button Name="CopySymbolSwift" Grid.Column="1" Margin="0,0,8,0" Padding="6" HorizontalAlignment="Right" VerticalAlignment="Top" FontFamily="{ThemeResource SymbolThemeFontFamily}"
                                            AutomationProperties.Name="Copy to clipboard" ToolTipService.ToolTip="Copy to clipboard">
                                                <FontIcon FontSize="16" Glyph="&#xE8C8;"/>
                                            </Button>
                                        </Grid>
                                    </StackPanel>
                                    <TextBlock Name="TagsLabel" Margin="0,4,0,0" Foreground="{ThemeResource TextFillColorSecondaryBrush}" Style="{StaticResource CaptionTextBlockStyle}" Text="Tags"/>
                                    <ContentPresenter Name="Tags" Margin="0,8,0,4"/>
                                    <TextBlock Name="NoTagsTextBlock" Margin="0,4,0,0" Text="No tags available."/>
                                </StackPanel>
                            </ScrollViewer>
                        </Grid>
                    </Grid>
                </Grid>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! Grid
                let iconsItemsView = try root.findName("IconsItemsView") as! ItemsView
                let searchBox = try root.findName("IconsAutoSuggestBox") as! AutoSuggestBox

                // ItemsView has no per-item preparation event; the ItemsRepeater inside it has
                _ = try? iconsItemsView.applyTemplate()
                let repeater = iconsItemsView.scrollView?.content as! ItemsRepeater
                repeater.prepareElements { item, element in
                    let icon = item as! IconData
                    (try? element.findName("IconGlyph") as? FontIcon)?.glyph = icon.character
                    (try? element.findName("IconName") as? TextBlock)?.text = icon.name
                }

                iconsItemsView.selectionChanged.addHandler { sender, _ in
                    // showIcon fills the side panel with the selected icon's glyph, name, code and tags
                    showIcon(sender?.selectedItem as? IconData)
                }

                // Every space-separated term must occur in the code, the name or one of the tags
                searchBox.textChanged.addHandler { sender, _ in
                    let terms = (sender?.text ?? "").split(separator: " ")
                    let matches = IconData.all.filter { icon in
                        terms.allSatisfy { term in
                            icon.code.localizedCaseInsensitiveContains(term) || icon.name.localizedCaseInsensitiveContains(term)
                                || icon.tags.contains { $0.localizedCaseInsensitiveContains(term) }
                        }
                    }
                    iconsItemsView.itemsSource = items(matches)
                    try? iconsItemsView.select(0)
                    showIcon(matches.first)
                }

                // At first, like upstream's Loaded handler
                iconsItemsView.itemsSource = items(IconData.all)
                try? iconsItemsView.select(0)
                showIcon(IconData.all.first)
                """,
            stretches: true,
            fillsPage: true,
            selfScrolling: true,
            wire: { root in
                let iconsItemsView = try root.findName("IconsItemsView") as! ItemsView
                let searchBox = try root.findName("IconsAutoSuggestBox") as! AutoSuggestBox
                let sidePanel = try root.findName("SidePanel") as! Grid
                let panel = SidePanel(
                    glyph: try root.findName("SelectedIconGlyph") as! FontIcon,
                    note: try root.findName("FluentOnlyNote") as! StackPanel,
                    name: try root.findName("IconNameValue") as! TextBlock,
                    textGlyph: try root.findName("TextGlyphValue") as! TextBlock,
                    codeGlyph: try root.findName("CodeGlyphValue") as! TextBlock,
                    fontIconXAML: try root.findName("FontIconXAMLValue") as! TextBlock,
                    fontIconSwift: try root.findName("FontIconSwiftValue") as! TextBlock,
                    symbolRows: try root.findName("SymbolRows") as! StackPanel,
                    symbolXAML: try root.findName("SymbolXAMLValue") as! TextBlock,
                    symbolSwift: try root.findName("SymbolSwiftValue") as! TextBlock,
                    tags: try root.findName("Tags") as! ContentPresenter,
                    noTags: try root.findName("NoTagsTextBlock") as! TextBlock,
                    search: searchBox)

                // ItemsView 没有逐项的准备事件，内部的 ItemsRepeater 有（同 ItemsView 页）
                _ = try? iconsItemsView.applyTemplate()
                let repeater = iconsItemsView.scrollView?.content as! ItemsRepeater
                repeater.prepareElements { item, element in
                    guard let item = item as? IconData else { return }
                    (try? element.findName("IconGlyph") as? FontIcon)?.glyph = item.character
                    (try? element.findName("IconName") as? TextBlock)?.text = item.name
                    try? AutomationProperties.setName(element, item.name)
                    try? ToolTipService.setToolTip(element, item.name)
                }

                iconsItemsView.selectionChanged.addHandler { sender, _ in
                    showIcon(sender?.selectedItem as? IconData, in: panel)
                }

                searchBox.textChanged.addHandler { sender, _ in
                    let matches = filter((sender?.text ?? ""))
                    iconsItemsView.itemsSource = items(matches)
                    try? iconsItemsView.select(0)
                    showIcon(matches.first, in: panel)
                }

                // 侧栏的复制按钮复制各自旁边那段代码
                let values = [panel.name, panel.textGlyph, panel.codeGlyph, panel.fontIconXAML, panel.fontIconSwift, panel.symbolXAML, panel.symbolSwift]
                let buttons = try [
                    "CopyIconName", "CopyTextGlyph", "CopyCodeGlyph", "CopyFontIconXAML", "CopyFontIconSwift", "CopySymbolXAML", "CopySymbolSwift",
                ].map {
                    try root.findName($0) as! Button
                }
                for (button, value) in zip(buttons, values) {
                    button.click.addHandler { _, _ in
                        let package = DataPackage()
                        try? package.setText(value.text)
                        try? Clipboard.setContent(package)
                    }
                }

                let tagsLabel: TextBlock = try root.findName("TagsLabel") as! TextBlock
                try? AutomationProperties.setLabeledBy(panel.tags, tagsLabel)

                // 同上游在 Loaded 里：先显示全部图标并选中第一个
                iconsItemsView.itemsSource = items(IconData.all)
                try? iconsItemsView.select(0)
                showIcon(IconData.all.first, in: panel)
                sidePanel.visibility = .visible
            })
    }

    /// 上游的 Filter：空格分开的每个词都要出现在代码、名字或某个标签里（不分大小写）。
    private static func filter(_ text: String) -> [IconData] {
        let terms = text.split(separator: " ")
        return IconData.all.filter { icon in
            terms.allSatisfy { term in
                icon.code.localizedCaseInsensitiveContains(term) || icon.name.localizedCaseInsensitiveContains(term)
                    || icon.tags.contains { $0.localizedCaseInsensitiveContains(term) }
            }
        }
    }

    /// 标签行的可用宽度：上游侧栏的 334 减去左边框和 StackPanel 的左右边距（16 + 8）。
    private static let tagRowWidth: Float = 309

    /// 选中的图标的标签，按宽度排成几行；点一个标签就用它搜索（同上游的 TagsItemsView_ItemInvoked）。
    private static func tagRows(_ tags: [String], search: AutoSuggestBox) -> StackPanel {
        let rows = StackPanel()
        rows.spacing = 4
        var row: StackPanel?
        var used: Float = 0
        for tag in tags {
            let chip: Button = App.context.requireXaml(withString: tagChipXAML(tag))
            _ = try? chip.measure(Size(width: tagRowWidth, height: .infinity))
            let width = chip.desiredSize.width
            if row == nil || used + width > tagRowWidth {
                let next = StackPanel()
                next.orientation = .horizontal
                next.spacing = 4
                rows.children.append(next)
                row = next
                used = 0
            }
            row?.children.append(chip)
            used += width + 4
            chip.click.addHandler { _, _ in search.text = tag }
        }
        return rows
    }

    /// 一个标签的按钮，同上游的标签项：圆角 12 的细边框小块。
    private static func tagChipXAML(_ tag: String) -> String {
        """
        <Button xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Padding="8,2" MinHeight="24" VerticalAlignment="Top" CornerRadius="12"
                Background="{ThemeResource CardBackgroundFillColorDefaultBrush}" BorderBrush="{ThemeResource CardStrokeColorDefaultBrush}"
                AutomationProperties.Name="\(xamlAttribute(tag))">
            <TextBlock VerticalAlignment="Center" Foreground="{ThemeResource TextFillColorSecondaryBrush}" Style="{StaticResource CaptionTextBlockStyle}" Text="\(xamlAttribute(tag))"/>
        </Button>
        """
    }

    private static func showIcon(_ icon: IconData?, in panel: SidePanel) {
        guard let icon else { return }
        panel.glyph.glyph = icon.character
        panel.note.visibility = icon.isSegoeFluentOnly ? .visible : .collapsed
        panel.name.text = icon.name
        panel.textGlyph.text = icon.textGlyph
        panel.codeGlyph.text = icon.codeGlyph
        panel.fontIconXAML.text = "<FontIcon Glyph=\"\(icon.textGlyph)\" />"
        panel.fontIconSwift.text = "let icon = FontIcon()\nicon.glyph = \"\(icon.codeGlyph)\""
        // 上游只隐藏两行标题，没有 Symbol 的图标下面留着两块空的代码框；这里标题和代码框一起收起
        panel.symbolRows.visibility = icon.symbolName == nil ? .collapsed : .visible
        if let symbol = icon.symbolName {
            panel.symbolXAML.text = "<SymbolIcon Symbol=\"\(symbol)\" />"
            let property = symbol.prefix(1).lowercased() + symbol.dropFirst()
            panel.symbolSwift.text = "let icon = SymbolIcon()\nicon.symbol = .\(property)"
        }
        let hasTags = !icon.tags.isEmpty
        panel.tags.visibility = hasTags ? .visible : .collapsed
        panel.noTags.visibility = hasTags ? .collapsed : .visible
        panel.tags.content = tagRows(icon.tags, search: panel.search)
    }
}
