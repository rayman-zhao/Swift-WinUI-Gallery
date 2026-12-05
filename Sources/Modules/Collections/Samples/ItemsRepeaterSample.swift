import ControlsModule
import CppWinRT
import RsUI
import UWP
import WinAppSDK
import WinUI
import WindowsFoundation

/// ItemsRepeater 的示例，对应上游 Samples/ItemsRepeater/ItemsRepeaterPage.xaml。上游的模板靠 x:Bind，选择器和两个自定义布局在 C# 里；
/// 这里的模板在代码里填，选择器和布局（ActivityFeedLayout、VariedImageSizeLayout）用 Swift 写。
enum ItemsRepeaterSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            basicNonInteractiveItems(),
            virtualizingScrollableList(),
            // TODO: 上游的 FlowLayout 示例用的是实验性 API（IsExperimental），稳定版 WinAppSDK 提供后再加
            mixedTypeCollection(),
            nestedRepeaters(),
            animatedScrolling(),
            variedImageSizeLayout(),
        ]
    }

    /// 选项栏在三种布局间切换，每种布局配一种画法（横条、竖条、圆）的模板；Add / Remove 改同一个可观察集合。
    private static func basicNonInteractiveItems() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: layoutOptionsXAML)
        return ControlExample(
            header: tr("Basic, non-interactive items laid out by ItemsRepeater"),
            xaml: """
                <ScrollViewer
                    xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
                    MaxHeight="500"
                    HorizontalScrollBarVisibility="Auto"
                    HorizontalScrollMode="Auto"
                    IsVerticalScrollChainingEnabled="False"
                    VerticalScrollBarVisibility="Auto">
                    <ScrollViewer.Resources>
                        <StackLayout x:Key="VerticalStackLayout" Orientation="Vertical" Spacing="8"/>
                        <StackLayout x:Key="HorizontalStackLayout" Orientation="Horizontal" Spacing="8"/>
                        <UniformGridLayout x:Key="UniformGridLayout" MinColumnSpacing="8" MinRowSpacing="8"/>
                        <DataTemplate x:Key="HorizontalBarTemplate">
                            <Border Name="Track" Tag="Horizontal" Background="{ThemeResource SystemChromeLowColor}">
                                <Rectangle Name="Fill" Height="24" HorizontalAlignment="Left" Fill="{ThemeResource SystemAccentColor}"/>
                            </Border>
                        </DataTemplate>
                        <DataTemplate x:Key="VerticalBarTemplate">
                            <Border Name="Track" Tag="Vertical" Background="{ThemeResource SystemChromeLowColor}">
                                <Rectangle Name="Fill" Width="48" VerticalAlignment="Top" Fill="{ThemeResource SystemAccentColor}"/>
                            </Border>
                        </DataTemplate>
                        <DataTemplate x:Key="CircularTemplate">
                            <Grid Tag="Circular">
                                <Ellipse
                                    Name="Track"
                                    HorizontalAlignment="Center"
                                    VerticalAlignment="Center"
                                    Fill="{ThemeResource SystemChromeLowColor}"/>
                                <Ellipse
                                    Name="Fill"
                                    HorizontalAlignment="Center"
                                    VerticalAlignment="Center"
                                    Fill="{ThemeResource SystemAccentColor}"/>
                            </Grid>
                        </DataTemplate>
                    </ScrollViewer.Resources>
                    <ItemsRepeater
                        Name="Repeater"
                        ItemTemplate="{StaticResource HorizontalBarTemplate}"
                        Layout="{StaticResource VerticalStackLayout}"/>
                </ScrollViewer>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! ScrollViewer
                let repeater = try root.findName("Repeater") as! ItemsRepeater
                let addButton: Button = options.requireElement("AddBtn")
                let removeButton: Button = options.requireElement("DeleteBtn")
                let layoutPicker: RadioButtons = options.requireElement("LayoutPicker")

                // The ItemsSource is an observable vector of Bar objects (Models/SampleData.swift)
                let maxLength = 425.0
                let barItems = single_threaded_observable_vector([])!
                for length in [300.0, 25, 175] { try? barItems.Append(Bar(length, maxLength)) }
                repeater.itemsSource = barItems
                // ElementPrepared fires each time an item gets an element, recycled ones included; the template has no bindings
                repeater.prepareElements { item, element in
                    guard let bar = item as? Bar else { return }
                    fill(bar, in: element)
                }

                addButton.click.addHandler { _, _ in
                    try? barItems.Append(Bar(Double(Int.random(in: 0..<425)), maxLength))
                    removeButton.isEnabled = true
                }
                removeButton.click.addHandler { sender, _ in
                    guard let removeButton = sender as? Button, ((try? barItems.get_Size()) ?? 0) > 0 else { return }
                    try? barItems.RemoveAt(0)
                    removeButton.isEnabled = ((try? barItems.get_Size()) ?? 0) > 0
                }

                // Resource keys of the layout and the template that draws the bars its way, and the repeater's MaxWidth
                let styles = [
                    ("VerticalStackLayout", "HorizontalBarTemplate", maxLength + 12),
                    ("HorizontalStackLayout", "VerticalBarTemplate", 6000.0),
                    ("UniformGridLayout", "CircularTemplate", 540.0),
                ]
                layoutPicker.selectionChanged.addHandler { sender, _ in
                    guard let picker = sender as? RadioButtons else { return }
                    let index = Int(picker.selectedIndex)
                    // A click raises SelectionChanged once with -1 before the new selection
                    guard styles.indices.contains(index) else { return }
                    let (layout, template, maxWidth) = styles[index]
                    repeater.layout = root.resources.lookup(layout) as? Layout
                    repeater.itemTemplate = root.resources.lookup(template) as? DataTemplate
                    repeater.maxWidth = maxWidth
                }
                """,
            options: options,
            wire: { root in
                let repeater = try root.findName("Repeater") as! ItemsRepeater
                let addButton: Button = options.requireElement("AddBtn")
                let removeButton: Button = options.requireElement("DeleteBtn")
                let layoutPicker: RadioButtons = options.requireElement("LayoutPicker")
                let maxLength = 425.0
                let barItems = single_threaded_observable_vector([])!
                for length in [300.0, 25, 175] { try? barItems.Append(Bar(length, maxLength)) }
                repeater.itemsSource = barItems
                repeater.prepareElements { item, element in
                    guard let bar = item as? Bar else { return }
                    fill(bar, in: element)
                }

                addButton.click.addHandler { _, _ in
                    try? barItems.Append(Bar(Double(Int.random(in: 0..<425)), maxLength))
                    removeButton.isEnabled = true
                }
                removeButton.click.addHandler { sender, _ in
                    guard let removeButton = sender as? Button, ((try? barItems.get_Size()) ?? 0) > 0 else { return }
                    try? barItems.RemoveAt(0)
                    removeButton.isEnabled = ((try? barItems.get_Size()) ?? 0) > 0
                }

                let styles = [
                    ("VerticalStackLayout", "HorizontalBarTemplate", maxLength + 12),
                    ("HorizontalStackLayout", "VerticalBarTemplate", 6000.0),
                    ("UniformGridLayout", "CircularTemplate", 540.0),
                ]
                layoutPicker.selectionChanged.addHandler { sender, _ in
                    guard let picker = sender as? RadioButtons else { return }
                    let index = Int(picker.selectedIndex)
                    // A click raises SelectionChanged once with -1 before the new selection
                    guard styles.indices.contains(index) else { return }
                    let (layout, template, maxWidth) = styles[index]
                    repeater.layout = root.resources.lookup(layout) as? Layout
                    repeater.itemTemplate = root.resources.lookup(template) as? DataTemplate
                    repeater.maxWidth = maxWidth
                }
            })
    }

    /// 500 个整数，偶数用普通模板、奇数用强调色模板；选项栏在 UniformGridLayout 和自定义的 ActivityFeedLayout 间切换。
    private static func virtualizingScrollableList() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: feedOptionsXAML)
        return ControlExample(
            header: tr("Virtualizing, scrollable list of items laid out by ItemsRepeater"),
            xaml: """
                <ScrollViewer
                    xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
                    Height="400"
                    Padding="0,0,16,0"
                    IsVerticalScrollChainingEnabled="False">
                    <ScrollViewer.Resources>
                        <DataTemplate x:Key="NormalItemTemplate">
                            <Border Background="{ThemeResource SystemChromeLowColor}">
                                <TextBlock Name="Text" HorizontalAlignment="Center" VerticalAlignment="Center"/>
                            </Border>
                        </DataTemplate>
                        <DataTemplate x:Key="AccentItemTemplate">
                            <Border Background="{ThemeResource SystemAccentColor}">
                                <TextBlock
                                    Name="Text"
                                    HorizontalAlignment="Center"
                                    VerticalAlignment="Center"
                                    Foreground="{ThemeResource SystemControlForegroundChromeWhiteBrush}"/>
                            </Border>
                        </DataTemplate>
                    </ScrollViewer.Resources>
                    <ItemsRepeater Name="NumbersRepeater" Margin="0,0,12,0" HorizontalAlignment="Stretch"/>
                </ScrollViewer>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! ScrollViewer
                let repeater = try root.findName("NumbersRepeater") as! ItemsRepeater
                let layoutPicker: RadioButtons = options.requireElement("LayoutPicker")

                // 500 numbers in an observable vector
                let numbers = items((0..<500).map(Int32.init))
                repeater.itemsSource = numbers
                // ItemTemplate takes a template or a selector: NumberTemplateSelector returns the normal template for even numbers,
                // the accent one for odd ones
                let selector = NumberTemplateSelector()
                selector.normal = root.resources.lookup("NormalItemTemplate") as? DataTemplate
                selector.accent = root.resources.lookup("AccentItemTemplate") as? DataTemplate
                repeater.itemTemplate = selector
                repeater.prepareElements { item, element in
                    element.textBlock("Text").text = String(boxedInt32(item) ?? 0)
                }

                // A uniform grid of 108x108 cells, and upstream's custom ActivityFeedLayout (Layouts/ActivityFeedLayout.cs):
                // three items per row, one of them twice as wide
                let uniformGrid = UniformGridLayout()
                uniformGrid.minItemWidth = 108
                uniformGrid.minItemHeight = 108
                uniformGrid.minRowSpacing = 12
                uniformGrid.minColumnSpacing = 12
                let feedLayout = ActivityFeedLayout()
                feedLayout.columnSpacing = 12
                feedLayout.rowSpacing = 12
                feedLayout.minItemSize = Size(width: 80, height: 108)
                let layouts: [VirtualizingLayout] = [uniformGrid, feedLayout]
                repeater.layout = layouts[Int(layoutPicker.selectedIndex)]
                layoutPicker.selectionChanged.addHandler { sender, _ in
                    guard let picker = sender as? RadioButtons else { return }
                    let index = Int(picker.selectedIndex)
                    // A click raises SelectionChanged once with -1 before the new selection
                    guard layouts.indices.contains(index) else { return }
                    repeater.layout = layouts[index]
                }
                """,
            options: options,
            stretches: true,
            wire: { root in
                let repeater = try root.findName("NumbersRepeater") as! ItemsRepeater
                let layoutPicker: RadioButtons = options.requireElement("LayoutPicker")
                let numbers = items((0..<500).map(Int32.init))
                repeater.itemsSource = numbers
                let selector = NumberTemplateSelector()
                selector.normal = root.resources.lookup("NormalItemTemplate") as? DataTemplate
                selector.accent = root.resources.lookup("AccentItemTemplate") as? DataTemplate
                repeater.itemTemplate = selector
                repeater.prepareElements { item, element in
                    element.textBlock("Text").text = String(boxedInt32(item) ?? 0)
                }

                let uniformGrid = UniformGridLayout()
                uniformGrid.minItemWidth = 108
                uniformGrid.minItemHeight = 108
                uniformGrid.minRowSpacing = 12
                uniformGrid.minColumnSpacing = 12
                let feedLayout = ActivityFeedLayout()
                feedLayout.columnSpacing = 12
                feedLayout.rowSpacing = 12
                feedLayout.minItemSize = Size(width: 80, height: 108)
                let layouts: [VirtualizingLayout] = [uniformGrid, feedLayout]
                repeater.layout = layouts[Int(layoutPicker.selectedIndex)]
                layoutPicker.selectionChanged.addHandler { sender, _ in
                    guard let picker = sender as? RadioButtons else { return }
                    let index = Int(picker.selectedIndex)
                    // A click raises SelectionChanged once with -1 before the new selection
                    guard layouts.indices.contains(index) else { return }
                    repeater.layout = layouts[index]
                }
            })
    }

    /// 同一个集合里既有整数又有字符串，选择器按类型挑模板。
    private static func mixedTypeCollection() -> ControlExample {
        ControlExample(
            header: tr("ItemsRepeater with mixed-type collection"),
            xaml: """
                <StackPanel
                    xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
                    <StackPanel.Resources>
                        <DataTemplate x:Key="StringDataTemplate">
                            <Grid Margin="10" Background="{ThemeResource SystemControlBackgroundAccentBrush}">
                                <TextBlock
                                    Name="Text"
                                    Padding="10"
                                    HorizontalAlignment="Center"
                                    VerticalAlignment="Center"
                                    Foreground="{ThemeResource SystemControlForegroundChromeWhiteBrush}"
                                    TextWrapping="Wrap"/>
                            </Grid>
                        </DataTemplate>
                        <DataTemplate x:Key="IntDataTemplate">
                            <Grid Margin="10" Background="{ThemeResource SystemControlBackgroundChromeMediumBrush}">
                                <TextBlock
                                    Name="Text"
                                    Padding="10"
                                    HorizontalAlignment="Center"
                                    VerticalAlignment="Center"
                                    Style="{StaticResource HeaderTextBlockStyle}"/>
                            </Grid>
                        </DataTemplate>
                    </StackPanel.Resources>
                    <TextBlock TextWrapping="Wrap">
                        This is an ItemsRepeater that displays both integer and string items. It uses a DataTemplateSelector to choose the correct layout for each of its items.
                    </TextBlock>
                    <ItemsRepeater Name="MixedTypeRepeater" Margin="0,0,12,0" HorizontalAlignment="Stretch">
                        <ItemsRepeater.Layout>
                            <UniformGridLayout MinItemHeight="200" MinItemWidth="200"/>
                        </ItemsRepeater.Layout>
                    </ItemsRepeater>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let repeater = try root.findName("MixedTypeRepeater") as! ItemsRepeater

                // Numbers and strings: the selector picks a template by the item's type (Int32 comes back boxed, see boxedInt32)
                let data: [Any] = [
                    Int32(64),
                    "Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.",
                    Int32(128),
                    "Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat.",
                    Int32(256),
                    "Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur.",
                    Int32(512),
                    "Excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia deserunt mollit anim id est laborum.",
                    Int32(1024),
                ]
                repeater.itemsSource = items(data)
                // ItemTemplate takes a template or a selector: StringOrIntTemplateSelector picks one by the item's type
                let selector = StringOrIntTemplateSelector()
                selector.stringTemplate = root.resources.lookup("StringDataTemplate") as? DataTemplate
                selector.intTemplate = root.resources.lookup("IntDataTemplate") as? DataTemplate
                repeater.itemTemplate = selector
                repeater.prepareElements { item, element in
                    element.textBlock("Text").text = boxedInt32(item).map { String($0) } ?? boxedString(item) ?? ""
                }
                """,
            wire: { root in
                let repeater = try root.findName("MixedTypeRepeater") as! ItemsRepeater
                let data: [Any] = [
                    Int32(64),
                    "Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.",
                    Int32(128),
                    "Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat.",
                    Int32(256),
                    "Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur.",
                    Int32(512),
                    "Excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia deserunt mollit anim id est laborum.",
                    Int32(1024),
                ]
                repeater.itemsSource = items(data)
                let selector = StringOrIntTemplateSelector()
                selector.stringTemplate = root.resources.lookup("StringDataTemplate") as? DataTemplate
                selector.intTemplate = root.resources.lookup("IntDataTemplate") as? DataTemplate
                repeater.itemTemplate = selector
                repeater.prepareElements { item, element in
                    element.textBlock("Text").text = boxedInt32(item).map { String($0) } ?? boxedString(item) ?? ""
                }
            })
    }

    /// 外层 repeater 列出四个类别，类别模板里再放一个横向的 repeater 列各项。
    private static func nestedRepeaters() -> ControlExample {
        ControlExample(
            header: tr("Laying out nested ItemsRepeaters"),
            xaml: """
                <ScrollViewer
                    xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
                    HorizontalScrollBarVisibility="Auto"
                    HorizontalScrollMode="Auto">
                    <ScrollViewer.Resources>
                        <DataTemplate x:Key="StringDataTemplateColor">
                            <Grid Margin="10,0,10,10" Background="{ThemeResource SystemControlBackgroundAccentBrush}">
                                <TextBlock
                                    Name="Text"
                                    Padding="10"
                                    HorizontalAlignment="Center"
                                    VerticalAlignment="Center"
                                    Foreground="{ThemeResource SystemControlForegroundAltHighBrush}"
                                    TextWrapping="Wrap"/>
                            </Grid>
                        </DataTemplate>
                        <DataTemplate x:Key="CategoryTemplate">
                            <StackPanel>
                                <TextBlock Name="CategoryName" Padding="8" Style="{StaticResource TitleTextBlockStyle}"/>
                                <ItemsRepeater Name="InnerRepeater" ItemTemplate="{StaticResource StringDataTemplateColor}">
                                    <ItemsRepeater.Layout>
                                        <StackLayout Orientation="Horizontal"/>
                                    </ItemsRepeater.Layout>
                                </ItemsRepeater>
                            </StackPanel>
                        </DataTemplate>
                    </ScrollViewer.Resources>
                    <ItemsRepeater Name="OuterRepeater" VerticalAlignment="Top" ItemTemplate="{StaticResource CategoryTemplate}">
                        <ItemsRepeater.Layout>
                            <StackLayout Orientation="Vertical"/>
                        </ItemsRepeater.Layout>
                    </ItemsRepeater>
                </ScrollViewer>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! ScrollViewer
                let outerRepeater = try root.findName("OuterRepeater") as! ItemsRepeater

                let categories = [
                    NestedCategory("Fruits", ["Apricots", "Bananas", "Grapes", "Strawberries", "Watermelon", "Plums", "Blueberries"]),
                    NestedCategory("Vegetables", ["Broccoli", "Spinach", "Sweet potato", "Cauliflower", "Onion", "Brussels sprouts", "Carrots"]),
                    NestedCategory("Grains", ["Rice", "Quinoa", "Pasta", "Bread", "Farro", "Oats", "Barley"]),
                    NestedCategory("Proteins", ["Steak", "Chicken", "Tofu", "Salmon", "Pork", "Chickpeas", "Eggs"]),
                ]
                outerRepeater.itemsSource = items(categories)
                // The category template has no bindings: fill in the name and give the inner repeater its items
                outerRepeater.prepareElements { item, element in
                    guard let category = item as? NestedCategory,
                        let innerRepeater = try? element.findName("InnerRepeater") as? ItemsRepeater
                    else { return }
                    element.textBlock("CategoryName").text = category.categoryName
                    innerRepeater.itemsSource = single_threaded_observable_vector(category.categoryItems)
                    // The element is reused for other categories; prepareElements itself only once per element
                    innerRepeater.whenFirstPrepared {
                        innerRepeater.prepareElements { item, element in
                            element.textBlock("Text").text = boxedString(item) ?? ""
                        }
                    }
                }
                """,
            wire: { root in
                let outerRepeater = try root.findName("OuterRepeater") as! ItemsRepeater
                let categories = [
                    NestedCategory("Fruits", ["Apricots", "Bananas", "Grapes", "Strawberries", "Watermelon", "Plums", "Blueberries"]),
                    NestedCategory("Vegetables", ["Broccoli", "Spinach", "Sweet potato", "Cauliflower", "Onion", "Brussels sprouts", "Carrots"]),
                    NestedCategory("Grains", ["Rice", "Quinoa", "Pasta", "Bread", "Farro", "Oats", "Barley"]),
                    NestedCategory("Proteins", ["Steak", "Chicken", "Tofu", "Salmon", "Pork", "Chickpeas", "Eggs"]),
                ]
                outerRepeater.itemsSource = items(categories)
                outerRepeater.prepareElements { item, element in
                    guard let category = item as? NestedCategory,
                        let innerRepeater = try? element.findName("InnerRepeater") as? ItemsRepeater
                    else { return }
                    element.textBlock("CategoryName").text = category.categoryName
                    innerRepeater.itemsSource = single_threaded_observable_vector(category.categoryItems)
                    innerRepeater.whenFirstPrepared {
                        innerRepeater.prepareElements { item, element in
                            element.textBlock("Text").text = boxedString(item) ?? ""
                        }
                    }
                }
            })
    }

    /// 一列颜色按钮，离视口中心越远缩得越小；点一个，右边的矩形换成那种颜色。
    private static func animatedScrolling() -> ControlExample {
        ControlExample(
            header: tr("Animated Scrolling and Content Display"),
            xaml: """
                <Grid
                    xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
                    <Grid.ColumnDefinitions>
                        <ColumnDefinition Width="1*"/>
                        <ColumnDefinition Width="1*"/>
                    </Grid.ColumnDefinitions>
                    <ScrollViewer Name="AnimatedScrollViewer" Grid.Column="0" Width="250" Height="175">
                        <ItemsRepeater Name="AnimatedScrollRepeater">
                            <ItemsRepeater.ItemTemplate>
                                <DataTemplate>
                                    <Button
                                        Name="ColorButton"
                                        HorizontalAlignment="Stretch"
                                        Foreground="{ThemeResource TextFillColorInverseBrush}"/>
                                </DataTemplate>
                            </ItemsRepeater.ItemTemplate>
                        </ItemsRepeater>
                    </ScrollViewer>
                    <Rectangle
                        Name="ColorRectangle"
                        Grid.Column="1"
                        Width="150"
                        Height="150"
                        Margin="10,0,0,0"
                        AutomationProperties.Name="ColorRectangle"
                        Stroke="{ThemeResource SystemControlForegroundBaseHighBrush}"/>
                </Grid>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! Grid
                let scrollViewer = try root.findName("AnimatedScrollViewer") as! ScrollViewer
                let repeater = try root.findName("AnimatedScrollRepeater") as! ItemsRepeater
                let colorRectangle = try root.findName("ColorRectangle") as! Rectangle

                let colors = [
                    "Blue", "BlueViolet", "Crimson", "DarkCyan", "DarkGoldenrod", "DarkMagenta", "DarkOliveGreen", "DarkRed",
                    "DarkSlateBlue", "DeepPink", "IndianRed", "MediumSlateBlue", "Maroon", "MidnightBlue", "Peru", "SaddleBrown",
                    "SteelBlue", "OrangeRed", "Firebrick", "DarkKhaki",
                ]
                repeater.itemsSource = single_threaded_observable_vector(colors)
                // The button that was clicked and the index of the one that had focus last
                var lastSelected: Button?
                var focusedIndex: Int32 = -1

                // The template has no bindings: each element gets its color, its click handler and its scale animation.
                // whenFirstPrepared: elements are recycled, the handlers go on once per element.
                repeater.prepareElements { item, element in
                    guard let button = element as? Button, let color = boxedString(item) else { return }
                    button.content = color
                    button.background = brush(named: color)
                    button.whenFirstPrepared {
                        scaleWithViewportCenter(button, in: scrollViewer)
                        button.click.addHandler { sender, _ in
                            // The element is recycled for other colors: read the color back from the button
                            guard let button = sender as? Button, let color = boxedString(button.content) else { return }
                            colorRectangle.fill = button.background
                            // Screen readers hear the selected button as "<color>, selected"; the previous one gets its name back
                            if let previous = lastSelected {
                                try? AutomationProperties.setName(previous, boxedString(previous.content) ?? "")
                            }
                            try? AutomationProperties.setName(button, color + " , selected")
                            lastSelected = button
                        }
                    }
                }

                // GotFocus bubbles from the focused button up to the repeater: one handler for all elements,
                // and the repeater comes from sender
                repeater.gotFocus.addHandler { sender, args in
                    guard let repeater = sender as? ItemsRepeater, let button = args?.originalSource as? Button else { return }
                    focusedIndex = (try? repeater.getElementIndex(button)) ?? -1
                    // Bring the focused button to the middle of the viewport
                    let options = BringIntoViewOptions()
                    options.verticalAlignmentRatio = 0.5
                    options.animationDesired = true
                    try? button.startBringIntoView(options)
                }

                // Focus coming back into the repeater from outside lands on the button that was focused last
                repeater.gettingFocus.addHandler { sender, args in
                    guard let repeater = sender as? ItemsRepeater, let args, focusedIndex != -1,
                        let lastFocus = args.oldFocusedElement as? UIElement,
                        (try? repeater.getElementIndex(lastFocus)) == -1,
                        let item = try? repeater.tryGetElement(focusedIndex)
                    else { return }
                    args.newFocusedElement = item
                }
                repeater.keyDown.addHandler { sender, args in
                    guard let repeater = sender as? ItemsRepeater, let args, !args.handled else { return }
                    let last = repeater.itemsSourceView?.count ?? 0
                    let target: Int32? = switch args.key {
                    case .home: focusedIndex == 0 ? nil : 0
                    case .end: focusedIndex == last - 1 ? nil : last - 1
                    default: nil
                    }
                    guard let target, let element = try? repeater.getOrCreateElement(target) else { return }
                    try? element.startBringIntoView()
                    _ = try? (element as? Control)?.focus(.programmatic)
                    args.handled = true
                }
                """,
            wire: { root in
                let scrollViewer = try root.findName("AnimatedScrollViewer") as! ScrollViewer
                let repeater = try root.findName("AnimatedScrollRepeater") as! ItemsRepeater
                let colorRectangle = try root.findName("ColorRectangle") as! Rectangle
                let colors = [
                    "Blue", "BlueViolet", "Crimson", "DarkCyan", "DarkGoldenrod", "DarkMagenta", "DarkOliveGreen", "DarkRed",
                    "DarkSlateBlue", "DeepPink", "IndianRed", "MediumSlateBlue", "Maroon", "MidnightBlue", "Peru", "SaddleBrown",
                    "SteelBlue", "OrangeRed", "Firebrick", "DarkKhaki",
                ]
                repeater.itemsSource = single_threaded_observable_vector(colors)
                var lastSelected: Button?
                var focusedIndex: Int32 = -1
                repeater.prepareElements { item, element in
                    guard let button = element as? Button, let color = boxedString(item) else { return }
                    button.content = color
                    button.background = brush(named: color)
                    button.whenFirstPrepared {
                        scaleWithViewportCenter(button, in: scrollViewer)
                        button.click.addHandler { sender, _ in
                            // The element is recycled for other colors: read the color back from the button
                            guard let button = sender as? Button, let color = boxedString(button.content) else { return }
                            colorRectangle.fill = button.background
                            if let previous = lastSelected {
                                try? AutomationProperties.setName(previous, boxedString(previous.content) ?? "")
                            }
                            try? AutomationProperties.setName(button, color + " , selected")
                            lastSelected = button
                        }
                    }
                }
                // GotFocus bubbles from the focused button up to the repeater: one handler for all elements,
                // and the repeater comes from sender
                repeater.gotFocus.addHandler { sender, args in
                    guard let repeater = sender as? ItemsRepeater, let button = args?.originalSource as? Button else { return }
                    focusedIndex = (try? repeater.getElementIndex(button)) ?? -1
                    let options = BringIntoViewOptions()
                    options.verticalAlignmentRatio = 0.5
                    options.animationDesired = true
                    try? button.startBringIntoView(options)
                }
                repeater.gettingFocus.addHandler { sender, args in
                    guard let repeater = sender as? ItemsRepeater, let args, focusedIndex != -1,
                        let lastFocus = args.oldFocusedElement as? UIElement,
                        (try? repeater.getElementIndex(lastFocus)) == -1,
                        let item = try? repeater.tryGetElement(focusedIndex)
                    else { return }
                    args.newFocusedElement = item
                }
                repeater.keyDown.addHandler { sender, args in
                    guard let repeater = sender as? ItemsRepeater, let args, !args.handled else { return }
                    let last = repeater.itemsSourceView?.count ?? 0
                    let target: Int32? =
                        switch args.key {
                        case .home: focusedIndex == 0 ? nil : 0
                        case .end: focusedIndex == last - 1 ? nil : last - 1
                        default: nil
                        }
                    guard let target, let element = try? repeater.getOrCreateElement(target) else { return }
                    try? element.startBringIntoView()
                    _ = try? (element as? Control)?.focus(.programmatic)
                    args.handled = true
                }
            })
    }

    /// 上游 Layouts/VariedImageSizeLayout.cs：条目依次放进最矮的一列，高度各不相同；右侧按食材筛选、按食材数排序。
    private static func variedImageSizeLayout() -> ControlExample {
        ControlExample(
            header: tr("Virtualized, Content-Heavy Layout with Filtering and Sorting"),
            xaml: """
                <Grid
                    xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
                    Height="600">
                    <Grid.ColumnDefinitions>
                        <ColumnDefinition Width="1*"/>
                        <ColumnDefinition Width="1*"/>
                    </Grid.ColumnDefinitions>
                    <ScrollViewer>
                        <ScrollViewer.Resources>
                            <DataTemplate x:Key="RecipeTemplate">
                                <StackPanel
                                    Margin="5"
                                    Background="{ThemeResource SystemControlBackgroundBaseLowBrush}"
                                    BorderThickness="1">
                                    <StackPanel Name="Swatch" Height="75" Margin="8" Opacity=".8">
                                        <TextBlock
                                            Name="Number"
                                            Padding="12"
                                            FontSize="35"
                                            Foreground="{ThemeResource SystemControlForegroundAltHighBrush}"
                                            TextAlignment="Center"/>
                                    </StackPanel>
                                    <TextBlock
                                        Name="RecipeName"
                                        Margin="15,0,10,0"
                                        Style="{StaticResource TitleTextBlockStyle}"
                                        TextWrapping="Wrap"/>
                                    <TextBlock
                                        Name="Ingredients"
                                        Margin="0,0,15,15"
                                        Style="{StaticResource BodyTextBlockStyle}"/>
                                </StackPanel>
                            </DataTemplate>
                        </ScrollViewer.Resources>
                        <ItemsRepeater Name="VariedImageSizeRepeater" ItemTemplate="{StaticResource RecipeTemplate}"/>
                    </ScrollViewer>
                    <StackPanel Grid.Column="1" Margin="10,0,0,0">
                        <TextBox
                            Name="FilterRecipes"
                            Width="200"
                            Margin="0,0,0,20"
                            HorizontalAlignment="Left"
                            VerticalAlignment="Top"
                            Header="Filter by ingredient..."/>
                        <TextBlock Margin="0,0,0,10" Text="Sort by number of ingredients"/>
                        <Button Name="SortAscending" Margin="0,0,0,5" Content="Least to most"/>
                        <Button Name="SortDescending" Content="Most to least"/>
                    </StackPanel>
                </Grid>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! Grid
                let repeater = try root.findName("VariedImageSizeRepeater") as! ItemsRepeater
                let filterBox = try root.findName("FilterRecipes") as! TextBox
                let sortAscending = try root.findName("SortAscending") as! Button
                let sortDescending = try root.findName("SortDescending") as! Button

                // 1000 recipes, each with 4 to 7 ingredients (Models/SampleData.swift)
                let recipes = Recipe.getRecipeList()
                let recipeItems = single_threaded_observable_vector([])!
                repeater.itemsSource = recipeItems
                var descending = false
                let layout = VariedImageSizeLayout()
                layout.width = 200
                repeater.layout = layout
                // The template has no bindings: fill a recipe in when its element is prepared
                repeater.prepareElements { item, element in
                    guard let recipe = item as? Recipe else { return }
                    (try? element.findName("Swatch") as? StackPanel)?.background = brush(named: recipe.color)
                    element.textBlock("Number").text = String(recipe.num)
                    element.textBlock("RecipeName").text = recipe.name
                    element.textBlock("Ingredients").text = recipe.ingredients
                }

                // Filter by ingredient, then sort by the number of ingredients; the repeater shows the result.
                // The handler reads the text from its sender: capturing the TextBox in its own handler would keep both alive.
                let showFiltered = { (filter: String) in
                    let shown = recipes.filter { filter.isEmpty || $0.ingredients.range(of: filter, options: .caseInsensitive) != nil }
                    // Sort by the number of ingredients; recipes with the same count stay in numeric order.
                    // (Upstream's OrderBy is stable; sorted(by:) is not.)
                    let sorted = shown.sorted {
                        if $0.ingredientList.count != $1.ingredientList.count {
                            return descending
                                ? $0.ingredientList.count > $1.ingredientList.count
                                : $0.ingredientList.count < $1.ingredientList.count
                        }
                        return $0.num < $1.num
                    }
                    // The vector's content is replaced in place: assigning a new ItemsSource leaves the realized elements on their old items
                    try? recipeItems.Clear()
                    for recipe in sorted { try? recipeItems.Append(recipe) }
                }
                showFiltered("")
                filterBox.textChanged.addHandler { sender, _ in
                    showFiltered((sender as? TextBox)?.text ?? "")
                }
                sortAscending.click.addHandler { _, _ in
                    descending = false
                    showFiltered(filterBox.text)
                }
                sortDescending.click.addHandler { _, _ in
                    descending = true
                    showFiltered(filterBox.text)
                }
                """,
            wire: { root in
                let repeater = try root.findName("VariedImageSizeRepeater") as! ItemsRepeater
                let filterBox = try root.findName("FilterRecipes") as! TextBox
                let sortAscending = try root.findName("SortAscending") as! Button
                let sortDescending = try root.findName("SortDescending") as! Button
                let recipes = Recipe.getRecipeList()
                let recipeItems = single_threaded_observable_vector([])!
                repeater.itemsSource = recipeItems
                var descending = false
                let layout = VariedImageSizeLayout()
                layout.width = 200
                repeater.layout = layout
                repeater.prepareElements { item, element in
                    guard let recipe = item as? Recipe else { return }
                    (try? element.findName("Swatch") as? StackPanel)?.background = brush(named: recipe.color)
                    element.textBlock("Number").text = String(recipe.num)
                    element.textBlock("RecipeName").text = recipe.name
                    element.textBlock("Ingredients").text = recipe.ingredients
                }
                let showFiltered = { (filter: String) in
                    let shown = recipes.filter { filter.isEmpty || $0.ingredients.range(of: filter, options: .caseInsensitive) != nil }
                    // Sort by the number of ingredients; recipes with the same count stay in numeric order.
                    // (Upstream's OrderBy is stable; sorted(by:) is not.)
                    let sorted = shown.sorted {
                        if $0.ingredientList.count != $1.ingredientList.count {
                            return descending
                                ? $0.ingredientList.count > $1.ingredientList.count
                                : $0.ingredientList.count < $1.ingredientList.count
                        }
                        return $0.num < $1.num
                    }
                    // The vector's content is replaced in place: assigning a new ItemsSource leaves the realized elements on their old items
                    try? recipeItems.Clear()
                    for recipe in sorted { try? recipeItems.Append(recipe) }
                }
                showFiltered("")
                filterBox.textChanged.addHandler { sender, _ in
                    showFiltered((sender as? TextBox)?.text ?? "")
                }
                sortAscending.click.addHandler { _, _ in
                    descending = false
                    showFiltered(filterBox.text)
                }
                sortDescending.click.addHandler { _, _ in
                    descending = true
                    showFiltered(filterBox.text)
                }
            })
    }

    /// 三种模板的轨道与填充都叫 Track / Fill，根元素的 Tag 说明画法：横条量宽，竖条量高，圆两者都量。
    private static func fill(_ bar: Bar, in element: FrameworkElement) {
        let track: FrameworkElement = try! element.findName("Track") as! FrameworkElement
        let mark: FrameworkElement = try! element.findName("Fill") as! FrameworkElement
        // XAML set the tag: it comes back as a WinRT box, not as a Swift String
        switch boxedString(element.tag) {
        case "Horizontal":
            track.width = bar.maxLength
            mark.width = bar.length
        case "Vertical":
            track.height = bar.maxHeight
            mark.height = bar.height
        default:
            track.width = bar.maxDiameter
            track.height = bar.maxDiameter
            mark.width = bar.diameter
            mark.height = bar.diameter
        }
    }

    /// 上游的 OnElementPrepared：元素离视口中心越远缩得越小（最小 75%），中心点取元素正中。
    private static func scaleWithViewportCenter(_ element: UIElement, in scrollViewer: ScrollViewer) {
        guard let item = try? ElementCompositionPreview.getElementVisual(element),
            let viewport = try? ElementCompositionPreview.getElementVisual(scrollViewer),
            let scroll = try? ElementCompositionPreview.getScrollViewerManipulationPropertySet(scrollViewer),
            let scale = try? scroll.compositor.createExpressionAnimation()
        else { return }
        try? scale.setReferenceParameter("svVisual", viewport)
        try? scale.setReferenceParameter("scrollProperties", scroll)
        try? scale.setReferenceParameter("item", item)
        scale.expression =
            "1 - abs((svVisual.Size.Y/2 - scrollProperties.Translation.Y) - (item.Offset.Y + item.Size.Y/2))*(.25/(svVisual.Size.Y/2))"
        try? item.startAnimation("Scale.X", scale)
        try? item.startAnimation("Scale.Y", scale)
        if let center = try? scroll.compositor.createExpressionAnimation() {
            try? center.setReferenceParameter("item", item)
            center.expression = "Vector3(item.Size.X/2, item.Size.Y/2, 0)"
            try? item.startAnimation("CenterPoint", center)
        }
    }

    // 选项栏不进源码显示，经 requireXaml 加载。
    private static let layoutOptionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
            <Button Name="AddBtn" MinWidth="150" Content="Add Item"/>
            <Button Name="DeleteBtn" MinWidth="150" Content="Remove Item"/>
            <RadioButtons Name="LayoutPicker" Header="Layout" SelectedIndex="0">
                <RadioButton Content="StackLayout - Vertical" GroupName="BarLayout" IsChecked="True"/>
                <RadioButton Content="StackLayout - Horizontal" GroupName="BarLayout"/>
                <RadioButton Content="UniformGridLayout" GroupName="BarLayout"/>
            </RadioButtons>
        </StackPanel>
        """

    private static let feedOptionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
            <RadioButtons Name="LayoutPicker" Header="Layout" SelectedIndex="1">
                <RadioButton Content="Uniform grid" GroupName="NumberLayout"/>
                <RadioButton Content="Custom virtualizing layout" GroupName="NumberLayout" IsChecked="True"/>
            </RadioButtons>
        </StackPanel>
        """
}

/// 上游的 MyDataTemplateSelector：偶数用普通模板，奇数用强调色模板。
final class NumberTemplateSelector: DataTemplateSelector, @unchecked Sendable {
    nonisolated override init() { super.init() }

    var normal: DataTemplate?
    var accent: DataTemplate?

    override func selectTemplateCore(_ item: Any!) throws -> DataTemplate! {
        (boxedInt32(item) ?? 0) % 2 == 0 ? normal : accent
    }
}

/// 上游的 StringOrIntTemplateSelector：字符串用 StringDataTemplate，整数用 IntDataTemplate。
final class StringOrIntTemplateSelector: DataTemplateSelector, @unchecked Sendable {
    nonisolated override init() { super.init() }

    var stringTemplate: DataTemplate?
    var intTemplate: DataTemplate?

    override func selectTemplateCore(_ item: Any!) throws -> DataTemplate! {
        boxedInt32(item) != nil ? intTemplate : stringTemplate
    }
}
