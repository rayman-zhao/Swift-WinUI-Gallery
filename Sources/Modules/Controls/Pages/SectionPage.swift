import RsUI
import WinUI

final class SectionPage: GalleryPage {
    let group: ControlGroup

    init(group: ControlGroup) {
        self.group = group
        super.init(url: group.sectionURL, title: { group.localizedTitle })
    }

    override var content: UIElement? {
        makeControlGrid(ControlRegistry.shared.items(in: group)) { [weak self] item in
            self?.context?.open(item.url)
        }
    }
}
