import RsUI
import WinUI

/// 单个条目的页面：页头、描述加一组示例，示例由条目登记的构造闭包给出。
final class ItemPage: GalleryPage {
    let item: ControlItem

    /// 各示例的演示区（makeControlExample 的 ExampleContainer），示例主题只作用于它，源码区跟随应用主题（同上游）。
    private var exampleContainers: [Grid] = []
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

    override var content: UIElement? {
        let scroll: ScrollViewer = App.context.requireXaml(withString: xaml)
        let description: TextBlock = scroll.requireElement("Description")
        description.text = item.localizedDescription
        description.visibility = description.text.isEmpty ? .collapsed : .visible

        // 框架在构建视图前投递 WindowContext；示例靠它导航、弹对话框。
        guard let context else { return scroll }
        let root: Grid = scroll.requireElement("Root")
        let stacked: StackPanel = scroll.requireElement("Examples")
        exampleContainers = []
        for example in item.examples(context) {
            let view = makeControlExample(example)
            if example.fillsPage {
                // 独占页面的示例直接放进第二行（同上游把它作为页面根元素），星号行把剩余高度都给它。
                stacked.visibility = .collapsed
                try? Grid.setRow(view, 1)
                root.children.append(view)
            } else {
                stacked.children.append(view)
            }
            if example.selfScrolling {
                scroll.verticalScrollBarVisibility = .disabled
            }
            exampleContainers.append(view.requireElement("ExampleContainer"))
        }
        if sampleTheme != nil {
            applySampleTheme()
        }
        return scroll
    }

    private func toggleSampleTheme() {
        let isDark =
            sampleTheme == .dark
            || (sampleTheme == nil && exampleContainers.first?.actualTheme == .dark)
        sampleTheme = isDark ? .light : .dark
        applySampleTheme()
    }

    private func applySampleTheme() {
        guard let sampleTheme else { return }
        for container in exampleContainers {
            container.requestedTheme = sampleTheme
        }
    }
}

// 示例之间以及与描述之间的 16 px 间距由示例自己带（同上游 ControlExample 的 Margin）。
// 第二行是星号行（同上游把页面放进 Frame 的 contentRoot）：页面可滚时这一行按示例的内容高度排、内容长过视口时滚动，
// 示例自己滚动的页面（selfScrolling）里才是页头以下的剩余高度。
// 页面滚动用 ScrollViewer 而不是 ScrollView（同上游）：ScrollView 在合成层直接接管滚轮，内层不吃的滚轮链给外层去滚页面，
// 绕过了 FlipView 这类靠 PointerWheelChanged 类处理器翻页的控件；ScrollViewer 走路由事件，按冒泡顺序和它们配合。
private let xaml = """
    <ScrollViewer xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                  VerticalScrollBarVisibility="Auto" VerticalScrollMode="Auto">
        <Grid Name="Root" Padding="32,0,32,36" RowDefinitions="Auto,*">
            <TextBlock Name="Description" MaxWidth="1064" HorizontalAlignment="Left" Margin="0,4,24,0" TextWrapping="Wrap"/>
            <StackPanel Name="Examples" Grid.Row="1"/>
        </Grid>
    </ScrollViewer>
    """
