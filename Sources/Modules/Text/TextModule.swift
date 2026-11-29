import ControlsModule
import RsUI
import WinUI

public final class TextModule: @MainActor Module {
    public let id = "text"

    public init() {
        ControlRegistry.shared.add(
            [
                ControlItem(
                    id: "AutoSuggestBox",
                    tags: ["search box", "autocomplete", "suggestions", "typeahead"],
                    sample: { Grid() },
                ),
                ControlItem(id: "NumberBox", tags: ["numeric input", "spinner", "calculator"], sample: { Grid() }),
                ControlItem(id: "PasswordBox", tags: ["secure input", "reveal"], sample: { Grid() }),
                ControlItem(
                    id: "RichEditBox",
                    tags: ["rich text editor", "RTF", "formatted text", "editor"],
                    isUpdated: true,
                    sample: { Grid() },
                ),
                ControlItem(
                    id: "RichTextBlock",
                    tags: ["rich text", "formatted text", "inline content"],
                    sample: { Grid() },
                ),
                ControlItem(id: "TextBlock", tags: ["label", "display text"], sample: { Grid() }),
                ControlItem(id: "TextBox", tags: ["text input", "input field", "text field"], sample: { Grid() }),
            ],
            to: .text, table: "TextModule")
    }
}
