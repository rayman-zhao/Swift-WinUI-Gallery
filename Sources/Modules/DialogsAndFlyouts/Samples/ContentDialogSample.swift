import ControlsModule
import RsUI
import WinUI

/// ContentDialog 的示例，对应上游 Samples/ContentDialog/ContentDialogPage.xaml。
/// 桌面应用里的对话框必须设 XamlRoot，这里取触发按钮的；主题同上游跟随示例区。结果文字的边距同上游的
/// OutputTextBlockStyle（上游应用自己的样式，这里直接写边距）。
/// TODO: 上游更新结果文字后会向屏幕阅读器发出 LiveRegionChanged 通知；这里没有发（投影有 `AutomationPeer.raiseAutomationEvent`，CustomUserControls 示例在用）。
enum ContentDialogSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            basic(),
            withoutDefault(),
        ]
    }

    // 对话框的正文，同上游的 ContentDialogContent。
    private static let contentXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
            <TextBlock Text="Lorem ipsum dolor sit amet, adipisicing elit." TextWrapping="Wrap"/>
            <CheckBox Content="Upload your content to the cloud."/>
        </StackPanel>
        """

    private static func basic() -> ControlExample {
        ControlExample(
            header: tr("A basic content dialog with content."),
            xaml: """
                <StackPanel Orientation="Horizontal">
                    <Button Name="ShowDialog" Content="Show dialog"/>
                    <TextBlock Name="DialogResult" Margin="8,8,0,0"/>
                </StackPanel>
                """,
            swift: #"""
                let root = try XamlReader.load(xaml) as! StackPanel
                let show = try root.findName("ShowDialog") as! Button
                let result = try root.findName("DialogResult") as! TextBlock
                show.click.addHandler { _, _ in
                    let dialog = ContentDialog()
                    dialog.xamlRoot = show.xamlRoot  // required in a desktop app
                    dialog.title = "Save your work?"
                    dialog.primaryButtonText = "Save"
                    dialog.secondaryButtonText = "Don't Save"
                    dialog.closeButtonText = "Cancel"
                    dialog.defaultButton = .primary
                    dialog.content = try XamlReader.load("""
                        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
                            <TextBlock Text="Lorem ipsum dolor sit amet, adipisicing elit." TextWrapping="Wrap"/>
                            <CheckBox Content="Upload your content to the cloud."/>
                        </StackPanel>
                        """)
                    dialog.requestedTheme = root.actualTheme
                    Task {
                        let answer = try? await dialog.showAsync().get()
                        if answer == .primary {
                            result.text = "User saved their work"
                        } else if answer == .secondary {
                            result.text = "User did not save their work"
                        } else {
                            result.text = "User cancelled the dialog"
                        }
                    }
                }
                """#,
            wire: { root in
                let show = try root.findName("ShowDialog") as! Button
                let result = try root.findName("DialogResult") as! TextBlock
                show.click.addHandler { _, _ in
                    let dialog = ContentDialog()
                    dialog.xamlRoot = show.xamlRoot
                    dialog.title = "Save your work?"
                    dialog.primaryButtonText = "Save"
                    dialog.secondaryButtonText = "Don't Save"
                    dialog.closeButtonText = "Cancel"
                    dialog.defaultButton = .primary
                    dialog.content = try XamlReader.load(contentXAML)
                    dialog.requestedTheme = root.actualTheme
                    Task {
                        let answer = try? await dialog.showAsync().get()
                        if answer == .primary {
                            result.text = "User saved their work"
                        } else if answer == .secondary {
                            result.text = "User did not save their work"
                        } else {
                            result.text = "User cancelled the dialog"
                        }
                    }
                }
            })
    }

    private static func withoutDefault() -> ControlExample {
        ControlExample(
            header: tr("A content dialog without a default button."),
            xaml: """
                <StackPanel Orientation="Horizontal">
                    <Button Name="ShowDialog" Content="Show dialog without a default action"/>
                    <TextBlock Name="DialogResult" Margin="8,8,0,0"/>
                </StackPanel>
                """,
            swift: #"""
                show.click.addHandler { _, _ in
                    let dialog = ContentDialog()
                    dialog.xamlRoot = show.xamlRoot
                    dialog.title = "Replace file?"
                    dialog.primaryButtonText = "Replace"
                    dialog.secondaryButtonText = "Keep"
                    dialog.closeButtonText = "Cancel"
                    dialog.defaultButton = .none
                    dialog.content = try XamlReader.load(contentXAML)
                    dialog.requestedTheme = root.actualTheme
                    Task {
                        let answer = try? await dialog.showAsync().get()
                        if answer == .primary {
                            result.text = "User replaced the file"
                        } else if answer == .secondary {
                            result.text = "User kept the file"
                        } else {
                            result.text = "User cancelled the dialog"
                        }
                    }
                }
                """#,
            wire: { root in
                let show = try root.findName("ShowDialog") as! Button
                let result = try root.findName("DialogResult") as! TextBlock
                show.click.addHandler { _, _ in
                    let dialog = ContentDialog()
                    dialog.xamlRoot = show.xamlRoot
                    dialog.title = "Replace file?"
                    dialog.primaryButtonText = "Replace"
                    dialog.secondaryButtonText = "Keep"
                    dialog.closeButtonText = "Cancel"
                    dialog.defaultButton = .none
                    dialog.content = try XamlReader.load(contentXAML)
                    dialog.requestedTheme = root.actualTheme
                    Task {
                        let answer = try? await dialog.showAsync().get()
                        if answer == .primary {
                            result.text = "User replaced the file"
                        } else if answer == .secondary {
                            result.text = "User kept the file"
                        } else {
                            result.text = "User cancelled the dialog"
                        }
                    }
                }
            })
    }
}
