import ControlsModule
import Foundation
import RsUI
import UWP
import WinAppSDK
import WinUI

/// AppWindowTitleBar 的示例，对应上游 Samples/AppWindowTitleBar/AppWindowTitleBarPage.xaml。
/// 窗口开着的时候按钮禁用，选项的改动即时作用在开着的窗口上。显示的源码是静态的，取选项的初始值（上游用 Substitutions 写回当前值）。
/// 上游的 ColorSelector（带色块的 SplitButton，弹出 ColorPicker）这里直接写在选项栏里。
enum AppWindowTitleBarSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [introduction(context), colorCustomization(), extendingContent(), preferredTheme()]
    }

    private static func introduction(_ context: WindowContext) -> ControlExample {
        ControlExample(
            header: "",
            xaml: """
                <TextBlock Margin="0,8,0,0" TextWrapping="Wrap">
                    <Run Text="For the default title bar and basic scenarios, use the"/>
                    <Hyperlink Name="TitleBarLink">
                        <Run Text="TitleBar"/>
                    </Hyperlink>
                    <Run Text="control."/>
                </TextBlock>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! TextBlock
                // The link opens the TitleBar page, like upstream's Hyperlink.Click handler
                let titleBarLink = try root.findName("TitleBarLink") as! Hyperlink
                titleBarLink.click.addHandler { _, _ in
                    context.open(URL(string: "rs://controls/item/TitleBar")!)
                }
                """,
            wire: { root in
                let titleBarLink = try root.findName("TitleBarLink") as! Hyperlink
                titleBarLink.click.addHandler { _, _ in
                    context.open(URL(string: "rs://controls/item/TitleBar")!)
                }
            })
    }

    private static func colorCustomization() -> ControlExample {
        let options: Grid = App.context.requireXaml(withString: colorOptionsXAML)
        return ControlExample(
            header: tr("AppWindowTitleBar color customization"),
            xaml: """
                <Button Name="ShowWindow" Content="Show window"/>
                """,
            swift: """
                let showWindow = try XamlReader.load(xaml) as! Button
                // The registry keeps the window open, so the reference is weak and is gone once the window is closed
                weak var shownWindow: Window?

                showWindow.click.addHandler { sender, _ in
                    let button = sender as! Button
                    guard let window = try? colorWindow() else { return }
                    for color in titleBarColors {
                        let picker: ColorPicker = options.requireElement("\\(color.name)Picker")
                        window.appWindow.titleBar[keyPath: color.value] = picker.color
                    }
                    shownWindow = window
                    button.isEnabled = false
                    window.closed.addHandler { _, _ in button.isEnabled = true }
                    try? window.activate()
                }

                // A change in the options applies to the open window right away
                picker.colorChanged.addHandler { _, args in
                    swatch.background = SolidColorBrush(args!.newColor)
                    shownWindow?.appWindow.titleBar[keyPath: color.value] = args!.newColor
                }

                // colorWindow(): upstream's AppWindowTitleBarWindow, always on top and not resizable
                let presenter = try OverlappedPresenter.create()
                presenter.isAlwaysOnTop = true
                presenter.isResizable = false
                try? window.appWindow.setPresenter(presenter)
                try? window.appWindow.resize(SizeInt32(width: 600, height: 400))
                // The title bar colors as the options start out
                \(titleBarColors.map { "window.appWindow.titleBar.\($0.key) = \(swiftLiteral($0.color))" }.joined(separator: "\n"))
                """,
            options: options,
            wire: { root in
                let showWindow = root as! Button
                weak var shownWindow: Window?

                showWindow.click.addHandler { sender, _ in
                    let button = sender as! Button
                    guard let window = try? colorWindow() else { return }
                    for color in titleBarColors {
                        let picker: ColorPicker = options.requireElement("\(color.name)Picker")
                        window.appWindow.titleBar[keyPath: color.value] = picker.color
                    }
                    shownWindow = window
                    button.isEnabled = false
                    window.closed.addHandler { _, _ in button.isEnabled = true }
                    try? window.activate()
                }

                for color in titleBarColors {
                    let picker: ColorPicker = options.requireElement("\(color.name)Picker")
                    let swatch: Border = options.requireElement("\(color.name)Swatch")
                    picker.colorChanged.addHandler { _, args in
                        guard let newColor = args?.newColor else { return }
                        swatch.background = SolidColorBrush(newColor)
                        // Upstream leaves out the fully transparent default color
                        if newColor != UWP.Color() {
                            shownWindow?.appWindow.titleBar[keyPath: color.value] = newColor
                        }
                    }
                }
            })
    }

    private static func extendingContent() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: extendingOptionsXAML)
        return ControlExample(
            header: tr("Extending content into the AppWindowTitleBar area"),
            xaml: """
                <Button Name="ShowExtendButton" Content="Show window"/>
                """,
            swift: """
                let showExtendButton = try XamlReader.load(xaml) as! Button
                let extendContent: CheckBox = options.requireElement("ExtendContentCheckBox")
                let heightBox: ComboBox = options.requireElement("HeightComboBox")
                weak var shownWindow: Window?

                showExtendButton.click.addHandler { sender, _ in
                    let button = sender as! Button
                    guard let window = try? extendWindow(extendsContent: extendContent.isChecked ?? false, height: heightBox.selectedIndex) else { return }
                    shownWindow = window
                    button.isEnabled = false
                    window.closed.addHandler { _, _ in button.isEnabled = true }
                    try? window.activate()
                }

                // The options apply to the open window right away
                extendContent.checked.addHandler { _, _ in shownWindow?.appWindow.titleBar.extendsContentIntoTitleBar = true }
                extendContent.unchecked.addHandler { _, _ in shownWindow?.appWindow.titleBar.extendsContentIntoTitleBar = false }
                heightBox.selectionChanged.addHandler { sender, _ in
                    if shownWindow?.appWindow.titleBar.extendsContentIntoTitleBar == true {
                        shownWindow?.appWindow.titleBar.preferredHeightOption = heightOption(at: (sender as! ComboBox).selectedIndex)
                    }
                }

                // extendWindow(): upstream's AppWindowTitleBarExtendWindow, always on top and not resizable
                let presenter = try OverlappedPresenter.create()
                presenter.isAlwaysOnTop = true
                presenter.isResizable = false
                try? window.appWindow.setPresenter(presenter)
                try? window.appWindow.resize(SizeInt32(width: 600, height: 400))
                window.appWindow.titleBar.buttonBackgroundColor = Color()
                window.appWindow.titleBar.extendsContentIntoTitleBar = true
                if window.appWindow.titleBar.extendsContentIntoTitleBar {
                    window.appWindow.titleBar.preferredHeightOption = .standard
                }
                """,
            options: options,
            wire: { root in
                let showExtendButton = root as! Button
                let extendContent: CheckBox = options.requireElement("ExtendContentCheckBox")
                let heightBox: ComboBox = options.requireElement("HeightComboBox")
                weak var shownWindow: Window?

                showExtendButton.click.addHandler { sender, _ in
                    let button = sender as! Button
                    guard let window = try? extendWindow(extendsContent: extendContent.isChecked ?? false, height: heightBox.selectedIndex) else { return }
                    shownWindow = window
                    button.isEnabled = false
                    window.closed.addHandler { _, _ in button.isEnabled = true }
                    try? window.activate()
                }

                extendContent.checked.addHandler { _, _ in shownWindow?.appWindow.titleBar.extendsContentIntoTitleBar = true }
                extendContent.unchecked.addHandler { _, _ in shownWindow?.appWindow.titleBar.extendsContentIntoTitleBar = false }
                heightBox.selectionChanged.addHandler { sender, _ in
                    if shownWindow?.appWindow.titleBar.extendsContentIntoTitleBar == true {
                        shownWindow?.appWindow.titleBar.preferredHeightOption = heightOption(at: (sender as! ComboBox).selectedIndex)
                    }
                }
            })
    }

    private static func preferredTheme() -> ControlExample {
        let themeBox: ComboBox = App.context.requireXaml(withString: themeOptionsXAML)
        return ControlExample(
            header: tr("AppWindowTitleBar preferred theme and height options"),
            xaml: """
                <Button Name="ShowThemeHeightButton" Content="Show window"/>
                """,
            swift: """
                let showThemeHeightButton = try XamlReader.load(xaml) as! Button
                let themeBox: ComboBox = options.requireElement("ThemeComboBox")
                weak var shownWindow: Window?

                showThemeHeightButton.click.addHandler { sender, _ in
                    let button = sender as! Button
                    guard let window = try? themeWindow(themeBox.selectedIndex) else { return }
                    shownWindow = window
                    button.isEnabled = false
                    window.closed.addHandler { _, _ in button.isEnabled = true }
                    try? window.activate()
                }

                // The selected theme applies to the open window right away
                themeBox.selectionChanged.addHandler { sender, _ in
                    shownWindow?.appWindow.titleBar.preferredTheme = theme(at: (sender as! ComboBox).selectedIndex)
                }

                // themeWindow(): upstream's AppWindowTitleBarThemeWindow, always on top and not resizable
                let presenter = try OverlappedPresenter.create()
                presenter.isAlwaysOnTop = true
                presenter.isResizable = false
                try? window.appWindow.setPresenter(presenter)
                try? window.appWindow.resize(SizeInt32(width: 600, height: 400))
                window.appWindow.titleBar.preferredTheme = .light
                """,
            options: themeBox,
            wire: { root in
                let showThemeHeightButton = root as! Button
                weak var shownWindow: Window?

                showThemeHeightButton.click.addHandler { sender, _ in
                    let button = sender as! Button
                    guard let window = try? themeWindow(themeBox.selectedIndex) else { return }
                    shownWindow = window
                    button.isEnabled = false
                    window.closed.addHandler { _, _ in button.isEnabled = true }
                    try? window.activate()
                }

                themeBox.selectionChanged.addHandler { sender, _ in
                    shownWindow?.appWindow.titleBar.preferredTheme = theme(at: (sender as! ComboBox).selectedIndex)
                }
            })
    }

    /// 上游的 AppWindowTitleBarWindow。
    private static func colorWindow() throws -> Window {
        let window = try titleBarWindow(
            title: "AppWindowTitleBarWindow", text: "This is a sample window to demonstrate AppWindowTitleBar color customization.")
        let titleBar: AppWindowTitleBar = window.appWindow.titleBar
        for color in titleBarColors {
            titleBar[keyPath: color.value] = color.color
        }
        return window
    }

    /// 上游的 AppWindowTitleBarExtendWindow。
    private static func extendWindow(extendsContent: Bool, height: Int32) throws -> Window {
        let window = try titleBarWindow(
            title: "AppWindowTitleBarExtendWindow",
            text: "This is a sample window to demonstrate content extending into the title bar area and title bar height options.")
        let titleBar: AppWindowTitleBar = window.appWindow.titleBar
        titleBar.buttonBackgroundColor = Color()
        titleBar.extendsContentIntoTitleBar = extendsContent
        if extendsContent {
            titleBar.preferredHeightOption = heightOption(at: height)
        }
        return window
    }

    /// 上游的 AppWindowTitleBarThemeWindow。
    private static func themeWindow(_ index: Int32) throws -> Window {
        let window = try titleBarWindow(
            title: "AppWindowTitleBarThemeHeightWindow",
            text: "This is a sample window to demonstrate AppWindowTitleBar theme customization.")
        window.appWindow.titleBar.preferredTheme = theme(at: index)
        return window
    }

    /// 三个窗口共用的骨架：置顶、不可调整大小的 600×400 Mica 窗口，中间一段说明文字。
    private static func titleBarWindow(title: String, text: String) throws -> Window {
        let presenter: OverlappedPresenter = try OverlappedPresenter.create()
        let window = sampleWindow(
            content: App.context.requireXaml(
                withString: """
                    <TextBlock xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Text="\(text)"
                               HorizontalAlignment="Center" VerticalAlignment="Center" Margin="20" FontSize="16" TextWrapping="Wrap"/>
                    """))
        window.title = title
        presenter.isAlwaysOnTop = true
        presenter.isResizable = false
        try? window.appWindow.setPresenter(presenter)
        try? window.appWindow.resize(SizeInt32(width: 600, height: 400))
        return window
    }

    // 两个下拉框的条目按枚举值排（同上游把 ItemsSource 绑到 Enum.GetValues），选中项的下标就是枚举值。
    private static func heightOption(at index: Int32) -> TitleBarHeightOption {
        switch index {
        case 1: .tall
        case 2: .collapsed
        default: .standard
        }
    }

    private static func theme(at index: Int32) -> TitleBarTheme {
        switch index {
        case 0: .legacy
        case 2: .light
        case 3: .dark
        default: .useDefaultAppMode
        }
    }

    private typealias TitleBarColor = (
        name: String, key: String, color: UWP.Color, value: ReferenceWritableKeyPath<WinAppSDK.AppWindowTitleBar, UWP.Color?>
    )

    /// 选项栏里的十二个颜色，各对应标题栏的一个颜色属性；color 是初始值。
    private static let titleBarColors: [TitleBarColor] = [
        ("Background", "backgroundColor", Color(a: 0xFF, r: 0xF2, g: 0xF6, b: 0xFA), \.backgroundColor),
        ("Foreground", "foregroundColor", Color(a: 0xFF, r: 0x1E, g: 0x29, b: 0x33), \.foregroundColor),
        ("ButtonBackground", "buttonBackgroundColor", Color(a: 0xFF, r: 0x3B, g: 0x82, b: 0xF6), \.buttonBackgroundColor),
        ("ButtonForeground", "buttonForegroundColor", Color(a: 0xFF, r: 0xFF, g: 0xFF, b: 0xFF), \.buttonForegroundColor),
        (
            "ButtonHoverBackground", "buttonHoverBackgroundColor", Color(a: 0xFF, r: 0x25, g: 0x63, b: 0xEB),
            \.buttonHoverBackgroundColor
        ),
        (
            "ButtonHoverForeground", "buttonHoverForegroundColor", Color(a: 0xFF, r: 0xFF, g: 0xFF, b: 0xFF),
            \.buttonHoverForegroundColor
        ),
        ("InactiveBackground", "inactiveBackgroundColor", Color(a: 0xFF, r: 0xE5, g: 0xEA, b: 0xF0), \.inactiveBackgroundColor),
        ("InactiveForeground", "inactiveForegroundColor", Color(a: 0xFF, r: 0x6B, g: 0x72, b: 0x80), \.inactiveForegroundColor),
        (
            "ButtonInactiveBackground", "buttonInactiveBackgroundColor", Color(a: 0xFF, r: 0xCB, g: 0xD5, b: 0xE1),
            \.buttonInactiveBackgroundColor
        ),
        (
            "ButtonInactiveForeground", "buttonInactiveForegroundColor", Color(a: 0xFF, r: 0x47, g: 0x55, b: 0x69),
            \.buttonInactiveForegroundColor
        ),
        (
            "ButtonPressedBackground", "buttonPressedBackgroundColor", Color(a: 0xFF, r: 0x1D, g: 0x4E, b: 0xD8),
            \.buttonPressedBackgroundColor
        ),
        (
            "ButtonPressedForeground", "buttonPressedForegroundColor", Color(a: 0xFF, r: 0xFF, g: 0xFF, b: 0xFF),
            \.buttonPressedForegroundColor
        ),
    ]

    /// AARRGGBB，XAML 里的写法。
    private static func hex(_ color: UWP.Color) -> String {
        String(format: "#%02X%02X%02X%02X", color.a, color.r, color.g, color.b)
    }

    private static func swiftLiteral(_ color: UWP.Color) -> String {
        String(format: "Color(a: 0x%02X, r: 0x%02X, g: 0x%02X, b: 0x%02X)", color.a, color.r, color.g, color.b)
    }

    // 选项栏不进源码显示，经 requireXaml 加载。
    private static let colorOptionsXAML = """
        <Grid xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" ColumnSpacing="16">
            <Grid.ColumnDefinitions>
                <ColumnDefinition Width="Auto"/>
                <ColumnDefinition Width="Auto"/>
                <ColumnDefinition Width="Auto"/>
            </Grid.ColumnDefinitions>
            <StackPanel Grid.Column="0" Spacing="8">
                \(titleBarColors.prefix(6).map { colorSelectorXAML($0) }.joined())
            </StackPanel>
            <AppBarSeparator Grid.Column="1"/>
            <StackPanel Grid.Column="2" Spacing="8">
                \(titleBarColors.dropFirst(6).map { colorSelectorXAML($0) }.joined())
            </StackPanel>
        </Grid>
        """

    private static func colorSelectorXAML(_ color: TitleBarColor) -> String {
        """
            <TextBlock Text="\(color.name)Color"/>
            <SplitButton Name="\(color.name)" AutomationProperties.Name="\(color.name)Color" Margin="0,2,0,8">
                <Border Name="\(color.name)Swatch" Width="64" Height="32" Margin="-11,-6" CornerRadius="4,0,0,4" Background="\(hex(color.color))"/>
                <SplitButton.Flyout>
                    <Flyout Placement="Bottom">
                        <ColorPicker Name="\(color.name)Picker" Color="\(hex(color.color))" ColorSpectrumShape="Ring"
                                     IsAlphaSliderVisible="True" IsAlphaTextInputVisible="False" IsColorChannelTextInputVisible="False"
                                     IsColorSliderVisible="True" IsHexInputVisible="False" IsMoreButtonVisible="False"/>
                    </Flyout>
                </SplitButton.Flyout>
            </SplitButton>

        """
    }

    private static let extendingOptionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Spacing="8">
            <CheckBox Name="ExtendContentCheckBox" Margin="0,0,0,12" Content="Extend content into title bar" IsChecked="True"/>
            <ComboBox Name="HeightComboBox" Width="200" Header="TitleBarHeightOption" SelectedIndex="0">
                <ComboBoxItem Content="Standard"/>
                <ComboBoxItem Content="Tall"/>
                <ComboBoxItem Content="Collapsed"/>
            </ComboBox>
        </StackPanel>
        """

    private static let themeOptionsXAML = """
        <ComboBox xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Name="ThemeComboBox" Width="200"
                  Header="TitleBarTheme" SelectedIndex="1">
            <ComboBoxItem Content="Legacy"/>
            <ComboBoxItem Content="UseDefaultAppMode"/>
            <ComboBoxItem Content="Light"/>
            <ComboBoxItem Content="Dark"/>
        </ComboBox>
        """
}
