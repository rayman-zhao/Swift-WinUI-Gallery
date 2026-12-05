import ControlsModule
import RsUI
import UWP
import WinUI

/// RadioButton 的示例，对应上游 Samples/RadioButton/RadioButtonPage.xaml。
enum RadioButtonSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            group(),
            options(),
        ]
    }

    private static func group() -> ControlExample {
        let output = TextBlock()
        output.text = "Select an option."
        return ControlExample(
            header: tr("A group of RadioButton controls in a RadioButtons group."),
            xaml: """
                <RadioButtons Header="Options:">
                    <RadioButton Name="Option1" Content="Option 1" AutomationProperties.AutomationId="Option1RadioButton"/>
                    <RadioButton Name="Option2" Content="Option 2" AutomationProperties.AutomationId="Option2RadioButton"/>
                    <RadioButton Name="Option3" Content="Option 3" AutomationProperties.AutomationId="Option3RadioButton"/>
                </RadioButtons>
                """,
            swift: #"""
                let root = try XamlReader.load(xaml) as! RadioButtons
                let output = TextBlock()
                output.text = "Select an option."
                for index in 1...3 {
                    let option = try root.findName("Option\(index)") as! RadioButton
                    option.checked.addHandler { _, _ in
                        output.text = "You selected Option \(index)"
                    }
                }
                """#,
            output: output,
            wire: { root in
                for index in 1...3 {
                    let option = try root.findName("Option\(index)") as! RadioButton
                    option.checked.addHandler { _, _ in
                        output.text = "You selected Option \(index)"
                    }
                }
            })
    }

    private static func options() -> ControlExample {
        ControlExample(
            header: tr("Two RadioButtons controls with strings as options."),
            xaml: """
                <StackPanel>
                    <RadioButtons Name="Background" Header="Background" MaxColumns="3" SelectedIndex="0">
                        <RadioButton Content="Green"/>
                        <RadioButton Content="Yellow"/>
                        <RadioButton Content="White"/>
                    </RadioButtons>
                    <RadioButtons Name="Border" Header="Border" MaxColumns="3" SelectedIndex="1">
                        <RadioButton Content="Green"/>
                        <RadioButton Content="Yellow"/>
                        <RadioButton Content="White"/>
                    </RadioButtons>
                    <Border Name="Output" Height="50" Margin="0,10,0,10"
                            Background="#FFFFFFFF" BorderBrush="#FFFFD700" BorderThickness="10"/>
                </StackPanel>
                """,
            swift: #"""
                let root = try XamlReader.load(xaml) as! StackPanel
                let background = try root.findName("Background") as! RadioButtons
                let border = try root.findName("Border") as! RadioButtons
                let output = try root.findName("Output") as! Border
                let fills = [
                    SolidColorBrush(Color(a: 0xFF, r: 0, g: 128, b: 0)),  // Green
                    SolidColorBrush(Color(a: 0xFF, r: 0xFF, g: 0xFF, b: 0)),  // Yellow
                    SolidColorBrush(Color(a: 0xFF, r: 0xFF, g: 0xFF, b: 0xFF)),  // White
                ]
                let strokes = [
                    SolidColorBrush(Color(a: 0xFF, r: 0, g: 100, b: 0)),  // DarkGreen
                    SolidColorBrush(Color(a: 0xFF, r: 0xFF, g: 215, b: 0)),  // Gold
                    SolidColorBrush(Color(a: 0xFF, r: 0xFF, g: 0xFF, b: 0xFF)),  // White
                ]
                background.selectionChanged.addHandler { _, _ in
                    let index = Int(background.selectedIndex)
                    // A click raises SelectionChanged once with -1 before the new selection
                    guard fills.indices.contains(index) else { return }
                    output.background = fills[index]
                }
                border.selectionChanged.addHandler { _, _ in
                    let index = Int(border.selectedIndex)
                    // A click raises SelectionChanged once with -1 before the new selection
                    guard strokes.indices.contains(index) else { return }
                    output.borderBrush = strokes[index]
                }
                """#,
            wire: { root in
                let background = try root.findName("Background") as! RadioButtons
                let border = try root.findName("Border") as! RadioButtons
                let output = try root.findName("Output") as! Border
                let fills = [
                    SolidColorBrush(Color(a: 0xFF, r: 0, g: 128, b: 0)),  // Green
                    SolidColorBrush(Color(a: 0xFF, r: 0xFF, g: 0xFF, b: 0)),  // Yellow
                    SolidColorBrush(Color(a: 0xFF, r: 0xFF, g: 0xFF, b: 0xFF)),  // White
                ]
                let strokes = [
                    SolidColorBrush(Color(a: 0xFF, r: 0, g: 100, b: 0)),  // DarkGreen
                    SolidColorBrush(Color(a: 0xFF, r: 0xFF, g: 215, b: 0)),  // Gold
                    SolidColorBrush(Color(a: 0xFF, r: 0xFF, g: 0xFF, b: 0xFF)),  // White
                ]
                background.selectionChanged.addHandler { _, _ in
                    let index = Int(background.selectedIndex)
                    // A click raises SelectionChanged once with -1 before the new selection
                    guard fills.indices.contains(index) else { return }
                    output.background = fills[index]
                }
                border.selectionChanged.addHandler { _, _ in
                    let index = Int(border.selectedIndex)
                    // A click raises SelectionChanged once with -1 before the new selection
                    guard strokes.indices.contains(index) else { return }
                    output.borderBrush = strokes[index]
                }
            })
    }
}
