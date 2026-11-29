import ControlsModule
import RsUI
import WinUI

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
                    sample: { Grid() },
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
                    sample: { Grid() },
                ),
                ControlItem(
                    id: "ItemsRepeater",
                    image: "ListView",
                    tags: ["data layout", "virtualization"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement"],
                    docs: [
                        (title: "ItemsRepeater - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.itemsrepeater"),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/items-repeater"),
                        (title: "StackLayout - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.stacklayout"),
                        (title: "UniformGridLayout - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.uniformgridlayout"),
                    ],
                    sample: { Grid() },
                ),
                ControlItem(
                    id: "ItemsView",
                    tags: ["collection", "items source", "layout"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement", "Control"],
                    docs: [
                        (title: "ItemsView - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.itemsview"),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/itemsview"),
                        (title: "CollectionViewSource - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.Data.CollectionViewSource"),
                    ],
                    sourcePath: "/ItemsView",
                    sample: { Grid() },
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
                        (title: "Drag and Drop - Full Sample", url: "https://github.com/microsoft/Windows-universal-samples/tree/master/Samples/XamlDragAndDrop"),
                        (title: "CollectionViewSource - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.Data.CollectionViewSource"),
                        (title: "Filtering collections and lists through user input", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/listview-filtering"),
                        (title: "Inverted Lists", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/inverted-lists"),
                        (title: "Inverted Lists - Full Sample", url: "https://github.com/Microsoft/Windows-universal-samples/tree/master/Samples/XamlBottomUpList"),
                    ],
                    sourcePath: "/CommonStyles/ListViewItem_themeresources.xaml",
                    sample: { Grid() },
                ),
                ControlItem(
                    id: "PullToRefresh",
                    tags: ["pull to refresh", "RefreshContainer", "RefreshVisualizer"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    docs: [
                        (title: "RefreshContainer - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.Controls.RefreshContainer"),
                        (title: "RefreshVisualizer - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.Controls.RefreshVisualizer"),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/pull-to-refresh"),
                    ],
                    sourcePath: "/PullToRefresh",
                    sample: { Grid() },
                ),
                ControlItem(
                    id: "TableView",
                    image: "DataGrid",
                    tags: [
                        "table",
                        "tabular data",
                        "data grid",
                        "enterprise",
                        "editing",
                        "sorting",
                        "filtering",
                        "grouping",
                        "hierarchy",
                        "tree",
                        "context menu",
                        "live data",
                        "virtualization",
                    ],
                    apiNamespace: "Microsoft.UI.Xaml.Controls.Tabular",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement", "Control"],
                    docs: [
                        (title: "TableView - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.tabular.tableview"),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/table-view"),
                        (title: "TableView specification", url: "https://github.com/microsoft/microsoft-ui-xaml/blob/main/docs/api-specs/TableView/TableView-spec.md"),
                    ],
                    sourcePath: "/TableView",
                    isExperimental: true,
                    sample: { Grid() },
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
                    sample: { Grid() },
                ),
            ],
            to: .collections, table: "CollectionsModule")
    }
}
