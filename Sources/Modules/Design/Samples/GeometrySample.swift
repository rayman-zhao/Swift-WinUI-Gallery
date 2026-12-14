import ControlsModule
import RsUI
import UWP
import WinUI

/// Geometry 的示例，对应上游 Samples/Geometry/GeometryPage.xaml。
/// 上游的行样式 DesignRowCardStyle、DesignRowLightCardStyle 是应用级资源，XamlReader 加载的一段 XAML 里没有，写在本示例的 Resources 里；
/// 上游的 CopyButton 是应用自己的控件，这里是一个图标按钮。
/// 示意图上游在主题字典里按主题取深浅两套图片，这里在代码里加载。
enum GeometrySample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [intro(), cornerRadius()]
    }

    private static func intro() -> ControlExample {
        ControlExample(
            header: "",
            xaml: """
                <RichTextBlock>
                    <Paragraph>
                        <Run Text="Geometry describes the shape, size and position of UI elements on screen. These fundamental design elements help experiences feel coherent across the entire design system. WinUI uses three levels of rounding depending on what UI component is being rounded and how that component is arranged relative to neighboring elements."/>
                        <Run Text="You can reference built-in corner radii styles using:"/>
                        <Run FontStyle="Italic">CornerRadius="{StaticResource ControlCornerRadius}"</Run>
                        <Run Text="."/>
                    </Paragraph>
                </RichTextBlock>
                """)
    }

    /// 上游这一页显示的源码只有两行 `<Grid CornerRadius="…"/>`；XAML 栏显示的是实际加载的整段。
    private static func cornerRadius() -> ControlExample {
        ControlExample(
            header: tr("Geometry"),
            xaml: """
                <StackPanel>
                    <ScrollViewer HorizontalScrollBarVisibility="Auto" HorizontalScrollMode="Auto" VerticalScrollBarVisibility="Hidden">
                        <Canvas Width="505" Height="271">
                            <Image Name="HeaderImage" Height="271" Canvas.ZIndex="0"/>
                            <Button Name="ShowGeometryButton1" Canvas.Left="16" Canvas.Top="16" Padding="4" Canvas.ZIndex="1"
                                    AutomationProperties.Name="Show Geometry" ToolTipService.ToolTip="8px">
                                <FontIcon FontSize="16" Glyph="&#xE946;"/>
                            </Button>
                            <TeachingTip Name="ShowGeometryInfoTooltip1" Title="8px" Subtitle="OverlayCornerRadius"/>
                            <Button Name="ShowGeometryButton2" Canvas.Left="16" Canvas.Top="148" Padding="4" Canvas.ZIndex="1"
                                    AutomationProperties.Name="Show Geometry" ToolTipService.ToolTip="Body">
                                <FontIcon FontSize="16" Glyph="&#xE946;"/>
                            </Button>
                            <TeachingTip Name="ShowGeometryInfoTooltip2" Title="0px"/>
                            <Button Name="ShowGeometryButton3" Canvas.Left="240" Canvas.Top="168" Padding="4" Canvas.ZIndex="1"
                                    AutomationProperties.Name="Show geometry" ToolTipService.ToolTip="4px">
                                <FontIcon FontSize="16" Glyph="&#xE946;"/>
                            </Button>
                            <TeachingTip Name="ShowGeometryInfoTooltip3" Title="4px" Subtitle="ControlCornerRadius"/>
                        </Canvas>
                    </ScrollViewer>
                    <ScrollViewer HorizontalScrollBarVisibility="Auto" HorizontalScrollMode="Auto" VerticalScrollBarVisibility="Hidden">
                        <StackPanel xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
                            <StackPanel.Resources>
                                <Style x:Key="DesignRowCardStyle" TargetType="Grid">
                                    <Setter Property="HorizontalAlignment" Value="Stretch"/>
                                    <Setter Property="MinHeight" Value="68"/>
                                    <Setter Property="CornerRadius" Value="{StaticResource ControlCornerRadius}"/>
                                </Style>
                                <Style x:Key="DesignRowLightCardStyle" TargetType="Grid" BasedOn="{StaticResource DesignRowCardStyle}">
                                    <Setter Property="Background" Value="{ThemeResource CardBackgroundFillColorDefaultBrush}"/>
                                </Style>
                            </StackPanel.Resources>
                            <Grid Margin="0,48,0,24" HorizontalAlignment="Stretch">
                                <Grid.ColumnDefinitions>
                                    <ColumnDefinition Width="148"/>
                                    <ColumnDefinition Width="*" MaxWidth="400"/>
                                    <ColumnDefinition Width="112"/>
                                </Grid.ColumnDefinitions>
                                <TextBlock Margin="16,0,0,0" Foreground="{ThemeResource TextFillColorSecondaryBrush}" Style="{StaticResource CaptionTextBlockStyle}" Text="Corner radius"/>
                                <TextBlock Grid.Column="1" Foreground="{ThemeResource TextFillColorSecondaryBrush}" Style="{StaticResource CaptionTextBlockStyle}" Text="Usage"/>
                                <TextBlock Grid.Column="2" Foreground="{ThemeResource TextFillColorSecondaryBrush}" Style="{StaticResource CaptionTextBlockStyle}" Text="Style"/>
                            </Grid>
                            <Grid HorizontalAlignment="Stretch" Style="{StaticResource DesignRowLightCardStyle}">
                                <Grid.ColumnDefinitions>
                                    <ColumnDefinition Width="148"/>
                                    <ColumnDefinition Width="*" MaxWidth="400"/>
                                    <ColumnDefinition Width="160"/>
                                    <ColumnDefinition Width="Auto"/>
                                </Grid.ColumnDefinitions>
                                <StackPanel Orientation="Horizontal" Spacing="12">
                                    <Border Width="20" Height="20" Margin="16,0,0,0" Background="{ThemeResource AccentFillColorDefaultBrush}"
                                            CornerRadius="{StaticResource OverlayCornerRadius}"/>
                                    <TextBlock VerticalAlignment="Center" Text="8px"/>
                                </StackPanel>
                                <TextBlock Grid.Column="1" VerticalAlignment="Center" Style="{StaticResource CaptionTextBlockStyle}" Text="Top-level containers such as app windows, flyouts, cards and dialogs."/>
                                <TextBlock Grid.Column="2" VerticalAlignment="Center" FontFamily="Consolas" IsTextSelectionEnabled="True" Style="{StaticResource CaptionTextBlockStyle}" Text="OverlayCornerRadius"/>
                                <Button Name="CopyOverlayResourceToClipboardButton" Grid.Column="3" Margin="4,2,8,0" Padding="6"
                                        FontFamily="{ThemeResource SymbolThemeFontFamily}" HorizontalAlignment="Left" VerticalAlignment="Center" AutomationProperties.Name="Copy to clipboard"
                                        ToolTipService.ToolTip="Copy to clipboard">
                                    <FontIcon FontSize="16" Glyph="&#xE8C8;"/>
                                </Button>
                            </Grid>
                            <Grid HorizontalAlignment="Stretch" Style="{StaticResource DesignRowCardStyle}">
                                <Grid.ColumnDefinitions>
                                    <ColumnDefinition Width="148"/>
                                    <ColumnDefinition Width="*" MaxWidth="400"/>
                                    <ColumnDefinition Width="160"/>
                                    <ColumnDefinition Width="Auto"/>
                                </Grid.ColumnDefinitions>
                                <StackPanel Orientation="Horizontal" Spacing="12">
                                    <Border Width="20" Height="20" Margin="16,0,0,0" Background="{ThemeResource AccentFillColorDefaultBrush}"
                                            CornerRadius="{StaticResource ControlCornerRadius}"/>
                                    <TextBlock VerticalAlignment="Center" Text="4px"/>
                                </StackPanel>
                                <TextBlock Grid.Column="1" VerticalAlignment="Center" Style="{StaticResource CaptionTextBlockStyle}" Text="In-page elements such as controls and list backplates."/>
                                <TextBlock Grid.Column="2" VerticalAlignment="Center" FontFamily="Consolas" IsTextSelectionEnabled="True" Style="{StaticResource CaptionTextBlockStyle}" Text="ControlCornerRadius"/>
                                <Button Name="CopyControlResourceToClipboardButton" Grid.Column="3" Margin="4,2,8,0" Padding="6"
                                        FontFamily="{ThemeResource SymbolThemeFontFamily}" HorizontalAlignment="Left" VerticalAlignment="Center" AutomationProperties.Name="Copy to clipboard"
                                        ToolTipService.ToolTip="Copy to clipboard">
                                    <FontIcon FontSize="16" Glyph="&#xE8C8;"/>
                                </Button>
                            </Grid>
                            <Grid HorizontalAlignment="Stretch" Style="{StaticResource DesignRowLightCardStyle}">
                                <Grid.ColumnDefinitions>
                                    <ColumnDefinition Width="148"/>
                                    <ColumnDefinition Width="*" MaxWidth="400"/>
                                    <ColumnDefinition Width="160"/>
                                    <ColumnDefinition Width="Auto"/>
                                </Grid.ColumnDefinitions>
                                <StackPanel Orientation="Horizontal" Spacing="12">
                                    <Border Width="20" Height="20" Margin="16,0,0,0" Background="{ThemeResource AccentFillColorDefaultBrush}"/>
                                    <TextBlock VerticalAlignment="Center" Text="0px"/>
                                </StackPanel>
                                <TextBlock Grid.Column="1" VerticalAlignment="Center" Style="{StaticResource CaptionTextBlockStyle}" Text="Straight edges that intersect with other straight edges."/>
                                <TextBlock Grid.Column="2" VerticalAlignment="Center" FontFamily="Consolas" Style="{StaticResource CaptionTextBlockStyle}" Text="N/a"/>
                            </Grid>
                        </StackPanel>
                    </ScrollViewer>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel

                // The illustration ships in a dark and a light file; upstream picks one per theme with a ThemeDictionaries entry
                let headerImage = try root.findName("HeaderImage") as! Image
                headerImage.source = sampleImage(headerImage.actualTheme == .dark ? "Geometry.dark" : "Geometry.light", type: "png")
                headerImage.actualThemeChanged.addHandler { sender, _ in
                    let image = sender as! Image
                    image.source = sampleImage(image.actualTheme == .dark ? "Geometry.dark" : "Geometry.light", type: "png")
                }

                // Each button toggles the teaching tip that targets it
                for index in 1...3 {
                    let button = try root.findName("ShowGeometryButton\\(index)") as! Button
                    let tip = try root.findName("ShowGeometryInfoTooltip\\(index)") as! TeachingTip
                    tip.target = button
                    button.click.addHandler { _, _ in
                        tip.isOpen.toggle()
                    }
                }

                // The copy buttons put the name of the corner radius resource on the clipboard
                for (name, buttonName) in [
                    ("OverlayCornerRadius", "CopyOverlayResourceToClipboardButton"),
                    ("ControlCornerRadius", "CopyControlResourceToClipboardButton"),
                ] {
                    let button = try root.findName(buttonName) as! Button
                    button.click.addHandler { _, _ in
                        let package = DataPackage()
                        try? package.setText(name)
                        try? Clipboard.setContent(package)
                    }
                }
                """,
            wire: { root in
                let headerImage = try root.findName("HeaderImage") as! Image
                headerImage.source = sampleImage(headerImage.actualTheme == .dark ? "Geometry.dark" : "Geometry.light", type: "png")
                headerImage.actualThemeChanged.addHandler { sender, _ in
                    let image = sender as! Image
                    image.source = sampleImage(image.actualTheme == .dark ? "Geometry.dark" : "Geometry.light", type: "png")
                }

                // 每个 ⓘ 按钮开关以它为目标的 TeachingTip
                for index in 1...3 {
                    let button = try root.findName("ShowGeometryButton\(index)") as! Button
                    let tip = try root.findName("ShowGeometryInfoTooltip\(index)") as! TeachingTip
                    tip.target = button
                    button.click.addHandler { _, _ in
                        tip.isOpen.toggle()
                    }
                }

                for (name, buttonName) in [
                    ("OverlayCornerRadius", "CopyOverlayResourceToClipboardButton"),
                    ("ControlCornerRadius", "CopyControlResourceToClipboardButton"),
                ] {
                    let button = try root.findName(buttonName) as! Button
                    button.click.addHandler { _, _ in
                        let package = DataPackage()
                        try? package.setText(name)
                        try? Clipboard.setContent(package)
                    }
                }
            })
    }
}
