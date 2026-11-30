import RsFoundation
import RsUI

/// 导航样式的偏好。默认值同上游：窗格在左侧，导航按钮只有后退（TitleBar 自带的后退按钮）。
/// RsUI 不保存样式，这里存的就是它的 `NavigationViewStyle`。
struct NavigationSettings: PreferenceValue {
    var style = NavigationViewStyle(orientation: .left, buttons: .back)

    static var current: NavigationViewStyle {
        App.context.preferences.load(for: NavigationSettings.self).style
    }

    static func save(_ style: NavigationViewStyle) {
        App.context.preferences.save(NavigationSettings(style: style))
    }
}
