import Foundation
import RsUI
import WinUI
import WindowsFoundation

let controlsHost = "controls"
let controlsURL = URL(string: "rs://\(controlsHost)")!

func tr(_ keyAndValue: String) -> String {
    App.context.tr(keyAndValue, table: "ControlsModule")
}

/// 导航与条目路由的唯一来源：除 Home 外的导航项都在这里生成，各内容模块不提供导航。
public final class ControlsModule: @MainActor Module {
    public let id = controlsHost

    public init() {}

    public func navigationViewMenuItems(in context: WindowContext) -> [NavigationViewItemBase] {
        // RsUI 不保存导航样式，每个窗口构建导航菜单时套用一次。
        context.navigationStyle = NavigationSettings.current

        var items: [NavigationViewItemBase] = groupItems(showsInAll: false)

        let header = NavigationViewItemHeader()
        header.content = tr("Controls")
        items.append(header)
        items.append(NavigationViewItem.build(iconGlyph: "\u{E8A9}", label: tr("All"), url: controlsURL.absoluteString))

        items += groupItems(showsInAll: true)
        return items
    }

    public func settingsGroup(in context: WindowContext) -> SettingsGroup? {
        makeBehaviorSettings(context: context)
    }

    public func aboutItems(in _: WindowContext) -> [SettingsCard] {
        makeAboutItems()
    }

    // 结果页由 RsUI 持有，这里只给数据：分组就是控件分组，磁贴字段取自条目。

    public func searchSuggestions(for query: String, in context: WindowContext) -> [SearchResult] {
        ControlSearch.suggestions(for: query).map(\.searchResult)
    }

    public func searchResults(for query: String, in context: WindowContext) async -> [SearchResultGroup] {
        ControlSearch.results(for: query).map { group, items in
            SearchResultGroup(title: group.localizedTitle, results: items.map(\.searchResult))
        }
    }

    public func searchEmptyView(for query: String, in context: WindowContext) -> SearchEmptyView? {
        // 只有一个模块给出说明时，RsUI 结果页直接显示它、不显示标签栏，和上游的无结果页一致。
        SearchEmptyView(
            title: tr("Controls"), content: makeSearchEmptyView(query: query, context: context))
    }

    public func navigationDidRequest(for url: URL, in context: WindowContext) -> RsUI.Page? {
        guard url.host == controlsHost else { return nil }

        let path = url.path.split(separator: "/").map(String.init)
        switch path.first {
        case nil:
            return AllControlsPage()
        case "section" where path.count == 2:
            return ControlGroup(rawValue: path[1]).map { SectionPage(group: $0) }
        case "item" where path.count == 2:
            // 对应上游在 MainWindow.Navigate 里记最近访问：只有向前导航会创建条目页，后退、前进和外观重建都不会。
            // FIXME: 上游每次启动都停在 Home；RsUI 启动时恢复上次停留的条目页，这里会把它再记一次。
            return ControlRegistry.shared.item(withID: path[1]).map { item in
                RecentlyVisited.record(item.id)
                return ItemPage(item: item)
            }
        default:
            return nil
        }
    }

    private func groupItems(showsInAll: Bool) -> [NavigationViewItem] {
        ControlGroup.allCases.filter { $0.showsInAll == showsInAll }.compactMap { group in
            let items = ControlRegistry.shared.items(in: group)
            guard !items.isEmpty else { return nil }

            let item = NavigationViewItem.build(
                iconGlyph: group.icon, label: group.localizedTitle, url: group.sectionURL.absoluteString)
            if let xaml = group.iconXAML {
                item.icon = App.context.requireXaml(withString: xaml)
            }
            for control in items {
                let child = NavigationViewItem()
                child.content = control.localizedTitle
                child.tag = try? HString(control.url.absoluteString)
                item.menuItems.append(child)
            }
            return item
        }
    }
}
