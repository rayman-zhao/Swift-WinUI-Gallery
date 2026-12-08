import ControlsModule
import Foundation
import RsUI
import WinAppSDK
import WinUI
import WindowsFoundation

/// TabView 的示例，对应上游 Samples/TabView/TabViewPage.xaml。
/// 上游各标签的内容是 SamplePage1…3，这里是装着它们的 Frame；标签的右键菜单同上游的 TabViewHelper。
///
/// 上游页面对三个 TabView 处理 BringIntoViewRequested（控件把选中的标签滚进视图时，请求会一路冒泡到页面的 ScrollViewer）；
/// 页面内其余的 TabView 在接线里同样置 Handled，源码显示同上游。
enum TabViewSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            addAndClose(),
            markup(),
            bound(),
            keyboarding(),
            customContent(),
            tabWidths(),
            closeButtonOverlay(),
            colorIcons(),
            accentColored(),
            windowing(),
        ]
    }

    private static func addAndClose() -> ControlExample {
        ControlExample(
            header: tr("A TabView with support for adding, closing, and rearranging tabs"),
            xaml: """
                <TabView MinHeight="475" Margin="-12" SelectedIndex="0"/>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! TabView

                // Loaded: three tabs to start with
                root.loaded.addHandler { sender, _ in
                    for index in 0..<3 { sender!.tabItems.append(newTab(index)) }
                }
                root.addTabButtonClick.addHandler { sender, _ in
                    sender!.tabItems.append(newTab(sender!.tabItems.count))
                }
                root.tabCloseRequested.addHandler { sender, args in
                    remove(args!.tab, from: sender!)
                }

                func newTab(_ index: Int) -> TabViewItem {
                    let newItem = TabViewItem()
                    newItem.header = "Document \\(index)"
                    let icon = SymbolIconSource()
                    icon.symbol = .document
                    newItem.iconSource = icon
                    // The content of a tab is often a frame that contains a page, though it could be any UIElement.
                    newItem.content = samplePageFrame(Int32(index % 3 + 1))
                    return newItem
                }

                // TabItems is an IVector: it has IndexOf and RemoveAt, no Remove(item)
                func remove(_ tab: TabViewItem, from tabView: TabView) {
                    var index: UInt32 = 0
                    if tabView.tabItems.indexOf(tab, &index) { tabView.tabItems.removeAt(index) }
                }
                """,
            wire: { root in
                let tabView = root as! TabView
                tabView.bringIntoViewRequested.addHandler { _, args in args?.handled = true }
                documentTabs(tabView)
            })
    }

    private static func markup() -> ControlExample {
        ControlExample(
            header: tr("A TabView with TabViewItems defined in markup"),
            xaml: tabItemsXAML(
                tabView: "MinHeight=\"475\" Margin=\"-12\" SelectedIndex=\"0\"", isClosable: "True",
                tabs: [("Document 0", "Placeholder"), ("Document 1", "Placeholder"), ("Document 2", "Placeholder")]),
            swift: """
                let root = try XamlReader.load(xaml) as! TabView
                // The pages the tabs show: SamplePage1 … 3
                for index in 0..<root.tabItems.count {
                    let tab = root.tabItems[index] as! TabViewItem
                    tab.content = samplePageFrame(Int32(index + 1))
                    tab.contextFlyout = tabContextMenu()
                }
                root.addTabButtonClick.addHandler { sender, _ in
                    sender!.tabItems.append(newTab(sender!.tabItems.count))
                }
                root.tabCloseRequested.addHandler { sender, args in
                    remove(args!.tab, from: sender!)
                }
                """,
            wire: { root in
                let root = root as! TabView
                let contextMenu = tabContextMenu()
                root.bringIntoViewRequested.addHandler { _, args in args?.handled = true }
                for index in 0..<root.tabItems.count {
                    let tab = root.tabItems[index] as! TabViewItem
                    tab.content = samplePageFrame(Int32(index + 1))
                    tab.contextFlyout = contextMenu
                }
                documentCommands(root, contextMenu)
            })
    }

    /// 上游的 MyData：标题、图标和内容，TabView 按 TabItemTemplate 为每个对象生成一个标签。
    private final class MyData {
        init(_ index: Int) {
            dataHeader = "MyData Doc \(index)"
            let source = SymbolIconSource()
            source.symbol = .placeholder
            dataIconSource = source
            dataContent = samplePageFrame(Int32(index % 3 + 1))
        }

        let dataHeader: String
        let dataIconSource: IconSource
        let dataContent: FrameworkElement
    }

    /// 上游的 TabItemTemplate 用 x:Bind 把 MyData 的三个属性绑到模板里的 TabViewItem 上。
    private static func bound() -> ControlExample {
        ControlExample(
            header: tr("A TabView bound to a collection of MyData objects"),
            xaml: """
                <TabView MinHeight="475" Margin="-12" SelectedIndex="0">
                    <TabView.TabItemTemplate>
                        <DataTemplate>
                            <TabViewItem/>
                        </DataTemplate>
                    </TabView.TabItemTemplate>
                </TabView>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! TabView

                final class MyData {
                    init(_ index: Int) {
                        dataHeader = "MyData Doc \\(index)"
                        let source = SymbolIconSource()
                        source.symbol = .placeholder
                        dataIconSource = source
                        dataContent = samplePageFrame(Int32(index % 3 + 1))
                    }
                    let dataHeader: String, dataIconSource: IconSource, dataContent: FrameworkElement
                }

                let myDatas = observableItems((0..<3).map(MyData.init))
                root.tabItemsSource = myDatas

                // The template's root TabViewItem is the tab itself. Without x:Bind its header, icon and content
                // are taken from the item when the tab's container is ready
                _ = try? root.applyTemplate()
                let listView = descendant(ListView.self, in: root)!
                listView.containerContentChanging.addHandler { _, args in
                    guard let args, !args.inRecycleQueue, let data = args.item as? MyData,
                          let tab = args.itemContainer as? TabViewItem else { return }
                    tab.header = data.dataHeader
                    tab.iconSource = data.dataIconSource
                    tab.content = data.dataContent
                }

                // Adding to the collection adds a tab
                root.addTabButtonClick.addHandler { _, _ in
                    try? myDatas.Append(MyData(Int((try? myDatas.get_Size()) ?? 0)))
                }
                // Removing from the collection removes the tab
                root.tabCloseRequested.addHandler { _, args in
                    guard let data = args?.item as? MyData else { return }
                    let count = Int((try? myDatas.get_Size()) ?? 0)
                    for index in 0..<count where (try? myDatas.GetAt(UInt32(index))) as? MyData === data {
                        try? myDatas.RemoveAt(UInt32(index))
                    }
                }
                """,
            wire: { root in
                let root = root as! TabView
                root.bringIntoViewRequested.addHandler { _, args in args?.handled = true }
                let myDatas = observableItems((0..<3).map(MyData.init))
                root.tabItemsSource = myDatas
                _ = try? root.applyTemplate()
                let listView = descendant(ListView.self, in: root)!
                listView.containerContentChanging.addHandler { _, args in
                    guard let args, !args.inRecycleQueue, let data = args.item as? MyData,
                        let tab = args.itemContainer as? TabViewItem
                    else { return }
                    tab.header = data.dataHeader
                    tab.iconSource = data.dataIconSource
                    tab.content = data.dataContent
                }
                root.addTabButtonClick.addHandler { _, _ in
                    try? myDatas.Append(MyData(Int((try? myDatas.get_Size()) ?? 0)))
                }
                root.tabCloseRequested.addHandler { _, args in
                    guard let data = args?.item as? MyData else { return }
                    let count = Int((try? myDatas.get_Size()) ?? 0)
                    for index in 0..<count where (try? myDatas.GetAt(UInt32(index))) as? MyData === data {
                        try? myDatas.RemoveAt(UInt32(index))
                    }
                }
            })
    }

    private static func keyboarding() -> ControlExample {
        ControlExample(
            header: tr("A TabView with keyboarding support"),
            xaml: """
                <StackPanel>
                    <TextBlock TextWrapping="WrapWholeWords" Text="- Ctrl+T opens a new tab"/>
                    <TextBlock TextWrapping="WrapWholeWords" Text="- Ctrl+W closes the selected tab"/>
                    <TextBlock TextWrapping="WrapWholeWords" Text="- Ctrl+1 to Ctrl+8 selects that number tab"/>
                    <TextBlock Margin="0,0,0,24" TextWrapping="WrapWholeWords"
                               Text="- Ctrl+9 selects the last tab (regardless of the number of tabs)"/>
                    <TabView Name="TabView" MinHeight="475" Margin="-12" SelectedIndex="0">
                        <TabView.KeyboardAccelerators>
                            <KeyboardAccelerator Name="NewTabKey" Key="T" Modifiers="Control"/>
                            <KeyboardAccelerator Name="CloseTabKey" Key="W" Modifiers="Control"/>
                            <KeyboardAccelerator Name="NumberKey1" Key="Number1" Modifiers="Control"/>
                            <KeyboardAccelerator Name="NumberKey2" Key="Number2" Modifiers="Control"/>
                            <KeyboardAccelerator Name="NumberKey3" Key="Number3" Modifiers="Control"/>
                            <KeyboardAccelerator Name="NumberKey4" Key="Number4" Modifiers="Control"/>
                            <KeyboardAccelerator Name="NumberKey5" Key="Number5" Modifiers="Control"/>
                            <KeyboardAccelerator Name="NumberKey6" Key="Number6" Modifiers="Control"/>
                            <KeyboardAccelerator Name="NumberKey7" Key="Number7" Modifiers="Control"/>
                            <KeyboardAccelerator Name="NumberKey8" Key="Number8" Modifiers="Control"/>
                            <KeyboardAccelerator Name="NumberKey9" Key="Number9" Modifiers="Control"/>
                        </TabView.KeyboardAccelerators>
                    </TabView>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let tabView = try root.findName("TabView") as! TabView
                // Loaded, AddTabButtonClick and TabCloseRequested as in the first example

                let newTabKey: KeyboardAccelerator = try root.findName("NewTabKey") as! KeyboardAccelerator
                newTabKey.invoked.addHandler { _, args in
                    let tabView = args!.element as! TabView
                    tabView.tabItems.append(newTab(tabView.tabItems.count))
                    args!.handled = true
                }
                let closeTabKey: KeyboardAccelerator = try root.findName("CloseTabKey") as! KeyboardAccelerator
                closeTabKey.invoked.addHandler { _, args in
                    let tabView = args!.element as! TabView
                    // Only close the selected tab if it is closable
                    if let tab = tabView.selectedItem as? TabViewItem, tab.isClosable {
                        remove(tab, from: tabView)
                    }
                    args!.handled = true
                }
                // Number1 … Number8 select that tab, Number9 the last one
                for number in 1...9 {
                    let key: KeyboardAccelerator = try root.findName("NumberKey\\(number)") as! KeyboardAccelerator
                    key.invoked.addHandler { _, args in
                        let tabView = args!.element as! TabView
                        let tabToSelect = number == 9 ? tabView.tabItems.count - 1 : number - 1
                        // Only select the tab if it is in the list
                        if tabToSelect < tabView.tabItems.count { tabView.selectedIndex = Int32(tabToSelect) }
                        args!.handled = true
                    }
                }
                """,
            wire: { root in
                let root = root as! StackPanel
                let tabView: TabView = try root.findName("TabView") as! TabView
                tabView.bringIntoViewRequested.addHandler { _, args in args?.handled = true }
                documentTabs(tabView)
                let contextMenu = tabContextMenu()
                let newTabKey: KeyboardAccelerator = try root.findName("NewTabKey") as! KeyboardAccelerator
                newTabKey.invoked.addHandler { _, args in
                    guard let tabView = args?.element as? TabView else { return }
                    tabView.tabItems.append(newTab(tabView.tabItems.count, contextMenu: contextMenu))
                    args?.handled = true
                }
                let closeTabKey: KeyboardAccelerator = try root.findName("CloseTabKey") as! KeyboardAccelerator
                closeTabKey.invoked.addHandler { _, args in
                    guard let tabView = args?.element as? TabView else { return }
                    if let tab = tabView.selectedItem as? TabViewItem, tab.isClosable { remove(tab, from: tabView) }
                    args?.handled = true
                }
                for number in 1...9 {
                    let key: KeyboardAccelerator = try root.findName("NumberKey\(number)") as! KeyboardAccelerator
                    key.invoked.addHandler { _, args in
                        guard let tabView = args?.element as? TabView else { return }
                        let tabToSelect = number == 9 ? tabView.tabItems.count - 1 : number - 1
                        if tabToSelect < tabView.tabItems.count { tabView.selectedIndex = Int32(tabToSelect) }
                        args?.handled = true
                    }
                }
            })
    }

    private static func customContent() -> ControlExample {
        ControlExample(
            header: tr("You can put custom content in TabStripHeader and TabStripFooter"),
            xaml: """
                <StackPanel>
                    <TextBlock Margin="0,0,0,12" TextWrapping="WrapWholeWords"
                               Text="You can put any content in the TabStripHeader and TabStripFooter areas"/>
                    <TextBlock Margin="0,0,0,12" TextWrapping="WrapWholeWords"
                               Text="If your TabView is used inside the app's titlebar area, use the TabStripFooter to specify a custom drag region"/>
                    <TextBlock Margin="0,0,0,24" TextWrapping="WrapWholeWords"
                               Text="See TabViewWindowingSamplePage.xaml and *.cs files to see the complete code"/>
                    <TabView Name="TabView" MinHeight="475" Margin="-12" SelectedIndex="0" TabWidthMode="SizeToContent">
                        <TabView.TabStripHeader>
                            <TextBlock Margin="8,6" VerticalAlignment="Center" Style="{ThemeResource BaseTextBlockStyle}"
                                       Text="TabStripHeader Content"/>
                        </TabView.TabStripHeader>
                        <TabView.TabStripFooter>
                            <TextBlock Margin="6" HorizontalAlignment="Right" VerticalAlignment="Center"
                                       Style="{ThemeResource BaseTextBlockStyle}" Text="TabStripFooter Content"/>
                        </TabView.TabStripFooter>
                    </TabView>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let tabView = try root.findName("TabView") as! TabView
                // Loaded, AddTabButtonClick and TabCloseRequested as in the first example

                // The TabView fires this event when TabWidthMode is SizeToContent or Compact, which auto-scrolls the page on load
                tabView.bringIntoViewRequested.addHandler { _, args in args!.handled = true }
                """,
            wire: { root in
                let tabView: TabView = (root as! StackPanel).requireElement("TabView")
                tabView.bringIntoViewRequested.addHandler { _, args in args?.handled = true }
                documentTabs(tabView)
            })
    }

    private static func tabWidths() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: tabWidthOptionsXAML)
        return ControlExample(
            header: tr("Tab widths can either be equally sized, sized to the content of the tab, or sized to only show the icon when unselected"),
            xaml: tabItemsXAML(
                tabView: "MinHeight=\"475\" Margin=\"-12\" IsAddTabButtonVisible=\"False\" SelectedIndex=\"0\" TabWidthMode=\"SizeToContent\"",
                isClosable: "False",
                tabs: [("Home", "Home"), ("Tab 2 Has Longer Text", "MusicInfo"), ("Third Tab", "Placeholder")]),
            swift: """
                let root = try XamlReader.load(xaml) as! TabView
                // The pages the tabs show: SamplePage1 … 3
                for index in 0..<root.tabItems.count {
                    let tab = root.tabItems[index] as! TabViewItem
                    tab.content = samplePageFrame(Int32(index + 1))
                    tab.contextFlyout = tabContextMenu()
                }

                // The TabView fires this event when TabWidthMode is SizeToContent or Compact, which auto-scrolls the page on load
                root.bringIntoViewRequested.addHandler { _, args in args.handled = true }

                // Options: ComboBox "TabWidthBehavior" (SizeToContent, Equal, Compact)
                let tabWidthBehavior: ComboBox = options.requireElement("TabWidthBehavior")
                tabWidthBehavior.selectionChanged.addHandler { sender, _ in
                    let widthModes: [TabViewWidthMode] = [.sizeToContent, .equal, .compact]
                    root.tabWidthMode = widthModes[Int((sender as! ComboBox).selectedIndex)]
                }
                """,
            options: options,
            wire: { root in
                let root = root as! TabView
                root.bringIntoViewRequested.addHandler { _, args in args?.handled = true }
                hostSamplePages(root)
                let tabWidthBehavior: ComboBox = options.requireElement("TabWidthBehavior")
                tabWidthBehavior.selectionChanged.addHandler { sender, _ in
                    let widthModes: [TabViewWidthMode] = [.sizeToContent, .equal, .compact]
                    root.tabWidthMode = widthModes[Int((sender as! ComboBox).selectedIndex)]
                }
            })
    }

    /// CloseButtonOverlayMode="Always" 是选项栏下拉框的初始项：XamlReader 加载选项栏时处理器还没挂上，标记里的 SelectedIndex
    /// 不会触发 selectionChanged，初值要写在示例 XAML 上，同上游展示的示例文本。
    private static func closeButtonOverlay() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: overlayOptionsXAML)
        return ControlExample(
            header: tr("The close button can be persistent or only visible on hover"),
            xaml: tabItemsXAML(
                tabView: "MinHeight=\"475\" Margin=\"-12\" IsAddTabButtonVisible=\"False\" SelectedIndex=\"0\" CloseButtonOverlayMode=\"Always\"",
                isClosable: "True",
                tabs: [("Home", "Home"), ("Tab 2 Has Longer Text", "MusicInfo"), ("Third Tab", "Placeholder")]),
            swift: """
                let root = try XamlReader.load(xaml) as! TabView
                // The pages the tabs show: SamplePage1 … 3
                for index in 0..<root.tabItems.count {
                    let tab = root.tabItems[index] as! TabViewItem
                    tab.content = samplePageFrame(Int32(index + 1))
                    tab.contextFlyout = tabContextMenu()
                }

                // Options: ComboBox "TabViewItem CloseButtonOverlayMode" (Auto, Always, OnHover)
                let tabCloseButtonOverlayMode: ComboBox = options.requireElement("TabCloseButtonOverlayMode")
                tabCloseButtonOverlayMode.selectionChanged.addHandler { sender, _ in
                    let overlayModes: [TabViewCloseButtonOverlayMode] = [.auto, .always, .onPointerOver]
                    root.closeButtonOverlayMode = overlayModes[Int((sender as! ComboBox).selectedIndex)]
                }
                """,
            options: options,
            wire: { root in
                let root = root as! TabView
                hostSamplePages(root)
                root.bringIntoViewRequested.addHandler { _, args in args?.handled = true }
                let tabCloseButtonOverlayMode: ComboBox = options.requireElement("TabCloseButtonOverlayMode")
                tabCloseButtonOverlayMode.selectionChanged.addHandler { sender, _ in
                    let overlayModes: [TabViewCloseButtonOverlayMode] = [.auto, .always, .onPointerOver]
                    root.closeButtonOverlayMode = overlayModes[Int((sender as! ComboBox).selectedIndex)]
                }
            })
    }

    /// 上游的图标是 ms-appx:///Assets/SampleMedia/*.png；资源包不在 exe 目录下，ms-appx 寻址不到，改在代码里按文件名加载。
    private static func colorIcons() -> ControlExample {
        ControlExample(
            header: tr("TabView with color tab icons"),
            xaml: """
                <StackPanel>
                    <TextBlock Margin="0,0,0,12" TextWrapping="WrapWholeWords"
                               Text="Use BitmapIcon.ShowAsMonochrome=&quot;False&quot; to display full color icons in the TabViewItem"/>
                    <TabView Name="TabView" MinWidth="490" IsAddTabButtonVisible="False" SelectedIndex="0" TabWidthMode="SizeToContent">
                        <TabView.TabItems>
                            <TabViewItem Header="CMD Prompt" IsClosable="False">
                                <TabViewItem.IconSource>
                                    <BitmapIconSource ShowAsMonochrome="False"/>
                                </TabViewItem.IconSource>
                            </TabViewItem>
                            <TabViewItem Header="PowerShell" IsClosable="False">
                                <TabViewItem.IconSource>
                                    <BitmapIconSource ShowAsMonochrome="False"/>
                                </TabViewItem.IconSource>
                            </TabViewItem>
                            <TabViewItem Header="Windows Subsystem for Linux" IsClosable="False">
                                <TabViewItem.IconSource>
                                    <BitmapIconSource ShowAsMonochrome="False"/>
                                </TabViewItem.IconSource>
                            </TabViewItem>
                        </TabView.TabItems>
                    </TabView>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let tabView = try root.findName("TabView") as! TabView
                // The TabView fires this event when TabWidthMode is SizeToContent or Compact, which auto-scrolls the page on load
                tabView.bringIntoViewRequested.addHandler { _, args in args.handled = true }

                // The icons ship in the app's resource bundle: cmd.png, powershell.png and linux.png
                for (index, name) in ["cmd", "powershell", "linux"].enumerated() {
                    let icon = (tabView.tabItems[index] as! TabViewItem).iconSource as! BitmapIconSource
                    let path = App.context.resourceBundle.path(forResource: name, ofType: "png")!
                    icon.uriSource = Uri(URL(fileURLWithPath: path).absoluteString)
                }
                """,
            wire: { root in
                let root = root as! StackPanel
                let tabView: TabView = try root.findName("TabView") as! TabView
                tabView.bringIntoViewRequested.addHandler { _, args in args?.handled = true }
                let contextMenu = tabContextMenu()
                for (index, name) in ["cmd", "powershell", "linux"].enumerated() {
                    let tab = tabView.tabItems[index] as! TabViewItem
                    let icon = tab.iconSource as! BitmapIconSource
                    let path = App.context.resourceBundle.path(forResource: name, ofType: "png")!
                    icon.uriSource = Uri(URL(fileURLWithPath: path).absoluteString)
                    tab.contextFlyout = contextMenu
                }
            })
    }

    private static func accentColored() -> ControlExample {
        ControlExample(
            header: tr("A TabView with accent colored TabStrip background"),
            xaml: """
                <TabView xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                         xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
                         MinHeight="475" Margin="-12" SelectedIndex="0">
                    <TabView.Resources>
                        <ResourceDictionary>
                            <ResourceDictionary.ThemeDictionaries>
                                <ResourceDictionary x:Key="Light">
                                    <SolidColorBrush x:Key="TabViewBackground" Color="{ThemeResource SystemAccentColorLight2}"/>
                                </ResourceDictionary>
                                <ResourceDictionary x:Key="Dark">
                                    <SolidColorBrush x:Key="TabViewBackground" Color="{ThemeResource SystemAccentColorDark2}"/>
                                </ResourceDictionary>
                            </ResourceDictionary.ThemeDictionaries>
                        </ResourceDictionary>
                    </TabView.Resources>
                </TabView>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! TabView
                // Loaded, AddTabButtonClick and TabCloseRequested as in the first example
                """,
            wire: { root in
                let tabView = root as! TabView
                tabView.bringIntoViewRequested.addHandler { _, args in args?.handled = true }
                documentTabs(tabView)
            })
    }

    /// 上游在新窗口里打开 TabViewWindowingSamplePage，见文件末尾的 tabWindow。
    private static func windowing() -> ControlExample {
        ControlExample(
            header: tr("Complete TabView windowing sample"),
            xaml: """
                <Button Name="Launch" Content="Click here to launch the sample"/>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! Button
                root.click.addHandler { _, _ in
                    try? tabWindow(demoData: true).window.activate()
                }
                // tabWindow(): a window whose TabView has CanTearOutTabs and handles the four tear-out events.
                // See this sample's source file for the complete code.
                """,
            wire: { root in
                (root as! Button).click.addHandler { _, _ in
                    try? tabWindow(demoData: true).window.activate()
                }
            })
    }

    // 选项栏不进源码显示，经 requireXaml 加载。
    private static let tabWidthOptionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
            <ComboBox Name="TabWidthBehavior" Width="150" Header="TabWidthBehavior" SelectedIndex="0">
                <ComboBoxItem Content="SizeToContent"/>
                <ComboBoxItem Content="Equal"/>
                <ComboBoxItem Content="Compact"/>
            </ComboBox>
        </StackPanel>
        """

    private static let overlayOptionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
            <ComboBox Name="TabCloseButtonOverlayMode" Width="150" Header="TabViewItem CloseButtonOverlayMode" SelectedIndex="1">
                <ComboBoxItem Content="Auto"/>
                <ComboBoxItem Content="Always"/>
                <ComboBoxItem Content="OnHover"/>
            </ComboBox>
        </StackPanel>
        """
}

