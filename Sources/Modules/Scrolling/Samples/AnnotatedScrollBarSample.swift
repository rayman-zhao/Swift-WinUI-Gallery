import ControlsModule
import RsUI
import UWP
import WinAppSDK
import WinUI
import WindowsFoundation

/// AnnotatedScrollBar 的示例，对应上游 Samples/AnnotatedScrollBar/AnnotatedScrollBarPage.xaml。
/// 上游不设 LabelTemplate，用控件自带的默认模板；默认模板的文字是带属性路径的绑定（Text="{Binding Content}"），
/// 在本应用里解析为空、标签不可见。LabelTemplate 的类型是 IElementFactory，控件原生接受 DataTemplateSelector，
/// 这里按标签内容选一个文字已写死的同款模板。
enum AnnotatedScrollBarSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [linkedScrollView()]
    }

    // 每个色块在 ItemsRepeater 里占 120×90（112×82 加四周 4 的边距）。
    private static let itemWidth = 120.0
    private static let itemHeight = 90.0

    /// 各颜色段，顺序同色块集合。
    private static let sections: [(name: String, color: Color, count: Int)] = [
        ("Azure", Colors.azure, 32),
        ("Crimson", Colors.crimson, 50),
        ("Cyan", Colors.cyan, 8),
        ("Fuchsia", Colors.fuchsia, 70),
        ("Gold", Colors.gold, 90),
    ]

    private static func linkedScrollView() -> ControlExample {
        let options: Grid = App.context.requireXaml(withString: maxHeightOptionsXAML)
        return ControlExample(
            header: tr("AnnotatedScrollBar linked to a ScrollView."),
            xaml: """
                <Grid ColumnDefinitions="*, Auto">
                    <ScrollView
                        Name="ScrollView"
                        MaxWidth="800"
                        MaxHeight="500"
                        Background="LightGray"
                        VerticalScrollBarVisibility="Hidden">
                        <ItemsRepeater Name="ItemsRepeater" Margin="2">
                            <ItemsRepeater.Layout>
                                <UniformGridLayout/>
                            </ItemsRepeater.Layout>
                            <ItemsRepeater.ItemTemplate>
                                <DataTemplate>
                                    <Grid Width="112" Height="82" Margin="4" CornerRadius="4"/>
                                </DataTemplate>
                            </ItemsRepeater.ItemTemplate>
                        </ItemsRepeater>
                    </ScrollView>
                    <AnnotatedScrollBar
                        Name="AnnotatedScrollBar"
                        Grid.Column="1"
                        MaxHeight="500"
                        Margin="4,0,48,0"
                        HorizontalAlignment="Right"/>
                </Grid>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! Grid
                let scrollView = try root.findName("ScrollView") as! ScrollView
                let itemsRepeater = try root.findName("ItemsRepeater") as! ItemsRepeater
                let annotatedScrollBar = try root.findName("AnnotatedScrollBar") as! WinUI.AnnotatedScrollBar
                let maxHeightSlider: Slider = options.requireElement("MaxHeightSlider")

                // Upstream shows the control's default labels, whose {Binding Content} needs XAML metadata this app
                // does not have. LabelTemplate is an IElementFactory: a selector returns the default template with the
                // text written in.
                let labelSelector = ColorLabelTemplateSelector()
                annotatedScrollBar.labelTemplate = labelSelector

                // The tooltip is a popup in a window of its own, and that window extends below the visible tooltip by
                // the gutter reserved for its drop shadow. In the default position the gutter sits under the pointer: a
                // press there is canceled and the thumb cannot be dragged (microsoft/microsoft-ui-xaml#8864). Lifted
                // clear of the gutter, the window leaves the pointer to the bar.
                annotatedScrollBar.loaded.addHandler { sender, _ in
                    let bar = sender as! WinUI.AnnotatedScrollBar
                    let rail = descendants(Border.self, in: bar).first { $0.name == "PART_ToolTipRail" }
                    (try? rail.flatMap { try ToolTipService.getToolTip($0) as? ToolTip })?.verticalOffset = 12
                }

                let colors = sections.flatMap { section in
                    Array(repeating: SolidColorBrush(section.color), count: section.count)
                }
                itemsRepeater.itemsSource = items(colors)
                itemsRepeater.prepareElements { item, element in
                    (element as? Grid)?.background = item as? SolidColorBrush
                }

                // Connect the ScrollView and the AnnotatedScrollBar: the bar provides an IScrollController, the ScrollView consumes it
                scrollView.loaded.addHandler { sender, _ in
                    (sender as! ScrollView).scrollPresenter?.verticalScrollController = annotatedScrollBar.scrollController
                }

                // The tooltip shows the color of the last item in the row under the pointer
                annotatedScrollBar.detailLabelRequested.addHandler { sender, args in
                    let repeater = try sender!.findName("ItemsRepeater") as! ItemsRepeater
                    args?.content = getOffsetLabel(args?.scrollOffset ?? 0, itemsPerRow: itemsPerRow(repeater.actualWidth))
                }

                // When the ItemsRepeater is resized, its items layout may change and require an update of the labels' positions
                itemsRepeater.sizeChanged.addHandler { sender, _ in
                    let repeater = sender as! ItemsRepeater
                    populateLabelCollection(of: annotatedScrollBar, itemsPerRow: itemsPerRow(repeater.actualWidth))
                }

                // The bar is as wide as its widest label while the labels exist. Where the ScrollView follows the
                // available width, shrinking in between two label sets would resize the repeater and rebuild the
                // labels again, so the bar keeps that width.
                annotatedScrollBar.sizeChanged.addHandler { sender, _ in
                    let bar = sender as! WinUI.AnnotatedScrollBar
                    bar.minWidth = max(bar.minWidth, bar.actualWidth)
                }

                // Changing the height of the AnnotatedScrollBar illustrates how labels are hidden to avoid collisions
                maxHeightSlider.valueChanged.addHandler { sender, _ in
                    annotatedScrollBar.maxHeight = (sender as! Slider).value
                }
                """,
            options: options,
            wire: { root in
                let scrollView: ScrollView = try root.findName("ScrollView") as! ScrollView
                let itemsRepeater: ItemsRepeater = try root.findName("ItemsRepeater") as! ItemsRepeater
                let annotatedScrollBar: WinUI.AnnotatedScrollBar =
                    try root.findName("AnnotatedScrollBar") as! WinUI.AnnotatedScrollBar
                let maxHeightSlider: Slider = options.requireElement("MaxHeightSlider")

                let labelSelector = ColorLabelTemplateSelector()
                annotatedScrollBar.labelTemplate = labelSelector

                // 详情标签的 tooltip 是独立窗口的弹出层，窗口范围比可见部分向下多出投影的留白。默认位置下这段留白压在指针上，
                // 按下后指针被取消、滑块拖不动（上游 microsoft-ui-xaml#8864）；把 tooltip 抬到窗口不再压住指针为止。
                annotatedScrollBar.loaded.addHandler { sender, _ in
                    let bar = sender as! WinUI.AnnotatedScrollBar
                    let rail = descendants(Border.self, in: bar).first { $0.name == "PART_ToolTipRail" }
                    (try? rail.flatMap { try ToolTipService.getToolTip($0) as? ToolTip })?.verticalOffset = 12
                }

                let colors = sections.flatMap { section in
                    Array(repeating: SolidColorBrush(section.color), count: section.count)
                }
                itemsRepeater.itemsSource = items(colors)
                itemsRepeater.prepareElements { item, element in
                    (element as? Grid)?.background = item as? SolidColorBrush
                }

                scrollView.loaded.addHandler { sender, _ in
                    (sender as! ScrollView).scrollPresenter?.verticalScrollController = annotatedScrollBar.scrollController
                }

                annotatedScrollBar.detailLabelRequested.addHandler { sender, args in
                    let repeater = try sender!.findName("ItemsRepeater") as! ItemsRepeater
                    args?.content = getOffsetLabel(args?.scrollOffset ?? 0, itemsPerRow: itemsPerRow(repeater.actualWidth))
                }

                itemsRepeater.sizeChanged.addHandler { sender, _ in
                    let repeater = sender as! ItemsRepeater
                    populateLabelCollection(of: annotatedScrollBar, itemsPerRow: itemsPerRow(repeater.actualWidth))
                }

                // 滚动条有标签时宽到最宽的标签，两组标签之间会缩回最小宽度。ScrollView 跟随可用宽度时，这一缩会改变
                // repeater 的行数、再次重填标签（部分窗口宽度下无限循环），所以让它记住带标签时的宽度。
                annotatedScrollBar.sizeChanged.addHandler { sender, _ in
                    let bar = sender as! WinUI.AnnotatedScrollBar
                    bar.minWidth = max(bar.minWidth, bar.actualWidth)
                }

                maxHeightSlider.valueChanged.addHandler { sender, _ in
                    annotatedScrollBar.maxHeight = (sender as! Slider).value
                }
            })
    }

    /// 上游的 GetItemsPerRow：宽度未定时按一行一个算。
    private static func itemsPerRow(_ repeaterWidth: Double) -> Int {
        repeaterWidth > 0 ? max(Int(repeaterWidth / itemWidth), 1) : 1
    }

    /// 上游的 PopulateLabelCollection：每个颜色段的第一项带一个标签，标签的 offset 是该项所在行的高度。
    private static func populateLabelCollection(of annotatedScrollBar: WinUI.AnnotatedScrollBar, itemsPerRow: Int) {
        annotatedScrollBar.labels.clear()
        var firstItem = 0
        for section in sections {
            annotatedScrollBar.labels.append(
                AnnotatedScrollBarLabel(section.name, itemHeight * Double(firstItem / itemsPerRow)))
            firstItem += section.count
        }
    }

    /// 上游的 GetOffsetLabel：offset 处那一行的最后一个条目的颜色。
    private static func getOffsetLabel(_ offset: Double, itemsPerRow: Int) -> String {
        var lastItem = -1
        for section in sections {
            lastItem += section.count
            if offset <= itemHeight * Double(lastItem / itemsPerRow) { return section.name }
        }
        return sections[sections.count - 1].name
    }

    // 选项栏不进源码显示，经 requireXaml 加载。
    private static let maxHeightOptionsXAML = """
        <Grid
            xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
            xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
            MinWidth="200"
            RowDefinitions="Auto, Auto">

            <TextBlock VerticalAlignment="Center" Text="Changing the AnnotatedScrollBar height refreshes its Labels layout." TextWrapping="Wrap" />

            <Slider
                Name="MaxHeightSlider"
                Grid.Row="1"
                Margin="0,10,0,0"
                Header="AnnotatedScrollBar maximum height:"
                Maximum="500"
                Minimum="100"
                Value="500" />
        </Grid>
        """
}

