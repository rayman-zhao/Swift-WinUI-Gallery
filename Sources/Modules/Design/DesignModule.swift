import ControlsModule
import RsUI
import WinUI

func tr(_ keyAndValue: String) -> String {
    App.context.tr(keyAndValue, table: "DesignModule")
}

public final class DesignModule: @MainActor Module {
    public let id = "design"

    public init() {
        ControlRegistry.shared.add(
            [
                ControlItem(
                    id: "Color",
                    image: "ColorPaletteResources",
                    tags: ["palette", "brush", "accent color", "theme color"],
                    docs: [
                        (title: "Colors in Windows 11", url: "https://learn.microsoft.com/windows/apps/design/signature-experiences/color"),
                        (title: "Windows UI Kit (Figma)", url: "https://aka.ms/WinUI/3.0-figma-toolkit"),
                        (
                            title: "WinUI Theme Resources (GitHub)",
                            url: "https://github.com/microsoft/microsoft-ui-xaml/blob/main/controls/dev/CommonStyles/Common_themeresources_any.xaml"
                        ),
                    ],
                    sampleSource: "Samples/ColorSample.swift",
                    examples: ColorSample.examples,
                ),
                ControlItem(
                    id: "Geometry",
                    image: "Shape",
                    tags: ["path", "vector", "figures"],
                    docs: [
                        (title: "Geometry in Windows 11", url: "https://learn.microsoft.com/windows/apps/design/signature-experiences/geometry"),
                        (
                            title: "WinUI Theme Resources (GitHub)",
                            url: "https://github.com/microsoft/microsoft-ui-xaml/blob/main/controls/dev/CommonStyles/Common_themeresources_any.xaml"
                        ),
                    ],
                    sampleSource: "Samples/GeometrySample.swift",
                    examples: GeometrySample.examples,
                ),
                ControlItem(
                    id: "Iconography",
                    image: "IconElement",
                    tags: ["icons", "glyph", "Segoe Fluent Icons", "FontIcon", "SymbolIcon", "icon font"],
                    docs: [
                        (title: "Iconography in Windows", url: "https://learn.microsoft.com/windows/apps/design/iconography#system-icons"),
                        (title: "Segoe Fluent Icons font", url: "https://learn.microsoft.com/windows/apps/design/iconography/segoe-fluent-icons-font"),
                        (title: "Segoe MDL2 Assets font", url: "https://learn.microsoft.com/windows/apps/design/iconography/segoe-ui-symbol-font"),
                    ],
                    sampleSource: "Samples/IconographySample.swift",
                    isUpdated: true,
                    examples: IconographySample.examples,
                ),
                ControlItem(
                    id: "Spacing",
                    image: "CompactSizing",
                    tags: ["margin", "padding", "layout spacing"],
                    docs: [
                        (title: "Content design basics", url: "https://learn.microsoft.com/windows/apps/design/basics/content-basics")
                    ],
                    sampleSource: "Samples/SpacingSample.swift",
                    examples: SpacingSample.examples,
                ),
                ControlItem(
                    id: "Typography",
                    image: "TextBlock",
                    tags: ["font", "text style", "TitleTextBlockStyle", "BodyTextBlockStyle", "font size"],
                    docs: [
                        (title: "Typography in Windows Apps", url: "https://learn.microsoft.com/windows/apps/design/signature-experiences/typography"),
                        (
                            title: "XAML theme resources",
                            url: "https://learn.microsoft.com/windows/apps/develop/platform/xaml/xaml-theme-resources#the-xaml-type-ramp"
                        ),
                    ],
                    sourcePath: "/CommonStyles/TextBlock_themeresources.xaml",
                    sampleSource: "Samples/TypographySample.swift",
                    examples: TypographySample.examples,
                ),
            ],
            to: .design, table: "DesignModule")
    }
}
