import ControlsModule
import RsUI
import UWP
import WinAppSDK
import WinUI
import WindowsFoundation

/// ImplicitTransition 的示例，对应上游 Samples/ImplicitTransition/ImplicitTransitionPage.xaml。上游在代码里给每个元素设 Transition 属性
/// （它当年要先查 API 契约），这里直接写进 XAML，同上游示例源码的写法；选项栏的按钮上游用 Tag 带数值、共用一个处理器，这里按钮各自命名。
/// TODO: 上游设置属性后用 UIHelper.AnnounceActionForAccessibility 向屏幕阅读器播报结果；这里没有播报（投影有 `AutomationPeer.raiseNotificationEvent`）。
enum ImplicitTransitionSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            opacity(),
            rotation(),
            scale(),
            translation(),
            background(),
            theme(),
        ]
    }

    private static func opacity() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(
            withString: """
                <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
                    <NumberBox Name="ValueBox" Margin="5" Header="Opacity (0.0 to 1.0)" Maximum="1" Minimum="0" Value="0.5"/>
                    <Button Name="SetValue" Margin="5" HorizontalAlignment="Stretch" Content="Set Opacity"/>
                </StackPanel>
                """)
        return ControlExample(
            header: tr("Automatically animate changes to Opacity"),
            xaml: """
                <Rectangle
                    Name="OpacityRectangle"
                    Width="50"
                    Height="50"
                    Margin="45,5,5,5"
                    VerticalAlignment="Center"
                    Fill="{ThemeResource SystemAccentColor}"
                    Opacity="0.5">
                    <Rectangle.OpacityTransition>
                        <ScalarTransition/>
                    </Rectangle.OpacityTransition>
                </Rectangle>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! Rectangle

                let applyOpacity = { (value: Double) in
                    // An emptied NumberBox reports NaN, which is not a valid Opacity
                    root.opacity = value.isFinite ? value : 0
                }
                setOpacity.click.addHandler { _, _ in applyOpacity(opacityBox.value) }   // "Set Opacity"
                opacityBox.keyDown.addHandler { _, args in
                    if args?.key == .enter { applyOpacity(opacityBox.value) }
                }
                """,
            options: options,
            wire: { root in
                let rectangle = root as! Rectangle
                let applyOpacity = { (value: Double) in rectangle.opacity = value.isFinite ? value : 0 }
                wireValue(options, apply: applyOpacity)
            })
    }

    private static func rotation() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(
            withString: """
                <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
                    <NumberBox Name="ValueBox" Margin="5" Header="Rotation (0.0 to 360.0)" Maximum="360" Minimum="0" Value="45"/>
                    <Button Name="SetValue" Margin="5" HorizontalAlignment="Stretch" Content="Set Rotation"/>
                </StackPanel>
                """)
        return ControlExample(
            header: tr("Automatically animate changes to Rotation"),
            xaml: """
                <Rectangle
                    Name="RotationRectangle"
                    Width="50"
                    Height="50"
                    Margin="45,5,5,5"
                    VerticalAlignment="Center">
                    <Rectangle.Fill>
                        <LinearGradientBrush StartPoint="0.5,0" EndPoint="0.5,1">
                            <GradientStop Offset="0.0" Color="LightGray"/>
                            <GradientStop Offset="1.0" Color="{ThemeResource SystemAccentColor}"/>
                        </LinearGradientBrush>
                    </Rectangle.Fill>
                    <Rectangle.RotationTransition>
                        <ScalarTransition/>
                    </Rectangle.RotationTransition>
                </Rectangle>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! Rectangle

                let applyRotation = { (value: Double) in
                    // Turn about the rectangle's center instead of its top-left corner
                    root.centerPoint = Vector3(x: Float(root.actualWidth / 2), y: Float(root.actualHeight / 2), z: 0)
                    root.rotation = value.isFinite ? Float(value) : 0
                }
                setRotation.click.addHandler { _, _ in applyRotation(rotationBox.value) }   // "Set Rotation"
                rotationBox.keyDown.addHandler { _, args in
                    if args?.key == .enter { applyRotation(rotationBox.value) }
                }
                """,
            options: options,
            wire: { root in
                let rectangle = root as! Rectangle
                let applyRotation = { (value: Double) in
                    rectangle.centerPoint = Vector3(x: Float(rectangle.actualWidth / 2), y: Float(rectangle.actualHeight / 2), z: 0)
                    rectangle.rotation = value.isFinite ? Float(value) : 0
                }
                wireValue(options, apply: applyRotation)
            })
    }

    private static func scale() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: componentsOptionsXAML(name: "Scale", values: scaleValues, maximum: 5))
        return ControlExample(
            header: tr("Automatically animate changes to Scale"),
            xaml: """
                <Rectangle
                    Name="ScaleRectangle"
                    Width="50"
                    Height="50"
                    Margin="45,5,5,5"
                    VerticalAlignment="Top"
                    Fill="{ThemeResource SystemAccentColor}">
                    <Rectangle.ScaleTransition>
                        <Vector3Transition/>
                    </Rectangle.ScaleTransition>
                </Rectangle>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! Rectangle

                let applyScale = { (value: Double) in
                    // Only the components in the transition animate; the others jump
                    root.scaleTransition.components = components(animateX.isChecked == true, animateY.isChecked == true, animateZ.isChecked == true)
                    let scale = value.isFinite ? Float(value) : 0
                    root.scale = Vector3(x: scale, y: scale, z: scale)
                }
                setHalf.click.addHandler { _, _ in applyScale(0.5) }   // "Set Scale to (0.5, 0.5, 0.5)"
                setOne.click.addHandler { _, _ in applyScale(1) }
                setTwo.click.addHandler { _, _ in applyScale(2) }
                setCustom.click.addHandler { _, _ in applyScale(scaleBox.value) }   // "Set custom scale"
                scaleBox.keyDown.addHandler { _, args in
                    if args?.key == .enter { applyScale(scaleBox.value) }
                }
                """,
            options: options,
            wire: { root in
                let rectangle = root as! Rectangle
                let animateX: CheckBox = options.requireElement("AnimateX")
                let animateY: CheckBox = options.requireElement("AnimateY")
                let animateZ: CheckBox = options.requireElement("AnimateZ")
                let applyScale = { (value: Double) in
                    rectangle.scaleTransition.components = components(animateX.isChecked == true, animateY.isChecked == true, animateZ.isChecked == true)
                    let scale = value.isFinite ? Float(value) : 0
                    rectangle.scale = Vector3(x: scale, y: scale, z: scale)
                }
                wireValues(options, values: scaleValues, apply: applyScale)
            })
    }

    private static func translation() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(
            withString: componentsOptionsXAML(
                name: "Translation", values: translationValues, maximum: 200))
        return ControlExample(
            header: tr("Automatically animate changes to Translation"),
            xaml: """
                <Rectangle
                    Name="TranslateRectangle"
                    Width="50"
                    Height="50"
                    Margin="45,5,5,5"
                    VerticalAlignment="Top"
                    Fill="{ThemeResource SystemAccentColor}">
                    <Rectangle.TranslationTransition>
                        <Vector3Transition/>
                    </Rectangle.TranslationTransition>
                </Rectangle>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! Rectangle

                let applyTranslation = { (value: Double) in
                    // Only the components in the transition animate; the others jump
                    root.translationTransition.components = components(animateX.isChecked == true, animateY.isChecked == true, animateZ.isChecked == true)
                    let translation = value.isFinite ? Float(value) : 0
                    root.translation = Vector3(x: translation, y: translation, z: translation)
                }
                setZero.click.addHandler { _, _ in applyTranslation(0) }   // "Set Translation to (0, 0, 0)"
                setHundred.click.addHandler { _, _ in applyTranslation(100) }
                setTwoHundred.click.addHandler { _, _ in applyTranslation(200) }
                setCustom.click.addHandler { _, _ in applyTranslation(translationBox.value) }   // "Set custom Translation"
                translationBox.keyDown.addHandler { _, args in
                    if args?.key == .enter { applyTranslation(translationBox.value) }
                }
                """,
            options: options,
            wire: { root in
                let rectangle = root as! Rectangle
                let animateX: CheckBox = options.requireElement("AnimateX")
                let animateY: CheckBox = options.requireElement("AnimateY")
                let animateZ: CheckBox = options.requireElement("AnimateZ")
                let applyTranslation = { (value: Double) in
                    rectangle.translationTransition.components = components(animateX.isChecked == true, animateY.isChecked == true, animateZ.isChecked == true)
                    let translation = value.isFinite ? Float(value) : 0
                    rectangle.translation = Vector3(x: translation, y: translation, z: translation)
                }
                wireValues(options, values: translationValues, apply: applyTranslation)
            })
    }

    private static func background() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(
            withString: """
                <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
                    <Button Name="ChangeBackground" HorizontalAlignment="Stretch" Content="Change Background Color"/>
                </StackPanel>
                """)
        return ControlExample(
            header: tr("Implicitly animate when the Background changes"),
            xaml: """
                <ContentPresenter
                    Name="BrushPresenter"
                    Width="50"
                    Height="50"
                    Margin="45,5,5,5"
                    VerticalAlignment="Top"
                    Background="Blue">
                    <ContentPresenter.BackgroundTransition>
                        <BrushTransition/>
                    </ContentPresenter.BackgroundTransition>
                </ContentPresenter>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! ContentPresenter

                changeBackground.click.addHandler { _, _ in
                    // A new brush, not a new color on the same brush: the transition cross-fades from the old brush to the new one
                    let isBlue = (root.background as? SolidColorBrush)?.color == Colors.blue
                    root.background = SolidColorBrush(isBlue ? Colors.yellow : Colors.blue)
                }
                """,
            options: options,
            wire: { root in
                let presenter = root as! ContentPresenter
                let changeBackground: Button = options.requireElement("ChangeBackground")
                changeBackground.click.addHandler { _, _ in
                    let isBlue = (presenter.background as? SolidColorBrush)?.color == Colors.blue
                    presenter.background = SolidColorBrush(isBlue ? Colors.yellow : Colors.blue)
                }
            })
    }

    private static func theme() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(
            withString: """
                <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
                    <Button Name="ChangeTheme" VerticalAlignment="Top" HorizontalAlignment="Stretch" Content="Change Theme"/>
                </StackPanel>
                """)
        return ControlExample(
            header: tr("Implicitly animate when the Grid's theme changes"),
            xaml: """
                <Grid
                    Name="ThemeExampleGrid"
                    Width="300"
                    MinHeight="200"
                    VerticalAlignment="Top"
                    Background="{ThemeResource SolidBackgroundFillColorBaseBrush}"
                    BorderBrush="DimGray"
                    BorderThickness="1"
                    RequestedTheme="Light">
                    <Grid.BackgroundTransition>
                        <BrushTransition/>
                    </Grid.BackgroundTransition>
                    <StackPanel Margin="12" Spacing="6">
                        <TextBlock Style="{ThemeResource SubtitleTextBlockStyle}" Text="Lorem Ipsum"/>
                        <TextBlock Text="The background of this grid animates when the theme changes." TextWrapping="WrapWholeWords"/>
                        <Button Content="Action"/>
                        <CheckBox Content="Option"/>
                    </StackPanel>
                </Grid>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! Grid

                changeTheme.click.addHandler { _, _ in
                    root.requestedTheme = root.requestedTheme == .dark ? .light : .dark
                }
                """,
            options: options,
            wire: { root in
                let grid = root as! Grid
                let changeTheme: Button = options.requireElement("ChangeTheme")
                changeTheme.click.addHandler { _, _ in
                    grid.requestedTheme = grid.requestedTheme == .dark ? .light : .dark
                }
            })
    }

    /// 三个分量复选框 → Vector3TransitionComponents。它是 C 的 flags 枚举，投影后只能按 rawValue 合并。
    private static func components(_ x: Bool, _ y: Bool, _ z: Bool) -> Vector3TransitionComponents {
        Vector3TransitionComponents(
            rawValue: (x ? Vector3TransitionComponents.x.rawValue : 0) | (y ? Vector3TransitionComponents.y.rawValue : 0)
                | (z ? Vector3TransitionComponents.z.rawValue : 0))
    }

    /// NumberBox 加按钮的选项栏：按钮和输入框里的回车都应用 Value。回车同上游挂在 KeyDown 上，而 NumberBox 到 KeyUp
    /// 才把文本校验进 Value，所以回车应用的是上一次校验过的值，输入新值后要再按一次才生效（上游同样如此）。
    private static func wireValue(_ options: StackPanel, apply: @escaping (Double) -> Void) {
        let box: NumberBox = options.requireElement("ValueBox")
        let set: Button = options.requireElement("SetValue")
        set.click.addHandler { _, _ in apply(box.value) }
        box.keyDown.addHandler { sender, args in
            guard args?.key == .enter else { return }
            apply((sender as! NumberBox).value)
        }
    }

    /// 三个固定值的按钮，文字和数值同上游的 Tag：Scale 是 0.5 / 1.0 / 2.0，Translation 是 0 / 100 / 200。
    private static let scaleValues = [("0.5", 0.5), ("1.0", 1), ("2.0", 2)]
    private static let translationValues = [("0", 0.0), ("100", 100.0), ("200", 200.0)]

    /// Scale / Translation 的选项栏：三个固定值的按钮、NumberBox 加按钮、输入框里的回车。
    private static func wireValues(_ options: StackPanel, values: [(String, Double)], apply: @escaping (Double) -> Void) {
        for (index, value) in values.enumerated() {
            let button: Button = options.requireElement("Value\(index)")
            button.click.addHandler { _, _ in apply(value.1) }
        }
        wireValue(options, apply: apply)
    }

    // 按钮按序号起名。
    private static func componentsOptionsXAML(name: String, values: [(String, Double)], maximum: Int) -> String {
        let buttons = values.enumerated().map { index, value in
            """
                <Button
                    Name="Value\(index)"
                    Margin="5"
                    HorizontalAlignment="Stretch"
                    Content="Set \(name) to (\(value.0), \(value.0), \(value.0))"/>
            """
        }.joined(separator: "\n")
        return """
            <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
            \(buttons)
                <TextBlock Text="Components"/>
                <CheckBox Name="AnimateX" Content="Animate X" IsChecked="True"/>
                <CheckBox Name="AnimateY" Content="Animate Y" IsChecked="True"/>
                <CheckBox Name="AnimateZ" Content="Animate Z" IsChecked="True"/>
                <NumberBox
                    Name="ValueBox"
                    Margin="5"
                    Header="\(name) (0.0 to \(maximum).0)"
                    Maximum="\(maximum)"
                    Minimum="0"
                    Value="1"/>
                <Button Name="SetValue" Margin="5" HorizontalAlignment="Stretch" Content="Set custom \(name)"/>
            </StackPanel>
            """
    }
}
