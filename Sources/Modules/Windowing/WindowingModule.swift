import ControlsModule
import RsUI
import WinUI

public final class WindowingModule: @MainActor Module {
    public let id = "windowing"

    public init() {
        ControlRegistry.shared.add(
            [
                ControlItem(id: "AppWindow", tags: ["window management", "windowing"], isNew: true, sample: { Grid() }),
                ControlItem(
                    id: "AppWindowTitleBar",
                    image: "TitleBar",
                    tags: ["title bar", "caption", "custom title bar"],
                    sample: { Grid() },
                ),
                ControlItem(
                    id: "TitleBar",
                    tags: ["title bar", "caption bar", "custom title bar"],
                    isUpdated: true,
                    sample: { Grid() },
                ),
                ControlItem(
                    id: "Windowing",
                    tags: [
                        "multiple windows",
                        "new window",
                        "multi window",
                        "experimental",
                        "window sizing",
                        "client area",
                        "DIPs",
                        "Width",
                        "Height",
                        "MinWidth",
                        "MinHeight",
                        "MaxWidth",
                        "MaxHeight",
                    ],
                    isNew: true,
                    sample: { Grid() },
                ),
            ],
            to: .windowing, table: "WindowingModule")
    }
}
