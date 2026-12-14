import ControlsModule
import RsUI
import WinUI

/// Spacing 的示例，对应上游 Samples/Spacing/SpacingPage.xaml。上游这一页没有 ControlExample：说明文字、两张示意图和一张间距表
/// 直接排在页面上，这里整页放进一张没有标题的示例卡片，随页面滚动。
/// 上游给表格外面和隔行套的是应用级的样式（GalleryTileGridStyle、DesignRowCardStyle、DesignRowLightCardStyle），
/// XamlReader 加载的一段 XAML 里没有应用资源，这里写在本页的 Resources 里，外框的样式展开成属性。
/// 示意图上游在主题字典里按主题取深浅两套图片，这里在代码里加载。
enum SpacingSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [page()]
    }

    private static func page() -> ControlExample {
        ControlExample(
            header: "",
            xaml: """
                <Grid xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml" RowDefinitions="Auto,Auto,*">
                    <Grid.Resources>
                        <Style x:Key="ValueTextStyle" TargetType="TextBlock">
                            <Setter Property="Margin" Value="16,0,0,0"/>
                            <Setter Property="VerticalAlignment" Value="Center"/>
                        </Style>
                        <Style x:Key="DescriptionTextStyle" TargetType="TextBlock" BasedOn="{StaticResource CaptionTextBlockStyle}">
                            <Setter Property="Grid.Column" Value="2"/>
                            <Setter Property="TextWrapping" Value="Wrap"/>
                            <Setter Property="VerticalAlignment" Value="Center"/>
                        </Style>
                        <Style x:Key="VisualBorderStyle" TargetType="Border">
                            <Setter Property="Grid.Column" Value="1"/>
                            <Setter Property="CornerRadius" Value="{StaticResource ControlCornerRadius}"/>
                            <Setter Property="Height" Value="20"/>
                            <Setter Property="HorizontalAlignment" Value="Left"/>
                            <Setter Property="Background" Value="{ThemeResource AccentFillColorDefaultBrush}"/>
                        </Style>
                        <Style x:Key="DesignRowCardStyle" TargetType="Grid">
                            <Setter Property="HorizontalAlignment" Value="Stretch"/>
                            <Setter Property="MinHeight" Value="68"/>
                            <Setter Property="CornerRadius" Value="{StaticResource ControlCornerRadius}"/>
                        </Style>
                        <Style x:Key="DesignRowLightCardStyle" TargetType="Grid" BasedOn="{StaticResource DesignRowCardStyle}">
                            <Setter Property="Background" Value="{ThemeResource CardBackgroundFillColorDefaultBrush}"/>
                        </Style>
                    </Grid.Resources>
                    <RichTextBlock>
                        <Paragraph>
                            <Run Text="The use of consistently sized spacing and gutters semantically groups an experience into separate components. These values map to our rounded corner logic and together help create a cohesive and usable layout."/>
                            <Run Text="A best practice in design is to use a 4px grid. This means that any spacing or sizing should be a multiple of 4. This helps to create a consistent and harmonious layout and these values are easy to scale."/>
                            <LineBreak/>
                            <Run Text="Below, you can find a few examples of common layout types with highlighted spacing values (in epx)."/>
                        </Paragraph>
                    </RichTextBlock>
                    <ScrollView Grid.Row="1" Margin="0,24,0,0">
                        <StackPanel Margin="0,0,0,16" Orientation="Horizontal" Spacing="36">
                            <Grid VerticalAlignment="Top" RowDefinitions="Auto,*" RowSpacing="12">
                                <TextBlock HorizontalAlignment="Center" Style="{StaticResource SubtitleTextBlockStyle}" Text="Page with cards layout"/>
                                <Image Name="CardsImage" Grid.Row="1" AutomationProperties.Name="Example of spacing in a page with cards layout"/>
                            </Grid>
                            <Grid VerticalAlignment="Top" RowDefinitions="Auto,*" RowSpacing="12">
                                <TextBlock HorizontalAlignment="Center" Style="{StaticResource SubtitleTextBlockStyle}" Text="Form layout"/>
                                <Image Name="DialogImage" Grid.Row="1" AutomationProperties.Name="Example of spacing in a form layout"/>
                            </Grid>
                        </StackPanel>
                    </ScrollView>
                    <Grid Grid.Row="2" Margin="0,36,0,0" Background="{ThemeResource SolidBackgroundFillColorBaseBrush}"
                          BorderBrush="{ThemeResource CardStrokeColorDefaultBrush}" BorderThickness="1"
                          CornerRadius="{StaticResource OverlayCornerRadius}">
                        <ScrollViewer HorizontalScrollBarVisibility="Auto" HorizontalScrollMode="Auto" VerticalScrollBarVisibility="Hidden">
                            <StackPanel Padding="12,24,12,12">
                                <Grid Margin="16,0,0,0" HorizontalAlignment="Stretch">
                                    <Grid.ColumnDefinitions>
                                        <ColumnDefinition Width="206"/>
                                        <ColumnDefinition Width="*" MaxWidth="400"/>
                                    </Grid.ColumnDefinitions>
                                    <TextBlock Foreground="{ThemeResource TextFillColorSecondaryBrush}" Style="{StaticResource CaptionTextBlockStyle}" Text="Value"/>
                                    <TextBlock Grid.Column="1" Foreground="{ThemeResource TextFillColorSecondaryBrush}" Style="{StaticResource CaptionTextBlockStyle}" Text="Usage"/>
                                </Grid>
                                <Grid Margin="0,24,0,0" ColumnDefinitions="86,136,*" Style="{StaticResource DesignRowLightCardStyle}">
                                    <TextBlock Style="{StaticResource ValueTextStyle}" Text="4epx"/>
                                    <Border Width="4" Style="{StaticResource VisualBorderStyle}"/>
                                    <TextBlock Style="{StaticResource DescriptionTextStyle}" Text="Spacing used for compact sizing."/>
                                </Grid>
                                <Grid ColumnDefinitions="86,136,*" Style="{StaticResource DesignRowCardStyle}">
                                    <TextBlock Style="{StaticResource ValueTextStyle}" Text="8epx"/>
                                    <Border Width="8" Style="{StaticResource VisualBorderStyle}"/>
                                    <TextBlock Style="{StaticResource DescriptionTextStyle}" Text="Spacing between UI controls, control + label."/>
                                </Grid>
                                <Grid ColumnDefinitions="86,136,*" Style="{StaticResource DesignRowLightCardStyle}">
                                    <TextBlock Style="{StaticResource ValueTextStyle}" Text="12epx"/>
                                    <Border Width="12" Style="{StaticResource VisualBorderStyle}"/>
                                    <TextBlock Style="{StaticResource DescriptionTextStyle}" Text="Spacing between control + header, surface and edge text, text sections."/>
                                </Grid>
                                <Grid ColumnDefinitions="86,136,*" Style="{StaticResource DesignRowCardStyle}">
                                    <TextBlock Style="{StaticResource ValueTextStyle}" Text="16epx"/>
                                    <Border Width="16" Style="{StaticResource VisualBorderStyle}"/>
                                    <TextBlock Style="{StaticResource DescriptionTextStyle}" Text="Padding used in list styles, cards."/>
                                </Grid>
                                <Grid ColumnDefinitions="86,136,*" Style="{StaticResource DesignRowLightCardStyle}">
                                    <TextBlock Style="{StaticResource ValueTextStyle}" Text="24epx"/>
                                    <Border Width="24" Style="{StaticResource VisualBorderStyle}"/>
                                    <TextBlock Style="{StaticResource DescriptionTextStyle}" Text="Spacing between content sections."/>
                                </Grid>
                                <Grid ColumnDefinitions="86,136,*" Style="{StaticResource DesignRowCardStyle}">
                                    <TextBlock Style="{StaticResource ValueTextStyle}" Text="36epx"/>
                                    <Border Width="36" Style="{StaticResource VisualBorderStyle}"/>
                                    <TextBlock Style="{StaticResource DescriptionTextStyle}" Text="Padding on pages."/>
                                </Grid>
                                <Grid ColumnDefinitions="86,136,*" Style="{StaticResource DesignRowLightCardStyle}">
                                    <TextBlock Style="{StaticResource ValueTextStyle}" Text="48epx"/>
                                    <Border Width="48" Style="{StaticResource VisualBorderStyle}"/>
                                    <TextBlock Style="{StaticResource DescriptionTextStyle}" Text="Spacing between page sections with title."/>
                                </Grid>
                            </StackPanel>
                        </ScrollViewer>
                    </Grid>
                </Grid>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! Grid

                // The illustrations ship in a dark and a light file; upstream picks one per theme with a ThemeDictionaries entry
                let cardsImage = try root.findName("CardsImage") as! Image
                cardsImage.source = sampleImage(cardsImage.actualTheme == .dark ? "Cards.dark" : "Cards.light", type: "png")
                cardsImage.actualThemeChanged.addHandler { sender, _ in
                    let image = sender as! Image
                    image.source = sampleImage(image.actualTheme == .dark ? "Cards.dark" : "Cards.light", type: "png")
                }
                let dialogImage = try root.findName("DialogImage") as! Image
                dialogImage.source = sampleImage(dialogImage.actualTheme == .dark ? "Dialog.dark" : "Dialog.light", type: "png")
                dialogImage.actualThemeChanged.addHandler { sender, _ in
                    let image = sender as! Image
                    image.source = sampleImage(image.actualTheme == .dark ? "Dialog.dark" : "Dialog.light", type: "png")
                }
                """,
            wire: { root in
                let cardsImage = try root.findName("CardsImage") as! Image
                cardsImage.source = sampleImage(cardsImage.actualTheme == .dark ? "Cards.dark" : "Cards.light", type: "png")
                cardsImage.actualThemeChanged.addHandler { sender, _ in
                    let image = sender as! Image
                    image.source = sampleImage(image.actualTheme == .dark ? "Cards.dark" : "Cards.light", type: "png")
                }
                let dialogImage = try root.findName("DialogImage") as! Image
                dialogImage.source = sampleImage(dialogImage.actualTheme == .dark ? "Dialog.dark" : "Dialog.light", type: "png")
                dialogImage.actualThemeChanged.addHandler { sender, _ in
                    let image = sender as! Image
                    image.source = sampleImage(image.actualTheme == .dark ? "Dialog.dark" : "Dialog.light", type: "png")
                }
            })
    }
}