/// 第二、六、七个示例的 TabView：标签在 XAML 里（标题和图标），内容与右键菜单在代码里给。
private func tabItemsXAML(tabView: String, isClosable: String, tabs: [(header: String, icon: String)]) -> String {
    var lines = ["<TabView \(tabView)>", "    <TabView.TabItems>"]
    for (header, icon) in tabs {
        lines += [
            "        <TabViewItem Header=\"\(header)\" IsClosable=\"\(isClosable)\">",
            "            <TabViewItem.IconSource>",
            "                <SymbolIconSource Symbol=\"\(icon)\"/>",
            "            </TabViewItem.IconSource>",
            "        </TabViewItem>",
        ]
    }
    lines += ["    </TabView.TabItems>", "</TabView>"]
    return lines.joined(separator: "\n")
}

/// 上游的 CreateNewTab：标题 "Document N"、文档图标、右键菜单，内容是装着示例页的 Frame。
private func newTab(_ index: Int, contextMenu: MenuFlyout) -> TabViewItem {
    let newItem = TabViewItem()
    newItem.header = "Document \(index)"
    let icon = SymbolIconSource()
    icon.symbol = .document
    newItem.iconSource = icon
    newItem.contextFlyout = contextMenu
    newItem.content = samplePageFrame(Int32(index % 3 + 1))
    return newItem
}

