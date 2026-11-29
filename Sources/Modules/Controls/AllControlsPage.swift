import Foundation
import RsUI
import WinUI

final class AllControlsPage: RsUI.Page {
    var view: UIElement?
    var context: WindowContext?

    let url = controlsURL
    var title: String { tr("All") }
    var header: Any? { tr("All") }

    func windowContextDidChange(to context: WindowContext) {
        self.context = context
    }

    var content: UIElement? {
        let items = ControlGroup.allCases.filter(\.showsInAll).flatMap { ControlRegistry.shared.items(in: $0) }
        return makeControlGrid(items) { [weak self] item in
            self?.context?.open(item.url)
        }
    }
}
