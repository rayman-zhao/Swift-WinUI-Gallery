import ControlsModule
import RsUI
import WinUI

func tr(_ keyAndValue: String) -> String {
    App.context.tr(keyAndValue, table: "StylesModule")
}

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
                    sampleSource: "Samples/AcrylicSample.swift",
                    isUpdated: true,
                    examples: AcrylicSample.examples,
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
                    sampleSource: "Samples/AnimatedIconSample.swift",
                    examples: AnimatedIconSample.examples,
                ),
                ControlItem(
                    id: "CompactSizing",
                    tags: ["density", "compact sizing"],
                    docs: [
                        (title: "Compact sizing", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/compact-sizing")
                    ],
                    sampleSource: "Samples/CompactSizingSample.swift",
                    isUpdated: true,
                    examples: CompactSizingSample.examples,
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
                    sampleSource: "Samples/IconElementSample.swift",
                    examples: IconElementSample.examples,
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
                    sampleSource: "Samples/LineSample.swift",
                    examples: LineSample.examples,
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
                    sampleSource: "Samples/ShapeSample.swift",
                    examples: ShapeSample.examples,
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
                    sampleSource: "Samples/RadialGradientBrushSample.swift",
                    examples: RadialGradientBrushSample.examples,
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
                    sampleSource: "Samples/SystemBackdropsSample.swift",
                    examples: SystemBackdropsSample.examples,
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
                    sampleSource: "Samples/SystemBackdropElementSample.swift",
                    isNew: true,
                    examples: SystemBackdropElementSample.examples,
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
                    sampleSource: "Samples/ThemeShadowSample.swift",
                    isNew: true,
                    examples: ThemeShadowSample.examples,
                ),
            ],
            to: .styles, table: "StylesModule")
    }
}