/// TabItems 是 IVector：有 IndexOf 和 RemoveAt，没有 Remove(item)。
private func remove(_ tab: TabViewItem?, from tabView: TabView?) {
    guard let tab, let tabView else { return }
    var index: UInt32 = 0
    if tabView.tabItems.indexOf(tab, &index) { tabView.tabItems.removeAt(index) }
}

/// 上游共享的 TabView 逻辑：Loaded 时加三个标签，加号按钮加一个，关闭请求移除那个标签。
private func documentTabs(_ tabView: TabView) {
    let contextMenu = tabContextMenu()
    tabView.loaded.addHandler { sender, _ in
        let tabView = sender as? TabView
        for index in 0..<3 { tabView?.tabItems.append(newTab(index, contextMenu: contextMenu)) }
    }
    documentCommands(tabView, contextMenu)
}

private func documentCommands(_ tabView: TabView, _ contextMenu: MenuFlyout) {
    tabView.addTabButtonClick.addHandler { sender, _ in
        sender?.tabItems.append(newTab(sender?.tabItems.count ?? 0, contextMenu: contextMenu))
    }
    tabView.tabCloseRequested.addHandler { sender, args in remove(args?.tab, from: sender) }
}

/// XAML 里定义的标签：内容是示例页，右键菜单同代码加进来的标签。
private func hostSamplePages(_ tabView: TabView) {
    let contextMenu = tabContextMenu()
    for index in 0..<tabView.tabItems.count {
        let tab = tabView.tabItems[index] as! TabViewItem
        tab.content = samplePageFrame(Int32(index + 1))
        tab.contextFlyout = contextMenu
    }
}

