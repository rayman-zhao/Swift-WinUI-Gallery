import ControlsModule
import Foundation
import RsUI
import UWP
import WinAppSDK
import WinUI
import WindowsFoundation

/// SystemBackdrops 的示例，对应上游 Samples/SystemBackdrops/SystemBackdropsPage.xaml。三个示例各是一个 Show window 按钮，
/// 打开的窗口对应上游的 SampleBuiltInSystemBackdropsWindow（第一个）和 SampleSystemBackdropsWindow（后两个）。
/// TODO: 上游的控制器窗口还把 ThemeSettings 的 HighContrast 写进配置的 IsHighContrast；Microsoft.UI.Windowing.ThemeSettings 没有投影。
enum SystemBackdropsSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            backdropTypes(),
            micaController(),
            desktopAcrylicController(),
        ]
    }

    private static func backdropTypes() -> ControlExample {
        ControlExample(
            header: tr("Backdrop types"),
            xaml: """
                <StackPanel>
                    <RichTextBlock>
                        <Paragraph>A window can use one of the following system backdrops:</Paragraph>
                        <Paragraph>1. <Bold>Mica</Bold> — An opaque material that samples the desktop wallpaper once to tint the window background. Best for main app windows.</Paragraph>
                        <Paragraph>2. <Bold>Mica Alt</Bold> — A variant of Mica with stronger tinting. Recommended for apps with a tabbed title bar.</Paragraph>
                        <Paragraph>3. <Bold>Desktop Acrylic (Base)</Bold> — A semi-transparent material that shows a blurred view of the content behind the window.</Paragraph>
                        <Paragraph>4. <Bold>Desktop Acrylic (Thin)</Bold> — A lighter variant of Desktop Acrylic with more transparency.</Paragraph>
                        <Paragraph><Bold>Mica vs. Acrylic:</Bold> Mica is opaque and renders the desktop wallpaper within the window background. Desktop Acrylic is semi-transparent and reveals a blurred view of what is behind the window in real-time. Mica is more performant because it captures the wallpaper only once, while Acrylic updates continuously.</Paragraph>
                        <Paragraph>There are three backdrop types in the API:</Paragraph>
                        <Paragraph>• <Bold>SystemBackdrop</Bold> — The base class of every backdrop type.</Paragraph>
                        <Paragraph>• <Bold>MicaBackdrop</Bold> — Applies the Mica material. Set the Kind property to switch between Base and Alt.</Paragraph>
                        <Paragraph>• <Bold>DesktopAcrylicBackdrop</Bold> — Applies the Desktop Acrylic material (Base type only).</Paragraph>
                        <Paragraph>All Mica variants require Windows 11 build 22000 or later. In-app acrylic (AcrylicBrush) is a separate XAML brush used within UI elements, not a window backdrop.</Paragraph>
                    </RichTextBlock>
                    <Button Name="ShowWindow" Margin="0,10,0,0" Content="Show window"/>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let showWindow = try root.findName("ShowWindow") as! Button
                showWindow.click.addHandler { _, _ in
                    // backdropWindow(): the sample window of this page, with a backdrop combo box and a window theme combo box
                    try? backdropWindow(allowed: [.mica, .micaAlt, .acrylic, .none]).window.activate()
                }

                // What the window's backdrop combo box does. It starts on Mica; None leaves the default color.
                func setMicaBackdrop(of window: Window, useMicaAlt: Bool) -> Bool {
                    guard (try? MicaController.isSupported()) == true else { return false }
                    let micaBackdrop = MicaBackdrop()
                    micaBackdrop.kind = useMicaAlt ? .baseAlt : .base
                    window.systemBackdrop = micaBackdrop
                    return true
                }

                func setDesktopAcrylicBackdrop(of window: Window) -> Bool {
                    guard (try? DesktopAcrylicController.isSupported()) == true else { return false }
                    window.systemBackdrop = DesktopAcrylicBackdrop()
                    return true
                }
                """,
            wire: { root in
                let showWindow = try root.findName("ShowWindow") as! Button
                showWindow.click.addHandler { _, _ in
                    try? backdropWindow(allowed: [.mica, .micaAlt, .acrylic, .none]).window.activate()
                }
            })
    }

    private static func micaController() -> ControlExample {
        ControlExample(
            header: tr("MicaController"),
            xaml: """
                <StackPanel>
                    <RichTextBlock>
                        <Paragraph>MicaController provides a customizable way to apply the Mica material. You can modify: FallbackColor, Kind, LuminosityOpacity, TintColor, and TintOpacity.</Paragraph>
                        <Paragraph>There are 2 kinds of Mica:</Paragraph>
                        <Paragraph>1. <Bold>Base</Bold> — The default, lighter appearance.</Paragraph>
                        <Paragraph>2. <Bold>Alt</Bold> — A darker appearance with stronger tinting of the desktop wallpaper.</Paragraph>
                    </RichTextBlock>
                    <Button Name="ShowWindow" Margin="0,10,0,0" Content="Show window"/>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let showWindow = try root.findName("ShowWindow") as! Button
                showWindow.click.addHandler { _, _ in
                    // backdropWindow(): the sample window of this page. Its backdrop combo box connects a controller like this:
                    try? backdropWindow(allowed: [.mica, .micaAlt, .none], usesControllers: true).window.activate()
                }

                func setMicaBackdrop(of window: Window, useMicaAlt: Bool) -> Bool {
                    guard (try? MicaController.isSupported()) == true else { return false }

                    // The policy object: the controller follows the window's activation state and theme through it
                    let configuration = SystemBackdropConfiguration()
                    configuration.isInputActive = true
                    configuration.theme = .dark

                    let micaController = MicaController()
                    micaController.kind = useMicaAlt ? .baseAlt : .base
                    _ = try? micaController.addSystemBackdropTarget(window.asCompositionSupportsSystemBackdrop())
                    try? micaController.setSystemBackdropConfiguration(configuration)
                    return true
                }
                // Window.Activated and the content's ActualThemeChanged update the configuration;
                // Window.Closed closes the controller, otherwise it keeps using the closed window.
                """,
            wire: { root in
                let showWindow = try root.findName("ShowWindow") as! Button
                showWindow.click.addHandler { _, _ in
                    try? backdropWindow(allowed: [.mica, .micaAlt, .none], usesControllers: true).window.activate()
                }
            })
    }

    private static func desktopAcrylicController() -> ControlExample {
        ControlExample(
            header: tr("DesktopAcrylicController"),
            xaml: """
                <StackPanel>
                    <RichTextBlock>
                        <Paragraph>DesktopAcrylicController provides a customizable way to apply the Desktop Acrylic material. It supports the same customization properties as MicaController.</Paragraph>
                        <Paragraph>There are 2 kinds of Desktop Acrylic:</Paragraph>
                        <Paragraph>1. <Bold>Base</Bold> — The default, darker appearance with less transparency.</Paragraph>
                        <Paragraph>2. <Bold>Thin</Bold> — A lighter appearance with more transparency.</Paragraph>
                        <Paragraph>Note: DesktopAcrylicBackdrop always uses the Base kind. To use the Thin kind, you must use DesktopAcrylicController directly.</Paragraph>
                    </RichTextBlock>
                    <Button Name="ShowWindow" Margin="0,10,0,0" Content="Show window"/>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let showWindow = try root.findName("ShowWindow") as! Button
                showWindow.click.addHandler { _, _ in
                    // backdropWindow(): the sample window of this page. Its backdrop combo box connects a controller like this:
                    try? backdropWindow(allowed: [.acrylic, .acrylicThin, .none], usesControllers: true).window.activate()
                }

                func setDesktopAcrylicBackdrop(of window: Window, useAcrylicThin: Bool) -> Bool {
                    guard (try? DesktopAcrylicController.isSupported()) == true else { return false }

                    // The policy object: the controller follows the window's activation state and theme through it
                    let configuration = SystemBackdropConfiguration()
                    configuration.isInputActive = true
                    configuration.theme = .dark

                    let acrylicController = DesktopAcrylicController()
                    acrylicController.kind = useAcrylicThin ? .thin : .base
                    _ = try? acrylicController.addSystemBackdropTarget(window.asCompositionSupportsSystemBackdrop())
                    try? acrylicController.setSystemBackdropConfiguration(configuration)
                    return true
                }
                // Window.Activated and the content's ActualThemeChanged update the configuration;
                // Window.Closed closes the controller, otherwise it keeps using the closed window.
                """,
            wire: { root in
                let showWindow = try root.findName("ShowWindow") as! Button
                showWindow.click.addHandler { _, _ in
                    try? backdropWindow(allowed: [.acrylic, .acrylicThin, .none], usesControllers: true).window.activate()
                }
            })
    }

    private static func backdropWindow(allowed: [BackdropType], usesControllers: Bool = false) -> BackdropWindow {
        let sampleWindow = BackdropWindow(allowed: allowed, usesControllers: usesControllers)
        backdropWindows.append(sampleWindow)
        return sampleWindow
    }
}

