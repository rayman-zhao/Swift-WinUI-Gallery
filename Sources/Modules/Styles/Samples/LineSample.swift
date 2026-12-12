import ControlsModule
import RsUI
import WinUI

/// Line 的示例，对应上游 Samples/Line/LinePage.xaml：Line、Polyline、Path 和 GeometryGroup 里的直线。
/// 上游用 x:Bind 把滑块的值接到直线的属性上，这里在代码里接；滑块都停在各自的最小值上，形状的 XAML 也从这些值起步。
enum LineSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            line(),
            polyline(),
            path(),
            geometryGroup(),
        ]
    }

    private static func line() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: lineOptionsXAML)
        return ControlExample(
            header: tr("Line"),
            xaml: """
                <Canvas Width="100" Height="200">
                    <Line
                        Name="Shape"
                        Canvas.Top="50"
                        X1="0"
                        X2="200"
                        Y1="0"
                        Y2="0"
                        Stroke="SteelBlue"
                        StrokeThickness="5"/>
                </Canvas>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! Canvas
                let line = try root.findName("Shape") as! Line

                let startPointX = Slider()
                startPointX.header = "Start point X"
                startPointX.maximum = 100
                startPointX.smallChange = 1
                startPointX.stepFrequency = 0.5
                startPointX.valueChanged.addHandler { sender, _ in line.x1 = (sender as! Slider).value }

                let startPointY = Slider()
                startPointY.header = "Start point Y"
                startPointY.maximum = 100
                startPointY.smallChange = 1
                startPointY.stepFrequency = 0.5
                startPointY.valueChanged.addHandler { sender, _ in line.y1 = (sender as! Slider).value }

                let endPointX = Slider()
                endPointX.header = "End point X"
                endPointX.minimum = 200
                endPointX.maximum = 300
                endPointX.smallChange = 1
                endPointX.stepFrequency = 0.5
                endPointX.valueChanged.addHandler { sender, _ in line.x2 = (sender as! Slider).value }

                let endPointY = Slider()
                endPointY.header = "End point Y"
                endPointY.maximum = 100
                endPointY.smallChange = 1
                endPointY.stepFrequency = 0.5
                endPointY.valueChanged.addHandler { sender, _ in line.y2 = (sender as! Slider).value }

                let strokeThickness = Slider()
                strokeThickness.header = "Stroke Thickness"
                strokeThickness.minimum = 5
                strokeThickness.maximum = 10
                strokeThickness.smallChange = 1
                strokeThickness.stepFrequency = 0.5
                strokeThickness.valueChanged.addHandler { sender, _ in line.strokeThickness = (sender as! Slider).value }
                """,
            options: options,
            wire: { root in
                let line = try root.findName("Shape") as! Line
                let startPointX: Slider = options.requireElement("StartPointX")
                let startPointY: Slider = options.requireElement("StartPointY")
                let endPointX: Slider = options.requireElement("EndPointX")
                let endPointY: Slider = options.requireElement("EndPointY")
                let strokeThickness: Slider = options.requireElement("StrokeThickness")
                startPointX.valueChanged.addHandler { sender, _ in line.x1 = (sender as! Slider).value }
                startPointY.valueChanged.addHandler { sender, _ in line.y1 = (sender as! Slider).value }
                endPointX.valueChanged.addHandler { sender, _ in line.x2 = (sender as! Slider).value }
                endPointY.valueChanged.addHandler { sender, _ in line.y2 = (sender as! Slider).value }
                strokeThickness.valueChanged.addHandler { sender, _ in
                    line.strokeThickness = (sender as! Slider).value
                }
            })
    }

    private static func polyline() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: strokeOptionsXAML)
        return ControlExample(
            header: tr("Polyline"),
            xaml: """
                <Canvas Width="320" Height="170">
                    <StackPanel>
                        <TextBlock Margin="0,0,0,10" Text="Draws a series of connected straight lines."/>
                        <Polyline Name="Shape" Canvas.ZIndex="0" Points="10,100 60,40 200,40 250,100" Stroke="Black"
                                  StrokeThickness="2"/>
                    </StackPanel>
                    <TextBlock Name="Point1" Canvas.Left="0" Canvas.Top="140" Canvas.ZIndex="1" Text="Point #1: (10,100)"
                               Visibility="Collapsed"/>
                    <TextBlock Name="Point2" Canvas.Left="50" Canvas.Top="40" Canvas.ZIndex="1" Text="Point #2: (60,40)"
                               Visibility="Collapsed"/>
                    <TextBlock Name="Point3" Canvas.Left="200" Canvas.Top="40" Canvas.ZIndex="1" Text="Point #3: (200,40)"
                               Visibility="Collapsed"/>
                    <TextBlock Name="Point4" Canvas.Left="240" Canvas.Top="140" Canvas.ZIndex="1" Text="Point #4: (250,100)"
                               Visibility="Collapsed"/>
                </Canvas>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! Canvas
                let shape = try root.findName("Shape") as! Polyline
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
                let shape = try root.findName("Shape") as! Polyline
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

    private static func path() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: strokeOptionsXAML)
        return ControlExample(
            header: tr("Path"),
            xaml: """
                <Canvas Width="320" Height="200">
                    <StackPanel>
                        <TextBlock Text="Draws a series of connected lines and curves."/>
                        <Path Name="Shape" Data="M 10,100 C 100,25 300,250 400,75 H 200" Stroke="DarkGoldenRod"
                              StrokeThickness="2"/>
                    </StackPanel>
                    <TextBlock Name="Point1" Canvas.Left="0" Canvas.Top="130" Canvas.ZIndex="1" Text="Point #1: (10,100)"
                               Visibility="Collapsed"/>
                    <TextBlock Name="Point2" Canvas.Left="40" Canvas.Top="75" Canvas.ZIndex="1" Text="Point #2: (100,25)"
                               Visibility="Collapsed"/>
                    <TextBlock Name="Point3" Canvas.Left="280" Canvas.Top="175" Canvas.ZIndex="1" Text="Point #3: (300,250)"
                               Visibility="Collapsed"/>
                    <TextBlock Name="Point4" Canvas.Left="360" Canvas.Top="60" Canvas.ZIndex="1" Text="Point #4: (400,75)"
                               Visibility="Collapsed"/>
                    <TextBlock Name="Point5" Canvas.Left="170" Canvas.Top="60" Canvas.ZIndex="1" Text="Point #5: (200,75)"
                               Visibility="Collapsed"/>
                </Canvas>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! Canvas
                let shape = try root.findName("Shape") as! Path
                let points = try ["Point1", "Point2", "Point3", "Point4", "Point5"].map { try root.findName($0) as! TextBlock }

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
                let shape = try root.findName("Shape") as! Path
                let points = try ["Point1", "Point2", "Point3", "Point4", "Point5"].map { try root.findName($0) as! TextBlock }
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

    private static func geometryGroup() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: geometryGroupOptionsXAML)
        return ControlExample(
            header: tr("GeometryGroup"),
            xaml: """
                <Canvas Width="100" Height="170">
                    <StackPanel>
                        <TextBlock Margin="0,0,0,15" Text="Composite geometry objects can be created using a GeometryGroup."/>
                        <Path Name="Shape" Fill="#CCCCFF" Stroke="Black" StrokeThickness="4">
                            <Path.Data>
                                <GeometryGroup FillRule="EvenOdd">
                                    <LineGeometry StartPoint="10,10" EndPoint="50,30"/>
                                    <EllipseGeometry Center="40,70" RadiusX="30" RadiusY="30"/>
                                    <RectangleGeometry Rect="30,55 100 30"/>
                                </GeometryGroup>
                            </Path.Data>
                        </Path>
                    </StackPanel>
                </Canvas>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! Canvas
                let shape = try root.findName("Shape") as! Path
                // The group's second geometry is the ellipse
                let ellipse = (shape.data as! GeometryGroup).children[1] as! EllipseGeometry

                let radiusX = Slider()
                radiusX.header = "RadiusX"
                radiusX.minimum = 30
                radiusX.maximum = 40
                radiusX.smallChange = 1
                radiusX.stepFrequency = 0.5
                radiusX.valueChanged.addHandler { sender, _ in ellipse.radiusX = (sender as! Slider).value }

                let radiusY = Slider()
                radiusY.header = "RadiusY"
                radiusY.minimum = 30
                radiusY.maximum = 50
                radiusY.smallChange = 1
                radiusY.stepFrequency = 0.5
                radiusY.valueChanged.addHandler { sender, _ in ellipse.radiusY = (sender as! Slider).value }
                """,
            options: options,
            wire: { root in
                let shape = try root.findName("Shape") as! Path
                let ellipse = (shape.data as! GeometryGroup).children[1] as! EllipseGeometry
                let radiusX: Slider = options.requireElement("RadiusX")
                let radiusY: Slider = options.requireElement("RadiusY")
                radiusX.valueChanged.addHandler { sender, _ in ellipse.radiusX = (sender as! Slider).value }
                radiusY.valueChanged.addHandler { sender, _ in ellipse.radiusY = (sender as! Slider).value }
            })
    }

    // 选项栏不进源码显示，经 requireXaml 加载。
    private static let lineOptionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Width="220">
            <Slider Name="StartPointX" Header="Start point X" IsFocusEngagementEnabled="False" Maximum="100" Minimum="0"
                    SmallChange="1" StepFrequency="0.5"/>
            <Slider Name="StartPointY" Header="Start point Y" IsFocusEngagementEnabled="False" Maximum="100" Minimum="0"
                    SmallChange="1" StepFrequency="0.5"/>
            <Slider Name="EndPointX" Header="End point X" IsFocusEngagementEnabled="False" Maximum="300" Minimum="200"
                    SmallChange="1" StepFrequency="0.5"/>
            <Slider Name="EndPointY" Header="End point Y" IsFocusEngagementEnabled="False" Maximum="100" Minimum="0"
                    SmallChange="1" StepFrequency="0.5"/>
            <Slider Name="StrokeThickness" Header="Stroke Thickness" IsFocusEngagementEnabled="False" Maximum="10" Minimum="5"
                    SmallChange="1" StepFrequency="0.5"/>
        </StackPanel>
        """

    private static let strokeOptionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Width="220">
            <ToggleSwitch Name="ShowPoints" Header="Show points" IsOn="False"/>
            <Slider Name="StrokeThickness" Header="Stroke Thickness" IsFocusEngagementEnabled="False" Maximum="10" Minimum="2"
                    SmallChange="1" StepFrequency="0.5"/>
        </StackPanel>
        """

    private static let geometryGroupOptionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Width="220">
            <Slider Name="RadiusX" Header="RadiusX" IsFocusEngagementEnabled="False" Maximum="40" Minimum="30" SmallChange="1"
                    StepFrequency="0.5"/>
            <Slider Name="RadiusY" Header="RadiusY" IsFocusEngagementEnabled="False" Maximum="50" Minimum="30" SmallChange="1"
                    StepFrequency="0.5"/>
        </StackPanel>
        """
}
