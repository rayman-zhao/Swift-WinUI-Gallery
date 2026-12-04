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
                    docs: [
                        (title: "Accessibility overview", url: "https://learn.microsoft.com/windows/apps/design/accessibility/accessibility-overview"),
                        (
                            title: "Automation Properties - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.automation.automationproperties"
                        ),
                    ],
                    examples: { _ in [] },
                ),
                ControlItem(
                    id: "AccessibilityKeyboard",
                    image: "Accessibility",
                    tags: ["keyboard", "tab navigation", "access keys", "focus", "accessibility"],
                    docs: [
                        (title: "Accessibility overview", url: "https://learn.microsoft.com/windows/apps/design/accessibility/accessibility-overview"),
                        (title: "Keyboard accessibility", url: "https://learn.microsoft.com/windows/apps/design/accessibility/keyboard-accessibility"),
                        (title: "Keyboard interactions", url: "https://learn.microsoft.com/windows/apps/develop/input/keyboard-interactions"),
                        (title: "Access keys", url: "https://learn.microsoft.com/windows/apps/develop/input/access-keys"),
                        (title: "Keyboard accelerators", url: "https://learn.microsoft.com/windows/apps/develop/input/keyboard-accelerators"),
                        (
                            title: "Focus navigation for keyboard, gamepad, remote control, and accessibility tools",
                            url: "https://learn.microsoft.com/windows/apps/develop/input/focus-navigation"
                        ),
                        (
                            title: "Automation Properties - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.automation.automationproperties"
                        ),
                    ],
                    examples: { _ in [] },
                ),
                ControlItem(
                    id: "AccessibilityScreenReader",
                    image: "Accessibility",
                    tags: ["Narrator", "AutomationProperties", "assistive technology", "accessibility"],
                    docs: [
                        (title: "Accessibility overview", url: "https://learn.microsoft.com/windows/apps/design/accessibility/accessibility-overview"),
                        (
                            title: "Expose basic accessibility information",
                            url: "https://learn.microsoft.com/windows/apps/design/accessibility/basic-accessibility-information"
                        ),
                        (title: "Landmarks and Headings", url: "https://learn.microsoft.com/windows/apps/design/accessibility/landmarks-and-headings"),
                        (
                            title: "Accessible text requirements",
                            url: "https://learn.microsoft.com/windows/apps/design/accessibility/accessible-text-requirements"
                        ),
                        (
                            title: "Complete guide to Narrator",
                            url: "https://support.microsoft.com/windows/complete-guide-to-narrator-e4397a0d-ef4f-b386-d8ae-c172f109bdb1"
                        ),
                    ],
                    examples: { _ in [] },
                ),
            ],
            to: .accessibility, table: "AccessibilityModule")
    }
}
