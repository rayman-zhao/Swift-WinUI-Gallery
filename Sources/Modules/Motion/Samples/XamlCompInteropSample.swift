import ControlsModule
import RsUI
import WinUI
import WindowsFoundation

/// 动画互操作的示例，对应上游 Samples/XamlCompInterop/XamlCompInteropPage.xaml。
/// 上游前三个示例共用同一个弹簧动画（阻尼比和周期取自第一个示例的选项），这里每个示例各自建一个，
/// 后两个的阻尼比、周期固定为第一个示例的默认值；上游第四个示例用同一个表达式动画对象依次启动三个按钮，
/// 这里每个按钮一个。挂在元素自身事件上的处理器从 sender 取元素，不捕获它，否则成引用环。
enum XamlCompInteropSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            naturalMotion(),
            expression(),
            stackedButtons(),
            actualSize(),
            actualOffset(),
        ]
    }

    private static func naturalMotion() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(
            withString: """
                <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
                    <RadioButtons Name="DampingRatio" Header="Damping Ratio" SelectedIndex="2">
                        <RadioButton Content="0.2" GroupName="DampingRatio"/>
                        <RadioButton Content="0.4" GroupName="DampingRatio"/>
                        <RadioButton Content="0.6" GroupName="DampingRatio" IsChecked="True"/>
                        <RadioButton Content="0.8" GroupName="DampingRatio"/>
                    </RadioButtons>
                    <Slider
                        Name="Period"
                        Header="Period (in ms)"
                        Maximum="200"
                        Minimum="25"
                        StepFrequency="25"
                        TickFrequency="25"
                        Value="50"/>
                </StackPanel>
                """)
        return ControlExample(
            header: tr("Use a natural motion composition animation on a UIElement"),
            xaml: """
                <StackPanel VerticalAlignment="Stretch">
                    <TextBlock
                        Margin="0,0,0,12"
                        Style="{ThemeResource BodyTextBlockStyle}"
                        Text="Hover over the button to animate its scale."/>
                    <Button
                        Name="Item"
                        Width="100"
                        Height="50"
                        Content="Item"/>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let item = try root.findName("Item") as! Button
                // Options: RadioButtons "Damping Ratio" (0.2 / 0.4 / 0.6 / 0.8) and Slider "Period (in ms)" (25 to 200)

                let springAnimation = try CompositionTarget.getCompositorForCurrentThread().createSpringVector3Animation()
                springAnimation.target = "Scale"

                let createOrUpdateSpringAnimation = { (finalValue: Float) in
                    springAnimation.finalValue = Vector3(x: finalValue, y: finalValue, z: finalValue)
                    springAnimation.dampingRatio = Float(dampingRatios[Int(dampingRatio.selectedIndex)])
                    springAnimation.period = TimeSpan(duration: Int64(period.value) * 10_000)
                }
                let element_PointerEntered = { (element: UIElement) in
                    // Scale up to 1.5
                    createOrUpdateSpringAnimation(1.5)
                    try? element.startAnimation(springAnimation)
                }
                let element_PointerExited = { (element: UIElement) in
                    // Scale back down to 1.0
                    createOrUpdateSpringAnimation(1)
                    try? element.startAnimation(springAnimation)
                }
                item.pointerEntered.addHandler { sender, _ in element_PointerEntered(sender as! UIElement) }
                item.pointerExited.addHandler { sender, _ in element_PointerExited(sender as! UIElement) }
                """,
            options: options,
            wire: { root in
                let item: Button = root.requireElement("Item")
                let dampingRatio: RadioButtons = options.requireElement("DampingRatio")
                let period: Slider = options.requireElement("Period")
                guard
                    let spring = try? CompositionTarget.getCompositorForCurrentThread()?.createSpringVector3Animation()
                else { return }
                spring.target = "Scale"
                let scaleTo = { (element: UIElement, scale: Float) in
                    spring.finalValue = Vector3(x: scale, y: scale, z: scale)
                    // 未选中时用 0.6，同上游的默认值
                    let index = Int(dampingRatio.selectedIndex)
                    spring.dampingRatio = dampingRatios.indices.contains(index) ? dampingRatios[index] : 0.6
                    spring.period = TimeSpan(duration: Int64(period.value) * 10_000)
                    try? element.startAnimation(spring)
                }
                wireHover(root.requireElement("Item"), scaleTo: scaleTo)
            })
    }

    private static func expression() -> ControlExample {
        ControlExample(
            header: tr("ExpressionAnimation on an Ellipse element"),
            xaml: """
                <StackPanel Height="200">
                    <TextBlock
                        Style="{ThemeResource BodyTextBlockStyle}"
                        Text="Hover over the square to animate its scale. Notice that the ellipse also animates."/>
                    <TextBlock Margin="0,0,0,12" Text="The scale of the circle is inversely related to the scale of the square."/>
                    <Grid VerticalAlignment="Top" ColumnDefinitions="*,*">
                        <Rectangle
                            Name="Rectangle"
                            Width="50"
                            Height="50"
                            Fill="{ThemeResource SystemAccentColor}"/>
                        <Ellipse
                            Name="Ellipse"
                            Grid.Column="1"
                            Width="50"
                            Height="50"
                            Margin="55,0"
                            Fill="{ThemeResource SystemAccentColor}"/>
                    </Grid>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let rectangle = try root.findName("Rectangle") as! Rectangle
                let ellipse = try root.findName("Ellipse") as! Ellipse

                let compositor = try CompositionTarget.getCompositorForCurrentThread()
                let springAnimation = try compositor.createSpringVector3Animation()
                springAnimation.target = "Scale"
                springAnimation.dampingRatio = 0.6
                springAnimation.period = TimeSpan(duration: 500_000)   // 50 ms

                // The rectangle scales up and down with the same element_PointerEntered / Exited as the prior sample
                let element_PointerEntered = { (element: UIElement) in
                    springAnimation.finalValue = Vector3(x: 1.5, y: 1.5, z: 1.5)
                    try? element.startAnimation(springAnimation)
                }
                let element_PointerExited = { (element: UIElement) in
                    springAnimation.finalValue = Vector3(x: 1, y: 1, z: 1)
                    try? element.startAnimation(springAnimation)
                }
                rectangle.pointerEntered.addHandler { sender, _ in element_PointerEntered(sender as! UIElement) }
                rectangle.pointerExited.addHandler { sender, _ in element_PointerExited(sender as! UIElement) }

                // Set up the relationship between the rectangle and the ellipse.
                let expressionAnim = try compositor.createExpressionAnimation()
                // The ellipse's scale is inversely proportional to the rectangle's scale
                expressionAnim.expression = "Vector3(1/scaleElement.Scale.X, 1/scaleElement.Scale.Y, 1)"
                expressionAnim.target = "Scale"
                // Use SetExpressionReferenceParameter to alias a UIElement into the expression string
                try expressionAnim.setExpressionReferenceParameter("scaleElement", rectangle)
                // Start the animation on the ellipse
                try ellipse.startAnimation(expressionAnim)
                """,
            wire: { root in
                let rectangle: Rectangle = root.requireElement("Rectangle")
                let ellipse: Ellipse = root.requireElement("Ellipse")
                guard
                    let compositor = try? CompositionTarget.getCompositorForCurrentThread(),
                    let spring = try? compositor.createSpringVector3Animation(),
                    let expression = try? compositor.createExpressionAnimation()
                else { return }
                spring.target = "Scale"
                // 上游这里共用第一个示例的弹簧动画，阻尼比和周期来自它的选项；没有选项时取它的默认值。
                spring.dampingRatio = 0.6
                spring.period = defaultPeriod
                let scaleTo = { (element: UIElement, scale: Float) in
                    spring.finalValue = Vector3(x: scale, y: scale, z: scale)
                    try? element.startAnimation(spring)
                }
                wireHover(rectangle, scaleTo: scaleTo)

                expression.expression = "Vector3(1/scaleElement.Scale.X, 1/scaleElement.Scale.Y, 1)"
                expression.target = "Scale"
                try? expression.setExpressionReferenceParameter("scaleElement", rectangle)
                try? ellipse.startAnimation(expression)
            })
    }

    private static func stackedButtons() -> ControlExample {
        ControlExample(
            header: tr("Driving several related animations together using ExpressionAnimation"),
            xaml: """
                <StackPanel Margin="0,0,0,50">
                    <TextBlock
                        Style="{ThemeResource BodyTextBlockStyle}"
                        Text="Hover over any button to animate its scale. Notice that the other buttons move out of the way."/>
                    <TextBlock Margin="0,0,0,12" Text="Each button animates as a function of the previous button's scale and translation."/>
                    <Button Name="Item1" Width="100" Height="50" Margin="5" Content="Item 1"/>
                    <Button Name="Item2" Width="100" Height="50" Margin="5" Content="Item 2"/>
                    <Button Name="Item3" Width="100" Height="50" Margin="5" Content="Item 3"/>
                    <Button Name="Item4" Width="100" Height="50" Margin="5" Content="Item 4"/>
                </StackPanel>
                """,
            swift: #"""
                let root = try XamlReader.load(xaml) as! StackPanel

                let compositor = try CompositionTarget.getCompositorForCurrentThread()
                // Each of the buttons scales up and down using the same element_PointerEntered / Exited as the prior samples
                let springAnimation = try compositor.createSpringVector3Animation()
                springAnimation.target = "Scale"
                springAnimation.dampingRatio = 0.6
                springAnimation.period = TimeSpan(duration: 500_000)   // 50 ms

                let element_PointerEntered = { (element: UIElement) in
                    springAnimation.finalValue = Vector3(x: 1.5, y: 1.5, z: 1.5)
                    try? element.startAnimation(springAnimation)
                }
                let element_PointerExited = { (element: UIElement) in
                    springAnimation.finalValue = Vector3(x: 1, y: 1, z: 1)
                    try? element.startAnimation(springAnimation)
                }

                // Animate the translation of each button relative to the scale and translation of the button above.
                var above: Button?
                for index in 1...4 {
                    let button = try root.findName("Item\(index)") as! Button
                    if let above {
                        let anim = try compositor.createExpressionAnimation()
                        anim.expression = "(above.Scale.Y - 1) * 50 + above.Translation.Y % (50 * index)"
                        anim.target = "Translation.Y"
                        try anim.setExpressionReferenceParameter("above", above)
                        try anim.setScalarParameter("index", Float(index - 1))
                        try button.startAnimation(anim)
                    }
                    button.pointerEntered.addHandler { sender, _ in element_PointerEntered(sender as! UIElement) }
                    button.pointerExited.addHandler { sender, _ in element_PointerExited(sender as! UIElement) }
                    above = button
                }
                """#,
            wire: { root in
                guard
                    let compositor = try? CompositionTarget.getCompositorForCurrentThread(),
                    let spring = try? compositor.createSpringVector3Animation()
                else { return }
                spring.target = "Scale"
                // 同第二个示例：弹簧动画的参数取第一个示例的默认值。
                spring.dampingRatio = 0.6
                spring.period = defaultPeriod
                let scaleTo = { (element: UIElement, scale: Float) in
                    spring.finalValue = Vector3(x: scale, y: scale, z: scale)
                    try? element.startAnimation(spring)
                }
                var above: Button?
                for index in 1...4 {
                    let button: Button = root.requireElement("Item\(index)")
                    if let above, let anim = try? compositor.createExpressionAnimation() {
                        anim.expression = "(above.Scale.Y - 1) * 50 + above.Translation.Y % (50 * index)"
                        anim.target = "Translation.Y"
                        try? anim.setExpressionReferenceParameter("above", above)
                        try? anim.setScalarParameter("index", Float(index - 1))
                        try? button.startAnimation(anim)
                    }
                    wireHover(button, scaleTo: scaleTo)
                    above = button
                }
            })
    }

    private static func actualSize() -> ControlExample {
        let options: Slider = App.context.requireXaml(
            withString: """
                <Slider xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                        MinWidth="150" Header="Change radius" Maximum="400" Minimum="200"/>
                """)
        return ControlExample(
            header: tr("Reference ActualSize in ExpressionAnimations to make novel layouts based on size"),
            xaml: """
                <Grid
                    Name="LayoutPanel"
                    Width="200"
                    Height="200"
                    Margin="12"/>
                """,
            swift: #"""
                let root = try XamlReader.load(xaml) as! Grid
                let layoutPanel = root
                // Option: Slider "Change radius" (200 to 400)

                // We will lay out some buttons in a circle.
                // The formulas we will use are:
                //   X = radius * cos(theta) + xOffset
                //   Y = radius * sin(theta) + yOffset
                //   radius = 1/2 the width and height of the parent container
                //   theta = the angle for each element. The starting value of theta depends on both the number of elements and the relative index of each element.
                //   xOffset = The starting horizontal offset for the element.
                //   yOffset = The starting vertical offset for the element.

                let radius = "(source.ActualSize.X / 2)" // Since the layout is a circle, width and height are equivalent meaning we could use X or Y. We'll use X.
                let theta = ".02 * " + radius + " + ((2 * Pi)/total)*index" // The first value is the rate of angular change based on radius. The last value spaces the buttons equally.
                let xOffset = radius // We offset x by radius because the buttons naturally layout along the left edge. We need to move them to center of the circle first.
                let yOffset = "0" // We don't need to offset y because the buttons naturally layout vertically centered.

                // We combine X, Y, and Z subchannels into a single animation because we can only start a single animation on Translation.
                let expression = "Vector3(\(radius)*cos(\(theta))+\(xOffset), \(radius)*sin(\(theta))+\(yOffset),0)"

                let compositor = try CompositionTarget.getCompositorForCurrentThread()
                let totalElements = 8
                for i in 0..<totalElements {
                    let element = Button()
                    element.content = "Button"
                    AutomationProperties.setName(element, "Button \(i)")
                    layoutPanel.children.append(element)

                    let anim = try compositor.createExpressionAnimation()
                    anim.expression = expression
                    try anim.setScalarParameter("index", Float(i + 1))
                    try anim.setScalarParameter("total", Float(totalElements))
                    anim.target = "Translation"
                    try anim.setExpressionReferenceParameter("source", layoutPanel)
                    try element.startAnimation(anim)
                }

                // "Change radius": the expression follows the panel's ActualSize
                radiusSlider.valueChanged.addHandler { sender, _ in
                    let value = (sender as! Slider).value
                    layoutPanel.width = value
                    layoutPanel.height = value
                }
                """#,
            options: options,
            wire: { root in
                let layoutPanel = root as! Grid
                guard let compositor = try? CompositionTarget.getCompositorForCurrentThread() else { return }
                let radius = "(source.ActualSize.X / 2)"
                let theta = ".02 * \(radius) + ((2 * Pi)/total)*index"
                let expression = "Vector3(\(radius)*cos(\(theta))+\(radius), \(radius)*sin(\(theta))+0,0)"
                let totalElements = 8
                for i in 0..<totalElements {
                    let element = Button()
                    element.content = "Button"
                    try? AutomationProperties.setName(element, "Button \(i)")
                    layoutPanel.children.append(element)

                    guard let anim = try? compositor.createExpressionAnimation() else { continue }
                    anim.expression = expression
                    try? anim.setScalarParameter("index", Float(i + 1))
                    try? anim.setScalarParameter("total", Float(totalElements))
                    anim.target = "Translation"
                    try? anim.setExpressionReferenceParameter("source", layoutPanel)
                    try? element.startAnimation(anim)
                }
                options.valueChanged.addHandler { sender, _ in
                    let value = (sender as! Slider).value
                    layoutPanel.width = value
                    layoutPanel.height = value
                }
            })
    }

    /// PopupTarget 的 FontSize="12" 是字号滑块的初始值（滑块没写 Value，取 Minimum）：选项栏经 XamlReader 加载时处理器还没挂上，
    /// valueChanged 不会因初值触发，初值写在示例 XAML 上；上游靠 x:Bind 在加载时送到控件上。
    private static func actualOffset() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(
            withString: """
                <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" MinWidth="150">
                    <Slider Name="FontSize" Header="Change font size" Maximum="24" Minimum="12"/>
                    <Slider Name="TextMargin" Header="Change text margin" Maximum="100" Minimum="0"/>
                </StackPanel>
                """)
        return ControlExample(
            header: tr(
                "Reference ActualOffset and ActualSize in ExpressionAnimations to position elements relative to each other"),
            xaml: """
                <StackPanel>
                    <TextBlock
                        Style="{ThemeResource BodyTextBlockStyle}"
                        Text="This sample positions a popup relative to a block of text that has variable layout size based on font size. Use the sliders to move and resize the text."
                        TextWrapping="WrapWholeWords"/>
                    <Grid Margin="0,12,0,0" HorizontalAlignment="Left">
                        <TextBlock
                            Name="PopupTarget"
                            Width="300"
                            FontSize="12"
                            Text="Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat. Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur. Excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia deserunt mollit anim id est laborum."
                            TextWrapping="WrapWholeWords"/>

                        <!-- The popup is a sibling to the target, not an ancestor -->
                        <Popup Name="Popup" Margin="5">
                            <Grid
                                MinWidth="50"
                                MinHeight="50"
                                MaxWidth="200"
                                Background="{ThemeResource FlyoutBackgroundThemeBrush}"
                                BorderBrush="{ThemeResource SystemControlForegroundChromeGrayBrush}"
                                BorderThickness="2">
                                <TextBlock
                                    Margin="6"
                                    VerticalAlignment="Center"
                                    Style="{ThemeResource CaptionTextBlockStyle}"
                                    Text="I am always right aligned center to the target."
                                    TextWrapping="WrapWholeWords"/>
                            </Grid>
                        </Popup>
                    </Grid>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let popupTarget = try root.findName("PopupTarget") as! TextBlock
                let popup = try root.findName("Popup") as! Popup
                // Options: Slider "Change font size" (12 to 24), Slider "Change text margin" (0 to 100)

                // "Change text margin": the slider value becomes the margin on all four sides
                marginSlider.valueChanged.addHandler { sender, _ in
                    let value = (sender as! Slider).value
                    popupTarget.margin = Thickness(left: value, top: value, right: value, bottom: value)
                }
                fontSizeSlider.valueChanged.addHandler { sender, _ in
                    popupTarget.fontSize = (sender as! Slider).value
                }

                root.loaded.addHandler { _, _ in
                    // This sample positions a popup relative to a block of text that has variable layout size based on font size.
                    let anim = try CompositionTarget.getCompositorForCurrentThread().createExpressionAnimation()
                    anim.expression = "Vector3(source.ActualOffset.X + source.ActualSize.X, source.ActualOffset.Y + source.ActualSize.Y / 2 - 25, 0)"
                    anim.target = "Translation"
                    anim.setExpressionReferenceParameter("source", popupTarget)

                    popup.startAnimation(anim)

                    popup.isOpen = true
                }
                """,
            options: options,
            wire: { root in
                let popupTarget: TextBlock = root.requireElement("PopupTarget")
                let popup: Popup = root.requireElement("Popup")
                let fontSize: Slider = options.requireElement("FontSize")
                let textMargin: Slider = options.requireElement("TextMargin")
                fontSize.valueChanged.addHandler { sender, _ in popupTarget.fontSize = (sender as! Slider).value }
                textMargin.valueChanged.addHandler { sender, _ in
                    let value = (sender as! Slider).value
                    popupTarget.margin = Thickness(left: value, top: value, right: value, bottom: value)
                }
                // loaded 的处理器不捕获根元素：它就挂在根元素上。
                root.loaded.addHandler { sender, _ in
                    let root = sender as! StackPanel
                    guard
                        let popup = try? root.findName("Popup") as? Popup,
                        let anim = try? CompositionTarget.getCompositorForCurrentThread()?.createExpressionAnimation()
                    else { return }
                    anim.expression =
                        "Vector3(source.ActualOffset.X + source.ActualSize.X, source.ActualOffset.Y + source.ActualSize.Y / 2 - 25, 0)"
                    anim.target = "Translation"
                    try? anim.setExpressionReferenceParameter("source", popupTarget)
                    try? popup.startAnimation(anim)
                    popup.isOpen = true
                }
            })
    }

    /// 上游阻尼比单选框的文字，下标即选项次序。
    private static let dampingRatios: [Float] = [0.2, 0.4, 0.6, 0.8]

    /// 上游第一个示例的周期滑块初值（50 ms）。
    private static let defaultPeriod = TimeSpan(duration: 500_000)

    /// 悬停放大到 1.5、离开缩回 1。
    private static func wireHover(_ element: UIElement, scaleTo: @escaping (UIElement, Float) -> Void) {
        element.pointerEntered.addHandler { sender, _ in scaleTo(sender as! UIElement, 1.5) }
        element.pointerExited.addHandler { sender, _ in scaleTo(sender as! UIElement, 1) }
    }
}
