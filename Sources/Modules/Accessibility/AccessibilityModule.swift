import ControlsModule
import RsUI
import WinUI

public final class AccessibilityModule: @MainActor Module {
    public let id = "accessibility"

    public init() {
        ControlRegistry.shared.add(
            [
                ControlItem(
                    id: "AccessibilityColorContrast",
                    image: "Accessibility",
                    tags: ["high contrast", "WCAG", "accessibility"],
                    sample: { Grid() },
                ),
                ControlItem(
                    id: "AccessibilityKeyboard",
                    image: "Accessibility",
                    tags: ["keyboard", "tab navigation", "access keys", "focus", "accessibility"],
                    sample: { Grid() },
                ),
                ControlItem(
                    id: "AccessibilityScreenReader",
                    image: "Accessibility",
                    tags: ["Narrator", "AutomationProperties", "assistive technology", "accessibility"],
                    sample: { Grid() },
                ),
            ],
            to: .accessibility, table: "AccessibilityModule")
    }
}
