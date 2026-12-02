import ControlsModule
import CppWinRT
import RsUI
import WinUI
import WindowsFoundation

/// StandardUICommand 的示例，对应上游 Samples/StandardUICommand/StandardUICommandPage.xaml。上游用 x:Bind 把命令
/// 接到模板里的 SwipeItem 和 AppBarButton 上，悬停按钮用 UserControl 的视觉状态切换；XamlReader 里没有绑定，
/// 这里在 ContainerContentChanging 里逐行接，悬停用指针事件切换。
enum StandardUICommandSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            multipleControls()
        ]
    }

    private static func multipleControls() -> ControlExample {
        ControlExample(
            header: tr("Exposing a command in multiple controls using StandardUICommand"),
            xaml: #"""
                <Grid xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                      xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
                      RowDefinitions="Auto,Auto,*">
                    <Grid.Resources>
                        <Style x:Key="HorizontalSwipe" BasedOn="{StaticResource DefaultListViewItemStyle}" TargetType="ListViewItem">
                            <Setter Property="Height" Value="60"/>
                            <Setter Property="Padding" Value="0"/>
                            <Setter Property="HorizontalContentAlignment" Value="Stretch"/>
                            <Setter Property="VerticalContentAlignment" Value="Stretch"/>
                            <Setter Property="BorderThickness" Value="0"/>
                        </Style>
                    </Grid.Resources>
                    <TextBlock Margin="0,0,0,12" TextWrapping="Wrap"
                               Text="StandardUICommand allows the sharing of the UX associated with a command. In this instance we are using a StandardUICommand to quickly place the delete command in multiple controls. The StandardUICommand contains the icon, label, keyboard shortcut, and a description."/>
                    <MenuBar Grid.Row="1">
                        <MenuBarItem Title="File">
                            <MenuFlyoutItem Text="New"/>
                            <MenuFlyoutItem Text="Open..."/>
                            <MenuFlyoutItem Text="Save"/>
                            <MenuFlyoutItem Text="Exit"/>
                        </MenuBarItem>
                        <MenuBarItem Title="Edit">
                            <MenuFlyoutItem Name="DeleteFlyoutItem"/>
                        </MenuBarItem>
                        <MenuBarItem Title="Help">
                            <MenuFlyoutItem Text="About"/>
                        </MenuBarItem>
                    </MenuBar>
                    <ListView Name="List" Grid.Row="2" Height="500" IsItemClickEnabled="True" SelectionMode="Single"
                              ItemContainerStyle="{StaticResource HorizontalSwipe}">
                        <ListView.ItemTemplate>
                            <DataTemplate>
                                <SwipeControl Name="Swipe">
                                    <SwipeControl.RightItems>
                                        <SwipeItems Mode="Execute">
                                            <SwipeItem Name="DeleteSwipeItem" Background="Red"/>
                                        </SwipeItems>
                                    </SwipeControl.RightItems>
                                    <Grid VerticalAlignment="Center">
                                        <TextBlock Margin="10" HorizontalAlignment="Left" VerticalAlignment="Center" FontSize="18" Text="{Binding}"/>
                                        <AppBarButton Name="HoverButton" HorizontalAlignment="Right" IsTabStop="False" Visibility="Collapsed"/>
                                    </Grid>
                                </SwipeControl>
                            </DataTemplate>
                        </ListView.ItemTemplate>
                    </ListView>
                </Grid>
                """#,
            swift: #"""
                let root = try XamlReader.load(xaml) as! Grid
                let command = StandardUICommand(.delete)
                var rows = (0..<15).map { "List item \($0)" }
                let items = single_threaded_observable_vector(rows)!
                let list = try root.findName("List") as! ListView
                list.itemsSource = items
                command.executeRequested.addHandler { _, args in
                    // A string passed as a command parameter comes back as a boxed string
                    let text = (args?.parameter as? IInspectable)?.boxedString
                    let index = text.flatMap { rows.firstIndex(of: $0) } ?? Int(list.selectedIndex)
                    guard index >= 0 else { return }
                    rows.remove(at: index)
                    try? items.RemoveAt(UInt32(index))
                }
                let deleteItem = try root.findName("DeleteFlyoutItem") as! MenuFlyoutItem
                deleteItem.command = command

                // Each row: the swipe item and the hover button share the command, plus a context menu
                list.containerContentChanging.addHandler { _, args in
                    guard let args, let container = args.itemContainer as? ListViewItem,
                          let row = container.contentTemplateRoot as? Grid else { return }
                    let swipe = try row.findName("Swipe") as? SwipeControl
                    let hover = try row.findName("HoverButton") as? AppBarButton
                    let delete = swipe?.rightItems?.getAt(0)
                    delete?.command = command
                    hover?.command = command
                    delete?.commandParameter = args.item
                    hover?.commandParameter = args.item
                    let contextItem = MenuFlyoutItem()
                    contextItem.command = command
                    let flyout = MenuFlyout()
                    flyout.items.append(contextItem)
                    container.contextFlyout = flyout
                    // The hover button follows the mouse only
                    swipe?.pointerEntered.addHandler { _, e in
                        if e?.pointer?.pointerDeviceType != .touch { hover?.visibility = .visible }
                    }
                    swipe?.pointerExited.addHandler { _, _ in hover?.visibility = .collapsed }
                }
                """#,
            wire: { root in
                let command = StandardUICommand(.delete)
                var rows = (0..<15).map { "List item \($0)" }
                let items = single_threaded_observable_vector(rows)!
                let list = try root.findName("List") as! ListView
                list.itemsSource = items
                command.executeRequested.addHandler { _, args in
                    // A string passed as a command parameter comes back as a boxed string
                    let text = (args?.parameter as? IInspectable)?.boxedString
                    let index = text.flatMap { rows.firstIndex(of: $0) } ?? Int(list.selectedIndex)
                    guard index >= 0 else { return }
                    rows.remove(at: index)
                    try? items.RemoveAt(UInt32(index))
                }
                let deleteItem = try root.findName("DeleteFlyoutItem") as! MenuFlyoutItem
                deleteItem.command = command
                list.containerContentChanging.addHandler { _, args in
                    guard let args, let container = args.itemContainer as? ListViewItem,
                        let row = container.contentTemplateRoot as? Grid
                    else { return }
                    let swipe = try row.findName("Swipe") as? SwipeControl
                    let hover = try row.findName("HoverButton") as? AppBarButton
                    let delete = swipe?.rightItems?.getAt(0)
                    delete?.command = command
                    hover?.command = command
                    delete?.commandParameter = args.item
                    hover?.commandParameter = args.item
                    let contextItem = MenuFlyoutItem()
                    contextItem.command = command
                    let flyout = MenuFlyout()
                    flyout.items.append(contextItem)
                    container.contextFlyout = flyout
                    swipe?.pointerEntered.addHandler { _, e in
                        if e?.pointer?.pointerDeviceType != .touch { hover?.visibility = .visible }
                    }
                    swipe?.pointerExited.addHandler { _, _ in hover?.visibility = .collapsed }
                }
            })
    }
}
