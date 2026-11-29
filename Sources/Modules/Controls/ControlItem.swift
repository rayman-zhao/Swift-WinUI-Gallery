import Foundation
import RsUI
import WinUI

/// 一个可浏览的示例条目，对应上游 ControlInfoData.json 的一项。
public struct ControlItem {
    /// 上游的 UniqueId，全库唯一，也是 URL 的最后一段。
    public let id: String
    /// 磁贴图片的文件名（不含扩展名），省略时与 id 同名。
    public let image: String
    public let tags: [String]
    /// 同上游的 IsNew / IsUpdated，手工维护；Home 页的 "Recently added or updated" 取用。
    public let isNew: Bool
    public let isUpdated: Bool
    public let isExperimental: Bool
    public let sample: @MainActor () -> UIElement

    /// 登记时由注册表填入，文案按它查表；语言切换后页面重建即得新语言。
    var table = "Localizable"

    public init(
        id: String,
        image: String? = nil,
        tags: [String] = [],
        isNew: Bool = false,
        isUpdated: Bool = false,
        isExperimental: Bool = false,
        sample: @escaping @MainActor () -> UIElement
    ) {
        self.id = id
        self.image = image ?? id
        self.tags = tags
        self.isNew = isNew
        self.isUpdated = isUpdated
        self.isExperimental = isExperimental
        self.sample = sample
    }

    public var url: URL {
        URL(string: "\(controlsURL)/item/\(id)")!
    }

    public var localizedTitle: String {
        localized("title")
    }

    public var localizedSubtitle: String {
        localized("subtitle")
    }

    public var localizedDescription: String {
        localized("description")
    }

    /// 文案的 key 约定为 "<UniqueId>.<字段>"，原文与译文都只存在字符串表里。
    /// 表里没有的视为没有（上游有 7 个条目没有 description）。
    private func localized(_ field: String) -> String {
        let key = "\(id).\(field)"
        let text = App.context.tr(key, table: table)
        return text == key ? "" : text
    }
}
