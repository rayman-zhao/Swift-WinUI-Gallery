import ControlsModule
import RsUI
import WinUI

public final class StylesModule: @MainActor Module {
    public let id = "styles"

    public init() {
        ControlRegistry.shared.add(
            [
                ControlItem(
                    id: "Acrylic",
                    tags: ["acrylic", "material", "translucent", "blur", "AcrylicBrush"],
                    apiNamespace: "Microsoft.UI.Xaml.Media",
                    docs: [
                        (
                            title: "AcrylicBrush - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.media.acrylicbrush"
                        ),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/design/style/acrylic"),
                    ],
                    sourcePath: "/Materials/Acrylic",
                    isUpdated: true,
                    examples: { _ in [] },
                ),
                ControlItem(
                    id: "AnimatedIcon",
                    tags: ["animated icon", "icon animation", "Lottie icon"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement", "IconElement"],
                    docs: [
                        (
                            title: "AnimatedIcon - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.animatedicon"
                        ),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/animated-icon"),
                        (title: "Lottie Overview", url: "https://learn.microsoft.com/windows/communitytoolkit/animations/lottie"),
                        (
                            title: "AnimatedVisualPlayer - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.animatedvisualplayer"
                        ),
                    ],
                    sourcePath: "/AnimatedIcon",
                    examples: { _ in [] },
                ),
                ControlItem(
                    id: "CompactSizing",
                    tags: ["density", "compact sizing"],
                    docs: [
                        (title: "Compact sizing", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/compact-sizing")
                    ],
                    isUpdated: true,
                    examples: { _ in [] },
                ),
                ControlItem(
                    id: "IconElement",
                    image: "Image",
                    tags: ["BitmapIcon", "FontIcon", "PathIcon", "SymbolIcon", "ImageIcon", "AnimatedIcon"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement"],
                    docs: [
                        (title: "BitmapIcon - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.bitmapicon"),
                        (title: "FontIcon - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.fonticon"),
                        (title: "ImageIcon - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.imageicon"),
                        (title: "PathIcon - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.pathicon"),
                        (title: "SymbolIcon - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.symbolicon"),
                        (title: "Icon Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/icons"),
                    ],
                    sourcePath: "/ImageIcon",
                    examples: { _ in [] },
                ),
                ControlItem(
                    id: "Line",
                    tags: ["stroke", "draw line"],
                    apiNamespace: "Microsoft.UI.Xaml.Shapes",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement", "Shape"],
                    docs: [
                        (title: "Lines - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.shapes"),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/shapes"),
                    ],
                    examples: { _ in [] },
                ),
                ControlItem(
                    id: "Shape",
                    tags: ["shapes", "ellipse", "rectangle", "polygon", "path", "circle"],
                    apiNamespace: "Microsoft.UI.Xaml.Shapes",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement"],
                    docs: [
                        (title: "Shapes - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.shapes"),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/shapes"),
                    ],
                    examples: { _ in [] },
                ),
                ControlItem(
                    id: "RadialGradientBrush",
                    image: "Canvas",
                    tags: ["gradient", "radial gradient", "brush"],
                    apiNamespace: "Microsoft.UI.Xaml.Media",
                    baseClasses: ["Object", "DependencyObject", "Brush", "XamlCompositionBrushBase"],
                    docs: [
                        (
                            title: "RadialGradientBrush - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.media.RadialGradientBrush"
                        ),
                        (title: "XAML brushes", url: "https://learn.microsoft.com/windows/apps/develop/platform/xaml/brushes"),
                    ],
                    examples: { _ in [] },
                ),
                ControlItem(
                    id: "SystemBackdrops",
                    image: "Acrylic",
                    tags: ["Mica", "Acrylic", "window material"],
                    apiNamespace: "Microsoft.UI.Composition.SystemBackdrops",
                    baseClasses: ["Object", "DependencyObject"],
                    docs: [
                        (
                            title: "SystemBackdrop - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.media.systembackdrop"
                        ),
                        (
                            title: "MicaBackdrop - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.media.micabackdrop"
                        ),
                        (
                            title: "DesktopAcrylicBackdrop - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.media.desktopacrylicbackdrop"
                        ),
                        (
                            title: "MicaController - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.composition.systembackdrops.micacontroller"
                        ),
                        (
                            title: "DesktopAcrylicController - API",
                            url:
                                "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.composition.systembackdrops.desktopacryliccontroller"
                        ),
                        (title: "System backdrops", url: "https://learn.microsoft.com/windows/apps/develop/ui/system-backdrops"),
                    ],
                    sourcePath: "/Materials",
                    examples: { _ in [] },
                ),
                ControlItem(
                    id: "SystemBackdropElement",
                    image: "Acrylic",
                    tags: ["Mica", "Acrylic", "material"],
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
                            title: "SystemBackdropElement - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.systembackdropelement"
                        ),
                        (
                            title: "Apply a system backdrop to any XAML element",
                            url: "https://learn.microsoft.com/windows/apps/develop/ui/system-backdrops#apply-a-system-backdrop-to-any-xaml-element"
                        ),
                    ],
                    isNew: true,
                    examples: { _ in [] },
                ),
                ControlItem(
                    id: "ThemeShadow",
                    tags: ["depth", "elevation"],
                    apiNamespace: "Microsoft.UI.Xaml.Media",
                    baseClasses: ["Object", "DependencyObject", "Shadow"],
                    docs: [
                        (title: "Z-depth and shadow design guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/shadows"),
                        (
                            title: "ThemeShadow - API",
                            url: "https://learn.microsoft.com/en-us/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.media.themeshadow"
                        ),
                    ],
                    isNew: true,
                    examples: { _ in [] },
                ),
            ],
            to: .styles, table: "StylesModule")
    }
}
