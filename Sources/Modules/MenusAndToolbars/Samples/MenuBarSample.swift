import ControlsModule
import RsUI
import WinUI

/// MenuBar 的示例，对应上游 Samples/MenuBar/MenuBarPage.xaml。上游给每个 x:Name 的条目各接一个 Click 处理器，
/// 这里遍历菜单树统一接。
enum MenuBarSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            simple(),
            keyboardAccelerators(),
            submenus(),
        ]
    }

    private static func simple() -> ControlExample {
        let output = TextBlock()
        return ControlExample(
            header: tr("A simple MenuBar"),
            xaml: """
                <MenuBar>
                    <MenuBarItem Title="File">
                        <MenuFlyoutItem Text="New"/>
                        <MenuFlyoutItem Text="Open"/>
                        <MenuFlyoutItem Text="Save"/>
                        <MenuFlyoutItem Text="Exit"/>
                    </MenuBarItem>
                    <MenuBarItem Title="Edit">
                        <MenuFlyoutItem Text="Undo"/>
                        <MenuFlyoutItem Text="Cut"/>
                        <MenuFlyoutItem Text="Copy"/>
                        <MenuFlyoutItem Text="Paste"/>
                    </MenuBarItem>
                    <MenuBarItem Title="Help">
                        <MenuFlyoutItem Text="About"/>
                    </MenuBarItem>
                </MenuBar>
                """,
            swift: """
                let menuBar = try XamlReader.load(xaml) as! MenuBar
                let output = TextBlock()
                for case let menu as MenuBarItem in menuBar.items {
                    for case let item as MenuFlyoutItem in menu.items {
                        item.click.addHandler { _, _ in output.text = "You clicked: " + item.text }
                    }
                }
                """,
            output: output,
            wire: { root in
                let menuBar = root as! MenuBar
                for case let menu as MenuBarItem in menuBar.items {
                    for case let item as MenuFlyoutItem in menu.items {
                        item.click.addHandler { _, _ in output.text = "You clicked: " + item.text }
                    }
                }
            })
    }

    private static func keyboardAccelerators() -> ControlExample {
        let output = TextBlock()
        return ControlExample(
            header: tr("MenuBar with keyboard accelerators"),
            xaml: """
                <MenuBar>
                    <MenuBarItem Title="File">
                        <MenuFlyoutItem Text="New">
                            <MenuFlyoutItem.KeyboardAccelerators>
                                <KeyboardAccelerator Key="N" Modifiers="Control"/>
                            </MenuFlyoutItem.KeyboardAccelerators>
                        </MenuFlyoutItem>
                        <MenuFlyoutItem Text="Open">
                            <MenuFlyoutItem.KeyboardAccelerators>
                                <KeyboardAccelerator Key="O" Modifiers="Control"/>
                            </MenuFlyoutItem.KeyboardAccelerators>
                        </MenuFlyoutItem>
                        <MenuFlyoutItem Text="Save">
                            <MenuFlyoutItem.KeyboardAccelerators>
                                <KeyboardAccelerator Key="S" Modifiers="Control"/>
                            </MenuFlyoutItem.KeyboardAccelerators>
                        </MenuFlyoutItem>
                        <MenuFlyoutItem Text="Exit">
                            <MenuFlyoutItem.KeyboardAccelerators>
                                <KeyboardAccelerator Key="E" Modifiers="Control"/>
                            </MenuFlyoutItem.KeyboardAccelerators>
                        </MenuFlyoutItem>
                    </MenuBarItem>
                    <MenuBarItem Title="Edit">
                        <MenuFlyoutItem Text="Undo">
                            <MenuFlyoutItem.KeyboardAccelerators>
                                <KeyboardAccelerator Key="Z" Modifiers="Control"/>
                            </MenuFlyoutItem.KeyboardAccelerators>
                        </MenuFlyoutItem>
                        <MenuFlyoutItem Text="Cut">
                            <MenuFlyoutItem.KeyboardAccelerators>
                                <KeyboardAccelerator Key="X" Modifiers="Control"/>
                            </MenuFlyoutItem.KeyboardAccelerators>
                        </MenuFlyoutItem>
                        <MenuFlyoutItem Text="Copy">
                            <MenuFlyoutItem.KeyboardAccelerators>
                                <KeyboardAccelerator Key="C" Modifiers="Control"/>
                            </MenuFlyoutItem.KeyboardAccelerators>
                        </MenuFlyoutItem>
                        <MenuFlyoutItem Text="Paste">
                            <MenuFlyoutItem.KeyboardAccelerators>
                                <KeyboardAccelerator Key="V" Modifiers="Control"/>
                            </MenuFlyoutItem.KeyboardAccelerators>
                        </MenuFlyoutItem>
                    </MenuBarItem>
                    <MenuBarItem Title="Help">
                        <MenuFlyoutItem Text="About">
                            <MenuFlyoutItem.KeyboardAccelerators>
                                <KeyboardAccelerator Key="I" Modifiers="Control"/>
                            </MenuFlyoutItem.KeyboardAccelerators>
                        </MenuFlyoutItem>
                    </MenuBarItem>
                </MenuBar>
                """,
            swift: """
                let menuBar = try XamlReader.load(xaml) as! MenuBar
                let output = TextBlock()
                for case let menu as MenuBarItem in menuBar.items {
                    for case let item as MenuFlyoutItem in menu.items {
                        item.click.addHandler { _, _ in output.text = "You clicked: " + item.text }
                    }
                }
                """,
            output: output,
            wire: { root in
                let menuBar = root as! MenuBar
                for case let menu as MenuBarItem in menuBar.items {
                    for case let item as MenuFlyoutItem in menu.items {
                        item.click.addHandler { _, _ in output.text = "You clicked: " + item.text }
                    }
                }
            })
    }

    private static func submenus() -> ControlExample {
        let output = TextBlock()
        return ControlExample(
            header: tr("MenuBar with submenus, separators, and radio items"),
            xaml: """
                <MenuBar>
                    <MenuBarItem Title="File">
                        <MenuFlyoutSubItem Text="New">
                            <MenuFlyoutItem Text="Plain Text Document"/>
                            <MenuFlyoutItem Text="Rich Text Document"/>
                            <MenuFlyoutItem Text="Other Formats"/>
                        </MenuFlyoutSubItem>
                        <MenuFlyoutItem Text="Open"/>
                        <MenuFlyoutItem Text="Save"/>
                        <MenuFlyoutSeparator/>
                        <MenuFlyoutItem Text="Exit"/>
                    </MenuBarItem>
                    <MenuBarItem Title="Edit">
                        <MenuFlyoutItem Text="Undo"/>
                        <MenuFlyoutItem Text="Cut"/>
                        <MenuFlyoutItem Text="Copy"/>
                        <MenuFlyoutItem Text="Paste"/>
                    </MenuBarItem>
                    <MenuBarItem Title="View">
                        <MenuFlyoutItem Text="Output"/>
                        <MenuFlyoutSeparator/>
                        <RadioMenuFlyoutItem GroupName="OrientationGroup" Text="Landscape"/>
                        <RadioMenuFlyoutItem GroupName="OrientationGroup" IsChecked="True" Text="Portrait"/>
                        <MenuFlyoutSeparator/>
                        <RadioMenuFlyoutItem GroupName="SizeGroup" Text="Small icons"/>
                        <RadioMenuFlyoutItem GroupName="SizeGroup" IsChecked="True" Text="Medium icons"/>
                        <RadioMenuFlyoutItem GroupName="SizeGroup" Text="Large icons"/>
                    </MenuBarItem>
                    <MenuBarItem Title="Help">
                        <MenuFlyoutItem Text="About"/>
                    </MenuBarItem>
                </MenuBar>
                """,
            swift: """
                let menuBar = try XamlReader.load(xaml) as! MenuBar
                let output = TextBlock()
                let clicked = { (item: MenuFlyoutItem) in
                    item.click.addHandler { _, _ in output.text = "You clicked: " + item.text }
                }
                for case let menu as MenuBarItem in menuBar.items {
                    for item in menu.items {
                        if let sub = item as? MenuFlyoutSubItem {
                            for case let child as MenuFlyoutItem in sub.items { clicked(child) }
                        } else if let item = item as? MenuFlyoutItem {
                            clicked(item)
                        }
                    }
                }
                """,
            output: output,
            wire: { root in
                let menuBar = root as! MenuBar
                let clicked = { (item: MenuFlyoutItem) in
                    item.click.addHandler { _, _ in output.text = "You clicked: " + item.text }
                }
                for case let menu as MenuBarItem in menuBar.items {
                    for item in menu.items {
                        if let sub = item as? MenuFlyoutSubItem {
                            for case let child as MenuFlyoutItem in sub.items { clicked(child) }
                        } else if let item = item as? MenuFlyoutItem {
                            clicked(item)
                        }
                    }
                }
            })
    }
}
