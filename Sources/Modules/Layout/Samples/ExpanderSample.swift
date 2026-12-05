import ControlsModule
import RsUI
import WinUI

/// Expander 的示例，对应上游 Samples/Expander/ExpanderPage.xaml。
enum ExpanderSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            textHeaderContent(),
            contentAlignment(),
        ]
    }

    /// 上游用 SelectedValue 取下拉项的文字再解析成枚举，这里按下标取。
    private static func textHeaderContent() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: directionOptionsXAML)
        return ControlExample(
            header: tr("An Expander with text in the header and content areas"),
            xaml: """
                <Expander
                    VerticalAlignment="Top"
                    Content="This is in the content"
                    ExpandDirection="Down"
                    Header="This text is in the header"
                    IsExpanded="False"/>
                """,
            swift: #"""
                let expander = try XamlReader.load(xaml) as! Expander

                let direction = ComboBox()
                direction.header = "ExpandDirection"
                for name in ["Down", "Up"] {
                    let item = ComboBoxItem()
                    item.content = name
                    direction.items.append(item)
                }
                direction.selectedIndex = 0
                direction.selectionChanged.addHandler { sender, _ in
                    let up = (sender as! ComboBox).selectedIndex == 1
                    expander.expandDirection = up ? .up : .down
                    // The header keeps its place: at the top when the content drops down, at the bottom when it opens upward
                    expander.verticalAlignment = up ? .bottom : .top
                }
                """#,
            options: options,
            wire: { root in
                let expander = root as! Expander
                let direction: ComboBox = options.requireElement("Direction")
                direction.selectionChanged.addHandler { sender, _ in
                    let up = (sender as! ComboBox).selectedIndex == 1
                    expander.expandDirection = up ? .up : .down
                    expander.verticalAlignment = up ? .bottom : .top
                }
            })
    }

    private static func contentAlignment() -> ControlExample {
        ControlExample(
            header: tr("Modifying Expanders content alignment"),
            xaml: """
                <Expander
                    Width="500"
                    Padding="0"
                    HorizontalContentAlignment="Left">
                    <Expander.Header>
                        <TextBlock HorizontalAlignment="Center" Text="This text is centered"/>
                    </Expander.Header>
                    <Expander.Content>
                        <TextBlock Margin="4" Text="And this text is left aligned"/>
                    </Expander.Content>
                </Expander>
                """)
    }

    // 选项栏不进源码显示，经 requireXaml 加载。
    private static let directionOptionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
            <ComboBox Name="Direction" Header="ExpandDirection" SelectedIndex="0">
                <ComboBoxItem Content="Down"/>
                <ComboBoxItem Content="Up"/>
            </ComboBox>
        </StackPanel>
        """
}
