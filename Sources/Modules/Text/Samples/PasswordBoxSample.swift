import ControlsModule
import RsUI
import WinUI

/// PasswordBox 的示例，对应上游 Samples/PasswordBox/PasswordBoxPage.xaml。
/// 输出文字上游套 OutputTextBlockStyle（正文样式加 8,8,0,0 的边距），这个样式是上游应用自己的，这里直接写边距。
enum PasswordBoxSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            simple(),
            headerAndPlaceholder(),
            revealMode(),
        ]
    }

    private static func simple() -> ControlExample {
        ControlExample(
            header: tr("A simple PasswordBox."),
            xaml: """
                <StackPanel>
                    <PasswordBox Name="Control1" Width="300" AutomationProperties.Name="Simple PasswordBox"/>
                    <TextBlock Name="Control1Output" Margin="8,8,0,0" FontFamily="Global User Interface" Visibility="Collapsed"/>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let output = try root.findName("Control1Output") as! TextBlock
                let passwordBox = try root.findName("Control1") as! PasswordBox

                passwordBox.passwordChanged.addHandler { sender, _ in
                    guard let box = sender as? PasswordBox else { return }
                    if box.password.isEmpty || box.password == "Password" {
                        output.visibility = .visible
                        output.text = "'Password' is not allowed."
                        box.password = ""
                    } else {
                        output.text = ""
                        output.visibility = .collapsed
                    }
                }
                """,
            wire: { root in
                let output = try root.findName("Control1Output") as! TextBlock
                let passwordBox = try root.findName("Control1") as! PasswordBox

                passwordBox.passwordChanged.addHandler { sender, _ in
                    guard let box = sender as? PasswordBox else { return }
                    if box.password.isEmpty || box.password == "Password" {
                        output.visibility = .visible
                        output.text = "'Password' is not allowed."
                        box.password = ""
                    } else {
                        output.text = ""
                        output.visibility = .collapsed
                    }
                }
            })
    }

    private static func headerAndPlaceholder() -> ControlExample {
        ControlExample(
            header: tr("A PasswordBox with header, placeholder text and custom character."),
            xaml: """
                <PasswordBox Width="300" Header="Password" PlaceholderText="Enter your password" PasswordChar="#"/>
                """)
    }

    private static func revealMode() -> ControlExample {
        ControlExample(
            header: tr("A PasswordBox with reveal mode."),
            xaml: """
                <StackPanel Orientation="Horizontal">
                    <PasswordBox Name="passworBoxWithRevealmode" Width="250" Margin="0,0,8,0" AutomationProperties.Name="Sample password box"
                                 PasswordRevealMode="Hidden"/>
                    <CheckBox Name="revealModeCheckBox" Content="Show password" IsChecked="False"/>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let passwordBox = try root.findName("passworBoxWithRevealmode") as! PasswordBox
                let revealModeCheckBox = try root.findName("revealModeCheckBox") as! CheckBox

                let setRevealMode = { (checkBox: CheckBox?) in
                    passwordBox.passwordRevealMode = checkBox?.isChecked == true ? .visible : .hidden
                }
                revealModeCheckBox.checked.addHandler { sender, _ in setRevealMode(sender as? CheckBox) }
                revealModeCheckBox.unchecked.addHandler { sender, _ in setRevealMode(sender as? CheckBox) }
                """,
            wire: { root in
                let passwordBox = try root.findName("passworBoxWithRevealmode") as! PasswordBox
                let revealModeCheckBox = try root.findName("revealModeCheckBox") as! CheckBox

                let setRevealMode = { (checkBox: CheckBox?) in
                    passwordBox.passwordRevealMode = checkBox?.isChecked == true ? .visible : .hidden
                }
                revealModeCheckBox.checked.addHandler { sender, _ in setRevealMode(sender as? CheckBox) }
                revealModeCheckBox.unchecked.addHandler { sender, _ in setRevealMode(sender as? CheckBox) }
            })
    }
}
