import ControlsModule
import RsUI
import WinUI

/// ToggleSwitch 的示例，对应上游 Samples/ToggleSwitch/ToggleSwitchPage.xaml。
enum ToggleSwitchSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            ControlExample(
                header: tr("A simple ToggleSwitch."),
                xaml: #"<ToggleSwitch AutomationProperties.Name="simple ToggleSwitch"/>"#),
            custom(),
        ]
    }

    /// 上游用 x:Bind 把进度环的 IsActive 绑到开关上，这里在代码里接。
    private static func custom() -> ControlExample {
        ControlExample(
            header: tr("A ToggleSwitch with custom header and content."),
            xaml: """
                <StackPanel Orientation="Horizontal">
                    <ToggleSwitch
                        Name="Work"
                        Header="Toggle work"
                        OffContent="Do work"
                        OnContent="Working"
                        IsOn="True"/>
                    <ProgressRing Name="Ring" Width="32" IsActive="True"/>
                </StackPanel>
                """,
            swift: #"""
                let root = try XamlReader.load(xaml) as! StackPanel
                let work = try root.findName("Work") as! ToggleSwitch
                let ring = try root.findName("Ring") as! ProgressRing
                work.toggled.addHandler { _, _ in
                    ring.isActive = work.isOn
                }
                """#,
            wire: { root in
                let work = try root.findName("Work") as! ToggleSwitch
                let ring = try root.findName("Ring") as! ProgressRing
                work.toggled.addHandler { _, _ in
                    ring.isActive = work.isOn
                }
            })
    }
}
