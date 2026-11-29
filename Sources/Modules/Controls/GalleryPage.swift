import Foundation
import RsUI
import WinUI

/// Gallery 页面的公共部分：URL、标题、视图缓存槽位和窗口上下文；页头就是标题。
open class GalleryPage {
    public let url: URL
    public var view: UIElement?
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

    public func windowContextDidChange(to context: WindowContext) {
        self.context = context
    }
}
