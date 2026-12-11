import ControlsModule
import RsUI
import WinUI
import WindowsFoundation

/// InfoBar 的示例，对应上游 Samples/InfoBar/InfoBarPage.xaml。
/// "Is Open" 复选框上游同 InfoBar 的 IsOpen 是双向绑定：用户点 InfoBar 自己的关闭按钮时复选框跟着取消。这里 InfoBar 是选项栏的
/// DataContext，复选框的处理器由此取得它而不捕获它；反方向由 InfoBar 的 closed 事件取消复选框。两个处理器互相捕获对方的控件，
/// 页面离开后两个控件都释放不掉（ScrollViewer 的示例同样处理）。
enum InfoBarSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            severity(),
            messageAndActionButton(),
            displayOptions(),
        ]
    }

    private static func severity() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: severityOptionsXAML)
        return ControlExample(
            header: tr("A closable InfoBar with options to change its Severity."),
            xaml: """
                <InfoBar Name="TestInfoBar1" Title="Title" IsOpen="True" Severity="Informational"
                        Message="Essential app message for your users to be informed of, acknowledge, or take action on."/>
                """,
            swift: """
                let infoBar = try XamlReader.load(xaml) as! InfoBar

                // Options: CheckBox "Is Open", ComboBox "Severity" (Informational, Success, Warning, Error)
                let isOpenCheckBox: CheckBox = options.requireElement("IsOpenCheckBox1")
                // Upstream binds the check box to IsOpen both ways. The InfoBar is the options' DataContext so that the check box's
                // handler reaches it without capturing it: two handlers capturing each other's control would keep both alive.
                options.dataContext = infoBar
                isOpenCheckBox.click.addHandler { sender, _ in
                    let checkBox = sender as! CheckBox
                    (checkBox.dataContext as! InfoBar).isOpen = checkBox.isChecked == true
                }
                // Closing with the InfoBar's own button clears the check box
                infoBar.closed.addHandler { _, _ in isOpenCheckBox.isChecked = false }
                let severityComboBox: ComboBox = options.requireElement("SeverityComboBox")
                severityComboBox.selectionChanged.addHandler { sender, _ in
                    let severities: [InfoBarSeverity] = [.informational, .success, .warning, .error]
                    infoBar.severity = severities[Int((sender as! ComboBox).selectedIndex)]
                }
                """,
            options: options,
            wire: { root in
                let infoBar = root as! InfoBar

                let isOpenCheckBox: CheckBox = options.requireElement("IsOpenCheckBox1")
                options.dataContext = infoBar
                isOpenCheckBox.click.addHandler { sender, _ in
                    let checkBox = sender as! CheckBox
                    (checkBox.dataContext as! InfoBar).isOpen = checkBox.isChecked == true
                }
                infoBar.closed.addHandler { _, _ in isOpenCheckBox.isChecked = false }
                let severityComboBox: ComboBox = options.requireElement("SeverityComboBox")
                severityComboBox.selectionChanged.addHandler { sender, _ in
                    let severities: [InfoBarSeverity] = [.informational, .success, .warning, .error]
                    infoBar.severity = severities[Int((sender as! ComboBox).selectedIndex)]
                }
            })
    }

    private static func messageAndActionButton() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: messageOptionsXAML)
        return ControlExample(
            header: tr("A closable InfoBar with a long or short message and various buttons"),
            xaml: """
                <InfoBar Name="TestInfoBar2" Title="Title" IsOpen="True"/>
                """,
            swift: """
                let infoBar = try XamlReader.load(xaml) as! InfoBar

                // Options: CheckBox "Is Open", ComboBox "Message Length" (Short, Long), ComboBox "Action Button" (None, Button, Hyperlink)
                let isOpenCheckBox: CheckBox = options.requireElement("IsOpenCheckBox2")
                options.dataContext = infoBar
                isOpenCheckBox.click.addHandler { sender, _ in
                    let checkBox = sender as! CheckBox
                    (checkBox.dataContext as! InfoBar).isOpen = checkBox.isChecked == true
                }
                infoBar.closed.addHandler { _, _ in isOpenCheckBox.isChecked = false }

                let messages = [
                    "A short essential app message.",
                    "A long essential app message for your users to be informed of, acknowledge, or take action on. Lorem ipsum dolor sit amet, consectetur adipiscing elit. Proin dapibus dolor vitae justo rutrum, ut lobortis nibh mattis. Aenean id elit commodo, semper felis nec.",
                ]
                // The Message Length combo box starts on Long
                infoBar.message = messages[1]
                let messageComboBox: ComboBox = options.requireElement("MessageComboBox")
                messageComboBox.selectionChanged.addHandler { sender, _ in
                    infoBar.message = messages[Int((sender as! ComboBox).selectedIndex)]
                }
                let actionButtonComboBox: ComboBox = options.requireElement("ActionButtonComboBox")
                actionButtonComboBox.selectionChanged.addHandler { sender, _ in
                    switch Int((sender as! ComboBox).selectedIndex) {
                    case 1:
                        let button = Button()
                        button.content = "Action"
                        infoBar.actionButton = button
                    case 2:
                        let link = HyperlinkButton()
                        link.navigateUri = Uri("http://www.microsoft.com/")
                        link.content = "Informational link"
                        infoBar.actionButton = link
                    default:
                        infoBar.actionButton = nil
                    }
                }
                """,
            options: options,
            wire: { root in
                let infoBar = root as! InfoBar

                let isOpenCheckBox: CheckBox = options.requireElement("IsOpenCheckBox2")
                options.dataContext = infoBar
                isOpenCheckBox.click.addHandler { sender, _ in
                    let checkBox = sender as! CheckBox
                    (checkBox.dataContext as! InfoBar).isOpen = checkBox.isChecked == true
                }
                infoBar.closed.addHandler { _, _ in isOpenCheckBox.isChecked = false }

                let messages = [
                    "A short essential app message.",
                    "A long essential app message for your users to be informed of, acknowledge, or take action on. Lorem ipsum dolor sit amet, consectetur adipiscing elit. Proin dapibus dolor vitae justo rutrum, ut lobortis nibh mattis. Aenean id elit commodo, semper felis nec.",
                ]
                infoBar.message = messages[1]
                let messageComboBox: ComboBox = options.requireElement("MessageComboBox")
                messageComboBox.selectionChanged.addHandler { sender, _ in
                    infoBar.message = messages[Int((sender as! ComboBox).selectedIndex)]
                }
                let actionButtonComboBox: ComboBox = options.requireElement("ActionButtonComboBox")
                actionButtonComboBox.selectionChanged.addHandler { sender, _ in
                    switch Int((sender as! ComboBox).selectedIndex) {
                    case 1:
                        let button = Button()
                        button.content = "Action"
                        infoBar.actionButton = button
                    case 2:
                        let link = HyperlinkButton()
                        link.navigateUri = Uri("http://www.microsoft.com/")
                        link.content = "Informational link"
                        infoBar.actionButton = link
                    default:
                        infoBar.actionButton = nil
                    }
                }
            })
    }

    private static func displayOptions() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: displayOptionsXAML)
        return ControlExample(
            header: tr("A closable InfoBar with options to display the close button and icon"),
            xaml: """
                <InfoBar Name="TestInfoBar3" Title="Title" IsClosable="True" IsIconVisible="True" IsOpen="True"
                        Message="Essential app message for your users to be informed of, acknowledge, or take action on."/>
                """,
            swift: """
                let infoBar = try XamlReader.load(xaml) as! InfoBar

                // Options: CheckBox "Is Open", "Is Icon Visible", "IsClosable"
                let isOpenCheckBox: CheckBox = options.requireElement("IsOpenCheckBox3")
                options.dataContext = infoBar
                isOpenCheckBox.click.addHandler { sender, _ in
                    let checkBox = sender as! CheckBox
                    (checkBox.dataContext as! InfoBar).isOpen = checkBox.isChecked == true
                }
                infoBar.closed.addHandler { _, _ in isOpenCheckBox.isChecked = false }
                let isIconVisibleCheckBox: CheckBox = options.requireElement("IsIconVisibleCheckBox")
                isIconVisibleCheckBox.click.addHandler { sender, _ in
                    infoBar.isIconVisible = (sender as! CheckBox).isChecked == true
                }
                let isClosableCheckBox: CheckBox = options.requireElement("IsClosableCheckBox")
                isClosableCheckBox.click.addHandler { sender, _ in
                    infoBar.isClosable = (sender as! CheckBox).isChecked == true
                }
                """,
            options: options,
            wire: { root in
                let infoBar = root as! InfoBar

                let isOpenCheckBox: CheckBox = options.requireElement("IsOpenCheckBox3")
                options.dataContext = infoBar
                isOpenCheckBox.click.addHandler { sender, _ in
                    let checkBox = sender as! CheckBox
                    (checkBox.dataContext as! InfoBar).isOpen = checkBox.isChecked == true
                }
                infoBar.closed.addHandler { _, _ in isOpenCheckBox.isChecked = false }
                let isIconVisibleCheckBox: CheckBox = options.requireElement("IsIconVisibleCheckBox")
                isIconVisibleCheckBox.click.addHandler { sender, _ in
                    infoBar.isIconVisible = (sender as! CheckBox).isChecked == true
                }
                let isClosableCheckBox: CheckBox = options.requireElement("IsClosableCheckBox")
                isClosableCheckBox.click.addHandler { sender, _ in
                    infoBar.isClosable = (sender as! CheckBox).isChecked == true
                }
            })
    }

    // 选项栏不进源码显示，经 requireXaml 加载。
    private static let severityOptionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Width="150">
            <CheckBox Name="IsOpenCheckBox1" Content="Is Open" IsChecked="True"/>
            <ComboBox Name="SeverityComboBox" HorizontalAlignment="Stretch" Header="Severity" SelectedIndex="0">
                <ComboBoxItem>Informational</ComboBoxItem>
                <ComboBoxItem>Success</ComboBoxItem>
                <ComboBoxItem>Warning</ComboBoxItem>
                <ComboBoxItem>Error</ComboBoxItem>
            </ComboBox>
        </StackPanel>
        """

    private static let messageOptionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Width="150">
            <CheckBox Name="IsOpenCheckBox2" Content="Is Open" IsChecked="True"/>
            <ComboBox Name="MessageComboBox" HorizontalAlignment="Stretch" Header="Message Length" SelectedIndex="1">
                <ComboBoxItem>Short</ComboBoxItem>
                <ComboBoxItem>Long</ComboBoxItem>
            </ComboBox>
            <ComboBox Name="ActionButtonComboBox" HorizontalAlignment="Stretch" Header="Action Button" SelectedIndex="0">
                <ComboBoxItem>None</ComboBoxItem>
                <ComboBoxItem>Button</ComboBoxItem>
                <ComboBoxItem>Hyperlink</ComboBoxItem>
            </ComboBox>
        </StackPanel>
        """

    private static let displayOptionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Width="150">
            <CheckBox Name="IsOpenCheckBox3" Content="Is Open" IsChecked="True"/>
            <CheckBox Name="IsIconVisibleCheckBox" Content="Is Icon Visible" IsChecked="True"/>
            <CheckBox Name="IsClosableCheckBox" Content="IsClosable" IsChecked="True"/>
        </StackPanel>
        """
}
