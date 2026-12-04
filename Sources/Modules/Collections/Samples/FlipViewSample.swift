import ControlsModule
import RsUI
import WinUI

/// FlipView 的示例，对应上游 Samples/FlipView/FlipViewPage.xaml。
/// FIXME: 上游“绑定数据”示例把 ItemTemplate 绑到条目上；FlipView 没有容器就绪事件可填模板，
/// 这里把 DataTemplate 放进资源、每项 loadContent 一个视图填好再加进 Items。
enum FlipViewSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            ControlExample(
                header: tr("A simple FlipView with items declared inline."),
                xaml: """
                    <FlipView
                        Height="270"
                        MaxWidth="400"
                        AutomationProperties.AutomationControlType="List"
                        AutomationProperties.LocalizedControlType="list">
                        <Image Name="Cliff" AutomationProperties.Name="Cliff"/>
                        <Image Name="Grapes" AutomationProperties.Name="Grapes"/>
                        <Image Name="Rainier" AutomationProperties.Name="Rainier"/>
                        <Image Name="Sunset" AutomationProperties.Name="Sunset"/>
                        <Image Name="Valley" AutomationProperties.Name="Valley"/>
                    </FlipView>
                    """,
                swift: """
                    let flipView = try XamlReader.load(xaml) as! FlipView
                    // The sample images ship in the app's resource bundle
                    for name in ["Cliff", "Grapes", "Rainier", "Sunset", "Valley"] {
                        flipView.image(name).source = sampleImage(name.lowercased())
                    }
                    """,
                wire: { root in
                    let flipView = root as! FlipView
                    for name in ["Cliff", "Grapes", "Rainier", "Sunset", "Valley"] {
                        flipView.image(name).source = sampleImage(name.lowercased())
                    }
                }),
            boundData(),
            ControlExample(
                header: tr("Vertical FlipView"),
                xaml: """
                    <FlipView
                        Height="270"
                        MaxWidth="400"
                        AutomationProperties.AutomationControlType="List"
                        AutomationProperties.LocalizedControlType="list">
                        <Image Name="Cliff" AutomationProperties.Name="Cliff"/>
                        <Image Name="Grapes" AutomationProperties.Name="Grapes"/>
                        <Image Name="Rainier" AutomationProperties.Name="Rainier"/>
                        <Image Name="Sunset" AutomationProperties.Name="Sunset"/>
                        <Image Name="Valley" AutomationProperties.Name="Valley"/>
                        <FlipView.ItemsPanel>
                            <ItemsPanelTemplate>
                                <VirtualizingStackPanel Orientation="Vertical"/>
                            </ItemsPanelTemplate>
                        </FlipView.ItemsPanel>
                    </FlipView>
                    """,
                swift: """
                    let flipView = try XamlReader.load(xaml) as! FlipView
                    for name in ["Cliff", "Grapes", "Rainier", "Sunset", "Valley"] {
                        flipView.image(name).source = sampleImage(name.lowercased())
                    }
                    """,
                wire: { root in
                    let flipView = root as! FlipView
                    for name in ["Cliff", "Grapes", "Rainier", "Sunset", "Valley"] {
                        flipView.image(name).source = sampleImage(name.lowercased())
                    }
                }),
        ]
    }

    /// 上游绑的是前三个分组里的全部条目（ControlInfoDataItem 的 Title 与 ImagePath）。
    private static func boundData() -> ControlExample {
        ControlExample(
            header: tr("A FlipView showing bound data with a data template."),
            xaml: """
                <FlipView
                    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
                    Height="180"
                    MaxWidth="400"
                    BorderBrush="Black"
                    BorderThickness="1"
                    AutomationProperties.AutomationControlType="List"
                    AutomationProperties.LocalizedControlType="list">
                    <FlipView.Resources>
                        <DataTemplate x:Key="ItemTemplate">
                            <Grid>
                                <Grid.RowDefinitions>
                                    <RowDefinition Height="*"/>
                                    <RowDefinition Height="Auto"/>
                                </Grid.RowDefinitions>
                                <Image
                                    Name="Image"
                                    Width="36"
                                    VerticalAlignment="Center"
                                    Stretch="Uniform"/>
                                <Border Grid.Row="1" Height="60" Background="#A5FFFFFF">
                                    <TextBlock
                                        Name="Title"
                                        Padding="12,12"
                                        HorizontalAlignment="Center"
                                        Foreground="Black"
                                        Style="{StaticResource TitleTextBlockStyle}"/>
                                </Border>
                            </Grid>
                        </DataTemplate>
                    </FlipView.Resources>
                </FlipView>
                """,
            swift: """
                let flipView = try XamlReader.load(xaml) as! FlipView
                let template = flipView.resources.lookup("ItemTemplate") as! DataTemplate
                // The first three control groups, as upstream's ItemsSource; titles and tile images
                let shown = [ControlGroup.fundamentals, .design, .accessibility].flatMap {
                    ControlRegistry.shared.items(in: $0)
                }
                for item in shown {
                    guard let view = try template.loadContent() as? FrameworkElement else { continue }
                    view.image("Image").source = sampleImage(item.image, type: "png")
                    view.textBlock("Title").text = item.localizedTitle
                    flipView.items.append(view)
                }
                """,
            wire: { root in
                let flipView = root as! FlipView
                let template = flipView.resources.lookup("ItemTemplate") as! DataTemplate
                let shown = [ControlGroup.fundamentals, .design, .accessibility].flatMap {
                    ControlRegistry.shared.items(in: $0)
                }
                for item in shown {
                    guard let view = try template.loadContent() as? FrameworkElement else { continue }
                    view.image("Image").source = sampleImage(item.image, type: "png")
                    view.textBlock("Title").text = item.localizedTitle
                    flipView.items.append(view)
                }
            })
    }
}
