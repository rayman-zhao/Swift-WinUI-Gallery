import ControlsModule
import Foundation
import RsUI
import UWP
import WinUI

/// Color 的示例，对应上游 Samples/Color/ColorPage.xaml。上游这一页没有 ControlExample：一句说明、一行示例代码、一个 SelectorBar，
/// 以及 Frame 里按页签显示的六个分节。分节和其中的色块、说明卡片（Controls/DesignGuidance 下的 ColorSections、ColorTile、
/// ColorPageExample）是上游应用自己的类型，这里由 colorSections 的数据拼成 XAML，导航完成时加载进 Frame 的页面。
/// TODO: 上游那一行示例代码带语法高亮（ColorCode 库），这里是纯文本；上游的 CopyButton 复制后有成功动画，这里是普通按钮。
enum ColorSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [page(context)]
    }

    private static func page(_ context: WindowContext) -> ControlExample {
        ControlExample(
            header: "",
            xaml: """
                <Grid RowDefinitions="Auto,Auto,Auto,*">
                    <TextBlock TextWrapping="Wrap" Text="The brushes below are part of WinUI 3 and you can reference them in your app. For example:"/>
                    <TextBlock Name="ExampleCode" Grid.Row="1" Margin="0,16,0,0" MinHeight="30" VerticalAlignment="Center"
                               FontFamily="Consolas, Cascadia Code" IsTextSelectionEnabled="True" TextWrapping="Wrap">&lt;TextBlock Text="..." Foreground="{ThemeResource TextFillColorPrimaryBrush}" /&gt;</TextBlock>
                    <SelectorBar Name="PageSelector" Grid.Row="2" Margin="-12,0,0,0" AutomationProperties.Name="PageSelector">
                        <SelectorBarItem Text="Text"/>
                        <SelectorBarItem Text="Fill"/>
                        <SelectorBarItem Text="Stroke"/>
                        <SelectorBarItem Text="Background"/>
                        <SelectorBarItem Text="Signal"/>
                        <SelectorBarItem Text="High Contrast"/>
                    </SelectorBar>
                    <ScrollViewer Grid.Row="3" Margin="-12,0,-12,-12">
                        <Frame Name="NavigationFrame" Padding="12,0,12,12"/>
                    </ScrollViewer>
                </Grid>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! Grid
                let pageSelector = try root.findName("PageSelector") as! SelectorBar
                let navigationFrame = try root.findName("NavigationFrame") as! Frame

                // The frame hosts a built-in Page; the chosen section is loaded into it when the navigation completes.
                // showSection builds the section's XAML and wires the copy buttons of its tiles.
                navigationFrame.navigated.addHandler { _, args in
                    (args?.content as? Page)?.content = showSection(Int(boxedInt32(args?.parameter) ?? 0))
                }

                var previousSelectedIndex = 0
                pageSelector.selectionChanged.addHandler { sender, _ in
                    guard let selector = sender else { return }
                    let index = Int(selector.items.index(of: selector.selectedItem) ?? 0)
                    // Slides in from the right when moving on to a later section, from the left when going back
                    let transition = SlideNavigationTransitionInfo()
                    transition.effect = index > previousSelectedIndex ? .fromRight : .fromLeft
                    _ = try? navigationFrame.navigate(samplePageType, Int32(index), transition)
                    previousSelectedIndex = index
                }

                // Start on the first section, like upstream's Loaded handler
                pageSelector.items[0]?.isSelected = true
                _ = try? navigationFrame.navigate(samplePageType, Int32(0), SuppressNavigationTransitionInfo())
                """,
            stretches: true,
            fillsPage: true,
            selfScrolling: true,
            wire: { root in
                let pageSelector = try root.findName("PageSelector") as! SelectorBar
                let navigationFrame = try root.findName("NavigationFrame") as! Frame

                // Frame 里是内置的 Page，导航完成后把选中的分节放进去
                navigationFrame.navigated.addHandler { _, args in
                    (args?.content as? WinUI.Page)?.content = showSection(Int(boxedInt32(args?.parameter) ?? 0), context: context)
                }

                var previousSelectedIndex = 0
                pageSelector.selectionChanged.addHandler { sender, _ in
                    guard let selector = sender else { return }
                    let index = Int(selector.items.index(of: selector.selectedItem) ?? 0)
                    // 往后面的分节从右侧滑入，往回从左侧滑入
                    let transition = SlideNavigationTransitionInfo()
                    transition.effect = index > previousSelectedIndex ? .fromRight : .fromLeft
                    _ = try? navigationFrame.navigate(samplePageType, Int32(index), transition)
                    previousSelectedIndex = index
                }

                // 同上游在 Loaded 里选中第一项；处理器接好之前先选中，再直接导航到第一个分节
                pageSelector.items[0]?.isSelected = true
                _ = try? navigationFrame.navigate(samplePageType, Int32(0), SuppressNavigationTransitionInfo())
            })
    }

    /// 上游的分节页面（Controls/DesignGuidance/ColorSections 下的 *Section.xaml）：按 colorSections 的数据拼出 XAML，
    /// 加载后接上色块的复制按钮和链接。示例内容里唯一的图片（Control On Image Fill 的 valley.jpg）在代码里加载。
    private static func showSection(_ index: Int, context: WindowContext) -> StackPanel {
        let section = colorSections[index]
        let panel: StackPanel = App.context.requireXaml(withString: sectionXAML(section))
        var tileIndex = 0
        for block in section.blocks {
            guard case .tiles(_, _, let tiles) = block else { continue }
            for tile in tiles {
                let copy: Button = panel.requireElement("Copy\(tileIndex)")
                copy.click.addHandler { _, _ in
                    let package = DataPackage()
                    try? package.setText(tile.brush)
                    try? Clipboard.setContent(package)
                }
                for (linkIndex, link) in tile.links.enumerated() {
                    let hyperlink: Hyperlink = panel.requireElement("Link\(tileIndex)_\(linkIndex)")
                    hyperlink.click.addHandler { _, _ in
                        context.open(URL(string: "rs://controls/item/\(link.item)")!)
                    }
                }
                tileIndex += 1
            }
        }
        (try? panel.findName("ValleyImage") as? Image)?.source = sampleImage("valley")
        return panel
    }

    private static func sectionXAML(_ section: ColorSection) -> String {
        // 高对比度分节（唯一带 intro 的）上游在根上多一个 Margin
        var lines = [
            "<StackPanel xmlns=\"http://schemas.microsoft.com/winfx/2006/xaml/presentation\" Spacing=\"4\"\(section.intro == nil ? "" : " Margin=\"0,12,0,0\"")>"
        ]
        if let intro = section.intro {
            lines.append("    <TextBlock TextWrapping=\"Wrap\" Text=\"\(xamlAttribute(intro))\"/>")
        }
        var tileIndex = 0
        for block in section.blocks {
            lines += blockLines(block, tileIndex: &tileIndex).map { "    \($0)" }
        }
        lines.append("</StackPanel>")
        return lines.joined(separator: "\n")
    }

    /// 分节里一段的 XAML。tileIndex 是下一个色块在分节里的序号，按遇到的色块往后数。
    private static func blockLines(_ block: ColorBlock, tileIndex: inout Int) -> [String] {
        switch block {
        case .example(let title, let description, let content, let foreground, let background):
            // 上游把 Foreground 设在 ColorPageExample（UserControl）上；Grid 没有这个属性，落在两行文字上。
            let textForeground = foreground.map { " Foreground=\"\($0)\"" } ?? ""
            var lines = [
                "<Grid Margin=\"0,36,0,8\" Padding=\"12\" Background=\"\(background)\" BorderBrush=\"{ThemeResource CardStrokeColorDefaultBrush}\"",
                "      BorderThickness=\"1\" CornerRadius=\"{StaticResource OverlayCornerRadius}\" RowSpacing=\"4\" RowDefinitions=\"Auto,Auto,Auto\">",
                "    <TextBlock\(textForeground) Style=\"{ThemeResource SubtitleTextBlockStyle}\" Text=\"\(xamlAttribute(title))\"/>",
                "    <TextBlock\(textForeground) Grid.Row=\"1\" Opacity=\"0.8\" Style=\"{ThemeResource CaptionTextBlockStyle}\" Text=\"\(xamlAttribute(description))\"/>",
                "    <ContentPresenter Grid.Row=\"2\" Margin=\"0,8,0,0\" HorizontalAlignment=\"Center\">",
            ]
            lines += content.split(separator: "\n").map { "        \($0)" }
            lines += ["    </ContentPresenter>", "</Grid>"]
            return lines
        case .tiles(let columns, let rows, let tiles):
            var grid =
                "<Grid Background=\"{ThemeResource SolidBackgroundFillColorBaseBrush}\" BorderBrush=\"{ThemeResource CardStrokeColorDefaultBrush}\" BorderThickness=\"1\" CornerRadius=\"{StaticResource OverlayCornerRadius}\" ColumnDefinitions=\"\(Array(repeating: "*", count: columns).joined(separator: ","))\""
            if let rows {
                grid += " RowDefinitions=\"\(Array(repeating: "*", count: rows).joined(separator: ","))\""
            }
            var lines = [grid + ">"]
            for tile in tiles {
                lines += tileLines(tile, index: tileIndex).map { "    \($0)" }
                tileIndex += 1
            }
            lines.append("</Grid>")
            return lines
        case .text(let text):
            return ["<TextBlock TextWrapping=\"Wrap\" Text=\"\(xamlAttribute(text))\"/>"]
        case .heading(let text):
            return ["<TextBlock Margin=\"0,24,0,0\" Style=\"{StaticResource SubtitleTextBlockStyle}\" Text=\"\(xamlAttribute(text))\"/>"]
        }
    }

    /// 上游的 ColorTile 控件展开成的 XAML。复制按钮和链接按色块在分节里的序号命名：同一分节里画刷名会重复（高对比度的四个主题）。
    private static func tileLines(_ tile: ColorTile, index: Int) -> [String] {
        var position = ""
        if let column = tile.column { position += " Grid.Column=\"\(column)\"" }
        if let row = tile.row { position += " Grid.Row=\"\(row)\"" }
        // 上游的 Foreground 设在 ColorTile（UserControl）上由文字继承；这里没有控件，落在各行文字上。
        let foreground = " Foreground=\"\(tile.foreground ?? themeBrush("TextFillColorPrimaryBrush"))\""
        var lines = ["<Grid\(position)>"]
        if let backdrop = tile.backdrop {
            lines += [
                "    <SystemBackdropElement Grid.ColumnSpan=\"2\">",
                "        <SystemBackdropElement.SystemBackdrop>",
                "            \(backdrop == "MicaAlt" ? "<MicaBackdrop Kind=\"BaseAlt\"/>" : backdrop == "Mica" ? "<MicaBackdrop Kind=\"Base\"/>" : "<DesktopAcrylicBackdrop/>")",
                "        </SystemBackdropElement.SystemBackdrop>",
                "    </SystemBackdropElement>",
            ]
        }
        lines += [
            "    <Grid Padding=\"12\" Background=\"\(tile.background ?? "Transparent")\" RowSpacing=\"6\"",
            "          ColumnDefinitions=\"*,Auto\" RowDefinitions=\"Auto,Auto,*,Auto,Auto\">",
            "        <TextBlock\(foreground) Style=\"{ThemeResource BodyStrongTextBlockStyle}\" TextWrapping=\"WrapWholeWords\" IsTextSelectionEnabled=\"True\"",
            "                   Text=\"\(xamlAttribute(tile.name))\"/>",
            // 字形的颜色设在 FontIcon 上而不是按钮上：按钮悬停时前景换成主文字色，在深色色块上看不见。
            "        <Button Name=\"Copy\(index)\" Grid.RowSpan=\"4\" Grid.Column=\"1\" HorizontalAlignment=\"Right\" VerticalAlignment=\"Top\"",
            "                Background=\"Transparent\" BorderBrush=\"Transparent\" AutomationProperties.Name=\"Copy brush name\"",
            "                ToolTipService.ToolTip=\"Copy brush name\">",
            "            <FontIcon FontSize=\"16\" Foreground=\"\(tile.foreground ?? themeBrush("TextFillColorPrimaryBrush"))\" Glyph=\"&#xE8C8;\"/>",
            "        </Button>",
            "        <TextBlock\(foreground) Grid.Row=\"1\" Margin=\"0,-4,0,0\" Opacity=\"0.8\" Style=\"{StaticResource CaptionTextBlockStyle}\" TextWrapping=\"WrapWholeWords\"",
            "                   IsTextSelectionEnabled=\"True\" Text=\"\(xamlAttribute(tile.explanation))\"/>",
            "        <TextBlock\(foreground) Grid.Row=\"3\" Grid.ColumnSpan=\"2\" Style=\"{StaticResource CaptionTextBlockStyle}\" TextWrapping=\"Wrap\" IsTextSelectionEnabled=\"True\"",
            "                   Text=\"\(xamlAttribute(tile.brush))\"/>",
        ]
        if !tile.links.isEmpty {
            let links = tile.links.enumerated().map { linkIndex, link in
                "<Hyperlink Name=\"Link\(index)_\(linkIndex)\">\(xamlAttribute(link.text))</Hyperlink>"
            }.joined(separator: " and ")
            lines.append(
                "        <TextBlock\(foreground) Grid.Row=\"4\" Grid.ColumnSpan=\"2\" Style=\"{StaticResource CaptionTextBlockStyle}\" TextWrapping=\"Wrap\">See \(links)</TextBlock>"
            )
        }
        lines.append("    </Grid>")
        if tile.separator {
            lines.append(
                "    <Border Grid.Column=\"1\" Width=\"1\" HorizontalAlignment=\"Right\" BorderBrush=\"{ThemeResource CardStrokeColorDefaultBrush}\" BorderThickness=\"1\"/>"
            )
        }
        lines.append("</Grid>")
        return lines
    }

}
