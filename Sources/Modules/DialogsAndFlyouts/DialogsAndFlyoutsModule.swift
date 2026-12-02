import ControlsModule
import RsUI
import WinUI

func tr(_ keyAndValue: String) -> String {
    App.context.tr(keyAndValue, table: "DialogsAndFlyoutsModule")
}

public final class DialogsAndFlyoutsModule: @MainActor Module {
    public let id = "dialogsandflyouts"

    public init() {
        ControlRegistry.shared.add(
            [
                ControlItem(
                    id: "ContentDialog",
                    tags: ["modal", "popup dialog", "message box"],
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
                            title: "ContentDialog - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.contentdialog"
                        ),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/dialogs-and-flyouts/dialogs"),
                    ],
                    sourcePath: "/CommonStyles/ContentDialog_themeresources.xaml",
                    sampleSource: "Samples/ContentDialogSample.swift",
                    examples: ContentDialogSample.examples,
                ),
                ControlItem(
                    id: "Flyout",
                    tags: ["popup", "contextual"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: ["Object", "DependencyObject", "FlyoutBase"],
                    docs: [
                        (title: "Flyout - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.flyout"),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/dialogs-and-flyouts/"),
                    ],
                    sourcePath: "/CommonStyles/FlyoutPresenter_themeresources.xaml",
                    sampleSource: "Samples/FlyoutSample.swift",
                    examples: FlyoutSample.examples,
                ),
                ControlItem(
                    id: "Popup",
                    tags: ["overlay", "temporary content"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls.Primitives",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement"],
                    docs: [
                        (
                            title: "Popup - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.primitives.popup"
                        ),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/dialogs-and-flyouts/popup"),

                    ],
                    sampleSource: "Samples/PopupSample.swift",
                    isNew: true,
                    examples: PopupSample.examples,
                ),
                ControlItem(
                    id: "TeachingTip",
                    tags: ["callout", "coachmark"],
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
                            title: "TeachingTip - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.teachingtip"
                        ),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/dialogs-and-flyouts/teaching-tip"),
                    ],
                    sourcePath: "/TeachingTip",
                    sampleSource: "Samples/TeachingTipSample.swift",
                    examples: TeachingTipSample.examples,
                ),
            ],
            to: .dialogsAndFlyouts, table: "DialogsAndFlyoutsModule")
    }
}
