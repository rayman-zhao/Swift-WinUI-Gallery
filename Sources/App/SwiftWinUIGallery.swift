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
import SwiftOnWinUIModule
import SystemModule
import TextModule
// @main 的 main() 见证方法在 WinUI.SwiftApplication，不导入则 Swift 6.4 起告警
import WinAppSDK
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
            FundamentalsModule(), DesignModule(), AccessibilityModule(), SwiftOnWinUIModule(),
            BasicInputModule(), CollectionsModule(), DateAndTimeModule(), DialogsAndFlyoutsModule(),
            LayoutModule(), MediaModule(), MenusAndToolbarsModule(), MotionModule(),
            NavigationModule(), ScrollingModule(), ShellModule(), StatusAndInfoModule(),
            StylesModule(), SystemModule(), TextModule(), WindowingModule(),
        ]
    }

    /// 未打包进程（开发时的调试构建）要先向通知平台登记才发得出通知；打包后由包标识登记，这里不做。
    /// 登记会在当前用户的注册表里记下本 exe 的通知激活器，退出时一并清掉，不给调试构建留残留。
    override func onLaunched(_ args: WinUI.LaunchActivatedEventArgs) {
        if !isPackaged { try? AppNotificationManager.default.register() }
        super.onLaunched(args)
    }

    override func onShutdown(exitCode: Int32) {
        if !isPackaged { try? AppNotificationManager.default.unregisterAll() }
        super.onShutdown(exitCode: exitCode)
    }
}