/// 上游的 TabViewContextMenu（TabViewHelper.PopulateTabViewContextMenu）：打开时按标签的位置给出 "Move tab left / right"。
/// 菜单是各标签的 ContextFlyout，而菜单项的处理器要引用 TabView：菜单关闭时把菜单项清掉，页面重建时才不留下引用环。
private func tabContextMenu() -> MenuFlyout {
    let menu = MenuFlyout()
    menu.opening.addHandler { sender, _ in
        guard let menu = sender as? MenuFlyout, let tab = menu.target as? TabViewItem,
            let tabView = ancestor(TabView.self, of: tab)
        else { return }
        var index: UInt32 = 0
        _ = tabView.tabItems.indexOf(tab, &index)
        let count = tabView.tabItems.count
        let move = { (text: String, newIndex: Int) in
            let item = MenuFlyoutItem()
            item.text = text
            item.click.addHandler { _, _ in
                tabView.tabItems.removeAt(index)
                tabView.tabItems.insertAt(UInt32(newIndex), tab)
            }
            menu.items.append(item)
        }
        if index > 0 { move("Move tab left", Int(index) - 1) }
        if Int(index) < count - 1 { move("Move tab right", Int(index) + 1) }
    }
    menu.closed.addHandler { sender, _ in (sender as? MenuFlyout)?.items.clear() }
    return menu
}

