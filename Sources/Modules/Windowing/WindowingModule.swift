import ControlsModule
import RsUI
import WinUI

public final class WindowingModule: @MainActor Module {
    public let id = "windowing"

    public init() {
        ControlRegistry.shared.add(
            [
                ControlItem(
                    id: "AppWindow",
                    image: "AppWindow",
                    tags: ["window management", "windowing"],
                    apiNamespace: "Microsoft.UI.Windowing",
                    baseClasses: ["Object"],
                    docs: [
                        (title: "AppWindow - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.windowing.appwindow"),
                        (title: "Window - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.window"),
                        (
                            title: "AppWindowPresenter - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.windowing.appwindowpresenter"
                        ),
                        (
                            title: "OverlappedPresenter - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.windowing.overlappedpresenter"
                        ),
                        (
                            title: "FullScreenPresenter - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.windowing.fullscreenpresenter"
                        ),
                        (
                            title: "CompactOverlayPresenter - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.windowing.compactoverlaypresenter"
                        ),
                        (title: "Manage app windows", url: "https://learn.microsoft.com/windows/apps/develop/ui/manage-app-windows"),
                        (title: "Windowing overview", url: "https://learn.microsoft.com/windows/apps/develop/ui/windowing-overview"),
                    ],
                    sampleSource: "Samples/AppWindowSample.swift",
                    isNew: true,
                    examples: AppWindowSample.examples,
                ),
                ControlItem(
                    id: "AppWindowTitleBar",
                    image: "TitleBar",
                    tags: ["title bar", "caption", "custom title bar"],
                    apiNamespace: "Microsoft.UI.Windowing",
                    baseClasses: ["Object"],
                    docs: [
                        (
                            title: "AppWindowTitleBar - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.windowing.appwindowtitlebar"
                        ),
                        (title: "Customize the title bar", url: "https://learn.microsoft.com/windows/apps/develop/title-bar"),
                    ],
                    sampleSource: "Samples/AppWindowTitleBarSample.swift",
                    examples: AppWindowTitleBarSample.examples,
                ),
                ControlItem(
                    id: "TitleBar",
                    tags: ["title bar", "caption bar", "custom title bar"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement", "Control"],
                    docs: [
                        (title: "TitleBar - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.titlebar"),
                        (title: "TitleBar control", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/title-bar"),
                        (title: "Customize drag regions", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/title-bar#customize-drag-regions"),
                        (title: "Title bar customization", url: "https://learn.microsoft.com/windows/apps/develop/title-bar"),
                        (title: "Title bar - design guidelines", url: "https://learn.microsoft.com/windows/apps/design/basics/titlebar-design"),
                    ],
                    sampleSource: "Samples/TitleBarSample.swift",
                    isUpdated: true,
                    examples: TitleBarSample.examples,
                ),
                ControlItem(
                    id: "Windowing",
                    image: "Windowing",
                    tags: [
                        "multiple windows",
                        "new window",
                        "multi window",
                        "experimental",
                        "window sizing",
                        "client area",
                        "DIPs",
                        "Width",
                        "Height",
                        "MinWidth",
                        "MinHeight",
                        "MaxWidth",
                        "MaxHeight",
                    ],
                    apiNamespace: "Microsoft.UI.Xaml",
                    docs: [
                        (title: "Windowing overview", url: "https://learn.microsoft.com/windows/apps/develop/ui/windowing-overview"),
                        (title: "Manage app windows", url: "https://learn.microsoft.com/windows/apps/develop/ui/manage-app-windows"),
                        (
                            title: "Window - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.window?view=windows-app-sdk-2.0-experimental"
                        ),
                    ],
                    sampleSource: "Samples/WindowingSample.swift",
                    isNew: true,
                    examples: WindowingSample.examples,
                ),
            ],
            to: .windowing, table: "WindowingModule")
    }
}

func tr(_ keyAndValue: String) -> String {
    App.context.tr(keyAndValue, table: "WindowingModule")
}
