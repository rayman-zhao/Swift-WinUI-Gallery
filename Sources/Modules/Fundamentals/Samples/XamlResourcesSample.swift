import ControlsModule
import Foundation
import RsUI
import WinUI
import WindowsFoundation

/// XamlResources 的示例，对应上游 Samples/XamlResources/XamlResourcesPage.xaml。
/// 上游在 App.xaml 里定义应用级的 PrimaryColor；这里没有应用级的 XAML 字典，示例的第一个示例把它和页面级资源放在一起。
/// 上游第四个示例用实验性的 FrameworkElement.SetThemeResourceBinding，没有做。
/// TODO: SetThemeResourceBinding 稳定后补上第四个示例 Set a ThemeResource from code。
enum XamlResourcesSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            ControlExample(
                header: tr("XamlResources"),
                prose: """
                    <StackPanel Spacing="12">
                        <TextBlock Style="{ThemeResource SubtitleTextBlockStyle}" AutomationProperties.HeadingLevel="Level2"
                                   Text="Creating and using XAML resources"/>

                        <RichTextBlock>
                            <Paragraph>
                                <Run Text="XAML Resources are defined using the"/>
                                <Run FontFamily="Consolas" Text="ResourceDictionary"/>
                                <Run Text="element. The important parts are"/>
                                <Run FontWeight="SemiBold" Text="the resource's key"/>
                                <Run Text="(a unique identifier) and"/>
                                <Run FontWeight="SemiBold" Text="the value"/>
                                <Run Text="(like a color or brush)."/>
                            </Paragraph>
                        </RichTextBlock>

                        <RichTextBlock>
                            <Paragraph>• App-level: Resources are defined globally, accessible throughout the application.</Paragraph>
                            <Paragraph>• Page-level: Resources are defined specific to a particular page.</Paragraph>
                            <Paragraph>• Control-level: Resources are defined local to a specific control, such as a Button or Grid.</Paragraph>
                        </RichTextBlock>

                        <RichTextBlock>
                            <Paragraph FontWeight="SemiBold">Tips</Paragraph>
                            <Paragraph>• Naming: descriptive keys should always be used for resources to make them easier to identify.</Paragraph>
                            <Paragraph>• Scope: Resources should be defined at the narrowest scope possible to improve maintainability.</Paragraph>
                            <Paragraph>
                                <Run Text="• Access:"/>
                                <Run FontFamily="Consolas" Text="{}{StaticResource Key}"/>
                                <Run Text="is used in XAML for most cases, and"/>
                                <Run FontFamily="Consolas" Text="Resources[&quot;Key&quot;]"/>
                                <Run Text=" is used in C# for runtime access."/>
                            </Paragraph>
                        </RichTextBlock>
                    </StackPanel>
                    """,
                xaml: """
                    <StackPanel xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
                        <StackPanel.Resources>
                            <!--  Upstream defines PrimaryColor in App.xaml; markup loaded from a string has none,
                                  so it sits next to the page-level brushes  -->
                            <Color x:Key="PrimaryColor">#0078D4</Color>
                            <SolidColorBrush x:Key="HighlightBrush" Color="#A94DC1"/>
                            <SolidColorBrush x:Key="FontColor" Color="White"/>
                        </StackPanel.Resources>

                        <!--  StackPanel using the application-level resource 'PrimaryColor'  -->
                        <StackPanel Padding="8" Background="{StaticResource PrimaryColor}" CornerRadius="{StaticResource ControlCornerRadius}">
                            <TextBlock FontSize="24" Foreground="White" Text="Using application-level resources"/>

                            <!--  StackPanel using the page-level resource 'HighlightBrush'  -->
                            <StackPanel Margin="8" Padding="8" Background="{StaticResource HighlightBrush}"
                                        CornerRadius="{StaticResource ControlCornerRadius}">
                                <TextBlock FontSize="18" Foreground="{StaticResource FontColor}" Text="Using page-level resources"/>

                                <!--  StackPanel with control-level resources defined within its own Resources  -->
                                <StackPanel Name="ControlPanel" Margin="8" Padding="8" CornerRadius="{StaticResource ControlCornerRadius}">
                                    <StackPanel.Resources>
                                        <!--  Define control-level resources for font size and text  -->
                                        <Color x:Key="BackgroundColor">#E2241A</Color>
                                        <x:String x:Key="Description">Using control-level resources</x:String>
                                    </StackPanel.Resources>
                                    <Grid Padding="8" Background="{StaticResource BackgroundColor}" CornerRadius="{StaticResource ControlCornerRadius}">
                                        <TextBlock Foreground="White" Text="{StaticResource Description}"/>
                                    </Grid>
                                </StackPanel>
                            </StackPanel>
                        </StackPanel>
                    </StackPanel>
                    """,
                swift: """
                    let root = try XamlReader.load(xaml) as! StackPanel
                    let controlPanel = try root.findName("ControlPanel") as! StackPanel

                    // Runtime access to the three scopes. Colors and strings come back boxed; a brush is an object.
                    let primaryColor = boxedColor(root.resources.lookup("PrimaryColor"))
                    let highlightBrush = root.resources.lookup("HighlightBrush") as! SolidColorBrush
                    let welcomeMessage = boxedString(controlPanel.resources.lookup("Description"))
                    _ = (primaryColor, highlightBrush, welcomeMessage)
                    """,
                wire: { root in
                    let controlPanel = try root.findName("ControlPanel") as! StackPanel
                    let primaryColor = boxedColor(root.resources.lookup("PrimaryColor"))
                    let highlightBrush = root.resources.lookup("HighlightBrush") as! SolidColorBrush
                    let welcomeMessage = boxedString(controlPanel.resources.lookup("Description"))
                    _ = (primaryColor, highlightBrush, welcomeMessage)
                }),
            ControlExample(
                header: tr("StaticResource versus ThemeResource"),
                prose: """
                    <StackPanel Spacing="12">
                        <TextBlock Style="{ThemeResource SubtitleTextBlockStyle}" AutomationProperties.HeadingLevel="Level2" Text="Theme resources"/>
                        <RichTextBlock>
                            <Paragraph>
                                WinUI 3 includes built-in theme resources for commonly used colors. See all brushes on the
                                <Hyperlink Name="ColorPageLink">Color page</Hyperlink>.
                            </Paragraph>
                        </RichTextBlock>

                        <RichTextBlock>
                            <Paragraph>
                                <Run Text="•"/>
                                <Run FontWeight="SemiBold" Text="ThemeResource"/>
                                <Run Text="is used for dynamic theme-based updates."/>
                            </Paragraph>
                            <Paragraph>
                                <Run Text="•"/>
                                <Run FontWeight="SemiBold" Text="ThemeDictionaries"/>
                                <Run Text="are defined to provide different values for light and dark themes."/>
                            </Paragraph>
                            <Paragraph>• A fallback value should always be provided to ensure compatibility with undefined themes.</Paragraph>
                            <Paragraph>
                                <Run Text="•"/>
                                <Run FontFamily="Consolas" Text="SetThemeResourceBinding"/>
                                <Run Text="(experimental) applies a ThemeResource from code, so the value updates when the theme changes."/>
                            </Paragraph>
                        </RichTextBlock>
                    </StackPanel>
                    """,
                xaml: """
                    <StackPanel Spacing="8">
                        <InfoBar Message="Toggle the theme using the theme switch button in the top right corner."
                                 IsClosable="False" IsOpen="True" HorizontalAlignment="Left">
                            <InfoBar.IconSource>
                                <FontIconSource Glyph="&#xE793;"/>
                            </InfoBar.IconSource>
                        </InfoBar>

                        <Grid Background="{StaticResource SolidBackgroundFillColorBaseBrush}">
                            <TextBlock FontSize="16" Foreground="{StaticResource TextFillColorPrimaryBrush}"
                                       Text="StaticResource uses the value defined when the app starts and does not update when the theme changes."
                                       TextWrapping="Wrap"/>
                        </Grid>

                        <Grid Background="{ThemeResource SolidBackgroundFillColorBaseBrush}">
                            <TextBlock FontSize="16" Foreground="{ThemeResource TextFillColorPrimaryBrush}"
                                       Text="ThemeResource adapts automatically to the current theme. If the app switches from light to dark, the color defined by ThemeResource changes."
                                       TextWrapping="Wrap"/>
                        </Grid>
                    </StackPanel>
                    """,
                wireProse: { prose in
                    let link = try prose.findName("ColorPageLink") as! Hyperlink
                    link.click.addHandler { _, _ in context.open(URL(string: "rs://controls/item/Color")!) }
                }),
            ControlExample(
                header: tr("Define a new theme resource"),
                xaml: """
                    <StackPanel xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml" Spacing="12">
                        <InfoBar Message="Toggle the theme using the theme switch button in the top right corner."
                                 IsClosable="False" IsOpen="True" HorizontalAlignment="Left">
                            <InfoBar.IconSource>
                                <FontIconSource Glyph="&#xE793;"/>
                            </InfoBar.IconSource>
                        </InfoBar>

                        <Grid Name="ThemeGrid">
                            <Grid.Resources>
                                <ResourceDictionary>
                                    <ResourceDictionary.ThemeDictionaries>
                                        <ResourceDictionary x:Key="Default">
                                            <SolidColorBrush x:Key="BackgroundBrush" Color="#EEE"/>
                                            <SolidColorBrush x:Key="TextBrush" Color="#333"/>
                                            <x:String x:Key="ThemeString">Light theme</x:String>
                                            <ImageSource x:Key="ImageSource">ms-appx:///Assets/SampleMedia/Light_Image.png</ImageSource>
                                        </ResourceDictionary>
                                        <ResourceDictionary x:Key="Dark">
                                            <SolidColorBrush x:Key="BackgroundBrush" Color="#333"/>
                                            <SolidColorBrush x:Key="TextBrush" Color="#EEE"/>
                                            <x:String x:Key="ThemeString">Dark theme</x:String>
                                            <ImageSource x:Key="ImageSource">ms-appx:///Assets/SampleMedia/Dark_Image.png</ImageSource>
                                        </ResourceDictionary>
                                    </ResourceDictionary.ThemeDictionaries>
                                </ResourceDictionary>
                            </Grid.Resources>
                            <StackPanel MaxWidth="700" Padding="8" HorizontalAlignment="Center" VerticalAlignment="Center"
                                        Background="{ThemeResource BackgroundBrush}" CornerRadius="{StaticResource ControlCornerRadius}" Spacing="4">
                                <TextBlock Foreground="{ThemeResource TextBrush}" Style="{StaticResource SubtitleTextBlockStyle}"
                                           Text="{ThemeResource ThemeString}"/>
                                <Grid CornerRadius="{StaticResource ControlCornerRadius}">
                                    <Image Source="{ThemeResource ImageSource}"/>
                                </Grid>
                            </StackPanel>
                        </Grid>
                    </StackPanel>
                    """,
                swift: """
                    let root = try XamlReader.load(xaml) as! StackPanel
                    let grid = try root.findName("ThemeGrid") as! Grid

                    // ms-appx cannot reach the SwiftPM bundle: the ImageSource objects the markup created are pointed at the
                    // bundle's copies. They stay in the theme dictionaries, so a theme change still takes the new theme's one.
                    let dictionaries = grid.resources.themeDictionaries!
                    for (key, name) in [("Default", "Light_Image"), ("Dark", "Dark_Image")] {
                        let source = (dictionaries.lookup(key) as? ResourceDictionary)?.lookup("ImageSource") as? BitmapImage
                        source?.uriSource = sampleImage(name, type: "png").uriSource
                    }
                    """,
                wire: { root in
                    let grid = try root.findName("ThemeGrid") as! Grid
                    let dictionaries = grid.resources.themeDictionaries!
                    for (key, name) in [("Default", "Light_Image"), ("Dark", "Dark_Image")] {
                        let source = (dictionaries.lookup(key) as? ResourceDictionary)?.lookup("ImageSource") as? BitmapImage
                        source?.uriSource = sampleImage(name, type: "png").uriSource
                    }
                }),
        ]
    }
}
