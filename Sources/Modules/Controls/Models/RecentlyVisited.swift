import RsFoundation
import RsUI

/// 最近访问过的条目 id，最新的在前，保存在应用偏好里；Home 页按此顺序列出。
/// TODO: 上游在最近访问和收藏变化后会重建任务栏 JumpList（Recent / Favorites 两个分组，点击直达条目，
/// 见其 JumpListHelper），这里还没做。
public struct RecentlyVisited: PreferenceValue {
    /// 同上游的 MaxRecentlyVisitedSamples。
    public static let maxCount = 7

    public var ids: [String] = []

    public init() {}

    public static var current: RecentlyVisited {
        App.context.preferences.load(for: RecentlyVisited.self)
    }

    public static func record(_ id: String) {
        var visited = current
        visited.ids.removeAll { $0 == id }
        visited.ids.insert(id, at: 0)
        if visited.ids.count > maxCount {
            visited.ids.removeLast(visited.ids.count - maxCount)
        }
        App.context.preferences.save(visited)
    }

    public static func remove(_ id: String) {
        var visited = current
        visited.ids.removeAll { $0 == id }
        App.context.preferences.save(visited)
    }

    public static func removeAll() {
        App.context.preferences.save(RecentlyVisited())
    }
}
