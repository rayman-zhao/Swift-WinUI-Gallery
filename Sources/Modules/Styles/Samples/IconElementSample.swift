import ControlsModule
import RsUI
import WinUI
import WindowsFoundation

/// IconElement 的示例，对应上游 Samples/IconElement/IconElementPage.xaml。
/// 资源包不在 exe 目录下，上游写在 XAML 里的 ms-appx 路径寻址不到，图片都在代码里加载。
/// 说明文字上游不折行，这里的演示区宽度有限，加了折行。
enum IconElementSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            multicolorBitmap(),
            fontIcon(),
            bitmapImage(),
            svgImage(),
            pathIcon(),
            symbolIcon(),
        ]
    }

    private static func multicolorBitmap() -> ControlExample {
        let options: CheckBox = App.context.requireXaml(withString: monochromeOptionsXAML)
        return ControlExample(
            header: tr("A BitmapIcon with a multicolor bitmap image"),
            xaml: """
                <StackPanel>
                    <TextBlock Margin="0,0,0,12" Style="{ThemeResource BodyTextBlockStyle}" TextWrapping="Wrap"
                               Text="The ShowAsMonochrome property (true by default) will result in a solid block of the foreground color if the property is set to true and the icon is more than one color. This behavior can be ignored by setting the ShowAsMonochrome property to false."/>
                    <BitmapIcon Name="SlicesIcon" Width="50" HorizontalAlignment="Left" ShowAsMonochrome="False"/>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let slicesIcon = try root.findName("SlicesIcon") as! BitmapIcon
                // Slices.png ships in the app's resource bundle
                let uri = sampleImage("Slices", type: "png").uriSource!
                slicesIcon.uriSource = uri

                // Options: CheckBox "Monochrome" (off)
                let monochrome: CheckBox = options
                monochrome.click.addHandler { sender, _ in
                    slicesIcon.showAsMonochrome = (sender as! CheckBox).isChecked == true
                    // Setting UriSource again makes the icon redraw with the new ShowAsMonochrome
                    slicesIcon.uriSource = uri
                }
                """,
            options: options,
            wire: { root in
                let slicesIcon = try root.findName("SlicesIcon") as! BitmapIcon
                let uri = sampleImage("Slices", type: "png").uriSource!
                slicesIcon.uriSource = uri
                let monochrome: CheckBox = options
                monochrome.click.addHandler { sender, _ in
                    slicesIcon.showAsMonochrome = (sender as! CheckBox).isChecked == true
                    slicesIcon.uriSource = uri
                }
            })
    }

    private static func fontIcon() -> ControlExample {
        ControlExample(
            header: tr("A FontIcon using a glyph from a specific font family in a button"),
            xaml: """
                <StackPanel>
                    <TextBlock Margin="0,0,0,12" Style="{ThemeResource BodyTextBlockStyle}" TextWrapping="Wrap"
                               Text="Use FontIcon as the icon for a control if you want to specify a Glyph value from a FontFamily. Windows 10 uses the Segoe MDL2 Assets FontFamily and that is what this example is showing."/>
                    <Button Name="ExampleButton1" AutomationProperties.Name="ExampleButton1">
                        <FontIcon FontFamily="Segoe MDL2 Assets" Glyph="&#xE790;"/>
                    </Button>
                </StackPanel>
                """)
    }

    private static func bitmapImage() -> ControlExample {
        ControlExample(
            header: tr("A ImageIcon using a bitmap image in a button"),
            xaml: """
                <StackPanel>
                    <TextBlock Margin="0,0,0,12" Style="{ThemeResource BodyTextBlockStyle}" TextWrapping="Wrap"
                               Text="To use an ImageIcon as the icon for a control, you can set image that has a file format supported by the Image class. The two examples here show a PNG and SVG image as the icon."/>
                    <Button Name="ImageExample1" Width="100" AutomationProperties.Name="ImageExample1">
                        <ImageIcon Name="PngIcon"/>
                    </Button>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let pngIcon = try root.findName("PngIcon") as! ImageIcon
                // Slices.png ships in the app's resource bundle
                pngIcon.source = sampleImage("Slices", type: "png")
                """,
            wire: { root in
                (try root.findName("PngIcon") as! ImageIcon).source = sampleImage("Slices", type: "png")
            })
    }

    private static func svgImage() -> ControlExample {
        ControlExample(
            header: tr("A ImageIcon using a SVG image in a button"),
            xaml: """
                <Button Name="ImageExample2" AutomationProperties.Name="ImageExample2">
                    <ImageIcon Name="SvgIcon" Width="50"/>
                </Button>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! Button
                // SVG needs SvgImageSource, not BitmapImage
                let source = SvgImageSource()
                source.uriSource = Uri("https://raw.githubusercontent.com/DiemenDesign/LibreICONS/master/svg-color/libre-camera-panorama.svg")
                (try root.findName("SvgIcon") as! ImageIcon).source = source
                """,
            wire: { root in
                let source = SvgImageSource()
                source.uriSource = Uri("https://raw.githubusercontent.com/DiemenDesign/LibreICONS/master/svg-color/libre-camera-panorama.svg")
                (try root.findName("SvgIcon") as! ImageIcon).source = source
            })
    }

    private static func pathIcon() -> ControlExample {
        ControlExample(
            header: tr("A PathIcon in a button"),
            xaml: """
                <StackPanel>
                    <TextBlock Margin="0,0,0,12" Style="{ThemeResource BodyTextBlockStyle}" TextWrapping="Wrap"
                               Text="To use a PathIcon as the icon for a control, you specify the path data of the image you are trying to display. The path data draws a series of connected lines and curves."/>
                    <Button Name="Example1Button" AutomationProperties.Name="Example1Button">
                        <PathIcon HorizontalAlignment="Center" Data="F1 M 16,12 20,2L 20,16 1,16"/>
                    </Button>
                </StackPanel>
                """)
    }

    private static func symbolIcon() -> ControlExample {
        ControlExample(
            header: tr("A SymbolIcon in a button"),
            xaml: """
                <StackPanel>
                    <TextBlock Margin="0,0,0,12" Style="{ThemeResource BodyTextBlockStyle}" TextWrapping="Wrap"
                               Text="To use a SymbolIcon as the icon for a control, you specify the enum value for the glyph you would like to display. SymbolIcon's enum is based off of icons from the Segoe MDL2 font used by Windows 10."/>
                    <Button Name="AcceptButton" AutomationProperties.Name="AcceptButton">
                        <StackPanel>
                            <SymbolIcon Symbol="Accept"/>
                            <TextBlock Text="Accept"/>
                        </StackPanel>
                    </Button>
                </StackPanel>
                """)
    }

    // 选项栏不进源码显示，经 requireXaml 加载。
    private static let monochromeOptionsXAML = """
        <CheckBox xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Content="Monochrome"/>
        """
}
