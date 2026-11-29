import ControlsModule
import RsUI
import WinUI

public final class DialogsAndFlyoutsModule: @MainActor Module {
    public let id = "dialogsandflyouts"

    public init() {
        ControlRegistry.shared.add(
            [
                ControlItem(id: "ContentDialog", tags: ["modal", "popup dialog", "message box"], sample: { Grid() }),
                ControlItem(id: "Flyout", tags: ["popup", "contextual"], sample: { Grid() }),
                ControlItem(id: "Popup", tags: ["overlay", "temporary content"], isNew: true, sample: { Grid() }),
                ControlItem(id: "TeachingTip", tags: ["callout", "coachmark"], sample: { Grid() }),
            ],
            to: .dialogsAndFlyouts, table: "DialogsAndFlyoutsModule")
    }
}
