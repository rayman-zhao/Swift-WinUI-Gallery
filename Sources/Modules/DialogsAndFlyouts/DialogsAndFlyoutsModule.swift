import ControlsModule
import RsUI
import WinUI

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
                        (title: "ContentDialog - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.contentdialog"),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/dialogs-and-flyouts/dialogs"),
                    ],
                    sourcePath: "/CommonStyles/ContentDialog_themeresources.xaml",
                    examples: { _ in [] },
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
                    examples: { _ in [] },
                ),
                ControlItem(
                    id: "Popup",
                    tags: ["overlay", "temporary content"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls.Primitives",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement"],
                    docs: [
                        (title: "Popup - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.primitives.popup"),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/dialogs-and-flyouts/popup"),
                    ],
                    isNew: true,
                    examples: { _ in [] },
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
                        (title: "TeachingTip - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.teachingtip"),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/dialogs-and-flyouts/teaching-tip"),
                    ],
                    sourcePath: "/TeachingTip",
                    examples: { _ in [] },
                ),
            ],
            to: .dialogsAndFlyouts, table: "DialogsAndFlyoutsModule")
    }
}
