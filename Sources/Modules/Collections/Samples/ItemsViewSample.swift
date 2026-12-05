import ControlsModule
import CppWinRT
import RsUI
import WinUI
import WindowsFoundation

/// 示例用的是原生 ItemsView，不是 RsUI 里改进过的同名控件。
private typealias ItemsView = WinUI.ItemsView

/// ItemsView 的示例，对应上游 Samples/ItemsView/ItemsViewPage.xaml。上游用 x:Bind 把模板绑到 CustomDataObject；
/// 这里的模板在代码里填，挂在 ItemsView 内部的 ItemsRepeater 上（见 prepare）。
enum ItemsViewSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            basic(),
            swappableLayouts(),
            itemInvocationAndSelection(),
        ]
    }

    /// 默认的 StackLayout 配一个图片模板；回车或双击调用条目，结果进输出区。
    private static func basic() -> ControlExample {
        let output = TextBlock()
        return ControlExample(
            header: tr("Basic ItemsView"),
            xaml: """
                <StackPanel
                    xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
                    <StackPanel.Resources>
                """ + "\n" + imageTemplate + "\n" + """
                        </StackPanel.Resources>
                        <TextBlock Margin="0,0,0,15">
                            This is a basic ItemsView which uses its default StackLayout layout and a simple ItemTemplate.<LineBreak/>
                            Hit the Enter key, double-click or double-tap an item to invoke it.
                        </TextBlock>
                        <ItemsView
                            Name="BasicItemsView"
                            Width="220"
                            Height="400"
                            HorizontalAlignment="Left"
                            IsItemInvokedEnabled="True"
                            ItemTemplate="{StaticResource ImageTemplate}"/>
                    </StackPanel>
                    """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let itemsView = try root.findName("BasicItemsView") as! ItemsView
                let output = TextBlock()

                // All 13 sample items (Models/SampleData.swift)
                itemsView.itemsSource = items(CustomDataObject.getDataObjects(includeAllItems: true))
                // The template has no bindings. ItemsView has no per-item event, so the helper fills the items
                // on the ItemsRepeater inside it
                prepare(itemsView)
                itemsView.itemInvoked.addHandler { _, args in
                    guard let item = args?.invokedItem as? CustomDataObject else { return }
                    output.text = "You invoked " + item.title + "."
                }
                """,
            output: output,
            wire: { root in
                let itemsView = try root.findName("BasicItemsView") as! ItemsView
                itemsView.itemsSource = items(CustomDataObject.getDataObjects(includeAllItems: true))
                prepare(itemsView)
                itemsView.itemInvoked.addHandler { _, args in
                    guard let item = args?.invokedItem as? CustomDataObject else { return }
                    output.text = "You invoked " + item.title + "."
                }
            })
    }

    /// 选项栏在 LinedFlowLayout、UniformGridLayout、StackLayout 三种布局间切换，每种布局配自己的模板和一组设置。
    private static func swappableLayouts() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: layoutOptionsXAML)
        return ControlExample(
            header: tr("ItemsView with swappable layouts"),
            xaml: """
                <StackPanel
                    xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
                    <StackPanel.Resources>
                """ + "\n" + linedFlowLayoutTemplate + "\n" + stackLayoutTemplate + "\n" + uniformGridLayoutTemplate
                    + "\n" + """
                            </StackPanel.Resources>
                            <TextBlock Margin="0,0,0,15" TextWrapping="Wrap">
                                Use the options on the right to control different layout customizations to the ItemsView below.
                            </TextBlock>
                            <ItemsView
                                Name="SwappableLayoutsItemsView"
                                Height="400"
                                HorizontalAlignment="Stretch"
                                MaxWidth="500"
                                ItemTemplate="{StaticResource LinedFlowLayoutItemTemplate}">
                                <ItemsView.Layout>
                                    <LinedFlowLayout
                                        ItemsStretch="Fill"
                                        LineHeight="160"
                                        LineSpacing="5"
                                        MinItemSpacing="5"/>
                                </ItemsView.Layout>
                            </ItemsView>
                        </StackPanel>
                        """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let itemsView = try root.findName("SwappableLayoutsItemsView") as! ItemsView
                let layoutPicker: RadioButtons = options.requireElement("LayoutPicker")
                let linedFlowLayoutOptions: StackPanel = options.requireElement("LinedFlowLayoutOptions")
                let stackLayoutOptions: StackPanel = options.requireElement("StackLayoutOptions")
                let uniformGridLayoutOptions: StackPanel = options.requireElement("UniformGridLayoutOptions")
                let lineSpacing: NumberBox = options.requireElement("LineSpacing")
                let minItemSpacing: NumberBox = options.requireElement("MinItemSpacing")
                let smallLineHeight: RadioButton = options.requireElement("SmallLineHeight")
                let largeLineHeight: RadioButton = options.requireElement("LargeLineHeight")
                let spacing: NumberBox = options.requireElement("Spacing")
                let minColumnSpacing: NumberBox = options.requireElement("MinColumnSpacing")
                let minRowSpacing: NumberBox = options.requireElement("MinRowSpacing")
                let maximumRowsOrColumns: NumberBox = options.requireElement("MaximumRowsOrColumns")

                prepare(itemsView)
                // Upstream defers setting this ItemsSource to work around a LinedFlowLayout bug
                Task {
                    itemsView.itemsSource = items(CustomDataObject.getDataObjects(includeAllItems: true))
                }

                // One layout, one template and one settings panel per radio button
                let linedFlowLayout = itemsView.layout as! LinedFlowLayout
                let linedFlowLayoutItemTemplate = root.resources.lookup("LinedFlowLayoutItemTemplate") as? DataTemplate
                let stackLayout = StackLayout()
                stackLayout.spacing = 5
                let stackLayoutItemTemplate = root.resources.lookup("StackLayoutItemTemplate") as? DataTemplate
                let uniformGridLayout = UniformGridLayout()
                uniformGridLayout.minRowSpacing = 5
                uniformGridLayout.minColumnSpacing = 5
                uniformGridLayout.maximumRowsOrColumns = 3
                let uniformGridLayoutItemTemplate = root.resources.lookup("UniformGridLayoutItemTemplate") as? DataTemplate
                let layouts: [(layout: Layout, template: DataTemplate?, settings: StackPanel)] = [
                    (linedFlowLayout, linedFlowLayoutItemTemplate, linedFlowLayoutOptions),
                    (uniformGridLayout, uniformGridLayoutItemTemplate, uniformGridLayoutOptions),
                    (stackLayout, stackLayoutItemTemplate, stackLayoutOptions),
                ]
                layoutPicker.selectionChanged.addHandler { sender, _ in
                    let index = Int((sender as? RadioButtons)?.selectedIndex ?? 0)
                    // A click raises SelectionChanged once with -1 before the new selection
                    guard layouts.indices.contains(index) else { return }
                    let chosen = layouts[index]
                    itemsView.layout = chosen.layout
                    itemsView.itemTemplate = chosen.template
                    for entry in layouts { entry.settings.visibility = entry.settings === chosen.settings ? .visible : .collapsed }
                }

                // Upstream works around a LinedFlowLayout bug: the layout's settings are changed only while its
                // scroll view is at the top. Else the view is scrolled there and the changes wait for ViewChanged.
                var changesAtTop: [() -> Void] = []
                let changeLinedFlowLayout = { (change: @escaping () -> Void) in
                    if (itemsView.scrollView?.verticalOffset ?? 0) != 0 {
                        let options = ScrollingScrollOptions(.disabled, .ignore)
                        _ = try? itemsView.scrollView?.scrollTo(0, 0, options)
                        changesAtTop.append(change)
                    } else {
                        change()
                    }
                }
                itemsView.scrollView?.viewChanged.addHandler { sender, _ in
                    guard (sender?.verticalOffset ?? 1) == 0, !changesAtTop.isEmpty else { return }
                    let pending = changesAtTop
                    changesAtTop = []
                    for change in pending { change() }
                }
                smallLineHeight.checked.addHandler { _, _ in
                    changeLinedFlowLayout { linedFlowLayout.lineHeight = 80 }
                }
                largeLineHeight.checked.addHandler { _, _ in
                    changeLinedFlowLayout { linedFlowLayout.lineHeight = 160 }
                }
                lineSpacing.valueChanged.addHandler { sender, _ in
                    let lineSpacing = sender?.value ?? 0
                    changeLinedFlowLayout {
                        if lineSpacing.isFinite { linedFlowLayout.lineSpacing = lineSpacing }
                        if minItemSpacing.value.isFinite { linedFlowLayout.minItemSpacing = minItemSpacing.value }
                    }
                }
                minItemSpacing.valueChanged.addHandler { sender, _ in
                    let minItemSpacing = sender?.value ?? 0
                    changeLinedFlowLayout {
                        if minItemSpacing.isFinite { linedFlowLayout.minItemSpacing = minItemSpacing }
                        if lineSpacing.value.isFinite { linedFlowLayout.lineSpacing = lineSpacing.value }
                    }
                }

                // The other two layouts change their settings right away
                spacing.valueChanged.addHandler { sender, _ in
                    if let spacing = sender?.value, spacing.isFinite { stackLayout.spacing = spacing }
                }
                minColumnSpacing.valueChanged.addHandler { sender, _ in
                    if let spacing = sender?.value, spacing.isFinite { uniformGridLayout.minColumnSpacing = spacing }
                }
                minRowSpacing.valueChanged.addHandler { sender, _ in
                    if let spacing = sender?.value, spacing.isFinite { uniformGridLayout.minRowSpacing = spacing }
                }
                maximumRowsOrColumns.valueChanged.addHandler { sender, _ in
                    uniformGridLayout.maximumRowsOrColumns = int32(sender?.value ?? 0)
                }
                """,
            options: options,
            wire: { root in
                let itemsView = try root.findName("SwappableLayoutsItemsView") as! ItemsView
                let layoutPicker: RadioButtons = options.requireElement("LayoutPicker")
                let linedFlowLayoutOptions: StackPanel = options.requireElement("LinedFlowLayoutOptions")
                let stackLayoutOptions: StackPanel = options.requireElement("StackLayoutOptions")
                let uniformGridLayoutOptions: StackPanel = options.requireElement("UniformGridLayoutOptions")
                let lineSpacing: NumberBox = options.requireElement("LineSpacing")
                let minItemSpacing: NumberBox = options.requireElement("MinItemSpacing")
                let smallLineHeight: RadioButton = options.requireElement("SmallLineHeight")
                let largeLineHeight: RadioButton = options.requireElement("LargeLineHeight")
                let spacing: NumberBox = options.requireElement("Spacing")
                let minColumnSpacing: NumberBox = options.requireElement("MinColumnSpacing")
                let minRowSpacing: NumberBox = options.requireElement("MinRowSpacing")
                let maximumRowsOrColumns: NumberBox = options.requireElement("MaximumRowsOrColumns")
                prepare(itemsView)
                Task {
                    itemsView.itemsSource = items(CustomDataObject.getDataObjects(includeAllItems: true))
                }
                let linedFlowLayout = itemsView.layout as! LinedFlowLayout
                let linedFlowLayoutItemTemplate = root.resources.lookup("LinedFlowLayoutItemTemplate") as? DataTemplate
                let stackLayout = StackLayout()
                stackLayout.spacing = 5
                let stackLayoutItemTemplate = root.resources.lookup("StackLayoutItemTemplate") as? DataTemplate
                let uniformGridLayout = UniformGridLayout()
                uniformGridLayout.minRowSpacing = 5
                uniformGridLayout.minColumnSpacing = 5
                uniformGridLayout.maximumRowsOrColumns = 3
                let uniformGridLayoutItemTemplate = root.resources.lookup("UniformGridLayoutItemTemplate") as? DataTemplate
                let layouts: [(layout: Layout, template: DataTemplate?, settings: StackPanel)] = [
                    (linedFlowLayout, linedFlowLayoutItemTemplate, linedFlowLayoutOptions),
                    (uniformGridLayout, uniformGridLayoutItemTemplate, uniformGridLayoutOptions),
                    (stackLayout, stackLayoutItemTemplate, stackLayoutOptions),
                ]
                layoutPicker.selectionChanged.addHandler { sender, _ in
                    let index = Int((sender as? RadioButtons)?.selectedIndex ?? 0)
                    // A click raises SelectionChanged once with -1 before the new selection
                    guard layouts.indices.contains(index) else { return }
                    let chosen = layouts[index]
                    itemsView.layout = chosen.layout
                    itemsView.itemTemplate = chosen.template
                    for entry in layouts { entry.settings.visibility = entry.settings === chosen.settings ? .visible : .collapsed }
                }
                var changesAtTop: [() -> Void] = []
                let changeLinedFlowLayout = { (change: @escaping () -> Void) in
                    if (itemsView.scrollView?.verticalOffset ?? 0) != 0 {
                        let options = ScrollingScrollOptions(.disabled, .ignore)
                        _ = try? itemsView.scrollView?.scrollTo(0, 0, options)
                        changesAtTop.append(change)
                    } else {
                        change()
                    }
                }
                itemsView.scrollView?.viewChanged.addHandler { sender, _ in
                    guard (sender?.verticalOffset ?? 1) == 0, !changesAtTop.isEmpty else { return }
                    let pending = changesAtTop
                    changesAtTop = []
                    for change in pending { change() }
                }
                smallLineHeight.checked.addHandler { _, _ in
                    changeLinedFlowLayout { linedFlowLayout.lineHeight = 80 }
                }
                largeLineHeight.checked.addHandler { _, _ in
                    changeLinedFlowLayout { linedFlowLayout.lineHeight = 160 }
                }
                // 清空的 NumberBox 报告 NaN，布局的间距属性拒绝它：非有限值不套用，保留上一个有效值。
                lineSpacing.valueChanged.addHandler { sender, _ in
                    let lineSpacing = sender?.value ?? 0
                    changeLinedFlowLayout {
                        if lineSpacing.isFinite { linedFlowLayout.lineSpacing = lineSpacing }
                        if minItemSpacing.value.isFinite { linedFlowLayout.minItemSpacing = minItemSpacing.value }
                    }
                }
                minItemSpacing.valueChanged.addHandler { sender, _ in
                    let minItemSpacing = sender?.value ?? 0
                    changeLinedFlowLayout {
                        if minItemSpacing.isFinite { linedFlowLayout.minItemSpacing = minItemSpacing }
                        if lineSpacing.value.isFinite { linedFlowLayout.lineSpacing = lineSpacing.value }
                    }
                }
                spacing.valueChanged.addHandler { sender, _ in
                    if let spacing = sender?.value, spacing.isFinite { stackLayout.spacing = spacing }
                }
                minColumnSpacing.valueChanged.addHandler { sender, _ in
                    if let spacing = sender?.value, spacing.isFinite { uniformGridLayout.minColumnSpacing = spacing }
                }
                minRowSpacing.valueChanged.addHandler { sender, _ in
                    if let spacing = sender?.value, spacing.isFinite { uniformGridLayout.minRowSpacing = spacing }
                }
                maximumRowsOrColumns.valueChanged.addHandler { sender, _ in
                    uniformGridLayout.maximumRowsOrColumns = int32(sender?.value ?? 0)
                }
            })
    }

    /// UniformGridLayout 配图片卡片模板；选项栏切换四种选择模式、开关条目调用。
    private static func itemInvocationAndSelection() -> ControlExample {
        let options: Grid = App.context.requireXaml(withString: selectionOptionsXAML)
        let invocationOutput = TextBlock()
        let selectionOutput = TextBlock()
        let outputs = StackPanel()
        outputs.children.append(invocationOutput)
        outputs.children.append(selectionOutput)
        return ControlExample(
            header: tr("ItemsView item invocation and selection"),
            xaml: """
                <Grid
                    xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
                    <Grid.Resources>
                """ + "\n" + uniformGridLayoutTemplate + "\n" + """
                        </Grid.Resources>
                        <Grid.RowDefinitions>
                            <RowDefinition Height="Auto"/>
                            <RowDefinition Height="*"/>
                            <RowDefinition Height="Auto"/>
                        </Grid.RowDefinitions>
                        <RichTextBlock Margin="0,0,0,15" TextWrapping="Wrap">
                            <Paragraph>You can enable four different selection modes on the right.</Paragraph>
                            <Paragraph>
                                <Bold>None</Bold>
                                disables selection all together.</Paragraph>
                            <Paragraph>
                                <Bold>Single</Bold>
                                allows for only one item to be selected in the collection.</Paragraph>
                            <Paragraph>
                                <Bold>Multiple</Bold>
                                causes checkboxes to appear within the items, so that multiple items can be chosen from the collection.</Paragraph>
                            <Paragraph>
                                <Bold>Extended</Bold>
                                allows the user to select multiple items by using Ctrl+Click to select the individual items they want, or Shift+Click to select a range of contiguous items.</Paragraph>
                        </RichTextBlock>
                        <ItemsView
                            Name="SelectionItemsView"
                            Grid.Row="1"
                            Height="400"
                            HorizontalAlignment="Stretch"
                            MaxWidth="500"
                            SelectionMode="Multiple"
                            ItemTemplate="{StaticResource UniformGridLayoutItemTemplate}">
                            <ItemsView.Layout>
                                <UniformGridLayout MaximumRowsOrColumns="3" MinColumnSpacing="5" MinRowSpacing="5"/>
                            </ItemsView.Layout>
                        </ItemsView>
                    </Grid>
                    """,
            swift: """
                let root = try XamlReader.load(xaml) as! Grid
                let itemsView = try root.findName("SelectionItemsView") as! ItemsView
                let selectionModeBox: ComboBox = options.requireElement("SelectionModeBox")
                let invocationCheckBox: CheckBox = options.requireElement("InvocationCheckBox")
                let invocationOutput = TextBlock()
                let selectionOutput = TextBlock()

                itemsView.itemsSource = items(CustomDataObject.getDataObjects(includeAllItems: true))
                prepare(itemsView)
                let selectionModes: [ItemsViewSelectionMode] = [.none, .single, .multiple, .extended]
                selectionModeBox.selectionChanged.addHandler { sender, _ in
                    let index = Int((sender as? ComboBox)?.selectedIndex ?? 0)
                    itemsView.selectionMode = selectionModes[index]
                }
                let setInvocation = { (checkBox: Any?) in
                    invocationOutput.text = ""
                    itemsView.isItemInvokedEnabled = (checkBox as? CheckBox)?.isChecked == true
                }
                invocationCheckBox.checked.addHandler { sender, _ in setInvocation(sender) }
                invocationCheckBox.unchecked.addHandler { sender, _ in setInvocation(sender) }
                itemsView.itemInvoked.addHandler { _, args in
                    guard let item = args?.invokedItem as? CustomDataObject else { return }
                    invocationOutput.text = "You invoked " + item.title + "."
                }
                itemsView.selectionChanged.addHandler { sender, _ in
                    let count = sender?.selectedItems.count ?? 0
                    selectionOutput.text = "You have selected \\(count) item(s)."
                }
                """,
            output: outputs,
            options: options,
            wire: { root in
                let itemsView = try root.findName("SelectionItemsView") as! ItemsView
                let selectionModeBox: ComboBox = options.requireElement("SelectionModeBox")
                let invocationCheckBox: CheckBox = options.requireElement("InvocationCheckBox")
                itemsView.itemsSource = items(CustomDataObject.getDataObjects(includeAllItems: true))
                prepare(itemsView)
                let selectionModes: [ItemsViewSelectionMode] = [.none, .single, .multiple, .extended]
                selectionModeBox.selectionChanged.addHandler { sender, _ in
                    let index = Int((sender as? ComboBox)?.selectedIndex ?? 0)
                    itemsView.selectionMode = selectionModes[index]
                }
                let setInvocation = { (checkBox: Any?) in
                    invocationOutput.text = ""
                    itemsView.isItemInvokedEnabled = (checkBox as? CheckBox)?.isChecked == true
                }
                invocationCheckBox.checked.addHandler { sender, _ in setInvocation(sender) }
                invocationCheckBox.unchecked.addHandler { sender, _ in setInvocation(sender) }
                itemsView.itemInvoked.addHandler { _, args in
                    guard let item = args?.invokedItem as? CustomDataObject else { return }
                    invocationOutput.text = "You invoked " + item.title + "."
                }
                itemsView.selectionChanged.addHandler { sender, _ in
                    let count = sender?.selectedItems.count ?? 0
                    selectionOutput.text = "You have selected \(count) item(s)."
                }
            })
    }

    /// 上游把模板里的 Image / Title / Description / Likes 绑到 CustomDataObject，把容器的 AutomationProperties.Name 绑到 Title。
    /// ItemsView 没有逐项的准备事件，内部的 ItemsRepeater 有。那个 repeater 是控件模板里 ScrollView 的 Content；
    /// ScrollView 自己的模板要到布局时才套上，所以从 Content 取，不走视觉树。
    private static func prepare(_ itemsView: ItemsView) {
        _ = try? itemsView.applyTemplate()
        let repeater = itemsView.scrollView?.content as! ItemsRepeater
        repeater.prepareElements { item, element in
            guard let item = item as? CustomDataObject else { return }
            fill(item, in: element)
            if let container = element as? ItemContainer {
                try? AutomationProperties.setName(container, item.title)
            }
        }
    }

    // 选项栏不进源码显示，经 requireXaml 加载。
    private static let layoutOptionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
                    MinWidth="300">
            <StackPanel.Resources>
                <Style x:Key="DefaultNumberBoxStyle" TargetType="NumberBox">
                    <Setter Property="SpinButtonPlacementMode" Value="Inline"/>
                    <Setter Property="SmallChange" Value="1"/>
                    <Setter Property="HorizontalAlignment" Value="Stretch"/>
                    <Setter Property="HorizontalContentAlignment" Value="Stretch"/>
                    <Setter Property="MaxWidth" Value="250"/>
                    <Setter Property="Margin" Value="0,0,0,16"/>
                </Style>
            </StackPanel.Resources>
            <RadioButtons Name="LayoutPicker" FontWeight="SemiBold" Header="Layout" SelectedIndex="0">
                <RadioButton Content="LinedFlowLayout" FontWeight="Normal" GroupName="ItemsViewLayouts" IsChecked="True"/>
                <RadioButton Content="UniformGridLayout" FontWeight="Normal" GroupName="ItemsViewLayouts"/>
                <RadioButton Content="StackLayout" FontWeight="Normal" GroupName="ItemsViewLayouts"/>
            </RadioButtons>
            <StackPanel Name="LinedFlowLayoutOptions" MinHeight="300">
                <TextBlock Margin="0,15,0,10" FontWeight="SemiBold" Text="LinedFlowLayout settings"/>
                <NumberBox Name="LineSpacing" AutomationProperties.Name="Space between lines" Header="Space between lines"
                           Maximum="100" Minimum="0" Style="{StaticResource DefaultNumberBoxStyle}" Value="5"/>
                <NumberBox Name="MinItemSpacing" AutomationProperties.Name="Minimum space between items on a line"
                           Header="Minimum space between items on a line" Maximum="100" Minimum="0"
                           Style="{StaticResource DefaultNumberBoxStyle}" Value="5"/>
                <RadioButtons Header="Line height">
                    <RadioButton Name="SmallLineHeight" Content="Small" GroupName="LinedFlowLayoutLineHeights"/>
                    <RadioButton Name="LargeLineHeight" Content="Large" GroupName="LinedFlowLayoutLineHeights" IsChecked="True"/>
                </RadioButtons>
            </StackPanel>
            <StackPanel Name="StackLayoutOptions" MinHeight="300" Visibility="Collapsed">
                <TextBlock Margin="0,15,0,10" FontWeight="SemiBold" Text="StackLayout settings"/>
                <NumberBox Name="Spacing" AutomationProperties.Name="Space between rows" Header="Space between rows"
                           Maximum="100" Minimum="0" Style="{StaticResource DefaultNumberBoxStyle}" Value="5"/>
            </StackPanel>
            <StackPanel Name="UniformGridLayoutOptions" MinHeight="300" Visibility="Collapsed">
                <TextBlock Margin="0,15,0,10" FontWeight="SemiBold" Text="UniformGridLayout settings"/>
                <NumberBox Name="MinColumnSpacing" AutomationProperties.Name="Minimum space between columns"
                           Header="Minimum space between columns" Maximum="100" Minimum="0"
                           Style="{StaticResource DefaultNumberBoxStyle}" Value="5"/>
                <NumberBox Name="MinRowSpacing" AutomationProperties.Name="Minimum space between rows"
                           Header="Minimum space between rows" Maximum="100" Minimum="0"
                           Style="{StaticResource DefaultNumberBoxStyle}" Value="5"/>
                <NumberBox Name="MaximumRowsOrColumns"
                           AutomationProperties.Name="Maximum number of items per row before wrapping"
                           Header="Maximum number of items per row before wrapping" Maximum="8" Minimum="1"
                           Style="{StaticResource DefaultNumberBoxStyle}" Value="3"/>
            </StackPanel>
        </StackPanel>
        """

    private static let selectionOptionsXAML = """
        <Grid xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
              xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
              MinWidth="200">
            <Grid.ColumnDefinitions>
                <ColumnDefinition Width="Auto"/>
                <ColumnDefinition Width="*"/>
            </Grid.ColumnDefinitions>
            <Grid.RowDefinitions>
                <RowDefinition Height="Auto"/>
                <RowDefinition Height="Auto"/>
            </Grid.RowDefinitions>
            <TextBlock Margin="0,0,10,0" VerticalAlignment="Center" Text="SelectionMode"/>
            <ComboBox Name="SelectionModeBox" Grid.Column="1" HorizontalAlignment="Stretch"
                      AutomationProperties.Name="selection mode" SelectedIndex="2">
                <ComboBoxItem Content="None"/>
                <ComboBoxItem Content="Single"/>
                <ComboBoxItem Content="Multiple"/>
                <ComboBoxItem Content="Extended"/>
            </ComboBox>
            <TextBlock Grid.Row="1" Margin="0,0,10,0" VerticalAlignment="Center" Text="IsItemInvokedEnabled"/>
            <CheckBox Name="InvocationCheckBox" Grid.Row="1" Grid.Column="1"
                      AutomationProperties.Name="is item invocation enabled?"/>
        </Grid>
        """

    // 上游 Page.Resources 里的四个模板，几个示例共用。缩进按它在示例 XAML 里的位置写（资源块里是 8 格），
    // 结束引号顶格才不会被吃掉。
    private static let imageTemplate = """
                <DataTemplate x:Key="ImageTemplate">
                    <ItemContainer Width="200" Height="140" HorizontalAlignment="Left">
                        <Image
                            Name="Image"
                            Margin="4"
                            HorizontalAlignment="Center"
                            VerticalAlignment="Center"
                            AutomationProperties.AccessibilityView="Raw"
                            Stretch="UniformToFill"/>
                    </ItemContainer>
                </DataTemplate>
        """

    private static let linedFlowLayoutTemplate = """
                <DataTemplate x:Key="LinedFlowLayoutItemTemplate">
                    <ItemContainer>
                        <Grid>
                            <Image
                                Name="Image"
                                MinWidth="70"
                                HorizontalAlignment="Center"
                                VerticalAlignment="Center"
                                Stretch="UniformToFill"/>
                            <StackPanel
                                Height="40"
                                Padding="5,1,5,1"
                                VerticalAlignment="Bottom"
                                Background="{ThemeResource SystemControlBackgroundBaseMediumBrush}"
                                Opacity=".75"
                                Orientation="Vertical">
                                <TextBlock Name="Title" Foreground="{ThemeResource SystemControlForegroundAltHighBrush}"/>
                                <StackPanel Orientation="Horizontal">
                                    <TextBlock
                                        Name="Likes"
                                        Foreground="{ThemeResource SystemControlForegroundAltHighBrush}"
                                        Style="{ThemeResource CaptionTextBlockStyle}"/>
                                    <TextBlock
                                        Foreground="{ThemeResource SystemControlForegroundAltHighBrush}"
                                        Style="{ThemeResource CaptionTextBlockStyle}"
                                        Text=" Likes"/>
                                </StackPanel>
                            </StackPanel>
                        </Grid>
                    </ItemContainer>
                </DataTemplate>
        """

    private static let stackLayoutTemplate = """
                <DataTemplate x:Key="StackLayoutItemTemplate">
                    <ItemContainer>
                        <RelativePanel Width="480" MinHeight="80" MaxHeight="100">
                            <Image
                                Name="Image"
                                Width="24"
                                Height="16"
                                Margin="0,4,0,0"
                                HorizontalAlignment="Center"
                                VerticalAlignment="Center"
                                RelativePanel.AlignLeftWithPanel="True"
                                RelativePanel.AlignTopWithPanel="True"
                                Stretch="UniformToFill"/>
                            <TextBlock
                                Name="Title"
                                Margin="8,0,0,0"
                                RelativePanel.AlignTopWithPanel="True"
                                RelativePanel.RightOf="Image"
                                Style="{StaticResource BaseTextBlockStyle}"/>
                            <TextBlock
                                Name="Description"
                                Margin="0,4,8,4"
                                RelativePanel.Below="Title"
                                Style="{StaticResource CaptionTextBlockStyle}"
                                TextTrimming="WordEllipsis"
                                TextWrapping="Wrap"/>
                        </RelativePanel>
                    </ItemContainer>
                </DataTemplate>
        """

    private static let uniformGridLayoutTemplate = """
                <DataTemplate x:Key="UniformGridLayoutItemTemplate">
                    <ItemContainer>
                        <Grid Width="150">
                            <Image
                                Name="Image"
                                HorizontalAlignment="Center"
                                VerticalAlignment="Center"
                                Stretch="UniformToFill"/>
                            <StackPanel
                                Height="40"
                                Padding="5,1,5,1"
                                VerticalAlignment="Bottom"
                                Background="{ThemeResource SystemControlBackgroundBaseMediumBrush}"
                                Opacity=".75"
                                Orientation="Vertical">
                                <TextBlock Name="Title" Foreground="{ThemeResource SystemControlForegroundAltHighBrush}"/>
                                <StackPanel Orientation="Horizontal">
                                    <TextBlock
                                        Name="Likes"
                                        Foreground="{ThemeResource SystemControlForegroundAltHighBrush}"
                                        Style="{ThemeResource CaptionTextBlockStyle}"/>
                                    <TextBlock
                                        Foreground="{ThemeResource SystemControlForegroundAltHighBrush}"
                                        Style="{ThemeResource CaptionTextBlockStyle}"
                                        Text=" Likes"/>
                                </StackPanel>
                            </StackPanel>
                        </Grid>
                    </ItemContainer>
                </DataTemplate>
        """
}
