import ControlsModule
import RsUI
import WinUI

public final class MediaModule: @MainActor Module {
    public let id = "media"

    public init() {
        ControlRegistry.shared.add(
            [
                ControlItem(
                    id: "AnimatedVisualPlayer",
                    tags: ["Lottie", "animation", "motion graphics"],
                    sample: { Grid() },
                ),
                ControlItem(
                    id: "CaptureElementPreview",
                    image: "CaptureElement",
                    tags: ["camera", "webcam"],
                    isNew: true,
                    sample: { Grid() },
                ),
                ControlItem(
                    id: "Chart",
                    tags: [
                        "chart",
                        "graph",
                        "plot",
                        "data visualization",
                        "line chart",
                        "bar chart",
                        "area chart",
                        "time series",
                        "axis",
                        "legend",
                        "analytics",
                        "dashboard",
                        "KPI",
                    ],
                    isExperimental: true,
                    sample: { Grid() },
                ),
                ControlItem(id: "Image", tags: ["picture", "BitmapImage", "photo"], sample: { Grid() }),
                ControlItem(
                    id: "InkCanvas",
                    image: "InkToolbar",
                    tags: ["inking", "drawing", "InkToolbar", "pen", "stylus"],
                    isNew: true,
                    isExperimental: true,
                    sample: { Grid() },
                ),
                ControlItem(id: "MapControl", tags: ["maps", "geography", "location"], sample: { Grid() }),
                ControlItem(
                    id: "MediaPlayerElement",
                    tags: ["video", "media player", "audio", "playback"],
                    sample: { Grid() },
                ),
                ControlItem(id: "PersonPicture", tags: ["avatar", "contact photo"], sample: { Grid() }),
                ControlItem(id: "Sound", tags: ["audio", "UI sound", "ElementSoundPlayer"], sample: { Grid() }),
                ControlItem(
                    id: "WebView2",
                    image: "WebView",
                    tags: ["browser", "HTML", "Edge", "web content"],
                    sample: { Grid() },
                ),
            ],
            to: .media, table: "MediaModule")
    }
}