/// 上游的 TabContentSampleControl：标题是标签自己的说明，开关控制 ProgressRing。
private func tabContent(_ title: String) -> StackPanel {
    let content: StackPanel = App.context.requireXaml(withString: tabContentXAML)
    content.textBlock("Title").text = title
    let controlToggle: ToggleSwitch = content.requireElement("ControlToggle")
    let ring: ProgressRing = content.requireElement("Ring")
    controlToggle.toggled.addHandler { sender, _ in ring.isActive = (sender as? ToggleSwitch)?.isOn == true }
    return content
}

/// 上游的 WindowHelper.ActiveWindows：打开着的示例窗口及其 TabView，关闭时移除。
private var tabWindows: [(window: Window, tabs: TabView)] = []

/// 上游的 CloseWindowIfEmpty：标签都移走后关掉装着这个 TabView 的窗口。
/// 不能改成监听 TabItemsChanged：它在 TabView 加载时也会触发，空的撕出目标窗口会在 tear-out 进行到一半时被关掉，进程随即崩溃。
private func closeTabWindowIfEmpty(_ tabView: TabView?) {
    guard let tabView, tabView.tabItems.isEmpty else { return }
    guard let window = tabWindows.first(where: { $0.tabs == tabView })?.window else { return }
    // 上游在事件处理器里同步关窗。并入最后一个标签时，这样会连同正在分发事件的 TabView 一起销毁，随后访问违例
    // （上游 WinUI-Gallery #2211 报告了同样的场景）；这里推迟到分发结束之后。
    _ = try? window.dispatcherQueue.tryEnqueue { _ = MainActor.assumeIsolated { try? window.close() } }
}

