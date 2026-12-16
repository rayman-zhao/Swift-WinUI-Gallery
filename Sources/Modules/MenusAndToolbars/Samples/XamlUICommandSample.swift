import ControlsModule
import RsUI
import WinUI

/// XamlUICommand 的示例，对应上游 Samples/XamlUICommand/XamlUICommandPage.xaml。上游把命令放在 Page.Resources 里用
/// x:Name 引用，这里放在根元素的 Resources 里用 x:Key 取。
/// TODO: 上游触发命令后用 UIHelper.AnnounceActionForAccessibility 向屏幕阅读器播报；这里没有播报（投影有 `AutomationPeer.raiseNotificationEvent`）。
enum XamlUICommandSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            reusable()
        ]
    }

    private static func reusable() -> ControlExample {
        ControlExample(
            header: tr("Creating a reusable command with XamlUICommand"),
            xaml: #"""
                <Grid xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                      xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
                      RowDefinitions="Auto,Auto">
                    <Grid.Resources>
                        <XamlUICommand x:Key="Command" Description="This is a custom command" Label="Custom XamlUICommand">
                            <XamlUICommand.IconSource>
                                <SymbolIconSource Symbol="Favorite"/>
                            </XamlUICommand.IconSource>
                            <XamlUICommand.KeyboardAccelerators>
                                <KeyboardAccelerator Key="D" Modifiers="Control"/>
                            </XamlUICommand.KeyboardAccelerators>
                        </XamlUICommand>
                    </Grid.Resources>
                    <TextBlock Margin="0,0,0,12" TextWrapping="Wrap"
                               Text="XamlUICommand allows the sharing of the UX associated with a command. In this instance we create a simple Custom Command with a label, icon, shortcut, and description. It's defined as a resource and could be used in many controls, like this AppBarButton. The button (and other controls) automatically gets all these UI properties, without the need to define the properties again."/>
                    <RelativePanel Grid.Row="1">
                        <AppBarButton Name="CustomButton" Command="{StaticResource Command}"/>
                        <TextBlock Name="Output" FontFamily="Global User Interface" Margin="8,0,0,0"
                                   RelativePanel.RightOf="CustomButton" RelativePanel.AlignVerticalCenterWith="CustomButton"/>
                    </RelativePanel>
                </Grid>
                """#,
            swift: """
                let root = try XamlReader.load(xaml) as! Grid
                let output = try root.findName("Output") as! TextBlock
                let command = root.resources.lookup("Command") as! XamlUICommand
                command.executeRequested.addHandler { _, _ in
                    output.text = "You fired the custom command"
                }
                """,
            wire: { root in
                let output = try root.findName("Output") as! TextBlock
                let command = root.resources.lookup("Command") as! XamlUICommand
                command.executeRequested.addHandler { _, _ in
                    output.text = "You fired the custom command"
                }
            })
    }
}
