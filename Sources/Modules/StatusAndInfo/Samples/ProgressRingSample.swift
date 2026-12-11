import ControlsModule
import RsUI
import WinAppSDK
import WinUI

/// ProgressRing 的示例，对应上游 Samples/ProgressRing/ProgressRingPage.xaml。
enum ProgressRingSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            indeterminate(),
            determinate(),
        ]
    }

    private static func indeterminate() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: indeterminateOptionsXAML)
        return ControlExample(
            header: tr("An indeterminate progress ring."),
            xaml: """
                <ProgressRing Name="ProgressRing1" Width="60" Height="60" Margin="10,10,0,0" VerticalAlignment="Top"
                              AutomationProperties.Name="Progress image"/>
                """,
            swift: """
                let progressRing = try XamlReader.load(xaml) as! ProgressRing

                // Options: ToggleSwitch "Progress Options" (on), ComboBox "Background color" (Transparent, LightGray)
                let progressToggle: ToggleSwitch = options.requireElement("ProgressToggle")
                progressToggle.toggled.addHandler { sender, _ in
                    progressRing.isActive = (sender as! ToggleSwitch).isOn
                }
                let backgroundComboBox: ComboBox = options.requireElement("BackgroundComboBox1")
                backgroundComboBox.selectionChanged.addHandler { sender, _ in
                    let color = (sender as! ComboBox).selectedIndex == 1 ? Colors.lightGray : Colors.transparent
                    progressRing.background = SolidColorBrush(color)
                }
                """,
            options: options,
            wire: { root in
                let progressRing = root as! ProgressRing

                let progressToggle: ToggleSwitch = options.requireElement("ProgressToggle")
                progressToggle.toggled.addHandler { sender, _ in
                    progressRing.isActive = (sender as! ToggleSwitch).isOn
                }
                let backgroundComboBox: ComboBox = options.requireElement("BackgroundComboBox1")
                backgroundComboBox.selectionChanged.addHandler { sender, _ in
                    let color = (sender as! ComboBox).selectedIndex == 1 ? Colors.lightGray : Colors.transparent
                    progressRing.background = SolidColorBrush(color)
                }
            })
    }

    private static func determinate() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: determinateOptionsXAML)
        return ControlExample(
            header: tr("A determinate progress ring."),
            xaml: """
                <StackPanel Name="Control2" Orientation="Horizontal">
                    <ProgressRing Name="ProgressRing2" Width="60" Height="60" Margin="0,0,60,0"
                                  AutomationProperties.Name="Progress image" IsIndeterminate="False"/>
                    <NumberBox Name="ProgressValue" MinWidth="120" VerticalAlignment="Center" AutomationProperties.Name="Progress amount"
                               Header="Progress" Maximum="100" Minimum="0" SpinButtonPlacementMode="Inline" Value="0"/>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let progressRing = try root.findName("ProgressRing2") as! ProgressRing
                let progressValue = try root.findName("ProgressValue") as! NumberBox

                progressValue.valueChanged.addHandler { sender, _ in
                    // An emptied box reports NaN, which is not a valid value: put the box back to 0
                    guard let value = sender?.value, value.isFinite else {
                        sender?.value = 0
                        return
                    }
                    progressRing.value = value
                }
                // Options: ComboBox "Background color" (Transparent, LightGray)
                let backgroundComboBox: ComboBox = options.requireElement("BackgroundComboBox2")
                backgroundComboBox.selectionChanged.addHandler { sender, _ in
                    let color = (sender as! ComboBox).selectedIndex == 1 ? Colors.lightGray : Colors.transparent
                    progressRing.background = SolidColorBrush(color)
                }
                """,
            options: options,
            wire: { root in
                let root = root as! StackPanel
                let progressRing = try root.findName("ProgressRing2") as! ProgressRing
                let progressValue = try root.findName("ProgressValue") as! NumberBox

                progressValue.valueChanged.addHandler { sender, _ in
                    guard let value = sender?.value, value.isFinite else {
                        sender?.value = 0
                        return
                    }
                    progressRing.value = value
                }
                let backgroundComboBox: ComboBox = options.requireElement("BackgroundComboBox2")
                backgroundComboBox.selectionChanged.addHandler { sender, _ in
                    let color = (sender as! ComboBox).selectedIndex == 1 ? Colors.lightGray : Colors.transparent
                    progressRing.background = SolidColorBrush(color)
                }
            })
    }

    // 选项栏不进源码显示，经 requireXaml 加载。
    private static let indeterminateOptionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
            <ToggleSwitch Name="ProgressToggle" AutomationProperties.Name="Progress Options" Header="Progress Options" IsOn="True"
                          OffContent="Do work" OnContent="Working"/>
            <ComboBox Name="BackgroundComboBox1" Width="200" Header="Background color" PlaceholderText="Pick a color">
                <ComboBoxItem>Transparent</ComboBoxItem>
                <ComboBoxItem>LightGray</ComboBoxItem>
            </ComboBox>
        </StackPanel>
        """

    private static let determinateOptionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
            <ComboBox Name="BackgroundComboBox2" Width="200" Header="Background color" PlaceholderText="Pick a color">
                <ComboBoxItem>Transparent</ComboBoxItem>
                <ComboBoxItem>LightGray</ComboBoxItem>
            </ComboBox>
        </StackPanel>
        """
}
