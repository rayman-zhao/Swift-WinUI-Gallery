import Foundation
import RsUI
import WinUI

final class SectionPage: RsUI.Page {
    var view: UIElement?
    var context: WindowContext?
    let group: ControlGroup

    init(group: ControlGroup) {
        self.group = group
    }

    var url: URL { group.sectionURL }
    var title: String { group.localizedTitle }
    var header: Any? { group.localizedTitle }

    func windowContextDidChange(to context: WindowContext) {
        self.context = context
    }

    var content: UIElement? {
        makeControlGrid(ControlRegistry.shared.items(in: group)) { [weak self] item in
            self?.context?.open(item.url)
        }
    }
}
