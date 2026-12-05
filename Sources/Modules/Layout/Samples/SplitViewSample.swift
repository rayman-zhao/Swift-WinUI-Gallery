import ControlsModule
import RsUI
import WinAppSDK
import WinUI

/// SplitView 的示例，对应上游 Samples/SplitView/SplitViewPage.xaml。上游的选项栏全靠 x:Bind（含 IsPaneOpen 的双向绑定），
/// 这里在代码里接；窗格背景上游靠视觉状态切换，这里直接设属性。
/// FIXME: 上游的导航项来自 ObservableCollection 加两个 DataTemplate，按窗格位置用视觉状态切换；
/// 这里内联 ListViewItem，在代码里挪内容里的两列。
enum SplitViewSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            basic()
        ]
    }

    private static func basic() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: optionsXAML)
        return ControlExample(
            header: tr("A basic SplitView."),
            xaml: """
                <Grid
                    Height="300"
                    Width="400"
                    VerticalAlignment="Top">
                    <SplitView
                        Name="SplitView"
                        MaxWidth="400"
                        CompactPaneLength="48"
                        DisplayMode="Inline"
                        IsPaneOpen="True"
                        IsTabStop="False"
                        OpenPaneLength="256"
                        PaneBackground="{ThemeResource SystemControlBackgroundChromeMediumLowBrush}">
                        <SplitView.Pane>
                            <Grid RowDefinitions="Auto,*">
                                <TextBlock Margin="60,12,0,0" Style="{StaticResource BaseTextBlockStyle}" Text="PANE CONTENT"/>
                                <ListView
                                    Name="NavLinksList"
                                    Grid.Row="1"
                                    Margin="0,12,0,0"
                                    VerticalAlignment="Stretch"
                                    IsItemClickEnabled="True"
                                    SelectionMode="Single">
                                    <ListViewItem>
                                        <Grid ColumnDefinitions="Auto,*" Margin="2,0,0,0">
                                            <SymbolIcon Symbol="People"/>
                                            <TextBlock Grid.Column="1" Margin="24,0,0,0" VerticalAlignment="Center" Text="People"/>
                                        </Grid>
                                    </ListViewItem>
                                    <ListViewItem>
                                        <Grid ColumnDefinitions="Auto,*" Margin="2,0,0,0">
                                            <SymbolIcon Symbol="Globe"/>
                                            <TextBlock Grid.Column="1" Margin="24,0,0,0" VerticalAlignment="Center" Text="Globe"/>
                                        </Grid>
                                    </ListViewItem>
                                    <ListViewItem>
                                        <Grid ColumnDefinitions="Auto,*" Margin="2,0,0,0">
                                            <SymbolIcon Symbol="Message"/>
                                            <TextBlock Grid.Column="1" Margin="24,0,0,0" VerticalAlignment="Center" Text="Message"/>
                                        </Grid>
                                    </ListViewItem>
                                    <ListViewItem>
                                        <Grid ColumnDefinitions="Auto,*" Margin="2,0,0,0">
                                            <SymbolIcon Symbol="Mail"/>
                                            <TextBlock Grid.Column="1" Margin="24,0,0,0" VerticalAlignment="Center" Text="Mail"/>
                                        </Grid>
                                    </ListViewItem>
                                </ListView>
                            </Grid>
                        </SplitView.Pane>
                        <Grid RowDefinitions="Auto,*">
                            <TextBlock Margin="12,12,0,0" Style="{StaticResource BaseTextBlockStyle}" Text="SPLITVIEW CONTENT"/>
                            <TextBlock Name="Content" Grid.Row="1" Margin="12,12,0,0" Style="{StaticResource BodyTextBlockStyle}"/>
                        </Grid>
                    </SplitView>
                </Grid>
                """,
            swift: #"""
                let root = try XamlReader.load(xaml) as! Grid
                let splitView = try root.findName("SplitView") as! SplitView
                let navLinksList = try root.findName("NavLinksList") as! ListView
                let content = try root.findName("Content") as! TextBlock

                // Clicking a link shows its page in the content area.
                // A link is a ListViewItem whose content is a two-column Grid: the icon in column 0, the text in column 1;
                // ClickedItem is that content.
                navLinksList.itemClick.addHandler { _, args in
                    if let label = (args?.clickedItem as? Grid)?.children[1] as? TextBlock {
                        content.text = label.text + " Page"
                    }
                }

                let isPaneOpen = ToggleButton()
                isPaneOpen.content = "IsPaneOpen"
                isPaneOpen.isChecked = true
                isPaneOpen.checked.addHandler { _, _ in splitView.isPaneOpen = true }
                isPaneOpen.unchecked.addHandler { _, _ in splitView.isPaneOpen = false }
                // The overlay modes also close the pane on their own (a click outside); keep the toggle in step
                splitView.paneClosed.addHandler { _, _ in isPaneOpen.isChecked = false }
                splitView.paneOpened.addHandler { _, _ in isPaneOpen.isChecked = true }

                // The icons sit at the pane edge only on the right
                let layoutNavLinks = { (list: ListView, iconsOnRight: Bool) in
                    for case let item as ListViewItem in list.items {
                        guard let grid = item.content as? Grid,
                              let icon = grid.children[0] as? FrameworkElement, let label = grid.children[1] as? TextBlock
                        else { continue }
                        try? Grid.setColumn(icon, iconsOnRight ? 1 : 0)
                        try? Grid.setColumn(label, iconsOnRight ? 0 : 1)
                        icon.horizontalAlignment = iconsOnRight ? .right : .stretch
                        label.margin = Thickness(
                            left: iconsOnRight ? 0 : 24, top: 0, right: iconsOnRight ? 24 : 0, bottom: 0)
                    }
                }

                let placement = ToggleSwitch()
                placement.header = "Placement"
                placement.offContent = "Left"
                placement.onContent = "Right"
                placement.toggled.addHandler { sender, _ in
                    splitView.panePlacement = (sender as! ToggleSwitch).isOn ? .right : .left
                    // The icons move to the pane's outer side
                    layoutNavLinks(navLinksList, iconsOnRight: splitView.panePlacement == .right)
                }

                let displayMode = ComboBox()
                displayMode.header = "DisplayMode"
                for name in ["Inline", "CompactInline", "Overlay", "CompactOverlay"] {
                    let item = ComboBoxItem()
                    item.content = name
                    displayMode.items.append(item)
                }
                displayMode.selectedIndex = 0
                let displayModes = [SplitViewDisplayMode.inline, .compactInline, .overlay, .compactOverlay]
                displayMode.selectionChanged.addHandler { sender, _ in
                    splitView.displayMode = displayModes[Int((sender as! ComboBox).selectedIndex)]
                }

                let paneBackground = ComboBox()
                paneBackground.header = "PaneBackground"
                for name in ["SystemControlBackgroundChromeMediumLowBrush", "Red", "Blue", "Green"] {
                    let item = ComboBoxItem()
                    item.content = name
                    paneBackground.items.append(item)
                }
                paneBackground.selectedIndex = 0
                // The first entry is the theme brush the pane starts with
                let paneBrushes: [Brush] = [
                    splitView.paneBackground, SolidColorBrush(Colors.red), SolidColorBrush(Colors.blue), SolidColorBrush(Colors.green),
                ]
                paneBackground.selectionChanged.addHandler { sender, _ in
                    splitView.paneBackground = paneBrushes[Int((sender as! ComboBox).selectedIndex)]
                }

                // Widths in steps of 8
                let slider = { (header: String, minimum: Double, maximum: Double) in
                    let control = Slider()
                    control.width = 196
                    control.header = header
                    control.minimum = minimum
                    control.maximum = maximum
                    control.snapsTo = .stepValues
                    control.stepFrequency = 8
                    return control
                }
                let openPaneLength = slider("OpenPaneLength", 128, 500)
                openPaneLength.value = 256
                openPaneLength.valueChanged.addHandler { sender, _ in
                    splitView.openPaneLength = (sender as! Slider).value
                }
                let compactPaneLength = slider("CompactPaneLength", 24, 128)
                compactPaneLength.value = 48
                compactPaneLength.valueChanged.addHandler { sender, _ in
                    splitView.compactPaneLength = (sender as! Slider).value
                }
                """#,
            options: options,
            wire: { root in
                let splitView = try root.findName("SplitView") as! SplitView
                let navLinksList = try root.findName("NavLinksList") as! ListView
                let content = try root.findName("Content") as! TextBlock
                navLinksList.itemClick.addHandler { _, args in
                    if let label = (args?.clickedItem as? Grid)?.children[1] as? TextBlock {
                        content.text = label.text + " Page"
                    }
                }
                let isPaneOpen: ToggleButton = options.requireElement("IsPaneOpen")
                isPaneOpen.checked.addHandler { _, _ in splitView.isPaneOpen = true }
                isPaneOpen.unchecked.addHandler { _, _ in splitView.isPaneOpen = false }
                splitView.paneClosed.addHandler { _, _ in isPaneOpen.isChecked = false }
                splitView.paneOpened.addHandler { _, _ in isPaneOpen.isChecked = true }
                let placement: ToggleSwitch = options.requireElement("Placement")
                placement.toggled.addHandler { sender, _ in
                    splitView.panePlacement = (sender as! ToggleSwitch).isOn ? .right : .left
                    layoutNavLinks(navLinksList, iconsOnRight: splitView.panePlacement == .right)
                }
                let displayMode: ComboBox = options.requireElement("DisplayMode")
                let displayModes: [SplitViewDisplayMode] = [.inline, .compactInline, .overlay, .compactOverlay]
                displayMode.selectionChanged.addHandler { sender, _ in
                    splitView.displayMode = displayModes[Int((sender as! ComboBox).selectedIndex)]
                }
                let paneBackground: ComboBox = options.requireElement("PaneBackground")
                let paneBrushes: [Brush] = [
                    splitView.paneBackground, SolidColorBrush(Colors.red), SolidColorBrush(Colors.blue), SolidColorBrush(Colors.green),
                ]
                paneBackground.selectionChanged.addHandler { sender, _ in
                    splitView.paneBackground = paneBrushes[Int((sender as! ComboBox).selectedIndex)]
                }
                let openPaneLength: Slider = options.requireElement("OpenPaneLength")
                openPaneLength.valueChanged.addHandler { sender, _ in
                    splitView.openPaneLength = (sender as! Slider).value
                }
                let compactPaneLength: Slider = options.requireElement("CompactPaneLength")
                compactPaneLength.valueChanged.addHandler { sender, _ in
                    splitView.compactPaneLength = (sender as! Slider).value
                }
            })
    }

    /// 图标排在文字的哪一侧跟着窗格位置走，只在靠右时贴着窗格边缘。
    /// Items 里取到的是 ListViewItem 自身，ItemClick 给出的却是它的内容。
    private static func layoutNavLinks(_ list: ListView, iconsOnRight: Bool) {
        for case let item as ListViewItem in list.items {
            guard let grid = item.content as? Grid,
                let icon = grid.children[0] as? FrameworkElement, let label = grid.children[1] as? TextBlock
            else { continue }
            try? Grid.setColumn(icon, iconsOnRight ? 1 : 0)
            try? Grid.setColumn(label, iconsOnRight ? 0 : 1)
            icon.horizontalAlignment = iconsOnRight ? .right : .stretch
            label.margin = Thickness(
                left: iconsOnRight ? 0 : 24, top: 0, right: iconsOnRight ? 24 : 0, bottom: 0)
        }
    }

    // 选项栏不进源码显示，经 requireXaml 加载。
    private static let optionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
            <ToggleButton Name="IsPaneOpen" Content="IsPaneOpen" IsChecked="True"/>
            <ToggleSwitch Name="Placement" MinWidth="120" Margin="0,12,0,0" Header="Placement" OffContent="Left"
                          OnContent="Right"/>
            <ComboBox Name="DisplayMode" Width="196" Margin="0,4,0,0" VerticalAlignment="Center" Header="DisplayMode"
                      SelectedIndex="0">
                <ComboBoxItem Content="Inline"/>
                <ComboBoxItem Content="CompactInline"/>
                <ComboBoxItem Content="Overlay"/>
                <ComboBoxItem Content="CompactOverlay"/>
            </ComboBox>
            <ComboBox Name="PaneBackground" Width="196" Margin="0,12,0,0" VerticalAlignment="Center" Header="PaneBackground"
                      SelectedIndex="0">
                <ComboBoxItem Content="SystemControlBackgroundChromeMediumLowBrush"/>
                <ComboBoxItem Content="Red"/>
                <ComboBoxItem Content="Blue"/>
                <ComboBoxItem Content="Green"/>
            </ComboBox>
            <Slider Name="OpenPaneLength" Width="196" Margin="0,12,0,0" Header="OpenPaneLength"
                    IsFocusEngagementEnabled="False" Maximum="500" Minimum="128" SnapsTo="StepValues" StepFrequency="8"
                    Value="256"/>
            <Slider Name="CompactPaneLength" Width="196" Header="CompactPaneLength" IsFocusEngagementEnabled="False"
                    Maximum="128" Minimum="24" SnapsTo="StepValues" StepFrequency="8" Value="48"/>
        </StackPanel>
        """
}
