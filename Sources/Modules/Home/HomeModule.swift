import Foundation
import RsUI
import WinUI

let host = "home"
let hostURL = URL(string: "rs://\(host)")!

func tr(_ keyAndValue: String) -> String {
    App.context.tr(keyAndValue, table: "HomeModule")
}

/// TODO: 上游启动时停在 Home 并聚焦标题栏的搜索框，还支持 winui-gallery://NewControls 直达 Home；两者都在外壳层
/// （RsUI 启动时恢复上次的页面，搜索框目前只是占位），没有做。
public final class HomeModule: @MainActor Module {
    public let id = host

    public init() {}

    public func navigationViewMenuItems(in context: WindowContext) -> [NavigationViewItemBase] {
        [NavigationViewItem.build(iconGlyph: "\u{E80F}", label: tr("Home"), url: hostURL.absoluteString)]
    }

    public func navigationDidRequest(for url: URL, in context: WindowContext) -> RsUI.Page? {
        url == hostURL ? HomePage() : nil
    }
}
