import ControlsModule
import CppWinRT
import RsUI
import UWP
import WinAppSDK
import WinUI

/// SelectorBar 的示例，对应上游 Samples/SelectorBar/SelectorBarPage.xaml。
/// 上游第三个示例的模板把色块背景绑到画刷本身（ItemTemplate 里的 {x:Bind}），这里在元素就绪时由代码填。
enum SelectorBarSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            basic(),
            slideTransitions(),
            collections(),
        ]
    }

    private static func basic() -> ControlExample {
        ControlExample(
            header: tr("A Basic SelectorBar"),
            xaml: """
                <SelectorBar Name="SelectorBar1">
                    <SelectorBarItem Name="SelectorBarItemRecent" Text="Recent" Icon="Clock"/>
                    <SelectorBarItem Name="SelectorBarItemShared" Text="Shared" Icon="Share"/>
                    <SelectorBarItem Name="SelectorBarItemFavorites" Text="Favorites" Icon="Favorite"/>
                </SelectorBar>
                """)
    }

    private static func slideTransitions() -> ControlExample {
        ControlExample(
            header: tr("SelectorBar with Frame Slide Transitions"),
            xaml: """
                <StackPanel>
                    <SelectorBar Name="SelectorBar2">
                        <SelectorBarItem Name="SelectorBarItemPage1" Text="Page1" IsSelected="True"/>
                        <SelectorBarItem Name="SelectorBarItemPage2" Text="Page2"/>
                        <SelectorBarItem Name="SelectorBarItemPage3" Text="Page3"/>
                        <SelectorBarItem Name="SelectorBarItemPage4" Text="Page4"/>
                        <SelectorBarItem Name="SelectorBarItemPage5" Text="Page5"/>
                    </SelectorBar>
                    <Frame Name="ContentFrame" IsNavigationStackEnabled="False"/>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let selectorBar = try root.findName("SelectorBar2") as! SelectorBar
                let contentFrame = try root.findName("ContentFrame") as! Frame
                var previousSelectedIndex = 0

                // Every navigation activates the built-in Page; the parameter is the sample page's number (see the Page transition sample)
                contentFrame.navigated.addHandler { _, args in
                    (args.content as! Page).content = samplePage(boxedInt32(args.parameter) ?? 1)
                }
                selectorBar.selectionChanged.addHandler { sender, _ in
                    let bar = sender!
                    let currentSelectedIndex = selectedIndex(of: bar)
                    // A page slides in from the side it lies on relative to the previous page
                    let slide = SlideNavigationTransitionInfo()
                    slide.effect = currentSelectedIndex - previousSelectedIndex > 0 ? .fromRight : .fromLeft
                    _ = try? contentFrame.navigate(samplePageType, Int32(currentSelectedIndex + 1), slide)
                    previousSelectedIndex = currentSelectedIndex
                }
                """,
            wire: { root in
                let selectorBar: SelectorBar = try root.findName("SelectorBar2") as! SelectorBar
                let contentFrame: Frame = try root.findName("ContentFrame") as! Frame
                var previousSelectedIndex = 0
                contentFrame.navigated.addHandler { _, args in
                    (args?.content as? WinUI.Page)?.content = samplePage(boxedInt32(args?.parameter) ?? 1)
                }
                selectorBar.selectionChanged.addHandler { sender, _ in
                    guard let bar = sender else { return }
                    let currentSelectedIndex = selectedIndex(of: bar)
                    let slide = SlideNavigationTransitionInfo()
                    slide.effect = currentSelectedIndex - previousSelectedIndex > 0 ? .fromRight : .fromLeft
                    _ = try? contentFrame.navigate(samplePageType, Int32(currentSelectedIndex + 1), slide)
                    previousSelectedIndex = currentSelectedIndex
                }
            })
    }

    /// 上游的三个 ObservableCollection<SolidColorBrush>：同一种颜色重复若干次。
    private static func colorCollection(_ color: Color, _ count: Int) -> IVectorAny {
        let collection = single_threaded_observable_vector([])!
        let brush = SolidColorBrush(color)
        for _ in 0..<count { try? collection.Append(brush) }
        return collection
    }

    private static func collections() -> ControlExample {
        ControlExample(
            header: tr("SelectorBar Displaying Different Collections Using ItemsView"),
            xaml: """
                <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                            xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
                    <StackPanel.Resources>
                        <DataTemplate x:Key="ColorsTemplate">
                            <ItemContainer Width="112" Height="82" Margin="4"/>
                        </DataTemplate>
                    </StackPanel.Resources>
                    <SelectorBar Name="SelectorBar3">
                        <SelectorBarItem Name="SelectorBarItemPink" Text="Pink" IsSelected="True"/>
                        <SelectorBarItem Name="SelectorBarItemPlum" Text="Plum"/>
                        <SelectorBarItem Name="SelectorBarItemPowderBlue" Text="PowderBlue"/>
                    </SelectorBar>
                    <ItemsView Name="ItemsView3" ItemTemplate="{StaticResource ColorsTemplate}">
                        <ItemsView.Layout>
                            <StackLayout Orientation="Horizontal"/>
                        </ItemsView.Layout>
                    </ItemsView>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let selectorBar = try root.findName("SelectorBar3") as! SelectorBar
                let itemsView = try root.findName("ItemsView3") as! ItemsView

                let colorCollection = { (color: Color, count: Int) in
                    let collection = single_threaded_observable_vector([])!
                    let brush = SolidColorBrush(color)
                    for _ in 0..<count { try? collection.Append(brush) }
                    return collection
                }
                let pinkColors = colorCollection(Colors.pink, 5)
                let plumColors = colorCollection(Colors.plum, 7)
                let powderBlueColors = colorCollection(Colors.powderBlue, 4)

                // The template's ItemContainer takes the brush itself as its background
                _ = try? itemsView.applyTemplate()
                let repeater = itemsView.scrollView!.content as! ItemsRepeater
                repeater.prepareElements { item, element in
                    (element as? ItemContainer)?.background = item as? SolidColorBrush
                }

                selectorBar.selectionChanged.addHandler { sender, _ in
                    let colors = [pinkColors, plumColors, powderBlueColors]
                    itemsView.itemsSource = colors[selectedIndex(of: sender!)]
                }
                """,
            wire: { root in
                let selectorBar: SelectorBar = try root.findName("SelectorBar3") as! SelectorBar
                let itemsView: WinUI.ItemsView = try root.findName("ItemsView3") as! WinUI.ItemsView
                let pinkColors = colorCollection(Colors.pink, 5)
                let plumColors = colorCollection(Colors.plum, 7)
                let powderBlueColors = colorCollection(Colors.powderBlue, 4)

                _ = try? itemsView.applyTemplate()
                let repeater = itemsView.scrollView?.content as? ItemsRepeater
                repeater?.prepareElements { item, element in
                    (element as? ItemContainer)?.background = item as? SolidColorBrush
                }
                selectorBar.selectionChanged.addHandler { sender, _ in
                    guard let sender else { return }
                    itemsView.itemsSource = [pinkColors, plumColors, powderBlueColors][selectedIndex(of: sender)]
                }
            })
    }

    /// 选中项在 Items 里的下标（SelectorBar 没有 SelectedIndex）。
    private static func selectedIndex(of bar: SelectorBar) -> Int {
        var index: UInt32 = 0
        _ = bar.items.indexOf(bar.selectedItem, &index)
        return Int(index)
    }
}
