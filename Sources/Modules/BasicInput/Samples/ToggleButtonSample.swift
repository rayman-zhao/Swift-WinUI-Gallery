import ControlsModule
import RsUI
import WinUI

/// ToggleButton 的示例，对应上游 Samples/ToggleButton/ToggleButtonPage.xaml。
enum ToggleButtonSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            simple()
        ]
    }

    private static func simple() -> ControlExample {
        let output = TextBlock()
        output.text = "Off"
        let disable = CheckBox()
        disable.content = "Disable ToggleButton"
        return ControlExample(
            header: tr("A simple ToggleButton with text content."),
            xaml: """
                <ToggleButton
                    Name="Toggle1"
                    Content="ToggleButton"/>
                """,
            swift: """
                let button = try XamlReader.load(xaml) as! ToggleButton
                let output = TextBlock()
                output.text = "Off"
                button.checked.addHandler { _, _ in
                    output.text = "On"
                }
                button.unchecked.addHandler { _, _ in
                    output.text = "Off"
                }

                let disable = CheckBox()
                disable.content = "Disable ToggleButton"
                disable.click.addHandler { _, _ in
                    button.isEnabled = disable.isChecked != true
                }
                """,
            output: output,
            options: disable,
            wire: { root in
                let button = root as! ToggleButton
                button.checked.addHandler { _, _ in
                    output.text = "On"
                }
                button.unchecked.addHandler { _, _ in
                    output.text = "Off"
                }
                disable.click.addHandler { _, _ in
                    button.isEnabled = disable.isChecked != true
                }
            })
    }
}