/// 打开着的示例窗口，关闭时移除，事件处理器因此可以弱捕获窗口对象。同上游，示例窗口不登记进 WindowHelper.ActiveWindows，
/// 与主窗口没有从属关系：主窗口关闭后它们照样开着。
private var backdropWindows: [BackdropWindow] = []

/// 上游两个示例窗口的 BackdropType 枚举；原始值是组合框里的文字。
private enum BackdropType: String {
    case none = "None"
    case mica = "Mica"
    case micaAlt = "MicaAlt"
    case acrylic = "Acrylic"
    case acrylicThin = "AcrylicThin"
}

/// 上游的 SampleBuiltInSystemBackdropsWindow（usesControllers 为假）和 SampleSystemBackdropsWindow（为真）：同一段界面的示例窗口，
/// 前者换 Window.SystemBackdrop（内置的 MicaBackdrop / DesktopAcrylicBackdrop），后者接 MicaController / DesktopAcrylicController。
/// 标题栏里的图用资源包里的商店图标代替上游的 BadgeLogo。
private final class BackdropWindow {
    let window: Window
    private let root: Grid
    private let dragRegion: Border
    private let status: TextBlock
    private let themeComboBox: ComboBox
    private let usesControllers: Bool
    private var currentBackdrop = BackdropType.none
    private var controller: (any ISystemBackdropControllerWithTargets)?
    private var configuration: SystemBackdropConfiguration?

