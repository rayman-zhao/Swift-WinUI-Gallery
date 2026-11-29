import Foundation
import RsUI
import WinUI

/// 一个可浏览的示例条目，对应上游 ControlInfoData.json 的一项。
public struct ControlItem {
    /// 上游的 UniqueId，全库唯一，也是 URL 的最后一段。
    public let id: String
    /// 以下文案均为所属模块字符串表的 key。
    public let title: String
    public let subtitle: String
    public let description: String
    public let tags: [String]
    public let isExperimental: Bool
    /// 新增或最近更新的日期，Home 页的 "Recently added or updated" 取用。
    public let updatedAt: Date?
    public let sample: @MainActor () -> UIElement

    /// 登记时由注册表填入，文案按它查表；语言切换后页面重建即得新语言。
    var table = "Localizable"

    public init(
        id: String,
        title: String,
        subtitle: String = "",
        description: String = "",
        tags: [String] = [],
        isExperimental: Bool = false,
        updatedAt: Date? = nil,
        sample: @escaping @MainActor () -> UIElement
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.description = description
        self.tags = tags
        self.isExperimental = isExperimental
        self.updatedAt = updatedAt
        self.sample = sample
    }

    public var url: URL {
        URL(string: "\(controlsURL)/item/\(id)")!
    }

    public var localizedTitle: String {
        localized(title)
    }

    public var localizedSubtitle: String {
        localized(subtitle)
    }

    public var localizedDescription: String {
        localized(description)
    }

    private func localized(_ key: String) -> String {
        key.isEmpty ? "" : App.context.tr(key, table: table)
    }
}
