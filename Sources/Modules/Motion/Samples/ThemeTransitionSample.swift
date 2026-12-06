import ControlsModule
import CppWinRT
import RsUI
import UWP
import WinAppSDK
import WinUI
import WindowsFoundation

/// ThemeTransition 的示例，对应上游 Samples/ThemeTransition/ThemeTransitionPage.xaml。
/// TODO: 上游每次操作后用 UIHelper.AnnounceActionForAccessibility 向屏幕阅读器播报结果；投影里没有 AutomationPeer，这里没有。
enum ThemeTransitionSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            entrance(),
            reposition(),
            contentRefresh(),
            addDelete(),
            popup(),
        ]
    }

    private static func entrance() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(
            withString: """
                <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
                    <Button Name="AddOne" HorizontalAlignment="Stretch" Content="Add one"/>
                    <Button Name="AddFive" HorizontalAlignment="Stretch" Content="Add five"/>
                    <Button Name="ClearAll" HorizontalAlignment="Stretch" Content="Clear all"/>
                </StackPanel>
                """)
        return ControlExample(
            header: tr("Use the EntranceThemeTransition when adding items to your page."),
            xaml: """
                <StackPanel
                    Name="EntranceStackPanel"
                    Orientation="Horizontal">
                    <StackPanel.ChildrenTransitions>
                        <TransitionCollection>
                            <EntranceThemeTransition IsStaggeringEnabled="True"/>
                        </TransitionCollection>
                    </StackPanel.ChildrenTransitions>
                    <Rectangle Width="50" Height="50" Margin="5" Fill="LightBlue"/>
                    <Rectangle Width="50" Height="50" Margin="5" Fill="LightBlue"/>
                    <Rectangle Width="50" Height="50" Margin="5" Fill="LightBlue"/>
                    <Rectangle Width="50" Height="50" Margin="5" Fill="LightBlue"/>
                    <Rectangle Width="50" Height="50" Margin="5" Fill="LightBlue"/>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let entranceStackPanel = root
                var added: [Rectangle] = []   // the entrance transition is built at the next layout, the element has to be alive then

                // New children slide in and fade in; with IsStaggeringEnabled each one starts a little later than the previous
                let addRectangles = { (count: Int) in
                    for _ in 0..<count {
                        let rectangle = Rectangle()
                        rectangle.width = 50
                        rectangle.height = 50
                        rectangle.margin = Thickness(left: 5, top: 5, right: 5, bottom: 5)
                        rectangle.fill = SolidColorBrush(Colors.lightBlue)
                        entranceStackPanel.children.append(rectangle)
                        added.append(rectangle)
                    }
                }
                addRectangles(1)   // "Add one"
                addRectangles(5)   // "Add five"
                entranceStackPanel.children.clear()   // "Clear all"
                added.removeAll()
                """,
            options: options,
            wire: { root in
                let panel = root as! StackPanel
                // 主题过渡的 storyboard 在下一次布局时才建，建时要经元素的 WinRT 包装对象，包装对象已释放的元素被静默跳过
                // （上游 microsoft-ui-xaml#12936 才改成按需创建）。Swift 在处理器返回时就释放局部包装对象，C# 要等 GC，
                // 所以新建的元素留在这里，直到被 "Clear all" 移除。
                var added: [Rectangle] = []
                let addRectangles = { (count: Int) in
                    for _ in 0..<count {
                        let rectangle = Rectangle()
                        rectangle.width = 50
                        rectangle.height = 50
                        rectangle.margin = Thickness(left: 5, top: 5, right: 5, bottom: 5)
                        rectangle.fill = SolidColorBrush(Colors.lightBlue)
                        panel.children.append(rectangle)
                        added.append(rectangle)
                    }
                }
                let addOne: Button = options.requireElement("AddOne")
                addOne.click.addHandler { _, _ in addRectangles(1) }
                let addFive: Button = options.requireElement("AddFive")
                addFive.click.addHandler { _, _ in addRectangles(5) }
                let clearAll: Button = options.requireElement("ClearAll")
                clearAll.click.addHandler { _, _ in
                    panel.children.clear()
                    added.removeAll()
                }
            })
    }

    private static func reposition() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(
            withString: """
                <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
                    <Button Name="Reposition" HorizontalAlignment="Stretch" Content="Reposition"/>
                </StackPanel>
                """)
        return ControlExample(
            header: tr("Use the RepositionThemeTransition to react to layout changes."),
            xaml: """
                <Grid ColumnDefinitions="Auto,Auto,Auto">
                    <Rectangle Width="75" Height="75" Margin="5" Fill="Red"/>
                    <Rectangle
                        Name="MiddleElement"
                        Grid.Column="1"
                        Width="75"
                        Height="75"
                        Margin="5"
                        Fill="Green"/>
                    <Rectangle
                        Grid.Column="2"
                        Width="75"
                        Height="75"
                        Margin="5"
                        Fill="Blue">
                        <Rectangle.Transitions>
                            <TransitionCollection>
                                <RepositionThemeTransition/>
                            </TransitionCollection>
                        </Rectangle.Transitions>
                    </Rectangle>
                </Grid>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! Grid
                let middleElement = try root.findName("MiddleElement") as! Rectangle

                // Collapsing the green rectangle moves the blue one left; only the blue one slides, it is the one with the transition
                middleElement.visibility = middleElement.visibility == .visible ? .collapsed : .visible
                """,
            options: options,
            wire: { root in
                let middleElement = try root.findName("MiddleElement") as! Rectangle
                let reposition: Button = options.requireElement("Reposition")
                reposition.click.addHandler { _, _ in
                    middleElement.visibility = middleElement.visibility == .visible ? .collapsed : .visible
                }
            })
    }

    private static func contentRefresh() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(
            withString: """
                <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
                    <Button Name="RefreshData" HorizontalAlignment="Stretch" Content="Refresh data"/>
                </StackPanel>
                """)
        return ControlExample(
            header: tr("Use ContentThemeTransition to animate content refreshes."),
            xaml: """
                <ListView Name="ContentList">
                    <ListView.ItemContainerTransitions>
                        <TransitionCollection>
                            <ContentThemeTransition/>
                        </TransitionCollection>
                    </ListView.ItemContainerTransitions>
                </ListView>
                """,
            swift: #"""
                let root = try XamlReader.load(xaml) as! ListView
                root.itemsSource = single_threaded_vector_inspectable((0..<5).map { "Item \($0)" })

                let addItemsToContentListView = {
                    root.itemsSource = single_threaded_vector_inspectable((0..<5).map { "Updated content \($0)" })
                }
                addItemsToContentListView()   // "Refresh data"
                """#,
            options: options,
            wire: { root in
                let list = root as! ListView
                let refresh = {
                    let items = (0..<5).map { "Updated content \($0)" }
                    list.itemsSource = single_threaded_vector_inspectable(items)
                }
                list.itemsSource = single_threaded_vector_inspectable((0..<5).map { "Item \($0)" })
                let refreshData: Button = options.requireElement("RefreshData")
                refreshData.click.addHandler { _, _ in refresh() }
            })
    }

    private static func addDelete() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(
            withString: """
                <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
                    <Button Name="Add" HorizontalAlignment="Stretch" Content="Add"/>
                    <Button Name="Delete" HorizontalAlignment="Stretch" Content="Delete"/>
                    <Button Name="AddAndDelete" HorizontalAlignment="Stretch" Content="Add and Del"/>
                </StackPanel>
                """)
        return ControlExample(
            header: tr("Use AddDeleteThemeTransition to animate adding and removing items from a collection."),
            xaml: """
                <ListView Name="AddRemoveListView">
                    <ListView.ItemContainerTransitions>
                        <TransitionCollection>
                            <AddDeleteThemeTransition/>
                        </TransitionCollection>
                    </ListView.ItemContainerTransitions>
                </ListView>
                """,
            swift: #"""
                let root = try XamlReader.load(xaml) as! ListView

                var itemCount = 10
                for i in 0..<itemCount {
                    let item = ListViewItem()
                    item.content = "Item \(i)"
                    root.items.append(item)
                }

                // Appended items slide in, removed ones slide out
                let add = {
                    let item = ListViewItem()
                    item.content = "New Item \(itemCount)"
                    root.items.append(item)
                    itemCount += 1
                }
                let delete = {
                    guard root.items.size > 0 else { return }
                    root.items.removeAt(0)
                }
                add()               // "Add"
                delete()            // "Delete"
                add()
                delete()            // "Add and Del"
                """#,
            options: options,
            wire: { root in
                let list = root as! ListView
                var itemCount = 10
                for i in 0..<itemCount {
                    let item = ListViewItem()
                    item.content = "Item \(i)"
                    list.items.append(item)
                }
                let add = {
                    let item = ListViewItem()
                    item.content = "New Item \(itemCount)"
                    list.items.append(item)
                    itemCount += 1
                }
                let delete = {
                    guard list.items.size > 0 else { return }
                    list.items.removeAt(0)
                }
                let addButton: Button = options.requireElement("Add")
                addButton.click.addHandler { _, _ in add() }
                let deleteButton: Button = options.requireElement("Delete")
                deleteButton.click.addHandler { _, _ in delete() }
                let addAndDelete: Button = options.requireElement("AddAndDelete")
                addAndDelete.click.addHandler { _, _ in
                    add()
                    delete()
                }
            })
    }

    private static func popup() -> ControlExample {
        ControlExample(
            header: tr("Use PopupThemeTransition to animate opening and closing a popup."),
            xaml: """
                <Grid>
                    <Button
                        Name="ShowPopupButton"
                        Content="Show Popup"/>

                    <Popup Name="ExamplePopup" Margin="-75">
                        <Popup.ChildTransitions>
                            <TransitionCollection>
                                <PopupThemeTransition/>
                            </TransitionCollection>
                        </Popup.ChildTransitions>
                        <Grid>
                            <Ellipse
                                Width="200"
                                Height="200"
                                Fill="{ThemeResource FlyoutBackgroundThemeBrush}"
                                Stroke="{ThemeResource SystemControlForegroundChromeGrayBrush}"
                                StrokeThickness="2"/>
                            <StackPanel Width="200" Margin="24" VerticalAlignment="Center">
                                <TextBlock
                                    Margin="12"
                                    HorizontalAlignment="Center"
                                    FontFamily="Segoe UI"
                                    Text="This is a popup using PopupThemeTransition"
                                    TextAlignment="Center"
                                    TextWrapping="WrapWholeWords"/>
                                <Button
                                    Name="ClosePopupButton"
                                    HorizontalAlignment="Center"
                                    Content="Close Popup"/>
                            </StackPanel>
                        </Grid>
                    </Popup>
                </Grid>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! Grid
                let examplePopup = try root.findName("ExamplePopup") as! Popup
                let showPopupButton = try root.findName("ShowPopupButton") as! Button
                let closePopupButton = try root.findName("ClosePopupButton") as! Button

                showPopupButton.click.addHandler { _, _ in
                    examplePopup.isOpen = true
                    try? closePopupButton.focus(.programmatic)
                }
                closePopupButton.click.addHandler { _, _ in
                    examplePopup.isOpen = false
                    try? showPopupButton.focus(.programmatic)
                }
                """,
            wire: { root in
                let examplePopup = try root.findName("ExamplePopup") as! Popup
                let showPopupButton = try root.findName("ShowPopupButton") as! Button
                let closePopupButton = try root.findName("ClosePopupButton") as! Button
                showPopupButton.click.addHandler { _, _ in
                    examplePopup.isOpen = true
                    try? closePopupButton.focus(.programmatic)
                }
                // 关闭按钮在弹出层里面，它的处理器不能再捕获弹出层（成环）：经外面的按钮找到它。
                closePopupButton.click.addHandler { _, _ in
                    let popup = try (showPopupButton.parent as? Grid)?.findName("ExamplePopup") as? Popup
                    popup?.isOpen = false
                    try? showPopupButton.focus(.programmatic)
                }
            })
    }
}
