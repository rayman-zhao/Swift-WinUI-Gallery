import Foundation
import RsUI
import WinUI

final class HomePage: RsUI.Page {
    var view: UIElement?
    var url: URL { hostURL }
    var title: String { tr("Home") }
    // 上游 Home 页的大标题是应用名
    var header: Any? { App.context.tr(App.context.productName, table: "App") }
    var content: UIElement? { nil }
}
