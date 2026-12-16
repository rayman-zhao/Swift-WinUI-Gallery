import ControlsModule
import Foundation
import RsUI
import WinUI
import WindowsFoundation

/// AppBarButton 的示例，对应上游 Samples/AppBarButton/AppBarButtonPage.xaml。
/// TODO: 上游点击后用 UIHelper.AnnounceActionForAccessibility 向屏幕阅读器播报结果；这里没有播报（投影有 `AutomationPeer.raiseNotificationEvent`）。
enum AppBarButtonSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            symbolIcon(),
            bitmapIcon(),
            fontIcon(),
            pathIcon(),
            keyboardAccelerator(),
            ControlExample(
                header: tr("An AppBarButton that opens a Flyout containing an input control."),
                xaml: """
                    <AppBarButton
                        AllowFocusOnInteraction="True"
                        Icon="Edit"
                        Label="Edit">
                        <AppBarButton.Flyout>
                            <Flyout>
                                <TextBox MinWidth="240" PlaceholderText="Input text here"/>
                            </Flyout>
                        </AppBarButton.Flyout>
                    </AppBarButton>
                    """),
        ]
    }

    private static func symbolIcon() -> ControlExample {
        let output = TextBlock()
        return ControlExample(
            header: tr("An AppBarButton with a symbol icon."),
            xaml: """
                <AppBarButton
                    Name="Button1"
                    Icon="Like"
                    Label="SymbolIcon"/>
                """,
            swift: """
                let button = try XamlReader.load(xaml) as! AppBarButton
                let output = TextBlock()
                button.click.addHandler { _, _ in
                    output.text = "You clicked: Button1"
                }
                """,
            output: output,
            wire: { root in
                let button = root as! AppBarButton
                button.click.addHandler { _, _ in
                    output.text = "You clicked: Button1"
                }
            })
    }

    /// 上游把图片写在 BitmapIcon 的 UriSource 里；资源包不在 exe 目录下，ms-appx 寻址不到，改在代码里加载。
    private static func bitmapIcon() -> ControlExample {
        let output = TextBlock()
        return ControlExample(
            header: tr("An AppBarButton with a bitmap icon."),
            xaml: """
                <AppBarButton
                    Name="Button2"
                    Label="BitmapIcon">
                    <AppBarButton.Icon>
                        <BitmapIcon Name="Icon2"/>
                    </AppBarButton.Icon>
                </AppBarButton>
                """,
            swift: #"""
                let button = try XamlReader.load(xaml) as! AppBarButton
                let output = TextBlock()
                // Slices2.png ships in the app's resource bundle
                let path = App.context.resourceBundle.path(forResource: "Slices2", ofType: "png")!
                let icon = try button.findName("Icon2") as! BitmapIcon
                icon.uriSource = Uri(URL(fileURLWithPath: path).absoluteString)
                button.click.addHandler { _, _ in
                    output.text = "You clicked: Button2"
                }
                """#,
            output: output,
            wire: { root in
                let button = root as! AppBarButton
                let path = App.context.resourceBundle.path(forResource: "Slices2", ofType: "png")!
                let icon = try button.findName("Icon2") as! BitmapIcon
                icon.uriSource = Uri(URL(fileURLWithPath: path).absoluteString)
                button.click.addHandler { _, _ in
                    output.text = "You clicked: Button2"
                }
            })
    }

    private static func fontIcon() -> ControlExample {
        let output = TextBlock()
        return ControlExample(
            header: tr("An AppBarButton with a font icon."),
            xaml: """
                <AppBarButton
                    Name="Button3"
                    Label="FontIcon">
                    <AppBarButton.Icon>
                        <FontIcon FontFamily="Candara" Glyph="&#x03A3;"/>
                    </AppBarButton.Icon>
                </AppBarButton>
                """,
            swift: """
                let button = try XamlReader.load(xaml) as! AppBarButton
                let output = TextBlock()
                button.click.addHandler { _, _ in
                    output.text = "You clicked: Button3"
                }
                """,
            output: output,
            wire: { root in
                let button = root as! AppBarButton
                button.click.addHandler { _, _ in
                    output.text = "You clicked: Button3"
                }
            })
    }

    private static func pathIcon() -> ControlExample {
        let output = TextBlock()
        return ControlExample(
            header: tr("An AppBarButton with a path icon."),
            xaml: """
                <AppBarButton
                    Name="Button4"
                    Label="PathIcon">
                    <AppBarButton.Icon>
                        <PathIcon Data="F1 M 20,20L 24,10L 24,24L 5,24"/>
                    </AppBarButton.Icon>
                </AppBarButton>
                """,
            swift: """
                let button = try XamlReader.load(xaml) as! AppBarButton
                let output = TextBlock()
                button.click.addHandler { _, _ in
                    output.text = "You clicked: Button4"
                }
                """,
            output: output,
            wire: { root in
                let button = root as! AppBarButton
                button.click.addHandler { _, _ in
                    output.text = "You clicked: Button4"
                }
            })
    }

    private static func keyboardAccelerator() -> ControlExample {
        let output = TextBlock()
        return ControlExample(
            header: tr("An AppBarButton with a KeyboardAccelerator"),
            xaml: """
                <AppBarButton
                    Name="Button5"
                    Icon="Save"
                    Label="Save">
                    <AppBarButton.KeyboardAccelerators>
                        <KeyboardAccelerator Key="S" Modifiers="Control"/>
                    </AppBarButton.KeyboardAccelerators>
                </AppBarButton>
                """,
            swift: """
                let button = try XamlReader.load(xaml) as! AppBarButton
                let output = TextBlock()
                button.click.addHandler { _, _ in
                    output.text = "You clicked: Button5"
                }
                """,
            output: output,
            wire: { root in
                let button = root as! AppBarButton
                button.click.addHandler { _, _ in
                    output.text = "You clicked: Button5"
                }
            })
    }
}
