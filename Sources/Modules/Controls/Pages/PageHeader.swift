import Foundation
import RsUI
import UWP
import WinUI
import WindowsFoundation

let winuiSourceURL = URL(string: "https://github.com/microsoft/microsoft-ui-xaml/tree/main/controls/dev")!
let gallerySourceURL = URL(string: "https://github.com/rayman-zhao/Swift-WinUI-Gallery")!

/// 控件页面的页头，对应上游的 PageHeader：标题与 API 详情、文档和源码下拉，
/// 右侧是示例主题、复制链接、收藏。
final class PageHeader {
    let root: Grid

    /// 点主题按钮时调用；示例的新主题由页面决定并应用。
    var onToggleTheme: (() -> Void)?

    init(item: ControlItem) {
        var isFavorite = Favorites.current.ids.contains(item.id)
        root = App.context.requireXaml(
            withString: xaml(isFavorite: isFavorite),
            trTable: "ControlsModule")

        let title: TextBlock = root.requireElement("Title")
        title.text = item.localizedTitle

        let apiDetailsButton: Button = root.requireElement("ApiDetailsButton")
        apiDetailsButton.visibility = (item.apiNamespace == nil && item.baseClasses.isEmpty) ? .collapsed : .visible
        let namespacePanel: StackPanel = root.requireElement("NamespacePanel")
        let namespaceSeparator: FrameworkElement = root.requireElement("NamespaceSeparator")
        if let apiNamespace = item.apiNamespace {
            let namespace: TextBlock = root.requireElement("Namespace")
            namespace.text = apiNamespace
        } else {
            namespacePanel.visibility = .collapsed
            namespaceSeparator.visibility = .collapsed
        }
        let inheritancePanel: StackPanel = root.requireElement("InheritancePanel")
        if item.baseClasses.isEmpty {
            inheritancePanel.visibility = .collapsed
            namespaceSeparator.visibility = .collapsed
        } else {
            let inheritance: TextBlock = root.requireElement("Inheritance")
            inheritance.text = item.baseClasses.joined(separator: "  ›  ")
        }

        let documentationButton: DropDownButton = root.requireElement("DocumentationButton")
        documentationButton.visibility = item.docs.isEmpty ? .collapsed : .visible
        let documentationPanel: StackPanel = root.requireElement("DocumentationPanel")
        for doc in item.docs {
            documentationPanel.children.append(Self.link(title: doc.title, url: doc.url))
        }

        let controlSourceCaption: TextBlock = root.requireElement("ControlSourceCaption")
        let sampleSourceCaption: TextBlock = root.requireElement("SampleSourceCaption")
        try? ToolTipService.setToolTip(
            controlSourceCaption,
            tr("Source code of %@ in the WinUI repository. For some controls only the XAML file is available")
                .replacingOccurrences(of: "%@", with: item.localizedTitle))
        try? ToolTipService.setToolTip(
            sampleSourceCaption,
            tr("Source code of %@ in the Swift WinUI Gallery repository")
                .replacingOccurrences(of: "%@", with: item.localizedTitle))
        if let sourcePath = item.sourcePath {
            let controlSourceLink: HyperlinkButton = root.requireElement("ControlSourceLink")
            let url = winuiSourceURL.absoluteString + sourcePath
            controlSourceLink.navigateUri = Uri(url)
            try? ToolTipService.setToolTip(controlSourceLink, url)
            let controlSourceTitle: TextBlock = root.requireElement("ControlSourceTitle")
            controlSourceTitle.text = item.localizedTitle
        } else {
            let controlSourcePanel: StackPanel = root.requireElement("ControlSourcePanel")
            controlSourcePanel.visibility = .collapsed
            let controlSourceSeparator: FrameworkElement = root.requireElement("ControlSourceSeparator")
            controlSourceSeparator.visibility = .collapsed
        }
        let sampleSourceLink: HyperlinkButton = root.requireElement("SampleSourceLink")
        let modulePath = "Sources/Modules/\(item.group?.moduleName ?? "")"
        let sampleSourceURL =
            item.sampleSource.map { "\(gallerySourceURL)/blob/main/\(modulePath)/\($0)" }
            ?? "\(gallerySourceURL)/tree/main/\(modulePath)"
        sampleSourceLink.navigateUri = Uri(sampleSourceURL)
        try? ToolTipService.setToolTip(sampleSourceLink, sampleSourceURL)

        let themeButton: Button = root.requireElement("ThemeButton")
        themeButton.click.addHandler { [weak self] _, _ in
            self?.onToggleTheme?()
        }

        let copyLinkButton: Button = root.requireElement("CopyLinkButton")
        copyLinkButton.click.addHandler { _, _ in
            let package = DataPackage()
            try? package.setText(item.url.absoluteString)
            try? Clipboard.setContent(package)
        }

        // ToggleButton 没有投影，经基类 ButtonBase 取用；选中状态由控件自己切换，这里只同步图标与存储。
        let favoriteButton: ButtonBase = root.requireElement("FavoriteButton")
        favoriteButton.click.addHandler { _, _ in
            isFavorite.toggle()
            Favorites.set(isFavorite, for: item.id)
            favoriteButton.content = Self.starGlyph(filled: isFavorite)
            try? ToolTipService.setToolTip(favoriteButton, tr(isFavorite ? "Remove from favorites" : "Add to favorites"))
        }
    }

