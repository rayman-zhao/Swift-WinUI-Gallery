import ControlsModule
import Foundation
import RsUI
import WinUI
import WindowsFoundation

/// Image 的示例，对应上游 Samples/Image/ImagePage.xaml。资源包不在 exe 目录下，上游写在 XAML 里的 ms-appx 路径寻址不到，图片都在代码里加载。
enum ImageSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            basic(),
            decodedToRenderingSize(),
            stretching(),
            nineGrid(),
            svg(),
            animatedGif(),
        ]
    }

    private static func basic() -> ControlExample {
        ControlExample(
            header: tr("A basic image from a local file."),
            xaml: """
                <Image
                    Name="Treetops"
                    Height="100"/>
                """,
            swift: """
                let image = try XamlReader.load(xaml) as! Image
                // treetops.jpg ships in the app's resource bundle
                let source = BitmapImage()
                source.uriSource = Uri(URL(fileURLWithPath: App.context.resourceBundle.path(forResource: "treetops", ofType: "jpg")!).absoluteString)
                image.source = source
                """,
            wire: { root in
                let source = BitmapImage()
                source.uriSource = Uri(URL(fileURLWithPath: App.context.resourceBundle.path(forResource: "treetops", ofType: "jpg")!).absoluteString)
                (root as! Image).source = source
            })
    }

    /// 上游两张图看起来一样，区别只在内存：第二张按显示高度解码（DecodePixelHeight），不是按原图尺寸。
    private static func decodedToRenderingSize() -> ControlExample {
        ControlExample(
            header: tr("An image decoded to the rendering size"),
            xaml: """
                <Image
                    Name="Treetops"
                    Height="100"/>
                """,
            swift: """
                let image = try XamlReader.load(xaml) as! Image
                // treetops.jpg ships in the app's resource bundle
                let source = BitmapImage()
                source.decodePixelHeight = 100
                source.uriSource = Uri(URL(fileURLWithPath: App.context.resourceBundle.path(forResource: "treetops", ofType: "jpg")!).absoluteString)
                image.source = source
                """,
            wire: { root in
                let source = BitmapImage()
                source.decodePixelHeight = 100
                source.uriSource = Uri(URL(fileURLWithPath: App.context.resourceBundle.path(forResource: "treetops", ofType: "jpg")!).absoluteString)
                (root as! Image).source = source
            })
    }

    /// 上游从单选框的文字解析出 Stretch，这里按选中的下标取。
    private static func stretching() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: stretchOptionsXAML)
        return ControlExample(
            header: tr("Image stretching."),
            xaml: """
                <Image
                    Name="StretchImage"
                    Width="100"
                    Height="100"
                    Stretch="None"/>
                """,
            swift: """
                let image = try XamlReader.load(xaml) as! Image
                // valley.jpg ships in the app's resource bundle
                let source = BitmapImage()
                source.uriSource = Uri(URL(fileURLWithPath: App.context.resourceBundle.path(forResource: "valley", ofType: "jpg")!).absoluteString)
                image.source = source

                let stretchMode = RadioButtons()
                stretchMode.header = "Image stretch mode"
                for name in ["None", "Fill", "Uniform", "UniformToFill"] {
                    let button = RadioButton()
                    button.content = name
                    stretchMode.items.append(button)
                }
                stretchMode.selectedIndex = 0
                let stretches = [Stretch.none, .fill, .uniform, .uniformToFill]
                stretchMode.selectionChanged.addHandler { sender, _ in
                    let index = Int((sender as! RadioButtons).selectedIndex)
                    // A click raises SelectionChanged once with -1 before the new selection
                    guard stretches.indices.contains(index) else { return }
                    image.stretch = stretches[index]
                }
                """,
            options: options,
            wire: { root in
                let image = root as! Image
                let source = BitmapImage()
                source.uriSource = Uri(URL(fileURLWithPath: App.context.resourceBundle.path(forResource: "valley", ofType: "jpg")!).absoluteString)
                image.source = source
                let stretchMode: RadioButtons = options.requireElement("StretchMode")
                let stretches = [Stretch.none, .fill, .uniform, .uniformToFill]
                stretchMode.selectionChanged.addHandler { sender, _ in
                    let index = Int((sender as! RadioButtons).selectedIndex)
                    // A click raises SelectionChanged once with -1 before the new selection
                    guard stretches.indices.contains(index) else { return }
                    image.stretch = stretches[index]
                }
            })
    }

    private static func nineGrid() -> ControlExample {
        ControlExample(
            header: tr("Nine grid images."),
            xaml: """
                <StackPanel>
                    <TextBlock Text="The normal image"/>
                    <Image Name="Normal" Height="82"/>
                    <TextBlock Text="Image stretched evenly"/>
                    <Image Name="Even" Height="164" NineGrid="3,3,3,3"/>
                    <TextBlock Text="Image stretched using nine grid"/>
                    <Image Name="NineGrid" Height="164" NineGrid="30,20,30,20"/>
                </StackPanel>
                """,
            swift: """
                let panel = try XamlReader.load(xaml) as! StackPanel
                // ninegrid.gif ships in the app's resource bundle
                let source = BitmapImage()
                source.uriSource = Uri(URL(fileURLWithPath: App.context.resourceBundle.path(forResource: "ninegrid", ofType: "gif")!).absoluteString)
                for name in ["Normal", "Even", "NineGrid"] {
                    (try panel.findName(name) as! Image).source = source
                }
                """,
            wire: { root in
                let source = BitmapImage()
                source.uriSource = Uri(URL(fileURLWithPath: App.context.resourceBundle.path(forResource: "ninegrid", ofType: "gif")!).absoluteString)
                for name in ["Normal", "Even", "NineGrid"] {
                    (try root.findName(name) as! Image).source = source
                }
            })
    }

    private static func svg() -> ControlExample {
        ControlExample(
            header: tr("An SVG image."),
            xaml: """
                <Image
                    Name="Svg"
                    Height="100"/>
                """,
            swift: """
                let image = try XamlReader.load(xaml) as! Image
                // MirrorPCConsent.svg ships in the app's resource bundle; SVG needs SvgImageSource, not BitmapImage
                let source = SvgImageSource()
                source.uriSource = Uri(URL(fileURLWithPath: App.context.resourceBundle.path(forResource: "MirrorPCConsent", ofType: "svg")!).absoluteString)
                image.source = source
                """,
            wire: { root in
                let source = SvgImageSource()
                source.uriSource = Uri(URL(fileURLWithPath: App.context.resourceBundle.path(forResource: "MirrorPCConsent", ofType: "svg")!).absoluteString)
                (root as! Image).source = source
            })
    }

    private static func animatedGif() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: playbackXAML)
        return ControlExample(
            header: tr("Animated GIF playback."),
            xaml: """
                <StackPanel Spacing="12">
                    <TextBlock Text="An Image element automatically plays an animated GIF source." TextWrapping="Wrap"/>
                    <Image Name="Playing" Height="40" HorizontalAlignment="Left"/>
                    <TextBlock Text="Set AutoPlay to False to prevent the GIF from playing automatically." TextWrapping="Wrap"/>
                    <Image Name="NotPlaying" Height="40" HorizontalAlignment="Left"/>
                    <TextBlock Text="Control playback manually using BitmapImage.Play() and Stop()." TextWrapping="Wrap"/>
                    <Image Name="ClickToPlay" Height="40" HorizontalAlignment="Left"/>
                </StackPanel>
                """,
            swift: """
                let panel = try XamlReader.load(xaml) as! StackPanel
                // animated.gif ships in the app's resource bundle
                let uri = Uri(URL(fileURLWithPath: App.context.resourceBundle.path(forResource: "animated", ofType: "gif")!).absoluteString)

                let playing = BitmapImage()
                playing.uriSource = uri
                (try panel.findName("Playing") as! Image).source = playing

                let notPlaying = BitmapImage()
                notPlaying.autoPlay = false
                notPlaying.uriSource = uri
                (try panel.findName("NotPlaying") as! Image).source = notPlaying

                let clickToPlay = BitmapImage()
                clickToPlay.autoPlay = false
                clickToPlay.uriSource = uri

                let playbackButtons = StackPanel()
                playbackButtons.spacing = 8
                playbackButtons.visibility = .collapsed
                let play = Button()
                play.content = "Play"
                play.click.addHandler { _, _ in try? clickToPlay.play() }
                let stop = Button()
                stop.content = "Stop"
                stop.click.addHandler { _, _ in try? clickToPlay.stop() }
                playbackButtons.children.append(play)
                playbackButtons.children.append(stop)

                let clickToPlayImage = try panel.findName("ClickToPlay") as! Image
                // The handler sits on the Image, not on the BitmapImage: the buttons hold the source,
                // so a handler on the source that reaches the buttons would be a reference cycle.
                clickToPlayImage.imageOpened.addHandler { _, _ in
                    // IsAnimatedBitmap is only valid after ImageOpened has been raised.
                    guard clickToPlay.isAnimatedBitmap else { return }
                    playbackButtons.visibility = .visible
                }
                clickToPlayImage.source = clickToPlay
                """,
            options: options,
            wire: { root in
                let panel = root as! StackPanel
                let uri = Uri(URL(fileURLWithPath: App.context.resourceBundle.path(forResource: "animated", ofType: "gif")!).absoluteString)

                let playing = BitmapImage()
                playing.uriSource = uri
                (try panel.findName("Playing") as! Image).source = playing

                let notPlaying = BitmapImage()
                notPlaying.autoPlay = false
                notPlaying.uriSource = uri
                (try panel.findName("NotPlaying") as! Image).source = notPlaying

                let clickToPlay = BitmapImage()
                clickToPlay.autoPlay = false
                clickToPlay.uriSource = uri
                let play: Button = options.requireElement("Play")
                let stop: Button = options.requireElement("Stop")
                play.click.addHandler { _, _ in try? clickToPlay.play() }
                stop.click.addHandler { _, _ in try? clickToPlay.stop() }

                let clickToPlayImage = try panel.findName("ClickToPlay") as! Image
                // The handler sits on the Image, not on the BitmapImage: the buttons hold the source,
                // so a handler on the source that reaches the buttons would be a reference cycle.
                clickToPlayImage.imageOpened.addHandler { _, _ in
                    // IsAnimatedBitmap is only valid after ImageOpened has been raised.
                    guard clickToPlay.isAnimatedBitmap else { return }
                    options.visibility = .visible
                }
                clickToPlayImage.source = clickToPlay
            })
    }

    // 选项栏不进源码显示，经 requireXaml 加载。
    private static let stretchOptionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
            <RadioButtons Name="StretchMode" Header="Image stretch mode" SelectedIndex="0">
                <RadioButton Content="None"/>
                <RadioButton Content="Fill"/>
                <RadioButton Content="Uniform"/>
                <RadioButton Content="UniformToFill"/>
            </RadioButtons>
        </StackPanel>
        """

    // 图源打开之前隐藏，同上游的 PlaybackButtons。
    private static let playbackXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Spacing="8" Visibility="Collapsed">
            <Button Name="Play" Content="Play"/>
            <Button Name="Stop" Content="Stop"/>
        </StackPanel>
        """
}
