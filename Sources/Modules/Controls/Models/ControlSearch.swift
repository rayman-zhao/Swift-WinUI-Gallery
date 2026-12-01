import Foundation
import RsUI

/// 上游的搜索匹配：查询按空格分词，每个词都要命中才算命中，词越多越精确。
enum ControlSearch {
    /// 搜索框的建议：标题或标签命中；标题以整个查询开头的排前面，其余按标题排序。
    static func suggestions(for query: String) -> [ControlItem] {
        let tokens = tokens(in: query)
        guard !tokens.isEmpty else { return [] }
        return ControlRegistry.shared.allItems
            .filter { item in
                tokens.allSatisfy { token in
                    contains(item.localizedTitle, token)
                        || item.tags.contains { contains($0, token) }
                }
            }
            .sorted { (a: ControlItem, b: ControlItem) -> Bool in
                let aPrefix = hasPrefix(a.localizedTitle, query)
                let bPrefix = hasPrefix(b.localizedTitle, query)
                if aPrefix != bPrefix { return aPrefix }
                switch a.localizedTitle.compare(
                    b.localizedTitle, options: [.caseInsensitive, .diacriticInsensitive])
                {
                case .orderedAscending: return true
                case .orderedDescending: return false
                case .orderedSame: return a.id < b.id
                }
            }
    }

    /// 搜索结果页的结果：标题、副标题或标签命中，按分组归并，只留有命中的分组。
    static func results(for query: String) -> [(group: ControlGroup, items: [ControlItem])] {
        let tokens = tokens(in: query)
        guard !tokens.isEmpty else { return [] }
        return ControlGroup.allCases.compactMap { group in
            let items = ControlRegistry.shared.items(in: group).filter { item in
                tokens.allSatisfy { token in
                    contains(item.localizedTitle, token) || contains(item.localizedSubtitle, token)
                        || item.tags.contains { contains($0, token) }
                }
            }
            return items.isEmpty ? nil : (group, items)
        }
    }

    private static func tokens(in query: String) -> [String] {
        query.split(separator: " ").map(String.init)
    }

    private static func contains(_ text: String, _ token: String) -> Bool {
        text.range(of: token, options: .caseInsensitive) != nil
    }

    private static func hasPrefix(_ text: String, _ prefix: String) -> Bool {
        text.range(of: prefix, options: .caseInsensitive)?.lowerBound == text.startIndex
    }
}

extension ControlItem {
    /// 搜索框的建议和结果页的磁贴共用这一条。
    var searchResult: SearchResult {
        SearchResult(
            title: localizedTitle, url: url, subtitle: localizedSubtitle,
            imageURL: App.context.resourceBundle.path(forResource: image, ofType: "png").map {
                URL(fileURLWithPath: $0)
            })
    }
}
