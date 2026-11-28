import Foundation
import RsUI
// @main 的 main() 见证方法在 WinUI.SwiftApplication，不导入则 Swift 6.4 起告警
import WinUI

@main
class SwiftWinUIGalleryApp: App, @unchecked Sendable {
    override class var groupName: String { "SwiftWorks" }
    override class var productName: String { "SwiftWinUIGallery" }
    override class var resourceBundle: Bundle { .module }
}
