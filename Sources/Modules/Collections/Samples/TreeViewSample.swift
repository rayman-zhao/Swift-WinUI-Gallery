import ControlsModule
import CppWinRT
import RsUI
import WinUI
import WindowsFoundation

/// TreeView 的示例，对应上游 Samples/TreeView/TreeViewPage.xaml。
/// TreeViewNode 的内容只能是字符串（放别的对象或 UIElement 会显示成类型名），所以上游靠绑定完成的两个示例这里用代码建节点。
enum TreeViewSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            dragDrop(),
            multiSelection(),
            itemSource(),
            templateSelector(),
        ]
    }

    private static func dragDrop() -> ControlExample {
        ControlExample(
            header: tr("A simple TreeView with drag and drop support"),
            xaml: treeXAML("SampleTreeView", ""),
            swift: nodeSnippet("SampleTreeView"),
            wire: { root in
                let treeView = try root.findName("SampleTreeView") as! TreeView
                addDocumentNodes(to: treeView)
            })
    }

    private static func multiSelection() -> ControlExample {
        ControlExample(
            header: tr("A TreeView with Multi-selection enabled"),
            xaml: treeXAML("SampleTreeView2", "\n                SelectionMode=\"Multiple\""),
            swift: nodeSnippet("SampleTreeView2"),
            wire: { root in
                let treeView = try root.findName("SampleTreeView2") as! TreeView
                addDocumentNodes(to: treeView)
            })
    }

    /// FIXME: 上游把 ExplorerItem 集合绑到 ItemsSource，子级由模板里 TreeViewItem 的 ItemsSource 带出。
    private static func itemSource() -> ControlExample {
        ControlExample(
            header: tr("A TreeView with DataBinding Using ItemSource"),
            xaml: treeXAML("TreeView1", ""),
            swift: """
                let root = try XamlReader.load(xaml) as! Grid
                let treeView = try root.findName("TreeView1") as! TreeView

                // Sample data: Models/SampleData.swift. A node is created for each item and its children
                for item in ExplorerItem.getData() {
                    try treeView.rootNodes.append(nodes(of: item))
                }
                """,
            wire: { root in
                let treeView = try root.findName("TreeView1") as! TreeView
                for item in ExplorerItem.getData() {
                    try treeView.rootNodes.append(nodes(of: item))
                }
            })
    }

    /// FIXME: 上游把 ExplorerItem 集合绑到 ItemsSource，选择器把项转成 ExplorerItem 看 Type。
    private static func templateSelector() -> ControlExample {
        ControlExample(
            header: tr("A TreeView with ItemTemplateSelector"),
            xaml: """
                <StackPanel
                    xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
                    <StackPanel.Resources>
                        <DataTemplate x:Key="FolderTemplate">
                            <StackPanel Orientation="Horizontal">
                                <FontIcon Glyph="&#xE8B7;"/>
                                <TextBlock Margin="0,0,10,0"/>
                                <TextBlock Text="{Binding}"/>
                            </StackPanel>
                        </DataTemplate>
                        <DataTemplate x:Key="FileTemplate">
                            <StackPanel Orientation="Horizontal">
                                <FontIcon Glyph="&#xE8A5;"/>
                                <TextBlock Margin="0,0,10,0"/>
                                <TextBlock Text="{Binding}"/>
                            </StackPanel>
                        </DataTemplate>
                    </StackPanel.Resources>
                    <Grid
                        Height="200"
                        BorderBrush="{ThemeResource TextControlBorderBrush}"
                        BorderThickness="1">
                        <TreeView
                            Name="FileTree"
                            MinWidth="345"
                            MaxHeight="400"
                            Margin="0,12,0,0"
                            HorizontalAlignment="Center"
                            VerticalAlignment="Top"/>
                    </Grid>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let treeView = try root.findName("FileTree") as! TreeView
                let data = ExplorerItem.getData()

                // Same data as the ItemsSource example, as nodes named after the items
                for item in data {
                    try treeView.rootNodes.append(nodes(of: item))
                }
                let selector = ExplorerItemTemplateSelector()
                selector.folderTemplate = try root.resources.lookup("FolderTemplate") as? DataTemplate
                selector.fileTemplate = try root.resources.lookup("FileTemplate") as? DataTemplate
                treeView.itemTemplateSelector = selector
                """,
            wire: { root in
                let treeView = try root.findName("FileTree") as! TreeView
                let data = ExplorerItem.getData()
                for item in data {
                    try treeView.rootNodes.append(nodes(of: item))
                }
                let selector = ExplorerItemTemplateSelector()
                selector.folderTemplate = try root.resources.lookup("FolderTemplate") as? DataTemplate
                selector.fileTemplate = try root.resources.lookup("FileTemplate") as? DataTemplate
                treeView.itemTemplateSelector = selector
            })
    }

    /// 上游示例的边框容器；extra 追加在 TreeView 的属性里。
    private static func treeXAML(_ name: String, _ extra: String) -> String {
        """
        <Grid
            xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
            xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
            Height="280"
            BorderBrush="{ThemeResource TextControlBorderBrush}"
            BorderThickness="1">
            <TreeView
                Name="\(name)"
                MinWidth="345"
                MaxHeight="400"
                Margin="0,12,0,0"
                HorizontalAlignment="Center"
                VerticalAlignment="Top"
                AllowDrop="True"
                CanDragItems="True"\(extra)/>
        </Grid>
        """
    }

    private static func nodeSnippet(_ name: String) -> String {
        """
        let root = try XamlReader.load(xaml) as! Grid
        let treeView = try root.findName("\\(name)") as! TreeView

        let remodel = node("Home Remodel", [node("Contractor Contact Info"), node("Paint Color Scheme")])
        try treeView.rootNodes.append(node("Work Documents", [node("XYZ Functional Spec"), node("Feature Schedule")]))
        try treeView.rootNodes.append(node("Personal Documents", [remodel]))
        """
    }

    /// 上游 InitializeSampleTreeView 的节点树。
    private static func addDocumentNodes(to treeView: TreeView) {
        let remodel = node("Home Remodel", [node("Contractor Contact Info"), node("Paint Color Scheme")])
        try treeView.rootNodes.append(node("Work Documents", [node("XYZ Functional Spec"), node("Feature Schedule")]))
        try treeView.rootNodes.append(node("Personal Documents", [remodel]))
    }

    /// 内容为 text 的节点，有子节点时展开。
    private static func node(_ text: String, _ children: [TreeViewNode] = []) -> TreeViewNode {
        let node = TreeViewNode()
        node.content = text
        node.isExpanded = !children.isEmpty
        for child in children { try node.children.append(child) }
        return node
    }

    /// ExplorerItem 及其子项各成一个节点，节点内容是名字。
    private static func nodes(of item: ExplorerItem) -> TreeViewNode {
        node(item.name, item.children.map(nodes(of:)))
    }

}

/// 上游的 ExplorerItemTemplateSelector：文件夹用 FolderTemplate，其余用 FileTemplate。
final class ExplorerItemTemplateSelector: DataTemplateSelector, @unchecked Sendable {
    nonisolated override init() { super.init() }

    var folderTemplate: DataTemplate?
    var fileTemplate: DataTemplate?

    override func selectTemplateCore(_ item: Any!) throws -> DataTemplate! {
        // The selector receives the node: a folder is a node with children
        guard let node = item as? TreeViewNode else { return fileTemplate }
        return node.children.count > 0 ? folderTemplate : fileTemplate
    }
}
