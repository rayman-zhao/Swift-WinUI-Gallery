import ControlsModule
import RsUI
import WinUI

final class HomePage: GalleryPage, RsUI.Page {
    init() {
        super.init(url: hostURL, title: { tr("Home") })
    }

    // 上游 Home 页的大标题是应用名
    override var header: Any? { App.context.tr(App.context.productName, table: "App") }

    var content: UIElement? { nil }
}
