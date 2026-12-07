import ControlsModule
import RsUI
import WinUI

func tr(_ keyAndValue: String) -> String {
    App.context.tr(keyAndValue, table: "NavigationModule")
}

public final class NavigationModule: @MainActor Module {
    public let id = "navigation"

    public init() {
        ControlRegistry.shared.add(
            [
                ControlItem(
                    id: "BreadcrumbBar",
                    tags: ["navigation trail", "path"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement", "Control"],
                    docs: [
                        (
                            title: "BreadcrumbBar - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.breadcrumbbar"
                        ),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/breadcrumbbar"),
                    ],
                    sourcePath: "/Breadcrumb",
                    sampleSource: "Samples/BreadcrumbBarSample.swift",
                    examples: BreadcrumbBarSample.examples,
                ),
                ControlItem(
                    id: "NavigationView",
                    tags: ["hamburger menu", "side nav", "nav pane"],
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
                            title: "NavigationView - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.Controls.NavigationView"
                        ),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/navigationview"),
                    ],
                    sourcePath: "/NavigationView",
                    sampleSource: "Samples/NavigationViewSample.swift",
                    examples: NavigationViewSample.examples,
                ),
                ControlItem(
                    id: "Pivot",
                    tags: ["tabs", "tabbed view"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: [
                        "Object",
                        "DependencyObject",
                        "UIElement",
                        "FrameworkElement",
                        "Control",
                        "ItemsControl",
                    ],
                    docs: [
                        (title: "Pivot - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.pivot"),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/pivot"),
                    ],
                    sourcePath: "/CommonStyles/Pivot_themeresources.xaml",
                    sampleSource: "Samples/PivotSample.swift",
                    examples: PivotSample.examples,
                ),
                ControlItem(
                    id: "SelectorBar",
                    image: "Pivot",
                    tags: ["segmented", "tabs"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement", "Control"],
                    docs: [
                        (
                            title: "SelectorBar - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.selectorbar"
                        ),
                        (
                            title: "SelectorBarItem - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.selectorbaritem"
                        ),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/selector-bar"),
                    ],
                    sourcePath: "/SelectorBar/SelectorBar_themeresources.xaml",
                    sampleSource: "Samples/SelectorBarSample.swift",
                    isNew: true,
                    examples: SelectorBarSample.examples,
                ),
                ControlItem(
                    id: "TabView",
                    tags: ["tabs", "tabbed", "tab control"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement", "Control"],
                    docs: [
                        (title: "TabView - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.tabview"),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/tab-view"),
                        (title: "Manage app windows", url: "https://learn.microsoft.com/windows/apps/develop/ui/manage-app-windows"),
                    ],
                    sourcePath: "/TabView",
                    sampleSource: "Samples/TabViewSample.swift",
                    isUpdated: true,
                    examples: TabViewSample.examples,
                ),
            ],
            to: .navigation, table: "NavigationModule")
    }
}
