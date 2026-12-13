import ControlsModule
import RsUI
import WinUI

/// TextBlock 的示例，对应上游 Samples/TextBlock/TextBlockPage.xaml。
enum TextBlockSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            simple(),
            styled(),
            properties(),
            inlines(),
            selectable(),
        ]
    }

    private static func simple() -> ControlExample {
        ControlExample(
            header: tr("A simple TextBlock."),
            xaml: """
                <TextBlock Text="I am a TextBlock."/>
                """)
    }

    /// 上游把样式定义在页面的资源里；示例是独立加载的一段 XAML，样式跟着示例走。
    private static func styled() -> ControlExample {
        ControlExample(
            header: tr("A TextBlock with a style applied."),
            xaml: """
                <Grid xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                      xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
                    <Grid.Resources>
                        <Style x:Key="CustomTextBlockStyle" TargetType="TextBlock">
                            <Setter Property="FontFamily" Value="Comic Sans MS"/>
                            <Setter Property="FontStyle" Value="Italic"/>
                        </Style>
                    </Grid.Resources>
                    <TextBlock Style="{StaticResource CustomTextBlockStyle}" Text="I am a styled TextBlock."/>
                </Grid>
                """)
    }

    private static func properties() -> ControlExample {
        ControlExample(
            header: tr("A TextBlock with various properties set."),
            xaml: """
                <TextBlock CharacterSpacing="200" FontFamily="Arial" FontSize="24" FontStyle="Italic" Foreground="CornflowerBlue"
                           Text="I am super excited to be here!" TextWrapping="WrapWholeWords"/>
                """)
    }

    private static func inlines() -> ControlExample {
        ControlExample(
            header: tr("A TextBlock with inline text elements."),
            xaml: """
                <TextBlock>
                    <Run FontFamily="Times New Roman" Foreground="DarkGray">Text in a TextBlock doesn't have to be a simple string.</Run>
                    <LineBreak/>
                    <Span>
                        Text can be <Bold>bold</Bold>, <Italic>italic</Italic>, or <Underline>underlined</Underline>.
                    </Span>
                </TextBlock>
                """)
    }

    /// 上游用 x:Bind 把 IsTextSelectionEnabled 接到开关上；开关初始为关，示例的属性同是 False。
    private static func selectable() -> ControlExample {
        let options: ToggleSwitch = App.context.requireXaml(withString: selectableOptionsXAML)
        return ControlExample(
            header: tr("A selectable TextBlock"),
            xaml: """
                <TextBlock Name="SelectableTextBlock" IsTextSelectionEnabled="False" SelectionHighlightColor="DarkOrange"
                           Text="I am a selectable TextBlock with custom SelectionHighlightColor."/>
                """,
            swift: """
                let textBlock = try XamlReader.load(xaml) as! TextBlock

                // Options: ToggleSwitch "IsTextSelectionEnabled"
                options.toggled.addHandler { sender, _ in
                    textBlock.isTextSelectionEnabled = (sender as? ToggleSwitch)?.isOn == true
                }
                """,
            options: options,
            wire: { root in
                let textBlock = root as! TextBlock

                options.toggled.addHandler { sender, _ in
                    textBlock.isTextSelectionEnabled = (sender as? ToggleSwitch)?.isOn == true
                }
            })
    }

    // 选项栏不进源码显示，经 requireXaml 加载。
    private static let selectableOptionsXAML = """
        <ToggleSwitch xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Header="IsTextSelectionEnabled"/>
        """
}
