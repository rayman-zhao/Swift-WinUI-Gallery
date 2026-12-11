import ControlsModule
import RsUI
import WinUI

func tr(_ keyAndValue: String) -> String {
    App.context.tr(keyAndValue, table: "StatusAndInfoModule")
}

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
                    sampleSource: "Samples/InfoBadgeSample.swift",
                    examples: InfoBadgeSample.examples,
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
                    sampleSource: "Samples/InfoBarSample.swift",
                    examples: InfoBarSample.examples,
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
                    sampleSource: "Samples/ProgressBarSample.swift",
                    examples: ProgressBarSample.examples,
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
                    sampleSource: "Samples/ProgressRingSample.swift",
                    examples: ProgressRingSample.examples,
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
                    sampleSource: "Samples/ToolTipSample.swift",
                    examples: ToolTipSample.examples,
                ),
            ],
            to: .statusAndInfo, table: "StatusAndInfoModule")
    }
}
