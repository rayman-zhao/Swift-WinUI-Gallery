import ControlsModule
import RsUI
import WinUI

public final class DesignModule: @MainActor Module {
    public let id = "design"

    public init() {
        ControlRegistry.shared.add(
            [
                ControlItem(
                    id: "Color",
                    image: "ColorPaletteResources",
                    tags: ["palette", "brush", "accent color", "theme color"],
                    sample: { Grid() },
                ),
                ControlItem(id: "Geometry", image: "Shape", tags: ["path", "vector", "figures"], sample: { Grid() }),
                ControlItem(
                    id: "Iconography",
                    image: "IconElement",
                    tags: ["icons", "glyph", "Segoe Fluent Icons", "FontIcon", "SymbolIcon", "icon font"],
                    isUpdated: true,
                    sample: { Grid() },
                ),
                ControlItem(
                    id: "Spacing",
                    image: "CompactSizing",
                    tags: ["margin", "padding", "layout spacing"],
                    sample: { Grid() },
                ),
                ControlItem(
                    id: "Typography",
                    image: "TextBlock",
                    tags: ["font", "text style", "TitleTextBlockStyle", "BodyTextBlockStyle", "font size"],
                    sample: { Grid() },
                ),
            ],
            to: .design, table: "DesignModule")
    }
}
