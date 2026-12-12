import ControlsModule
import Foundation
import RsUI
import WinAppSDK
import WinUI

/// AcrylicBrush 的示例，对应上游 Samples/Acrylic/AcrylicPage.xaml。
/// 上游按窗口宽度用 AdaptiveTrigger 给三个示例的图定尺寸，宽窗口下是 400×252。这里第一个示例就是这个尺寸；另两个带选项栏的示例
/// 撑满演示区、至多 652 宽（上游宽窗口下的宽度），演示区更窄时图跟着变窄而不是被裁掉。
enum AcrylicSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            introduction(context),
            defaultInAppBrush(),
            customInAppBrush(),
            luminosityWithInAppAcrylic(),
        ]
    }

    private static func introduction(_ context: WindowContext) -> ControlExample {
        ControlExample(
            header: "",
            xaml: """
                <RichTextBlock>
                    <Paragraph>
                        Acrylic Brush might fall back to SolidColorbrush in certain scenarios.
                        If you can't see the Acrylic effect, please refer to
                        <Hyperlink NavigateUri="https://learn.microsoft.com/windows/apps/design/style/acrylic#usability-and-adaptability">Acrylic brush adaptability documentation</Hyperlink>.
                        Acrylic Brush uses in-app acrylic. See
                        <Hyperlink Name="SystemBackdropLink">SystemBackdrops (Mica/Acrylic)</Hyperlink> for background acrylic.
                    </Paragraph>
                </RichTextBlock>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! RichTextBlock
                // The second link opens the SystemBackdrops page, like upstream's Hyperlink.Click handler
                let systemBackdropLink = try root.findName("SystemBackdropLink") as! Hyperlink
                systemBackdropLink.click.addHandler { _, _ in
                    context.open(URL(string: "rs://controls/item/SystemBackdrops")!)
                }
                """,
            stretches: true,
            wire: { root in
                // 上游是 Hyperlink.Click 处理器导航到 SystemBackdrops 页
                let systemBackdropLink = try root.findName("SystemBackdropLink") as! Hyperlink
                systemBackdropLink.click.addHandler { _, _ in
                    context.open(URL(string: "rs://controls/item/SystemBackdrops")!)
                }
            })
    }

    private static func defaultInAppBrush() -> ControlExample {
        ControlExample(
            header: tr("Default in-app acrylic brush."),
            xaml: """
                <Grid Width="400" Height="252">
                    \(shapesXAML)
                    <Rectangle Margin="12" Fill="{ThemeResource AcrylicInAppFillColorDefaultBrush}"/>
                </Grid>
                """)
    }

    private static func customInAppBrush() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: customOptionsXAML)
        return ControlExample(
            header: tr("Custom acrylic in-app brush."),
            xaml: """
                <Grid xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                      xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
                      Name="ExampleGrid"
                      Height="252"
                      MinWidth="320"
                      MinHeight="252"
                      MaxWidth="652"
                      ColumnDefinitions="*,252">
                    <Grid.Resources>
                        <ResourceDictionary>
                            <ResourceDictionary.ThemeDictionaries>
                                <ResourceDictionary x:Key="Default">
                                    <AcrylicBrush x:Key="CustomAcrylicInAppBrush" FallbackColor="Green" TintColor="Black" TintOpacity="0.8"/>
                                </ResourceDictionary>
                            </ResourceDictionary.ThemeDictionaries>
                        </ResourceDictionary>
                    </Grid.Resources>
                    \(shapesXAML)
                    <Rectangle Name="CustomAcrylicShapeInApp" Margin="12" Fill="{ThemeResource CustomAcrylicInAppBrush}"/>
                </Grid>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! Grid
                let brush = (try root.findName("CustomAcrylicShapeInApp") as! Rectangle).fill as! AcrylicBrush

                // Options: Slider "tint opacity" (0 to 1), ComboBox "tint color" (Black, Red, Blue),
                // ComboBox "fallback color" (Green, Yellow)
                let opacitySlider: Slider = options.requireElement("OpacitySliderInApp")
                opacitySlider.valueChanged.addHandler { sender, _ in brush.tintOpacity = (sender as! Slider).value }

                let tintColors = [Colors.black, Colors.red, Colors.blue]
                let colorSelector: ComboBox = options.requireElement("ColorSelectorInApp")
                colorSelector.selectionChanged.addHandler { sender, _ in
                    brush.tintColor = tintColors[Int((sender as! ComboBox).selectedIndex)]
                }

                let fallbackColors = [Colors.green, Colors.yellow]
                let fallbackColorSelector: ComboBox = options.requireElement("FallbackColorSelectorInApp")
                fallbackColorSelector.selectionChanged.addHandler { sender, _ in
                    brush.fallbackColor = fallbackColors[Int((sender as! ComboBox).selectedIndex)]
                }
                """,
            options: options,
            stretches: true,
            wire: { root in
                let brush = (try root.findName("CustomAcrylicShapeInApp") as! Rectangle).fill as! AcrylicBrush
                let opacitySlider: Slider = options.requireElement("OpacitySliderInApp")
                opacitySlider.valueChanged.addHandler { sender, _ in brush.tintOpacity = (sender as! Slider).value }
                let tintColors = [Colors.black, Colors.red, Colors.blue]
                let colorSelector: ComboBox = options.requireElement("ColorSelectorInApp")
                colorSelector.selectionChanged.addHandler { sender, _ in
                    brush.tintColor = tintColors[Int((sender as! ComboBox).selectedIndex)]
                }
                let fallbackColors = [Colors.green, Colors.yellow]
                let fallbackColorSelector: ComboBox = options.requireElement("FallbackColorSelectorInApp")
                fallbackColorSelector.selectionChanged.addHandler { sender, _ in
                    brush.fallbackColor = fallbackColors[Int((sender as! ComboBox).selectedIndex)]
                }
            })
    }

    private static func luminosityWithInAppAcrylic() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: luminosityOptionsXAML)
        return ControlExample(
            header: tr("Luminosity with in-app Acrylic."),
            xaml: """
                <Grid xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                      xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
                      Name="ExampleGrid"
                      Height="252"
                      MinWidth="320"
                      MinHeight="252"
                      MaxWidth="652"
                      ColumnDefinitions="*,252">
                    <Grid.Resources>
                        <ResourceDictionary>
                            <ResourceDictionary.ThemeDictionaries>
                                <ResourceDictionary x:Key="Default">
                                    <AcrylicBrush x:Key="CustomAcrylicInAppLuminosity" FallbackColor="SkyBlue" TintColor="SkyBlue"
                                                   TintOpacity="0.8" TintLuminosityOpacity="0.8"/>
                                </ResourceDictionary>
                            </ResourceDictionary.ThemeDictionaries>
                        </ResourceDictionary>
                    </Grid.Resources>
                    \(shapesXAML)
                    <Rectangle Name="CustomAcrylicShapeLumin" Margin="12" Fill="{ThemeResource CustomAcrylicInAppLuminosity}"/>
                </Grid>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! Grid
                let brush = (try root.findName("CustomAcrylicShapeLumin") as! Rectangle).fill as! AcrylicBrush

                // Options: Slider "tint opacity" (0 to 1), Slider "tint luminosity" (0 to 1)
                let opacitySlider: Slider = options.requireElement("OpacitySliderLumin")
                opacitySlider.valueChanged.addHandler { sender, _ in brush.tintOpacity = (sender as! Slider).value }

                let luminositySlider: Slider = options.requireElement("LuminositySlider")
                luminositySlider.valueChanged.addHandler { sender, _ in
                    brush.tintLuminosityOpacity = (sender as! Slider).value
                }
                """,
            options: options,
            stretches: true,
            wire: { root in
                let brush = (try root.findName("CustomAcrylicShapeLumin") as! Rectangle).fill as! AcrylicBrush
                let opacitySlider: Slider = options.requireElement("OpacitySliderLumin")
                opacitySlider.valueChanged.addHandler { sender, _ in brush.tintOpacity = (sender as! Slider).value }
                let luminositySlider: Slider = options.requireElement("LuminositySlider")
                luminositySlider.valueChanged.addHandler { sender, _ in
                    brush.tintLuminosityOpacity = (sender as! Slider).value
                }
            })
    }

    // 三个示例共用的一组形状：亚克力矩形盖在它们上面。各行相对于它在示例 XAML 里的缩进（4 格）。
    private static let shapesXAML = [
        "<Grid>",
        "        <Rectangle Width=\"100\" Height=\"200\" HorizontalAlignment=\"Left\" VerticalAlignment=\"Top\" Fill=\"Aqua\"/>",
        "        <Ellipse Width=\"152\" Height=\"152\" HorizontalAlignment=\"Center\" VerticalAlignment=\"Center\" Fill=\"Magenta\"/>",
        "        <Rectangle Width=\"80\" Height=\"100\" HorizontalAlignment=\"Right\" VerticalAlignment=\"Bottom\" Fill=\"Yellow\"/>",
        "    </Grid>",
    ].joined(separator: "\n")

    // 选项栏不进源码显示，经 requireXaml 加载。上游用 DataTemplate 画色块，这里直接写在 ComboBoxItem 里。
    private static let customOptionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
            <TextBlock Margin="0,0,0,12" Text="Tint Opacity :"/>
            <Slider Name="OpacitySliderInApp" Width="200" HorizontalAlignment="Left" AutomationProperties.Name="tint opacity"
                    IsFocusEngagementEnabled="False" Maximum="1" Minimum="0" SmallChange="0.001" StepFrequency="0.001" Value="0.8"/>
            <TextBlock Margin="0,12" Text="Tint Color :"/>
            <ComboBox Name="ColorSelectorInApp" AutomationProperties.Name="tint color" SelectedIndex="0">
                <ComboBoxItem>
                    <StackPanel Orientation="Horizontal" Spacing="8">
                        <Rectangle Width="20" Height="20" Fill="Black"/>
                        <TextBlock Text="Black"/>
                    </StackPanel>
                </ComboBoxItem>
                <ComboBoxItem>
                    <StackPanel Orientation="Horizontal" Spacing="8">
                        <Rectangle Width="20" Height="20" Fill="Red"/>
                        <TextBlock Text="Red"/>
                    </StackPanel>
                </ComboBoxItem>
                <ComboBoxItem>
                    <StackPanel Orientation="Horizontal" Spacing="8">
                        <Rectangle Width="20" Height="20" Fill="Blue"/>
                        <TextBlock Text="Blue"/>
                    </StackPanel>
                </ComboBoxItem>
            </ComboBox>
            <TextBlock Margin="0,12,0,12" Text="Fallback Color :"/>
            <ComboBox Name="FallbackColorSelectorInApp" AutomationProperties.Name="fallback color" SelectedIndex="0">
                <ComboBoxItem>
                    <StackPanel Orientation="Horizontal" Spacing="8">
                        <Rectangle Width="20" Height="20" Fill="Green"/>
                        <TextBlock Text="Green"/>
                    </StackPanel>
                </ComboBoxItem>
                <ComboBoxItem>
                    <StackPanel Orientation="Horizontal" Spacing="8">
                        <Rectangle Width="20" Height="20" Fill="Yellow"/>
                        <TextBlock Text="Yellow"/>
                    </StackPanel>
                </ComboBoxItem>
            </ComboBox>
        </StackPanel>
        """

    private static let luminosityOptionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
            <TextBlock Margin="0,0,0,12" Text="Tint Opacity :"/>
            <Slider Name="OpacitySliderLumin" Width="200" HorizontalAlignment="Left" AutomationProperties.Name="tint opacity"
                    IsFocusEngagementEnabled="False" Maximum="1" Minimum="0" SmallChange="0.001" StepFrequency="0.001" Value="0.8"/>
            <TextBlock Margin="0,0,0,12" Text="Tint Luminosity Opacity :"/>
            <Slider Name="LuminositySlider" Width="200" HorizontalAlignment="Left" AutomationProperties.Name="tint luminosity"
                    IsFocusEngagementEnabled="False" Maximum="1" Minimum="0" SmallChange="0.001" StepFrequency="0.001" Value="0.8"/>
        </StackPanel>
        """
}