/// 上游的 TabViewWindowingSamplePage：内容延伸进标题栏的窗口，装着可以撕出标签的 TabView。
/// TODO: 撕出标签是上游的已知问题区，上游改进后复验这里的三处偏离：microsoft-ui-xaml #10155（按下标签时目标窗口闪现）、
/// #11170（切换标签后拖标题栏会撕出新窗口，本次未复现）。
private func tabWindow(demoData: Bool) -> (window: Window, tabs: TabView) {
    let root: Grid = App.context.requireXaml(withString: windowXAML)
    let tabs: TabView = root.requireElement("Tabs")
    let dragRegion: Grid = root.requireElement("DragRegion")
    let window = Window()
    window.extendsContentIntoTitleBar = true
    window.content = root

    // 上游把撕出标签的目标窗口记在字段 tabTearOutWindow 里，给紧接着的 TabTearOutRequested 用。
    var target: TabView?
    tabWindows.append((window, tabs))
    window.closed.addHandler { sender, _ in
        guard let closed = sender as? Window else { return }
        tabWindows.removeAll { $0.window == closed }
        // 上游靠 GC 回收没用上的撕出目标窗口；这里显式关掉，否则进程会因这个隐藏窗口而不退出。
        try? tabWindows.first { $0.tabs == target }?.window.close()
    }
    root.loaded.addHandler { sender, _ in
        try? window.setTitleBar(dragRegion)
        dragRegion.minWidth = 188
        // WindowHelper.SetWindowMinSize：最小尺寸 500×300 按栅格化比例换成像素。
        guard let scale = (sender as? FrameworkElement)?.xamlRoot?.rasterizationScale else { return }
        let presenter = window.appWindow.presenter as? OverlappedPresenter
        presenter?.preferredMinimumWidth = Int32(500 * scale)
        presenter?.preferredMinimumHeight = Int32(300 * scale)
    }

    let newItem = { (header: String, content: String) in
        let tab = TabViewItem()
        let source = SymbolIconSource()
        source.symbol = .placeholder
        tab.iconSource = source
        tab.header = header
        tab.content = tabContent(content)
        return tab
    }
    if demoData {
        for index in 0..<3 { tabs.tabItems.append(newItem("Item \(index)", "Page \(index)")) }
        tabs.selectedIndex = 0
    }
    tabs.addTabButtonClick.addHandler { sender, _ in
        sender?.tabItems.append(newItem("New Item", "New Item"))
    }
    tabs.tabCloseRequested.addHandler { sender, args in
        remove(args?.tab, from: sender)
        closeTabWindowIfEmpty(sender)
    }

    tabs.tabTearOutWindowRequested.addHandler { _, args in
        let newWindow = tabWindow(demoData: false)
        // 上游不激活这个窗口，由 TabView 用 SetWindowPos 显示它。在 Windows App SDK 2.7 上，没经 Window.Activate 的窗口
        // 随后处理 WM_NCCALCSIZE 会在 Microsoft.UI.Xaml.dll 里访问违例（点一下标签就崩），所以先激活一次。
        try? newWindow.window.activate()
        args?.newWindowId = newWindow.window.appWindow.id
        target = newWindow.tabs
    }
    tabs.tabTearOutRequested.addHandler { sender, args in
        for case let tab as TabViewItem in args?.tabs ?? [] {
            remove(tab, from: ancestor(TabView.self, of: tab))
            target?.tabItems.append(tab)
        }
        target = nil
        closeTabWindowIfEmpty(sender)
    }
    tabs.externalTornOutTabsDropping.addHandler { _, args in args?.allowDrop = true }
    tabs.externalTornOutTabsDropped.addHandler { sender, args in
        var position = Int(args?.dropIndex ?? 0)
        for case let tab as TabViewItem in args?.tabs ?? [] {
            let source = ancestor(TabView.self, of: tab)
            remove(tab, from: source)
            sender?.tabItems.insertAt(UInt32(position), tab)
            position += 1
            closeTabWindowIfEmpty(source)
        }
    }
    return (window, tabs)
}

