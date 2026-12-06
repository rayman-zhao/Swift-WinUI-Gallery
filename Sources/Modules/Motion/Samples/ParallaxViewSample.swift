import ControlsModule
import CppWinRT
import RsUI
import WinUI
import WindowsFoundation

/// ParallaxView 的示例，对应上游 Samples/ParallaxView/ParallaxViewPage.xaml。上游把两个示例的 ControlExample 定为 750 高，
/// 列表在这个高度里滚动；这里的示例卡片没有高度属性，高度写在示例的根元素上。
enum ParallaxViewSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            listView(),
            scrollView(),
        ]
    }

    private static func listView() -> ControlExample {
        ControlExample(
            header: tr("Parallax on a ListView"),
            xaml: """
                <Grid Height="700">
                    <ParallaxView
                        Name="Parallax"
                        HorizontalAlignment="Left"
                        VerticalAlignment="Top"
                        VerticalShift="500">
                        <Image Name="Background"/>
                    </ParallaxView>
                    <ListView
                        Name="List"
                        HorizontalAlignment="Stretch"
                        VerticalAlignment="Top"
                        AutomationProperties.Name="all samples"
                        Background="#80000000"
                        HighContrastAdjustment="Auto">
                        <ListView.ItemTemplate>
                            <DataTemplate>
                                <TextBlock Name="Title" Foreground="{ThemeResource SystemControlForegroundAltHighBrush}"/>
                            </DataTemplate>
                        </ListView.ItemTemplate>
                        <ListView.Header>
                            <TextBlock
                                MaxWidth="280"
                                HorizontalAlignment="Center"
                                VerticalAlignment="Center"
                                FontSize="28"
                                Foreground="White"
                                Text="Scroll the list to see parallaxing of image"
                                TextWrapping="WrapWholeWords"/>
                        </ListView.Header>
                    </ListView>
                </Grid>
                """,
            swift: #"""
                let root = try XamlReader.load(xaml) as! Grid
                let parallaxView = try root.findName("Parallax") as! ParallaxView
                let listView = try root.findName("List") as! ListView

                (try root.findName("Background") as! Image).source = sampleImage("cliff")
                // The list is the scrolling source: Source="{Binding ElementName=listView}" in the upstream XAML
                parallaxView.source = listView

                // Every control of the gallery, by title
                let items = ControlRegistry.shared.allItems.map(\.localizedTitle).sorted()
                listView.itemsSource = single_threaded_vector_inspectable(items)
                listView.prepareContainers { item, root in
                    root.textBlock("Title").text = boxedString(item) ?? ""
                }
                """#,
            wire: { root in
                let parallaxView: ParallaxView = root.requireElement("Parallax")
                let listView: ListView = root.requireElement("List")
                (root.requireElement("Background") as Image).source = sampleImage("cliff")
                // 上游用 ElementName 绑定连到列表，XamlReader 里没有绑定，代码里赋值。
                parallaxView.source = listView
                let titles = ControlRegistry.shared.allItems.map(\.localizedTitle).sorted()
                listView.itemsSource = single_threaded_vector_inspectable(titles)
                listView.prepareContainers { item, root in
                    root.textBlock("Title").text = boxedString(item) ?? ""
                }
            })
    }

    private static func scrollView() -> ControlExample {
        ControlExample(
            header: tr("Parallax with a ScrollView"),
            xaml: """
                <Grid Height="700">
                    <ParallaxView
                        Name="Parallax"
                        HorizontalAlignment="Left"
                        VerticalAlignment="Top"
                        VerticalShift="500">
                        <Image Name="Background"/>
                    </ParallaxView>
                    <TextBlock
                        MaxWidth="280"
                        HorizontalAlignment="Center"
                        VerticalAlignment="Top"
                        FontSize="28"
                        Foreground="White"
                        Text="Scroll the rectangles to see parallaxing of image"
                        TextWrapping="WrapWholeWords"/>
                    <ScrollView
                        Name="Scroll"
                        Width="150"
                        HorizontalAlignment="Left">
                        <StackPanel>
                            <Rectangle Height="150" Fill="AliceBlue"/>
                            <Rectangle Height="150" Fill="AntiqueWhite"/>
                            <Rectangle Height="150" Fill="Aqua"/>
                            <Rectangle Height="150" Fill="Aquamarine"/>
                            <Rectangle Height="150" Fill="Azure"/>
                            <Rectangle Height="150" Fill="Beige"/>
                            <Rectangle Height="150" Fill="Bisque"/>
                            <Rectangle Height="150" Fill="BlanchedAlmond"/>
                            <Rectangle Height="150" Fill="BlueViolet"/>
                            <Rectangle Height="150" Fill="Brown"/>
                            <Rectangle Height="150" Fill="BurlyWood"/>
                            <Rectangle Height="150" Fill="CadetBlue"/>
                            <Rectangle Height="150" Fill="Chartreuse"/>
                            <Rectangle Height="150" Fill="Chocolate"/>
                            <Rectangle Height="150" Fill="Coral"/>
                            <Rectangle Height="150" Fill="CornflowerBlue"/>
                            <Rectangle Height="150" Fill="Cornsilk"/>
                            <Rectangle Height="150" Fill="Crimson"/>
                            <Rectangle Height="150" Fill="Cyan"/>
                        </StackPanel>
                    </ScrollView>
                </Grid>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! Grid
                let parallaxView = try root.findName("Parallax") as! ParallaxView
                let scrollView = try root.findName("Scroll") as! ScrollView

                (try root.findName("Background") as! Image).source = sampleImage("cliff")
                parallaxView.source = scrollView
                """,
            wire: { root in
                let parallaxView: ParallaxView = root.requireElement("Parallax")
                let scrollView: ScrollView = root.requireElement("Scroll")
                (root.requireElement("Background") as Image).source = sampleImage("cliff")
                parallaxView.source = scrollView
            })
    }
}
