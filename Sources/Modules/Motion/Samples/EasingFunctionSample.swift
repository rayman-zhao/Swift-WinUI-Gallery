import ControlsModule
import RsUI
import WinUI
import WindowsFoundation

/// EasingFunction 的示例，对应上游 Samples/EasingFunction/EasingFunctionPage.xaml。上游把 Storyboard 写在示例的 Resources 里，
/// 这里相同（XamlReader 加载后用 Resources.Lookup 取出）；上游用 x:Bind 把 NumberBox 的值连到 Exponent 上，这里在事件里赋值。
/// 开头这段上游写 Style="{ThemeResource BodyRichTextBlockStyle}"，这里展开成等价的属性：启动时直接恢复到本页的话，XamlReader 第一次取
/// 这个主题样式拿到的不是可赋值的样式（Failed to assign to property Style），当场崩溃。RichTextBlock 的样式全应用只有这里用；TextBlock 系列
/// 被外壳的元素引用着，不受影响。
/// TODO: 上游（microsoft-ui-xaml）修复后改回 Style 写法。
enum EasingFunctionSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            ControlExample(
                header: "",
                xaml: """
                    <RichTextBlock TextWrapping="Wrap" TextTrimming="CharacterEllipsis">
                        <Paragraph>- Use the Standard easing function for animating general property changes.</Paragraph>
                        <Paragraph>- Use the Accelerate easing function to animate objects that are exiting the scene.</Paragraph>
                        <Paragraph>- Use the Decelerate easing function for animating objects that are entering the scene.</Paragraph>
                    </RichTextBlock>
                    """),
            standard(),
            accelerate(),
            decelerate(),
            other(),
        ]
    }

    private static func standard() -> ControlExample {
        ControlExample(
            header: tr("Standard Easing Function"),
            xaml: rectangleXAML(
                easing: "CircleEase EasingMode=\"EaseInOut\"",
                buttonName: "Standard Easing Function"),
            swift: """
                let root = try XamlReader.load(xaml) as! Grid
                let storyboard = root.resources.lookup("Storyboard") as! Storyboard
                let animation = storyboard.children[0] as! DoubleAnimation
                let translation = try root.findName("Translation") as! TranslateTransform

                let animate = try root.findName("Animate") as! Button
                animate.click.addHandler { _, _ in
                    // Animate from wherever the rectangle is to the other side
                    animation.from = translation.x
                    animation.to = translation.x > 0 ? 0 : 200
                    try? storyboard.begin()
                }
                """,
            wire: { root in
                let storyboard = root.resources.lookup("Storyboard") as! Storyboard
                let animation = storyboard.children[0] as! DoubleAnimation
                let translation = try root.findName("Translation") as! TranslateTransform
                let animate = try root.findName("Animate") as! Button
                animate.click.addHandler { _, _ in
                    toggleLocation(animation, of: translation, in: storyboard)
                }
                revealFocusedControl(root)
            })
    }

    private static func accelerate() -> ControlExample {
        let exponent: NumberBox = App.context.requireXaml(
            withString: exponentOptionsXAML(name: "Accelerate", value: 4.5))
        return ControlExample(
            header: tr("Accelerate Easing Function"),
            xaml: rectangleXAML(
                easing: "ExponentialEase EasingMode=\"EaseIn\" Exponent=\"4.5\"",
                duration: "0:0:0.15", buttonName: "Accelerate Easing Function"),
            swift: """
                let root = try XamlReader.load(xaml) as! Grid
                let storyboard = root.resources.lookup("Storyboard") as! Storyboard
                let animation = storyboard.children[0] as! DoubleAnimation
                let easing = animation.easingFunction as! ExponentialEase
                let translation = try root.findName("Translation") as! TranslateTransform

                let exponent = NumberBox()
                exponent.header = "Exponent"
                exponent.value = 4.5
                exponent.valueChanged.addHandler { sender, _ in
                    // An emptied NumberBox reports NaN, which is not a valid Exponent
                    if let value = sender?.value, value.isFinite { easing.exponent = value }
                }

                let animate = try root.findName("Animate") as! Button
                animate.click.addHandler { _, _ in
                    animation.from = translation.x
                    animation.to = translation.x > 0 ? 0 : 200
                    try? storyboard.begin()
                }
                """,
            options: exponent,
            wire: { root in
                let storyboard = root.resources.lookup("Storyboard") as! Storyboard
                let animation = storyboard.children[0] as! DoubleAnimation
                let easing = animation.easingFunction as! ExponentialEase
                let translation = try root.findName("Translation") as! TranslateTransform
                exponent.valueChanged.addHandler { sender, _ in
                    if let value = sender?.value, value.isFinite { easing.exponent = value }
                }
                let animate = try root.findName("Animate") as! Button
                animate.click.addHandler { _, _ in
                    toggleLocation(animation, of: translation, in: storyboard)
                }
                revealFocusedControl(root)
            })
    }

    private static func decelerate() -> ControlExample {
        let exponent: NumberBox = App.context.requireXaml(
            withString: exponentOptionsXAML(name: "Decelerate", value: 7))
        return ControlExample(
            header: tr("Decelerate Easing Function"),
            xaml: rectangleXAML(
                easing: "ExponentialEase EasingMode=\"EaseOut\" Exponent=\"7\"",
                duration: "0:0:0.3", buttonName: "Decelerate Easing Function"),
            swift: """
                let root = try XamlReader.load(xaml) as! Grid
                let storyboard = root.resources.lookup("Storyboard") as! Storyboard
                let animation = storyboard.children[0] as! DoubleAnimation
                let easing = animation.easingFunction as! ExponentialEase
                let translation = try root.findName("Translation") as! TranslateTransform

                let exponent = NumberBox()
                exponent.header = "Exponent"
                exponent.value = 7
                exponent.valueChanged.addHandler { sender, _ in
                    // An emptied NumberBox reports NaN, which is not a valid Exponent
                    if let value = sender?.value, value.isFinite { easing.exponent = value }
                }

                let animate = try root.findName("Animate") as! Button
                animate.click.addHandler { _, _ in
                    animation.from = translation.x
                    animation.to = translation.x > 0 ? 0 : 200
                    try? storyboard.begin()
                }
                """,
            options: exponent,
            wire: { root in
                let storyboard = root.resources.lookup("Storyboard") as! Storyboard
                let animation = storyboard.children[0] as! DoubleAnimation
                let easing = animation.easingFunction as! ExponentialEase
                let translation = try root.findName("Translation") as! TranslateTransform
                exponent.valueChanged.addHandler { sender, _ in
                    if let value = sender?.value, value.isFinite { easing.exponent = value }
                }
                let animate = try root.findName("Animate") as! Button
                animate.click.addHandler { _, _ in
                    toggleLocation(animation, of: translation, in: storyboard)
                }
                revealFocusedControl(root)
            })
    }

    private static func other() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: otherOptionsXAML)
        return ControlExample(
            header: tr("Other XAML Easing Functions"),
            xaml: rectangleXAML(easing: nil, buttonName: "an Easing Function"),
            swift: """
                let root = try XamlReader.load(xaml) as! Grid
                let storyboard = root.resources.lookup("Storyboard") as! Storyboard
                let animation = storyboard.children[0] as! DoubleAnimation
                let translation = try root.findName("Translation") as! TranslateTransform

                let easingComboBox = ComboBox()
                let easingNames = ["BackEase", "BounceEase", "CircleEase", "CubicEase", "ElasticEase", "ExponentialEase",
                                   "PowerEase", "QuadraticEase", "QuarticEase", "QuinticEase", "SineEase"]
                easingComboBox.itemsSource = items(easingNames)
                easingComboBox.selectedIndex = 0
                let easingFunctions: [EasingFunctionBase] = [BackEase(), BounceEase(), CircleEase(), CubicEase(), ElasticEase(),
                                                             ExponentialEase(), PowerEase(), QuadraticEase(), QuarticEase(),
                                                             QuinticEase(), SineEase()]
                let easingModes: [EasingMode] = [.easeOut, .easeIn, .easeInOut]

                let easingMode = RadioButtons()
                for name in ["EaseOut", "EaseIn", "EaseInOut"] {
                    let button = RadioButton()
                    button.content = name
                    easingMode.items.append(button)
                }
                easingMode.selectedIndex = 0

                let animate = try root.findName("Animate") as! Button
                animate.click.addHandler { _, _ in
                    let easingFunction = easingFunctions[Int(easingComboBox.selectedIndex)]
                    easingFunction.easingMode = easingModes[Int(easingMode.selectedIndex)]
                    animation.easingFunction = easingFunction

                    animation.from = translation.x
                    animation.to = translation.x > 0 ? 0 : 200
                    try? storyboard.begin()
                }
                """,
            options: options,
            wire: { root in
                let storyboard = root.resources.lookup("Storyboard") as! Storyboard
                let animation = storyboard.children[0] as! DoubleAnimation
                let translation = try root.findName("Translation") as! TranslateTransform
                let easingComboBox: ComboBox = options.requireElement("EasingComboBox")
                let easingMode: RadioButtons = options.requireElement("EasingMode")
                easingComboBox.itemsSource = items(easingNames)
                easingComboBox.selectedIndex = 0

                let animate = try root.findName("Animate") as! Button
                animate.click.addHandler { _, _ in
                    // A click on a RadioButtons child raises SelectionChanged once with -1 before the new selection
                    let modeIndex = Int(easingMode.selectedIndex)
                    guard easingComboBox.selectedIndex >= 0, easingModes.indices.contains(modeIndex)
                    else { return }
                    let easingFunction = easingFunctions[Int(easingComboBox.selectedIndex)]
                    easingFunction.easingMode = easingModes[modeIndex]
                    animation.easingFunction = easingFunction
                    toggleLocation(animation, of: translation, in: storyboard)
                }
                revealFocusedControl(root)
            })
    }

    /// 上游的 Button1_Click 到 Button4_Click：从矩形现在的位置动画到另一侧。
    private static func toggleLocation(
        _ animation: DoubleAnimation, of translation: TranslateTransform, in storyboard: Storyboard
    ) {
        animation.from = translation.x
        animation.to = translation.x > 0 ? 0 : 200
        try? storyboard.begin()
    }

    /// 上游在 Page.GotFocus 里把键盘聚焦的控件滚进视口，焦点不被页面的滚动区遮住（MAS 2.4.11 Focus Not Obscured）；这里挂在各示例的根元素上。
    private static func revealFocusedControl(_ root: FrameworkElement) {
        root.gotFocus.addHandler { _, args in
            guard let control = args?.originalSource as? Control, control.focusState != .pointer
            else { return }
            try? control.startBringIntoView()
        }
    }

    /// 上游的 EasingFunctions 列表，下标与 easingFunctions 一一对应。
    private static let easingNames = [
        "BackEase", "BounceEase", "CircleEase", "CubicEase", "ElasticEase", "ExponentialEase",
        "PowerEase", "QuadraticEase", "QuarticEase", "QuinticEase", "SineEase",
    ]

    private static let easingFunctions: [EasingFunctionBase] = [
        BackEase(), BounceEase(), CircleEase(), CubicEase(), ElasticEase(),
        ExponentialEase(), PowerEase(), QuadraticEase(), QuarticEase(),
        QuinticEase(), SineEase(),
    ]

    private static let easingModes: [EasingMode] = [.easeOut, .easeIn, .easeInOut]

    private static func exponentOptionsXAML(name: String, value: Double) -> String {
        """
        <NumberBox xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                   AutomationProperties.Name="\(name) easing exponent" Header="Exponent" Value="\(value)"/>
        """
    }

    private static let otherOptionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
            <ComboBox Name="EasingComboBox" AutomationProperties.Name="Easing type" SelectedIndex="0"/>
            <RadioButtons Name="EasingMode" SelectedIndex="0">
                <RadioButton Content="EaseOut" GroupName="EasingMode" IsChecked="True"/>
                <RadioButton Content="EaseIn" GroupName="EasingMode"/>
                <RadioButton Content="EaseInOut" GroupName="EasingMode"/>
            </RadioButtons>
        </StackPanel>
        """

    /// 四个示例同一种布局：Animate 按钮加一个水平平移的矩形，Storyboard 放在 Resources 里；只有缓动函数、时长和按钮的无障碍名称不同。
    private static func rectangleXAML(
        easing: String?, duration: String = "0:0:0.5", buttonName: String
    ) -> String {
        let easingFunction =
            easing.map {
                "\n                                <DoubleAnimation.EasingFunction>\n                                    <\($0)/>\n                                </DoubleAnimation.EasingFunction>"
            } ?? ""
        return """
            <Grid xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
                <Grid.Resources>
                    <Storyboard x:Key="Storyboard">
                        <DoubleAnimation
                            Storyboard.TargetName="Translation"
                            Storyboard.TargetProperty="X"
                            Duration="\(duration)">\(easingFunction)
                        </DoubleAnimation>
                    </Storyboard>
                </Grid.Resources>
                <Grid.ColumnDefinitions>
                    <ColumnDefinition Width="Auto"/>
                    <ColumnDefinition Width="*" MinWidth="300"/>
                </Grid.ColumnDefinitions>
                <Button
                    Name="Animate"
                    AutomationProperties.Name="Animate rectangle using \(buttonName)"
                    Content="Animate"/>
                <Rectangle
                    Grid.Column="1"
                    Width="50"
                    Height="50"
                    Fill="{ThemeResource SystemAccentColor}">
                    <Rectangle.RenderTransform>
                        <TranslateTransform Name="Translation"/>
                    </Rectangle.RenderTransform>
                </Rectangle>
            </Grid>
            """
    }
}
