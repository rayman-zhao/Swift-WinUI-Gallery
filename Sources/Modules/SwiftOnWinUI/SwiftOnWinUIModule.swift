import ControlsModule
import RsUI
import WinUI

func tr(_ keyAndValue: String) -> String {
    App.context.tr(keyAndValue, table: "SwiftOnWinUIModule")
}

/// 示例的说明文字：x:Tr 占位符先换成本模块表里的译文，再交给 ControlExample 加载（它加载 prose 时不查表）。
/// 每个占位符是一整个句子或段落；代码里的标识词直接写在句子里。
func localized(_ xaml: String) -> String {
    App.context.tr(xaml: xaml, table: "SwiftOnWinUIModule")
}

/// 本库自己的两页说明，上游没有对应页面：其他页面照上游的 XAML / C# 写法展示，
/// 这里说明把那些写法搬进 Swift 时要改的地方。
public final class SwiftOnWinUIModule: @MainActor Module {
    public let id = "swiftonwinui"

    public init() {
        ControlRegistry.shared.add(
            [
                ControlItem(
                    id: "XamlInSwift",
                    image: "XamlInSwift",
                    tags: [
                        "XamlReader",
                        "XamlReader.load",
                        "findName",
                        "addHandler",
                        "StaticResource",
                        "ThemeResource",
                        "VisualStateManager",
                        "BitmapImage",
                        "ContentDialog",
                        "xamlRoot",
                    ],
                    docs: [
                        (
                            title: "XamlReader - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.markup.xamlreader"
                        ),
                        (
                            title: "ContentDialog - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.contentdialog"
                        ),
                    ],
                    sampleSource: "Samples/XamlInSwiftSample.swift",
                    isNew: true,
                    examples: XamlInSwiftSample.examples
                ),
                ControlItem(
                    id: "ItemsAndValues",
                    image: "ItemsAndValues",
                    tags: [
                        "ItemsSource",
                        "IBindableIterable",
                        "IObservableVector",
                        "SelectedItem",
                        "DataTemplate",
                        "containerContentChanging",
                        "elementPrepared",
                        "boxedString",
                        "boxedInt32",
                    ],
                    docs: [
                        (
                            title: "List view and grid view",
                            url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/listview-and-gridview"
                        )
                    ],
                    sampleSource: "Samples/ItemsAndValuesSample.swift",
                    isNew: true,
                    examples: ItemsAndValuesSample.examples
                ),
            ],
            to: .swiftOnWinUI, table: "SwiftOnWinUIModule")
    }
}
