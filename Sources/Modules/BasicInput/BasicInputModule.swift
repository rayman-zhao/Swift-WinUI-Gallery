import ControlsModule
import RsUI
import WinUI

public final class BasicInputModule: @MainActor Module {
    public let id = "basicinput"

    public init() {
        ControlRegistry.shared.add(
            [
                ControlItem(id: "Button", tags: ["click", "push button", "command"], sample: { Grid() }),
                ControlItem(id: "DropDownButton", tags: ["flyout button", "menu button"], sample: { Grid() }),
                ControlItem(id: "HyperlinkButton", tags: ["URL", "navigate"], sample: { Grid() }),
                ControlItem(id: "RepeatButton", tags: ["hold button"], sample: { Grid() }),
                ControlItem(id: "ToggleButton", tags: ["on off"], sample: { Grid() }),
                ControlItem(id: "SplitButton", tags: ["split", "dropdown button"], sample: { Grid() }),
                ControlItem(id: "ToggleSplitButton", tags: ["toggle split", "dropdown toggle"], sample: { Grid() }),
                ControlItem(
                    id: "CheckBox",
                    image: "Checkbox",
                    tags: ["tick", "three state", "checkmark"],
                    sample: { Grid() },
                ),
                ControlItem(
                    id: "ColorPicker",
                    tags: ["color spectrum", "color wheel", "RGB", "hex"],
                    sample: { Grid() },
                ),
                ControlItem(id: "ComboBox", tags: ["dropdown", "select", "picker"], sample: { Grid() }),
                ControlItem(
                    id: "RadioButton",
                    tags: ["RadioButtons", "single selection", "option"],
                    sample: { Grid() },
                ),
                ControlItem(id: "RatingControl", tags: ["stars", "review"], sample: { Grid() }),
                ControlItem(id: "Slider", tags: ["range", "track", "Thumb"], sample: { Grid() }),
                ControlItem(id: "ToggleSwitch", tags: ["on off"], sample: { Grid() }),
            ],
            to: .basicInput, table: "BasicInputModule")
    }
}
