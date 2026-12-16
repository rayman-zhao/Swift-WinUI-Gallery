import ControlsModule
import RsUI
import WinUI

/// RepeatButton 的示例，对应上游 Samples/RepeatButton/RepeatButtonPage.xaml。
/// TODO: 上游每更新一次计数都会向屏幕阅读器发出 LiveRegionChanged 通知；这里没有发（投影有 `AutomationPeer.raiseAutomationEvent`，CustomUserControls 示例在用）。
enum RepeatButtonSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            simple()
        ]
    }

    private static func simple() -> ControlExample {
        let disable = CheckBox()
        disable.content = "Disable RepeatButton"
        return ControlExample(
            header: tr("A simple RepeatButton with text content."),
            xaml: """
                <StackPanel Orientation="Horizontal">
                    <RepeatButton Name="Repeat1" Content="Click and hold"/>
                    <TextBlock Name="ClickCount" Margin="8,0,0,0" VerticalAlignment="Center"
                               AutomationProperties.LiveSetting="Polite" AutomationProperties.Name="Control output"/>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let button = try root.findName("Repeat1") as! RepeatButton
                let count = try root.findName("ClickCount") as! TextBlock
                var clicks = 0
                button.click.addHandler { _, _ in
                    clicks += 1
                    count.text = "Number of clicks: \\(clicks)"
                }

                let disable = CheckBox()
                disable.content = "Disable RepeatButton"
                disable.click.addHandler { _, _ in
                    button.isEnabled = disable.isChecked != true
                }
                """,
            options: disable,
            wire: { root in
                let button = try root.findName("Repeat1") as! RepeatButton
                let count = try root.findName("ClickCount") as! TextBlock
                var clicks = 0
                button.click.addHandler { _, _ in
                    clicks += 1
                    count.text = "Number of clicks: \(clicks)"
                }
                disable.click.addHandler { _, _ in
                    button.isEnabled = disable.isChecked != true
                }
            })
    }
}
