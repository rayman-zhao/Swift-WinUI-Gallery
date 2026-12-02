import ControlsModule
import Foundation
import RsUI
import UWP
import WinUI

/// CommandBar 的示例，对应上游 Samples/CommandBar/CommandBarPage.xaml。上游用 Substitutions 让显示的源码跟着
/// IsOpen / IsSticky / 次命令变化，这里的源码是静态的。
enum CommandBarSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            labelsOnSide()
        ]
    }

    private static func labelsOnSide() -> ControlExample {
        let output = TextBlock()
        let options: StackPanel = App.context.requireXaml(withString: optionsXAML)
        return ControlExample(
            header: tr("A command bar with labels on the side free floating in a page"),
            xaml: """
                <CommandBar
                    Name="PrimaryCommandBar"
                    DefaultLabelPosition="Right">
                    <AppBarButton
                        Name="AddButton"
                        Icon="Add"
                        Label="Add"/>
                    <AppBarButton
                        Name="EditButton"
                        Icon="Edit"
                        Label="Edit"/>
                    <AppBarButton
                        Name="ShareButton"
                        Icon="Share"
                        Label="Share"/>
                    <CommandBar.SecondaryCommands>
                        <AppBarButton
                            Name="SettingsButton"
                            Icon="Setting"
                            Label="Settings">
                            <AppBarButton.KeyboardAccelerators>
                                <KeyboardAccelerator Key="I" Modifiers="Control"/>
                            </AppBarButton.KeyboardAccelerators>
                        </AppBarButton>
                    </CommandBar.SecondaryCommands>
                </CommandBar>
                """,
            swift: #"""
                let commandBar = try XamlReader.load(xaml) as! CommandBar
                let output = TextBlock()
                let addButton = try commandBar.findName("AddButton") as! AppBarButton
                let editButton = try commandBar.findName("EditButton") as! AppBarButton
                let shareButton = try commandBar.findName("ShareButton") as! AppBarButton
                let settingsButton = try commandBar.findName("SettingsButton") as! AppBarButton
                for button in [addButton, editButton, shareButton, settingsButton] {
                    button.click.addHandler { _, _ in output.text = "You clicked: " + button.label }
                }

                // Accelerators for the primary commands, added in code
                let accelerate = { (button: AppBarButton, key: VirtualKey, modifiers: VirtualKeyModifiers) in
                    let accelerator = KeyboardAccelerator()
                    accelerator.key = key
                    accelerator.modifiers = modifiers
                    button.keyboardAccelerators.append(accelerator)
                }
                accelerate(addButton, .a, .control)
                accelerate(editButton, .e, .control)
                accelerate(shareButton, .f4, .none)

                let open = Button()
                open.content = "Open command bar"
                open.click.addHandler { _, _ in
                    commandBar.isOpen = true
                    commandBar.isSticky = true
                }
                let close = Button()
                close.content = "Close command bar"
                close.click.addHandler { _, _ in
                    commandBar.isOpen = false
                    commandBar.isSticky = false
                }
                let add = Button()
                add.content = "Add secondary commands"
                add.click.addHandler { _, _ in
                    guard commandBar.secondaryCommands.count == 1 else { return }
                    let newButton = { (label: String, symbol: Symbol, key: VirtualKey, modifiers: VirtualKeyModifiers) in
                        let button = AppBarButton()
                        button.icon = SymbolIcon(symbol)
                        button.label = label
                        let accelerator = KeyboardAccelerator()
                        accelerator.key = key
                        accelerator.modifiers = modifiers
                        button.keyboardAccelerators.append(accelerator)
                        commandBar.secondaryCommands.append(button)
                    }
                    newButton("Button 1", .add, .n, .control)
                    newButton("Button 2", .delete, .delete, .none)
                    commandBar.secondaryCommands.append(AppBarSeparator())
                    newButton("Button 3", .fontDecrease, .subtract, .control)
                    newButton("Button 4", .fontIncrease, .add, .control)
                }
                let remove = Button()
                remove.content = "Remove secondary commands"
                remove.click.addHandler { _, _ in
                    while commandBar.secondaryCommands.count > 1 { commandBar.secondaryCommands.removeAtEnd() }
                }
                """#,
            output: output,
            options: options,
            wire: { root in
                let commandBar = root as! CommandBar
                let addButton = try commandBar.findName("AddButton") as! AppBarButton
                let editButton = try commandBar.findName("EditButton") as! AppBarButton
                let shareButton = try commandBar.findName("ShareButton") as! AppBarButton
                let settingsButton = try commandBar.findName("SettingsButton") as! AppBarButton
                for button in [addButton, editButton, shareButton, settingsButton] {
                    button.click.addHandler { _, _ in output.text = "You clicked: " + button.label }
                }
                let accelerate = { (button: AppBarButton, key: VirtualKey, modifiers: VirtualKeyModifiers) in
                    let accelerator = KeyboardAccelerator()
                    accelerator.key = key
                    accelerator.modifiers = modifiers
                    button.keyboardAccelerators.append(accelerator)
                }
                accelerate(addButton, .a, .control)
                accelerate(editButton, .e, .control)
                accelerate(shareButton, .f4, .none)

                let open: Button = options.requireElement("Open")
                open.click.addHandler { _, _ in
                    commandBar.isOpen = true
                    commandBar.isSticky = true
                }
                let close: Button = options.requireElement("Close")
                close.click.addHandler { _, _ in
                    commandBar.isOpen = false
                    commandBar.isSticky = false
                }
                let add: Button = options.requireElement("Add")
                add.click.addHandler { _, _ in
                    guard commandBar.secondaryCommands.count == 1 else { return }
                    let newButton = { (label: String, symbol: Symbol, key: VirtualKey, modifiers: VirtualKeyModifiers) in
                        let button = AppBarButton()
                        button.icon = SymbolIcon(symbol)
                        button.label = label
                        let accelerator = KeyboardAccelerator()
                        accelerator.key = key
                        accelerator.modifiers = modifiers
                        button.keyboardAccelerators.append(accelerator)
                        commandBar.secondaryCommands.append(button)
                    }
                    newButton("Button 1", .add, .n, .control)
                    newButton("Button 2", .delete, .delete, .none)
                    commandBar.secondaryCommands.append(AppBarSeparator())
                    newButton("Button 3", .fontDecrease, .subtract, .control)
                    newButton("Button 4", .fontIncrease, .add, .control)
                }
                let remove: Button = options.requireElement("Remove")
                remove.click.addHandler { _, _ in
                    while commandBar.secondaryCommands.count > 1 { commandBar.secondaryCommands.removeAtEnd() }
                }
            })
    }

    // 选项栏不进源码显示，经 requireXaml 加载。
    private static let optionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
            <TextBlock Text="Show or hide"/>
            <Button Name="Open" Margin="0,12,0,0" Content="Open command bar"/>
            <Button Name="Close" Margin="0,12,0,0" Content="Close command bar"/>
            <TextBlock Margin="0,16,0,0" Text="Modify content"/>
            <Button Name="Add" Margin="0,12,0,0" Content="Add secondary commands"/>
            <Button Name="Remove" Margin="0,12,0,0" Content="Remove secondary commands"/>
        </StackPanel>
        """
}
