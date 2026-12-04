import ControlsModule
import RsUI
import WinUI

public final class ScrollingModule: @MainActor Module {
    public let id = "scrolling"

    public init() {
        ControlRegistry.shared.add(
            [
                ControlItem(
                    id: "AnnotatedScrollBar",
                    tags: ["annotated scroll", "navigation"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement", "Control"],
                    docs: [
                        (
                            title: "AnnotatedScrollBar - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.annotatedscrollbar"
                        ),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/annotated-scrollbar"),
                    ],
                    sourcePath: "/AnnotatedScrollBar",
                    examples: { _ in [] },
                ),
                ControlItem(
                    id: "PipsPager",
                    tags: ["pagination", "dots"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement", "Control"],
                    docs: [
                        (title: "PipsPager - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.pipspager"),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/pipspager"),
                    ],
                    sourcePath: "/PipsPager",
                    examples: { _ in [] },
                ),
                ControlItem(
                    id: "ScrollView",
                    tags: ["pan", "zoom", "scrolling"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement", "Control"],
                    docs: [
                        (title: "ScrollView - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.scrollview"),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/scroll-controls"),
                    ],
                    sourcePath: "/ScrollView",
                    examples: { _ in [] },
                ),
                ControlItem(
                    id: "ScrollViewer",
                    tags: ["pan", "zoom", "scrolling"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: [
                        "Object",
                        "DependencyObject",
                        "UIElement",
                        "FrameworkElement",
                        "Control",
                        "ContentControl",
                    ],
                    docs: [
                        (
                            title: "ScrollViewer - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.scrollviewer"
                        ),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/scroll-controls"),
                    ],
                    sourcePath: "/CommonStyles/ScrollViewer_themeresources.xaml",
                    examples: { _ in [] },
                ),
                ControlItem(
                    id: "SemanticZoom",
                    tags: ["semantic zoom", "grouped view"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement", "Control"],
                    docs: [
                        (
                            title: "SemanticZoom - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.semanticzoom"
                        ),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/semantic-zoom"),
                    ],
                    examples: { _ in [] },
                ),
            ],
            to: .scrolling, table: "ScrollingModule")
    }
}
