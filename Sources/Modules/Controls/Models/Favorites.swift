import RsFoundation
import RsUI

/// 收藏的条目 id，保存在应用偏好里；Home 页按收藏先后列出。
public struct Favorites: PreferenceValue {
    public var ids: [String] = []

    public init() {}

    public static var current: Favorites {
        App.context.preferences.load(for: Favorites.self)
    }

    public static func set(_ favorite: Bool, for id: String) {
        var favorites = current
        favorites.ids.removeAll { $0 == id }
        if favorite {
            favorites.ids.append(id)
        }
        App.context.preferences.save(favorites)
    }

    public static func removeAll() {
        App.context.preferences.save(Favorites())
    }
}
