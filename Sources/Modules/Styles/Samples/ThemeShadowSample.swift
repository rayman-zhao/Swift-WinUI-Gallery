import ControlsModule
import RsUI
import WinUI
import WindowsFoundation

/// ThemeShadow 的示例，对应上游 Samples/ThemeShadow/ThemeShadowPage.xaml。
/// 上游用 x:Bind 把滑块的值接到 Border 的 Translation 上，这里在代码里接；滑块从 32 起步，Border 的 XAML 也带着这个值。
enum ThemeShadowSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            appliedToBorder()
        ]
    }

    private static func appliedToBorder() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: optionsXAML)
        return ControlExample(
            header: tr("ThemeShadow applied to a Border"),
            xaml: """
                <Grid Padding="36">
                    <Grid Name="ShadowCastGrid"/>
                    <Border
                        Name="ShadowRect"
                        Width="200"
                        Height="200"
                        Translation="0,0,32"
                        Background="{ThemeResource CardBackgroundFillColorDefaultBrush}"
                        CornerRadius="{ThemeResource OverlayCornerRadius}">
                        <Border.Shadow>
                            <ThemeShadow/>
                        </Border.Shadow>
                    </Border>
                </Grid>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! Grid
                let shadowRect = try root.findName("ShadowRect") as! Border
                // The shadow is cast onto the grid behind the Border
                let shadow = shadowRect.shadow as! ThemeShadow
                shadow.receivers.append(try root.findName("ShadowCastGrid") as? Grid)

                let zTranslation = Slider()
                zTranslation.header = "Z-translation"
                zTranslation.maximum = 64
                zTranslation.smallChange = 1
                zTranslation.stepFrequency = 1
                zTranslation.value = 32
                zTranslation.valueChanged.addHandler { sender, _ in
                    shadowRect.translation = Vector3(x: 0, y: 0, z: Float((sender as! Slider).value))
                }
                """,
            options: options,
            wire: { root in
                let shadowRect = try root.findName("ShadowRect") as! Border
                let shadow = shadowRect.shadow as! ThemeShadow
                shadow.receivers.append(try root.findName("ShadowCastGrid") as? Grid)
                let zTranslation: Slider = options.requireElement("ZTranslation")
                zTranslation.valueChanged.addHandler { sender, _ in
                    shadowRect.translation = Vector3(x: 0, y: 0, z: Float((sender as! Slider).value))
                }
            })
    }

    // 选项栏不进源码显示，经 requireXaml 加载。
    private static let optionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
            <Slider Name="ZTranslation" Width="200" HorizontalAlignment="Left" AutomationProperties.Name="shadow intensity"
                    Header="Z-translation" IsFocusEngagementEnabled="False" Maximum="64" Minimum="0" SmallChange="1"
                    StepFrequency="1" Value="32"/>
        </StackPanel>
        """
}
