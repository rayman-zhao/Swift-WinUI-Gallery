import ControlsModule
import RsUI
import WinUI

func tr(_ keyAndValue: String) -> String {
    App.context.tr(keyAndValue, table: "BasicInputModule")
}

public final class BasicInputModule: @MainActor Module {
    public let id = "basicinput"

    public init() {
        ControlRegistry.shared.add(
            [
                ControlItem(
                    id: "Button",
                    tags: ["click", "push button", "command"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: [
                        "Object",
                        "DependencyObject",
                        "UIElement",
                        "FrameworkElement",
                        "Control",
                        "ContentControl",
                        "ButtonBase",
                    ],
                    docs: [
                        (title: "Button - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.button"),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/buttons"),
                    ],
                    sourcePath: "/CommonStyles/Button_themeresources.xaml",
                    sampleSource: "Samples/ButtonSample.swift",
                    examples: ButtonSample.examples,
                ),
                ControlItem(
                    id: "DropDownButton",
                    tags: ["flyout button", "menu button"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: [
                        "Object",
                        "DependencyObject",
                        "UIElement",
                        "FrameworkElement",
                        "Control",
                        "ContentControl",
                        "ButtonBase",
                        "Button",
                    ],
                    docs: [
                        (
                            title: "DropDownButton - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.dropdownbutton"
                        ),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/buttons"),
                    ],
                    sourcePath: "/DropDownButton",
                    sampleSource: "Samples/DropDownButtonSample.swift",
                    examples: DropDownButtonSample.examples,
                ),
                ControlItem(
                    id: "HyperlinkButton",
                    tags: ["URL", "navigate"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: [
                        "Object",
                        "DependencyObject",
                        "UIElement",
                        "FrameworkElement",
                        "Control",
                        "ContentControl",
                        "ButtonBase",
                    ],
                    docs: [
                        (
                            title: "HyperlinkButton - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.hyperlinkbutton"
                        ),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/hyperlinks"),
                    ],
                    sourcePath: "/CommonStyles/HyperlinkButton_themeresources.xaml",
                    sampleSource: "Samples/HyperlinkButtonSample.swift",
                    examples: HyperlinkButtonSample.examples,
                ),
                ControlItem(
                    id: "RepeatButton",
                    tags: ["hold button"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls.Primitives",
                    baseClasses: [
                        "Object",
                        "DependencyObject",
                        "UIElement",
                        "FrameworkElement",
                        "Control",
                        "ContentControl",
                        "ButtonBase",
                    ],
                    docs: [
                        (
                            title: "RepeatButton - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.primitives.repeatbutton"
                        ),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/buttons"),
                    ],
                    sourcePath: "/CommonStyles/RepeatButton_themeresources.xaml",
                    sampleSource: "Samples/RepeatButtonSample.swift",
                    examples: RepeatButtonSample.examples,
                ),
                ControlItem(
                    id: "ToggleButton",
                    tags: ["on off"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls.Primitives",
                    baseClasses: [
                        "Object",
                        "DependencyObject",
                        "UIElement",
                        "FrameworkElement",
                        "Control",
                        "ContentControl",
                        "ButtonBase",
                    ],
                    docs: [
                        (
                            title: "ToggleButton - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.primitives.togglebutton"
                        ),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/buttons"),
                    ],
                    sourcePath: "/CommonStyles/ToggleButton_themeresources.xaml",
                    sampleSource: "Samples/ToggleButtonSample.swift",
                    examples: ToggleButtonSample.examples,
                ),
                ControlItem(
                    id: "SplitButton",
                    tags: ["split", "dropdown button"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: [
                        "Object",
                        "DependencyObject",
                        "UIElement",
                        "FrameworkElement",
                        "Control",
                        "ContentControl",
                    ],
                    docs: [
                        (
                            title: "SplitButton - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.splitbutton"
                        ),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/buttons#create-a-split-button"),
                    ],
                    sourcePath: "/SplitButton",
                    sampleSource: "Samples/SplitButtonSample.swift",
                    examples: SplitButtonSample.examples,
                ),
                ControlItem(
                    id: "ToggleSplitButton",
                    tags: ["toggle split", "dropdown toggle"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: [
                        "Object",
                        "DependencyObject",
                        "UIElement",
                        "FrameworkElement",
                        "Control",
                        "ContentControl",
                        "SplitButton",
                    ],
                    docs: [
                        (
                            title: "ToggleSplitButton - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.togglesplitbutton"
                        ),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/buttons"),
                    ],
                    sourcePath: "/SplitButton",
                    sampleSource: "Samples/ToggleSplitButtonSample.swift",
                    examples: ToggleSplitButtonSample.examples,
                ),
                ControlItem(
                    id: "CheckBox",
                    image: "Checkbox",
                    tags: ["tick", "three state", "checkmark"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: [
                        "Object",
                        "DependencyObject",
                        "UIElement",
                        "FrameworkElement",
                        "Control",
                        "ContentControl",
                        "ButtonBase",
                        "ToggleButton",
                    ],
                    docs: [
                        (title: "CheckBox - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.checkbox"),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/checkbox"),
                    ],
                    sourcePath: "/CommonStyles/CheckBox_themeresources.xaml",
                    sampleSource: "Samples/CheckBoxSample.swift",
                    examples: CheckBoxSample.examples,
                ),
                ControlItem(
                    id: "ColorPicker",
                    tags: ["color spectrum", "color wheel", "RGB", "hex"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement", "Control"],
                    docs: [
                        (
                            title: "ColorPicker - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.Controls.ColorPicker"
                        ),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/color-picker"),
                    ],
                    sourcePath: "/ColorPicker",
                    sampleSource: "Samples/ColorPickerSample.swift",
                    examples: ColorPickerSample.examples,
                ),
                ControlItem(
                    id: "ComboBox",
                    tags: ["dropdown", "select", "picker"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: [
                        "Object",
                        "DependencyObject",
                        "UIElement",
                        "FrameworkElement",
                        "Control",
                        "ItemsControl",
                        "Selector",
                    ],
                    docs: [
                        (title: "ComboBox - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.combobox"),
                        (
                            title: "ComboBoxItem - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.comboboxitem"
                        ),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/combo-box"),
                    ],
                    sourcePath: "/ComboBox",
                    sampleSource: "Samples/ComboBoxSample.swift",
                    examples: ComboBoxSample.examples,
                ),
                ControlItem(
                    id: "RadioButton",
                    tags: ["RadioButtons", "single selection", "option"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: [
                        "Object",
                        "DependencyObject",
                        "UIElement",
                        "FrameworkElement",
                        "Control",
                        "ContentControl",
                        "ButtonBase",
                        "ToggleButton",
                    ],
                    docs: [
                        (
                            title: "RadioButton - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.radiobutton"
                        ),
                        (
                            title: "RadioButtons - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.radiobuttons"
                        ),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/radio-button"),
                    ],
                    sourcePath: "/CommonStyles/RadioButton_themeresources.xaml",
                    sampleSource: "Samples/RadioButtonSample.swift",
                    examples: RadioButtonSample.examples,
                ),
                ControlItem(
                    id: "RatingControl",
                    tags: ["stars", "review"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement", "Control"],
                    docs: [
                        (
                            title: "RatingControl - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.Controls.RatingControl"
                        ),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/rating"),
                    ],
                    sourcePath: "/RatingControl",
                    sampleSource: "Samples/RatingControlSample.swift",
                    examples: RatingControlSample.examples,
                ),
                ControlItem(
                    id: "Slider",
                    tags: ["range", "track", "Thumb"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: [
                        "Object",
                        "DependencyObject",
                        "UIElement",
                        "FrameworkElement",
                        "Control",
                        "RangeBase",
                    ],
                    docs: [
                        (title: "Slider - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.slider"),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/slider"),
                    ],
                    sourcePath: "/CommonStyles/Slider_themeresources.xaml",
                    sampleSource: "Samples/SliderSample.swift",
                    examples: SliderSample.examples,
                ),
                ControlItem(
                    id: "ToggleSwitch",
                    tags: ["on off"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement", "Control"],
                    docs: [
                        (
                            title: "ToggleSwitch - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.toggleswitch"
                        ),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/toggles"),
                    ],
                    sourcePath: "/CommonStyles/ToggleSwitch_themeresources.xaml",
                    sampleSource: "Samples/ToggleSwitchSample.swift",
                    examples: ToggleSwitchSample.examples,
                ),
            ],
            to: .basicInput, table: "BasicInputModule")
    }
}
