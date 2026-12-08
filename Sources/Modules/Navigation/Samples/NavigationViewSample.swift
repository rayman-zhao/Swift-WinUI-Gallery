import ControlsModule
import CppWinRT
import RsUI
import WinUI

/// NavigationView 的示例，对应上游 Samples/NavigationView/NavigationViewPage.xaml。
/// 上游在构造函数里把各项的 SelectedItem 设成第一个菜单项，第一次 SelectionChanged 由此触发；这里在接好事件后设置。
/// FIXME: 上游页面级的 ThemeDictionaries 覆盖了 NavigationViewExpandedPaneBackground（展开窗格的亚克力底色），这里没有带。
///
/// 接线里每个 NavigationView 都把 BringIntoViewRequested 置为 Handled（源码显示不含这一行，上游页面也没有）：
/// NavigationView 套模板时把自己的设置项滚进视图（UpdateFooterRepeaterItemsSource 里的 StartBringIntoView），
/// 这个请求冒泡到页面的 ScrollViewer，页面一打开就停在最后一个示例；上游的 TabView 页对同类请求也是这样处理的。
enum NavigationViewSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            defaultPaneDisplayMode(),
            topPaneDisplayMode(),
            switchingPaneOrientation(),
            tyingSelectionAndFocus(),
            dataBinding(),
            footerMenuItems(),
            hierarchical(),
            apiInAction(),
        ]
    }

    private static func defaultPaneDisplayMode() -> ControlExample {
        ControlExample(
            header: tr("NavigationView with default PaneDisplayMode"),
            xaml: """
                <Grid RowDefinitions="Auto,Auto">
                    <TextBlock Margin="0,0,0,12" TextWrapping="WrapWholeWords"
                               Text="If you have five or more equally important navigation categories that should prominently appear on larger window widths, consider using a left navigation pane."/>
                    <NavigationView Name="nvSample5" Grid.Row="1" Height="460" Header="This is Header Text" IsTabStop="False"
                                    PaneDisplayMode="Auto">
                        <NavigationView.MenuItems>
                            <NavigationViewItem Content="Menu Item1" Icon="Play" Tag="SamplePage1"/>
                            <NavigationViewItem Content="Menu Item2" Icon="Save" Tag="SamplePage2"/>
                            <NavigationViewItem Content="Menu Item3" Icon="Refresh" Tag="SamplePage3"/>
                            <NavigationViewItem Content="Menu Item4" Icon="Download" Tag="SamplePage4"/>
                        </NavigationView.MenuItems>
                        <Frame Name="contentFrame5"/>
                    </NavigationView>
                </Grid>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! Grid
                let navView = try root.findName("nvSample5") as! NavigationView
                let contentFrame = try root.findName("contentFrame5") as! Frame

                // Every navigation activates the built-in Page; the parameter is the sample page's number (see the Page transition sample)
                contentFrame.navigated.addHandler { _, args in
                    (args.content as! Page).content = samplePage(boxedInt32(args.parameter) ?? 1)
                }
                navView.selectionChanged.addHandler { sender, args in
                    let navView = sender!
                    if args.isSettingsSelected {
                        _ = try? contentFrame.navigate(samplePageType, Int32(0))
                    } else {
                        let page = pageNumber(of: args.selectedItem as! NavigationViewItem)
                        navView.header = "Sample Page \\(page)"
                        _ = try? contentFrame.navigate(samplePageType, page)
                    }
                }
                navView.selectedItem = navView.menuItems[0]
                """,
            stretches: true,
            wire: { root in
                let root = root as! Grid
                let navView = try root.findName("nvSample5") as! NavigationView
                navView.bringIntoViewRequested.addHandler { _, args in args?.handled = true }
                let contentFrame = try root.findName("contentFrame5") as! Frame
                contentFrame.navigated.addHandler { _, args in
                    (args!.content as! WinUI.Page).content = samplePage(boxedInt32(args!.parameter) ?? 1)
                }
                navView.selectionChanged.addHandler { sender, args in
                    let navView = sender!
                    if args!.isSettingsSelected {
                        _ = try? contentFrame.navigate(samplePageType, Int32(0))
                    } else {
                        let page = pageNumber(of: args!.selectedItem as! NavigationViewItem)
                        navView.header = "Sample Page \(page)"
                        _ = try? contentFrame.navigate(samplePageType, page)
                    }
                }
                navView.selectedItem = navView.menuItems[0]
            })
    }

    private static func topPaneDisplayMode() -> ControlExample {
        ControlExample(
            header: tr("NavigationView with PaneDisplayMode set to Top"),
            xaml: """
                <Grid RowDefinitions="Auto,*">
                    <TextBlock Margin="0,0,0,12" TextWrapping="WrapWholeWords"
                               Text="If you have equally important navigation categories that should be de-emphasized relative to the content of your app, consider using a top navigation pane."/>
                    <NavigationView Name="nvSample6" Grid.Row="1" Height="460" Header="This is Header Text" IsTabStop="False"
                                    PaneDisplayMode="Top">
                        <NavigationView.MenuItems>
                            <NavigationViewItem Content="Menu Item1" Tag="SamplePage1"/>
                            <NavigationViewItem Content="Menu Item2" Tag="SamplePage2"/>
                            <NavigationViewItem Content="Menu Item3" Tag="SamplePage3"/>
                            <NavigationViewItem Content="Menu Item4" Tag="SamplePage3"/>
                        </NavigationView.MenuItems>
                        <Frame Name="contentFrame6"/>
                    </NavigationView>
                </Grid>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! Grid
                let navView = try root.findName("nvSample6") as! NavigationView
                let contentFrame = try root.findName("contentFrame6") as! Frame
                contentFrame.navigated.addHandler { _, args in
                    (args.content as! Page).content = samplePage(boxedInt32(args.parameter) ?? 1)
                }

                navView.selectionChanged.addHandler { sender, args in
                    if args.isSettingsSelected {
                        _ = try? contentFrame.navigate(samplePageType, Int32(0))
                    } else {
                        let page = pageNumber(of: args.selectedItem as! NavigationViewItem)
                        _ = try? contentFrame.navigate(samplePageType, page)
                    }
                }
                navView.selectedItem = navView.menuItems[0]
                """,
            stretches: true,
            wire: { root in
                let root = root as! Grid
                let navView = try root.findName("nvSample6") as! NavigationView
                navView.bringIntoViewRequested.addHandler { _, args in args?.handled = true }
                let contentFrame = try root.findName("contentFrame6") as! Frame
                contentFrame.navigated.addHandler { _, args in
                    (args!.content as! WinUI.Page).content = samplePage(boxedInt32(args!.parameter) ?? 1)
                }
                navView.selectionChanged.addHandler { _, args in
                    if args!.isSettingsSelected {
                        _ = try? contentFrame.navigate(samplePageType, Int32(0))
                    } else {
                        let page = pageNumber(of: args!.selectedItem as! NavigationViewItem)
                        _ = try? contentFrame.navigate(samplePageType, page)
                    }
                }
                navView.selectedItem = navView.menuItems[0]
            })
    }

    private static func switchingPaneOrientation() -> ControlExample {
        ControlExample(
            header: tr("NavigationView that switches pane orientation based on window width"),
            xaml: """
                <UserControl>
                    <!-- Upstream sets this group on the page's root element. StateTriggers are evaluated only on the content root
                         of a Page or UserControl, so the example is hosted in a UserControl -->
                    <Grid Name="InnerGrid" RowDefinitions="Auto,Auto">
                        <VisualStateManager.VisualStateGroups>
                            <VisualStateGroup>
                                <VisualState>
                                    <VisualState.StateTriggers>
                                        <!-- nvSample2.CompactModeThresholdWidth, 641 by default -->
                                        <AdaptiveTrigger MinWindowWidth="641"/>
                                    </VisualState.StateTriggers>
                                    <VisualState.Setters>
                                        <Setter Target="nvSample2.PaneDisplayMode" Value="Top"/>
                                    </VisualState.Setters>
                                </VisualState>
                            </VisualStateGroup>
                        </VisualStateManager.VisualStateGroups>
                        <TextBlock Margin="0,0,0,12" TextWrapping="WrapWholeWords"
                                   Text="If you have equally important navigation categories and limited app content space, consider using a top navigation pane on larger window widths and a minimal left navigation pane on smaller window widths."/>
                        <NavigationView Name="nvSample2" Grid.Row="1" Height="460" IsTabStop="False" PaneDisplayMode="Auto">
                            <NavigationView.MenuItems>
                                <NavigationViewItem Content="Menu Item1" Tag="SamplePage1"/>
                                <NavigationViewItem Content="Menu Item2" Tag="SamplePage2"/>
                                <NavigationViewItem Content="Menu Item3" Tag="SamplePage3"/>
                                <NavigationViewItem Content="Menu Item4" Tag="SamplePage4"/>
                            </NavigationView.MenuItems>
                            <NavigationView.Content>
                                <Frame Name="contentFrame2"/>
                            </NavigationView.Content>
                        </NavigationView>
                    </Grid>
                </UserControl>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! UserControl
                let navView = try root.findName("nvSample2") as! NavigationView
                let contentFrame = try root.findName("contentFrame2") as! Frame
                contentFrame.navigated.addHandler { _, args in
                    (args.content as! Page).content = samplePage(boxedInt32(args.parameter) ?? 1)
                }

                navView.selectionChanged.addHandler { sender, args in
                    let navView = sender!
                    if args.isSettingsSelected {
                        _ = try? contentFrame.navigate(samplePageType, Int32(0))
                    } else {
                        let page = pageNumber(of: args.selectedItem as! NavigationViewItem)
                        navView.header = "Sample Page \\(page)"
                        _ = try? contentFrame.navigate(samplePageType, page)
                    }
                }
                navView.selectedItem = navView.menuItems[0]
                """,
            stretches: true,
            wire: { root in
                let root = root as! UserControl
                let navView = try root.findName("nvSample2") as! NavigationView
                navView.bringIntoViewRequested.addHandler { _, args in args?.handled = true }
                let contentFrame = try root.findName("contentFrame2") as! Frame
                contentFrame.navigated.addHandler { _, args in
                    (args!.content as! WinUI.Page).content = samplePage(boxedInt32(args!.parameter) ?? 1)
                }
                navView.selectionChanged.addHandler { sender, args in
                    let navView = sender!
                    if args!.isSettingsSelected {
                        _ = try? contentFrame.navigate(samplePageType, Int32(0))
                    } else {
                        let page = pageNumber(of: args!.selectedItem as! NavigationViewItem)
                        navView.header = "Sample Page \(page)"
                        _ = try? contentFrame.navigate(samplePageType, page)
                    }
                }
                navView.selectedItem = navView.menuItems[0]
            })
    }

    private static func tyingSelectionAndFocus() -> ControlExample {
        ControlExample(
            header: tr("Tying selection and focus - Tabs"),
            xaml: """
                <Grid RowDefinitions="Auto,Auto">
                    <TextBlock Margin="0,0,0,12" TextWrapping="WrapWholeWords"
                               Text="For the tabs pattern, ensure that you unify selection and focus by setting the SelectionFollowsFocus property to Enabled. If using a Frame to swap out content, then navigating between items shouldn't be recorded into the Frame's navigation stack. Please see the C# in the sample below to understand how to do this."/>
                    <NavigationView Name="nvSample7" Grid.Row="1" Height="460" IsBackButtonVisible="Collapsed" IsTabStop="False"
                                    PaneDisplayMode="Top" SelectionFollowsFocus="Enabled">
                        <NavigationView.MenuItems>
                            <NavigationViewItem Content="Item1" Tag="SamplePage1"/>
                            <NavigationViewItem Content="Item2" Tag="SamplePage2"/>
                            <NavigationViewItem Content="Item3" Tag="SamplePage3"/>
                            <NavigationViewItem Content="Item4" Tag="SamplePage4"/>
                        </NavigationView.MenuItems>
                        <Frame Name="contentFrame7"/>
                    </NavigationView>
                </Grid>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! Grid
                let navView = try root.findName("nvSample7") as! NavigationView
                let contentFrame = try root.findName("contentFrame7") as! Frame
                contentFrame.navigated.addHandler { _, args in
                    (args.content as! Page).content = samplePage(boxedInt32(args.parameter) ?? 1)
                }

                navView.selectionChanged.addHandler { _, args in
                    if args.isSettingsSelected {
                        _ = try? contentFrame.navigate(samplePageType, Int32(0))
                    } else {
                        let page = pageNumber(of: args.selectedItem as! NavigationViewItem)
                        // The recommended transition slides between top pane items
                        if let info = args.recommendedNavigationTransitionInfo {
                            _ = try? contentFrame.navigate(samplePageType, page, info)
                        } else {
                            _ = try? contentFrame.navigate(samplePageType, page)
                        }
                    }
                }
                navView.selectedItem = navView.menuItems[0]
                """,
            stretches: true,
            wire: { root in
                let root = root as! Grid
                let navView = try root.findName("nvSample7") as! NavigationView
                navView.bringIntoViewRequested.addHandler { _, args in args?.handled = true }
                let contentFrame = try root.findName("contentFrame7") as! Frame
                contentFrame.navigated.addHandler { _, args in
                    (args!.content as! WinUI.Page).content = samplePage(boxedInt32(args!.parameter) ?? 1)
                }
                navView.selectionChanged.addHandler { _, args in
                    if args!.isSettingsSelected {
                        _ = try? contentFrame.navigate(samplePageType, Int32(0))
                    } else {
                        let page = pageNumber(of: args!.selectedItem as! NavigationViewItem)
                        if let info = args!.recommendedNavigationTransitionInfo {
                            _ = try? contentFrame.navigate(samplePageType, page, info)
                        } else {
                            _ = try? contentFrame.navigate(samplePageType, page)
                        }
                    }
                }
                navView.selectedItem = navView.menuItems[0]
            })
    }

    private static func dataBinding() -> ControlExample {
        ControlExample(
            header: tr("Data binding"),
            xaml: """
                <Grid RowDefinitions="*,Auto">
                    <TextBlock Margin="0,0,0,12" TextWrapping="WrapWholeWords"
                               Text="When data binding, use the MenuItemsSource property to bind to an observable collection of items, and do not set the MenuItems property. In addition, set the MenuItemTemplate property and use a NavigationViewItem as the data template. If you wish to bind to the header content as well, use data template selectors via the MenuItemTemplateSelector property. "/>
                    <NavigationView Name="nvSample4" Grid.Row="1" Height="460" IsTabStop="False">
                        <StackPanel>
                            <Frame Name="contentFrame4"/>
                        </StackPanel>
                    </NavigationView>
                </Grid>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! Grid
                let navView = try root.findName("nvSample4") as! NavigationView
                let contentFrame = try root.findName("contentFrame4") as! Frame
                contentFrame.navigated.addHandler { _, args in
                    (args.content as! Page).content = samplePage(boxedInt32(args.parameter) ?? 1)
                }

                protocol MenuEntry {}
                final class Category: MenuEntry {
                    init(_ name: String, glyph: String, tooltip: String) { self.name = name; self.glyph = glyph; self.tooltip = tooltip }
                    let name: String, glyph: String, tooltip: String
                }
                final class Separator: MenuEntry {}
                final class Header: MenuEntry { let name: String; init(_ name: String) { self.name = name } }

                final class MenuItemTemplateSelector: DataTemplateSelector, @unchecked Sendable {
                    nonisolated override init() { super.init() }

                    override func selectTemplateCore(_ item: Any!) throws -> DataTemplate! {
                        let xaml: String
                        switch item {
                        case let category as Category:
                            xaml = \"""
                                <DataTemplate xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
                                    <NavigationViewItem Content="\\(category.name)" ToolTipService.ToolTip="\\(category.tooltip)">
                                        <NavigationViewItem.Icon>
                                            <SymbolIcon Symbol="\\(category.glyph)"/>
                                        </NavigationViewItem.Icon>
                                    </NavigationViewItem>
                                </DataTemplate>
                                \"""
                        case let header as Header:
                            xaml = \"""
                                <DataTemplate xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
                                    <NavigationViewItemHeader Content="\\(header.name)"/>
                                </DataTemplate>
                                \"""
                        // the remaining kind of entry
                        default:
                            xaml = \"""
                                <DataTemplate xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
                                    <NavigationViewItemSeparator/>
                                </DataTemplate>
                                \"""
                        }
                        let template: DataTemplate = try XamlReader.load(xaml) as! DataTemplate
                        return template
                    }
                }

                // MenuItemsSource instead of MenuItems; the selector gives each kind of entry its template
                navView.menuItemTemplateSelector = MenuItemTemplateSelector()
                let entries: [MenuEntry] = [
                    Category("Category 1", glyph: "Home", tooltip: "This is category 1"),
                    Category("Category 2", glyph: "Keyboard", tooltip: "This is category 2"),
                    Separator(),
                    Header("More categories"),
                    Category("Category 3", glyph: "Library", tooltip: "This is category 3"),
                    Category("Category 4", glyph: "Mail", tooltip: "This is category 4"),
                ]
                let categories = observableItems(entries)
                navView.menuItemsSource = categories

                navView.selectionChanged.addHandler { sender, args in
                    let navView = sender!
                    if args.isSettingsSelected {
                        _ = try? contentFrame.navigate(samplePageType, Int32(0))
                    } else {
                        let category = args.selectedItem as! Category
                        navView.header = "Sample Page " + String(category.name.suffix(1))
                        _ = try? contentFrame.navigate(samplePageType, Int32(1))
                    }
                }
                // XAML compares items by identity: pass the collection's own object
                navView.selectedItem = categories.item(at: 0)
                """,
            stretches: true,
            wire: { root in
                let root = root as! Grid
                let navView = try root.findName("nvSample4") as! NavigationView
                navView.bringIntoViewRequested.addHandler { _, args in args?.handled = true }
                let contentFrame = try root.findName("contentFrame4") as! Frame
                contentFrame.navigated.addHandler { _, args in
                    (args!.content as! WinUI.Page).content = samplePage(boxedInt32(args!.parameter) ?? 1)
                }
                navView.menuItemTemplateSelector = MenuItemTemplateSelector()
                let entries: [MenuEntry] = [
                    Category("Category 1", glyph: "Home", tooltip: "This is category 1"),
                    Category("Category 2", glyph: "Keyboard", tooltip: "This is category 2"),
                    Separator(),
                    Header("More categories"),
                    Category("Category 3", glyph: "Library", tooltip: "This is category 3"),
                    Category("Category 4", glyph: "Mail", tooltip: "This is category 4"),
                ]
                let categories = observableItems(entries)
                navView.menuItemsSource = categories

                navView.selectionChanged.addHandler { sender, args in
                    let navView = sender!
                    if args!.isSettingsSelected {
                        _ = try? contentFrame.navigate(samplePageType, Int32(0))
                    } else {
                        let category = args!.selectedItem as! Category
                        navView.header = "Sample Page " + String(category.name.suffix(1))
                        _ = try? contentFrame.navigate(samplePageType, Int32(1))
                    }
                }
                // XAML compares items by identity: pass the collection's own object
                navView.selectedItem = categories.item(at: 0)
            })
    }

    private static func footerMenuItems() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: panePositionOptionsXAML)
        return ControlExample(
            header: tr("NavigationView with Footer Menu Items"),
            xaml: """
                <Grid RowDefinitions="*,Auto">
                    <TextBlock Margin="0,0,0,12" TextWrapping="WrapWholeWords"
                               Text="You can add clickable menu items to the footer of your NavigationView that participate in the same selection model as items in the main menu. In Top PaneDisplayMode, these items will appear aligned to the right of the NavigationView. In Left PaneDisplayMode, these items will appear aligned to the bottom of the NavigationView. "/>
                    <NavigationView Name="nvSample9" Grid.Row="1" Height="460" Header="This is Header Text" IsSettingsVisible="False"
                                    IsTabStop="False" PaneDisplayMode="Left">
                        <NavigationView.MenuItems>
                            <NavigationViewItem Content="Browse" Icon="Library" Tag="SamplePage1"/>
                            <NavigationViewItem Content="Track an Order" Icon="Map" Tag="SamplePage2"/>
                            <NavigationViewItem Content="Order History" Icon="Tag" Tag="SamplePage3"/>
                        </NavigationView.MenuItems>
                        <NavigationView.FooterMenuItems>
                            <NavigationViewItem Content="Account" Icon="Contact" Tag="SamplePage4"/>
                            <NavigationViewItem Content="Your Cart" Icon="Shop" Tag="SamplePage5"/>
                            <NavigationViewItem Content="Help" Icon="Help" Tag="SamplePage5"/>
                        </NavigationView.FooterMenuItems>
                        <Frame Name="contentFrame9"/>
                    </NavigationView>
                </Grid>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! Grid
                let navView = try root.findName("nvSample9") as! NavigationView
                let contentFrame = try root.findName("contentFrame9") as! Frame
                contentFrame.navigated.addHandler { _, args in
                    (args.content as! Page).content = samplePage(boxedInt32(args.parameter) ?? 1)
                }

                navView.selectionChanged.addHandler { _, args in
                    let page = pageNumber(of: args.selectedItem as! NavigationViewItem)
                    if let info = args.recommendedNavigationTransitionInfo {
                        _ = try? contentFrame.navigate(samplePageType, page, info)
                    } else {
                        _ = try? contentFrame.navigate(samplePageType, page)
                    }
                }
                navView.selectedItem = navView.menuItems[0]

                // Options: RadioButtons "Pane position:" (Left mode, Top mode)
                let panePosition: RadioButtons = options.requireElement("PanePosition")
                panePosition.selectionChanged.addHandler { sender, _ in
                    let left = (sender as! RadioButtons).selectedIndex == 0
                    navView.paneDisplayMode = left ? .left : .top
                    navView.isPaneOpen = left
                }
                """,
            options: options,
            stretches: true,
            wire: { root in
                let root = root as! Grid
                let navView = try root.findName("nvSample9") as! NavigationView
                navView.bringIntoViewRequested.addHandler { _, args in args?.handled = true }
                let contentFrame = try root.findName("contentFrame9") as! Frame
                contentFrame.navigated.addHandler { _, args in
                    (args!.content as! WinUI.Page).content = samplePage(boxedInt32(args!.parameter) ?? 1)
                }
                navView.selectionChanged.addHandler { _, args in
                    let page = pageNumber(of: args!.selectedItem as! NavigationViewItem)
                    if let info = args!.recommendedNavigationTransitionInfo {
                        _ = try? contentFrame.navigate(samplePageType, page, info)
                    } else {
                        _ = try? contentFrame.navigate(samplePageType, page)
                    }
                }
                navView.selectedItem = navView.menuItems[0]

                let panePosition: RadioButtons = options.requireElement("PanePosition")
                panePosition.selectionChanged.addHandler { sender, _ in
                    let left = (sender as! RadioButtons).selectedIndex == 0
                    navView.paneDisplayMode = left ? .left : .top
                    navView.isPaneOpen = left
                }
            })
    }

    private static func hierarchical() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: paneModeOptionsXAML)
        return ControlExample(
            header: tr("Hierarchical NavigationView"),
            xaml: """
                <Grid RowDefinitions="Auto,Auto">
                    <RichTextBlock Margin="0,0,0,15" TextWrapping="Wrap">
                        <Paragraph>
                            NavigationView supports hierarchy in Left, LeftCompact, and Top display modes.<LineBreak/>
                        </Paragraph>
                        <Paragraph>
                            In the example below, the "Account" tab navigates to its own page while "Document options" only opens up its subtree of items. This is done by setting the SelectsOnInvoked property to false on the Document options NavigationView Item.<LineBreak/>
                        </Paragraph>
                        <Paragraph>
                            In both Top and Left modes, clicking the arrows on NavigationViewItems will expand or collapse the subtree. Clicking or tapping elsewhere on the NavigationViewItem will collapse or expand the subtree.<LineBreak/>
                        </Paragraph>
                        <Paragraph>
                            Switch between the three pane display modes on the right.
                        </Paragraph>
                    </RichTextBlock>
                    <NavigationView Name="nvSample8" Grid.Row="1" Height="460" IsTabStop="False" PaneDisplayMode="Left">
                        <NavigationView.MenuItems>
                            <NavigationViewItem Content="Home" Icon="Home" Tag="SamplePage1" ToolTipService.ToolTip="Home"/>
                            <NavigationViewItem Content="Account" Icon="Contact" Tag="SamplePage2" ToolTipService.ToolTip="Account">
                                <NavigationViewItem.MenuItems>
                                    <NavigationViewItem Content="Mail" Icon="Mail" Tag="SamplePage3" ToolTipService.ToolTip="Mail"/>
                                    <NavigationViewItem Content="Calendar" Icon="Calendar" Tag="SamplePage4" ToolTipService.ToolTip="Calendar"/>
                                </NavigationViewItem.MenuItems>
                            </NavigationViewItem>
                            <NavigationViewItem Content="Document options" Icon="Page2" ToolTipService.ToolTip="Document options"
                                                SelectsOnInvoked="False">
                                <NavigationViewItem.MenuItems>
                                    <NavigationViewItem Content="Create new" Icon="NewFolder" Tag="SamplePage5" ToolTipService.ToolTip="Create new"/>
                                    <NavigationViewItem Content="Upload file" Icon="OpenLocal" Tag="SamplePage6" ToolTipService.ToolTip="Upload file"/>
                                </NavigationViewItem.MenuItems>
                            </NavigationViewItem>
                        </NavigationView.MenuItems>
                        <Frame Name="contentFrame8"/>
                    </NavigationView>
                </Grid>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! Grid
                let navView = try root.findName("nvSample8") as! NavigationView
                let contentFrame = try root.findName("contentFrame8") as! Frame
                contentFrame.navigated.addHandler { _, args in
                    (args.content as! Page).content = samplePage(boxedInt32(args.parameter) ?? 1)
                }

                navView.selectionChanged.addHandler { sender, args in
                    let navView = sender!
                    if args.isSettingsSelected {
                        _ = try? contentFrame.navigate(samplePageType, Int32(0))
                    } else {
                        let page = pageNumber(of: args.selectedItem as! NavigationViewItem)
                        navView.header = "Sample Page \\(page)"
                        _ = try? contentFrame.navigate(samplePageType, page)
                    }
                }
                navView.selectedItem = navView.menuItems[0]

                // Options: RadioButtons "PanePosition:" (Left, Top, LeftCompact)
                let panePosition: RadioButtons = options.requireElement("PanePosition")
                panePosition.selectionChanged.addHandler { sender, _ in
                    let index = Int((sender as? RadioButtons)?.selectedIndex ?? 0)
                    // A click raises SelectionChanged once with -1 before the new selection
                    guard (0..<3).contains(index) else { return }
                    navView.paneDisplayMode = [.left, .top, .leftCompact][index]
                    navView.isPaneOpen = index == 0
                }
                """,
            options: options,
            stretches: true,
            wire: { root in
                let root = root as! Grid
                let navView = try root.findName("nvSample8") as! NavigationView
                navView.bringIntoViewRequested.addHandler { _, args in args?.handled = true }
                let contentFrame = try root.findName("contentFrame8") as! Frame
                contentFrame.navigated.addHandler { _, args in
                    (args!.content as! WinUI.Page).content = samplePage(boxedInt32(args!.parameter) ?? 1)
                }
                navView.selectionChanged.addHandler { sender, args in
                    let navView = sender!
                    if args!.isSettingsSelected {
                        _ = try? contentFrame.navigate(samplePageType, Int32(0))
                    } else {
                        let page = pageNumber(of: args!.selectedItem as! NavigationViewItem)
                        navView.header = "Sample Page \(page)"
                        _ = try? contentFrame.navigate(samplePageType, page)
                    }
                }
                navView.selectedItem = navView.menuItems[0]

                let panePosition: RadioButtons = options.requireElement("PanePosition")
                panePosition.selectionChanged.addHandler { sender, _ in
                    let index = Int((sender as? RadioButtons)?.selectedIndex ?? 0)
                    // A click raises SelectionChanged once with -1 before the new selection
                    guard (0..<3).contains(index) else { return }
                    navView.paneDisplayMode = [.left, .top, .leftCompact][index]
                    navView.isPaneOpen = index == 0
                }
            })
    }

    private static func apiInAction() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: apiOptionsXAML)
        return ControlExample(
            header: tr("API in action"),
            xaml: """
                <NavigationView Name="nvSample" Height="540" Margin="0,12,0,0" ExpandedModeThresholdWidth="500" Header="Header"
                                IsTabStop="False" PaneDisplayMode="Left" PaneTitle="Pane Title">
                    <NavigationView.MenuItems>
                        <NavigationViewItem Name="SamplePage1Item" Content="Menu Item1" Tag="SamplePage1">
                            <NavigationViewItem.Icon>
                                <SymbolIcon Symbol="Play"/>
                            </NavigationViewItem.Icon>
                        </NavigationViewItem>
                        <NavigationViewItemHeader Content="Actions"/>
                        <NavigationViewItem Name="SamplePage2Item" Content="Menu Item2" SelectsOnInvoked="True" Tag="SamplePage2">
                            <NavigationViewItem.Icon>
                                <SymbolIcon Symbol="Save"/>
                            </NavigationViewItem.Icon>
                        </NavigationViewItem>
                        <NavigationViewItem Name="SamplePage3Item" Content="Menu Item3" Tag="SamplePage3">
                            <NavigationViewItem.Icon>
                                <SymbolIcon Symbol="Refresh"/>
                            </NavigationViewItem.Icon>
                        </NavigationViewItem>
                    </NavigationView.MenuItems>
                    <NavigationView.PaneCustomContent>
                        <HyperlinkButton Name="PaneHyperlink" Margin="12,0" Content="More info" Visibility="Collapsed"/>
                    </NavigationView.PaneCustomContent>
                    <NavigationView.AutoSuggestBox>
                        <AutoSuggestBox Name="SearchBox" QueryIcon="Find" AutomationProperties.Name="Search"/>
                    </NavigationView.AutoSuggestBox>
                    <NavigationView.PaneFooter>
                        <StackPanel Name="FooterStackPanel" Orientation="Vertical" Visibility="Collapsed">
                            <NavigationViewItem AutomationProperties.Name="download" Icon="Download"/>
                            <NavigationViewItem AutomationProperties.Name="favorite" Icon="Favorite"/>
                        </StackPanel>
                    </NavigationView.PaneFooter>
                    <Frame Name="contentFrame"/>
                </NavigationView>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! NavigationView
                let navView = root
                let contentFrame = try root.findName("contentFrame") as! Frame
                let samplePage2Item = try root.findName("SamplePage2Item") as! NavigationViewItem
                let paneHyperlink = try root.findName("PaneHyperlink") as! HyperlinkButton
                let searchBox = try root.findName("SearchBox") as! AutoSuggestBox
                let footerStackPanel = try root.findName("FooterStackPanel") as! StackPanel
                contentFrame.navigated.addHandler { _, args in
                    (args.content as! Page).content = samplePage(boxedInt32(args.parameter) ?? 1)
                }

                // Options: CheckBox "Settings item visible", "Back button visible", "Back button enabled", "AutoSuggestBox visible",
                //          TextBox "Header:", CheckBox "Always show header", TextBox "PaneTitle:", CheckBox "PaneCustomContent visible",
                //          CheckBox "PaneFooter visible", RadioButtons "PanePosition:", CheckBox "Keyboard SelectionFollowsFocus",
                //          CheckBox "Selection of Menu Item2 suppressed"
                let toggled = { (name: String, change: @escaping @MainActor (Bool) -> Void) in
                    let box: CheckBox = options.requireElement(name)
                    box.click.addHandler { sender, _ in change((sender as! CheckBox).isChecked == true) }
                }
                toggled("settingsCheck") { navView.isSettingsVisible = $0 }
                toggled("visibleCheck") { navView.isBackButtonVisible = $0 ? .visible : .collapsed }
                toggled("enableCheck") { navView.isBackEnabled = $0 }
                toggled("autoSuggestCheck") { navView.autoSuggestBox = $0 ? searchBox : nil }
                toggled("headerCheck") { navView.alwaysShowHeader = $0 }
                toggled("panemcCheck") { paneHyperlink.visibility = $0 ? .visible : .collapsed }
                toggled("paneFooterCheck") { footerStackPanel.visibility = $0 ? .visible : .collapsed }
                toggled("sffCheck") { navView.selectionFollowsFocus = $0 ? .enabled : .disabled }
                toggled("suppressselectionCheck") { samplePage2Item.selectsOnInvoked = !$0 }

                // Header and PaneTitle follow the two text boxes
                let headerText: TextBox = options.requireElement("headerText")
                let paneText: TextBox = options.requireElement("paneText")
                headerText.textChanged.addHandler { sender, _ in navView.header = (sender as! TextBox).text }
                paneText.textChanged.addHandler { sender, _ in navView.paneTitle = (sender as! TextBox).text }
                let panePosition: RadioButtons = options.requireElement("panePosition")
                panePosition.selectionChanged.addHandler { sender, _ in
                    let left = (sender as! RadioButtons).selectedIndex == 0
                    navView.paneDisplayMode = left ? .left : .top
                    navView.isPaneOpen = left
                    // The footer items stack on the left and run along the top pane
                    footerStackPanel.orientation = left ? .vertical : .horizontal
                }

                navView.selectionChanged.addHandler { _, args in
                    if args.isSettingsSelected {
                        _ = try? contentFrame.navigate(samplePageType, Int32(0))
                    } else {
                        let page = pageNumber(of: args.selectedItem as! NavigationViewItem)
                        headerText.text = "Sample Page \\(page)"
                        _ = try? contentFrame.navigate(samplePageType, page)
                    }
                }
                """,
            options: options,
            stretches: true,
            wire: { root in
                let root = root as! NavigationView
                let navView = root
                navView.bringIntoViewRequested.addHandler { _, args in args?.handled = true }
                let contentFrame = try root.findName("contentFrame") as! Frame
                let samplePage2Item = try root.findName("SamplePage2Item") as! NavigationViewItem
                let paneHyperlink = try root.findName("PaneHyperlink") as! HyperlinkButton
                let searchBox = try root.findName("SearchBox") as! AutoSuggestBox
                let footerStackPanel = try root.findName("FooterStackPanel") as! StackPanel
                contentFrame.navigated.addHandler { _, args in
                    (args!.content as! WinUI.Page).content = samplePage(boxedInt32(args!.parameter) ?? 1)
                }

                let toggled = { (name: String, change: @escaping @MainActor (Bool) -> Void) in
                    let box: CheckBox = options.requireElement(name)
                    box.click.addHandler { sender, _ in change((sender as! CheckBox).isChecked == true) }
                }
                toggled("settingsCheck") { navView.isSettingsVisible = $0 }
                toggled("visibleCheck") { navView.isBackButtonVisible = $0 ? .visible : .collapsed }
                toggled("enableCheck") { navView.isBackEnabled = $0 }
                toggled("autoSuggestCheck") { navView.autoSuggestBox = $0 ? searchBox : nil }
                toggled("headerCheck") { navView.alwaysShowHeader = $0 }
                toggled("panemcCheck") { paneHyperlink.visibility = $0 ? .visible : .collapsed }
                toggled("paneFooterCheck") { footerStackPanel.visibility = $0 ? .visible : .collapsed }
                toggled("sffCheck") { navView.selectionFollowsFocus = $0 ? .enabled : .disabled }
                toggled("suppressselectionCheck") { samplePage2Item.selectsOnInvoked = !$0 }

                let headerText: TextBox = options.requireElement("headerText")
                let paneText: TextBox = options.requireElement("paneText")
                headerText.textChanged.addHandler { sender, _ in navView.header = (sender as! TextBox).text }
                paneText.textChanged.addHandler { sender, _ in navView.paneTitle = (sender as! TextBox).text }
                let panePosition: RadioButtons = options.requireElement("panePosition")
                panePosition.selectionChanged.addHandler { sender, _ in
                    let left = (sender as! RadioButtons).selectedIndex == 0
                    navView.paneDisplayMode = left ? .left : .top
                    navView.isPaneOpen = left
                    footerStackPanel.orientation = left ? .vertical : .horizontal
                }

                navView.selectionChanged.addHandler { _, args in
                    if args!.isSettingsSelected {
                        _ = try? contentFrame.navigate(samplePageType, Int32(0))
                    } else {
                        let page = pageNumber(of: args!.selectedItem as! NavigationViewItem)
                        headerText.text = "Sample Page \(page)"
                        _ = try? contentFrame.navigate(samplePageType, page)
                    }
                }
            })
    }

    // 选项栏不进源码显示，经 requireXaml 加载。
    private static let panePositionOptionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
            <RadioButtons Name="PanePosition" Header="Pane position:" SelectedIndex="0">
                <RadioButton Content="Left mode"/>
                <RadioButton Content="Top mode"/>
            </RadioButtons>
        </StackPanel>
        """

    private static let paneModeOptionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
            <RadioButtons Name="PanePosition" Header="PanePosition:" SelectedIndex="0">
                <RadioButton Content="Left mode"/>
                <RadioButton Content="Top mode"/>
                <RadioButton Content="LeftCompact mode"/>
            </RadioButtons>
        </StackPanel>
        """

    private static let apiOptionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
            <CheckBox Name="settingsCheck" Content="Settings item visible" IsChecked="True"/>
            <CheckBox Name="visibleCheck" Content="Back button visible" IsChecked="True"/>
            <CheckBox Name="enableCheck" Content="Back button enabled" IsChecked="False"/>
            <CheckBox Name="autoSuggestCheck" Content="AutoSuggestBox visible" IsChecked="True"/>
            <TextBlock Margin="0,12,0,0" Text="Header:"/>
            <TextBox Name="headerText" AutomationProperties.Name="Header property" Text="Header"/>
            <CheckBox Name="headerCheck" Content="Always show header" IsChecked="True"/>
            <TextBlock Margin="0,12,0,0" Text="PaneTitle:"/>
            <TextBox Name="paneText" AutomationProperties.Name="PaneTitle property" Text="Pane Title"/>
            <CheckBox Name="panemcCheck" Content="PaneCustomContent visible" IsChecked="False"/>
            <CheckBox Name="paneFooterCheck" Content="PaneFooter visible" IsChecked="False"/>
            <TextBlock Margin="0,12,0,0" Text="PanePosition:"/>
            <RadioButtons Name="panePosition" SelectedIndex="0">
                <RadioButton Content="Left"/>
                <RadioButton Content="Top"/>
            </RadioButtons>
            <CheckBox Name="sffCheck" Content="Keyboard SelectionFollowsFocus" IsChecked="False"/>
            <CheckBox Name="suppressselectionCheck" Content="Selection of Menu Item2 suppressed" IsChecked="False"/>
        </StackPanel>
        """
}

/// 上游是 CategoryBase 的三个子类：分类、分组头、分隔线，数据绑定示例的 MenuItemsSource 装它们。
private protocol MenuEntry {}
private final class Category: MenuEntry {
    init(_ name: String, glyph: String, tooltip: String) {
        self.name = name
        self.glyph = glyph
        self.tooltip = tooltip
    }

    let name: String
    let glyph: String
    let tooltip: String
}
private final class Separator: MenuEntry {}
private final class Header: MenuEntry {
    init(_ name: String) { self.name = name }
    let name: String
}

/// 上游的模板用 x:Bind 取条目的值；这里给每个条目一份写好值的模板，NavigationView 在每种窗格里都向选择器要模板。
private final class MenuItemTemplateSelector: DataTemplateSelector, @unchecked Sendable {
    nonisolated override init() { super.init() }

    override func selectTemplateCore(_ item: Any!) throws -> DataTemplate! {
        let xaml: String
        switch item {
        case let category as Category:
            xaml = """
                <DataTemplate xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
                    <NavigationViewItem Content="\(category.name)" ToolTipService.ToolTip="\(category.tooltip)">
                        <NavigationViewItem.Icon>
                            <SymbolIcon Symbol="\(category.glyph)"/>
                        </NavigationViewItem.Icon>
                    </NavigationViewItem>
                </DataTemplate>
                """
        case let header as Header:
            xaml = """
                <DataTemplate xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
                    <NavigationViewItemHeader Content="\(header.name)"/>
                </DataTemplate>
                """
        // the remaining kind of entry
        default:
            xaml = """
                <DataTemplate xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
                    <NavigationViewItemSeparator/>
                </DataTemplate>
                """
        }
        let template: DataTemplate = try XamlReader.load(xaml) as! DataTemplate
        return template
    }
}

/// 菜单项的 Tag 是 "SamplePage1"…，末位是示例页的编号（同上游取子串的最后一位）。
private func pageNumber(of item: NavigationViewItem) -> Int32 {
    Int32((boxedString(item.tag) ?? "1").last?.wholeNumberValue ?? 1)
}
