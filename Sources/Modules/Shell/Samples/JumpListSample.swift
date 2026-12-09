import ControlsModule
import RsUI
import UWP
import WinUI
import WindowsFoundation

/// JumpList 的示例，对应上游 Samples/JumpList/JumpListPage.xaml。JumpList 要求包标识：上游的处理器都先判断 IsAppPackaged，
/// 未打包时什么也不做；页面顶部的提示 InfoBar 和说明段落上游总是显示，这里作为第一个示例块，没有标题。
/// TODO: 上游启动时用最近访问和收藏重建 JumpList（其 JumpListHelper，见 RecentlyVisited），所以说明里说重启会恢复；这里没有。
/// 条目的图标上游用 ms-appx:///Assets/Tiles/AppList.targetsize-48.png，寻不到 SwiftPM 的资源包，这里用应用图标
/// （同启动时登记的 New Window 项）。
/// 自定义分组的条目能否留下取决于系统的隐私设置（“显示最近打开的项目”）：关闭时平台在保存时静默丢弃它们，任务不受影响，
/// SaveAsync 也不报错。
enum JumpListSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            ControlExample(header: "", xaml: introXAML, stretches: true),
            tasks(),
            customGroup(),
        ]
    }

    private static func tasks() -> ControlExample {
        ControlExample(
            header: tr("Adding tasks to the jump list"),
            xaml: """
                <StackPanel Spacing="8">
                    <TextBlock TextWrapping="Wrap"
                               Text="Tasks are items with an empty GroupName. They appear in the built-in 'Tasks' section at the bottom of the jump list. Use tasks for common app-wide actions that are always relevant, such as composing a new message or opening settings. Each task launches the app with a specific argument string that your app can handle on startup."/>
                    <StackPanel Orientation="Horizontal" Spacing="8">
                        <Button
                            Name="AddTasks"
                            Content="Add sample tasks"
                            Style="{StaticResource AccentButtonStyle}"/>
                        <Button
                            Name="ClearItems"
                            Content="Clear all items"/>
                    </StackPanel>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let addTasks = try root.findName("AddTasks") as! Button
                let clearItems = try root.findName("ClearItems") as! Button

                // JumpList requires package identity; unpackaged, the buttons do nothing
                addTasks.click.addHandler { _, _ in
                    guard isPackaged else { return }
                    Task {
                        guard let jumpList = try? await JumpList.loadCurrentAsync().get(),
                              let items = jumpList.items
                        else { return }

                        for (arguments, name, description) in [
                            ("/compose", "New Message", "Compose a new message"),
                            ("/search", "Search", "Search for items"),
                        ] {
                            guard let task = try? JumpListItem.createWithArguments(arguments, name) else { continue }
                            task.description = description
                            task.logo = App.context.iconAppxUri
                            items.append(task)
                        }

                        try? await jumpList.saveAsync().get()
                    }
                }
                clearItems.click.addHandler { _, _ in
                    guard isPackaged else { return }
                    Task {
                        guard let jumpList = try? await JumpList.loadCurrentAsync().get() else { return }
                        jumpList.items.clear()
                        try? await jumpList.saveAsync().get()
                    }
                }
                """,
            wire: { root in
                let addTasks = try root.findName("AddTasks") as! Button
                let clearItems = try root.findName("ClearItems") as! Button

                addTasks.click.addHandler { _, _ in
                    guard isPackaged else { return }
                    Task {
                        guard let jumpList = try? await JumpList.loadCurrentAsync().get(),
                            let items = jumpList.items
                        else { return }

                        for (arguments, name, description) in [
                            ("/compose", "New Message", "Compose a new message"),
                            ("/search", "Search", "Search for items"),
                        ] {
                            guard let task = try? JumpListItem.createWithArguments(arguments, name) else { continue }
                            task.description = description
                            task.logo = App.context.iconAppxUri
                            items.append(task)
                        }

                        try? await jumpList.saveAsync().get()
                    }
                }
                clearItems.click.addHandler { _, _ in
                    guard isPackaged else { return }
                    Task {
                        guard let jumpList = try? await JumpList.loadCurrentAsync().get() else { return }
                        jumpList.items.clear()
                        try? await jumpList.saveAsync().get()
                    }
                }
            })
    }

    private static func customGroup() -> ControlExample {
        ControlExample(
            header: tr("Adding items to a custom group"),
            xaml: """
                <StackPanel Spacing="8">
                    <TextBlock TextWrapping="Wrap"
                               Text="Custom groups let you organize jump list items into named sections. Set the GroupName property to a non-empty string and all items sharing the same GroupName will appear together under that heading. This is useful for grouping related items like recent projects, pinned documents, or user-defined categories."/>
                    <Button
                        Name="AddCustomGroup"
                        Content="Add custom group items"/>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let addCustomGroup = try root.findName("AddCustomGroup") as! Button

                // JumpList requires package identity; unpackaged, the button does nothing
                addCustomGroup.click.addHandler { _, _ in
                    guard isPackaged else { return }
                    Task {
                        guard let jumpList = try? await JumpList.loadCurrentAsync().get(),
                              let items = jumpList.items
                        else { return }

                        for (arguments, name, description) in [
                            ("/project-alpha", "Project Alpha", "Open Project Alpha"),
                            ("/project-beta", "Project Beta", "Open Project Beta"),
                        ] {
                            guard let item = try? JumpListItem.createWithArguments(arguments, name) else { continue }
                            item.groupName = "Projects"
                            item.description = description
                            item.logo = App.context.iconAppxUri
                            items.append(item)
                        }

                        try? await jumpList.saveAsync().get()
                    }
                }
                """,
            wire: { root in
                let addCustomGroup = try root.findName("AddCustomGroup") as! Button

                addCustomGroup.click.addHandler { _, _ in
                    guard isPackaged else { return }
                    Task {
                        guard let jumpList = try? await JumpList.loadCurrentAsync().get(),
                            let items = jumpList.items
                        else { return }

                        for (arguments, name, description) in [
                            ("/project-alpha", "Project Alpha", "Open Project Alpha"),
                            ("/project-beta", "Project Beta", "Open Project Beta"),
                        ] {
                            guard let item = try? JumpListItem.createWithArguments(arguments, name) else { continue }
                            item.groupName = "Projects"
                            item.description = description
                            item.logo = App.context.iconAppxUri
                            items.append(item)
                        }

                        try? await jumpList.saveAsync().get()
                    }
                }
            })
    }

    // 提示与说明上游写死为英文，同上游保持英文。
    private static let introXAML = """
        <StackPanel Spacing="12">
            <InfoBar IsOpen="True" IsClosable="False" Severity="Warning"
                     Title="JumpList is not available in unpackaged mode."
                     Message="This API requires the app to be running in packaged mode (MSIX)."/>
            <TextBlock TextWrapping="Wrap" Style="{StaticResource BodyTextBlockStyle}"
                       Text="WinUI Gallery populates its jump list with your recently visited and favorited items. Restarting the app will restore these entries after any changes made on this page."/>
        </StackPanel>
        """
}
