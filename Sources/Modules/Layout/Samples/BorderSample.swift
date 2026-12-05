import ControlsModule
import RsUI
import WinAppSDK
import WinUI

/// Border 的示例，对应上游 Samples/Border/BorderPage.xaml。上游按单选框的文字挑颜色，这里按选中的下标。
enum BorderSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            aroundTextBlock()
        ]
    }

    private static func aroundTextBlock() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: optionsXAML)
        return ControlExample(
            header: tr("A Border around a TextBlock."),
            xaml: """
                <Border
                    VerticalAlignment="Top"
                    Background="#FFFFFFFF"
                    BorderBrush="#FFFFD700"
                    BorderThickness="2">
                    <TextBlock
                        Margin="8,5"
                        FontSize="18"
                        Foreground="Black"
                        Text="Text inside a border"/>
                </Border>
                """,
            swift: #"""
                let border = try XamlReader.load(xaml) as! Border

                let thickness = Slider()
                thickness.header = "BorderThickness"
                thickness.minimum = 0
                thickness.maximum = 10
                thickness.stepFrequency = 1
                thickness.value = 2
                thickness.valueChanged.addHandler { sender, _ in
                    let value = (sender as! Slider).value
                    border.borderThickness = Thickness(left: value, top: value, right: value, bottom: value)
                }

                let background = RadioButtons()
                background.header = "Background"
                for name in ["Green", "Yellow", "Blue", "White"] {
                    let button = RadioButton()
                    button.content = name
                    background.items.append(button)
                }
                background.selectedIndex = 3
                let fills = [
                    SolidColorBrush(Colors.green), SolidColorBrush(Colors.yellow),
                    SolidColorBrush(Colors.blue), SolidColorBrush(Colors.white),
                ]
                background.selectionChanged.addHandler { sender, _ in
                    border.background = fills[Int((sender as! RadioButtons).selectedIndex)]
                }

                let borderBrush = RadioButtons()
                borderBrush.header = "BorderBrush"
                for name in ["Green", "Yellow", "Blue", "White"] {
                    let button = RadioButton()
                    button.content = name
                    borderBrush.items.append(button)
                }
                borderBrush.selectedIndex = 1
                // The same options as the background; a yellow border is gold, green and blue take their dark variants
                let strokes = [
                    SolidColorBrush(Colors.darkGreen), SolidColorBrush(Colors.gold),
                    SolidColorBrush(Colors.darkBlue), SolidColorBrush(Colors.white),
                ]
                borderBrush.selectionChanged.addHandler { sender, _ in
                    border.borderBrush = strokes[Int((sender as! RadioButtons).selectedIndex)]
                }
                """#,
            options: options,
            wire: { root in
                let border = root as! Border
                let thickness: Slider = options.requireElement("Thickness")
                thickness.valueChanged.addHandler { sender, _ in
                    let value = (sender as! Slider).value
                    border.borderThickness = Thickness(left: value, top: value, right: value, bottom: value)
                }
                let background: RadioButtons = options.requireElement("Background")
                let borderBrush: RadioButtons = options.requireElement("BorderBrush")
                let fills: [Brush] = [
                    SolidColorBrush(Colors.green), SolidColorBrush(Colors.yellow),
                    SolidColorBrush(Colors.blue), SolidColorBrush(Colors.white),
                ]
                let strokes: [Brush] = [
                    SolidColorBrush(Colors.darkGreen), SolidColorBrush(Colors.gold),
                    SolidColorBrush(Colors.darkBlue), SolidColorBrush(Colors.white),
                ]
                background.selectionChanged.addHandler { sender, _ in
                    let index = Int((sender as! RadioButtons).selectedIndex)
                    // A click raises SelectionChanged once with -1 before the new selection
                    guard fills.indices.contains(index) else { return }
                    border.background = fills[index]
                }
                borderBrush.selectionChanged.addHandler { sender, _ in
                    let index = Int((sender as! RadioButtons).selectedIndex)
                    // A click raises SelectionChanged once with -1 before the new selection
                    guard strokes.indices.contains(index) else { return }
                    border.borderBrush = strokes[index]
                }
            })
    }

    // 选项栏不进源码显示，经 requireXaml 加载。
    private static let optionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
            <Slider Name="Thickness" Header="BorderThickness" IsFocusEngagementEnabled="False" Maximum="10" Minimum="0" StepFrequency="1" Value="2"/>
            <Grid ColumnDefinitions="*,*" ColumnSpacing="8">
                <RadioButtons Name="Background" Header="Background" SelectedIndex="3">
                    <RadioButton Content="Green"/>
                    <RadioButton Content="Yellow"/>
                    <RadioButton Content="Blue"/>
                    <RadioButton Content="White"/>
                </RadioButtons>
                <RadioButtons Name="BorderBrush" Grid.Column="1" Header="BorderBrush" SelectedIndex="1">
                    <RadioButton Content="Green"/>
                    <RadioButton Content="Yellow"/>
                    <RadioButton Content="Blue"/>
                    <RadioButton Content="White"/>
                </RadioButtons>
            </Grid>
        </StackPanel>
        """
}
