/// 各内容模块在 init 里向它登记条目。
/// App.modules 每次读取都新建一套模块实例，所以按条目 id 存，重复登记只覆盖不追加。
public final class ControlRegistry {
    public static let shared = ControlRegistry()

    private var itemsByGroup: [ControlGroup: [String: ControlItem]] = [:]

    private init() {}

    /// - Parameter table: 条目文案所在的字符串表。
    public func add(_ items: [ControlItem], to group: ControlGroup, table: String) {
        for item in items {
            var registered = item
            registered.table = table
            itemsByGroup[group, default: [:]][item.id] = registered
        }
    }

    public func items(in group: ControlGroup) -> [ControlItem] {
        Array((itemsByGroup[group] ?? [:]).values)
    }

    public func item(withID id: String) -> ControlItem? {
        itemsByGroup.values.lazy.compactMap { $0[id] }.first
    }
}
