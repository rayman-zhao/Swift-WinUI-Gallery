import ControlsModule
import RsUI
import WinAppSDK
import WinUI

/// ToggleSplitButton 的示例，对应上游 Samples/ToggleSplitButton/ToggleSplitButtonPage.xaml。
enum ToggleSplitButtonSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            bulletList()
        ]
    }

    /// 上游的 RichEditBox 放在选项栏里：选中文字后切换按钮，套用或去掉列表标记；Flyout 里选标记的种类。
    private static func bulletList() -> ControlExample {
        let editor = RichEditBox()
        editor.width = 240
        editor.minHeight = 96
        try? AutomationProperties.setName(editor, "Text entry")

        return ControlExample(
            header: tr("Using ToggleSplitButton to control bulleted list functionality in RichEditBox"),
            xaml: """
                <ToggleSplitButton
                    Name="ListButton"
                    VerticalAlignment="Top"
                    AutomationProperties.Name="Bullets">
                    <SymbolIcon Name="ListIcon" Symbol="List"/>
                    <ToggleSplitButton.Flyout>
                        <Flyout Placement="Bottom">
                            <StackPanel Orientation="Horizontal">
                                <StackPanel.Resources>
                                    <Style TargetType="Button">
                                        <Setter Property="Padding" Value="4"/>
                                        <Setter Property="MinWidth" Value="0"/>
                                        <Setter Property="MinHeight" Value="0"/>
                                        <Setter Property="Margin" Value="6"/>
                                    </Style>
                                </StackPanel.Resources>
                                <Button Name="BulletedList" AutomationProperties.Name="Bulleted list">
                                    <SymbolIcon Symbol="List"/>
                                </Button>
                                <Button Name="RomanList" AutomationProperties.Name="Roman numerals list">
                                    <SymbolIcon Symbol="Bullets"/>
                                </Button>
                            </StackPanel>
                        </Flyout>
                    </ToggleSplitButton.Flyout>
                </ToggleSplitButton>
                """,
            swift: #"""
                let button = try XamlReader.load(xaml) as! ToggleSplitButton
                let editor = RichEditBox()
                let icon = try button.findName("ListIcon") as! SymbolIcon
                let bulleted = try button.findName("BulletedList") as! Button
                let roman = try button.findName("RomanList") as! Button
                var listType = MarkerType.bullet

                bulleted.click.addHandler { _, _ in
                    listType = .bullet
                    icon.symbol = .list
                }
                roman.click.addHandler { _, _ in
                    listType = .uppercaseRoman
                    icon.symbol = .bullets
                }
                button.isCheckedChanged.addHandler { sender, _ in
                    let isOn = (sender as? ToggleSplitButton)?.isChecked == true
                    editor.document.selection.paragraphFormat.listType = isOn ? listType : .none
                }
                """#,
            options: editor,
            wire: { root in
                let button = root as! ToggleSplitButton
                let icon = try button.findName("ListIcon") as! SymbolIcon
                let bulleted = try button.findName("BulletedList") as! Button
                let roman = try button.findName("RomanList") as! Button
                var listType = MarkerType.bullet

                let choose = { (type: MarkerType, symbol: Symbol, name: String) in
                    listType = type
                    icon.symbol = symbol
                    try? AutomationProperties.setName(button, name)
                    editor.document.selection.paragraphFormat.listType = type
                    button.isChecked = true
                    try? button.flyout?.hide()
                    _ = try? editor.focus(.keyboard)
                }
                bulleted.click.addHandler { _, _ in
                    choose(.bullet, .list, "Bullets")
                }
                roman.click.addHandler { _, _ in
                    choose(.uppercaseRoman, .bullets, "Roman Numerals")
                }
                button.isCheckedChanged.addHandler { sender, _ in
                    let isOn = (sender as? ToggleSplitButton)?.isChecked == true
                    editor.document.selection.paragraphFormat.listType = isOn ? listType : MarkerType.none
                }
            })
    }
}
