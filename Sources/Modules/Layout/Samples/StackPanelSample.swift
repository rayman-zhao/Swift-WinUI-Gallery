import ControlsModule
import RsUI
import WinUI

/// StackPanel 的示例，对应上游 Samples/StackPanel/StackPanelPage.xaml。上游用 x:Bind 把选项栏接到 Orientation 和 Spacing 上，这里在代码里接。
enum StackPanelSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            control()
        ]
    }

    private static func control() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: optionsXAML)
        return ControlExample(
            header: tr("A StackPanel control."),
            xaml: """
                <StackPanel
                    VerticalAlignment="Top"
                    Spacing="8">
                    <StackPanel.Resources>
                        <Style TargetType="Rectangle">
                            <Setter Property="Height" Value="40"/>
                            <Setter Property="Width" Value="40"/>
                        </Style>
                    </StackPanel.Resources>
                    <Rectangle Fill="Red"/>
                    <Rectangle Fill="Blue"/>
                    <Rectangle Fill="Green"/>
                    <Rectangle Fill="Yellow"/>
                </StackPanel>
                """,
            swift: #"""
                let panel = try XamlReader.load(xaml) as! StackPanel

                let orientation = RadioButtons()
                orientation.header = "Orientation"
                for name in ["Horizontal", "Vertical"] {
                    let button = RadioButton()
                    button.content = name
                    orientation.items.append(button)
                }
                orientation.selectedIndex = 1
                orientation.selectionChanged.addHandler { sender, _ in
                    panel.orientation = (sender as! RadioButtons).selectedIndex == 0 ? .horizontal : .vertical
                }

                let spacing = Slider()
                spacing.header = "Spacing"
                spacing.minimum = 0
                spacing.maximum = 16
                spacing.snapsTo = .ticks
                spacing.stepFrequency = 1
                spacing.tickFrequency = 1
                spacing.value = 8
                spacing.valueChanged.addHandler { sender, _ in
                    panel.spacing = (sender as! Slider).value
                }
                """#,
            options: options,
            wire: { root in
                let panel = root as! StackPanel
                let orientation: RadioButtons = options.requireElement("Orientation")
                let spacing: Slider = options.requireElement("Spacing")
                orientation.selectionChanged.addHandler { sender, _ in
                    panel.orientation = (sender as! RadioButtons).selectedIndex == 0 ? .horizontal : .vertical
                }
                spacing.valueChanged.addHandler { sender, _ in
                    panel.spacing = (sender as! Slider).value
                }
            })
    }

    // 选项栏不进源码显示，经 requireXaml 加载。
    private static let optionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Spacing="12">
            <RadioButtons Name="Orientation" Header="Orientation" SelectedIndex="1">
                <RadioButton Content="Horizontal"/>
                <RadioButton Content="Vertical"/>
            </RadioButtons>
            <Slider Name="Spacing" Header="Spacing" Maximum="16" Minimum="0" SnapsTo="Ticks" StepFrequency="1"
                    TickFrequency="1" Value="8"/>
        </StackPanel>
        """
}
