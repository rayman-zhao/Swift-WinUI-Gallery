import ControlsModule
import RsUI
import WinUI

public final class StatusAndInfoModule: @MainActor Module {
    public let id = "statusandinfo"

    public init() {
        ControlRegistry.shared.add(
            [
                ControlItem(id: "InfoBadge", tags: ["notification dot", "count badge"], sample: { Grid() }),
                ControlItem(
                    id: "InfoBar",
                    tags: ["notification", "status message", "alert", "banner"],
                    sample: { Grid() },
                ),
                ControlItem(id: "ProgressBar", tags: ["loading", "determinate", "indeterminate"], sample: { Grid() }),
                ControlItem(id: "ProgressRing", tags: ["loading", "spinner", "busy"], sample: { Grid() }),
                ControlItem(id: "ToolTip", tags: ["hint", "hover text"], sample: { Grid() }),
            ],
            to: .statusAndInfo, table: "StatusAndInfoModule")
    }
}
