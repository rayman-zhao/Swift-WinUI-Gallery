import ControlsModule
import RsUI
import WinUI

public final class CollectionsModule: @MainActor Module {
    public let id = "collections"

    public init() {
        ControlRegistry.shared.add(
            [
                ControlItem(id: "FlipView", tags: ["carousel", "slideshow", "gallery"], sample: { Grid() }),
                ControlItem(id: "GridView", tags: ["tiles", "collection grid"], sample: { Grid() }),
                ControlItem(
                    id: "ItemsRepeater",
                    image: "ListView",
                    tags: ["data layout", "virtualization"],
                    sample: { Grid() },
                ),
                ControlItem(id: "ItemsView", tags: ["collection", "items source", "layout"], sample: { Grid() }),
                ControlItem(id: "ListView", tags: ["list", "selection", "collection list"], sample: { Grid() }),
                ControlItem(
                    id: "PullToRefresh",
                    tags: ["pull to refresh", "RefreshContainer", "RefreshVisualizer"],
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
                    isExperimental: true,
                    sample: { Grid() },
                ),
                ControlItem(
                    id: "TreeView",
                    tags: ["tree", "hierarchy", "nodes", "expandable list"],
                    sample: { Grid() },
                ),
            ],
            to: .collections, table: "CollectionsModule")
    }
}
