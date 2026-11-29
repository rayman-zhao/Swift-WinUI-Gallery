import Foundation

/// 上游 ControlInfoData.json 的 19 个分组，声明顺序即导航顺序。
public enum ControlGroup: String, CaseIterable {
    case fundamentals
    case design
    case accessibility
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

    /// 上游的三个特殊分区不进 All 页，但参与搜索与 Home。
    public var showsInAll: Bool {
        switch self {
        case .fundamentals, .design, .accessibility: false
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

    /// 取自上游 MainWindow.xaml 与 ControlInfoData.json 的 IconGlyph。
    public var icon: String {
        switch self {
        case .fundamentals: "\u{E8F1}"
        case .design: "\u{EB3C}"
        case .accessibility: "\u{E776}"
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
}
