import ControlsModule
import RsUI
import UWP
import WinUI

/// ColorPicker 的示例，对应上游 Samples/ColorPicker/ColorPickerPage.xaml；选项栏同上游，是七个开关、
/// 频谱形状的选择和一块预览。上游靠 x:Bind 把开关接到属性上，这里在代码里接。
enum ColorPickerSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            properties()
        ]
    }

    private static func properties() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: optionsXAML)
        return ControlExample(
            header: tr("ColorPicker Properties."),
            xaml: """
                <ColorPicker
                    Name="Picker"
                    IsMoreButtonVisible="False"
                    IsColorSliderVisible="True"
                    IsColorChannelTextInputVisible="True"
                    IsHexInputVisible="True"
                    IsAlphaEnabled="False"
                    IsAlphaSliderVisible="True"
                    IsAlphaTextInputVisible="True"
                    ColorSpectrumShape="Box"/>
                """,
            swift: #"""
                let picker = try XamlReader.load(xaml) as! ColorPicker

                let colorSlider = CheckBox()
                colorSlider.content = "IsColorSliderVisible"
                colorSlider.isChecked = true
                colorSlider.checked.addHandler { _, _ in picker.isColorSliderVisible = true }
                colorSlider.unchecked.addHandler { _, _ in picker.isColorSliderVisible = false }

                let shape = RadioButtons()
                shape.header = "Colorspectrum shape"
                let box = RadioButton()
                box.content = "Box"
                shape.items.append(box)
                let ring = RadioButton()
                ring.content = "Ring"
                shape.items.append(ring)
                shape.selectedIndex = 0
                shape.selectionChanged.addHandler { _, _ in
                    picker.colorSpectrumShape = shape.selectedIndex == 0 ? .box : .ring
                }

                let previewRect = Rectangle()
                picker.colorChanged.addHandler { _, _ in
                    previewRect.fill = SolidColorBrush(picker.color)
                }
                """#,
            options: options,
            wire: { root in
                let picker = root as! ColorPicker
                let alphaSlider: CheckBox = options.requireElement("AlphaSlider")
                let alphaTextInput: CheckBox = options.requireElement("AlphaTextInput")
                let toggles: [(CheckBox, (Bool) -> Void)] = [
                    (options.requireElement("MoreButton"), { picker.isMoreButtonVisible = $0 }),
                    (options.requireElement("ColorSlider"), { picker.isColorSliderVisible = $0 }),
                    (options.requireElement("ColorChannelInput"), { picker.isColorChannelTextInputVisible = $0 }),
                    (options.requireElement("HexInput"), { picker.isHexInputVisible = $0 }),
                    (
                        options.requireElement("Alpha"),
                        { on in
                            picker.isAlphaEnabled = on
                            alphaSlider.isEnabled = on
                            alphaTextInput.isEnabled = on
                        }
                    ),
                    (alphaSlider, { picker.isAlphaSliderVisible = $0 }),
                    (alphaTextInput, { picker.isAlphaTextInputVisible = $0 }),
                ]
                for (box, apply) in toggles {
                    apply(box.isChecked == true)
                    box.checked.addHandler { _, _ in apply(true) }
                    box.unchecked.addHandler { _, _ in apply(false) }
                }

                let shape: RadioButtons = options.requireElement("Shape")
                shape.selectionChanged.addHandler { _, _ in
                    picker.colorSpectrumShape = shape.selectedIndex == 0 ? .box : .ring
                }
                let preview: Rectangle = options.requireElement("PreviewRect")
                let showColor = { preview.fill = SolidColorBrush(picker.color) }
                picker.colorChanged.addHandler { _, _ in showColor() }
                showColor()
            })
    }

    // 选项栏不进源码显示，经 requireXaml 加载。
    private static let optionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Width="250" Margin="0,-5,0,0">
            <CheckBox Name="MoreButton" Content="IsMoreButtonVisible"/>
            <CheckBox Name="ColorSlider" Content="IsColorSliderVisible" IsChecked="True"/>
            <CheckBox Name="ColorChannelInput" Content="IsColorChannelTextInputVisible" IsChecked="True"/>
            <CheckBox Name="HexInput" Content="IsHexInputVisible" IsChecked="True"/>
            <CheckBox Name="Alpha" Content="Alpha Enabled"/>
            <CheckBox Name="AlphaSlider" Content="IsAlphaSliderVisible" IsChecked="True"/>
            <CheckBox Name="AlphaTextInput" Content="IsAlphaTextInputVisible" IsChecked="True"/>
            <RadioButtons Name="Shape" Header="Colorspectrum shape" SelectedIndex="0">
                <RadioButton Content="Box"/>
                <RadioButton Content="Ring"/>
            </RadioButtons>
            <StackPanel Margin="0,12,0,0">
                <TextBlock Text="ColorPicker applied on a Rectangle"/>
                <Rectangle Name="PreviewRect" Height="100" Margin="0,12,0,0"
                           Stroke="{ThemeResource TextControlBorderBrush}" StrokeThickness="1"/>
            </StackPanel>
        </StackPanel>
        """
}
