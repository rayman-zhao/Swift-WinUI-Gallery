import ControlsModule
import RsUI
import WinUI

/// SemanticZoom 的示例，对应上游 Samples/SemanticZoom/SemanticZoomPage.xaml。数据同上游：全部控件按分组，
/// 放大视图是带组头的 GridView，缩小视图是分组标题的 ListView。上游的三个 DataTemplate 都用 x:Bind，这里容器就绪时在代码里填文字。
enum SemanticZoomSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [simple()]
    }

    private static func simple() -> ControlExample {
        ControlExample(
            header: tr("A simple SemanticZoom"),
            xaml: """
                <SemanticZoom xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml" Height="500">
                    <SemanticZoom.Resources>
                        <DataTemplate x:Key="ZoomedInTemplate">
                            <StackPanel MinWidth="200" Margin="12,6,12,6">
                                <TextBlock Name="Title" Style="{StaticResource BaseTextBlockStyle}"/>
                                <TextBlock
                                    Name="Subtitle"
                                    Width="300"
                                    HorizontalAlignment="Left"
                                    Style="{StaticResource BodyTextBlockStyle}"
                                    TextWrapping="Wrap"/>
                            </StackPanel>
                        </DataTemplate>
                        <DataTemplate x:Key="ZoomedInGroupHeaderTemplate">
                            <TextBlock
                                Name="GroupTitle"
                                Foreground="{ThemeResource ApplicationForegroundThemeBrush}"
                                Style="{StaticResource SubtitleTextBlockStyle}"/>
                        </DataTemplate>
                        <DataTemplate x:Key="ZoomedOutTemplate">
                            <TextBlock Name="GroupTitle" Style="{StaticResource SubtitleTextBlockStyle}" TextWrapping="Wrap"/>
                        </DataTemplate>
                        <CollectionViewSource x:Key="GroupsCVS" IsSourceGrouped="True"/>
                    </SemanticZoom.Resources>
                    <SemanticZoom.ZoomedInView>
                        <GridView
                            Name="ZoomedIn"
                            ItemTemplate="{StaticResource ZoomedInTemplate}"
                            ScrollViewer.IsHorizontalScrollChainingEnabled="False"
                            SelectionMode="None">
                            <GridView.GroupStyle>
                                <GroupStyle HeaderTemplate="{StaticResource ZoomedInGroupHeaderTemplate}"/>
                            </GridView.GroupStyle>
                        </GridView>
                    </SemanticZoom.ZoomedInView>
                    <SemanticZoom.ZoomedOutView>
                        <ListView Name="ZoomedOut" ItemTemplate="{StaticResource ZoomedOutTemplate}" SelectionMode="None"/>
                    </SemanticZoom.ZoomedOutView>
                </SemanticZoom>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! SemanticZoom
                let zoomedIn = try root.findName("ZoomedIn") as! GridView
                let zoomedOut = try root.findName("ZoomedOut") as! ListView
                let groups: CollectionViewSource = root.resources.lookup("GroupsCVS") as! CollectionViewSource

                // Every control of the gallery, by its group
                groups.source = items(ControlGroup.allCases.map(ControlInfoGroup.init))
                zoomedIn.itemsSource = groups.view
                zoomedOut.itemsSource = groups.view.collectionGroups

                zoomedIn.prepareContainers { item, root in
                    guard let item = item as? ControlItem else { return }
                    root.textBlock("Title").text = item.localizedTitle
                    root.textBlock("Subtitle").text = item.localizedSubtitle
                }

                // Group headers don't raise ContainerContentChanging. A new container is filled when it is loaded; a
                // recycled one keeps its template and is not loaded again, so it is filled here, for the group it is reused.
                zoomedIn.choosingGroupHeaderContainer.addHandler { _, args in
                    let header = args?.groupHeaderContainer ?? GridViewHeaderItem()
                    args?.groupHeaderContainer = header
                    if let title = (args?.group as? ControlInfoGroup)?.title {
                        (header.contentTemplateRoot as? FrameworkElement)?.textBlock("GroupTitle").text = title
                    }
                    header.whenFirstPrepared {
                        header.loaded.addHandler { sender, _ in
                            guard let header = sender as? ListViewBaseHeaderItem,
                                let group = header.content as? ControlInfoGroup,
                                let root = header.contentTemplateRoot as? FrameworkElement
                            else { return }
                            root.textBlock("GroupTitle").text = group.title
                        }
                    }
                }

                // The zoomed-out list shows the collection's groups, in the order of the source
                zoomedOut.containerContentChanging.addHandler { _, args in
                    guard let args, !args.inRecycleQueue,
                        let root = args.itemContainer?.contentTemplateRoot as? FrameworkElement
                    else { return }
                    root.textBlock("GroupTitle").text = ControlGroup.allCases[Int(args.itemIndex)].localizedTitle
                }

                // Bring the SemanticZoom into view when one of the views gets the keyboard focus
                zoomedIn.gotFocus.addHandler { sender, _ in bringIntoView(sender) }
                zoomedOut.gotFocus.addHandler { sender, _ in bringIntoView(sender) }
                """,
            wire: { root in
                let zoomedIn: GridView = try root.findName("ZoomedIn") as! GridView
                let zoomedOut: ListView = try root.findName("ZoomedOut") as! ListView
                let groups: CollectionViewSource = root.resources.lookup("GroupsCVS") as! CollectionViewSource

                groups.source = items(ControlGroup.allCases.map(ControlInfoGroup.init))
                zoomedIn.itemsSource = groups.view
                zoomedOut.itemsSource = groups.view.collectionGroups

                zoomedIn.prepareContainers { item, root in
                    guard let item = item as? ControlItem else { return }
                    root.textBlock("Title").text = item.localizedTitle
                    root.textBlock("Subtitle").text = item.localizedSubtitle
                }

                // 组头不触发 ContainerContentChanging。新容器在 Loaded 时填；回收复用的容器保留着模板、不会再次 Loaded，
                // 所以在这里按它即将显示的分组直接改文字。
                zoomedIn.choosingGroupHeaderContainer.addHandler { _, args in
                    let header = args?.groupHeaderContainer ?? GridViewHeaderItem()
                    args?.groupHeaderContainer = header
                    if let title = (args?.group as? ControlInfoGroup)?.title {
                        (header.contentTemplateRoot as? FrameworkElement)?.textBlock("GroupTitle").text = title
                    }
                    header.whenFirstPrepared {
                        header.loaded.addHandler { sender, _ in
                            guard let header = sender as? ListViewBaseHeaderItem,
                                let group = header.content as? ControlInfoGroup,
                                let root = header.contentTemplateRoot as? FrameworkElement
                            else { return }
                            root.textBlock("GroupTitle").text = group.title
                        }
                    }
                }

                zoomedOut.containerContentChanging.addHandler { _, args in
                    guard let args, !args.inRecycleQueue,
                        let root = args.itemContainer?.contentTemplateRoot as? FrameworkElement
                    else { return }
                    root.textBlock("GroupTitle").text = ControlGroup.allCases[Int(args.itemIndex)].localizedTitle
                }

                // 处理器挂在视图自己的事件上：SemanticZoom 是它们的祖先，捕获即成环，从 sender 向上找。
                zoomedIn.gotFocus.addHandler { sender, _ in bringIntoView(sender) }
                zoomedOut.gotFocus.addHandler { sender, _ in bringIntoView(sender) }
            })
    }

    /// 上游的 List_GotFocus：任一视图获得键盘焦点时让 SemanticZoom 进入可视区域。
    private static func bringIntoView(_ sender: Any?) {
        guard let source = sender as? DependencyObject else { return }
        try? ancestor(SemanticZoom.self, of: source)?.startBringIntoView()
    }
}

/// 上游的 ControlInfoDataGroup：一个分组和它的条目。CollectionViewSource 没有 ItemsPath 时把每个组当作可枚举对象
/// 取组内条目，所以组实现 IBindableIterable。
@MainActor
final class ControlInfoGroup: IBindableIterable {
    init(_ group: ControlGroup) {
        title = group.localizedTitle
        items = ControlRegistry.shared.items(in: group)
    }

    let title: String
    let items: [ControlItem]

    func first() throws -> AnyIBindableIterator! {
        BindableArrayIterator(items)
    }
}
