import ControlsModule
import RsUI
import UWP
import WinUI

/// Typography 的示例，对应上游 Samples/Typography/TypographyPage.xaml。
/// 上游的类型阶梯每一行是应用自己的控件 TypographyControl（示例文字、可变字体、尺寸行高、资源名和复制按钮），这里展开成 XAML；
/// 上游这一页显示的源码只有九行设了样式的 TextBlock，XAML 栏显示的是实际加载的整段。
/// 示意图上游在主题字典里按主题取深浅两套图片，这里在代码里加载。
enum TypographySample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [intro(), typeRamp()]
    }

    private static func intro() -> ControlExample {
        ControlExample(
            header: "",
            xaml: """
                <RichTextBlock Margin="0,4,0,0">
                    <Paragraph>
                        Typography helps provide structure and hierarchy to UI. The default font for Windows is
                        <Hyperlink NavigateUri="https://learn.microsoft.com/windows/apps/design/downloads/#fonts">Segoe UI Variable</Hyperlink> .
                        Best practice is to use Regular weight for most text, use Semibold for titles. The minimum values should be 12px Regular, 14px Semibold.
                    </Paragraph>
                </RichTextBlock>
                """)
    }

    private static func typeRamp() -> ControlExample {
        ControlExample(
            header: tr("Type ramp"),
            xaml: """
                <StackPanel>
                    <ScrollViewer Height="450" HorizontalScrollBarVisibility="Auto" HorizontalScrollMode="Auto" VerticalScrollBarVisibility="Hidden">
                        <Canvas Width="750" Height="450" HorizontalAlignment="Left">
                            <Image Name="HeaderImage" Height="450" Canvas.ZIndex="0"/>
                            <Button Name="ShowTypographyButton1" Canvas.Left="650" Canvas.Top="60" Padding="4" Canvas.ZIndex="1"
                                    AutomationProperties.Name="Show typography" ToolTipService.ToolTip="Caption">
                                <FontIcon FontSize="16" Glyph="&#xE946;"/>
                            </Button>
                            <TeachingTip Name="ShowTypographyInfoTooltip1" Title="Caption"/>
                            <Button Name="ShowTypographyButton2" Canvas.Left="190" Canvas.Top="280" Padding="4" Canvas.ZIndex="1"
                                    AutomationProperties.Name="Show typography" ToolTipService.ToolTip="Body">
                                <FontIcon FontSize="16" Glyph="&#xE946;"/>
                            </Button>
                            <TeachingTip Name="ShowTypographyInfoTooltip2" Title="Body"/>
                            <Button Name="ShowTypographyButton3" Canvas.Left="83" Canvas.Top="245" Padding="4" Canvas.ZIndex="1"
                                    AutomationProperties.Name="Show typography" ToolTipService.ToolTip="Body Strong">
                                <FontIcon FontSize="16" Glyph="&#xE946;"/>
                            </Button>
                            <TeachingTip Name="ShowTypographyInfoTooltip3" Title="Body Strong"/>
                            <Button Name="ShowTypographyButton4" Canvas.Left="320" Canvas.Top="20" Padding="4" Canvas.ZIndex="1"
                                    AutomationProperties.Name="Show typography" ToolTipService.ToolTip="Title">
                                <FontIcon FontSize="16" Glyph="&#xE946;"/>
                            </Button>
                            <TeachingTip Name="ShowTypographyInfoTooltip4" Title="Title"/>
                            <Button Name="ShowTypographyButton5" Canvas.Left="160" Canvas.Top="110" Padding="4" Canvas.ZIndex="1"
                                    AutomationProperties.Name="Show typography">
                                <FontIcon FontSize="16" Glyph="&#xE946;"/>
                            </Button>
                            <TeachingTip Name="ShowTypographyInfoTooltip5" Title="Display"/>
                        </Canvas>
                    </ScrollViewer>
                    <ScrollViewer HorizontalScrollBarVisibility="Auto" HorizontalScrollMode="Auto" VerticalScrollBarVisibility="Hidden">
                        <StackPanel>
                            <Grid Margin="0,48,0,24" HorizontalAlignment="Stretch" ColumnDefinitions="272,136,112,164">
                                <TextBlock Margin="16,0,0,0" Foreground="{ThemeResource TextFillColorSecondaryBrush}" Style="{StaticResource CaptionTextBlockStyle}" Text="Example"/>
                                <TextBlock Grid.Column="1" Foreground="{ThemeResource TextFillColorSecondaryBrush}" Style="{StaticResource CaptionTextBlockStyle}" Text="Variable Font"/>
                                <TextBlock Grid.Column="2" Foreground="{ThemeResource TextFillColorSecondaryBrush}" Style="{StaticResource CaptionTextBlockStyle}" Text="Size/Line height"/>
                                <TextBlock Grid.Column="3" Foreground="{ThemeResource TextFillColorSecondaryBrush}" Style="{StaticResource CaptionTextBlockStyle}" Text="Style"/>
                            </Grid>
                            <Grid Padding="0,12" MinHeight="68" Background="{ThemeResource CardBackgroundFillColorDefaultBrush}"
                                  CornerRadius="{StaticResource ControlCornerRadius}" ColumnDefinitions="272,136,112,194,Auto">
                                <TextBlock Margin="16,0,0,0" VerticalAlignment="Center" Style="{StaticResource CaptionTextBlockStyle}" Text="Caption"/>
                                <TextBlock Grid.Column="1" VerticalAlignment="Center" Style="{StaticResource CaptionTextBlockStyle}" Text="Small, Regular"/>
                                <TextBlock Grid.Column="2" VerticalAlignment="Center" Style="{StaticResource CaptionTextBlockStyle}" Text="12/16 epx"/>
                                <TextBlock Grid.Column="3" VerticalAlignment="Center" FontFamily="Consolas" IsTextSelectionEnabled="True" Style="{StaticResource CaptionTextBlockStyle}" Text="CaptionTextBlockStyle"/>
                                <Button Name="CopyCaptionTextBlockStyle" Grid.Column="4" Margin="4,2,8,0" Padding="6"
                                        FontFamily="{ThemeResource SymbolThemeFontFamily}" HorizontalAlignment="Left" VerticalAlignment="Center" AutomationProperties.Name="Copy to clipboard"
                                        ToolTipService.ToolTip="Copy to clipboard">
                                    <FontIcon FontSize="16" Glyph="&#xE8C8;"/>
                                </Button>
                            </Grid>
                            <Grid Padding="0,12" MinHeight="68" CornerRadius="{StaticResource ControlCornerRadius}" ColumnDefinitions="272,136,112,194,Auto">
                                <TextBlock Margin="16,0,0,0" VerticalAlignment="Center" Style="{StaticResource BodyTextBlockStyle}" Text="Body"/>
                                <TextBlock Grid.Column="1" VerticalAlignment="Center" Style="{StaticResource CaptionTextBlockStyle}" Text="Text, Regular"/>
                                <TextBlock Grid.Column="2" VerticalAlignment="Center" Style="{StaticResource CaptionTextBlockStyle}" Text="14/20 epx"/>
                                <TextBlock Grid.Column="3" VerticalAlignment="Center" FontFamily="Consolas" IsTextSelectionEnabled="True" Style="{StaticResource CaptionTextBlockStyle}" Text="BodyTextBlockStyle"/>
                                <Button Name="CopyBodyTextBlockStyle" Grid.Column="4" Margin="4,2,8,0" Padding="6"
                                        FontFamily="{ThemeResource SymbolThemeFontFamily}" HorizontalAlignment="Left" VerticalAlignment="Center" AutomationProperties.Name="Copy to clipboard"
                                        ToolTipService.ToolTip="Copy to clipboard">
                                    <FontIcon FontSize="16" Glyph="&#xE8C8;"/>
                                </Button>
                            </Grid>
                            <Grid Padding="0,12" MinHeight="68" Background="{ThemeResource CardBackgroundFillColorDefaultBrush}"
                                  CornerRadius="{StaticResource ControlCornerRadius}" ColumnDefinitions="272,136,112,194,Auto">
                                <TextBlock Margin="16,0,0,0" VerticalAlignment="Center" Style="{StaticResource BodyStrongTextBlockStyle}" Text="Body Strong"/>
                                <TextBlock Grid.Column="1" VerticalAlignment="Center" Style="{StaticResource CaptionTextBlockStyle}" Text="Text, SemiBold"/>
                                <TextBlock Grid.Column="2" VerticalAlignment="Center" Style="{StaticResource CaptionTextBlockStyle}" Text="14/20 epx"/>
                                <TextBlock Grid.Column="3" VerticalAlignment="Center" FontFamily="Consolas" IsTextSelectionEnabled="True" Style="{StaticResource CaptionTextBlockStyle}" Text="BodyStrongTextBlockStyle"/>
                                <Button Name="CopyBodyStrongTextBlockStyle" Grid.Column="4" Margin="4,2,8,0" Padding="6"
                                        FontFamily="{ThemeResource SymbolThemeFontFamily}" HorizontalAlignment="Left" VerticalAlignment="Center" AutomationProperties.Name="Copy to clipboard"
                                        ToolTipService.ToolTip="Copy to clipboard">
                                    <FontIcon FontSize="16" Glyph="&#xE8C8;"/>
                                </Button>
                            </Grid>
                            <Grid Padding="0,12" MinHeight="68" CornerRadius="{StaticResource ControlCornerRadius}" ColumnDefinitions="272,136,112,194,Auto">
                                <TextBlock Margin="16,0,0,0" VerticalAlignment="Center" Style="{StaticResource BodyLargeTextBlockStyle}" Text="Body Large"/>
                                <TextBlock Grid.Column="1" VerticalAlignment="Center" Style="{StaticResource CaptionTextBlockStyle}" Text="Text, Regular"/>
                                <TextBlock Grid.Column="2" VerticalAlignment="Center" Style="{StaticResource CaptionTextBlockStyle}" Text="18/24 epx"/>
                                <TextBlock Grid.Column="3" VerticalAlignment="Center" FontFamily="Consolas" IsTextSelectionEnabled="True" Style="{StaticResource CaptionTextBlockStyle}" Text="BodyLargeTextBlockStyle"/>
                                <Button Name="CopyBodyLargeTextBlockStyle" Grid.Column="4" Margin="4,2,8,0" Padding="6"
                                        FontFamily="{ThemeResource SymbolThemeFontFamily}" HorizontalAlignment="Left" VerticalAlignment="Center" AutomationProperties.Name="Copy to clipboard"
                                        ToolTipService.ToolTip="Copy to clipboard">
                                    <FontIcon FontSize="16" Glyph="&#xE8C8;"/>
                                </Button>
                            </Grid>
                            <Grid Padding="0,12" MinHeight="68" Background="{ThemeResource CardBackgroundFillColorDefaultBrush}"
                                  CornerRadius="{StaticResource ControlCornerRadius}" ColumnDefinitions="272,136,112,194,Auto">
                                <TextBlock Margin="16,0,0,0" VerticalAlignment="Center" Style="{StaticResource BodyLargeStrongTextBlockStyle}" Text="Body Large Strong"/>
                                <TextBlock Grid.Column="1" VerticalAlignment="Center" Style="{StaticResource CaptionTextBlockStyle}" Text="Text, SemiBold"/>
                                <TextBlock Grid.Column="2" VerticalAlignment="Center" Style="{StaticResource CaptionTextBlockStyle}" Text="18/24 epx"/>
                                <TextBlock Grid.Column="3" VerticalAlignment="Center" FontFamily="Consolas" IsTextSelectionEnabled="True" Style="{StaticResource CaptionTextBlockStyle}" Text="BodyLargeStrongTextBlockStyle"/>
                                <Button Name="CopyBodyLargeStrongTextBlockStyle" Grid.Column="4" Margin="4,2,8,0" Padding="6"
                                        FontFamily="{ThemeResource SymbolThemeFontFamily}" HorizontalAlignment="Left" VerticalAlignment="Center" AutomationProperties.Name="Copy to clipboard"
                                        ToolTipService.ToolTip="Copy to clipboard">
                                    <FontIcon FontSize="16" Glyph="&#xE8C8;"/>
                                </Button>
                            </Grid>
                            <Grid Padding="0,12" MinHeight="68" CornerRadius="{StaticResource ControlCornerRadius}" ColumnDefinitions="272,136,112,194,Auto">
                                <TextBlock Margin="16,0,0,0" VerticalAlignment="Center" Style="{StaticResource SubtitleTextBlockStyle}" Text="Subtitle"/>
                                <TextBlock Grid.Column="1" VerticalAlignment="Center" Style="{StaticResource CaptionTextBlockStyle}" Text="Display, SemiBold"/>
                                <TextBlock Grid.Column="2" VerticalAlignment="Center" Style="{StaticResource CaptionTextBlockStyle}" Text="20/28 epx"/>
                                <TextBlock Grid.Column="3" VerticalAlignment="Center" FontFamily="Consolas" IsTextSelectionEnabled="True" Style="{StaticResource CaptionTextBlockStyle}" Text="SubtitleTextBlockStyle"/>
                                <Button Name="CopySubtitleTextBlockStyle" Grid.Column="4" Margin="4,2,8,0" Padding="6"
                                        FontFamily="{ThemeResource SymbolThemeFontFamily}" HorizontalAlignment="Left" VerticalAlignment="Center" AutomationProperties.Name="Copy to clipboard"
                                        ToolTipService.ToolTip="Copy to clipboard">
                                    <FontIcon FontSize="16" Glyph="&#xE8C8;"/>
                                </Button>
                            </Grid>
                            <Grid Padding="0,12" MinHeight="68" Background="{ThemeResource CardBackgroundFillColorDefaultBrush}"
                                  CornerRadius="{StaticResource ControlCornerRadius}" ColumnDefinitions="272,136,112,194,Auto">
                                <TextBlock Margin="16,0,0,0" VerticalAlignment="Center" Style="{StaticResource TitleTextBlockStyle}" Text="Title"/>
                                <TextBlock Grid.Column="1" VerticalAlignment="Center" Style="{StaticResource CaptionTextBlockStyle}" Text="Display, SemiBold"/>
                                <TextBlock Grid.Column="2" VerticalAlignment="Center" Style="{StaticResource CaptionTextBlockStyle}" Text="28/36 epx"/>
                                <TextBlock Grid.Column="3" VerticalAlignment="Center" FontFamily="Consolas" IsTextSelectionEnabled="True" Style="{StaticResource CaptionTextBlockStyle}" Text="TitleTextBlockStyle"/>
                                <Button Name="CopyTitleTextBlockStyle" Grid.Column="4" Margin="4,2,8,0" Padding="6"
                                        FontFamily="{ThemeResource SymbolThemeFontFamily}" HorizontalAlignment="Left" VerticalAlignment="Center" AutomationProperties.Name="Copy to clipboard"
                                        ToolTipService.ToolTip="Copy to clipboard">
                                    <FontIcon FontSize="16" Glyph="&#xE8C8;"/>
                                </Button>
                            </Grid>
                            <Grid Padding="0,12" MinHeight="68" CornerRadius="{StaticResource ControlCornerRadius}" ColumnDefinitions="272,136,112,194,Auto">
                                <TextBlock Margin="16,0,0,0" VerticalAlignment="Center" Style="{StaticResource TitleLargeTextBlockStyle}" Text="Title Large"/>
                                <TextBlock Grid.Column="1" VerticalAlignment="Center" Style="{StaticResource CaptionTextBlockStyle}" Text="Display, SemiBold"/>
                                <TextBlock Grid.Column="2" VerticalAlignment="Center" Style="{StaticResource CaptionTextBlockStyle}" Text="40/52 epx"/>
                                <TextBlock Grid.Column="3" VerticalAlignment="Center" FontFamily="Consolas" IsTextSelectionEnabled="True" Style="{StaticResource CaptionTextBlockStyle}" Text="TitleLargeTextBlockStyle"/>
                                <Button Name="CopyTitleLargeTextBlockStyle" Grid.Column="4" Margin="4,2,8,0" Padding="6"
                                        FontFamily="{ThemeResource SymbolThemeFontFamily}" HorizontalAlignment="Left" VerticalAlignment="Center" AutomationProperties.Name="Copy to clipboard"
                                        ToolTipService.ToolTip="Copy to clipboard">
                                    <FontIcon FontSize="16" Glyph="&#xE8C8;"/>
                                </Button>
                            </Grid>
                            <Grid Padding="0,12" MinHeight="68" Background="{ThemeResource CardBackgroundFillColorDefaultBrush}"
                                  CornerRadius="{StaticResource ControlCornerRadius}" ColumnDefinitions="272,136,112,194,Auto">
                                <TextBlock Margin="16,0,0,0" VerticalAlignment="Center" Style="{StaticResource DisplayTextBlockStyle}" Text="Display"/>
                                <TextBlock Grid.Column="1" VerticalAlignment="Center" Style="{StaticResource CaptionTextBlockStyle}" Text="Display, SemiBold"/>
                                <TextBlock Grid.Column="2" VerticalAlignment="Center" Style="{StaticResource CaptionTextBlockStyle}" Text="68/92 epx"/>
                                <TextBlock Grid.Column="3" VerticalAlignment="Center" FontFamily="Consolas" IsTextSelectionEnabled="True" Style="{StaticResource CaptionTextBlockStyle}" Text="DisplayTextBlockStyle"/>
                                <Button Name="CopyDisplayTextBlockStyle" Grid.Column="4" Margin="4,2,8,0" Padding="6"
                                        FontFamily="{ThemeResource SymbolThemeFontFamily}" HorizontalAlignment="Left" VerticalAlignment="Center" AutomationProperties.Name="Copy to clipboard"
                                        ToolTipService.ToolTip="Copy to clipboard">
                                    <FontIcon FontSize="16" Glyph="&#xE8C8;"/>
                                </Button>
                            </Grid>
                        </StackPanel>
                    </ScrollViewer>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel

                // The illustration ships in a dark and a light file; upstream picks one per theme with a ThemeDictionaries entry
                let headerImage = try root.findName("HeaderImage") as! Image
                headerImage.source = sampleImage(headerImage.actualTheme == .dark ? "Typography.dark" : "Typography.light", type: "png")
                headerImage.actualThemeChanged.addHandler { sender, _ in
                    let image = sender as! Image
                    image.source = sampleImage(image.actualTheme == .dark ? "Typography.dark" : "Typography.light", type: "png")
                }

                // Each button toggles the teaching tip that targets it
                for index in 1...5 {
                    let button = try root.findName("ShowTypographyButton\\(index)") as! Button
                    let tip = try root.findName("ShowTypographyInfoTooltip\\(index)") as! TeachingTip
                    tip.target = button
                    button.click.addHandler { _, _ in
                        tip.isOpen.toggle()
                    }
                }

                // The copy buttons put the name of the style resource on the clipboard
                for name in [
                    "CaptionTextBlockStyle", "BodyTextBlockStyle", "BodyStrongTextBlockStyle", "BodyLargeTextBlockStyle",
                    "BodyLargeStrongTextBlockStyle", "SubtitleTextBlockStyle", "TitleTextBlockStyle", "TitleLargeTextBlockStyle",
                    "DisplayTextBlockStyle",
                ] {
                    let button = try root.findName("Copy\\(name)") as! Button
                    button.click.addHandler { _, _ in
                        let package = DataPackage()
                        try? package.setText(name)
                        try? Clipboard.setContent(package)
                    }
                }
                """,
            stretches: true,
            wire: { root in
                let headerImage = try root.findName("HeaderImage") as! Image
                headerImage.source = sampleImage(headerImage.actualTheme == .dark ? "Typography.dark" : "Typography.light", type: "png")
                headerImage.actualThemeChanged.addHandler { sender, _ in
                    let image = sender as! Image
                    image.source = sampleImage(image.actualTheme == .dark ? "Typography.dark" : "Typography.light", type: "png")
                }

                // 每个 ⓘ 按钮开关以它为目标的 TeachingTip
                for index in 1...5 {
                    let button = try root.findName("ShowTypographyButton\(index)") as! Button
                    let tip = try root.findName("ShowTypographyInfoTooltip\(index)") as! TeachingTip
                    tip.target = button
                    button.click.addHandler { _, _ in
                        tip.isOpen.toggle()
                    }
                }

                for name in [
                    "CaptionTextBlockStyle", "BodyTextBlockStyle", "BodyStrongTextBlockStyle", "BodyLargeTextBlockStyle",
                    "BodyLargeStrongTextBlockStyle", "SubtitleTextBlockStyle", "TitleTextBlockStyle", "TitleLargeTextBlockStyle",
                    "DisplayTextBlockStyle",
                ] {
                    let button = try root.findName("Copy\(name)") as! Button
                    button.click.addHandler { _, _ in
                        let package = DataPackage()
                        try? package.setText(name)
                        try? Clipboard.setContent(package)
                    }
                }
            })
    }
}
