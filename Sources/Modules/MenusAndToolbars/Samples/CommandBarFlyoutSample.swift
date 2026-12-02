import ControlsModule
import Foundation
import RsUI
import WinUI
import WindowsFoundation

/// CommandBarFlyout 的示例，对应上游 Samples/CommandBarFlyout/CommandBarFlyoutPage.xaml。上游把 CommandBarFlyout
/// 放在 Page.Resources 里，左右键都经 ShowAt 显示（右键用标准模式）；XamlReader 的名字表里找不到 Resources 里的元素，
/// 这里放在图片按钮的 ContextFlyout 上，右键由系统弹出，左键仍用 ShowAt 以 Transient 模式显示。
/// 主图同上游用 rainier.jpg；资源包不在 exe 目录下，ms-appx 寻址不到，在代码里加载。
enum CommandBarFlyoutSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            onObject()
        ]
    }

    private static func onObject() -> ControlExample {
        let output = TextBlock()
        return ControlExample(
            header: tr("CommandBarFlyout for commands on an in-app object"),
            xaml: """
                <StackPanel>
                    <TextBlock Text="Click or right click the image to open a CommandBarFlyout"/>
                    <Button
                        Name="ImageButton"
                        Margin="0,12"
                        Padding="0"
                        AutomationProperties.Name="mountain">
                        <Image Name="Mountain" Height="300"/>
                        <Button.ContextFlyout>
                            <CommandBarFlyout Placement="Right">
                                <AppBarButton
                                    Name="Share"
                                    Icon="Share"
                                    Label="Share"
                                    ToolTipService.ToolTip="Share"/>
                                <AppBarButton
                                    Name="Save"
                                    Icon="Save"
                                    Label="Save"
                                    ToolTipService.ToolTip="Save"/>
                                <AppBarButton
                                    Name="Delete"
                                    Icon="Delete"
                                    Label="Delete"
                                    ToolTipService.ToolTip="Delete"/>
                                <CommandBarFlyout.SecondaryCommands>
                                    <AppBarButton Name="Resize" Label="Resize"/>
                                    <AppBarButton Name="Move" Label="Move"/>
                                </CommandBarFlyout.SecondaryCommands>
                            </CommandBarFlyout>
                        </Button.ContextFlyout>
                    </Button>
                </StackPanel>
                """,
            swift: #"""
                let root = try XamlReader.load(xaml) as! StackPanel
                let output = TextBlock()
                let button = try root.findName("ImageButton") as! Button
                let flyout = button.contextFlyout as! CommandBarFlyout
                for name in ["Share", "Save", "Delete", "Resize", "Move"] {
                    let item = try root.findName(name) as! AppBarButton
                    item.click.addHandler { _, _ in output.text = "You clicked: " + item.label }
                }

                // rainier.jpg ships in the app's resource bundle
                let image = try root.findName("Mountain") as! Image
                let path = App.context.resourceBundle.path(forResource: "rainier", ofType: "jpg")!
                let source = BitmapImage()
                source.uriSource = Uri(URL(fileURLWithPath: path).absoluteString)
                image.source = source

                // A right click shows the ContextFlyout in standard mode; a click shows it in transient mode
                button.click.addHandler { _, _ in
                    let options = FlyoutShowOptions()
                    options.showMode = .transient
                    options.placement = .rightEdgeAlignedTop
                    try? flyout.showAt(image, options)
                }
                """#,
            output: output,
            wire: { root in
                let button = try root.findName("ImageButton") as! Button
                let flyout = button.contextFlyout as! CommandBarFlyout
                for name in ["Share", "Save", "Delete", "Resize", "Move"] {
                    let item = try root.findName(name) as! AppBarButton
                    item.click.addHandler { _, _ in output.text = "You clicked: " + item.label }
                }
                let image = try root.findName("Mountain") as! Image
                let path = App.context.resourceBundle.path(forResource: "rainier", ofType: "jpg")!
                let source = BitmapImage()
                source.uriSource = Uri(URL(fileURLWithPath: path).absoluteString)
                image.source = source
                button.click.addHandler { _, _ in
                    let options = FlyoutShowOptions()
                    options.showMode = .transient
                    options.placement = .rightEdgeAlignedTop
                    try? flyout.showAt(image, options)
                }
            })
    }
}
