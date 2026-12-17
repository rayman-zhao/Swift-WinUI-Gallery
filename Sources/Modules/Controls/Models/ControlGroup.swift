import Foundation

/// 上游 ControlInfoData.json 的 19 个分组，加上本库自己的 SwiftOnWinUI，声明顺序即导航顺序。
public enum ControlGroup: String, CaseIterable {
    case fundamentals
    case design
    case accessibility
    case swiftOnWinUI
    case basicInput
    case collections
    case dateAndTime
    case dialogsAndFlyouts
    case layout
    case media
    case menusAndToolbars
    case motion
    case navigation
    case scrolling
    case shell
    case statusAndInfo
    case styles
    case system
    case text
    case windowing

    /// 上游的三个特殊分区和本库的 SwiftOnWinUI 不进 All 页，但参与搜索与 Home。
    public var showsInAll: Bool {
        switch self {
        case .fundamentals, .design, .accessibility, .swiftOnWinUI: false
        default: true
        }
    }

    public var sectionURL: URL {
        URL(string: "\(controlsURL)/section/\(rawValue)")!
    }

    /// 提供该分组内容的模块名，也是它在 Sources/Modules 下的目录名。
    var moduleName: String {
        rawValue.prefix(1).uppercased() + rawValue.dropFirst()
    }

    /// 标题即字符串表 key。
    public var title: String {
        switch self {
        case .fundamentals: "Fundamentals"
        case .design: "Design"
        case .accessibility: "Accessibility"
        case .swiftOnWinUI: "Swift on WinUI"
        case .basicInput: "Basic input"
        case .collections: "Collections"
        case .dateAndTime: "Date & time"
        case .dialogsAndFlyouts: "Dialogs & flyouts"
        case .layout: "Layout"
        case .media: "Media"
        case .menusAndToolbars: "Menus & toolbars"
        case .motion: "Motion"
        case .navigation: "Navigation"
        case .scrolling: "Scrolling"
        case .shell: "Shell"
        case .statusAndInfo: "Status & info"
        case .styles: "Styles"
        case .system: "System"
        case .text: "Text"
        case .windowing: "Windowing"
        }
    }

    public var localizedTitle: String {
        tr(title)
    }

    /// 取自上游 MainWindow.xaml 与 ControlInfoData.json 的 IconGlyph。SwiftOnWinUI 上游没有，也不用字形
    /// （字体里没有雨燕）：它的导航图标见 iconXAML。
    public var icon: String {
        switch self {
        case .fundamentals: "\u{E8F1}"
        case .design: "\u{EB3C}"
        case .accessibility: "\u{E776}"
        case .swiftOnWinUI: ""
        case .basicInput: "\u{E73A}"
        case .collections: "\u{E80A}"
        case .dateAndTime: "\u{EC92}"
        case .dialogsAndFlyouts: "\u{E15F}"
        case .layout: "\u{E8A1}"
        case .media: "\u{E173}"
        case .menusAndToolbars: "\u{E74E}"
        case .motion: "\u{E945}"
        case .navigation: "\u{E700}"
        case .scrolling: "\u{E174}"
        case .shell: "\u{E1E4}"
        case .statusAndInfo: "\u{E946}"
        case .styles: "\u{E2B1}"
        case .system: "\u{E770}"
        case .text: "\u{E8D2}"
        case .windowing: "\u{E7C4}"
        }
    }

    /// 不用字形的分组的导航图标（IconElement 的 XAML），其余分组为 nil。
    public var iconXAML: String? {
        switch self {
        case .swiftOnWinUI: swiftOnWinUIIconXAML
        default: nil
        }
    }
}

/// 雨燕取自本库图标 MSIX/logo/SwiftWinUIGallery.svg 的鸟形路径。PathIcon 按坐标原样绘制、不随 FontSize 缩放，
/// 路径已缩放进导航图标的 16×16 框。
private let swiftOnWinUIIconXAML = """
    <PathIcon xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
              Data="M14.456 10.821 14.479 10.744 14.502 10.667 14.522 10.588
    15.374 7.193 13.295 3.179 9.775 1.065 11.318 3.156 12 5.689 11.394 7.903
    11.34 8.1 11.275 8.29 11.203 8.475 11.125 8.423 11.026 8.365 10.895 8.292
    10.895 8.292 7.394 6.131 3.6 2.308 3.5 2.207 5.623 5.342 8.032 7.887
    6.897 7.25 3.734 4.949 1.731 3.116 1.977 3.526 2.27 3.921 2.592 4.302
    4.264 6.422 6.445 9.039 9.058 11.049 7.222 12.172 4.628 12.259 2.045 11.05
    1.413 10.753 0.812 10.394 0.25 9.979 1.343 11.727 3.027 13.236 5.076 14.117
    7.52 15.167 9.95 15.096 11.76 14.134 11.767 14.131 11.778 14.125 11.787 14.12
    11.861 14.08 11.935 14.039 12.006 13.996 12.876 13.545 14.594 13.087 15.516 14.881
    15.742 15.32 16.222 12.993 14.458 10.822 Z"/>
    """
