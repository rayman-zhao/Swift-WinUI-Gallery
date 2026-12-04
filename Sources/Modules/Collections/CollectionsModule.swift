import ControlsModule
import RsUI
import WinUI

func tr(_ keyAndValue: String) -> String {
    App.context.tr(keyAndValue, table: "CollectionsModule")
}

public final class CollectionsModule: @MainActor Module {
    public let id = "collections"

    public init() {
        ControlRegistry.shared.add(
            [
                ControlItem(
                    id: "FlipView",
                    tags: ["carousel", "slideshow", "gallery"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: [
                        "Object",
                        "DependencyObject",
                        "UIElement",
                        "FrameworkElement",
                        "Control",
                        "ItemsControl",
                        "Selector",
                    ],
                    docs: [
                        (title: "FlipView - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.flipview"),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/flipview"),
                    ],
                    sourcePath: "/CommonStyles/FlipView_themeresources.xaml",
                    sampleSource: "Samples/FlipViewSample.swift",
                    examples: FlipViewSample.examples,
                ),
                ControlItem(
                    id: "GridView",
                    tags: ["tiles", "collection grid"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: [
                        "Object",
                        "DependencyObject",
                        "UIElement",
                        "FrameworkElement",
                        "Control",
                        "ItemsControl",
                        "Selector",
                        "ListViewBase",
                    ],
                    docs: [
                        (title: "GridView - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.gridview"),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/lists"),
                    ],
                    sourcePath: "/CommonStyles/GridViewItem_themeresources.xaml",
                    sampleSource: "Samples/GridViewSample.swift",
                    examples: GridViewSample.examples,
                ),
                ControlItem(
                    id: "ItemsRepeater",
                    image: "ListView",
                    tags: ["data layout", "virtualization"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement"],
                    docs: [
                        (
                            title: "ItemsRepeater - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.itemsrepeater"
                        ),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/items-repeater"),
                        (
                            title: "StackLayout - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.stacklayout"
                        ),
                        (
                            title: "UniformGridLayout - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.uniformgridlayout"
                        ),
                    ],
                    sampleSource: "Samples/ItemsRepeaterSample.swift",

                    examples: ItemsRepeaterSample.examples,
                ),
                ControlItem(
                    id: "ItemsView",
                    tags: ["collection", "items source", "layout"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement", "Control"],
                    docs: [
                        (title: "ItemsView - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.itemsview"),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/itemsview"),
                        (
                            title: "CollectionViewSource - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.Data.CollectionViewSource"
                        ),
                    ],
                    sourcePath: "/ItemsView",
                    sampleSource: "Samples/ItemsViewSample.swift",
                    examples: ItemsViewSample.examples,
                ),
                ControlItem(
                    id: "ListView",
                    tags: ["list", "selection", "collection list"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: [
                        "Object",
                        "DependencyObject",
                        "UIElement",
                        "FrameworkElement",
                        "Control",
                        "ItemsControl",
                        "Selector",
                        "ListViewBase",
                    ],
                    docs: [
                        (title: "ListView - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.listview"),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/listview-and-gridview"),
                        (
                            title: "Drag and Drop - Full Sample",
                            url: "https://github.com/microsoft/Windows-universal-samples/tree/master/Samples/XamlDragAndDrop"
                        ),
                        (
                            title: "CollectionViewSource - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.Data.CollectionViewSource"
                        ),
                        (
                            title: "Filtering collections and lists through user input",
                            url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/listview-filtering"
                        ),
                        (title: "Inverted Lists", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/inverted-lists"),
                        (
                            title: "Inverted Lists - Full Sample",
                            url: "https://github.com/Microsoft/Windows-universal-samples/tree/master/Samples/XamlBottomUpList"
                        ),
                    ],
                    sourcePath: "/CommonStyles/ListViewItem_themeresources.xaml",
                    sampleSource: "Samples/ListViewSample.swift",
                    examples: ListViewSample.examples,
                ),
                ControlItem(
                    id: "PullToRefresh",
                    tags: ["pull to refresh", "RefreshContainer", "RefreshVisualizer"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    docs: [
                        (
                            title: "RefreshContainer - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.Controls.RefreshContainer"
                        ),
                        (
                            title: "RefreshVisualizer - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.Controls.RefreshVisualizer"
                        ),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/pull-to-refresh"),
                    ],
                    sourcePath: "/PullToRefresh",
                    sampleSource: "Samples/PullToRefreshSample.swift",
                    examples: PullToRefreshSample.examples,
                ),
                ControlItem(
                    id: "TreeView",
                    tags: ["tree", "hierarchy", "nodes", "expandable list"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement", "Control"],
                    docs: [
                        (title: "TreeView - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.Controls.TreeView"),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/tree-view"),
                    ],
                    sourcePath: "/TreeView",
                    sampleSource: "Samples/TreeViewSample.swift",
                    examples: TreeViewSample.examples,
                ),
            ],
            to: .collections, table: "CollectionsModule")
    }
}
