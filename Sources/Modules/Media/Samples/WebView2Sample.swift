import ControlsModule
import Foundation
import RsUI
import WinUI

/// WebView2 的示例，对应上游 Samples/WebView2/WebView2Page.xaml。页面没有 code-behind，控件加载后自己初始化 CoreWebView2 并导航到 Source。
enum WebView2Sample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        let header = tr("A simple WebView2")
        let appFolder = Bundle.main.executableURL?.deletingLastPathComponent()

        // 控件按文件名从 exe 所在目录加载 WebView2Loader.dll，SwiftPM 的构建产物里没有它（仓库的 MSIX/runtimes 有，打包时随包带上）。
        // 缺了它控件是一片空白、离开页面时还会崩溃，所以先查文件，缺了就不建控件，换成一条说明。
        let hasLoader = appFolder.map { FileManager.default.fileExists(atPath: $0.appendingPathComponent("WebView2Loader.dll").path) } ?? false
        guard hasLoader else {
            return [
                ControlExample(
                    header: header,
                    xaml: """
                        <InfoBar
                            Name="MissingLoader"
                            IsOpen="True"
                            IsClosable="False"
                            Severity="Warning"/>
                        """,
                    stretches: true,
                    wire: { root in
                        let bar = root as! InfoBar
                        bar.title = tr("WebView2 can't be shown in this build")
                        let folder = (appFolder?.path ?? "").replacingOccurrences(of: "/", with: "\\")
                        bar.message = String(
                            format: tr(
                                "The WebView2 control loads WebView2Loader.dll from the app's folder, and this build doesn't have it. Copy it from the repository's MSIX/runtimes folder into %@, then restart the app. The Store package ships with it."
                            ),
                            folder)
                    })
            ]
        }
        return [
            ControlExample(
                header: header,
                xaml: """
                    <Grid RowDefinitions="Auto,*">
                        <TextBlock Margin="0,0,0,12" TextWrapping="Wrap" Text="WebView2 is powered by the Chromium engine."/>
                        <WebView2
                            Name="MyWebView2"
                            Grid.Row="1"
                            MinWidth="200"
                            MinHeight="200"
                            HorizontalAlignment="Stretch"
                            VerticalAlignment="Stretch"
                            Source="https://learn.microsoft.com/windows/apps/winui/winui3/"/>
                    </Grid>
                    """,
                stretches: true,
                fillsPage: true)
        ]
    }
}
