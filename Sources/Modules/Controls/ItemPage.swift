import Foundation
import RsUI
import WinUI

/// 单个条目的页面：描述加示例，示例视图由条目登记的构造闭包给出。
final class ItemPage: RsUI.Page {
    var view: UIElement?
    let item: ControlItem

    init(item: ControlItem) {
        self.item = item
    }

    var url: URL { item.url }
    var title: String { item.localizedTitle }
    var header: Any? { item.localizedTitle }

    var content: UIElement? {
        let scroll: ScrollView = App.context.requireXaml(withString: xaml)
        let description: TextBlock = scroll.requireElement("Description")
        description.text = item.localizedDescription
        description.visibility = description.text.isEmpty ? .collapsed : .visible
        let root: StackPanel = scroll.requireElement("Root")
        root.children.append(item.sample())
        return scroll
    }
}

private let xaml = """
<ScrollView xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
            VerticalScrollBarVisibility="Auto" VerticalScrollMode="Auto">
    <StackPanel Name="Root" Padding="32,0,32,36" Spacing="24">
        <TextBlock Name="Description" MaxWidth="1064" HorizontalAlignment="Left" TextWrapping="Wrap"/>
    </StackPanel>
</ScrollView>
"""
