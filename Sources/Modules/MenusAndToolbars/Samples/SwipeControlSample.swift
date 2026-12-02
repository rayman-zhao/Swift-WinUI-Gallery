import ControlsModule
import CppWinRT
import Foundation
import RsUI
import WinUI
import WindowsFoundation

/// SwipeControl 的示例，对应上游 Samples/SwipeControl/SwipeControlPage.xaml。上游把 SwipeItems 和图标放在
/// Page / ListView 的 Resources 里经 x:Name 引用，这里放在各示例根元素的 Resources 里用 x:Key 取。
enum SwipeControlSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            revealActions(),
            invokeExecute(),
            listView(),
            ControlExample(
                header: tr("Gradient Background"),
                xaml: #"""
                    <Border xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                            xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
                        <Border.Resources>
                            <FontIconSource x:Key="LockIcon" Glyph="&#xE72E;"/>
                            <LinearGradientBrush x:Key="PurpleGradient" StartPoint="0,0.5" EndPoint="1,0.5">
                                <GradientStop Offset="0.0" Color="#ff8990f9"/>
                                <GradientStop Offset="0.5" Color="#ff5b66fb"/>
                                <GradientStop Offset="1.0" Color="#ff5c1df4"/>
                            </LinearGradientBrush>
                            <SwipeItems x:Key="right" Mode="Execute">
                                <SwipeItem Background="{StaticResource PurpleGradient}" BehaviorOnInvoked="Close"
                                           IconSource="{StaticResource LockIcon}" Text="Lock"/>
                            </SwipeItems>
                        </Border.Resources>
                        <SwipeControl Width="500" Height="68" Margin="12" BorderBrush="{ThemeResource ButtonBackground}"
                                      BorderThickness="1" RightItems="{StaticResource right}">
                            <TextBlock Margin="12" HorizontalAlignment="Center" VerticalAlignment="Center" Text="Swipe Left"/>
                        </SwipeControl>
                    </Border>
                    """#),
            customIcons(),
        ]
    }

    private static func revealActions() -> ControlExample {
        ControlExample(
            header: tr("Swipe right to reveal actions"),
            xaml: #"""
                <Border xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
                    <Border.Resources>
                        <FontIconSource x:Key="AcceptIcon" Glyph="&#xE8FB;"/>
                        <FontIconSource x:Key="FlagIcon" Glyph="&#xE7C1;"/>
                        <SwipeItems x:Key="left" Mode="Reveal">
                            <SwipeItem Background="{ThemeResource ButtonBackgroundThemeBrush}" Foreground="{ThemeResource AppBarItemForegroundThemeBrush}"
                                       IconSource="{StaticResource AcceptIcon}" Text="Accept"/>
                            <SwipeItem Background="{ThemeResource ButtonBackgroundThemeBrush}" Foreground="{ThemeResource AppBarItemForegroundThemeBrush}"
                                       IconSource="{StaticResource FlagIcon}" Text="Flag"/>
                        </SwipeItems>
                    </Border.Resources>
                    <SwipeControl Name="Swipe" Width="500" Height="68" Margin="12" BorderBrush="{ThemeResource ButtonBackground}"
                                  BorderThickness="1" LeftItems="{StaticResource left}">
                        <TextBlock Margin="12" HorizontalAlignment="Center" VerticalAlignment="Center" Text="Swipe Right"/>
                    </SwipeControl>
                </Border>
                """#,
            swift: """
                let root = try XamlReader.load(xaml) as! Border
                let swipe = try root.findName("Swipe") as! SwipeControl
                let text = swipe.content as! TextBlock
                let accept = swipe.leftItems.getAt(0)
                let flag = swipe.leftItems.getAt(1)
                var isAccepted = false
                var isFlagged = false
                let refresh = {
                    if isAccepted && isFlagged { text.text = "Swipe Right - Accepted & Flagged" }
                    else if isAccepted { text.text = "Swipe Right - Accepted" }
                    else if isFlagged { text.text = "Swipe Right - Flagged" }
                    else { text.text = "Swipe Right" }
                }
                accept?.invoked.addHandler { _, _ in
                    isAccepted.toggle()
                    accept?.text = isAccepted ? "Cancel" : "Accept"
                    let icon = FontIconSource()
                    icon.glyph = isAccepted ? "\\u{E711}" : "\\u{E10B}"
                    accept?.iconSource = icon
                    refresh()
                }
                flag?.invoked.addHandler { _, _ in
                    isFlagged.toggle()
                    flag?.text = isFlagged ? "Unmark" : "Flag"
                    let icon = FontIconSource()
                    icon.glyph = isFlagged ? "\\u{EB4B}" : "\\u{E129}"
                    flag?.iconSource = icon
                    refresh()
                }
                """,
            wire: { root in
                let swipe = try root.findName("Swipe") as! SwipeControl
                let text = swipe.content as! TextBlock
                let accept = swipe.leftItems.getAt(0)
                let flag = swipe.leftItems.getAt(1)
                var isAccepted = false
                var isFlagged = false
                let refresh = {
                    if isAccepted && isFlagged {
                        text.text = "Swipe Right - Accepted & Flagged"
                    } else if isAccepted {
                        text.text = "Swipe Right - Accepted"
                    } else if isFlagged {
                        text.text = "Swipe Right - Flagged"
                    } else {
                        text.text = "Swipe Right"
                    }
                }
                accept?.invoked.addHandler { _, _ in
                    isAccepted.toggle()
                    accept?.text = isAccepted ? "Cancel" : "Accept"
                    let icon = FontIconSource()
                    icon.glyph = isAccepted ? "\u{E711}" : "\u{E10B}"
                    accept?.iconSource = icon
                    refresh()
                }
                flag?.invoked.addHandler { _, _ in
                    isFlagged.toggle()
                    flag?.text = isFlagged ? "Unmark" : "Flag"
                    let icon = FontIconSource()
                    icon.glyph = isFlagged ? "\u{EB4B}" : "\u{E129}"
                    flag?.iconSource = icon
                    refresh()
                }
            })
    }

    private static func invokeExecute() -> ControlExample {
        ControlExample(
            header: tr("Swipe left to invoke an execute"),
            xaml: #"""
                <Border xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
                    <Border.Resources>
                        <FontIconSource x:Key="ArchiveIcon" Glyph="&#xE7B8;"/>
                        <SwipeItems x:Key="right" Mode="Execute">
                            <SwipeItem BehaviorOnInvoked="Close" IconSource="{StaticResource ArchiveIcon}" Text="Archive"/>
                        </SwipeItems>
                    </Border.Resources>
                    <SwipeControl Name="Swipe" Width="500" Height="68" Margin="12" BorderBrush="{ThemeResource ButtonBackground}"
                                  BorderThickness="1" RightItems="{StaticResource right}">
                        <TextBlock Margin="12" HorizontalAlignment="Center" VerticalAlignment="Center" Text="Swipe Left"/>
                    </SwipeControl>
                </Border>
                """#,
            swift: """
                let root = try XamlReader.load(xaml) as! Border
                let swipe = try root.findName("Swipe") as! SwipeControl
                let text = swipe.content as! TextBlock
                let archive = swipe.rightItems.getAt(0)
                var isArchived = false
                archive?.invoked.addHandler { _, _ in
                    isArchived.toggle()
                    text.text = isArchived ? "Archived - Swipe Left" : "Swipe Left"
                }
                """,
            wire: { root in
                let swipe = try root.findName("Swipe") as! SwipeControl
                let text = swipe.content as! TextBlock
                let archive = swipe.rightItems.getAt(0)
                var isArchived = false
                archive?.invoked.addHandler { _, _ in
                    isArchived.toggle()
                    text.text = isArchived ? "Archived - Swipe Left" : "Swipe Left"
                }
            })
    }

    private static func listView() -> ControlExample {
        ControlExample(
            header: tr("Custom Swipe in a ListView"),
            xaml: #"""
                <Grid xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                      xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
                    <Grid.Resources>
                        <Style x:Key="NoPadding" TargetType="ListViewItem">
                            <Setter Property="Padding" Value="0"/>
                        </Style>
                    </Grid.Resources>
                    <ListView Name="List" Width="800" Height="300" MinWidth="200" Margin="12"
                              ItemContainerStyle="{StaticResource NoPadding}">
                        <ListView.Resources>
                            <FontIconSource x:Key="ReplyAllIcon" Glyph="&#xE8C2;"/>
                            <FontIconSource x:Key="ReadIcon" Glyph="&#xE8C3;"/>
                            <FontIconSource x:Key="DeleteIcon" Glyph="&#xE74D;"/>
                            <SwipeItems x:Key="left" Mode="Reveal">
                                <SwipeItem Background="#FF3e6fa7" Foreground="White" IconSource="{StaticResource ReplyAllIcon}" Text="Reply All"/>
                                <SwipeItem Background="#FFff9501" Foreground="White" IconSource="{StaticResource ReadIcon}" Text="Open"/>
                            </SwipeItems>
                            <SwipeItems x:Key="right" Mode="Execute">
                                <SwipeItem Background="Red" IconSource="{StaticResource DeleteIcon}" Text="Delete"/>
                            </SwipeItems>
                        </ListView.Resources>
                        <ListView.ItemTemplate>
                            <DataTemplate>
                                <SwipeControl Height="68" MinWidth="200" BorderBrush="{ThemeResource ButtonBackground}"
                                              BorderThickness="0,1,0,0" LeftItems="{StaticResource left}" RightItems="{StaticResource right}">
                                    <TextBlock Margin="12" HorizontalAlignment="Stretch" VerticalAlignment="Center" FontSize="24" Text="{Binding}"/>
                                </SwipeControl>
                            </DataTemplate>
                        </ListView.ItemTemplate>
                    </ListView>
                </Grid>
                """#,
            swift: #"""
                let root = try XamlReader.load(xaml) as! Grid
                let list = try root.findName("List") as! ListView
                var rows = ["Swipe Item 1", "Swipe Item 2", "Swipe Item 3", "Swipe Item 4"]
                let items = single_threaded_observable_vector(rows)!
                list.itemsSource = items
                let delete = (list.resources.lookup("right") as! SwipeItems).getAt(0)
                delete?.invoked.addHandler { _, args in
                    // The row's text is the data context, a boxed string
                    guard let text = (args?.swipeControl.dataContext as? IInspectable)?.boxedString,
                          let index = rows.firstIndex(of: text) else { return }
                    rows.remove(at: index)
                    try? items.RemoveAt(UInt32(index))
                }
                """#,
            wire: { root in
                let list = try root.findName("List") as! ListView
                var rows = ["Swipe Item 1", "Swipe Item 2", "Swipe Item 3", "Swipe Item 4"]
                let items = single_threaded_observable_vector(rows)!
                list.itemsSource = items
                let delete = (list.resources.lookup("right") as! SwipeItems).getAt(0)
                delete?.invoked.addHandler { _, args in
                    guard let text = (args?.swipeControl.dataContext as? IInspectable)?.boxedString,
                        let index = rows.firstIndex(of: text)
                    else { return }
                    rows.remove(at: index)
                    try? items.RemoveAt(UInt32(index))
                }
            })
    }

    /// 上游把图片写在 BitmapIconSource 的 UriSource 里；资源包不在 exe 目录下，ms-appx 寻址不到，改在代码里加载。
    private static func customIcons() -> ControlExample {
        ControlExample(
            header: tr("Custom icons"),
            xaml: #"""
                <Border xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
                    <Border.Resources>
                        <SwipeItems x:Key="left" Mode="Reveal">
                            <SwipeItem Background="{ThemeResource ButtonBackgroundThemeBrush}" Foreground="{ThemeResource AppBarItemForegroundThemeBrush}" Text="Coffee">
                                <SwipeItem.IconSource>
                                    <BitmapIconSource/>
                                </SwipeItem.IconSource>
                            </SwipeItem>
                        </SwipeItems>
                    </Border.Resources>
                    <SwipeControl Name="Swipe" Width="500" Height="68" Margin="12" BorderBrush="{ThemeResource ButtonBackground}"
                                  BorderThickness="1" LeftItems="{StaticResource left}">
                        <TextBlock Margin="12" HorizontalAlignment="Center" VerticalAlignment="Center" Text="Swipe Right"/>
                    </SwipeControl>
                </Border>
                """#,
            swift: #"""
                let root = try XamlReader.load(xaml) as! Border
                let swipe = try root.findName("Swipe") as! SwipeControl
                let icon = swipe.leftItems.getAt(0)?.iconSource as! BitmapIconSource
                // CoffeeCup.png ships in the app's resource bundle
                let path = App.context.resourceBundle.path(forResource: "CoffeeCup", ofType: "png")!
                icon.uriSource = Uri(URL(fileURLWithPath: path).absoluteString)
                """#,
            wire: { root in
                let swipe = try root.findName("Swipe") as! SwipeControl
                let icon = swipe.leftItems.getAt(0)?.iconSource as! BitmapIconSource
                let path = App.context.resourceBundle.path(forResource: "CoffeeCup", ofType: "png")!
                icon.uriSource = Uri(URL(fileURLWithPath: path).absoluteString)
            })
    }
}
