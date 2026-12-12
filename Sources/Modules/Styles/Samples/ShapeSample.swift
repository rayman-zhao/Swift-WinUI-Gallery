import ControlsModule
import RsUI
import WinUI

/// Shape 的示例，对应上游 Samples/Shape/ShapePage.xaml。上游用 x:Bind 把滑块的值接到形状的属性上，这里在代码里接。
/// 滑块都停在各自的最小值上，形状的 XAML 也从这些值起步。
enum ShapeSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            ellipse(),
            rectangle(),
            polygon(),
        ]
    }

    private static func ellipse() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: ellipseOptionsXAML)
        return ControlExample(
            header: tr("Ellipse"),
            xaml: """
                <Ellipse
                    Name="Shape"
                    Width="100"
                    Height="100"
                    Fill="SteelBlue"
                    Stroke="Black"
                    StrokeThickness="2"/>
                """,
            swift: """
                let shape = try XamlReader.load(xaml) as! Ellipse

                let height = Slider()
                height.header = "Height"
                height.minimum = 100
                height.maximum = 150
                height.smallChange = 1
                height.stepFrequency = 0.5
                height.valueChanged.addHandler { sender, _ in shape.height = (sender as! Slider).value }

                let width = Slider()
                width.header = "Width"
                width.minimum = 100
                width.maximum = 150
                width.smallChange = 1
                width.stepFrequency = 0.5
                width.valueChanged.addHandler { sender, _ in shape.width = (sender as! Slider).value }

                let strokeThickness = Slider()
                strokeThickness.header = "Stroke Thickness"
                strokeThickness.minimum = 2
                strokeThickness.maximum = 10
                strokeThickness.smallChange = 1
                strokeThickness.stepFrequency = 0.5
                strokeThickness.valueChanged.addHandler { sender, _ in shape.strokeThickness = (sender as! Slider).value }
                """,
            options: options,
            wire: { root in
                let shape = root as! Ellipse
                let height: Slider = options.requireElement("Height")
                let width: Slider = options.requireElement("Width")
                let strokeThickness: Slider = options.requireElement("StrokeThickness")
                height.valueChanged.addHandler { sender, _ in shape.height = (sender as! Slider).value }
                width.valueChanged.addHandler { sender, _ in shape.width = (sender as! Slider).value }
                strokeThickness.valueChanged.addHandler { sender, _ in
                    shape.strokeThickness = (sender as! Slider).value
                }
            })
    }

    private static func rectangle() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: rectangleOptionsXAML)
        return ControlExample(
            header: tr("Rectangle"),
            xaml: """
                <Rectangle
                    Name="Shape"
                    Width="100"
                    Height="100"
                    RadiusX="0"
                    RadiusY="0"
                    Fill="SteelBlue"
                    Stroke="Black"
                    StrokeThickness="2"/>
                """,
            swift: """
                let shape = try XamlReader.load(xaml) as! Rectangle

                let height = Slider()
                height.header = "Height"
                height.minimum = 100
                height.maximum = 150
                height.smallChange = 1
                height.stepFrequency = 0.5
                height.valueChanged.addHandler { sender, _ in shape.height = (sender as! Slider).value }

                let width = Slider()
                width.header = "Width"
                width.minimum = 100
                width.maximum = 150
                width.smallChange = 1
                width.stepFrequency = 0.5
                width.valueChanged.addHandler { sender, _ in shape.width = (sender as! Slider).value }

                let strokeThickness = Slider()
                strokeThickness.header = "Stroke Thickness"
                strokeThickness.minimum = 2
                strokeThickness.maximum = 10
                strokeThickness.smallChange = 1
                strokeThickness.stepFrequency = 0.5
                strokeThickness.valueChanged.addHandler { sender, _ in shape.strokeThickness = (sender as! Slider).value }

                let radiusY = Slider()
                radiusY.header = "Radius Y"
                radiusY.maximum = 100
                radiusY.smallChange = 1
                radiusY.stepFrequency = 0.5
                radiusY.valueChanged.addHandler { sender, _ in shape.radiusY = (sender as! Slider).value }

                let radiusX = Slider()
                radiusX.header = "Radius X"
                radiusX.maximum = 100
                radiusX.smallChange = 1
                radiusX.stepFrequency = 0.5
                radiusX.valueChanged.addHandler { sender, _ in shape.radiusX = (sender as! Slider).value }
                """,
            options: options,
            wire: { root in
                let shape = root as! Rectangle
                let height: Slider = options.requireElement("Height")
                let width: Slider = options.requireElement("Width")
                let strokeThickness: Slider = options.requireElement("StrokeThickness")
                let radiusY: Slider = options.requireElement("RadiusY")
                let radiusX: Slider = options.requireElement("RadiusX")
                height.valueChanged.addHandler { sender, _ in shape.height = (sender as! Slider).value }
                width.valueChanged.addHandler { sender, _ in shape.width = (sender as! Slider).value }
                strokeThickness.valueChanged.addHandler { sender, _ in
                    shape.strokeThickness = (sender as! Slider).value
                }
                radiusY.valueChanged.addHandler { sender, _ in shape.radiusY = (sender as! Slider).value }
                radiusX.valueChanged.addHandler { sender, _ in shape.radiusX = (sender as! Slider).value }
            })
    }

    private static func polygon() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: polygonOptionsXAML)
        return ControlExample(
            header: tr("Polygon"),
            xaml: """
                <Canvas Width="320" Height="200">
                    <StackPanel>
                        <TextBlock Margin="0,0,0,15" Text="A polygon is a connected series of lines that form a closed shape."/>
                        <Polygon Name="Shape" Fill="SteelBlue" Points="10,100 60,40 200,40 250,100" Stroke="Black" StrokeThickness="2"/>
                    </StackPanel>
                    <TextBlock Name="Point1" Canvas.Left="0" Canvas.Top="150" Canvas.ZIndex="1" Text="Point #1: (10,100)"
                               Visibility="Collapsed"/>
                    <TextBlock Name="Point2" Canvas.Left="50" Canvas.Top="40" Canvas.ZIndex="1" Text="Point #2: (60,40)"
                               Visibility="Collapsed"/>
                    <TextBlock Name="Point3" Canvas.Left="200" Canvas.Top="40" Canvas.ZIndex="1" Text="Point #3: (200,40)"
                               Visibility="Collapsed"/>
                    <TextBlock Name="Point4" Canvas.Left="240" Canvas.Top="150" Canvas.ZIndex="1" Text="Point #4: (250,100)"
                               Visibility="Collapsed"/>
                </Canvas>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! Canvas
                let shape = try root.findName("Shape") as! Polygon
                let points = try ["Point1", "Point2", "Point3", "Point4"].map { try root.findName($0) as! TextBlock }

                let showPoints = ToggleSwitch()
                showPoints.header = "Show points"
                showPoints.isOn = false
                showPoints.toggled.addHandler { sender, _ in
                    let visibility: Visibility = (sender as! ToggleSwitch).isOn ? .visible : .collapsed
                    for point in points { point.visibility = visibility }
                }

                let strokeThickness = Slider()
                strokeThickness.header = "Stroke Thickness"
                strokeThickness.minimum = 2
                strokeThickness.maximum = 10
                strokeThickness.smallChange = 1
                strokeThickness.stepFrequency = 0.5
                strokeThickness.valueChanged.addHandler { sender, _ in shape.strokeThickness = (sender as! Slider).value }
                """,
            options: options,
            wire: { root in
                let shape = try root.findName("Shape") as! Polygon
                let points = try ["Point1", "Point2", "Point3", "Point4"].map { try root.findName($0) as! TextBlock }
                let showPoints: ToggleSwitch = options.requireElement("ShowPoints")
                let strokeThickness: Slider = options.requireElement("StrokeThickness")
                showPoints.toggled.addHandler { sender, _ in
                    let visibility: Visibility = (sender as! ToggleSwitch).isOn ? .visible : .collapsed
                    for point in points { point.visibility = visibility }
                }
                strokeThickness.valueChanged.addHandler { sender, _ in
                    shape.strokeThickness = (sender as! Slider).value
                }
            })
    }

    // 选项栏不进源码显示，经 requireXaml 加载。
    private static let ellipseOptionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Width="220">
            <Slider Name="Height" Header="Height" IsFocusEngagementEnabled="False" Maximum="150" Minimum="100" SmallChange="1"
                    StepFrequency="0.5"/>
            <Slider Name="Width" Header="Width" IsFocusEngagementEnabled="False" Maximum="150" Minimum="100" SmallChange="1"
                    StepFrequency="0.5"/>
            <Slider Name="StrokeThickness" Header="Stroke Thickness" IsFocusEngagementEnabled="False" Maximum="10" Minimum="2"
                    SmallChange="1" StepFrequency="0.5"/>
        </StackPanel>
        """

    private static let rectangleOptionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Width="220">
            <Slider Name="Height" Header="Height" IsFocusEngagementEnabled="False" Maximum="150" Minimum="100" SmallChange="1"
                    StepFrequency="0.5"/>
            <Slider Name="Width" Header="Width" IsFocusEngagementEnabled="False" Maximum="150" Minimum="100" SmallChange="1"
                    StepFrequency="0.5"/>
            <Slider Name="StrokeThickness" Header="Stroke Thickness" IsFocusEngagementEnabled="False" Maximum="10" Minimum="2"
                    SmallChange="1" StepFrequency="0.5"/>
            <Slider Name="RadiusY" Header="Radius Y" IsFocusEngagementEnabled="False" Maximum="100" Minimum="0" SmallChange="1"
                    StepFrequency="0.5"/>
            <Slider Name="RadiusX" Header="Radius X" IsFocusEngagementEnabled="False" Maximum="100" Minimum="0" SmallChange="1"
                    StepFrequency="0.5"/>
        </StackPanel>
        """

    private static let polygonOptionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Width="220">
            <ToggleSwitch Name="ShowPoints" Header="Show points" IsOn="False"/>
            <Slider Name="StrokeThickness" Header="Stroke Thickness" IsFocusEngagementEnabled="False" Maximum="10" Minimum="2"
                    SmallChange="1" StepFrequency="0.5"/>
        </StackPanel>
        """
}
