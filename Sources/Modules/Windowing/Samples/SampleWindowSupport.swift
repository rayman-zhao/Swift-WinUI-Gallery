import RsUI
import WinUI

private var openSampleWindows: [Window] = []

/// 建一个 Mica 示例窗口并登记。窗口的 Swift 包装只靠 Swift 引用存活，开着的窗口留在这里，处理器里的 `[weak window]`
/// 才解析得到；关闭时移出（上游的 WindowHelper.TrackWindow 做同样的登记）。
func sampleWindow(content: UIElement) -> Window {
    let window = Window()
    window.systemBackdrop = MicaBackdrop()
    window.content = content
    openSampleWindows.append(window)
    window.closed.addHandler { sender, _ in
        guard let closed = sender as? Window else { return }
        openSampleWindows.removeAll { $0 == closed }
    }
    return window
}

/// 上游示例窗口的图标是 Assets/Tiles/GalleryIcon.ico，这里是应用图标。
func setSampleWindowIcon(_ window: Window) {
    if let icon = App.context.iconPath {
        try? window.appWindow.setIcon(icon)
    }
}