    init(allowed: [BackdropType], usesControllers: Bool) {
        self.usesControllers = usesControllers
        root = App.context.requireXaml(withString: backdropWindowXAML)
        dragRegion = root.requireElement("TitleBar")
        status = root.requireElement("ChangeStatus")
        let title: TextBlock = root.requireElement("AppTitle")
        let backdropComboBox: ComboBox = root.requireElement("BackdropComboBox")
        themeComboBox = root.requireElement("ThemeComboBox")

        window = Window()
        window.title = "SystemBackdrop sample window"
        title.text = window.title
        root.image("BadgeLogo").source = sampleImage(App.context.isThemeDark ? "StoreIconDark" : "StoreIconLight", type: "png")
        if let icon = App.context.resourceBundle.path(forResource: "SwiftWinUIGallery", ofType: "ico") {
            try? window.appWindow.setIcon(icon)
        }
        window.extendsContentIntoTitleBar = true
        window.content = root
        // 上游把内容的主题设成应用的根主题
        root.requestedTheme = App.context.isThemeDark ? .dark : .light

        for type in allowed {
            let item = ComboBoxItem()
            item.content = type.rawValue
            backdropComboBox.items.append(item)
        }
        backdropComboBox.selectionChanged.addHandler { [weak self] sender, _ in
            let index = Int((sender as! ComboBox).selectedIndex)
            guard let self, allowed.indices.contains(index) else { return }
            self.setBackdrop(allowed[index])
        }
        themeComboBox.selectionChanged.addHandler { [weak self] sender, _ in
            self?.themeChanged(to: Int((sender as! ComboBox).selectedIndex))
        }
        if usesControllers {
            window.activated.addHandler { [weak self] _, args in
                self?.configuration?.isInputActive = args?.windowActivationState != .deactivated
            }
            root.actualThemeChanged.addHandler { [weak self] _, _ in
                guard let self else { return }
                self.configuration?.theme = backdropTheme(self.root.actualTheme)
            }
        }
        window.closed.addHandler { [weak self] _, _ in
            guard let self else { return }
            try? self.controller?.close()
            self.controller = nil
            self.configuration = nil
            backdropWindows.removeAll { $0 === self }
        }
        root.loaded.addHandler { [weak self] _, _ in
            guard let self else { return }
            try? self.window.setTitleBar(self.dragRegion)
        }

        // 上游在构造函数里把两个组合框都选到第 0 项：背景和主题由此设上
        backdropComboBox.selectedIndex = 0
    }

    /// 上游的 SetBackdrop：先回到默认底色，系统支持所请求的背景才换过去，不支持时退到下一种并在状态文字里说明。
    private func setBackdrop(_ requested: BackdropType) {
        var type = requested
        var message = ""
        currentBackdrop = .none
        status.text = ""
        try? controller?.close()
        controller = nil
        configuration = nil
        window.systemBackdrop = nil

        if type == .mica, !setMica(alt: false) {
            type = .acrylic
            message = "  Mica isn't supported. Trying Acrylic."
        }
        if type == .micaAlt, !setMica(alt: true) {
            type = .acrylic
            message = "  MicaAlt isn't supported. Trying Acrylic."
        }
        if type == .acrylic, !setAcrylic(thin: false) {
            message += "  Acrylic isn't supported. Switching to default color."
        }
        if type == .acrylicThin, !setAcrylic(thin: true) {
            message = "  Acrylic Thin isn't supported. Switching to default color."
        }
        status.text = message
        setNoneBackdropBackground()
    }

