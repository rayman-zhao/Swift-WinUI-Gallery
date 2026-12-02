import ControlsModule
import Foundation
import RsUI
import WinUI
import WindowsFoundation

/// Button 的示例，对应上游 Samples/Button/ButtonPage.xaml。
enum ButtonSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            simple(),
            withImage(),
            ControlExample(
                header: tr("Built-in styles applied to Button."),
                xaml: """
                    <StackPanel
                        Orientation="Horizontal"
                        Spacing="16">
                        <Button Style="{StaticResource AccentButtonStyle}" Content="Accent style button"
                            AutomationProperties.Name="Accent style"/>
                        <Button Style="{StaticResource SubtleButtonStyle}" Content="Subtle style button"
                            AutomationProperties.Name="Subtle style"/>
                    </StackPanel>
                    """),
            ControlExample(
                header: tr("Wrapping Buttons with large content"),
                xaml: """
                    <StackPanel>
                        <TextBlock Margin="0,0,0,8" TextWrapping="Wrap"
                                   Text="The following buttons' content may get clipped if we don't pay careful attention to their layout containers."/>
                        <TextBlock Margin="0,0,0,8" TextWrapping="Wrap"
                                   Text="One option to mitigate clipped content is to place Buttons underneath each other, allowing for more space to grow horizontally:"/>
                        <Button Margin="0,0,0,5" HorizontalAlignment="Stretch"
                                Content="This is some text that is too long and will get cut off"/>
                        <Button HorizontalAlignment="Stretch"
                                Content="This is another text that would result in being cut off"/>
                        <TextBlock Margin="0,8,0,8" Text="Another option is to explicitly wrap the Button's content"/>
                        <StackPanel HorizontalAlignment="Center" Orientation="Horizontal">
                            <Button MaxWidth="240" Margin="0,0,8,0">
                                <TextBlock TextWrapping="WrapWholeWords"
                                           Text="This is some text that is too long and will get cut off without wrapping"/>
                            </Button>
                            <Button MaxWidth="240">
                                <TextBlock TextWrapping="WrapWholeWords"
                                           Text="This is another text that would result in being cut off without wrapping"/>
                            </Button>
                        </StackPanel>
                    </StackPanel>
                    """),
        ]
    }

    private static func simple() -> ControlExample {
        let output = TextBlock()
        let disable = CheckBox()
        disable.content = "Disable button"
        return ControlExample(
            header: tr("A simple Button with text content."),
            xaml: """
                <Button
                    Name="Button1"
                    Content="Standard XAML button"/>
                """,
            swift: """
                let button = try XamlReader.load(xaml) as! Button
                let output = TextBlock()
                button.click.addHandler { _, _ in
                    output.text = "You clicked: Button1"
                }

                let disable = CheckBox()
                disable.content = "Disable button"
                disable.click.addHandler { _, _ in
                    button.isEnabled = disable.isChecked != true
                }
                """,
            output: output,
            options: disable,
            wire: { root in
                let button = root as! Button
                button.click.addHandler { _, _ in
                    output.text = "You clicked: Button1"
                }
                disable.click.addHandler { _, _ in
                    button.isEnabled = disable.isChecked != true
                }
            })
    }

    /// 上游把图片写在 XAML 的 Source 里；资源包不在 exe 目录下，ms-appx 寻址不到，改在代码里加载。
    private static func withImage() -> ControlExample {
        let output = TextBlock()
        return ControlExample(
            header: tr("A Button with graphical content."),
            xaml: """
                <Button
                    Name="Button2"
                    AutomationProperties.Name="Pie"
                    Width="50"
                    Height="50">
                    <Image Name="Button2Image" AutomationProperties.Name="Slice"/>
                </Button>
                """,
            swift: #"""
                let button = try XamlReader.load(xaml) as! Button
                let output = TextBlock()
                // Slices.png ships in the app's resource bundle
                let path = App.context.resourceBundle.path(forResource: "Slices", ofType: "png")!
                let image = try button.findName("Button2Image") as! Image
                let source = BitmapImage()
                source.uriSource = Uri(URL(fileURLWithPath: path).absoluteString)
                image.source = source
                button.click.addHandler { _, _ in
                    output.text = "You clicked: Button2"
                }
                """#,
            output: output,
            wire: { root in
                let button = root as! Button
                let path = App.context.resourceBundle.path(forResource: "Slices", ofType: "png")!
                let image = try button.findName("Button2Image") as! Image
                let source = BitmapImage()
                source.uriSource = Uri(URL(fileURLWithPath: path).absoluteString)
                image.source = source
                button.click.addHandler { _, _ in
                    output.text = "You clicked: Button2"
                }
            })
    }
}
