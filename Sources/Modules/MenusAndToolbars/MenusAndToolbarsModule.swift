import ControlsModule
import RsUI
import WinUI

public final class MenusAndToolbarsModule: @MainActor Module {
    public let id = "menusandtoolbars"

    public init() {
        ControlRegistry.shared.add(
            [
                ControlItem(id: "AppBarButton", tags: ["toolbar button", "command button"], sample: { Grid() }),
                ControlItem(id: "AppBarSeparator", tags: ["divider"], sample: { Grid() }),
                ControlItem(id: "AppBarToggleButton", tags: ["toolbar toggle", "command toggle"], sample: { Grid() }),
                ControlItem(id: "CommandBar", tags: ["toolbar", "commands", "app bar"], sample: { Grid() }),
                ControlItem(
                    id: "CommandBarFlyout",
                    tags: ["context menu", "toolbar flyout", "commands"],
                    sample: { Grid() },
                ),
                ControlItem(id: "MenuBar", tags: ["MenuBarItem", "application menu"], sample: { Grid() }),
                ControlItem(
                    id: "MenuFlyout",
                    tags: ["context menu", "right click menu", "MenuFlyoutItem", "dropdown menu"],
                    sample: { Grid() },
                ),
                ControlItem(id: "SwipeControl", tags: ["SwipeItem", "gesture"], sample: { Grid() }),
                ControlItem(
                    id: "StandardUICommand",
                    image: "AppBarSeparator",
                    tags: ["standard command"],
                    sample: { Grid() },
                ),
                ControlItem(id: "XamlUICommand", image: "AppBarSeparator", sample: { Grid() }),
            ],
            to: .menusAndToolbars, table: "MenusAndToolbarsModule")
    }
}
