import RsUI
import WinUI

final class SectionPage: GalleryPage, RsUI.Page {
    let group: ControlGroup

    init(group: ControlGroup) {
        self.group = group
        super.init(url: group.sectionURL, title: { group.localizedTitle })
    }

    var content: UIElement? {
        makeControlGrid(ControlRegistry.shared.items(in: group)) { [weak self] item in
            self?.context?.open(item.url)
        }
    }
}
