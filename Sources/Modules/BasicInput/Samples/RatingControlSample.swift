import ControlsModule
import Foundation
import RsUI
import WinUI

/// RatingControl 的示例，对应上游 Samples/RatingControl/RatingControlPage.xaml。
enum RatingControlSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            simple(),
            placeholder(),
        ]
    }

    private static func simple() -> ControlExample {
        let output: TextBlock = App.context.requireXaml(
            withString: "<TextBlock xmlns=\"http://schemas.microsoft.com/winfx/2006/xaml/presentation\" FontWeight=\"Bold\"/>")
        let options: StackPanel = App.context.requireXaml(withString: optionsXAML)
        return ControlExample(
            header: tr("A simple RatingControl"),
            xaml: """
                <RatingControl
                    Name="Rating"
                    HorizontalAlignment="Left"
                    Caption="312 ratings"
                    IsClearEnabled="False"
                    IsReadOnly="False"/>
                """,
            swift: #"""
                let rating = try XamlReader.load(xaml) as! RatingControl
                let output = TextBlock()
                output.fontWeight = FontWeights.bold
                rating.valueChanged.addHandler { _, _ in
                    output.text = rating.value.formatted(.number)
                    rating.caption = "Your rating"
                }
                output.text = rating.value.formatted(.number)

                let clearEnabled = CheckBox()
                clearEnabled.content = "IsClearEnabled"
                clearEnabled.checked.addHandler { _, _ in rating.isClearEnabled = true }
                clearEnabled.unchecked.addHandler { _, _ in rating.isClearEnabled = false }
                """#,
            output: output,
            options: options,
            wire: { root in
                let rating = root as! RatingControl
                let showValue = { output.text = rating.value.formatted(.number) }
                rating.valueChanged.addHandler { _, _ in
                    showValue()
                    rating.caption = "Your rating"
                }
                showValue()
                let clearEnabled: CheckBox = options.requireElement("ClearEnabled")
                clearEnabled.checked.addHandler { _, _ in rating.isClearEnabled = true }
                clearEnabled.unchecked.addHandler { _, _ in rating.isClearEnabled = false }
                let readOnly: CheckBox = options.requireElement("ReadOnly")
                readOnly.checked.addHandler { _, _ in rating.isReadOnly = true }
                readOnly.unchecked.addHandler { _, _ in rating.isReadOnly = false }
            })
    }

    /// 上游把 PlaceholderValue 和选项栏里的滑块双向绑定；用户评分改的是 Value 不是占位值，所以只需滑块到占位值这一向。
    private static func placeholder() -> ControlExample {
        let slider = Slider()
        slider.header = "PlaceholderValue"
        slider.maximum = 5
        slider.smallChange = 0.5
        slider.stepFrequency = 0.5
        slider.isFocusEngagementEnabled = false
        slider.value = 3.5
        return ControlExample(
            header: tr("PlaceholderValue of RatingControl"),
            xaml: """
                <RatingControl
                    Name="PlaceholderRating"
                    HorizontalAlignment="Left"
                    VerticalAlignment="Top"
                    PlaceholderValue="3.5"
                    AutomationProperties.Name="RatingControl with placeholder"/>
                """,
            swift: #"""
                let rating = try XamlReader.load(xaml) as! RatingControl
                rating.placeholderValue = 3.5

                let slider = Slider()
                slider.header = "PlaceholderValue"
                slider.maximum = 5
                slider.smallChange = 0.5
                slider.stepFrequency = 0.5
                slider.value = 3.5
                slider.valueChanged.addHandler { _, _ in
                    rating.placeholderValue = slider.value
                }
                """#,
            options: slider,
            wire: { root in
                let rating = root as! RatingControl
                rating.placeholderValue = slider.value
                slider.valueChanged.addHandler { _, _ in
                    rating.placeholderValue = slider.value
                }
            })
    }

    // 选项栏不进源码显示，经 requireXaml 加载。
    private static let optionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Width="220">
            <CheckBox Name="ClearEnabled" Content="IsClearEnabled"/>
            <TextBlock Text="Swipe left or click again to clear your rating." TextWrapping="WrapWholeWords"/>
            <CheckBox Name="ReadOnly" Margin="0,12,0,0" Content="IsReadOnly"/>
        </StackPanel>
        """
}
