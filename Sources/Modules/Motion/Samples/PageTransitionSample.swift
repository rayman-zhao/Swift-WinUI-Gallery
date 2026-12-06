import ControlsModule
import RsUI
import WinUI
import WindowsFoundation

/// 页面过渡的示例，对应上游 Samples/PageTransition/PageTransitionPage.xaml，两个示例页对应上游 SamplePages 的 SamplePage1 / SamplePage2。
/// Frame.Navigate 按类型名经 XAML 元数据激活页面，这个应用没有 XAML 编译器、没有自己类型的元数据，内置的 Page 有：
/// 每次导航都激活一个 Page，页面的内容在 navigated 事件里按 parameter 给出。
/// 内置的 Page 类型，Frame 能靠框架自己的元数据激活它：页面过渡和连接动画的示例都导航到它。
let samplePageType = TypeName(name: "Microsoft.UI.Xaml.Controls.Page", kind: .metadata)

enum PageTransitionSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            transitions()
        ]
    }

    private static func transitions() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: optionsXAML)
        return ControlExample(
            header: tr("Page transitions"),
            xaml: """
                <Frame
                    Name="ContentFrame"
                    MinHeight="600"
                    HorizontalAlignment="Stretch">
                    <Frame.ContentTransitions>
                        <TransitionCollection>
                            <NavigationThemeTransition/>
                        </TransitionCollection>
                    </Frame.ContentTransitions>
                </Frame>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! Frame
                // Options: RadioButtons "Transition modes" (Default, Entrance, DrillIn, Suppress, Slide from Right, Slide from Left,
                //         Common, Continuum), Button "Navigate Forward", Button "Navigate Backward"

                // Frame.Navigate activates a page type through XAML metadata. This app has none for its own pages (no XAML compiler),
                // so every navigation activates the built-in Page and gives it its content here; the parameter says which page it is.
                let pageType = TypeName(name: "Microsoft.UI.Xaml.Controls.Page", kind: .metadata)
                root.navigated.addHandler { _, args in
                    (args.content as! Page).content = App.context.requireXaml(withString: samplePageXAML(boxedInt32(args.parameter) ?? 1))
                }

                let transitionInfo = { () -> NavigationTransitionInfo? in
                    switch transitionModes.selectedIndex {
                    case 1: EntranceNavigationTransitionInfo()
                    case 2: DrillInNavigationTransitionInfo()
                    case 3: SuppressNavigationTransitionInfo()
                    case 4: slide(.fromRight)
                    case 5: slide(.fromLeft)
                    case 6: CommonNavigationTransitionInfo()
                    case 7: ContinuumNavigationTransitionInfo()
                    default: nil   // "Default": no override
                    }
                }
                let navigateForward = {
                    // The pages alternate: with one entry in the back stack we are on page 1
                    let page: Int32 = root.backStackDepth.isMultiple(of: 2) ? 2 : 1
                    if let info = transitionInfo() {
                        try? root.navigate(pageType, page, info)
                    } else {
                        try? root.navigate(pageType, page)
                    }
                }
                navigateForwardButton.click.addHandler { _, _ in navigateForward() }   // "Navigate Forward"
                navigateBackwardButton.click.addHandler { _, _ in                      // "Navigate Backward"
                    if root.backStackDepth > 0 { try? root.goBack() }
                }

                // At first, like the upstream page
                try? root.navigate(pageType, Int32(1))
                """,
            options: options,
            stretches: true,
            fillsPage: true,
            wire: { root in
                let frame = root as! Frame
                let transitionModes: RadioButtons = options.requireElement("TransitionModes")
                let forward: Button = options.requireElement("Forward")
                let backward: Button = options.requireElement("Backward")

                // 处理器挂在 Frame 自己的事件上，只从事件参数取页面，不捕获 Frame。
                frame.navigated.addHandler { _, args in
                    guard let args, let page = args.content as? WinUI.Page else { return }
                    page.content = App.context.requireXaml(withString: samplePageXAML(boxedInt32(args.parameter) ?? 1))
                }
                forward.click.addHandler { _, _ in
                    // 同上游：按返回栈深度在两个示例页之间交替。
                    let page: Int32 = frame.backStackDepth.isMultiple(of: 2) ? 2 : 1
                    if let info = transitionInfo(for: transitionModes.selectedIndex) {
                        try? frame.navigate(samplePageType, page, info)
                    } else {
                        try? frame.navigate(samplePageType, page)
                    }
                }
                backward.click.addHandler { _, _ in
                    if frame.backStackDepth > 0 { try? frame.goBack() }
                }
                try? frame.navigate(samplePageType, Int32(1))
            })
    }

    /// 上游按单选框的文字选 NavigationTransitionInfo；这里按下标。"Default" 是 nil：导航时不带过渡参数。
    private static func transitionInfo(for index: Int32) -> NavigationTransitionInfo? {
        switch index {
        case 1: EntranceNavigationTransitionInfo()
        case 2: DrillInNavigationTransitionInfo()
        case 3: SuppressNavigationTransitionInfo()
        case 4: slide(.fromRight)
        case 5: slide(.fromLeft)
        case 6: CommonNavigationTransitionInfo()
        case 7: ContinuumNavigationTransitionInfo()
        default: nil
        }
    }

    private static func slide(_ effect: SlideNavigationTransitionEffect) -> SlideNavigationTransitionInfo {
        let info = SlideNavigationTransitionInfo()
        info.effect = effect
        return info
    }

    /// 导航参数是示例页的编号。
    private static func samplePageXAML(_ page: Int32) -> String {
        page == 2 ? samplePage2XAML : samplePage1XAML
    }

    // 选项栏不进源码显示，经 requireXaml 加载。
    private static let optionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
            <RadioButtons Name="TransitionModes" Header="Transition modes" SelectedIndex="0">
                <RadioButton Content="Default" GroupName="Transition" IsChecked="True"
                             AutomationProperties.Name="Default NavigationTransitionInfo"/>
                <RadioButton Content="Entrance" GroupName="Transition"
                             AutomationProperties.Name="EntranceNavigationTransitionInfo"/>
                <RadioButton Content="DrillIn" GroupName="Transition"
                             AutomationProperties.Name="DrillInNavigationTransitionInfo"/>
                <RadioButton Content="Suppress" GroupName="Transition"
                             AutomationProperties.Name="SuppressNavigationTransitionInfo"/>
                <RadioButton Content="Slide from Right" GroupName="Transition"
                             AutomationProperties.Name="SlideNavigationTransitionInfo From Right"/>
                <RadioButton Content="Slide from Left" GroupName="Transition"
                             AutomationProperties.Name="SlideNavigationTransitionInfo From Left"/>
                <RadioButton Content="Common" GroupName="Transition"
                             AutomationProperties.Name="CommonNavigationTransitionInfo"/>
                <RadioButton Content="Continuum" GroupName="Transition"
                             AutomationProperties.Name="ContinuumNavigationTransitionInfo"/>
            </RadioButtons>
            <TextBlock Margin="0,12,0,8" Text="Navigate"/>
            <Button Name="Forward" Margin="0,0,0,4" HorizontalAlignment="Stretch" Content="Navigate Forward"/>
            <Button Name="Backward" HorizontalAlignment="Stretch" Content="Navigate Backward"/>
        </StackPanel>
        """

    // 上游 SamplePages/SamplePage1.xaml 的内容；连接动画页的第三、四个示例也用这两个页面。
    static let samplePage1XAML = """
        <ScrollViewer xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
            <Grid ColumnDefinitions="Auto,*,*" RowDefinitions="Auto,Auto,Auto,*">
                <Grid Grid.Row="1" Grid.Column="1" MinHeight="150" Margin="6" Background="DarkGray"/>
                <Grid Grid.Row="1" Grid.Column="2" MinHeight="150" Margin="6" Background="LightGray"/>
                <Grid Grid.Row="2" Grid.Column="1" MinHeight="150" Margin="6" Background="LightGray"/>
                <Grid Grid.Row="2" Grid.Column="2" MinHeight="150" Margin="6" Background="DarkGray"/>
                <Grid
                    Name="SourceElement"
                    Grid.Row="1"
                    Grid.RowSpan="2"
                    Grid.Column="0"
                    MinWidth="250"
                    MinHeight="150"
                    Margin="5"
                    Background="{ThemeResource SystemAccentColor}"/>
                <Grid Grid.Row="3" Grid.ColumnSpan="3" Margin="6,12">
                    <TextBlock
                        Style="{ThemeResource BodyTextBlockStyle}"
                        Text="Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat. Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur. Excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia deserunt mollit anim id est laborum."
                        TextWrapping="WrapWholeWords"/>
                </Grid>
            </Grid>
        </ScrollViewer>
        """

    // 上游 SamplePages/SamplePage2.xaml 的内容。
    static let samplePage2XAML = """
        <ScrollViewer xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
            <Grid ColumnDefinitions="Auto,*" RowDefinitions="Auto,Auto">
                <Grid
                    Name="DestinationElement"
                    Grid.Row="1"
                    Grid.Column="0"
                    Width="150"
                    Height="200"
                    MinHeight="150"
                    Margin="12"
                    VerticalAlignment="Top"
                    Background="{ThemeResource SystemAccentColor}"/>
                <StackPanel Name="ContentPanel" Grid.Row="1" Grid.Column="1" MinHeight="200" Margin="12">
                    <TextBlock
                        Margin="0,0,0,12"
                        Style="{ThemeResource TitleTextBlockStyle}"
                        Text="Lorem ipsum dolor sit amet, consectetur adipiscing elit"
                        TextWrapping="WrapWholeWords"/>
                    <TextBlock Text="Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat. Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur. Excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia deserunt mollit anim id est laborum." TextWrapping="WrapWholeWords"/>
                </StackPanel>
            </Grid>
        </ScrollViewer>
        """
}
