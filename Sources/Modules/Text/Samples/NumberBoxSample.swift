import ControlsModule
import RsUI
import UWP
import WinUI

/// NumberBox 的示例，对应上游 Samples/NumberBox/NumberBoxPage.xaml。
enum NumberBoxSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            evaluatesExpressions(),
            spinButton(),
            formatted(),
        ]
    }

    private static func evaluatesExpressions() -> ControlExample {
        ControlExample(
            header: tr("A NumberBox that evaluates expressions."),
            xaml: """
                <NumberBox AcceptsExpression="True" Header="Enter an expression:" PlaceholderText="1 + 2^2" Value="NaN"/>
                """)
    }

    /// SpinButtonPlacementMode="Inline" 是选项栏的初始值，同上游展示的示例文本（它经替换显示选中的选项）：XamlReader 加载选项栏时
    /// 处理器还没挂上，标记里的选中到不了示例。
    private static func spinButton() -> ControlExample {
        let options: RadioButtons = App.context.requireXaml(withString: spinButtonOptionsXAML)
        return ControlExample(
            header: tr("A NumberBox with a spin button."),
            xaml: """
                <NumberBox Name="NumberBoxSpinButtonPlacementExample" VerticalAlignment="Top" AutomationProperties.Name="NumberBox with spin button"
                           Header="Enter an integer:" LargeChange="100" SmallChange="10" SpinButtonPlacementMode="Inline" Value="10"/>
                """,
            swift: """
                let numberBox = try XamlReader.load(xaml) as! NumberBox

                // Options: RadioButtons "SpinButton placement" (Inline, Compact)
                options.selectionChanged.addHandler { sender, _ in
                    numberBox.spinButtonPlacementMode = (sender as? RadioButtons)?.selectedIndex == 1 ? .compact : .inline
                }
                """,
            options: options,
            wire: { root in
                let numberBox = root as! NumberBox

                options.selectionChanged.addHandler { sender, _ in
                    numberBox.spinButtonPlacementMode = (sender as? RadioButtons)?.selectedIndex == 1 ? .compact : .inline
                }
            })
    }

    private static func formatted() -> ControlExample {
        ControlExample(
            header: tr("A formatted NumberBox that rounds to the nearest 0.25."),
            xaml: """
                <NumberBox Name="FormattedNumberBox" Header="Enter a dollar amount:" PlaceholderText="0.00"/>
                """,
            swift: """
                let formattedNumberBox = try XamlReader.load(xaml) as! NumberBox

                let rounder = IncrementNumberRounder()
                rounder.increment = 0.25
                rounder.roundingAlgorithm = .roundHalfUp
                let formatter = DecimalFormatter()
                formatter.integerDigits = 1
                formatter.fractionDigits = 2
                formatter.numberRounder = rounder
                formattedNumberBox.numberFormatter = formatter
                """,
            wire: { root in
                let formattedNumberBox = root as! NumberBox

                let rounder = IncrementNumberRounder()
                rounder.increment = 0.25
                rounder.roundingAlgorithm = .roundHalfUp
                let formatter = DecimalFormatter()
                formatter.integerDigits = 1
                formatter.fractionDigits = 2
                formatter.numberRounder = rounder
                formattedNumberBox.numberFormatter = formatter
            })
    }

    // 选项栏不进源码显示，经 requireXaml 加载。
    private static let spinButtonOptionsXAML = """
        <RadioButtons xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Header="SpinButton placement">
            <RadioButton Content="Inline" IsChecked="True"/>
            <RadioButton Content="Compact"/>
        </RadioButtons>
        """
}
