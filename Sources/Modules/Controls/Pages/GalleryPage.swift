import Foundation
import RsUI
import WinUI

/// Gallery 页面的公共部分：URL、标题、视图缓存槽位和窗口上下文；页头就是标题。
/// view 声明为 open：要每次显示都重建的页（Home）覆写它，恒返回 nil 让框架重新 makeView。
open class GalleryPage: RsUI.Page {
    public let url: URL
    open var view: UIElement?
    public var context: WindowContext?

    private let titleProvider: @MainActor () -> String

    /// - Parameter title: 每次读取时求值，切换语言后重建的页面即为新语言。
    public init(url: URL, title: @escaping @MainActor () -> String) {
        self.url = url
        self.titleProvider = title
    }

    public var title: String {
        titleProvider()
    }

    open var header: Any? {
        title
    }

    /// 模板路径的内容区；整页自定义布局的页覆写 makeView，留空即可。
    open var content: UIElement? { nil }

    /// 整页视图，默认组装 header/content 模板。基类必须自己实现这个方法：协议扩展里的默认实现
    /// 不参与动态派发，留给扩展的话子类的同名方法不会被框架调用到。
    open func makeView() -> UIElement {
        makeTemplateView()
    }

    public func windowContextDidChange(to context: WindowContext) {
        self.context = context
    }
}
