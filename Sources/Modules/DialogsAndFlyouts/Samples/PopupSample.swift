import ControlsModule
import RsUI
import WinUI

/// Popup 的示例，对应上游 Samples/Popup/PopupPage.xaml。选项栏同上游，是 IsLightDismissEnabled 的开关和两个偏移量。
enum PopupSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            offset()
        ]
    }

    /// 弹出期间上游禁用 IsLightDismissEnabled 的开关，关闭后恢复。
    private static func offset() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: optionsXAML)
        return ControlExample(
            header: tr("Popup with Offset Positioning"),
            xaml: """
                <Grid HorizontalAlignment="Left" VerticalAlignment="Top">
                    <Button Name="Show" Content="Show Popup (using Offset)"/>
                    <Popup Name="StandardPopup" VerticalOffset="0" HorizontalOffset="200" IsLightDismissEnabled="True">
                        <Grid MinWidth="240" Padding="16" CornerRadius="{StaticResource OverlayCornerRadius}"
                              Background="{ThemeResource AcrylicBackgroundFillColorDefaultBrush}"
                              BorderBrush="{ThemeResource SurfaceStrokeColorDefaultBrush}" BorderThickness="1">
                            <StackPanel Spacing="8">
                                <TextBlock FontSize="16" Text="Simple Popup"/>
                                <Button Name="Close" Content="Close"/>
                            </StackPanel>
                        </Grid>
                    </Popup>
                </Grid>
                """,
            swift: #"""
                let root = try XamlReader.load(xaml) as! Grid
                let popup = try root.findName("StandardPopup") as! Popup
                let show = try root.findName("Show") as! Button
                let close = try root.findName("Close") as! Button
                show.click.addHandler { _, _ in
                    popup.isOpen = true
                }
                close.click.addHandler { _, _ in
                    popup.isOpen = false
                }
                """#,
            options: options,
            wire: { root in
                let popup = try root.findName("StandardPopup") as! Popup
                let show = try root.findName("Show") as! Button
                let close = try root.findName("Close") as! Button
                let lightDismiss: ToggleSwitch = options.requireElement("LightDismiss")
                let verticalOffset: NumberBox = options.requireElement("VerticalOffset")
                let horizontalOffset: NumberBox = options.requireElement("HorizontalOffset")

                show.click.addHandler { _, _ in
                    popup.isOpen = true
                    lightDismiss.isEnabled = false
                }
                close.click.addHandler { _, _ in
                    popup.isOpen = false
                }
                popup.closed.addHandler { _, _ in
                    lightDismiss.isEnabled = true
                }
                lightDismiss.toggled.addHandler { _, _ in
                    popup.isLightDismissEnabled = lightDismiss.isOn
                }
                // 清空的 NumberBox 报告 NaN，Popup 的偏移量拒绝它：保留上一个有效值。
                verticalOffset.valueChanged.addHandler { _, _ in
                    if verticalOffset.value.isFinite { popup.verticalOffset = verticalOffset.value }
                }
                horizontalOffset.valueChanged.addHandler { _, _ in
                    if horizontalOffset.value.isFinite { popup.horizontalOffset = horizontalOffset.value }
                }
            })
    }

    // 选项栏不进源码显示，经 requireXaml 加载。
    private static let optionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Spacing="8">
            <ToggleSwitch Name="LightDismiss" Header="IsLightDismissEnabled" IsOn="True" OffContent="False" OnContent="True"/>
            <NumberBox Name="VerticalOffset" Header="VerticalOffset" SpinButtonPlacementMode="Inline" Minimum="-100" Maximum="100" SmallChange="10" LargeChange="100" Value="0"/>
            <NumberBox Name="HorizontalOffset" Header="HorizontalOffset" SpinButtonPlacementMode="Inline" Minimum="-100" Maximum="500" SmallChange="10" LargeChange="100" Value="200"/>
        </StackPanel>
        """
}
