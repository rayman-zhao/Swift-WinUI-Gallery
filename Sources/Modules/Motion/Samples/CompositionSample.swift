import ControlsModule
import Foundation
import RsUI
import UWP
import WinAppSDK
import WinUI
import WindowsFoundation

/// Composition 的示例，对应上游 main 分支的 Samples/Composition/CompositionPage.xaml（3.0.4 还没有这一页）。
/// 上游把取到的 Visual 存在字段里，这里每次用时现取，只有子视觉要跨事件使用、建一次。
/// 挂在元素自身事件上的处理器从 sender 取元素，不捕获它，否则成引用环。
enum CompositionSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            elementVisual(),
            childVisual(),
            transformMatrix(),
            clip(),
        ]
    }

    private static func elementVisual() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(
            withString: """
                <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" MinWidth="180" Spacing="8">
                    <Slider Name="TranslationX" Header="Translation X" Maximum="80" Minimum="-80"/>
                    <Slider Name="TranslationY" Header="Translation Y" Maximum="50" Minimum="-50"/>
                    <Slider Name="Rotation" Header="Rotation" Maximum="360"/>
                </StackPanel>
                """)
        return ControlExample(
            header: tr("Get and transform the Visual backing a XAML element"),
            xaml: """
                <Grid Height="240">
                    <Border
                        Name="ElementVisualTarget"
                        Width="160"
                        Height="100"
                        HorizontalAlignment="Center"
                        VerticalAlignment="Center"
                        Background="{ThemeResource AccentFillColorDefaultBrush}"
                        CornerRadius="8">
                        <TextBlock
                            HorizontalAlignment="Center"
                            VerticalAlignment="Center"
                            Foreground="{ThemeResource TextOnAccentFillColorPrimaryBrush}"
                            Text="XAML element"/>
                    </Border>
                </Grid>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! Grid
                // Options: sliders "Translation X" (-80 to 80), "Translation Y" (-50 to 50) and "Rotation" (0 to 360)

                let update = { (target: Border) in
                    if let visual = try? ElementCompositionPreview.getElementVisual(target) {
                        // CenterPoint uses pixels in the Visual's coordinate space
                        visual.centerPoint = Vector3(x: target.actualSize.x / 2, y: target.actualSize.y / 2, z: 0)
                        visual.rotationAngleInDegrees = Float(rotation.value)
                    }
                    // Translation is also exposed directly on UIElement as a Composition facade
                    target.translation = Vector3(x: Float(translationX.value), y: Float(translationY.value), z: 0)
                }
                let target = try root.findName("ElementVisualTarget") as! Border
                update(target)
                target.sizeChanged.addHandler { sender, _ in update(sender as! Border) }
                translationX.valueChanged.addHandler { _, _ in update(target) }
                translationY.valueChanged.addHandler { _, _ in update(target) }
                rotation.valueChanged.addHandler { _, _ in update(target) }
                """,
            options: options,
            wire: { root in
                let translationX: Slider = options.requireElement("TranslationX")
                let translationY: Slider = options.requireElement("TranslationY")
                let rotation: Slider = options.requireElement("Rotation")
                // update 每次现取元素的 Visual；sizeChanged 的处理器把 sender 传进来，闭包里不存元素。
                let update = { (target: Border) in
                    if let visual = try? ElementCompositionPreview.getElementVisual(target) {
                        visual.centerPoint = Vector3(x: target.actualSize.x / 2, y: target.actualSize.y / 2, z: 0)
                        visual.rotationAngleInDegrees = Float(rotation.value)
                    }
                    target.translation = Vector3(x: Float(translationX.value), y: Float(translationY.value), z: 0)
                }
                let target: Border = root.requireElement("ElementVisualTarget")
                target.sizeChanged.addHandler { sender, _ in update(sender as! Border) }
                translationX.valueChanged.addHandler { _, _ in update(target) }
                translationY.valueChanged.addHandler { _, _ in update(target) }
                rotation.valueChanged.addHandler { _, _ in update(target) }
            })
    }

    private static func childVisual() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(
            withString: """
                <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" MinWidth="180" Spacing="8">
                    <Slider Name="AnchorX" Header="AnchorPoint X" Maximum="1" StepFrequency="0.1" Value="0.5"/>
                    <Slider Name="AnchorY" Header="AnchorPoint Y" Maximum="1" StepFrequency="0.1" Value="0.5"/>
                </StackPanel>
                """)
        return ControlExample(
            header: tr("Attach a Composition child Visual and position it with AnchorPoint"),
            xaml: """
                <Grid
                    Name="ChildVisualHost"
                    Height="220"
                    MinWidth="280"
                    Background="{ThemeResource CardBackgroundFillColorDefaultBrush}"
                    BorderBrush="{ThemeResource CardStrokeColorDefaultBrush}"
                    BorderThickness="1"
                    CornerRadius="8">
                    <TextBlock
                        Margin="12"
                        VerticalAlignment="Bottom"
                        Foreground="{ThemeResource TextFillColorSecondaryBrush}"
                        Text="The child visual's offset stays at the center of this host."/>
                </Grid>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! Grid
                // Options: sliders "AnchorPoint X" and "AnchorPoint Y" (0 to 1, step 0.1, initially 0.5)

                let compositor = try CompositionTarget.getCompositorForCurrentThread()
                let childVisual = try compositor.createSpriteVisual()
                childVisual.size = Vector2(x: 80, y: 80)
                childVisual.brush = try compositor.createColorBrush(Color(a: 0xFF, r: 0, g: 120, b: 212))
                try ElementCompositionPreview.setElementChildVisual(root, childVisual)

                let update = { (host: Grid) in
                    // AnchorPoint is normalized: (0,0) is the top-left and (1,1) is the bottom-right.
                    childVisual.anchorPoint = Vector2(x: Float(anchorX.value), y: Float(anchorY.value))
                    childVisual.offset = Vector3(x: host.actualSize.x / 2, y: host.actualSize.y / 2, z: 0)
                }
                update(root)
                root.sizeChanged.addHandler { sender, _ in update(sender as! Grid) }
                anchorX.valueChanged.addHandler { _, _ in update(root) }
                anchorY.valueChanged.addHandler { _, _ in update(root) }
                """,
            options: options,
            wire: { root in
                let anchorX: Slider = options.requireElement("AnchorX")
                let anchorY: Slider = options.requireElement("AnchorY")
                guard
                    let compositor = try? CompositionTarget.getCompositorForCurrentThread(),
                    let childVisual = try? compositor.createSpriteVisual(),
                    let brush = try? compositor.createColorBrush(Color(a: 0xFF, r: 0, g: 120, b: 212))
                else { return }
                childVisual.size = Vector2(x: 80, y: 80)
                childVisual.brush = brush
                try? ElementCompositionPreview.setElementChildVisual(root, childVisual)

                let host = root as! Grid
                let update = { (host: Grid) in
                    childVisual.anchorPoint = Vector2(x: Float(anchorX.value), y: Float(anchorY.value))
                    childVisual.offset = Vector3(x: host.actualSize.x / 2, y: host.actualSize.y / 2, z: 0)
                }
                update(host)
                host.sizeChanged.addHandler { sender, _ in update(sender as! Grid) }
                anchorX.valueChanged.addHandler { _, _ in update(host) }
                anchorY.valueChanged.addHandler { _, _ in update(host) }
            })
    }

    private static func transformMatrix() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(
            withString: """
                <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" MinWidth="180" Spacing="8">
                    <Slider Name="SkewX" Header="Horizontal skew" Maximum="45" Minimum="-45"/>
                    <Slider Name="ScaleX" Header="Horizontal scale" Maximum="1.5" Minimum="0.5" StepFrequency="0.1" Value="1"/>
                </StackPanel>
                """)
        return ControlExample(
            header: tr("Apply multiple transforms with TransformMatrix"),
            xaml: """
                <Grid Height="220">
                    <Border
                        Name="TransformMatrixTarget"
                        Width="170"
                        Height="100"
                        HorizontalAlignment="Center"
                        VerticalAlignment="Center"
                        Background="{ThemeResource AccentFillColorSecondaryBrush}"
                        CornerRadius="8">
                        <TextBlock
                            HorizontalAlignment="Center"
                            VerticalAlignment="Center"
                            Foreground="{ThemeResource TextOnAccentFillColorPrimaryBrush}"
                            Text="TransformMatrix"/>
                    </Border>
                </Grid>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! Grid
                // Options: sliders "Horizontal skew" (-45 to 45) and "Horizontal scale" (0.5 to 1.5, step 0.1)

                let update = { (target: Border) in
                    guard let visual = try? ElementCompositionPreview.getElementVisual(target) else { return }
                    visual.centerPoint = Vector3(x: target.actualSize.x / 2, y: target.actualSize.y / 2, z: 0)

                    // Matrix4x4.CreateScale(scaleX, 1, 1) * skewMatrix, where skewMatrix is the identity with M21 = tan
                    visual.transformMatrix = Matrix4x4(
                        m11: Float(scaleX.value), m12: 0, m13: 0, m14: 0,
                        m21: Float(tan(skewX.value * .pi / 180)), m22: 1, m23: 0, m24: 0,
                        m31: 0, m32: 0, m33: 1, m34: 0,
                        m41: 0, m42: 0, m43: 0, m44: 1)
                }
                let target = try root.findName("TransformMatrixTarget") as! Border
                update(target)
                target.sizeChanged.addHandler { sender, _ in update(sender as! Border) }
                skewX.valueChanged.addHandler { _, _ in update(target) }
                scaleX.valueChanged.addHandler { _, _ in update(target) }
                """,
            options: options,
            wire: { root in
                let skewX: Slider = options.requireElement("SkewX")
                let scaleX: Slider = options.requireElement("ScaleX")
                let update = { (target: Border) in
                    guard let visual = try? ElementCompositionPreview.getElementVisual(target) else { return }
                    visual.centerPoint = Vector3(x: target.actualSize.x / 2, y: target.actualSize.y / 2, z: 0)
                    visual.transformMatrix = Matrix4x4(
                        m11: Float(scaleX.value), m12: 0, m13: 0, m14: 0,
                        m21: Float(tan(skewX.value * .pi / 180)), m22: 1, m23: 0, m24: 0,
                        m31: 0, m32: 0, m33: 1, m34: 0,
                        m41: 0, m42: 0, m43: 0, m44: 1)
                }
                let target: Border = root.requireElement("TransformMatrixTarget")
                target.sizeChanged.addHandler { sender, _ in update(sender as! Border) }
                skewX.valueChanged.addHandler { _, _ in update(target) }
                scaleX.valueChanged.addHandler { _, _ in update(target) }
            })
    }

    private static func clip() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(
            withString: """
                <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" MinWidth="180" Spacing="8">
                    <Slider Name="Horizontal" Header="Left and right inset" Maximum="70"/>
                    <Slider Name="Vertical" Header="Top and bottom inset" Maximum="40"/>
                </StackPanel>
                """)
        return ControlExample(
            header: tr("Clip a XAML element through its Composition Visual"),
            xaml: """
                <Grid Height="220">
                    <Grid
                        Name="ClipTarget"
                        Width="240"
                        Height="140"
                        HorizontalAlignment="Center"
                        VerticalAlignment="Center"
                        Background="{ThemeResource AccentFillColorDefaultBrush}">
                        <Ellipse Width="170" Height="170" Fill="{ThemeResource LayerFillColorAltBrush}"/>
                        <TextBlock
                            HorizontalAlignment="Center"
                            VerticalAlignment="Center"
                            Foreground="{ThemeResource TextFillColorPrimaryBrush}"
                            Text="Composition clip"/>
                    </Grid>
                </Grid>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! Grid
                let target = try root.findName("ClipTarget") as! Grid
                // Options: sliders "Left and right inset" (0 to 70) and "Top and bottom inset" (0 to 40)

                let visual = try ElementCompositionPreview.getElementVisual(target)
                let insetClip = try visual.compositor.createInsetClip()
                visual.clip = insetClip

                let update = {
                    insetClip.leftInset = Float(horizontal.value)
                    insetClip.rightInset = Float(horizontal.value)
                    insetClip.topInset = Float(vertical.value)
                    insetClip.bottomInset = Float(vertical.value)
                }
                horizontal.valueChanged.addHandler { _, _ in update() }
                vertical.valueChanged.addHandler { _, _ in update() }
                """,
            options: options,
            wire: { root in
                let horizontal: Slider = options.requireElement("Horizontal")
                let vertical: Slider = options.requireElement("Vertical")
                let target: Grid = root.requireElement("ClipTarget")
                guard
                    let visual = try? ElementCompositionPreview.getElementVisual(target),
                    let insetClip = try? visual.compositor.createInsetClip()
                else { return }
                visual.clip = insetClip
                let update = {
                    insetClip.leftInset = Float(horizontal.value)
                    insetClip.rightInset = Float(horizontal.value)
                    insetClip.topInset = Float(vertical.value)
                    insetClip.bottomInset = Float(vertical.value)
                }
                horizontal.valueChanged.addHandler { _, _ in update() }
                vertical.valueChanged.addHandler { _, _ in update() }
            })
    }
}
