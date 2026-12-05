import ControlsModule
import RsUI
import WinUI

func tr(_ keyAndValue: String) -> String {
    App.context.tr(keyAndValue, table: "LayoutModule")
}

public final class LayoutModule: @MainActor Module {
    public let id = "layout"

    public init() {
        ControlRegistry.shared.add(
            [
                ControlItem(
                    id: "Border",
                    tags: ["outline", "frame", "background"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement"],
                    docs: [
                        (title: "Border - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.border"),
                        (title: "Borders and rectangles", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/shapes#rectangle"),
                    ],
                    sampleSource: "Samples/BorderSample.swift",
                    examples: BorderSample.examples,
                ),
                ControlItem(
                    id: "Canvas",
                    tags: ["absolute position", "coordinates"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement", "Panel"],
                    docs: [
                        (title: "Canvas - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.canvas"),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/layout-panels"),
                    ],
                    sampleSource: "Samples/CanvasSample.swift",
                    examples: CanvasSample.examples,
                ),
                ControlItem(
                    id: "Expander",
                    tags: ["collapse", "accordion"],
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
                        (title: "Expander - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.expander"),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/expander"),
                    ],
                    sourcePath: "/Expander",
                    sampleSource: "Samples/ExpanderSample.swift",
                    examples: ExpanderSample.examples,
                ),
                ControlItem(
                    id: "Grid",
                    tags: ["rows", "columns"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement", "Panel"],
                    docs: [
                        (title: "Grid - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.grid"),
                        (title: "Tutorial", url: "https://learn.microsoft.com/windows/apps/design/layout/grid-tutorial"),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/layout-panels#grid"),
                    ],
                    sampleSource: "Samples/GridSample.swift",
                    examples: GridSample.examples,
                ),
                ControlItem(
                    id: "RelativePanel",
                    tags: ["relative layout", "positioning"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement", "Panel"],
                    docs: [
                        (
                            title: "RelativePanel - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.relativepanel"
                        ),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/layout-panels"),
                    ],
                    sampleSource: "Samples/RelativePanelSample.swift",
                    examples: RelativePanelSample.examples,
                ),
                ControlItem(
                    id: "SplitView",
                    tags: ["pane", "hamburger", "navigation pane"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement", "Control"],
                    docs: [
                        (title: "SplitView - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.splitview"),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/split-view"),
                    ],
                    sourcePath: "/SplitView",
                    sampleSource: "Samples/SplitViewSample.swift",
                    examples: SplitViewSample.examples,
                ),
                ControlItem(
                    id: "StackPanel",
                    tags: ["stack", "vertical layout", "horizontal layout"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement", "Panel"],
                    docs: [
                        (title: "StackPanel - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.stackpanel"),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/layout-panels"),
                    ],
                    sampleSource: "Samples/StackPanelSample.swift",
                    examples: StackPanelSample.examples,
                ),
                ControlItem(
                    id: "VariableSizedWrapGrid",
                    tags: ["wrap grid", "tiles", "spanning"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement", "Panel"],
                    docs: [
                        (
                            title: "VariableSizedWrapGrid - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.variablesizedwrapgrid"
                        ),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/layout-panels"),
                    ],
                    sampleSource: "Samples/VariableSizedWrapGridSample.swift",
                    examples: VariableSizedWrapGridSample.examples,
                ),
                ControlItem(
                    id: "Viewbox",
                    tags: ["scale", "stretch", "zoom content"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement"],
                    docs: [
                        (title: "Viewbox - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.Viewbox"),
                        (
                            title: "Constrain a Viewbox to a scroll viewport",
                            url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/scroll-controls"
                        ),
                    ],
                    sampleSource: "Samples/ViewboxSample.swift",
                    examples: ViewboxSample.examples,
                ),
            ],
            to: .layout, table: "LayoutModule")
    }
}
