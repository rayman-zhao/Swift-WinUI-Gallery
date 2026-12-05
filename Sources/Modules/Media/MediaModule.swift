import ControlsModule
import RsUI
import WinUI

func tr(_ keyAndValue: String) -> String {
    App.context.tr(keyAndValue, table: "MediaModule")
}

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
                        (
                            title: "AnimatedVisualPlayer - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.animatedvisualplayer"
                        ),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/animated-visual-player"),
                        (title: "Full Samples", url: "ms-windows-store://pdp/?productid=9N3J5TG8FF7F"),
                        (title: "Tutorials", url: "https://learn.microsoft.com/windows/communitytoolkit/animations/lottie#tutorials"),
                        (title: "Lottie Overview", url: "https://learn.microsoft.com/windows/communitytoolkit/animations/lottie"),
                        (title: "Lottie Windows - GitHub", url: "https://github.com/CommunityToolkit/Lottie-Windows"),
                    ],
                    sourcePath: "/AnimatedVisualPlayer",
                    sampleSource: "Samples/AnimatedVisualPlayerSample.swift",
                    examples: AnimatedVisualPlayerSample.examples,
                ),
                ControlItem(
                    id: "CaptureElementPreview",
                    image: "CaptureElement",
                    tags: ["camera", "webcam"],
                    docs: [
                        (title: "MediaCapture - API", url: "https://learn.microsoft.com/uwp/api/windows.media.capture.mediacapture"),
                        (title: "Camera preview in WinUI 3", url: "https://learn.microsoft.com/windows/apps/develop/camera/camera-quickstart-winui3"),
                    ],
                    sampleSource: "Samples/CaptureElementPreviewSample.swift",
                    isNew: true,
                    examples: CaptureElementPreviewSample.examples,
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
                    sampleSource: "Samples/ImageSample.swift",
                    examples: ImageSample.examples,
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
                    sampleSource: "Samples/MapControlSample.swift",
                    examples: MapControlSample.examples,
                ),
                ControlItem(
                    id: "MediaPlayerElement",
                    tags: ["video", "media player", "audio", "playback"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement", "Control"],
                    docs: [
                        (
                            title: "MediaPlayerElement - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.MediaPlayerElement"
                        ),
                        (title: "Media Playback", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/media-playback"),
                    ],
                    sourcePath: "/CommonStyles/MediaTransportControls_themeresources.xaml",
                    sampleSource: "Samples/MediaPlayerElementSample.swift",
                    examples: MediaPlayerElementSample.examples,
                ),
                ControlItem(
                    id: "PersonPicture",
                    tags: ["avatar", "contact photo"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement", "Control"],
                    docs: [
                        (
                            title: "PersonPicture - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.Controls.PersonPicture"
                        ),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/person-picture"),
                    ],
                    sourcePath: "/PersonPicture",
                    sampleSource: "Samples/PersonPictureSample.swift",
                    examples: PersonPictureSample.examples,
                ),
                ControlItem(
                    id: "Sound",
                    tags: ["audio", "UI sound", "ElementSoundPlayer"],
                    apiNamespace: "Microsoft.UI.Xaml",
                    docs: [
                        (title: "Sound - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.elementsoundplayer"),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/sound"),
                    ],
                    sampleSource: "Samples/SoundSample.swift",
                    examples: SoundSample.examples,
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
                    sampleSource: "Samples/WebView2Sample.swift",
                    examples: WebView2Sample.examples,
                ),
                // TODO: 上游 Media 分组里的 Chart 和 InkCanvas 是实验性 API（IsExperimental），稳定版 WinAppSDK 提供后再加
            ],
            to: .media, table: "MediaModule")
    }
}
