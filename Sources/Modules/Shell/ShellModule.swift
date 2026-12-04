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
                    apiNamespace: "Microsoft.Windows.Notifications",
                    baseClasses: ["Object"],
                    docs: [
                        (
                            title: "AppNotification - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.windows.appnotifications.appnotification"
                        ),
                        (
                            title: "AppNotificationManager - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.windows.appnotifications.appnotificationmanager"
                        ),
                        (
                            title: "AppNotificationBuilder - API",
                            url:
                                "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.windows.appnotifications.builder.appnotificationbuilder"
                        ),
                        (title: "Toast notifications", url: "https://learn.microsoft.com/windows/apps/develop/notifications/app-notifications/"),
                    ],
                    isNew: true,
                    examples: { _ in [] },
                ),
                ControlItem(
                    id: "BadgeNotificationManager",
                    image: "BadgeNotification",
                    tags: ["taskbar badge", "badge", "notification badge"],
                    apiNamespace: "Microsoft.Windows.BadgeNotifications",
                    baseClasses: ["Object"],
                    docs: [
                        (
                            title: "BadgeNotificationManager - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.windows.badgenotifications.badgenotificationmanager"
                        ),
                        (
                            title: "BadgeNotificationGlyph Enum",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.windows.badgenotifications.badgenotificationglyph"
                        ),
                        (
                            title: "Badge notifications",
                            url: "https://learn.microsoft.com/windows/apps/develop/notifications/badges#set-a-badge-in-a-windows-app-sdk-app"
                        ),
                    ],
                    isNew: true,
                    examples: { _ in [] },
                ),
                ControlItem(
                    id: "JumpList",
                    tags: ["jump list", "taskbar", "recent", "tasks"],
                    apiNamespace: "Windows.UI.StartScreen",
                    baseClasses: ["Object"],
                    docs: [
                        (title: "JumpList - API", url: "https://learn.microsoft.com/uwp/api/windows.ui.startscreen.jumplist"),
                        (title: "JumpListItem - API", url: "https://learn.microsoft.com/uwp/api/windows.ui.startscreen.jumplistitem"),
                        (title: "Jump lists", url: "https://learn.microsoft.com/windows/apps/develop/windows-integration/jump-list"),
                    ],
                    isNew: true,
                    examples: { _ in [] },
                ),
            ],
            to: .shell, table: "ShellModule")
    }
}
