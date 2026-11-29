import ControlsModule
import RsUI
import WinUI

public final class NavigationModule: @MainActor Module {
    public let id = "navigation"

    public init() {
        ControlRegistry.shared.add(
            [
                ControlItem(id: "BreadcrumbBar", tags: ["navigation trail", "path"], sample: { Grid() }),
                ControlItem(id: "NavigationView", tags: ["hamburger menu", "side nav", "nav pane"], sample: { Grid() }),
                ControlItem(id: "Pivot", tags: ["tabs", "tabbed view"], sample: { Grid() }),
                ControlItem(
                    id: "SelectorBar",
                    image: "Pivot",
                    tags: ["segmented", "tabs"],
                    isNew: true,
                    sample: { Grid() },
                ),
                ControlItem(
                    id: "TabView",
                    tags: ["tabs", "tabbed", "tab control"],
                    isUpdated: true,
                    sample: { Grid() },
                ),
            ],
            to: .navigation, table: "NavigationModule")
    }
}
