/// 各内容模块在 init 里向它登记条目。
/// App.modules 每次读取都新建一套模块实例，所以同一 id 再登记只覆盖不追加。
public final class ControlRegistry {
    public static let shared = ControlRegistry()

    // 数组保登记顺序（导航子项按此排列），不能用字典：Swift 字典不保证插入顺序。
    private var itemsByGroup: [ControlGroup: [ControlItem]] = [:]

    private init() {}

    /// - Parameter table: 条目文案所在的字符串表。
    public func add(_ items: [ControlItem], to group: ControlGroup, table: String) {
        var registered = itemsByGroup[group] ?? []
        for item in items {
            var copy = item
            copy.table = table
            copy.group = group
            if let index = registered.firstIndex(where: { $0.id == item.id }) {
                registered[index] = copy
            } else {
                registered.append(copy)
            }
        }
        itemsByGroup[group] = registered
    }

    public func items(in group: ControlGroup) -> [ControlItem] {
        itemsByGroup[group] ?? []
    }

    public var allItems: [ControlItem] {
        ControlGroup.allCases.flatMap { items(in: $0) }
    }

    public func item(withID id: String) -> ControlItem? {
        allItems.first { $0.id == id }
    }
}
