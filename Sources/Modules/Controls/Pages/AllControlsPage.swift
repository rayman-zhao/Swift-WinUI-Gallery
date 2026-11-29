import RsUI
import WinUI

final class AllControlsPage: GalleryPage {
    init() {
        super.init(url: controlsURL, title: { tr("All") })
    }

    override var content: UIElement? {
        let items = ControlGroup.allCases.filter(\.showsInAll).flatMap { ControlRegistry.shared.items(in: $0) }
        return makeControlGrid(items) { [weak self] item in
            self?.context?.open(item.url)
        }
    }
}
