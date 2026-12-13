import ControlsModule
import RsUI
import UWP
import WinAppSDK
import WinUI

/// Windowing 的示例，对应上游 Samples/Windowing/WindowingPage.xaml。
enum WindowingSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            introduction(),
            createWindow(),
            // TODO: 上游的第二个示例（配置客户区尺寸和最小/最大约束，IsExperimental）用的是实验性的 Window.Width / Height / Min* / Max*，稳定版 WinAppSDK 提供后再加
        ]
    }

    private static func introduction() -> ControlExample {
        ControlExample(
            header: "",
            xaml: """
                <TextBlock Text="Create top-level XAML windows and configure their client-area size. Each example opens a separate window."
                           TextWrapping="Wrap"/>
                """)
    }

    private static func createWindow() -> ControlExample {
        ControlExample(
            header: tr("Create a top-level Window"),
            xaml: """
                <StackPanel Spacing="12">
                    <TextBlock TextWrapping="Wrap"
                               Text="This stable example uses AppWindow.ResizeClient to request a 500 by 500 physical-pixel client area."/>
                    <Button Name="CreateWindowButton" AutomationProperties.Name="Create a top-level window" Content="Create new Window"/>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let createWindowButton = try root.findName("CreateWindowButton") as! Button

                createWindowButton.click.addHandler { sender, _ in
                    let text: TextBlock = App.context.requireXaml(withString: newWindowContentXAML)
                    text.requestedTheme = (sender as! Button).actualTheme
                    let window = sampleWindow(content: text)
                    window.extendsContentIntoTitleBar = true
                    // ResizeClient takes physical pixels, independent of display scaling.
                    try? window.appWindow.resizeClient(SizeInt32(width: 500, height: 500))
                    try? window.activate()
                }
                """,
            wire: { root in
                let createWindowButton = try root.findName("CreateWindowButton") as! Button
                createWindowButton.click.addHandler { sender, _ in
                    let text: TextBlock = App.context.requireXaml(withString: newWindowContentXAML)
                    text.requestedTheme = (sender as! Button).actualTheme
                    let window = sampleWindow(content: text)
                    // TODO: 上游用 WindowHelper.TrackWindow 登记子窗口，主窗口关闭时一并关掉；模块里拿不到主窗口，这里的子窗口要用户自己关
                    window.extendsContentIntoTitleBar = true
                    // ResizeClient takes physical pixels, independent of display scaling.
                    try? window.appWindow.resizeClient(SizeInt32(width: 500, height: 500))
                    try? window.activate()
                }
            })
    }

    private static let newWindowContentXAML = """
        <TextBlock xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Text="New child window!"
                   HorizontalAlignment="Center" VerticalAlignment="Center"/>
        """
}
