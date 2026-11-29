import Foundation
import RsUI
import WinUI

let host = "home"
let hostURL = URL(string: "rs://\(host)")!

func tr(_ keyAndValue: String) -> String {
    App.context.tr(keyAndValue, table: "HomeModule")
}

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
