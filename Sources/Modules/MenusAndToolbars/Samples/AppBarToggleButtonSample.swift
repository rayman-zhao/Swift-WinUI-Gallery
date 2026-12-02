import ControlsModule
import Foundation
import RsUI
import WinUI
import WindowsFoundation

/// AppBarToggleButton 的示例，对应上游 Samples/AppBarToggleButton/AppBarToggleButtonPage.xaml。
enum AppBarToggleButtonSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            symbolIcon(),
            bitmapIcon(),
            fontIcon(),
            threeState(),
        ]
    }

    private static func symbolIcon() -> ControlExample {
        let output = TextBlock()
        return ControlExample(
            header: tr("An AppBarToggleButton with a symbol icon."),
            xaml: """
                <AppBarToggleButton
                    Name="Button1"
                    Icon="Shuffle"
                    Label="SymbolIcon"/>
                """,
            swift: """
                let button = try XamlReader.load(xaml) as! AppBarToggleButton
                let output = TextBlock()
                button.click.addHandler { _, _ in
                    let state = button.isChecked.map(String.init) ?? "indeterminate"
                    output.text = "IsChecked = \\(state)"
                }
                """,
            output: output,
            wire: { root in
                let button = root as! AppBarToggleButton
                button.click.addHandler { _, _ in
                    let state = button.isChecked.map(String.init) ?? "indeterminate"
                    output.text = "IsChecked = \(state)"
                }
            })
    }

    /// 上游把图片写在 BitmapIcon 的 UriSource 里；资源包不在 exe 目录下，ms-appx 寻址不到，改在代码里加载。
    private static func bitmapIcon() -> ControlExample {
        let output = TextBlock()
        return ControlExample(
            header: tr("An AppBarToggleButton with a bitmap icon."),
            xaml: """
                <AppBarToggleButton
                    Name="Button2"
                    Label="BitmapIcon">
                    <AppBarToggleButton.Icon>
                        <BitmapIcon Name="Icon2"/>
                    </AppBarToggleButton.Icon>
                </AppBarToggleButton>
                """,
            swift: #"""
                let button = try XamlReader.load(xaml) as! AppBarToggleButton
                let output = TextBlock()
                // Slices2.png ships in the app's resource bundle
                let path = App.context.resourceBundle.path(forResource: "Slices2", ofType: "png")!
                let icon = try button.findName("Icon2") as! BitmapIcon
                icon.uriSource = Uri(URL(fileURLWithPath: path).absoluteString)
                button.click.addHandler { _, _ in
                    let state = button.isChecked.map(String.init) ?? "indeterminate"
                    output.text = "IsChecked = \(state)"
                }
                """#,
            output: output,
            wire: { root in
                let button = root as! AppBarToggleButton
                let path = App.context.resourceBundle.path(forResource: "Slices2", ofType: "png")!
                let icon = try button.findName("Icon2") as! BitmapIcon
                icon.uriSource = Uri(URL(fileURLWithPath: path).absoluteString)
                button.click.addHandler { _, _ in
                    let state = button.isChecked.map(String.init) ?? "indeterminate"
                    output.text = "IsChecked = \(state)"
                }
            })
    }

    private static func fontIcon() -> ControlExample {
        let output = TextBlock()
        return ControlExample(
            header: tr("An AppBarToggleButton with a font icon."),
            xaml: """
                <AppBarToggleButton
                    Name="Button3"
                    Label="FontIcon">
                    <AppBarToggleButton.Icon>
                        <FontIcon FontFamily="Candara" Glyph="&#x03A3;"/>
                    </AppBarToggleButton.Icon>
                </AppBarToggleButton>
                """,
            swift: """
                let button = try XamlReader.load(xaml) as! AppBarToggleButton
                let output = TextBlock()
                button.click.addHandler { _, _ in
                    let state = button.isChecked.map(String.init) ?? "indeterminate"
                    output.text = "IsChecked = \\(state)"
                }
                """,
            output: output,
            wire: { root in
                let button = root as! AppBarToggleButton
                button.click.addHandler { _, _ in
                    let state = button.isChecked.map(String.init) ?? "indeterminate"
                    output.text = "IsChecked = \(state)"
                }
            })
    }

    private static func threeState() -> ControlExample {
        let output = TextBlock()
        return ControlExample(
            header: tr("A three-state AppBarToggleButton with a path icon."),
            xaml: """
                <AppBarToggleButton
                    Name="Button4"
                    IsThreeState="True"
                    Label="PathIcon">
                    <AppBarToggleButton.Icon>
                        <PathIcon Data="F1 M 20,20L 24,10L 24,24L 5,24"/>
                    </AppBarToggleButton.Icon>
                </AppBarToggleButton>
                """,
            swift: """
                let button = try XamlReader.load(xaml) as! AppBarToggleButton
                let output = TextBlock()
                button.click.addHandler { _, _ in
                    let state = button.isChecked.map(String.init) ?? "indeterminate"
                    output.text = "IsChecked = \\(state)"
                }
                """,
            output: output,
            wire: { root in
                let button = root as! AppBarToggleButton
                button.click.addHandler { _, _ in
                    let state = button.isChecked.map(String.init) ?? "indeterminate"
                    output.text = "IsChecked = \(state)"
                }
            })
    }
}
