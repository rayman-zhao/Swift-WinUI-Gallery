import ControlsModule
import RsUI
import WinUI

public final class LayoutModule: @MainActor Module {
    public let id = "layout"

    public init() {
        ControlRegistry.shared.add(
            [
                ControlItem(id: "Border", tags: ["outline", "frame", "background"], sample: { Grid() }),
                ControlItem(id: "Canvas", tags: ["absolute position", "coordinates"], sample: { Grid() }),
                ControlItem(id: "Expander", tags: ["collapse", "accordion"], sample: { Grid() }),
                ControlItem(id: "Grid", tags: ["rows", "columns"], sample: { Grid() }),
                ControlItem(
                    id: "LayoutPanel",
                    tags: ["layout panel", "custom layout", "non virtualizing layout", "panel"],
                    isExperimental: true,
                    sample: { Grid() },
                ),
                ControlItem(id: "RelativePanel", tags: ["relative layout", "positioning"], sample: { Grid() }),
                ControlItem(id: "SplitView", tags: ["pane", "hamburger", "navigation pane"], sample: { Grid() }),
                ControlItem(
                    id: "StackPanel",
                    tags: ["stack", "vertical layout", "horizontal layout"],
                    sample: { Grid() },
                ),
                ControlItem(id: "VariableSizedWrapGrid", tags: ["wrap grid", "tiles", "spanning"], sample: { Grid() }),
                ControlItem(
                    id: "WrapPanel",
                    tags: ["wrap", "responsive layout", "flow layout", "spacing"],
                    isExperimental: true,
                    sample: { Grid() },
                ),
                ControlItem(id: "Viewbox", tags: ["scale", "stretch", "zoom content"], sample: { Grid() }),
            ],
            to: .layout, table: "LayoutModule")
    }
}
