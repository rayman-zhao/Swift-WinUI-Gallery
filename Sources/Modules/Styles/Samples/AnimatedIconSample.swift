import ControlsModule
import RsUI
import WinUI

/// AnimatedIcon 的示例，对应上游 Samples/AnimatedIcon/AnimatedIconPage.xaml。
/// 上游从 Kind 组合框的文字反射出动画源的类型，这里按选中的下标取。
enum AnimatedIconSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            inAButton(),
            inANavigationView(),
        ]
    }

    private static func inAButton() -> ControlExample {
        let options: ComboBox = App.context.requireXaml(withString: kindOptionsXAML)
        return ControlExample(
            header: tr("Adding AnimatedIcon to a button"),
            xaml: """
                <StackPanel>
                    <TextBlock TextWrapping="WrapWholeWords"><Span xml:space="preserve"><Run>The following example is a button that the user clicks to load a search experience. The AnimatedIcon consumes the animation created using Adobe AfterEffects and translated into Microsoft.UI.Composition objects using </Run><Hyperlink NavigateUri="https://aka.ms/lottie">Lottie-Windows</Hyperlink><Run>. For guidance on how to properly structure your animation file see the AnimatedIcon Guidance page.</Run></Span></TextBlock>
                    <Button Name="SearchButton" Width="75" AutomationProperties.Name="AnimatedIcon Example">
                        <AnimatedIcon Name="SearchAnimatedIcon">
                            <AnimatedIcon.FallbackIconSource>
                                <SymbolIconSource Symbol="Find"/>
                            </AnimatedIcon.FallbackIconSource>
                        </AnimatedIcon>
                    </Button>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let button = try root.findName("SearchButton") as! Button
                let searchAnimatedIcon = try root.findName("SearchAnimatedIcon") as! AnimatedIcon

                button.pointerEntered.addHandler { _, _ in try? AnimatedIcon.setState(searchAnimatedIcon, "PointerOver") }
                button.pointerExited.addHandler { _, _ in try? AnimatedIcon.setState(searchAnimatedIcon, "Normal") }

                // Options: ComboBox "Kind" with the seven animated visual sources that ship with WinUI; it starts on
                // AnimatedFindVisualSource, so does the icon
                searchAnimatedIcon.source = AnimatedFindVisualSource()
                let kind: ComboBox = options.requireElement("KindComboBox")
                kind.selectionChanged.addHandler { sender, _ in
                    switch Int((sender as! ComboBox).selectedIndex) {
                    case 0: searchAnimatedIcon.source = AnimatedBackVisualSource()
                    case 1: searchAnimatedIcon.source = AnimatedChevronDownSmallVisualSource()
                    case 2: searchAnimatedIcon.source = AnimatedChevronRightDownSmallVisualSource()
                    case 3: searchAnimatedIcon.source = AnimatedChevronUpDownSmallVisualSource()
                    case 4: searchAnimatedIcon.source = AnimatedFindVisualSource()
                    case 5: searchAnimatedIcon.source = AnimatedGlobalNavigationButtonVisualSource()
                    default: searchAnimatedIcon.source = AnimatedSettingsVisualSource()
                    }
                }
                """,
            options: options,
            wire: { root in
                let button = try root.findName("SearchButton") as! Button
                let searchAnimatedIcon = try root.findName("SearchAnimatedIcon") as! AnimatedIcon
                button.pointerEntered.addHandler { _, _ in try? AnimatedIcon.setState(searchAnimatedIcon, "PointerOver") }
                button.pointerExited.addHandler { _, _ in try? AnimatedIcon.setState(searchAnimatedIcon, "Normal") }
                // Options: ComboBox "Kind"，七个 WinUI 自带的动画源；停在 AnimatedFindVisualSource 上，图标也从它起步
                searchAnimatedIcon.source = AnimatedFindVisualSource()
                let kind: ComboBox = options.requireElement("KindComboBox")
                kind.selectionChanged.addHandler { sender, _ in
                    switch Int((sender as! ComboBox).selectedIndex) {
                    case 0: searchAnimatedIcon.source = AnimatedBackVisualSource()
                    case 1: searchAnimatedIcon.source = AnimatedChevronDownSmallVisualSource()
                    case 2: searchAnimatedIcon.source = AnimatedChevronRightDownSmallVisualSource()
                    case 3: searchAnimatedIcon.source = AnimatedChevronUpDownSmallVisualSource()
                    case 4: searchAnimatedIcon.source = AnimatedFindVisualSource()
                    case 5: searchAnimatedIcon.source = AnimatedGlobalNavigationButtonVisualSource()
                    default: searchAnimatedIcon.source = AnimatedSettingsVisualSource()
                    }
                }
            })
    }

    private static func inANavigationView() -> ControlExample {
        ControlExample(
            header: tr("Adding AnimatedIcon to a NavigationView"),
            xaml: """
                <StackPanel>
                    <TextBlock TextWrapping="WrapWholeWords"><Span xml:space="preserve"><Run>If you set an AnimatedIcon as the value of the Icon property, the NavigationViewItem will set the states of the AnimatedIcon for you, according to the states of the control. For guidance on how to properly structure your animation file see the AnimatedIcon Guidance page.</Run><LineBreak/><LineBreak/><Run>For this example, this sets a custom animation GameSettingsIcon that was generated by the LottieGen tool.</Run><LineBreak/><LineBreak/></Span></TextBlock>
                    <NavigationView Name="NavView" IsSettingsVisible="False">
                        <NavigationView.MenuItems>
                            <NavigationViewItem Content="Game Settings">
                                <NavigationViewItem.Icon>
                                    <AnimatedIcon Name="GameSettingsIcon">
                                        <AnimatedIcon.FallbackIconSource>
                                            <FontIconSource Glyph="&#xE713;"/>
                                        </AnimatedIcon.FallbackIconSource>
                                    </AnimatedIcon>
                                </NavigationViewItem.Icon>
                            </NavigationViewItem>
                        </NavigationView.MenuItems>
                    </NavigationView>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let navView = try root.findName("NavView") as! NavigationView
                // The NavigationViewItem sets the icon's states itself; the page must not scroll when the item asks to be brought into view
                navView.bringIntoViewRequested.addHandler { _, args in args?.handled = true }

                let gameSettingsIcon = try root.findName("GameSettingsIcon") as! AnimatedIcon
                gameSettingsIcon.source = AnimatedSettingsVisualSource()
                """,
            wire: { root in
                let navView = try root.findName("NavView") as! NavigationView
                // NavigationViewItem 自己设置图标的状态；条目请求滚进视图时页面不该跟着滚
                navView.bringIntoViewRequested.addHandler { _, args in args?.handled = true }
                let gameSettingsIcon = try root.findName("GameSettingsIcon") as! AnimatedIcon
                gameSettingsIcon.source = AnimatedSettingsVisualSource()
            })
    }

    // 选项栏不进源码显示，经 requireXaml 加载。
    private static let kindOptionsXAML = """
        <ComboBox xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Name="KindComboBox" HorizontalAlignment="Stretch"
                  VerticalAlignment="Center" Header="Kind" SelectedIndex="4">
            <ComboBoxItem Content="AnimatedBackVisualSource"/>
            <ComboBoxItem Content="AnimatedChevronDownSmallVisualSource"/>
            <ComboBoxItem Content="AnimatedChevronRightDownSmallVisualSource"/>
            <ComboBoxItem Content="AnimatedChevronUpDownSmallVisualSource"/>
            <ComboBoxItem Content="AnimatedFindVisualSource"/>
            <ComboBoxItem Content="AnimatedGlobalNavigationButtonVisualSource"/>
            <ComboBoxItem Content="AnimatedSettingsVisualSource"/>
        </ComboBox>
        """
}
