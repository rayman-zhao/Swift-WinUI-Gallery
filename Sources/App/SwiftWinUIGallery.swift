import ControlsModule
import Foundation
import HomeModule
import RsUI
// @main 的 main() 见证方法在 WinUI.SwiftApplication，不导入则 Swift 6.4 起告警
import WinUI

@main
class SwiftWinUIGalleryApp: App, @unchecked Sendable {
    override class var groupName: String { "SwiftWorks" }
    override class var productName: String { "SwiftWinUIGallery" }
    override class var resourceBundle: Bundle { .module }

    /// 除 Home 外的导航项都由 Controls 模块生成，内容模块排在后面，不提供导航项。
    override class var modules: [any Module] {
        [HomeModule(), ControlsModule()]
    }
}
