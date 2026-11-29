import AccessibilityModule
import BasicInputModule
import CollectionsModule
import ControlsModule
import DateAndTimeModule
import DesignModule
import DialogsAndFlyoutsModule
import Foundation
import FundamentalsModule
import HomeModule
import LayoutModule
import MediaModule
import MenusAndToolbarsModule
import MotionModule
import NavigationModule
import RsUI
import ScrollingModule
import ShellModule
import StatusAndInfoModule
import StylesModule
import SystemModule
import TextModule
// @main 的 main() 见证方法在 WinUI.SwiftApplication，不导入则 Swift 6.4 起告警
import WinUI
import WindowingModule

@main
class SwiftWinUIGalleryApp: App, @unchecked Sendable {
    override class var groupName: String { "SwiftWorks" }
    override class var productName: String { "SwiftWinUIGallery" }
    override class var resourceBundle: Bundle { .module }

    /// 除 Home 外的导航项都由 Controls 模块生成，内容模块排在后面，不提供导航项。
    override class var modules: [any Module] {
        [
            HomeModule(), ControlsModule(),
            FundamentalsModule(), DesignModule(), AccessibilityModule(),
            BasicInputModule(), CollectionsModule(), DateAndTimeModule(), DialogsAndFlyoutsModule(),
            LayoutModule(), MediaModule(), MenusAndToolbarsModule(), MotionModule(),
            NavigationModule(), ScrollingModule(), ShellModule(), StatusAndInfoModule(),
            StylesModule(), SystemModule(), TextModule(), WindowingModule(),
        ]
    }
}
