import ControlsModule
import RsUI
import WinUI

func tr(_ keyAndValue: String) -> String {
    App.context.tr(keyAndValue, table: "MotionModule")
}

public final class MotionModule: @MainActor Module {
    public let id = "motion"

    public init() {
        ControlRegistry.shared.add(
            [
                ControlItem(
                    id: "XamlCompInterop",
                    image: "AnimationInterop",
                    tags: ["composition", "Visual layer", "expression animation", "interop"],
                    docs: [
                        (title: "Quickstart: Motion", url: "https://learn.microsoft.com/windows/apps/design/signature-experiences/motion"),
                        (title: "Composition Animation - API", url: "https://learn.microsoft.com/windows/apps/develop/composition/visual-layer"),
                        (
                            title: "Guidelines - Xaml Property Animations",
                            url: "https://learn.microsoft.com/windows/apps/develop/motion/xaml-property-animations"
                        ),
                    ],
                    sampleSource: "Samples/XamlCompInteropSample.swift",
                    examples: XamlCompInteropSample.examples,
                ),
                ControlItem(
                    id: "Composition",
                    image: "AnimationInterop",
                    tags: ["composition", "Visual layer", "ElementCompositionPreview", "transform", "clip"],
                    apiNamespace: "Microsoft.UI.Composition",
                    docs: [
                        (title: "Composition overview", url: "https://learn.microsoft.com/windows/apps/windows-app-sdk/composition"),
                        (
                            title: "ElementCompositionPreview - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.hosting.elementcompositionpreview"
                        ),
                        (title: "Visual - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.composition.visual"),
                    ],
                    sampleSource: "Samples/CompositionSample.swift",
                    isNew: true,
                    examples: CompositionSample.examples,
                ),
                ControlItem(
                    id: "ConnectedAnimation",
                    tags: ["connected animation", "continuity", "page transition"],
                    apiNamespace: "Microsoft.UI.Xaml.Media.Animation",
                    baseClasses: ["Object"],
                    docs: [
                        (
                            title: "ConnectedAnimation - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.media.animation.connectedanimation"
                        ),
                        (
                            title: "ConnectedAnimationService - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.media.animation.connectedanimationservice"
                        ),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/motion/connected-animation"),
                        (title: "Quickstart: Motion", url: "https://learn.microsoft.com/windows/apps/design/signature-experiences/motion"),
                    ],
                    sampleSource: "Samples/ConnectedAnimationSample.swift",
                    examples: ConnectedAnimationSample.examples,
                ),
                ControlItem(
                    id: "EasingFunction",
                    tags: ["animation curve", "velocity"],
                    apiNamespace: "Microsoft.UI.Xaml.Media.Animation",
                    docs: [
                        (
                            title: "EasingFunctionBase - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.media.animation.easingfunctionbase"
                        ),
                        (title: "Timing and Easing", url: "https://learn.microsoft.com/windows/apps/design/motion/timing-and-easing"),
                        (title: "Quickstart: Motion", url: "https://learn.microsoft.com/windows/apps/design/signature-experiences/motion"),
                    ],
                    sampleSource: "Samples/EasingFunctionSample.swift",
                    examples: EasingFunctionSample.examples,
                ),
                ControlItem(
                    id: "ImplicitTransition",
                    tags: ["implicit animation", "transition", "property animation"],
                    apiNamespace: "Microsoft.UI.Xaml",
                    docs: [
                        (
                            title: "Transitions - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.uielement.transitions"
                        ),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/motion/motion-in-practice#implicit-animations"),
                        (title: "Quickstart: Motion", url: "https://learn.microsoft.com/windows/apps/design/signature-experiences/motion"),
                    ],
                    sampleSource: "Samples/ImplicitTransitionSample.swift",
                    examples: ImplicitTransitionSample.examples,
                ),
                ControlItem(
                    id: "PageTransition",
                    tags: ["page transition", "navigation transition", "NavigationTransitionInfo"],
                    apiNamespace: "Microsoft.UI.Xaml.Media.Animation",
                    docs: [
                        (
                            title: "NavigationThemeTransition - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.Media.Animation.NavigationThemeTransition"
                        ),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/motion/page-transitions"),
                        (title: "Quickstart: Motion", url: "https://learn.microsoft.com/windows/apps/design/signature-experiences/motion"),
                    ],
                    sampleSource: "Samples/PageTransitionSample.swift",
                    examples: PageTransitionSample.examples,
                ),
                ControlItem(
                    id: "ThemeTransition",
                    tags: ["theme transition", "entrance animation", "EntranceThemeTransition"],
                    apiNamespace: "Microsoft.UI.Xaml",
                    docs: [
                        (
                            title: "Transitions - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.uielement.transitions"
                        ),
                        (
                            title: "Guidelines",
                            url: "https://learn.microsoft.com/windows/apps/develop/motion/xaml-animation#animations-available-in-the-library"
                        ),
                        (title: "Quickstart: Motion", url: "https://learn.microsoft.com/windows/apps/design/signature-experiences/motion"),
                    ],
                    sampleSource: "Samples/ThemeTransitionSample.swift",
                    examples: ThemeTransitionSample.examples,
                ),
                ControlItem(
                    id: "ParallaxView",
                    tags: ["scrolling effect"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement"],
                    docs: [
                        (
                            title: "ParallaxView - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.Controls.Parallaxview"
                        ),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/motion/parallax"),
                    ],
                    sourcePath: "/ParallaxView",
                    sampleSource: "Samples/ParallaxViewSample.swift",
                    examples: ParallaxViewSample.examples,
                ),
            ],
            to: .motion, table: "MotionModule")
    }
}
