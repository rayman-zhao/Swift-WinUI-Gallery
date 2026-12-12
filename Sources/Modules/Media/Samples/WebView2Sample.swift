import ControlsModule
import Foundation
import RsUI
import WinUI

/// WebView2 的示例，对应上游 Samples/WebView2/WebView2Page.xaml。页面没有 code-behind，控件加载后自己初始化 CoreWebView2 并导航到 Source。
enum WebView2Sample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        let header = tr("A simple WebView2")
        let appFolder = Bundle.main.executableURL?.deletingLastPathComponent()
        let dllsFolder = appFolder?.appendingPathComponent("swift-webview2_WebView2Core.bundle/x64")

        // 控件按文件名从 exe 所在目录加载 Microsoft.Web.WebView2.Core.dll，而 SwiftPM 把它和 WebView2Loader.dll 放在
        // exe 旁边的 swift-webview2_WebView2Core.bundle 里，控件不去那儿找；打包脚本把两个文件都取到包根。
        // 缺了它控件是一片空白、离开页面时还会崩溃，所以先查文件，缺了就不建控件，换成一条说明。
        let hasCoreDll = appFolder.map { FileManager.default.fileExists(atPath: $0.appendingPathComponent("Microsoft.Web.WebView2.Core.dll").path) } ?? false
        guard hasCoreDll else {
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
                                "The WebView2 control loads Microsoft.Web.WebView2.Core.dll from the app's folder, and this build doesn't have it. Copy both WebView2 DLLs from %@ into %@, then restart the app. The Store package ships with them."
                            ),
                            (dllsFolder?.path ?? "").replacingOccurrences(of: "/", with: "\\"),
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
