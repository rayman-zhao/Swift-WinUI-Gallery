import ControlsModule
import RsUI
import WinUI

public final class MotionModule: @MainActor Module {
    public let id = "motion"

    public init() {
        ControlRegistry.shared.add(
            [
                ControlItem(
                    id: "XamlCompInterop",
                    image: "AnimationInterop",
                    tags: ["composition", "Visual layer", "expression animation", "interop"],
                    sample: { Grid() },
                ),
                ControlItem(
                    id: "Composition",
                    image: "AnimationInterop",
                    tags: ["composition", "Visual layer", "ElementCompositionPreview", "transform", "clip"],
                    isNew: true,
                    sample: { Grid() },
                ),
                ControlItem(
                    id: "ConnectedAnimation",
                    tags: ["connected animation", "continuity", "page transition"],
                    sample: { Grid() },
                ),
                ControlItem(id: "EasingFunction", tags: ["animation curve", "velocity"], sample: { Grid() }),
                ControlItem(
                    id: "ImplicitTransition",
                    tags: ["implicit animation", "transition", "property animation"],
                    sample: { Grid() },
                ),
                ControlItem(
                    id: "PageTransition",
                    tags: ["page transition", "navigation transition", "NavigationTransitionInfo"],
                    sample: { Grid() },
                ),
                ControlItem(
                    id: "ThemeTransition",
                    tags: ["theme transition", "entrance animation", "EntranceThemeTransition"],
                    sample: { Grid() },
                ),
                ControlItem(id: "ParallaxView", tags: ["scrolling effect"], sample: { Grid() }),
            ],
            to: .motion, table: "MotionModule")
    }
}
