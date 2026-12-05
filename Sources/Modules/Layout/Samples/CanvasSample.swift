import ControlsModule
import RsUI
import WinUI

/// Canvas 的示例，对应上游 Samples/Canvas/CanvasPage.xaml。上游用 x:Bind 把三个滑块的值接到红方块的附加属性上，这里在代码里接。
enum CanvasSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            control()
        ]
    }

    private static func control() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: optionsXAML)
        return ControlExample(
            header: tr("A Canvas control."),
            xaml: """
                <Canvas
                    Width="140"
                    Height="140"
                    VerticalAlignment="Top"
                    Background="Gray">
                    <Canvas.Resources>
                        <Style TargetType="Rectangle">
                            <Setter Property="Height" Value="40"/>
                            <Setter Property="Width" Value="40"/>
                        </Style>
                    </Canvas.Resources>
                    <Rectangle Name="Red" Fill="Red"/>
                    <Rectangle Canvas.Left="20" Canvas.Top="20" Canvas.ZIndex="1" Fill="Blue"/>
                    <Rectangle Canvas.Left="40" Canvas.Top="40" Canvas.ZIndex="2" Fill="Green"/>
                    <Rectangle Canvas.Left="60" Canvas.Top="60" Canvas.ZIndex="3" Fill="Yellow"/>
                </Canvas>
                """,
            swift: #"""
                let canvas = try XamlReader.load(xaml) as! Canvas
                let red = try canvas.findName("Red") as! Rectangle

                let top = Slider()
                top.header = "Canvas.Top"
                top.maximum = 100
                top.stepFrequency = 1
                top.valueChanged.addHandler { sender, _ in
                    try? Canvas.setTop(red, (sender as! Slider).value)
                }

                let left = Slider()
                left.header = "Canvas.Left"
                left.maximum = 100
                left.stepFrequency = 1
                left.valueChanged.addHandler { sender, _ in
                    try? Canvas.setLeft(red, (sender as! Slider).value)
                }

                let zIndex = Slider()
                zIndex.header = "Canvas.ZIndex"
                zIndex.maximum = 4
                zIndex.stepFrequency = 1
                // A screen reader announces only the number, so the name says which property and range it belongs to
                let nameZIndex = { (slider: Slider) in
                    try? AutomationProperties.setName(
                        slider,
                        "Canvas.ZIndex value \(Int32(slider.value)) of range \(Int32(slider.minimum)) to \(Int32(slider.maximum))")
                }
                nameZIndex(zIndex)
                zIndex.valueChanged.addHandler { sender, _ in
                    let slider = sender as! Slider
                    try? Canvas.setZIndex(red, Int32(slider.value))
                    nameZIndex(slider)
                }
                """#,
            options: options,
            wire: { root in
                let red = try root.findName("Red") as! Rectangle
                let top: Slider = options.requireElement("Top")
                let left: Slider = options.requireElement("Left")
                let zIndex: Slider = options.requireElement("ZIndex")
                top.valueChanged.addHandler { sender, _ in
                    try? Canvas.setTop(red, (sender as! Slider).value)
                }
                left.valueChanged.addHandler { sender, _ in
                    try? Canvas.setLeft(red, (sender as! Slider).value)
                }
                let nameZIndex = { (slider: Slider) in
                    try? AutomationProperties.setName(
                        slider,
                        "Canvas.ZIndex value \(Int32(slider.value)) of range \(Int32(slider.minimum)) to \(Int32(slider.maximum))")
                }
                nameZIndex(zIndex)
                zIndex.valueChanged.addHandler { sender, _ in
                    let slider = sender as! Slider
                    try? Canvas.setZIndex(red, Int32(slider.value))
                    nameZIndex(slider)
                }
            })
    }

    // 选项栏不进源码显示，经 requireXaml 加载。竖向滑块 IsDirectionReversed：越往上值越小。
    private static let optionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Orientation="Horizontal">
            <Slider Name="Top" Height="110" VerticalAlignment="Top" IsDirectionReversed="True" Maximum="100" Minimum="0"
                    Orientation="Vertical" StepFrequency="1">
                <Slider.Header>
                    <TextBlock Margin="0,0,0,10" Text="Canvas.Top"/>
                </Slider.Header>
            </Slider>
            <StackPanel Margin="16,0,0,0">
                <Slider Name="Left" Width="100" Header="Canvas.Left" Maximum="100" Minimum="0" StepFrequency="1"/>
                <Slider Name="ZIndex" Width="100" Header="Canvas.ZIndex" Maximum="4" Minimum="0" StepFrequency="1"/>
            </StackPanel>
        </StackPanel>
        """
}
