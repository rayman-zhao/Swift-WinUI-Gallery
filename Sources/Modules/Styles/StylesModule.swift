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
                    isUpdated: true,
                    sample: { Grid() },
                ),
                ControlItem(
                    id: "AnimatedIcon",
                    tags: ["animated icon", "icon animation", "Lottie icon"],
                    sample: { Grid() },
                ),
                ControlItem(
                    id: "CompactSizing",
                    tags: ["density", "compact sizing"],
                    isUpdated: true,
                    sample: { Grid() },
                ),
                ControlItem(
                    id: "IconElement",
                    image: "Image",
                    tags: ["BitmapIcon", "FontIcon", "PathIcon", "SymbolIcon", "ImageIcon", "AnimatedIcon"],
                    sample: { Grid() },
                ),
                ControlItem(id: "Line", tags: ["stroke", "draw line"], sample: { Grid() }),
                ControlItem(
                    id: "Shape",
                    tags: ["shapes", "ellipse", "rectangle", "polygon", "path", "circle"],
                    sample: { Grid() },
                ),
                ControlItem(
                    id: "RadialGradientBrush",
                    image: "Canvas",
                    tags: ["gradient", "radial gradient", "brush"],
                    sample: { Grid() },
                ),
                ControlItem(
                    id: "SystemBackdrops",
                    image: "Acrylic",
                    tags: ["Mica", "Acrylic", "window material"],
                    sample: { Grid() },
                ),
                ControlItem(
                    id: "SystemBackdropElement",
                    image: "Acrylic",
                    tags: ["Mica", "Acrylic", "material"],
                    isNew: true,
                    sample: { Grid() },
                ),
                ControlItem(id: "ThemeShadow", tags: ["depth", "elevation"], isNew: true, sample: { Grid() }),
            ],
            to: .styles, table: "StylesModule")
    }
}
