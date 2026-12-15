import ControlsModule
import RsUI
import WinUI

/// XamlStyles 的示例，对应上游 Samples/XamlStyles/XamlStylesPage.xaml。两个示例都是纯 XAML：
/// BasedOn 引用的 ButtonRevealStyle 是 WinUI 的内置样式；隐式样式在元素进入可视树之后才套上，刚加载完时读不到。
enum XamlStylesSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            ControlExample(
                header: tr("Creating and applying a style"),
                prose: """
                    <StackPanel Spacing="12">
                        <RichTextBlock>
                            <Paragraph>The definition of styles is similiar to other resources: app-level, page-level, control-level.</Paragraph>
                        </RichTextBlock>

                        <RichTextBlock>
                            <Paragraph>
                                <Run Text="•"/>
                                <Run FontWeight="SemiBold" Text="Styles"/>
                                <Run Text="are reusable collections of property settings for a specific control type."/>
                            </Paragraph>
                            <Paragraph>
                                <Run Text="• A"/>
                                <Run FontWeight="SemiBold" Text="keyed style"/>
                                <Run Text="is used for explicit application, while an "/>
                                <Run FontWeight="SemiBold" Text="implicit style"/>
                                <Run Text="is used for automatic application to all controls of a type."/>
                            </Paragraph>
                            <Paragraph>• Styles improve maintainability, consistency, and reduce repetition in XAML code.</Paragraph>
                        </RichTextBlock>
                    </StackPanel>
                    """,
                xaml: """
                    <StackPanel xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml" Spacing="8">
                        <StackPanel.Resources>
                            <Style x:Key="CustomButtonStyle" BasedOn="{StaticResource ButtonRevealStyle}" TargetType="Button">
                                <Setter Property="Background" Value="{ThemeResource AccentAcrylicBackgroundFillColorDefaultBrush}"/>
                                <Setter Property="MinWidth" Value="200"/>
                            </Style>
                        </StackPanel.Resources>
                        <Button Content="Default style"/>
                        <Button Content="Custom style" Style="{StaticResource CustomButtonStyle}"/>
                        <Button Background="{ThemeResource SystemFillColorCriticalBackgroundBrush}" Content="Custom style with overridden background"
                                Style="{StaticResource CustomButtonStyle}"/>
                    </StackPanel>
                    """),
            ControlExample(
                header: tr("Style without a key (implicit style)"),
                xaml: """
                    <StackPanel>
                        <StackPanel.Resources>
                            <Style TargetType="TextBlock">
                                <Setter Property="FontSize" Value="16"/>
                                <Setter Property="FontFamily" Value="Consolas"/>
                                <Setter Property="FontWeight" Value="Bold"/>
                            </Style>
                        </StackPanel.Resources>

                        <TextBlock Text="This style is applied automatically!"/>
                        <TextBlock Text="No need to set a key."/>
                    </StackPanel>
                    """),
        ]
    }
}
