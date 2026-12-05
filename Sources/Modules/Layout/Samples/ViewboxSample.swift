import ControlsModule
import Foundation
import RsUI
import WinUI
import WindowsFoundation

/// Viewbox 的示例，对应上游 Samples/Viewbox/ViewboxPage.xaml。上游用 x:Bind 把宽高绑到滑块上、从单选项的 Tag 解析出
/// Stretch 和 StretchDirection，这里在代码里接、按下标取。图片同上游的 Slices.png：资源包不在 exe 目录下，
/// ms-appx 寻址不到，在代码里加载。
enum ViewboxSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            content()
        ]
    }

    private static func content() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: optionsXAML)
        return ControlExample(
            header: tr("Content inside of a Viewbox."),
            xaml: """
                <Viewbox
                    Width="200"
                    Height="200"
                    VerticalAlignment="Top"
                    StretchDirection="Both">
                    <Border BorderBrush="Gray" BorderThickness="15">
                        <StackPanel Background="DarkGray">
                            <StackPanel Orientation="Horizontal">
                                <Rectangle Width="40" Height="10" Fill="Blue"/>
                                <Rectangle Width="40" Height="10" Fill="Green"/>
                                <Rectangle Width="40" Height="10" Fill="Red"/>
                                <Rectangle Width="40" Height="10" Fill="Yellow"/>
                            </StackPanel>
                            <Image Name="Slices"/>
                            <TextBlock HorizontalAlignment="Center" Text="This is text."/>
                        </StackPanel>
                    </Border>
                </Viewbox>
                """,
            swift: #"""
                let viewbox = try XamlReader.load(xaml) as! Viewbox
                // Slices.png ships in the app's resource bundle
                let source = BitmapImage()
                source.uriSource = Uri(URL(fileURLWithPath: App.context.resourceBundle.path(forResource: "Slices", ofType: "png")!).absoluteString)
                (try viewbox.findName("Slices") as! Image).source = source

                let size = Slider()
                size.header = "Width/Height"
                size.minimum = 20
                size.maximum = 300
                size.value = 200
                size.valueChanged.addHandler { sender, _ in
                    viewbox.width = (sender as! Slider).value
                    viewbox.height = (sender as! Slider).value
                }

                // None, Fill, Uniform, UniformToFill
                let stretch = RadioButtons()
                stretch.header = "Stretch"
                stretch.selectedIndex = 2
                let stretches = [Stretch.none, .fill, .uniform, .uniformToFill]
                stretch.selectionChanged.addHandler { sender, _ in
                    viewbox.stretch = stretches[Int((sender as! RadioButtons).selectedIndex)]
                }

                // UpOnly, DownOnly, Both
                let stretchDirection = RadioButtons()
                stretchDirection.header = "StretchDirection"
                stretchDirection.selectedIndex = 2
                let directions = [StretchDirection.upOnly, .downOnly, .both]
                stretchDirection.selectionChanged.addHandler { sender, _ in
                    viewbox.stretchDirection = directions[Int((sender as! RadioButtons).selectedIndex)]
                }
                """#,
            options: options,
            wire: { root in
                let viewbox = root as! Viewbox
                let image = try root.findName("Slices") as! Image
                let source = BitmapImage()
                source.uriSource = Uri(URL(fileURLWithPath: App.context.resourceBundle.path(forResource: "Slices", ofType: "png")!).absoluteString)
                image.source = source
                let size: Slider = options.requireElement("Size")
                let stretch: RadioButtons = options.requireElement("Stretch")
                let stretchDirection: RadioButtons = options.requireElement("StretchDirection")
                let stretches = [Stretch.none, .fill, .uniform, .uniformToFill]
                let directions = [StretchDirection.upOnly, .downOnly, .both]
                size.valueChanged.addHandler { sender, _ in
                    let value = (sender as! Slider).value
                    viewbox.width = value
                    viewbox.height = value
                }
                stretch.selectionChanged.addHandler { sender, _ in
                    let index = Int((sender as! RadioButtons).selectedIndex)
                    // A click raises SelectionChanged once with -1 before the new selection
                    guard stretches.indices.contains(index) else { return }
                    viewbox.stretch = stretches[index]
                }
                stretchDirection.selectionChanged.addHandler { sender, _ in
                    let index = Int((sender as! RadioButtons).selectedIndex)
                    // A click raises SelectionChanged once with -1 before the new selection
                    guard directions.indices.contains(index) else { return }
                    viewbox.stretchDirection = directions[index]
                }
            })
    }

    // 选项栏不进源码显示，经 requireXaml 加载。
    private static let optionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Width="200">
            <Slider Name="Size" Header="Width/Height" Maximum="300" Minimum="20" Value="200"/>
            <RadioButtons Name="Stretch" Header="Stretch" SelectedIndex="2">
                <RadioButton Content="None"/>
                <RadioButton Content="Fill"/>
                <RadioButton Content="Uniform"/>
                <RadioButton Content="UniformToFill"/>
            </RadioButtons>
            <RadioButtons Name="StretchDirection" Header="StretchDirection" SelectedIndex="2">
                <RadioButton Content="UpOnly"/>
                <RadioButton Content="DownOnly"/>
                <RadioButton Content="Both"/>
            </RadioButtons>
        </StackPanel>
        """
}