    private func setMica(alt: Bool) -> Bool {
        guard (try? MicaController.isSupported()) == true else { return false }
        if usesControllers {
            let micaController = MicaController()
            micaController.kind = alt ? .baseAlt : .base
            connect(micaController)
        } else {
            let micaBackdrop = MicaBackdrop()
            micaBackdrop.kind = alt ? .baseAlt : .base
            window.systemBackdrop = micaBackdrop
        }
        currentBackdrop = alt ? .micaAlt : .mica
        return true
    }

    private func setAcrylic(thin: Bool) -> Bool {
        guard (try? DesktopAcrylicController.isSupported()) == true else { return false }
        if usesControllers {
            let acrylicController = DesktopAcrylicController()
            acrylicController.kind = thin ? .thin : .base
            connect(acrylicController)
        } else {
            window.systemBackdrop = DesktopAcrylicBackdrop()
        }
        currentBackdrop = thin ? .acrylicThin : .acrylic
        return true
    }

    /// 上游 TrySetMicaBackdrop / TrySetAcrylicBackdrop 里接控制器的部分：配置对象、控制器的目标。
    private func connect(_ newController: any ISystemBackdropControllerWithTargets) {
        let configuration = SystemBackdropConfiguration()
        configuration.isInputActive = true
        configuration.theme = backdropTheme(root.actualTheme)
        self.configuration = configuration
        controller = newController
        // Window 的运行类支持 ICompositionSupportsSystemBackdrop，C#/WinRT 里写作 window.As<ICompositionSupportsSystemBackdrop>()
        if let target = window.asCompositionSupportsSystemBackdrop() {
            _ = try? newController.addSystemBackdropTarget(target)
            try? newController.setSystemBackdropConfiguration(configuration)
        }
    }

    private func themeChanged(to index: Int) {
        let themes: [ElementTheme] = [.default, .light, .dark]
        guard themes.indices.contains(index) else { return }
        root.requestedTheme = themes[index]
        // 上游的 TitleBarHelper.ApplySystemThemeToCaptionButtons：标题栏按钮的颜色不会跟着运行中的主题变化
        let dark = root.actualTheme == .dark
        let foreground = dark ? Colors.white : Colors.black
        if let captionButtons = window.appWindow.titleBar {
            captionButtons.buttonForegroundColor = foreground
            captionButtons.buttonHoverForegroundColor = foreground
            captionButtons.buttonHoverBackgroundColor = dark ? Color(a: 24, r: 255, g: 255, b: 255) : Color(a: 24, r: 0, g: 0, b: 0)
        }
        setNoneBackdropBackground()
    }

    /// 上游的 SetNoneBackdropBackground：没有背景、窗口主题又固定时，给内容一个底色，否则两种主题下都是透明的。
    private func setNoneBackdropBackground() {
        let themeIndex = Int(themeComboBox.selectedIndex)
        let color = currentBackdrop == .none && themeIndex != 0 ? (themeIndex == 1 ? Colors.white : Colors.black) : Colors.transparent
        root.background = SolidColorBrush(color)
    }
}

/// ElementTheme 与 SystemBackdropTheme 的取值一一对应（上游直接强转）。
private func backdropTheme(_ theme: ElementTheme) -> SystemBackdropTheme {
    switch theme {
    case .light: .light
    case .dark: .dark
    default: .default
    }
}

private let backdropWindowXAML = """
    <Grid xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" RowDefinitions="32,*">
        <Border Name="TitleBar" Margin="8,0,0,0" VerticalAlignment="Stretch" Canvas.ZIndex="1">
            <StackPanel Orientation="Horizontal" Spacing="12">
                <Image Name="BadgeLogo" Width="18" VerticalAlignment="Center"/>
                <TextBlock Name="AppTitle" VerticalAlignment="Center" Style="{StaticResource CaptionTextBlockStyle}"/>
            </StackPanel>
        </Border>
        <StackPanel Grid.Row="1" HorizontalAlignment="Center" VerticalAlignment="Center" Spacing="20">
            <TextBlock Name="ChangeStatus" HorizontalAlignment="Center"/>
            <ComboBox Name="BackdropComboBox" HorizontalAlignment="Stretch" Header="Current backdrop "/>
            <ComboBox Name="ThemeComboBox" HorizontalAlignment="Stretch" Header="Window theme " SelectedIndex="0">
                <ComboBoxItem Content="Use system setting"/>
                <ComboBoxItem Content="Light"/>
                <ComboBoxItem Content="Dark"/>
            </ComboBox>
        </StackPanel>
    </Grid>
    """
