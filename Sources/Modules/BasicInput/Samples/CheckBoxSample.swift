import ControlsModule
import RsUI
import WinUI

/// CheckBox 的示例，对应上游 Samples/CheckBox/CheckBoxPage.xaml。
enum CheckBoxSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            twoState(),
            threeState(),
            selectAll(),
        ]
    }

    private static func twoState() -> ControlExample {
        let output = TextBlock()
        return ControlExample(
            header: tr("A 2-state CheckBox."),
            xaml: """
                <CheckBox
                    Name="TwoState"
                    AutomationProperties.Name="Two-state"
                    Content="Two-state CheckBox"/>
                """,
            swift: """
                let box = try XamlReader.load(xaml) as! CheckBox
                let output = TextBlock()
                box.checked.addHandler { _, _ in
                    output.text = "You checked the box."
                }
                box.unchecked.addHandler { _, _ in
                    output.text = "You unchecked the box."
                }
                """,
            output: output,
            wire: { root in
                let box = root as! CheckBox
                box.checked.addHandler { _, _ in
                    output.text = "You checked the box."
                }
                box.unchecked.addHandler { _, _ in
                    output.text = "You unchecked the box."
                }
            })
    }

    private static func threeState() -> ControlExample {
        let output = TextBlock()
        return ControlExample(
            header: tr("A 3-state CheckBox."),
            xaml: """
                <CheckBox
                    Name="ThreeState"
                    AutomationProperties.Name="Three-state"
                    Content="Three-state CheckBox"
                    IsThreeState="True"/>
                """,
            swift: """
                let box = try XamlReader.load(xaml) as! CheckBox
                let output = TextBlock()
                box.checked.addHandler { _, _ in
                    output.text = "CheckBox is checked."
                }
                box.unchecked.addHandler { _, _ in
                    output.text = "CheckBox is unchecked."
                }
                box.indeterminate.addHandler { _, _ in
                    output.text = "CheckBox state is indeterminate."
                }
                """,
            output: output,
            wire: { root in
                let box = root as! CheckBox
                box.checked.addHandler { _, _ in
                    output.text = "CheckBox is checked."
                }
                box.unchecked.addHandler { _, _ in
                    output.text = "CheckBox is unchecked."
                }
                box.indeterminate.addHandler { _, _ in
                    output.text = "CheckBox state is indeterminate."
                }
            })
    }

    private static func selectAll() -> ControlExample {
        ControlExample(
            header: tr("Using a 3-state CheckBox."),
            xaml: """
                <StackPanel>
                    <CheckBox Name="OptionsAllCheckBox" Content="Select all" IsThreeState="True"/>
                    <CheckBox Name="Option1CheckBox" Content="Option 1" Margin="24,0,0,0"/>
                    <CheckBox Name="Option2CheckBox" Content="Option 2" Margin="24,0,0,0" IsChecked="True"/>
                    <CheckBox Name="Option3CheckBox" Content="Option 3" Margin="24,0,0,0"/>
                </StackPanel>
                """,
            swift: #"""
                let root = try XamlReader.load(xaml) as! StackPanel
                let selectAll = try root.findName("OptionsAllCheckBox") as! CheckBox
                let options = try (1...3).map { try root.findName("Option\($0)CheckBox") as! CheckBox }

                // "Select all" mirrors the options: checked, unchecked or indeterminate (IsChecked = nil).
                let setCheckedState = {
                    let states = options.map(\.isChecked)
                    if states.allSatisfy({ $0 == true }) {
                        selectAll.isChecked = true
                    } else if states.allSatisfy({ $0 == false }) {
                        selectAll.isChecked = false
                    } else {
                        selectAll.isChecked = nil
                    }
                }
                for option in options {
                    option.checked.addHandler { _, _ in setCheckedState() }
                    option.unchecked.addHandler { _, _ in setCheckedState() }
                }
                selectAll.checked.addHandler { _, _ in
                    for option in options {
                        option.isChecked = true
                    }
                }
                selectAll.unchecked.addHandler { _, _ in
                    for option in options {
                        option.isChecked = false
                    }
                }
                selectAll.indeterminate.addHandler { _, _ in
                    // Clicking "Select all" while everything is checked goes to the indeterminate state;
                    // uncheck everything instead. Indeterminate is only set in code, never by the user.
                    if options.allSatisfy({ $0.isChecked == true }) {
                        selectAll.isChecked = false
                    }
                }
                setCheckedState()
                """#,
            wire: { root in
                let selectAll = try root.findName("OptionsAllCheckBox") as! CheckBox
                let options = try (1...3).map { try root.findName("Option\($0)CheckBox") as! CheckBox }

                let setCheckedState = {
                    let states = options.map(\.isChecked)
                    if states.allSatisfy({ $0 == true }) {
                        selectAll.isChecked = true
                    } else if states.allSatisfy({ $0 == false }) {
                        selectAll.isChecked = false
                    } else {
                        selectAll.isChecked = nil
                    }
                }
                for option in options {
                    option.checked.addHandler { _, _ in setCheckedState() }
                    option.unchecked.addHandler { _, _ in setCheckedState() }
                }
                selectAll.checked.addHandler { _, _ in
                    for option in options {
                        option.isChecked = true
                    }
                }
                selectAll.unchecked.addHandler { _, _ in
                    for option in options {
                        option.isChecked = false
                    }
                }
                selectAll.indeterminate.addHandler { _, _ in
                    if options.allSatisfy({ $0.isChecked == true }) {
                        selectAll.isChecked = false
                    }
                }
                setCheckedState()
            })
    }
}
