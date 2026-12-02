import ControlsModule
import Foundation
import RsUI
import WinUI

/// HyperlinkButton 的示例，对应上游 Samples/HyperlinkButton/HyperlinkButtonPage.xaml。
enum HyperlinkButtonSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            navigates(),
            handlesClick(context),
        ]
    }

    private static func navigates() -> ControlExample {
        let disable = CheckBox()
        disable.content = "Disable hyperlink button"
        return ControlExample(
            header: tr("A hyperlink button that navigates to a URI."),
            xaml: """
                <HyperlinkButton
                    Name="Link1"
                    Content="Microsoft home page"
                    NavigateUri="https://www.microsoft.com"/>
                """,
            swift: """
                let link = try XamlReader.load(xaml) as! HyperlinkButton

                let disable = CheckBox()
                disable.content = "Disable hyperlink button"
                disable.click.addHandler { _, _ in
                    link.isEnabled = disable.isChecked != true
                }
                """,
            options: disable,
            wire: { root in
                let link = root as! HyperlinkButton
                disable.click.addHandler { _, _ in
                    link.isEnabled = disable.isChecked != true
                }
            })
    }

    /// 上游点击后导航到 ToggleButton 的示例页；这里经页面的 WindowContext 打开同一个地址。
    private static func handlesClick(_ context: WindowContext) -> ControlExample {
        ControlExample(
            header: tr("A hyperlink button that handles a Click event."),
            xaml: """
                <HyperlinkButton
                    Name="Link2"
                    Content="Go to ToggleButton"/>
                """,
            swift: """
                let link = try XamlReader.load(xaml) as! HyperlinkButton
                link.click.addHandler { _, _ in
                    context.open(URL(string: "rs://controls/item/ToggleButton")!)
                }
                """,
            wire: { root in
                let link = root as! HyperlinkButton
                link.click.addHandler { _, _ in
                    context.open(URL(string: "rs://controls/item/ToggleButton")!)
                }
            })
    }
}
