import ControlsModule
import RsUI
import WinUI

func tr(_ keyAndValue: String) -> String {
    App.context.tr(keyAndValue, table: "MenusAndToolbarsModule")
}

public final class MenusAndToolbarsModule: @MainActor Module {
    public let id = "menusandtoolbars"

    public init() {
        ControlRegistry.shared.add(
            [
                ControlItem(
                    id: "AppBarButton",
                    tags: ["toolbar button", "command button"],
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
                            title: "AppBarButton - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.appbarbutton"
                        ),
                        (title: "SymbolIcon - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.symbolicon"),
                        (title: "FontIcon - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.fonticon"),
                        (title: "BitmapIcon - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.bitmapicon"),
                        (title: "PathIcon - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.pathicon"),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/command-bar"),
                    ],
                    sourcePath: "/CommonStyles/AppBarButton_themeresources.xaml",
                    sampleSource: "Samples/AppBarButtonSample.swift",
                    examples: AppBarButtonSample.examples,
                ),
                ControlItem(
                    id: "AppBarSeparator",
                    tags: ["divider"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement", "Control"],
                    docs: [
                        (
                            title: "AppBarSeparator - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.appbarseparator"
                        ),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/command-bar"),
                    ],
                    sourcePath: "/CommonStyles/AppBarSeparator_themeresources.xaml",
                    sampleSource: "Samples/AppBarSeparatorSample.swift",
                    examples: AppBarSeparatorSample.examples,
                ),
                ControlItem(
                    id: "AppBarToggleButton",
                    tags: ["toolbar toggle", "command toggle"],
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
                            title: "AppBarToggleButton - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.appbartogglebutton"
                        ),
                        (title: "SymbolIcon - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.symbolicon"),
                        (title: "FontIcon - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.fonticon"),
                        (title: "BitmapIcon - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.bitmapicon"),
                        (title: "PathIcon - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.pathicon"),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/command-bar"),
                    ],
                    sourcePath: "/CommonStyles/AppBarToggleButton_themeresources.xaml",
                    sampleSource: "Samples/AppBarToggleButtonSample.swift",
                    examples: AppBarToggleButtonSample.examples,
                ),
                ControlItem(
                    id: "CommandBar",
                    tags: ["toolbar", "commands", "app bar"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: [
                        "Object",
                        "DependencyObject",
                        "UIElement",
                        "FrameworkElement",
                        "Control",
                        "ContentControl",
                        "AppBar",
                    ],
                    docs: [
                        (title: "CommandBar - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.commandbar"),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/command-bar"),
                    ],
                    sourcePath: "/CommonStyles/CommandBar_themeresources.xaml",
                    sampleSource: "Samples/CommandBarSample.swift",
                    examples: CommandBarSample.examples,
                ),
                ControlItem(
                    id: "CommandBarFlyout",
                    tags: ["context menu", "toolbar flyout", "commands"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: ["Object", "DependencyObject", "FlyoutBase"],
                    docs: [
                        (
                            title: "CommandBarFlyout - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.commandbarflyout"
                        ),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/command-bar-flyout"),
                    ],
                    sourcePath: "/MenuBar",
                    sampleSource: "Samples/CommandBarFlyoutSample.swift",
                    examples: CommandBarFlyoutSample.examples,
                ),
                ControlItem(
                    id: "MenuBar",
                    tags: ["MenuBarItem", "application menu"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement", "Control"],
                    docs: [
                        (title: "MenuBar - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.Controls.MenuBar"),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/menus"),
                    ],
                    sourcePath: "/MenuBar",
                    sampleSource: "Samples/MenuBarSample.swift",
                    examples: MenuBarSample.examples,
                ),
                ControlItem(
                    id: "MenuFlyout",
                    tags: ["context menu", "right click menu", "MenuFlyoutItem", "dropdown menu"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: ["Object", "DependencyObject", "FlyoutBase"],
                    docs: [
                        (title: "MenuFlyout - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.menuflyout"),
                        (
                            title: "MenuFlyoutItem - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.menuflyoutitem"
                        ),
                        (
                            title: "MenuFlyoutSubItem - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.menuflyoutsubitem"
                        ),
                        (
                            title: "MenuFlyoutSeparator - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.menuflyoutseparator"
                        ),
                        (
                            title: "ToggleMenuFlyoutItem - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.togglemenuflyoutitem"
                        ),
                        (
                            title: "RadioMenuFlyoutItem - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.radiomenuflyoutitem"
                        ),
                        (
                            title: "SplitMenuFlyoutItem - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.splitmenuflyoutitem"
                        ),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/menus"),
                        (title: "Add a split menu item", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/menus#add-a-split-menu-item"),
                    ],
                    sourcePath: "/CommonStyles/MenuFlyout_themeresources.xaml",
                    sampleSource: "Samples/MenuFlyoutSample.swift",
                    examples: MenuFlyoutSample.examples,
                ),
                ControlItem(
                    id: "SwipeControl",
                    tags: ["SwipeItem", "gesture"],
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
                            title: "SwipeControl - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.swipecontrol"
                        ),
                        (title: "SwipeItems - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.swipeitems"),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/swipe"),
                        (title: "Gesture Actions", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/collection-commanding"),
                    ],
                    sampleSource: "Samples/SwipeControlSample.swift",
                    examples: SwipeControlSample.examples,
                ),
                ControlItem(
                    id: "StandardUICommand",
                    image: "AppBarSeparator",
                    tags: ["standard command"],
                    apiNamespace: "Microsoft.UI.Xaml.Input",
                    baseClasses: ["Object", "DependencyObject", "XamlUICommand"],
                    docs: [
                        (
                            title: "Guidelines",
                            url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/commanding#command-experiences-using-the-standarduicommand-class"
                        ),
                        (
                            title: "StandardUICommand - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.input.standarduicommand"
                        ),
                    ],
                    sampleSource: "Samples/StandardUICommandSample.swift",
                    examples: StandardUICommandSample.examples,
                ),
                ControlItem(
                    id: "XamlUICommand",
                    image: "AppBarSeparator",
                    apiNamespace: "Microsoft.UI.Xaml.Input",
                    baseClasses: ["Object", "DependencyObject"],
                    docs: [
                        (
                            title: "Guidelines",
                            url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/commanding#command-experiences-using-the-xamluicommand-class"
                        ),
                        (
                            title: "XamlUICommand - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.input.xamluicommand"
                        ),
                    ],
                    sampleSource: "Samples/XamlUICommandSample.swift",
                    examples: XamlUICommandSample.examples,
                ),
            ],
            to: .menusAndToolbars, table: "MenusAndToolbarsModule")
    }
}