/// 标签的模板选择器：按标签内容（装箱的字符串）给出文字已写死的模板，首次用到时加载并缓存。
/// 两个重载都要覆写：ContentPresenter 调的是带 container 的那个，投影里它的默认实现不会落到单参的覆写
/// （只覆写单参时实测返回 nil，标签渲染成类型名）。
final class ColorLabelTemplateSelector: DataTemplateSelector, @unchecked Sendable {
    nonisolated override init() { super.init() }

    private var templates: [String: DataTemplate] = [:]

    override func selectTemplateCore(_ item: Any!, _ container: DependencyObject!) throws -> DataTemplate! {
        try selectTemplateCore(item)
    }

    override func selectTemplateCore(_ item: Any!) throws -> DataTemplate! {
        let text = boxedString((item as? AnnotatedScrollBarLabel)?.content) ?? ""
        if templates[text] == nil { templates[text] = Self.labelTemplate(text) }
        return templates[text]
    }

    /// 控件默认标签模板的同款。LabelsGridMinWidth 是控件主题资源里的键，松散 XAML 引用不到，取值写死为 44。
    private static func labelTemplate(_ text: String) -> DataTemplate {
        App.context.requireXaml(
            withString: """
                <DataTemplate xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
                    <Border MinWidth="44">
                        <TextBlock
                            Margin="0,-5,0,-2"
                            HorizontalAlignment="Right"
                            HorizontalTextAlignment="Right"
                            Style="{StaticResource BodyTextBlockStyle}"
                            AutomationProperties.AccessibilityView="Raw"
                            Text="\(text)"
                            TextWrapping="NoWrap" />
                    </Border>
                </DataTemplate>
                """)
    }
}
