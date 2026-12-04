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
                    isNew: true,
                    examples: { _ in [] },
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
                    examples: { _ in [] },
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
                    isUpdated: true,
                    examples: { _ in [] },
                ),
                ControlItem(
                    id: "Windowing",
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
                    isNew: true,
                    examples: { _ in [] },
                ),
            ],
            to: .windowing, table: "WindowingModule")
    }
}
