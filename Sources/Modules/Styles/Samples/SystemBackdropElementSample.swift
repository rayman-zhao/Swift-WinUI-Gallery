import ControlsModule
import RsUI
import WinUI

/// SystemBackdropElement 的示例，对应上游 Samples/SystemBackdropElement/SystemBackdropElementPage.xaml。
/// 上游的代码后置按背景类型换显示的 XAML 源文件（那三个文件在上游 3.0.4 里没有），这里 XAML 一栏显示 Acrylic 的写法，
/// 三种背景在 Swift 片段里。
enum SystemBackdropElementSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            sample(),
            themeNote(),
        ]
    }

    private static func sample() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: optionsXAML)
        return ControlExample(
            header: tr("SystemBackdropElement Sample"),
            xaml: """
                <Grid Width="300" Height="200" HorizontalAlignment="Center">
                    <SystemBackdropElement Name="DynamicBackdropHost" CornerRadius="8">
                        <SystemBackdropElement.SystemBackdrop>
                            <DesktopAcrylicBackdrop/>
                        </SystemBackdropElement.SystemBackdrop>
                    </SystemBackdropElement>
                    <Button HorizontalAlignment="Center" VerticalAlignment="Center" Content="Click Me"/>
                </Grid>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! Grid
                let backdropHost = try root.findName("DynamicBackdropHost") as! SystemBackdropElement

                // Options: ComboBox "Backdrop Type" (Acrylic, Mica, Mica Alt), Slider "Corner radius" (0 to 50)
                let backdropType: ComboBox = options.requireElement("BackdropTypeComboBox")
                backdropType.selectionChanged.addHandler { sender, _ in
                    switch Int((sender as! ComboBox).selectedIndex) {
                    case 1:
                        // <MicaBackdrop Kind="Base"/>
                        let backdrop = MicaBackdrop()
                        backdrop.kind = .base
                        backdropHost.systemBackdrop = backdrop
                    case 2:
                        // <MicaBackdrop Kind="BaseAlt"/>
                        let backdrop = MicaBackdrop()
                        backdrop.kind = .baseAlt
                        backdropHost.systemBackdrop = backdrop
                    default:
                        // <DesktopAcrylicBackdrop/>, as in the XAML above
                        backdropHost.systemBackdrop = DesktopAcrylicBackdrop()
                    }
                }

                let cornerRadius: Slider = options.requireElement("CornerRadiusSlider")
                cornerRadius.valueChanged.addHandler { sender, _ in
                    let radius = (sender as! Slider).value
                    backdropHost.cornerRadius = CornerRadius(topLeft: radius, topRight: radius, bottomRight: radius, bottomLeft: radius)
                }
                """,
            options: options,
            wire: { root in
                let backdropHost = try root.findName("DynamicBackdropHost") as! SystemBackdropElement
                let backdropType: ComboBox = options.requireElement("BackdropTypeComboBox")
                backdropType.selectionChanged.addHandler { sender, _ in
                    switch Int((sender as! ComboBox).selectedIndex) {
                    case 1:
                        let backdrop = MicaBackdrop()
                        backdrop.kind = .base
                        backdropHost.systemBackdrop = backdrop
                    case 2:
                        let backdrop = MicaBackdrop()
                        backdrop.kind = .baseAlt
                        backdropHost.systemBackdrop = backdrop
                    default:
                        backdropHost.systemBackdrop = DesktopAcrylicBackdrop()
                    }
                }
                let cornerRadius: Slider = options.requireElement("CornerRadiusSlider")
                cornerRadius.valueChanged.addHandler { sender, _ in
                    let radius = (sender as! Slider).value
                    backdropHost.cornerRadius = CornerRadius(topLeft: radius, topRight: radius, bottomRight: radius, bottomLeft: radius)
                }
            })
    }

    private static func themeNote() -> ControlExample {
        ControlExample(
            header: "",
            xaml: """
                <TextBlock TextWrapping="Wrap"
                           Text="Theme updates for SystemBackdropElement are triggered by app or OS theme changes, not by setting theme directly on the element or a parent control."/>
                """,
            stretches: true)
    }

    // 选项栏不进源码显示，经 requireXaml 加载。
    private static let optionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Spacing="12">
            <ComboBox Name="BackdropTypeComboBox" HorizontalAlignment="Stretch" Header="Backdrop Type" SelectedIndex="0">
                <ComboBoxItem Content="Acrylic"/>
                <ComboBoxItem Content="Mica"/>
                <ComboBoxItem Content="Mica Alt"/>
            </ComboBox>
            <Slider Name="CornerRadiusSlider" Header="Corner radius" Maximum="50" Minimum="0" StepFrequency="1" Value="8"/>
        </StackPanel>
        """
}
