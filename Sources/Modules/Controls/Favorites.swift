import RsFoundation
import RsUI

/// 收藏的条目 id，保存在应用偏好里。
struct Favorites: PreferenceValue {
    var ids: [String] = []

    static var current: Favorites {
        App.context.preferences.load(for: Favorites.self)
    }

    static func set(_ favorite: Bool, for id: String) {
        var favorites = current
        favorites.ids.removeAll { $0 == id }
        if favorite {
            favorites.ids.append(id)
        }
        App.context.preferences.save(favorites)
    }
}
