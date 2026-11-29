import ControlsModule
import RsUI
import WinUI

public final class ShellModule: @MainActor Module {
    public let id = "shell"

    public init() {
        ControlRegistry.shared.add(
            [
                ControlItem(
                    id: "AppNotification",
                    tags: ["toast", "notification", "Action Center", "toast notification"],
                    isNew: true,
                    sample: { Grid() },
                ),
                ControlItem(
                    id: "BadgeNotificationManager",
                    image: "BadgeNotification",
                    tags: ["taskbar badge", "badge", "notification badge"],
                    isNew: true,
                    sample: { Grid() },
                ),
                ControlItem(
                    id: "JumpList",
                    tags: ["jump list", "taskbar", "recent", "tasks"],
                    isNew: true,
                    sample: { Grid() },
                ),
            ],
            to: .shell, table: "ShellModule")
    }
}