private let tabContentXAML = """
    <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Padding="12">
        <TextBlock Name="Title" Style="{ThemeResource TitleTextBlockStyle}"/>
        <TextBlock Style="{ThemeResource SubtitleTextBlockStyle}" Text="Drag the Tab outside of the window to spawn a new window."/>
        <TextBlock Style="{ThemeResource BodyTextBlockStyle}"
                   Text="Notice that the state of the Tab is maintained in the new window. For example, if you toggle the ToggleSwitch ON, it will remain ON in the new window."/>
        <ToggleSwitch Name="ControlToggle" Header="Turn on ProgressRing" Margin="0,8"/>
        <ProgressRing Name="Ring" IsActive="False" HorizontalAlignment="Left"/>
    </StackPanel>
    """

private let windowXAML = """
    <Grid xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
          HorizontalAlignment="Stretch"
          VerticalAlignment="Stretch"
          Background="{ThemeResource ApplicationPageBackgroundThemeBrush}">
        <TabView Name="Tabs" VerticalAlignment="Stretch" CanTearOutTabs="True">
            <TabView.TabStripHeader>
                <Grid Name="ShellTitleBarInset" Background="Transparent"/>
            </TabView.TabStripHeader>
            <TabView.TabStripFooter>
                <Grid Name="DragRegion" Background="Transparent"/>
            </TabView.TabStripFooter>
        </TabView>
    </Grid>
    """
