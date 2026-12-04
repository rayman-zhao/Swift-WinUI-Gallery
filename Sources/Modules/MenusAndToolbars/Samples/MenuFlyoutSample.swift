import ControlsModule
import CppWinRT
import RsUI
import WinUI
import WindowsFoundation

/// MenuFlyout 的示例，对应上游 Samples/MenuFlyout/MenuFlyoutPage.xaml。上游用 Substitutions 让显示的源码跟着
/// Repeat / Shuffle 两项的 IsChecked 变化，这里的源码是静态的。
enum MenuFlyoutSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            appBarButton(),
            ControlExample(
                header: tr("A MenuFlyout with ToggleMenuFlyoutItems and MenuFlyoutSeparator."),
                xaml: """
                    <Button Content="Options">
                        <Button.Flyout>
                            <MenuFlyout>
                                <MenuFlyoutItem Text="Reset"/>
                                <MenuFlyoutSeparator/>
                                <ToggleMenuFlyoutItem IsChecked="True" Text="Repeat"/>
                                <ToggleMenuFlyoutItem IsChecked="True" Text="Shuffle"/>
                            </MenuFlyout>
                        </Button.Flyout>
                    </Button>
                    """),
            ControlExample(
                header: tr("A MenuFlyout with cascading menus."),
                xaml: """
                    <Button Content="File Options">
                        <Button.Flyout>
                            <MenuFlyout>
                                <MenuFlyoutItem Text="Open"/>
                                <MenuFlyoutSubItem Text="Send to">
                                    <MenuFlyoutItem Text="Bluetooth"/>
                                    <MenuFlyoutItem Text="Desktop (shortcut)"/>
                                    <MenuFlyoutSubItem Text="Compressed file">
                                        <MenuFlyoutItem Text="Compress and email"/>
                                        <MenuFlyoutItem Text="Compress to .7z"/>
                                        <MenuFlyoutItem Text="Compress to .zip"/>
                                    </MenuFlyoutSubItem>
                                </MenuFlyoutSubItem>
                            </MenuFlyout>
                        </Button.Flyout>
                    </Button>
                    """),
            splitItems(),
            ControlExample(
                header: tr("A MenuFlyout with icons."),
                xaml: """
                    <Button Content="Edit Options">
                        <Button.Flyout>
                            <MenuFlyout>
                                <MenuFlyoutItem Text="Share">
                                    <MenuFlyoutItem.Icon>
                                        <FontIcon Glyph="&#xE72D;"/>
                                    </MenuFlyoutItem.Icon>
                                </MenuFlyoutItem>
                                <MenuFlyoutItem Icon="Copy" Text="Copy"/>
                                <MenuFlyoutItem Icon="Delete" Text="Delete"/>
                                <MenuFlyoutSeparator/>
                                <MenuFlyoutItem Text="Rename"/>
                                <MenuFlyoutItem Text="Select"/>
                            </MenuFlyout>
                        </Button.Flyout>
                    </Button>
                    """),
            ControlExample(
                header: tr("A MenuFlyout with icons and Keyboard Accelerators."),
                xaml: """
                    <Button Content="Edit Options">
                        <Button.Flyout>
                            <MenuFlyout>
                                <MenuFlyoutItem Text="Share">
                                    <MenuFlyoutItem.Icon>
                                        <FontIcon Glyph="&#xE72D;"/>
                                    </MenuFlyoutItem.Icon>
                                    <MenuFlyoutItem.KeyboardAccelerators>
                                        <KeyboardAccelerator Key="S" Modifiers="Control"/>
                                    </MenuFlyoutItem.KeyboardAccelerators>
                                </MenuFlyoutItem>
                                <MenuFlyoutItem
                                    FontFamily="Consolas"
                                    Icon="Copy"
                                    Text="Copy">
                                    <MenuFlyoutItem.KeyboardAccelerators>
                                        <KeyboardAccelerator Key="C" Modifiers="Control"/>
                                    </MenuFlyoutItem.KeyboardAccelerators>
                                </MenuFlyoutItem>
                                <MenuFlyoutItem
                                    FontFamily="Segoe UI"
                                    Icon="Delete"
                                    Text="Delete">
                                    <MenuFlyoutItem.KeyboardAccelerators>
                                        <KeyboardAccelerator Key="Delete"/>
                                    </MenuFlyoutItem.KeyboardAccelerators>
                                </MenuFlyoutItem>
                                <MenuFlyoutSeparator/>
                                <MenuFlyoutItem Text="Rename"/>
                                <MenuFlyoutItem Text="Select"/>
                            </MenuFlyout>
                        </Button.Flyout>
                    </Button>
                    """),
            ControlExample(
                header: tr("A MenuFlyout with RadioMenuFlyoutItems"),
                xaml: """
                    <Button Content="Options">
                        <Button.Flyout>
                            <MenuFlyout>
                                <RadioMenuFlyoutItem GroupName="OrientationGroup" Text="Landscape"/>
                                <RadioMenuFlyoutItem GroupName="OrientationGroup" IsChecked="True" Text="Portrait"/>
                                <MenuFlyoutSeparator/>
                                <RadioMenuFlyoutItem GroupName="SizeGroup" Text="Small icons"/>
                                <RadioMenuFlyoutItem GroupName="SizeGroup" IsChecked="True" Text="Medium icons"/>
                                <RadioMenuFlyoutItem GroupName="SizeGroup" Text="Large icons"/>
                            </MenuFlyout>
                        </Button.Flyout>
                    </Button>
                    """),
        ]
    }

    private static func appBarButton() -> ControlExample {
        let output = TextBlock()
        return ControlExample(
            header: tr("An AppBarButton with a MenuFlyout."),
            xaml: """
                <AppBarButton
                    Name="Sort"
                    Icon="Sort"
                    IsCompact="True"
                    ToolTipService.ToolTip="Sort"
                    AutomationProperties.Name="Sort">
                    <AppBarButton.Flyout>
                        <MenuFlyout>
                            <MenuFlyoutItem Text="By rating" Tag="rating"/>
                            <MenuFlyoutItem Text="By match" Tag="match"/>
                            <MenuFlyoutItem Text="By distance" Tag="distance"/>
                        </MenuFlyout>
                    </AppBarButton.Flyout>
                </AppBarButton>
                """,
            swift: #"""
                let button = try XamlReader.load(xaml) as! AppBarButton
                let output = TextBlock()
                let menu = button.flyout as! MenuFlyout
                for case let item as MenuFlyoutItem in menu.items {
                    // A string set from XAML comes back as a boxed string
                    item.click.addHandler { _, _ in
                        output.text = "Sort by: " + ((item.tag as? String) ?? (item.tag as? IInspectable)?.boxedString ?? "")
                    }
                }
                """#,
            output: output,
            wire: { root in
                let button = root as! AppBarButton
                let menu = button.flyout as! MenuFlyout
                for case let item as MenuFlyoutItem in menu.items {
                    item.click.addHandler { _, _ in
                        output.text = "Sort by: " + ((item.tag as? String) ?? (item.tag as? IInspectable)?.boxedString ?? "")
                    }
                }
            })
    }

    private static func splitItems() -> ControlExample {
        let output = TextBlock()
        return ControlExample(
            header: tr("A MenuFlyout with SplitMenuFlyoutItems."),
            xaml: """
                <Button Content="File Options">
                    <Button.Flyout>
                        <MenuFlyout>
                            <SplitMenuFlyoutItem Text="Save">
                                <SplitMenuFlyoutItem.Icon>
                                    <FontIcon Glyph="&#xE74E;"/>
                                </SplitMenuFlyoutItem.Icon>
                                <MenuFlyoutItem Text="Save as .docx"/>
                                <MenuFlyoutItem Text="Save as .pdf"/>
                                <MenuFlyoutItem Text="Save as .txt"/>
                            </SplitMenuFlyoutItem>
                            <SplitMenuFlyoutItem Icon="Share" Text="Share">
                                <MenuFlyoutItem Text="Share via email"/>
                                <MenuFlyoutItem Text="Share via link"/>
                            </SplitMenuFlyoutItem>
                        </MenuFlyout>
                    </Button.Flyout>
                </Button>
                """,
            swift: """
                let button = try XamlReader.load(xaml) as! Button
                let output = TextBlock()
                let menu = button.flyout as! MenuFlyout
                let clicked: (MenuFlyoutItem) -> Void = { item in
                    item.click.addHandler { _, _ in output.text = "Clicked: " + item.text }
                }
                for case let split as SplitMenuFlyoutItem in menu.items {
                    clicked(split)
                    for case let item as MenuFlyoutItem in split.items { clicked(item) }
                }
                """,
            output: output,
            wire: { root in
                let button = root as! Button
                let menu = button.flyout as! MenuFlyout
                let clicked: (MenuFlyoutItem) -> Void = { item in
                    item.click.addHandler { _, _ in output.text = "Clicked: " + item.text }
                }
                for case let split as SplitMenuFlyoutItem in menu.items {
                    clicked(split)
                    for case let item as MenuFlyoutItem in split.items { clicked(item) }
                }
            })
    }
}