    private static func link(title: String, url: String) -> HyperlinkButton {
        let link = HyperlinkButton()
        link.horizontalAlignment = .stretch
        link.horizontalContentAlignment = .left
        link.margin = Thickness(left: -12, top: 4, right: -12, bottom: 0)
        link.navigateUri = Uri(url)
        let text = TextBlock()
        text.text = title
        link.content = text
        return link
    }

    private static func starGlyph(filled: Bool) -> FontIcon {
        let icon = FontIcon()
        icon.fontSize = 16
        icon.glyph = filled ? "\u{E735}" : "\u{E734}"
        return icon
    }
}

// 分隔线用 Rectangle：MenuFlyoutSeparator 放在 Flyout 里没有样式，画不出线。
private func xaml(isFavorite: Bool) -> String {
    let favoriteTooltip = isFavorite ? "Remove from favorites" : "Add to favorites"
    let favoriteGlyph = isFavorite ? "&#xE735;" : "&#xE734;"
    let favoriteChecked = isFavorite ? "True" : "False"
    return """
        <Grid xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
              xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
              RowDefinitions="Auto,Auto">
            <StackPanel Orientation="Horizontal" Spacing="4">
                <TextBlock Name="Title" Style="{StaticResource TitleTextBlockStyle}"
                           TextWrapping="NoWrap" TextTrimming="CharacterEllipsis"/>
                <Button Name="ApiDetailsButton" Margin="0,0,0,3" Padding="4" VerticalAlignment="Bottom"
                        AutomationProperties.Name="{x:Tr API details}"
                        Style="{StaticResource SubtleButtonStyle}" ToolTipService.ToolTip="{x:Tr API namespace and inheritance}">
                    <FontIcon FontSize="14" Foreground="{ThemeResource AccentTextFillColorPrimaryBrush}" Glyph="&#xE946;"/>
                    <Button.Flyout>
                        <Flyout Placement="Bottom">
                            <StackPanel Spacing="16" MaxWidth="720">
                                <StackPanel Name="NamespacePanel" Spacing="8">
                                    <TextBlock VerticalAlignment="Center" Style="{StaticResource CaptionTextBlockStyle}"
                                               Foreground="{ThemeResource TextFillColorSecondaryBrush}" Text="{x:Tr Namespace}"/>
                                    <TextBlock Name="Namespace" VerticalAlignment="Center" FontFamily="Consolas"
                                               Style="{StaticResource CaptionTextBlockStyle}" IsTextSelectionEnabled="True"/>
                                </StackPanel>
                                <Rectangle Name="NamespaceSeparator" Height="1" Margin="-12"
                                           Fill="{ThemeResource DividerStrokeColorDefaultBrush}"/>
                                <StackPanel Name="InheritancePanel" Spacing="8">
                                    <TextBlock VerticalAlignment="Center" Style="{StaticResource CaptionTextBlockStyle}"
                                               Foreground="{ThemeResource TextFillColorSecondaryBrush}" Text="{x:Tr Inheritance}"/>
                                    <TextBlock Name="Inheritance" FontFamily="Consolas" TextWrapping="Wrap"
                                               Style="{StaticResource CaptionTextBlockStyle}" IsTextSelectionEnabled="True"/>
                                </StackPanel>
                            </StackPanel>
                        </Flyout>
                    </Button.Flyout>
                </Button>
            </StackPanel>
            <Grid Grid.Row="1" Margin="0,12,0,0">
                <StackPanel Orientation="Horizontal" Spacing="4">
                    <DropDownButton Name="DocumentationButton" AutomationProperties.Name="{x:Tr Documentation}"
                                    ToolTipService.ToolTip="{x:Tr Documentation}">
                        <StackPanel Orientation="Horizontal" Spacing="8">
                            <FontIcon FontSize="16" Glyph="&#xE8A5;"/>
                            <TextBlock Text="{x:Tr Documentation}"/>
                        </StackPanel>
                        <DropDownButton.Flyout>
                            <Flyout Placement="Bottom">
                                <StackPanel Name="DocumentationPanel" Margin="-12"/>
                            </Flyout>
                        </DropDownButton.Flyout>
                    </DropDownButton>
                    <DropDownButton Name="SourceButton" AutomationProperties.Name="{x:Tr Source code}"
                                    ToolTipService.ToolTip="{x:Tr Source code of this sample page}">
                        <StackPanel Orientation="Horizontal" Spacing="8">
                            <Viewbox Height="18">
                                <PathIcon Data="\(gitHubIconPath)"/>
                            </Viewbox>
                            <TextBlock Text="{x:Tr Source}"/>
                        </StackPanel>
                        <DropDownButton.Flyout>
                            <Flyout Placement="Bottom">
                                <StackPanel Margin="0,-8,0,-12">
                                    <StackPanel Name="ControlSourcePanel" Margin="0,0,0,4" Spacing="0">
                                        <TextBlock Name="ControlSourceCaption" VerticalAlignment="Center"
                                                   Style="{StaticResource CaptionTextBlockStyle}"
                                                   Foreground="{ThemeResource TextFillColorSecondaryBrush}" Text="{x:Tr Control source code}"/>
                                        <HyperlinkButton Name="ControlSourceLink" Margin="-12,4,-12,0"
                                                         HorizontalAlignment="Stretch" HorizontalContentAlignment="Left">
                                            <TextBlock Name="ControlSourceTitle"/>
                                        </HyperlinkButton>
                                    </StackPanel>
                                    <Rectangle Name="ControlSourceSeparator" Height="1" Margin="-12"
                                               Fill="{ThemeResource DividerStrokeColorDefaultBrush}"/>
                                    <TextBlock Name="SampleSourceCaption" Margin="0,8,0,0" VerticalAlignment="Center"
                                               Style="{StaticResource CaptionTextBlockStyle}"
                                               Foreground="{ThemeResource TextFillColorSecondaryBrush}" Text="{x:Tr Sample page source code}"/>
                                    <HyperlinkButton Name="SampleSourceLink" Margin="-12,4,-12,0"
                                                     HorizontalAlignment="Stretch" HorizontalContentAlignment="Left">
                                        <TextBlock Text="Swift"/>
                                    </HyperlinkButton>
                                </StackPanel>
                            </Flyout>
                        </DropDownButton.Flyout>
                    </DropDownButton>
                </StackPanel>
                <StackPanel HorizontalAlignment="Right" Orientation="Horizontal">
                    <Button Name="ThemeButton" Height="32" Margin="0,0,4,0" AutomationProperties.Name="{x:Tr Toggle theme}"
                            ToolTipService.ToolTip="{x:Tr Toggle theme}">
                        <FontIcon FontSize="16" Glyph="&#xE793;"/>
                    </Button>
                    <AppBarSeparator/>
                    <Button Name="CopyLinkButton" Height="32" Margin="4,0,4,0" Padding="11,2,11,0"
                            AutomationProperties.Name="{x:Tr Copy link}" ToolTipService.ToolTip="{x:Tr Copy link}">
                        <FontIcon FontSize="16" Glyph="&#xE71B;"/>
                    </Button>
                    <ToggleButton Name="FavoriteButton" Height="32" Margin="4,0,0,0" IsChecked="\(favoriteChecked)"
                                  AutomationProperties.Name="{x:Tr Favorite sample}"
                                  ToolTipService.ToolTip="{x:Tr \(favoriteTooltip)}">
                        <FontIcon FontSize="16" Glyph="\(favoriteGlyph)"/>
                    </ToggleButton>
                </StackPanel>
            </Grid>
        </Grid>
        """
}
