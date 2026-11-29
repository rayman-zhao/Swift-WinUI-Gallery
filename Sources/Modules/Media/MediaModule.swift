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
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement"],
                    docs: [
                        (title: "AnimatedVisualPlayer - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.animatedvisualplayer"),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/animated-visual-player"),
                        (title: "Full Samples", url: "ms-windows-store://pdp/?productid=9N3J5TG8FF7F"),
                        (title: "Tutorials", url: "https://learn.microsoft.com/windows/communitytoolkit/animations/lottie#tutorials"),
                        (title: "Lottie Overview", url: "https://learn.microsoft.com/windows/communitytoolkit/animations/lottie"),
                        (title: "Lottie Windows - GitHub", url: "https://github.com/CommunityToolkit/Lottie-Windows"),
                    ],
                    sourcePath: "/AnimatedVisualPlayer",
                    sample: { Grid() },
                ),
                ControlItem(
                    id: "CaptureElementPreview",
                    image: "CaptureElement",
                    tags: ["camera", "webcam"],
                    docs: [
                        (title: "MediaCapture - API", url: "https://learn.microsoft.com/uwp/api/windows.media.capture.mediacapture"),
                        (title: "Camera preview in WinUI 3", url: "https://learn.microsoft.com/windows/apps/develop/camera/camera-quickstart-winui3"),
                    ],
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
                    apiNamespace: "Microsoft.UI.Xaml.Controls.Charts",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement", "Control"],
                    docs: [
                        (title: "Chart - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.charts.chart"),
                        (title: "Microsoft.UI.Xaml.Controls.Charts namespace", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.charts"),
                    ],
                    sourcePath: "/Chart",
                    isExperimental: true,
                    sample: { Grid() },
                ),
                ControlItem(
                    id: "Image",
                    tags: ["picture", "BitmapImage", "photo"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement"],
                    docs: [
                        (title: "Image - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.image"),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/images-imagebrushes"),
                    ],
                    sample: { Grid() },
                ),
                ControlItem(
                    id: "InkCanvas",
                    image: "InkToolbar",
                    tags: ["inking", "drawing", "InkToolbar", "pen", "stylus"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    docs: [
                        (title: "InkCanvas - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.inkcanvas"),
                        (title: "InkToolbar - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.inktoolbar"),
                        (title: "Inking controls overview", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/ink-controls"),
                    ],
                    isNew: true,
                    isExperimental: true,
                    sample: { Grid() },
                ),
                ControlItem(
                    id: "MapControl",
                    tags: ["maps", "geography", "location"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement", "Control"],
                    docs: [
                        (title: "MapControl - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.mapcontrol"),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/map-control"),
                    ],
                    sample: { Grid() },
                ),
                ControlItem(
                    id: "MediaPlayerElement",
                    tags: ["video", "media player", "audio", "playback"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement", "Control"],
                    docs: [
                        (title: "MediaPlayerElement - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.MediaPlayerElement"),
                        (title: "Media Playback", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/media-playback"),
                    ],
                    sourcePath: "/CommonStyles/MediaTransportControls_themeresources.xaml",
                    sample: { Grid() },
                ),
                ControlItem(
                    id: "PersonPicture",
                    tags: ["avatar", "contact photo"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement", "Control"],
                    docs: [
                        (title: "PersonPicture - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.Controls.PersonPicture"),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/person-picture"),
                    ],
                    sourcePath: "/PersonPicture",
                    sample: { Grid() },
                ),
                ControlItem(
                    id: "Sound",
                    tags: ["audio", "UI sound", "ElementSoundPlayer"],
                    apiNamespace: "Microsoft.UI.Xaml",
                    docs: [
                        (title: "Sound - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.elementsoundplayer"),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/sound"),
                    ],
                    sample: { Grid() },
                ),
                ControlItem(
                    id: "WebView2",
                    image: "WebView",
                    tags: ["browser", "HTML", "Edge", "web content"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement"],
                    docs: [
                        (title: "WebView2 - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.webview2"),
                        (title: "WebView2 control", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/webview2"),
                        (title: "Guidelines", url: "https://learn.microsoft.com/microsoft-edge/webview2/get-started/winui"),
                        (title: "Examples", url: "https://github.com/MicrosoftEdge/WebView2Samples"),
                    ],
                    sourcePath: "/WebView2",
                    sample: { Grid() },
                ),
            ],
            to: .media, table: "MediaModule")
    }
}
