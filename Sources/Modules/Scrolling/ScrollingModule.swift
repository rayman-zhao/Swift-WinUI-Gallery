import ControlsModule
import RsUI
import WinUI

public final class ScrollingModule: @MainActor Module {
    public let id = "scrolling"

    public init() {
        ControlRegistry.shared.add(
            [
                ControlItem(id: "AnnotatedScrollBar", tags: ["annotated scroll", "navigation"], sample: { Grid() }),
                ControlItem(id: "PipsPager", tags: ["pagination", "dots"], sample: { Grid() }),
                ControlItem(
                    id: "PagerControl",
                    tags: ["pagination", "pages", "navigation"],
                    isExperimental: true,
                    sample: { Grid() },
                ),
                ControlItem(id: "ScrollView", tags: ["pan", "zoom", "scrolling"], sample: { Grid() }),
                ControlItem(id: "ScrollViewer", tags: ["pan", "zoom", "scrolling"], sample: { Grid() }),
                ControlItem(id: "SemanticZoom", tags: ["semantic zoom", "grouped view"], sample: { Grid() }),
            ],
            to: .scrolling, table: "ScrollingModule")
    }
}
