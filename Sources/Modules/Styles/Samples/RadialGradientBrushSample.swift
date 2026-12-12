import ControlsModule
import RsUI
import WinUI
import WindowsFoundation

/// RadialGradientBrush 的示例，对应上游 Samples/RadialGradientBrush/RadialGradientBrushPage.xaml。
/// 六个滑块上游在页面的 Loaded 里才设成 0.5，画刷的 XAML 也从这组值起步（上游 XAML 里写的 0.25 在 Loaded 时就被覆盖）。
enum RadialGradientBrushSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            radialGradient()
        ]
    }

    private static func radialGradient() -> ControlExample {
        let options: Grid = App.context.requireXaml(withString: optionsXAML)
        return ControlExample(
            header: tr("RadialGradientBrush Sample"),
            xaml: """
                <StackPanel HorizontalAlignment="Center" VerticalAlignment="Center" Orientation="Horizontal">
                    <Rectangle Name="Rect" Width="200" Height="200">
                        <Rectangle.Fill>
                            <RadialGradientBrush
                                Name="RadialGradientBrushExample"
                                Center="0.5,0.5"
                                GradientOrigin="0.5,0.5"
                                MappingMode="RelativeToBoundingBox"
                                RadiusX="0.5"
                                RadiusY="0.5"
                                SpreadMethod="Pad">
                                <GradientStop Offset="0.0" Color="Yellow"/>
                                <GradientStop Offset="1" Color="Blue"/>
                            </RadialGradientBrush>
                        </Rectangle.Fill>
                    </Rectangle>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let rect = try root.findName("Rect") as! Rectangle
                let brush = rect.fill as! RadialGradientBrush

                // Options: ComboBox "MappingMode" (RelativeToBoundingBox, Absolute), sliders "Center.X", "Center.Y", "RadiusX",
                // "RadiusY", "GradientOrigin.X", "GradientOrigin.Y", ComboBox "SpreadMethod" (Pad, Reflect, Repeat)
                let centerX: Slider = options.requireElement("CenterXSlider")
                let centerY: Slider = options.requireElement("CenterYSlider")
                let radiusX: Slider = options.requireElement("RadiusXSlider")
                let radiusY: Slider = options.requireElement("RadiusYSlider")
                let originX: Slider = options.requireElement("OriginXSlider")
                let originY: Slider = options.requireElement("OriginYSlider")

                let applySliders = {
                    brush.center = Point(x: Float(centerX.value), y: Float(centerY.value))
                    brush.radiusX = radiusX.value
                    brush.radiusY = radiusY.value
                    brush.gradientOrigin = Point(x: Float(originX.value), y: Float(originY.value))
                }
                // Absolute mode measures from the rectangle's corner in pixels; relative mode from 0 to 1 of its size
                let initializeSliders = {
                    let absolute = brush.mappingMode == .absolute
                    let width = Double(rect.actualSize.x)
                    let height = Double(rect.actualSize.y)
                    for slider in [centerX, radiusX, originX] {
                        slider.maximum = absolute ? width : 1
                        slider.value = absolute ? width / 2 : 0.5
                        slider.stepFrequency = absolute ? width / 50 : 0.02
                        slider.smallChange = absolute ? 10 : 0.05
                    }
                    for slider in [centerY, radiusY, originY] {
                        slider.maximum = absolute ? height : 1
                        slider.value = absolute ? height / 2 : 0.5
                        slider.stepFrequency = absolute ? height / 50 : 0.02
                        slider.smallChange = absolute ? 10 : 0.05
                    }
                }

                let mappingMode: ComboBox = options.requireElement("MappingModeComboBox")
                mappingMode.selectionChanged.addHandler { sender, _ in
                    brush.mappingMode = (sender as! ComboBox).selectedIndex == 1 ? .absolute : .relativeToBoundingBox
                    initializeSliders()
                }
                let spreadMethod: ComboBox = options.requireElement("SpreadMethodComboBox")
                spreadMethod.selectionChanged.addHandler { sender, _ in
                    let methods: [GradientSpreadMethod] = [.pad, .reflect, .repeat]
                    brush.spreadMethod = methods[Int((sender as! ComboBox).selectedIndex)]
                }
                for slider in [centerX, centerY, radiusX, radiusY, originX, originY] {
                    slider.valueChanged.addHandler { _, _ in applySliders() }
                }
                """,
            options: options,
            wire: { root in
                let rect = try root.findName("Rect") as! Rectangle
                let brush = rect.fill as! RadialGradientBrush
                let centerX: Slider = options.requireElement("CenterXSlider")
                let centerY: Slider = options.requireElement("CenterYSlider")
                let radiusX: Slider = options.requireElement("RadiusXSlider")
                let radiusY: Slider = options.requireElement("RadiusYSlider")
                let originX: Slider = options.requireElement("OriginXSlider")
                let originY: Slider = options.requireElement("OriginYSlider")

                let applySliders = {
                    brush.center = Point(x: Float(centerX.value), y: Float(centerY.value))
                    brush.radiusX = radiusX.value
                    brush.radiusY = radiusY.value
                    brush.gradientOrigin = Point(x: Float(originX.value), y: Float(originY.value))
                }
                // 绝对模式从矩形的左上角起按像素量，相对模式是相对其尺寸的 0 到 1
                let initializeSliders = {
                    let absolute = brush.mappingMode == .absolute
                    let width = Double(rect.actualSize.x)
                    let height = Double(rect.actualSize.y)
                    for slider in [centerX, radiusX, originX] {
                        slider.maximum = absolute ? width : 1
                        slider.value = absolute ? width / 2 : 0.5
                        slider.stepFrequency = absolute ? width / 50 : 0.02
                        slider.smallChange = absolute ? 10 : 0.05
                    }
                    for slider in [centerY, radiusY, originY] {
                        slider.maximum = absolute ? height : 1
                        slider.value = absolute ? height / 2 : 0.5
                        slider.stepFrequency = absolute ? height / 50 : 0.02
                        slider.smallChange = absolute ? 10 : 0.05
                    }
                }

                let mappingMode: ComboBox = options.requireElement("MappingModeComboBox")
                mappingMode.selectionChanged.addHandler { sender, _ in
                    brush.mappingMode = (sender as! ComboBox).selectedIndex == 1 ? .absolute : .relativeToBoundingBox
                    initializeSliders()
                }
                let spreadMethod: ComboBox = options.requireElement("SpreadMethodComboBox")
                spreadMethod.selectionChanged.addHandler { sender, _ in
                    let methods: [GradientSpreadMethod] = [.pad, .reflect, .repeat]
                    brush.spreadMethod = methods[Int((sender as! ComboBox).selectedIndex)]
                }
                for slider in [centerX, centerY, radiusX, radiusY, originX, originY] {
                    slider.valueChanged.addHandler { _, _ in applySliders() }
                }
            })
    }

    // 选项栏不进源码显示，经 requireXaml 加载。
    private static let optionsXAML = """
        <Grid xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" RowDefinitions="Auto,Auto,Auto,Auto,Auto" ColumnDefinitions="*,*"
              ColumnSpacing="12" RowSpacing="4">
            <ComboBox Name="MappingModeComboBox" Grid.ColumnSpan="2" HorizontalAlignment="Stretch" Header="MappingMode" SelectedIndex="0">
                <ComboBoxItem Content="RelativeToBoundingBox"/>
                <ComboBoxItem Content="Absolute"/>
            </ComboBox>
            <Slider Name="CenterXSlider" Grid.Row="1" Header="Center.X" Maximum="1" SmallChange="0.05" StepFrequency="0.02" Value="0.5"/>
            <Slider Name="CenterYSlider" Grid.Row="1" Grid.Column="1" Header="Center.Y" Maximum="1" SmallChange="0.05" StepFrequency="0.02"
                    Value="0.5"/>
            <Slider Name="RadiusXSlider" Grid.Row="2" Header="RadiusX" Maximum="1" SmallChange="0.05" StepFrequency="0.02" Value="0.5"/>
            <Slider Name="RadiusYSlider" Grid.Row="2" Grid.Column="1" Header="RadiusY" Maximum="1" SmallChange="0.05" StepFrequency="0.02"
                    Value="0.5"/>
            <Slider Name="OriginXSlider" Grid.Row="3" Header="GradientOrigin.X" Maximum="1" SmallChange="0.05" StepFrequency="0.02"
                    Value="0.5"/>
            <Slider Name="OriginYSlider" Grid.Row="3" Grid.Column="1" Header="GradientOrigin.Y" Maximum="1" SmallChange="0.05"
                    StepFrequency="0.02" Value="0.5"/>
            <ComboBox Name="SpreadMethodComboBox" Grid.Row="4" Grid.ColumnSpan="2" Margin="0,10,0,0" HorizontalAlignment="Stretch"
                      Header="SpreadMethod" SelectedIndex="0">
                <ComboBoxItem Content="Pad"/>
                <ComboBoxItem Content="Reflect"/>
                <ComboBoxItem Content="Repeat"/>
            </ComboBox>
        </Grid>
        """
}
