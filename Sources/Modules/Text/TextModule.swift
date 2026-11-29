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
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: [
                        "Object",
                        "DependencyObject",
                        "UIElement",
                        "FrameworkElement",
                        "Control",
                        "ItemsControl",
                    ],
                    docs: [
                        (title: "AutoSuggestBox - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.autosuggestbox"),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/auto-suggest-box"),
                    ],
                    sourcePath: "/AutoSuggestBox",
                    sample: { Grid() },
                ),
                ControlItem(
                    id: "NumberBox",
                    tags: ["numeric input", "spinner", "calculator"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement", "Control"],
                    docs: [
                        (title: "NumberBox - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.numberbox"),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/number-box"),
                    ],
                    sourcePath: "/NumberBox",
                    sample: { Grid() },
                ),
                ControlItem(
                    id: "PasswordBox",
                    tags: ["secure input", "reveal"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement", "Control"],
                    docs: [
                        (title: "PasswordBox - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.passwordbox"),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/text-controls"),
                    ],
                    sourcePath: "/CommonStyles/PasswordBox_themeresources.xaml",
                    sample: { Grid() },
                ),
                ControlItem(
                    id: "RichEditBox",
                    tags: ["rich text editor", "RTF", "formatted text", "editor"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement", "Control"],
                    docs: [
                        (title: "RichEditBox - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.richeditbox"),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/text-controls"),
                    ],
                    sourcePath: "/CommonStyles/RichEditBox_themeresources.xaml",
                    isUpdated: true,
                    sample: { Grid() },
                ),
                ControlItem(
                    id: "RichTextBlock",
                    tags: ["rich text", "formatted text", "inline content"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement"],
                    docs: [
                        (title: "RichTextBlock - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.richtextblock"),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/text-controls"),
                    ],
                    sample: { Grid() },
                ),
                ControlItem(
                    id: "TextBlock",
                    tags: ["label", "display text"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement"],
                    docs: [
                        (title: "TextBlock - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.textblock"),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/text-controls"),
                    ],
                    sourcePath: "/CommonStyles/TextBlock_themeresources.xaml",
                    sample: { Grid() },
                ),
                ControlItem(
                    id: "TextBox",
                    tags: ["text input", "input field", "text field"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement", "Control"],
                    docs: [
                        (title: "TextBox - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.textbox"),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/text-controls"),
                    ],
                    sourcePath: "/CommonStyles/TextBox_themeresources.xaml",
                    sample: { Grid() },
                ),
            ],
            to: .text, table: "TextModule")
    }
}
