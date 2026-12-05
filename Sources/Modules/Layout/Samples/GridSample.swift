import ControlsModule
import RsUI
import WinUI

/// Grid 的示例，对应上游 Samples/Grid/GridPage.xaml。上游用 x:Bind 把四个滑块的值接到网格和红方块上，这里在代码里接。
enum GridSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            threeByThree()
        ]
    }

    private static func threeByThree() -> ControlExample {
        let options: Grid = App.context.requireXaml(withString: optionsXAML)
        return ControlExample(
            header: tr("A 3x3 Grid control."),
            xaml: """
                <Grid
                    Width="240"
                    Height="160"
                    Background="Gray"
                    ColumnDefinitions="50, 50, 50"
                    RowDefinitions="50, 50, 50"
                    ColumnSpacing="8"
                    RowSpacing="8">
                    <Rectangle Name="Red" Width="50" Height="50" Fill="Red"/>
                    <Rectangle Grid.Row="1" Width="50" Height="50" Fill="Blue"/>
                    <Rectangle Grid.Column="1" Width="50" Height="50" Fill="Green"/>
                    <Rectangle Grid.Column="1" Grid.Row="1" Width="50" Height="50" Fill="Yellow"/>
                </Grid>
                """,
            swift: #"""
                let grid = try XamlReader.load(xaml) as! Grid
                let red = try grid.findName("Red") as! Rectangle

                // Whole numbers only, from 0 to the maximum
                let slider = { (header: String, maximum: Double) in
                    let control = Slider()
                    control.header = header
                    control.minimum = 0
                    control.maximum = maximum
                    control.snapsTo = .ticks
                    control.stepFrequency = 1
                    control.tickFrequency = 1
                    return control
                }

                let columnSpacing = slider("ColumnSpacing", 16)
                columnSpacing.value = 8
                columnSpacing.valueChanged.addHandler { sender, _ in
                    grid.columnSpacing = (sender as! Slider).value
                }
                let rowSpacing = slider("RowSpacing", 16)
                rowSpacing.value = 8
                rowSpacing.valueChanged.addHandler { sender, _ in
                    grid.rowSpacing = (sender as! Slider).value
                }

                // The red block's cell
                let column = slider("Grid.Column", 2)
                column.valueChanged.addHandler { sender, _ in
                    try? Grid.setColumn(red, Int32((sender as! Slider).value))
                }
                let row = slider("Grid.Row", 2)
                row.valueChanged.addHandler { sender, _ in
                    try? Grid.setRow(red, Int32((sender as! Slider).value))
                }
                """#,
            options: options,
            wire: { root in
                let grid = root as! Grid
                let red = try root.findName("Red") as! Rectangle
                let columnSpacing: Slider = options.requireElement("ColumnSpacing")
                let rowSpacing: Slider = options.requireElement("RowSpacing")
                let column: Slider = options.requireElement("Column")
                let row: Slider = options.requireElement("Row")
                columnSpacing.valueChanged.addHandler { sender, _ in
                    grid.columnSpacing = (sender as! Slider).value
                }
                rowSpacing.valueChanged.addHandler { sender, _ in
                    grid.rowSpacing = (sender as! Slider).value
                }
                column.valueChanged.addHandler { sender, _ in
                    try? Grid.setColumn(red, Int32((sender as! Slider).value))
                }
                row.valueChanged.addHandler { sender, _ in
                    try? Grid.setRow(red, Int32((sender as! Slider).value))
                }
            })
    }

    // 选项栏不进源码显示，经 requireXaml 加载。竖向滑块 IsDirectionReversed：越往上值越小，同网格里行号的增长方向。
    private static let optionsXAML = """
        <Grid xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
              ColumnDefinitions="Auto,Auto" RowDefinitions="Auto,Auto,Auto,Auto" ColumnSpacing="12" RowSpacing="12">
            <TextBlock Text="Grid"/>
            <Slider Name="ColumnSpacing" Grid.Row="1" Margin="16,0,0,0" Header="ColumnSpacing" Maximum="16" Minimum="0"
                    SnapsTo="Ticks" StepFrequency="1" TickFrequency="1" Value="8"/>
            <Slider Name="RowSpacing" Grid.Column="1" Height="100" VerticalAlignment="Top" IsDirectionReversed="True"
                    Maximum="16" Minimum="0" Orientation="Vertical" SnapsTo="Ticks" StepFrequency="1" TickFrequency="1" Value="8">
                <Slider.Header>
                    <TextBlock Margin="0,0,0,10" Text="RowSpacing"/>
                </Slider.Header>
            </Slider>
            <TextBlock Grid.Row="2" Text="Red block"/>
            <Slider Name="Column" Grid.Row="3" Margin="16,0,0,0" Header="Grid.Column" Maximum="2" Minimum="0"
                    SnapsTo="Ticks" StepFrequency="1" TickFrequency="1"/>
            <Slider Name="Row" Grid.Column="1" Grid.Row="3" Height="100" VerticalAlignment="Top" IsDirectionReversed="True"
                    Maximum="2" Minimum="0" Orientation="Vertical" SnapsTo="Ticks" StepFrequency="1" TickFrequency="1">
                <Slider.Header>
                    <TextBlock Margin="0,0,0,10" Text="Grid.Row"/>
                </Slider.Header>
            </Slider>
        </Grid>
        """
}
