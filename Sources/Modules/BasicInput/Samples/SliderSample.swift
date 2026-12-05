import ControlsModule
import Foundation
import RsUI
import WinUI

/// Slider 的示例，对应上游 Samples/Slider/SliderPage.xaml。上游用 x:Bind 把值显示在输出栏、把选项栏的
/// NumberBox 接到滑块属性上，这里在代码里接。
enum SliderSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            simple(),
            range(),
            ticks(),
            vertical(),
        ]
    }

    private static func simple() -> ControlExample {
        let output = TextBlock()
        return ControlExample(
            header: tr("A simple Slider."),
            xaml: """
                <Slider
                    Name="Slider1"
                    AutomationProperties.Name="Simple example"
                    Width="200"/>
                """,
            swift: """
                let slider = try XamlReader.load(xaml) as! Slider
                let output = TextBlock()
                let showValue = { output.text = slider.value.formatted(.number) }
                slider.valueChanged.addHandler { _, _ in showValue() }
                showValue()
                """,
            output: output,
            wire: { root in
                showValue(root as! Slider, in: output)
            })
    }

    private static func range() -> ControlExample {
        let output = TextBlock()
        let options: Grid = App.context.requireXaml(withString: rangeOptionsXAML)
        return ControlExample(
            header: tr("A Slider with range and steps specified."),
            xaml: """
                <StackPanel VerticalAlignment="Center" Orientation="Horizontal">
                    <Slider
                        Name="Slider2"
                        Width="200"
                        Margin="0,0,10,0"
                        Header="Control header"
                        Minimum="500"
                        Maximum="1000"
                        StepFrequency="10"
                        SmallChange="10"
                        Value="800"/>
                </StackPanel>
                """,
            swift: #"""
                let root = try XamlReader.load(xaml) as! StackPanel
                let slider = try root.findName("Slider2") as! Slider

                let minimum = NumberBox()
                minimum.value = 500
                minimum.valueChanged.addHandler { _, _ in
                    // 清空的 NumberBox 报告 NaN，Slider 拒绝它：保留上一个有效值。
                    if minimum.value.isFinite { slider.minimum = minimum.value }
                }
                let maximum = NumberBox()
                maximum.value = 1000
                maximum.valueChanged.addHandler { _, _ in
                    if maximum.value.isFinite { slider.maximum = maximum.value }
                }
                """#,
            output: output,
            options: options,
            wire: { root in
                let slider = try root.findName("Slider2") as! Slider
                let minimum: NumberBox = options.requireElement("Minimum")
                let maximum: NumberBox = options.requireElement("Maximum")
                let stepFrequency: NumberBox = options.requireElement("StepFrequency")
                let smallChange: NumberBox = options.requireElement("SmallChange")
                // 清空的 NumberBox 报告 NaN，Slider 拒绝它：保留上一个有效值。
                minimum.valueChanged.addHandler { _, _ in
                    if minimum.value.isFinite { slider.minimum = minimum.value }
                }
                maximum.valueChanged.addHandler { _, _ in
                    if maximum.value.isFinite { slider.maximum = maximum.value }
                }
                stepFrequency.valueChanged.addHandler { _, _ in
                    if stepFrequency.value.isFinite { slider.stepFrequency = stepFrequency.value }
                }
                smallChange.valueChanged.addHandler { _, _ in
                    if smallChange.value.isFinite { slider.smallChange = smallChange.value }
                }
                showValue(slider, in: output)
            })
    }

    private static func ticks() -> ControlExample {
        let output = TextBlock()
        let snaps = RadioButtons()
        snaps.header = "Snaps to:"
        for title in ["StepValues", "Ticks"] {
            let item = RadioButton()
            item.content = title
            snaps.items.append(item)
        }
        snaps.selectedIndex = 0
        return ControlExample(
            header: tr("A Slider with tick marks."),
            xaml: """
                <Slider
                    Name="Slider3"
                    AutomationProperties.Name="Example with ticks"
                    Width="290"
                    TickFrequency="20"
                    TickPlacement="Outside"
                    SnapsTo="StepValues"/>
                """,
            swift: #"""
                let slider = try XamlReader.load(xaml) as! Slider

                let snapsTo = RadioButtons()
                snapsTo.header = "Snaps to:"
                let stepValues = RadioButton()
                stepValues.content = "StepValues"
                snapsTo.items.append(stepValues)
                let ticks = RadioButton()
                ticks.content = "Ticks"
                snapsTo.items.append(ticks)
                snapsTo.selectedIndex = 0
                snapsTo.selectionChanged.addHandler { _, _ in
                    slider.snapsTo = snapsTo.selectedIndex == 0 ? .stepValues : .ticks
                }
                """#,
            output: output,
            options: snaps,
            wire: { root in
                let slider = root as! Slider
                snaps.selectionChanged.addHandler { _, _ in
                    slider.snapsTo = snaps.selectedIndex == 0 ? .stepValues : .ticks
                }
                showValue(slider, in: output)
            })
    }

    private static func vertical() -> ControlExample {
        let output = TextBlock()
        return ControlExample(
            header: tr("A vertical slider with range and tick marks specified."),
            xaml: """
                <Slider
                    Name="Slider4"
                    AutomationProperties.Name="Vertical example"
                    Width="100"
                    Height="100"
                    Minimum="-50"
                    Maximum="50"
                    Orientation="Vertical"
                    TickFrequency="10"
                    TickPlacement="Outside"/>
                """,
            swift: """
                let slider = try XamlReader.load(xaml) as! Slider
                let output = TextBlock()
                let showValue = { output.text = slider.value.formatted(.number) }
                slider.valueChanged.addHandler { _, _ in showValue() }
                showValue()
                """,
            output: output,
            wire: { root in
                showValue(root as! Slider, in: output)
            })
    }

    /// 输出栏的文本跟着滑块的值走；整数值显示成 "800" 而不是 "800.0"（同上游的 ToString）。
    private static func showValue(_ slider: Slider, in output: TextBlock) {
        slider.valueChanged.addHandler { _, _ in
            output.text = slider.value.formatted(.number)
        }
        output.text = slider.value.formatted(.number)
    }

    // 选项栏不进源码显示，经 requireXaml 加载。
    private static let rangeOptionsXAML = """
        <Grid xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" RowDefinitions="Auto,Auto,Auto,Auto" ColumnDefinitions="Auto,Auto">
            <TextBlock Text="Minimum:"/>
            <NumberBox Name="Minimum" Grid.Column="1" Margin="10,-5,0,0" AutomationProperties.Name="Minimum" SpinButtonPlacementMode="Compact" Value="500"/>
            <TextBlock Grid.Row="1" Margin="0,7,0,0" Text="Maximum:"/>
            <NumberBox Name="Maximum" Grid.Row="1" Grid.Column="1" Margin="10,5,0,0" AutomationProperties.Name="Maximum" SpinButtonPlacementMode="Compact" Value="1000"/>
            <TextBlock Grid.Row="2" Margin="0,5,0,0" Text="StepFrequency:"/>
            <NumberBox Name="StepFrequency" Grid.Row="2" Grid.Column="1" Margin="10,5,0,0" AutomationProperties.Name="Step Frequency" SpinButtonPlacementMode="Compact" Minimum="1" Value="10"/>
            <TextBlock Grid.Row="3" Margin="0,5,0,0" Text="SmallChange:"/>
            <NumberBox Name="SmallChange" Grid.Row="3" Grid.Column="1" Margin="10,5,0,0" AutomationProperties.Name="Small Change" SpinButtonPlacementMode="Compact" Value="10"/>
        </Grid>
        """
}
