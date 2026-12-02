import ControlsModule
import RsUI
import WinUI

/// Flyout 的示例，对应上游 Samples/Flyout/FlyoutPage.xaml。
enum FlyoutSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            button()
        ]
    }

    private static func button() -> ControlExample {
        ControlExample(
            header: tr("A button with a flyout"),
            xaml: """
                <Button Name="EmptyCart" Content="Empty cart">
                    <Button.Flyout>
                        <Flyout>
                            <StackPanel>
                                <TextBlock Margin="0,0,0,12" Style="{ThemeResource BaseTextBlockStyle}"
                                           Text="All items will be removed. Do you want to continue?"/>
                                <Button Name="Confirm" Content="Yes, empty my cart"/>
                            </StackPanel>
                        </Flyout>
                    </Button.Flyout>
                </Button>
                """,
            swift: #"""
                let button = try XamlReader.load(xaml) as! Button
                let confirm = try button.findName("Confirm") as! Button
                confirm.click.addHandler { _, _ in
                    (button.flyout as? Flyout)?.hide()
                }
                """#,
            wire: { root in
                let button = root as! Button
                let confirm = try button.findName("Confirm") as! Button
                confirm.click.addHandler { _, _ in
                    try? (button.flyout as? Flyout)?.hide()
                }
            })
    }
}
