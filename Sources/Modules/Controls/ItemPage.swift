import RsUI
import WinUI

/// 单个条目的页面：页头、描述加示例，示例视图由条目登记的构造闭包给出。
final class ItemPage: GalleryPage, RsUI.Page {
    let item: ControlItem

    private var sampleHost: Border?
    /// 示例区被手动切换过的主题；nil 表示跟随应用。
    private var sampleTheme: ElementTheme?
    /// 视觉树不持有页头对象（它不是 WinUI 子类），页面自己持有，按钮的回调才找得到它。
    private var pageHeader: PageHeader?

    init(item: ControlItem) {
        self.item = item
        super.init(url: item.url, title: { item.localizedTitle })
    }

    override var header: Any? {
        let pageHeader = PageHeader(item: item)
        pageHeader.onToggleTheme = { [weak self] in self?.toggleSampleTheme() }
        self.pageHeader = pageHeader
        return pageHeader.root
    }

    var content: UIElement? {
        let scroll: ScrollView = App.context.requireXaml(withString: xaml)
        let description: TextBlock = scroll.requireElement("Description")
        description.text = item.localizedDescription
        description.visibility = description.text.isEmpty ? .collapsed : .visible

        let host: Border = scroll.requireElement("SampleHost")
        host.child = item.sample()
        if let sampleTheme {
            host.requestedTheme = sampleTheme
        }
        sampleHost = host
        return scroll
    }

    private func toggleSampleTheme() {
        let isDark = sampleTheme == .dark || (sampleTheme == nil && sampleHost?.actualTheme == .dark)
        sampleTheme = isDark ? .light : .dark
        if let sampleTheme {
            sampleHost?.requestedTheme = sampleTheme
        }
    }
}

// 示例区的底色随自身主题变化（同上游 ControlExample 的显示区），页头的主题切换才看得出效果。
private let xaml = """
<ScrollView xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
            VerticalScrollBarVisibility="Auto" VerticalScrollMode="Auto">
    <StackPanel Name="Root" Padding="32,0,32,36" Spacing="24">
        <TextBlock Name="Description" MaxWidth="1064" HorizontalAlignment="Left" TextWrapping="Wrap"/>
        <Border Name="SampleHost" Padding="12" CornerRadius="8"
                Background="{ThemeResource SolidBackgroundFillColorBaseBrush}"
                BorderBrush="{ThemeResource CardStrokeColorDefaultBrush}" BorderThickness="1"/>
    </StackPanel>
</ScrollView>
"""
