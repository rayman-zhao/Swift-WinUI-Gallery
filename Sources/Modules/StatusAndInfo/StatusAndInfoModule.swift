import ControlsModule
import RsUI
import WinUI

public final class StatusAndInfoModule: @MainActor Module {
    public let id = "statusandinfo"

    public init() {
        ControlRegistry.shared.add(
            [
                ControlItem(
                    id: "InfoBadge",
                    tags: ["notification dot", "count badge"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement", "Control"],
                    docs: [
                        (title: "InfoBadge - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.infobadge"),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/info-badge"),
                    ],
                    sourcePath: "/InfoBadge",
                    examples: { _ in [] },
                ),
                ControlItem(
                    id: "InfoBar",
                    tags: ["notification", "status message", "alert", "banner"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement", "Control"],
                    docs: [
                        (title: "InfoBar - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.infobar"),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/infobar"),
                    ],
                    sourcePath: "/InfoBar",
                    examples: { _ in [] },
                ),
                ControlItem(
                    id: "ProgressBar",
                    tags: ["loading", "determinate", "indeterminate"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: [
                        "Object",
                        "DependencyObject",
                        "UIElement",
                        "FrameworkElement",
                        "Control",
                        "RangeBase",
                    ],
                    docs: [
                        (
                            title: "ProgressBar - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.Controls.ProgressBar"
                        ),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/progress-controls"),
                    ],
                    sourcePath: "/ProgressBar",
                    examples: { _ in [] },
                ),
                ControlItem(
                    id: "ProgressRing",
                    tags: ["loading", "spinner", "busy"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement", "Control"],
                    docs: [
                        (
                            title: "ProgressRing - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.progressring"
                        ),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/progress-controls"),
                    ],
                    sourcePath: "/ProgressRing",
                    examples: { _ in [] },
                ),
                ControlItem(
                    id: "ToolTip",
                    tags: ["hint", "hover text"],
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
                        (title: "ToolTip - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.tooltip"),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/tooltips"),
                    ],
                    sourcePath: "/CommonStyles/ToolTip_themeresources.xaml",
                    examples: { _ in [] },
                ),
            ],
            to: .statusAndInfo, table: "StatusAndInfoModule")
    }
}
