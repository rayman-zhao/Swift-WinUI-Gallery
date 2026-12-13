import ControlsModule
import Foundation
import RsUI
import UWP
import WinAppSDK
import WinSDK
import WinUI

/// AppWindow 的示例，对应上游 Samples/AppWindow/AppWindowPage.xaml。
/// 上游每个示例开一个 Window 子类（SampleWindow1 … 7、ModalWindow）；这里不开子类，用组装函数，窗口经 sampleWindow(content:) 保持存活。
enum AppWindowSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            ControlExample(header: "", xaml: headingXAML(tr("General usage of AppWindow"))),
            customizing(),
            centering(),
            ControlExample(header: "", xaml: headingXAML(tr("AppWindow Presenters"))),
            overlappedPresenter(),
            minimumMaximum(),
            modal(context),
            fullScreen(),
            compactOverlay(),
        ]
    }

    /// 上游的小节标题套 SubtitleHeadingTextBlockStyle（SubtitleTextBlockStyle 加二级标题级别），这里作为无标题的示例块带进来。
    private static func headingXAML(_ text: String) -> String {
        "<TextBlock Style=\"{ThemeResource SubtitleTextBlockStyle}\" AutomationProperties.HeadingLevel=\"Level2\" Text=\"\(text)\"/>"
    }

    private static func customizing() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: customizingOptionsXAML)
        return ControlExample(
            header: tr("Creating and customizing an AppWindow from a Window instance"),
            xaml: """
                <StackPanel>
                    <Button Name="ShowWindow" Content="Show window"/>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let showWindow = try root.findName("ShowWindow") as! Button
                let windowTitle: TextBox = options.requireElement("WindowTitle")
                let windowWidth: NumberBox = options.requireElement("WindowWidth")
                let windowHeight: NumberBox = options.requireElement("WindowHeight")
                let xPoint: NumberBox = options.requireElement("XPoint")
                let yPoint: NumberBox = options.requireElement("YPoint")

                showWindow.click.addHandler { _, _ in
                    try? sampleWindow1(
                        title: windowTitle.text, width: int32(windowWidth.value), height: int32(windowHeight.value),
                        x: int32(xPoint.value), y: int32(yPoint.value)).activate()
                }

                // sampleWindow1(): upstream's SampleWindow1, a Mica window with Hide / hide-and-show / Close buttons
                // Set the window title
                window.appWindow.title = title
                // Set the window size (including borders)
                try? window.appWindow.resize(SizeInt32(width: width, height: height))
                // Set the window position on screen
                try? window.appWindow.move(PointInt32(x: x, y: y))
                if let icon = App.context.iconPath {
                    // Set the taskbar icon (displayed in the taskbar)
                    try? window.appWindow.setTaskbarIcon(icon)
                    // Set the title bar icon (displayed in the window's title bar)
                    try? window.appWindow.setTitleBarIcon(icon)
                }
                window.appWindow.titleBar.preferredTheme = .useDefaultAppMode
                """,
            options: options,
            wire: { root in
                let showWindow = try root.findName("ShowWindow") as! Button
                let windowTitle: TextBox = options.requireElement("WindowTitle")
                let windowWidth: NumberBox = options.requireElement("WindowWidth")
                let windowHeight: NumberBox = options.requireElement("WindowHeight")
                let xPoint: NumberBox = options.requireElement("XPoint")
                let yPoint: NumberBox = options.requireElement("YPoint")

                showWindow.click.addHandler { _, _ in
                    try? sampleWindow1(
                        title: windowTitle.text, width: int32(windowWidth.value), height: int32(windowHeight.value),
                        x: int32(xPoint.value), y: int32(yPoint.value)
                    ).activate()
                }
            })
    }

    private static func centering() -> ControlExample {
        ControlExample(
            header: tr("Centering AppWindow on the screen using the available display area"),
            xaml: """
                <Button Name="ShowWindow" Content="Show centered sample window"/>
                """,
            swift: """
                let showWindow = try XamlReader.load(xaml) as! Button

                showWindow.click.addHandler { _, _ in
                    try? sampleWindow2().activate()
                }

                // sampleWindow2(): upstream's SampleWindow2, a Mica window with one centered text block
                setSampleWindowIcon(window)
                window.appWindow.titleBar.preferredTheme = .useDefaultAppMode
                // Center the window on the screen based on the available display area.
                if let area = try? DisplayArea.getFromWindowId(window.appWindow.id, .nearest)?.workArea {
                    try? window.appWindow.move(PointInt32(
                        x: (area.width - window.appWindow.size.width) / 2, y: (area.height - window.appWindow.size.height) / 2))
                }
                """,
            wire: { root in
                let showWindow = root as! Button
                showWindow.click.addHandler { _, _ in
                    try? sampleWindow2().activate()
                }
            })
    }

    private static func overlappedPresenter() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: overlappedOptionsXAML)
        return ControlExample(
            header: tr("AppWindow with OverlapedPresenter"),
            xaml: """
                <StackPanel Spacing="8">
                    <TextBlock TextWrapping="Wrap">
                        OverlappedPresenter is the default presenter for AppWindow, providing a standard resizable window with system buttons.
                        It is used for typical app windows and can be customized to control resizing and button visibility.
                    </TextBlock>
                    <InfoBar Title="Warning" IsClosable="False" IsOpen="True" Severity="Warning">
                        <RichTextBlock Margin="0,-16,16,16" IsTextSelectionEnabled="False">
                            <Paragraph>
                                For an <Run FontWeight="SemiBold">AppWindow</Run>
                                with <Run FontWeight="SemiBold">OverlappedPresenter</Run>, if the title bar
                                (<Run FontWeight="SemiBold">HasTitleBar = true</Run>) is enabled, the window must have a border
                                (<Run FontWeight="SemiBold">HasBorder = true</Run>). Setting <Run FontWeight="SemiBold">HasBorder</Run>
                                to <Run FontWeight="SemiBold">false</Run>
                                while <Run FontWeight="SemiBold">HasTitleBar</Run>
                                is <Run FontWeight="SemiBold">true</Run>
                                will result in a fatal error.
                            </Paragraph>
                        </RichTextBlock>
                    </InfoBar>
                    <Button Name="ShowWindow" Content="Show window"/>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let showWindow = try root.findName("ShowWindow") as! Button
                let isAlwaysOnTop: ToggleSwitch = options.requireElement("IsAlwaysOnTop")
                let isMaximizable: ToggleSwitch = options.requireElement("IsMaximizable")
                let isMinimizable: ToggleSwitch = options.requireElement("IsMinimizable")
                let isResizable: ToggleSwitch = options.requireElement("IsResizable")
                let hasBorder: ToggleSwitch = options.requireElement("HasBorder")
                let hasTitleBar: ToggleSwitch = options.requireElement("HasTitleBar")

                // Each switch looks the other one up by name: capturing each other would close a cycle between them
                hasBorder.toggled.addHandler { sender, _ in
                    let border = sender as! ToggleSwitch
                    if !border.isOn {
                        let titleBar: ToggleSwitch = border.requireElement("HasTitleBar")
                        titleBar.isOn = false
                    }
                }
                hasTitleBar.toggled.addHandler { sender, _ in
                    let titleBar = sender as! ToggleSwitch
                    if titleBar.isOn {
                        let border: ToggleSwitch = titleBar.requireElement("HasBorder")
                        border.isOn = true
                    }
                }
                showWindow.click.addHandler { _, _ in
                    try? sampleWindow3(
                        isAlwaysOnTop: isAlwaysOnTop.isOn, isMaximizable: isMaximizable.isOn, isMinimizable: isMinimizable.isOn,
                        isResizable: isResizable.isOn, hasBorder: hasBorder.isOn, hasTitleBar: hasTitleBar.isOn).activate()
                }

                // sampleWindow3(): upstream's SampleWindow3, with Maximize / Minimize / Restore / Close buttons
                let presenter = try OverlappedPresenter.create()
                presenter.isAlwaysOnTop = isAlwaysOnTop
                presenter.isMaximizable = isMaximizable
                presenter.isMinimizable = isMinimizable
                presenter.isResizable = isResizable
                try? presenter.setBorderAndTitleBar(hasBorder, hasTitleBar)
                try? window.appWindow.setPresenter(presenter)
                // MaximizeRestoreBtn toggles with the presenter's state
                window.sizeChanged.addHandler { sender, _ in
                    maximizeRestore.content =
                        ((sender as? Window)?.appWindow.presenter as? OverlappedPresenter)?.state == .maximized ? "Restore" : "Maximize"
                }
                """,
            options: options,
            wire: { root in
                let showWindow = try root.findName("ShowWindow") as! Button
                let isAlwaysOnTop: ToggleSwitch = options.requireElement("IsAlwaysOnTop")
                let isMaximizable: ToggleSwitch = options.requireElement("IsMaximizable")
                let isMinimizable: ToggleSwitch = options.requireElement("IsMinimizable")
                let isResizable: ToggleSwitch = options.requireElement("IsResizable")
                let hasBorder: ToggleSwitch = options.requireElement("HasBorder")
                let hasTitleBar: ToggleSwitch = options.requireElement("HasTitleBar")

                hasBorder.toggled.addHandler { sender, _ in
                    let border = sender as! ToggleSwitch
                    if !border.isOn {
                        let titleBar: ToggleSwitch = border.requireElement("HasTitleBar")
                        titleBar.isOn = false
                    }
                }
                hasTitleBar.toggled.addHandler { sender, _ in
                    let titleBar = sender as! ToggleSwitch
                    if titleBar.isOn {
                        let border: ToggleSwitch = titleBar.requireElement("HasBorder")
                        border.isOn = true
                    }
                }
                showWindow.click.addHandler { _, _ in
                    try? sampleWindow3(
                        isAlwaysOnTop: isAlwaysOnTop.isOn, isMaximizable: isMaximizable.isOn, isMinimizable: isMinimizable.isOn,
                        isResizable: isResizable.isOn, hasBorder: hasBorder.isOn, hasTitleBar: hasTitleBar.isOn
                    ).activate()
                }
            })
    }

    private static func minimumMaximum() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: minimumMaximumOptionsXAML)
        return ControlExample(
            header: tr("Setting the minimum and maximum width / height on an AppWindow using OverlappedPresenter"),
            xaml: """
                <StackPanel Spacing="8">
                    <TextBlock TextWrapping="Wrap">
                        The minimum and maximum width and height can be set on an AppWindow. When setting the maximum width or height,
                        it's recommended to disable the window maximization.
                    </TextBlock>
                    <Button Name="ShowWindow" Content="Show window"/>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let showWindow = try root.findName("ShowWindow") as! Button
                let minWidthBox: NumberBox = options.requireElement("MinWidthBox")
                let minHeightBox: NumberBox = options.requireElement("MinHeightBox")
                let maxWidthBox: NumberBox = options.requireElement("MaxWidthBox")
                let maxHeightBox: NumberBox = options.requireElement("MaxHeightBox")

                showWindow.click.addHandler { _, _ in
                    try? sampleWindow4(
                        minWidth: int32(minWidthBox.value), minHeight: int32(minHeightBox.value),
                        maxWidth: int32(maxWidthBox.value), maxHeight: int32(maxHeightBox.value)).activate()
                }

                // sampleWindow4(): upstream's SampleWindow4, with Minimize / Restore / Close buttons
                try? window.appWindow.resize(SizeInt32(width: 800, height: 500))
                setSampleWindowIcon(window)
                window.appWindow.titleBar.preferredTheme = .useDefaultAppMode
                let presenter = try OverlappedPresenter.create()
                presenter.preferredMinimumWidth = minWidth
                presenter.preferredMinimumHeight = minHeight
                presenter.preferredMaximumWidth = maxWidth
                presenter.preferredMaximumHeight = maxHeight
                presenter.isMaximizable = false
                try? window.appWindow.setPresenter(presenter)
                """,
            options: options,
            wire: { root in
                let showWindow = try root.findName("ShowWindow") as! Button
                let minWidthBox: NumberBox = options.requireElement("MinWidthBox")
                let minHeightBox: NumberBox = options.requireElement("MinHeightBox")
                let maxWidthBox: NumberBox = options.requireElement("MaxWidthBox")
                let maxHeightBox: NumberBox = options.requireElement("MaxHeightBox")

                showWindow.click.addHandler { _, _ in
                    try? sampleWindow4(
                        minWidth: int32(minWidthBox.value), minHeight: int32(minHeightBox.value),
                        maxWidth: int32(maxWidthBox.value), maxHeight: int32(maxHeightBox.value)
                    ).activate()
                }
            })
    }

    private static func modal(_ context: WindowContext) -> ControlExample {
        ControlExample(
            header: tr("Modal window with OverlappedPresenter using AppWindow"),
            xaml: """
                <StackPanel>
                    <TextBlock TextWrapping="Wrap">
                        A modal window is a separate window that blocks interaction with its owner window until it is closed, often used
                        for critical actions like confirmations, authentication, or settings. Unlike a ContentDialog, which is a lightweight
                        pop-up within the same window, a modal window is a fully independent window, making it suitable for multi-window
                        applications or scenarios requiring more flexibility in layout and behavior.
                    </TextBlock>
                    <Button Name="ShowWindow" Margin="0,8,0,0" Content="Show modal window"/>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let showWindow = try root.findName("ShowWindow") as! Button

                // The owner is the window this page is shown in
                showWindow.click.addHandler { _, _ in
                    if let owner = context.windowId {
                        try? modalWindow(owner: owner).activate()
                    }
                }

                // modalWindow(): upstream's ModalWindow, with OK / Cancel buttons
                let hwnd = HWND(bitPattern: UInt(appWindow.id.value))
                let scale = Float(GetDpiForWindow(hwnd)) / 96
                try? appWindow.resize(SizeInt32(width: Int32(400 * scale), height: Int32(300 * scale)))
                setSampleWindowIcon(window)
                appWindow.titleBar.preferredTheme = .useDefaultAppMode
                let presenter = try OverlappedPresenter.createForDialog()
                // Set this modal window's owner
                SetWindowLongPtrW(hwnd, GWLP_HWNDPARENT, Int(owner.value))
                // Make the window modal (blocks interaction with the owner window until closed).
                presenter.isModal = true
                // Apply the presenter settings to the AppWindow.
                try? appWindow.setPresenter(presenter)
                // Show the modal window.
                try? appWindow.show()
                // Reactivate the main application window when the modal window closes.
                window.closed.addHandler { _ in
                    try? AppWindow.getFromWindowId(owner)?.show(true)
                }
                """,
            wire: { root in
                let showWindow = try root.findName("ShowWindow") as! Button
                showWindow.click.addHandler { _, _ in
                    if let owner = context.windowId {
                        try? modalWindow(owner: owner).activate()
                    }
                }
            })
    }

    private static func fullScreen() -> ControlExample {
        ControlExample(
            header: tr("AppWindow with FullScreenPresenter"),
            xaml: """
                <StackPanel Spacing="8">
                    <TextBlock TextWrapping="Wrap">
                        The FullScreenPresenter makes an AppWindow cover the entire screen, removing the title bar and system UI to create
                        an immersive experience. To ensure usability, an exit mechanism, such as handling the Escape key or close button,
                        should be included, and fullscreen mode should be used in scenarios like media playback or focused tasks.
                    </TextBlock>
                    <Button Name="ShowWindow" Content="Show window (Fullscreen mode)"/>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let showWindow = try root.findName("ShowWindow") as! Button

                showWindow.click.addHandler { _, _ in
                    try? sampleWindow6().activate()
                }

                // sampleWindow6(): upstream's SampleWindow6, with a Close button
                setSampleWindowIcon(window)
                window.appWindow.titleBar.preferredTheme = .useDefaultAppMode
                // Set the window to Full-Screen mode
                try? window.appWindow.setPresenter(AppWindowPresenterKind.fullScreen)
                """,
            wire: { root in
                let showWindow = try root.findName("ShowWindow") as! Button
                showWindow.click.addHandler { _, _ in
                    try? sampleWindow6().activate()
                }
            })
    }

    private static func compactOverlay() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: compactOverlayOptionsXAML)
        return ControlExample(
            header: tr("AppWindow with CompactOverlayPresenter"),
            xaml: """
                <StackPanel Spacing="8">
                    <TextBlock TextWrapping="Wrap">
                        CompactOverlayPresenter (Picture-in-Picture mode) keeps an AppWindow always on top while using minimal screen
                        space. To ensure a good user experience, the window should have a small yet functional size (e.g., for media
                        players or floating tools).
                    </TextBlock>
                    <Button Name="ShowWindow" Content="Show window (Picture-in-Picture mode)"/>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let showWindow = try root.findName("ShowWindow") as! Button
                let initialSize: ComboBox = options.requireElement("InitialSize")
                let initialSizeDescription: TextBlock = options.requireElement("InitialSizeDescription")

                // The share of the display's work area that each initial size takes
                initialSize.selectionChanged.addHandler { sender, _ in
                    switch (sender as? ComboBox)?.selectedIndex {
                    case 1: initialSizeDescription.text = "Medium: Window size is approximately 15% of the display's work area."
                    case 2: initialSizeDescription.text = "Large: Window size is approximately 25% of the display's work area."
                    default: initialSizeDescription.text = "Small: Window size is approximately 5% of the display's work area."
                    }
                }
                showWindow.click.addHandler { _, _ in
                    try? sampleWindow7(initialSizeIndex: initialSize.selectedIndex).activate()
                }

                // sampleWindow7(): upstream's SampleWindow7
                setSampleWindowIcon(window)
                window.appWindow.titleBar.preferredTheme = .useDefaultAppMode
                // Creates a CompactOverlay (Picture-in-Picture) presenter
                let presenter = try CompactOverlayPresenter.create()
                // Sets the initial size of the CompactOverlay window
                presenter.initialSize = switch initialSizeIndex {
                case 1: .medium
                case 2: .large
                default: .small
                }
                try? window.appWindow.setPresenter(presenter)
                """,
            options: options,
            wire: { root in
                let showWindow = try root.findName("ShowWindow") as! Button
                let initialSize: ComboBox = options.requireElement("InitialSize")
                let initialSizeDescription: TextBlock = options.requireElement("InitialSizeDescription")

                initialSize.selectionChanged.addHandler { sender, _ in
                    switch (sender as? ComboBox)?.selectedIndex {
                    case 1: initialSizeDescription.text = "Medium: Window size is approximately 15% of the display's work area."
                    case 2: initialSizeDescription.text = "Large: Window size is approximately 25% of the display's work area."
                    default: initialSizeDescription.text = "Small: Window size is approximately 5% of the display's work area."
                    }
                }
                showWindow.click.addHandler { _, _ in
                    try? sampleWindow7(initialSizeIndex: initialSize.selectedIndex).activate()
                }
            })
    }

    /// 上游的 SampleWindow1。
    private static func sampleWindow1(title: String, width: Int32, height: Int32, x: Int32, y: Int32) -> Window {
        let root: StackPanel = App.context.requireXaml(withString: sampleWindow1XAML)
        let window = sampleWindow(content: root)
        // Set the window title
        window.appWindow.title = title
        // Set the window size (including borders)
        try? window.appWindow.resize(SizeInt32(width: width, height: height))
        // Set the window position on screen
        try? window.appWindow.move(PointInt32(x: x, y: y))
        if let icon = App.context.iconPath {
            // Set the taskbar icon (displayed in the taskbar)
            try? window.appWindow.setTaskbarIcon(icon)
            // Set the title bar icon (displayed in the window's title bar)
            try? window.appWindow.setTitleBarIcon(icon)
        }
        window.appWindow.titleBar.preferredTheme = .useDefaultAppMode

        let hide: Button = root.requireElement("Hide")
        let show: Button = root.requireElement("Show")
        let close: Button = root.requireElement("Close")
        hide.click.addHandler { [weak window] _, _ in
            try? window?.appWindow.hide()
        }
        show.click.addHandler { [weak window] _, _ in
            try? window?.appWindow.hide()
            Task {
                try? await Task.sleep(for: .seconds(3))
                try? window?.appWindow.show()
            }
        }
        close.click.addHandler { [weak window] _, _ in
            try? window?.close()
        }
        return window
    }

    /// 上游的 SampleWindow2。
    private static func sampleWindow2() -> Window {
        let root: StackPanel = App.context.requireXaml(withString: centeredWindowXAML)
        let window = sampleWindow(content: root)
        setSampleWindowIcon(window)
        window.appWindow.titleBar.preferredTheme = .useDefaultAppMode
        // Center the window on the screen based on the available display area.
        if let area = try? DisplayArea.getFromWindowId(window.appWindow.id, .nearest)?.workArea {
            try? window.appWindow.move(
                PointInt32(
                    x: (area.width - window.appWindow.size.width) / 2, y: (area.height - window.appWindow.size.height) / 2))
        }
        return window
    }

    /// 上游的 SampleWindow3。
    private static func sampleWindow3(
        isAlwaysOnTop: Bool, isMaximizable: Bool, isMinimizable: Bool, isResizable: Bool, hasBorder: Bool, hasTitleBar: Bool
    ) throws -> Window {
        let presenter: OverlappedPresenter = try OverlappedPresenter.create()
        let root: StackPanel = App.context.requireXaml(withString: maximizeRestoreWindowXAML)
        let window = sampleWindow(content: root)
        presenter.isAlwaysOnTop = isAlwaysOnTop
        presenter.isMaximizable = isMaximizable
        presenter.isMinimizable = isMinimizable
        presenter.isResizable = isResizable
        try? presenter.setBorderAndTitleBar(hasBorder, hasTitleBar)
        try? window.appWindow.setPresenter(presenter)
        setSampleWindowIcon(window)
        window.appWindow.titleBar.preferredTheme = .useDefaultAppMode

        let maximizeRestore: Button = root.requireElement("MaximizeRestoreBtn")
        let minimize: Button = root.requireElement("MinimizeBtn")
        let restore: Button = root.requireElement("RestoreBtn")
        let close: Button = root.requireElement("CloseBtn")
        maximizeRestore.click.addHandler { [weak window] _, _ in
            if let presenter = window?.appWindow.presenter as? OverlappedPresenter {
                if presenter.state == .maximized {
                    try? presenter.restore()
                } else {
                    try? presenter.maximize()
                }
            }
        }
        minimize.click.addHandler { [weak window] _, _ in
            try? (window?.appWindow.presenter as? OverlappedPresenter)?.minimize()
        }
        restore.click.addHandler { [weak window] _, _ in
            guard let presenter = window?.appWindow.presenter as? OverlappedPresenter else { return }
            try? presenter.minimize()
            Task {
                try? await Task.sleep(for: .seconds(3))
                try? presenter.restore()
            }
        }
        close.click.addHandler { [weak window] _, _ in
            try? window?.close()
        }
        // MaximizeRestoreBtn toggles with the presenter's state
        window.sizeChanged.addHandler { sender, _ in
            maximizeRestore.content =
                ((sender as? Window)?.appWindow.presenter as? OverlappedPresenter)?.state == .maximized ? "Restore" : "Maximize"
        }
        return window
    }

    /// 上游的 SampleWindow4。
    private static func sampleWindow4(minWidth: Int32, minHeight: Int32, maxWidth: Int32, maxHeight: Int32) throws -> Window {
        let presenter: OverlappedPresenter = try OverlappedPresenter.create()
        let root: StackPanel = App.context.requireXaml(withString: minimizeRestoreWindowXAML)
        let window = sampleWindow(content: root)
        try? window.appWindow.resize(SizeInt32(width: 800, height: 500))
        setSampleWindowIcon(window)
        window.appWindow.titleBar.preferredTheme = .useDefaultAppMode
        presenter.preferredMinimumWidth = minWidth
        presenter.preferredMinimumHeight = minHeight
        presenter.preferredMaximumWidth = maxWidth
        presenter.preferredMaximumHeight = maxHeight
        presenter.isMaximizable = false
        try? window.appWindow.setPresenter(presenter)

        let minimize: Button = root.requireElement("MinimizeBtn")
        let restore: Button = root.requireElement("RestoreBtn")
        let close: Button = root.requireElement("CloseBtn")
        minimize.click.addHandler { [weak window] _, _ in
            try? (window?.appWindow.presenter as? OverlappedPresenter)?.minimize()
        }
        restore.click.addHandler { [weak window] _, _ in
            guard let presenter = window?.appWindow.presenter as? OverlappedPresenter else { return }
            try? presenter.minimize()
            Task {
                try? await Task.sleep(for: .seconds(3))
                try? presenter.restore()
            }
        }
        close.click.addHandler { [weak window] _, _ in
            try? window?.close()
        }
        return window
    }

    /// 上游的 ModalWindow：属主是页面所在的窗口。
    private static func modalWindow(owner: WindowId) throws -> Window {
        let presenter: OverlappedPresenter = try OverlappedPresenter.createForDialog()
        let root: StackPanel = App.context.requireXaml(withString: modalWindowXAML)
        let window = sampleWindow(content: root)
        let appWindow: AppWindow = window.appWindow
        let hwnd = HWND(bitPattern: UInt(appWindow.id.value))
        let scale = Float(GetDpiForWindow(hwnd)) / 96
        try? appWindow.resize(SizeInt32(width: Int32(400 * scale), height: Int32(300 * scale)))
        setSampleWindowIcon(window)
        appWindow.titleBar.preferredTheme = .useDefaultAppMode
        // Set this modal window's owner
        SetWindowLongPtrW(hwnd, GWLP_HWNDPARENT, Int64(owner.value))
        // Make the window modal (blocks interaction with the owner window until closed).
        presenter.isModal = true
        // Apply the presenter settings to the AppWindow.
        try? appWindow.setPresenter(presenter)
        // Show the modal window.
        try? appWindow.show()
        // Reactivate the owner when the modal window closes: Closed arrives while the owner is still disabled, and
        // WinAppSDK enables it only after the window is gone — too late for the system to hand the foreground back.
        window.closed.addHandler { _, _ in
            _ = EnableWindow(HWND(bitPattern: UInt(owner.value)), true)
        }

        let ok: Button = root.requireElement("OK")
        let cancel: Button = root.requireElement("Cancel")
        ok.click.addHandler { [weak window] _, _ in
            try? window?.close()
        }
        cancel.click.addHandler { [weak window] _, _ in
            try? window?.close()
        }
        return window
    }

    /// 上游的 SampleWindow6。
    private static func sampleWindow6() -> Window {
        let root: StackPanel = App.context.requireXaml(withString: fullScreenWindowXAML)
        let window = sampleWindow(content: root)
        setSampleWindowIcon(window)
        window.appWindow.titleBar.preferredTheme = .useDefaultAppMode
        // Set the window to Full-Screen mode
        try? window.appWindow.setPresenter(AppWindowPresenterKind.fullScreen)
        let close: Button = root.requireElement("Close")
        close.click.addHandler { [weak window] _, _ in
            try? window?.close()
        }
        return window
    }

    /// 上游的 SampleWindow7。
    private static func sampleWindow7(initialSizeIndex: Int32) throws -> Window {
        // Creates a CompactOverlay (Picture-in-Picture) presenter
        let presenter: CompactOverlayPresenter = try CompactOverlayPresenter.create()
        let root: StackPanel = App.context.requireXaml(withString: compactOverlayWindowXAML)
        let window = sampleWindow(content: root)
        setSampleWindowIcon(window)
        window.appWindow.titleBar.preferredTheme = .useDefaultAppMode
        // Sets the initial size of the CompactOverlay window
        presenter.initialSize =
            switch initialSizeIndex {
            case 1: .medium
            case 2: .large
            default: .small
            }
        try? window.appWindow.setPresenter(presenter)
        return window
    }

    // 选项栏不进源码显示，经 requireXaml 加载。
    private static let customizingOptionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Spacing="8">
            <TextBlock FontWeight="SemiBold" Text="Window title"/>
            <TextBox Name="WindowTitle" HorizontalAlignment="Stretch" PlaceholderText="Enter window title" Text="This is a title"/>
            <TextBlock FontWeight="SemiBold" Text="Window size"/>
            <Grid ColumnDefinitions="Auto,Auto">
                <NumberBox Name="WindowWidth" Grid.Column="0" Margin="0,0,8,0" Header="Width" LargeChange="100" Maximum="1000" Minimum="200"
                           SmallChange="10" SpinButtonPlacementMode="Inline" Value="800"/>
                <NumberBox Name="WindowHeight" Grid.Column="1" Header="Height" LargeChange="100" Maximum="700" Minimum="200" SmallChange="10"
                           SpinButtonPlacementMode="Inline" Value="500"/>
            </Grid>
            <TextBlock FontWeight="SemiBold" Text="Window postion"/>
            <Grid ColumnDefinitions="Auto,Auto">
                <NumberBox Name="XPoint" Grid.Column="0" Margin="0,0,8,0" Header="X" LargeChange="100" Maximum="800" Minimum="0" SmallChange="10"
                           SpinButtonPlacementMode="Inline" Value="50"/>
                <NumberBox Name="YPoint" Grid.Column="1" Header="Y" LargeChange="100" Maximum="300" Minimum="0" SmallChange="10"
                           SpinButtonPlacementMode="Inline" Value="50"/>
            </Grid>
        </StackPanel>
        """

    private static let overlappedOptionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Spacing="8">
            <ToggleSwitch Name="IsAlwaysOnTop" Header="IsAlwaysOnTop" IsOn="False" OffContent="false" OnContent="true">
                <ToolTipService.ToolTip>
                    <TextBlock Text="Keeps the window above all other windows when enabled." TextWrapping="Wrap"/>
                </ToolTipService.ToolTip>
            </ToggleSwitch>
            <ToggleSwitch Name="IsMaximizable" Header="IsMaximizable" IsOn="True" OffContent="false" OnContent="true">
                <ToolTipService.ToolTip>
                    <TextBlock Text="Controls the visibility and enable state of the maximize button." TextWrapping="Wrap"/>
                </ToolTipService.ToolTip>
            </ToggleSwitch>
            <ToggleSwitch Name="IsMinimizable" Header="IsMinimizable" IsOn="True" OffContent="false" OnContent="true">
                <ToolTipService.ToolTip>
                    <TextBlock Text="Controls the visibility and enable state of the minimize button." TextWrapping="Wrap"/>
                </ToolTipService.ToolTip>
            </ToggleSwitch>
            <ToggleSwitch Name="IsResizable" Header="IsResizable" IsOn="True" OffContent="false" OnContent="true">
                <ToolTipService.ToolTip>
                    <TextBlock Text="Allows resizing the window by dragging its edges." TextWrapping="Wrap"/>
                </ToolTipService.ToolTip>
            </ToggleSwitch>
            <ToggleSwitch Name="HasBorder" Header="HasBorder" IsOn="True" OffContent="false" OnContent="true">
                <ToolTipService.ToolTip>
                    <TextBlock Text="Determines if the window has a visible outer border." TextWrapping="Wrap"/>
                </ToolTipService.ToolTip>
            </ToggleSwitch>
            <ToggleSwitch Name="HasTitleBar" Header="HasTitleBar" IsOn="True" OffContent="false" OnContent="true">
                <ToolTipService.ToolTip>
                    <TextBlock Text="Specifies whether the window includes a system title bar." TextWrapping="Wrap"/>
                </ToolTipService.ToolTip>
            </ToggleSwitch>
        </StackPanel>
        """

    private static let minimumMaximumOptionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Spacing="8">
            <NumberBox Name="MinWidthBox" Header="PreferredMinimumWidth" Value="400"/>
            <NumberBox Name="MinHeightBox" Header="PreferredMinimumHeight" Value="400"/>
            <NumberBox Name="MaxWidthBox" Header="PreferredMaximumWidth" Value="1000"/>
            <NumberBox Name="MaxHeightBox" Header="PreferredMaximumHeight" Value="1000"/>
        </StackPanel>
        """

    private static let compactOverlayOptionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Spacing="8">
            <ComboBox Name="InitialSize" Width="150" Header="InitialSize" SelectedIndex="0">
                <ComboBoxItem Content="Small"/>
                <ComboBoxItem Content="Medium"/>
                <ComboBoxItem Content="Large"/>
            </ComboBox>
            <TextBlock Name="InitialSizeDescription" Width="250" Text="Small: Window size is approximately 5% of the display's work area."
                       TextWrapping="Wrap"/>
        </StackPanel>
        """

    /// 带 ToolTip 的关闭按钮，上游的 SampleWindow1 里那一个（另有一种不带 ToolTip 的，见 closeButtonXAML）。
    private static let sampleWindow1XAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" HorizontalAlignment="Center"
                    VerticalAlignment="Center" Spacing="8">
            <Button Name="Hide" Content="Hide" Width="200">
                <ToolTipService.ToolTip>
                    <TextBlock Text="Hides the window from all UX representations in the system but keeps the object alive." TextWrapping="Wrap"/>
                </ToolTipService.ToolTip>
            </Button>
            <Button Name="Show" Width="200">
                <ToolTipService.ToolTip>
                    <TextBlock Text="Hides and then shows the window and activates it after 3 seconds." TextWrapping="Wrap"/>
                </ToolTipService.ToolTip>
                <TextBlock Text="Hide and show the window after 3 seconds" TextWrapping="WrapWholeWords" TextAlignment="Center"/>
            </Button>
            <Button Name="Close" AutomationProperties.Name="Close" Width="200" Margin="0,16,0,0">
                <ToolTipService.ToolTip>
                    <TextBlock Text="Closes the window and releases all resources." TextWrapping="Wrap"/>
                </ToolTipService.ToolTip>
                <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
                    <SymbolIcon Symbol="Cancel" Foreground="{ThemeResource SystemFillColorCriticalBrush}" Margin="0,0,4,0"/>
                    <TextBlock Text="Close" Foreground="{ThemeResource SystemFillColorCriticalBrush}"/>
                </StackPanel>
            </Button>
        </StackPanel>
        """

    private static let centeredWindowXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" HorizontalAlignment="Center"
                    VerticalAlignment="Center" Spacing="8">
            <TextBlock Text="This is a centred sample window" Style="{ThemeResource TitleTextBlockStyle}" TextAlignment="Center"/>
        </StackPanel>
        """

    private static let closeButtonXAML = """
        <Button Name="CloseBtn" AutomationProperties.Name="Close" Width="200" Margin="0,16,0,0">
            <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
                <SymbolIcon Symbol="Cancel" Margin="0,0,4,0" Foreground="{ThemeResource SystemFillColorCriticalBrush}"/>
                <TextBlock Text="Close" Foreground="{ThemeResource SystemFillColorCriticalBrush}"/>
            </StackPanel>
        </Button>
        """

    private static let maximizeRestoreWindowXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" HorizontalAlignment="Center"
                    VerticalAlignment="Center" Spacing="10">
            <Button Name="MaximizeRestoreBtn" Content="Maximize" Width="200"/>
            <Button Name="MinimizeBtn" Content="Minimize" Width="200"/>
            <Button Name="RestoreBtn" Width="200">
                <TextBlock Text="Minimize and restore the window after 3 seconds" TextWrapping="WrapWholeWords" TextAlignment="Center"/>
            </Button>
            \(closeButtonXAML)
        </StackPanel>
        """

    private static let minimizeRestoreWindowXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" HorizontalAlignment="Center"
                    VerticalAlignment="Center" Spacing="10">
            <Button Name="MinimizeBtn" Content="Minimize" Width="200"/>
            <Button Name="RestoreBtn" Width="200">
                <TextBlock Text="Minimize and restore the window after 3 seconds" TextWrapping="WrapWholeWords" TextAlignment="Center"/>
            </Button>
            \(closeButtonXAML)
        </StackPanel>
        """

    private static let modalWindowXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" HorizontalAlignment="Center"
                    VerticalAlignment="Center" Spacing="8">
            <TextBlock Text="Modal Window" Style="{ThemeResource TitleTextBlockStyle}" TextAlignment="Center"/>
            <TextBlock Text="This is a modal window created using AppWindow with OverlappedPresenter." Style="{ThemeResource BodyTextBlockStyle}"
                       TextAlignment="Center" TextWrapping="Wrap"/>
            <StackPanel Orientation="Horizontal" HorizontalAlignment="Center" Spacing="8">
                <Button Name="OK" Content="OK" Width="80" Style="{StaticResource AccentButtonStyle}"/>
                <Button Name="Cancel" Content="Cancel" Width="80"/>
            </StackPanel>
        </StackPanel>
        """

    private static let fullScreenWindowXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" HorizontalAlignment="Center"
                    VerticalAlignment="Center" Spacing="8">
            <TextBlock Text="This window is running in Fullscreen mode" Style="{ThemeResource TitleTextBlockStyle}" TextAlignment="Center"/>
            <Button Name="Close" AutomationProperties.Name="Close" Width="200" HorizontalAlignment="Center">
                <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
                    <SymbolIcon Symbol="Cancel" Foreground="{ThemeResource SystemFillColorCriticalBrush}" Margin="0,0,4,0"/>
                    <TextBlock Text="Close" Foreground="{ThemeResource SystemFillColorCriticalBrush}"/>
                </StackPanel>
            </Button>
        </StackPanel>
        """

    private static let compactOverlayWindowXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" HorizontalAlignment="Center"
                    VerticalAlignment="Center" Spacing="8">
            <TextBlock Text="This window is set to CompactOverlay (Picture-in-Picture) mode." TextAlignment="Center" TextWrapping="Wrap"/>
        </StackPanel>
        """
}
