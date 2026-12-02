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
    /// API 命名空间与基类链，页头的 ⓘ 浮出控件显示。
    public let apiNamespace: String?
    public let baseClasses: [String]
    /// 文档链接，页头的 Documentation 下拉显示。
    public let docs: [(title: String, url: String)]
    /// 控件在 WinUI 仓库 controls/dev 下的源码路径。
    public let sourcePath: String?
    /// 示例源码文件在模块目录下的路径，页头的 Sample page source code 链接指向它；nil 时链接指向模块目录。
    public let sampleSource: String?
    /// 同上游的 IsNew / IsUpdated，手工维护；Home 页的 "Recently added or updated" 取用。
    public let isNew: Bool
    public let isUpdated: Bool
    /// 每次导航都重新调用：示例的元素只能有一个父级，同上游每次导航都是新的页面。
    /// 参数是页面的 WindowContext，示例要导航或弹对话框时用它。
    public let examples: @MainActor (WindowContext) -> [ControlExample]

    /// 登记时由注册表填入：文案按 table 查表，语言切换后页面重建即得新语言。
    var table = "Localizable"
    var group: ControlGroup?

    public init(
        id: String,
        image: String? = nil,
        tags: [String] = [],
        apiNamespace: String? = nil,
        baseClasses: [String] = [],
        docs: [(title: String, url: String)] = [],
        sourcePath: String? = nil,
        sampleSource: String? = nil,
        isNew: Bool = false,
        isUpdated: Bool = false,
        examples: @escaping @MainActor (WindowContext) -> [ControlExample]
    ) {
        self.id = id
        self.image = image ?? id
        self.tags = tags
        self.apiNamespace = apiNamespace
        self.baseClasses = baseClasses
        self.docs = docs
        self.sourcePath = sourcePath
        self.sampleSource = sampleSource
        self.isNew = isNew
        self.isUpdated = isUpdated
        self.examples = examples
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
