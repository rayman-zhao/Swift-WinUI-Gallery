import ControlsModule
import CppWinRT
import RsUI
import WinUI

/// BreadcrumbBar 的示例，对应上游 Samples/BreadcrumbBar/BreadcrumbBarPage.xaml。
enum BreadcrumbBarSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            control(),
            customTemplate(),
        ]
    }

    private static func control() -> ControlExample {
        ControlExample(
            header: tr("A BreadcrumbBar control"),
            xaml: """
                <BreadcrumbBar Name="BreadcrumbBar1"/>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! BreadcrumbBar
                root.itemsSource = single_threaded_vector_inspectable([
                    "Home", "Documents", "Design", "Northwind", "Images", "Folder1", "Folder2", "Folder3",
                ])
                """,
            wire: { root in
                let root = root as! BreadcrumbBar
                root.itemsSource = single_threaded_vector_inspectable([
                    "Home", "Documents", "Design", "Northwind", "Images", "Folder1", "Folder2", "Folder3",
                ])
            })
    }

    /// FIXME: 上游的条目是 ObservableCollection<Folder>，模板里的 TextBlock 绑定 Folder.Name；带属性路径的绑定在当前投影下
    /// 不能用（XamlReader 也没有 x:Bind），这里条目就是文件夹名，模板显示条目本身。
    private static func customTemplate() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: optionsXAML)
        return ControlExample(
            header: tr("BreadCrumbBar Control with Custom DataTemplate"),
            xaml: """
                <BreadcrumbBar Name="BreadcrumbBar2">
                    <BreadcrumbBar.ItemTemplate>
                        <DataTemplate>
                            <BreadcrumbBarItem>
                                <BreadcrumbBarItem.ContentTemplate>
                                    <DataTemplate>
                                        <TextBlock Text="{Binding}"/>
                                    </DataTemplate>
                                </BreadcrumbBarItem.ContentTemplate>
                            </BreadcrumbBarItem>
                        </DataTemplate>
                    </BreadcrumbBar.ItemTemplate>
                </BreadcrumbBar>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! BreadcrumbBar
                let resetSample = Button()
                resetSample.content = "Reset sample"

                let defaultFolders = ["Home", "Folder1", "Folder2", "Folder3"]
                let folders = single_threaded_observable_vector(defaultFolders)!
                root.itemsSource = folders

                // Clicking an item removes everything after it; Reset sample puts the removed items back
                root.itemClicked.addHandler { _, args in
                    let count = Int((try? folders.get_Size()) ?? 0)
                    for index in stride(from: count - 1, to: Int(args!.index), by: -1) {
                        try? folders.RemoveAt(UInt32(index))
                    }
                }
                resetSample.click.addHandler { _, _ in
                    try? folders.Clear()
                    for folder in defaultFolders { try? folders.Append(folder) }
                }
                """,
            options: options,
            wire: { root in
                let root = root as! BreadcrumbBar
                let resetSample: Button = options.requireElement("ResetSample")
                let defaultFolders = ["Home", "Folder1", "Folder2", "Folder3"]
                let folders = single_threaded_observable_vector(defaultFolders)!
                root.itemsSource = folders
                root.itemClicked.addHandler { _, args in
                    let count = Int((try? folders.get_Size()) ?? 0)
                    for index in stride(from: count - 1, to: Int(args?.index ?? 0), by: -1) {
                        try? folders.RemoveAt(UInt32(index))
                    }
                }
                resetSample.click.addHandler { _, _ in
                    try? folders.Clear()
                    for folder in defaultFolders { try? folders.Append(folder) }
                }
            })
    }

    // 选项栏不进源码显示，经 requireXaml 加载。
    private static let optionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
            <Button Name="ResetSample" Content="Reset sample"/>
        </StackPanel>
        """
}
