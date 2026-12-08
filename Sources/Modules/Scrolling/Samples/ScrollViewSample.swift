import ControlsModule
import Foundation
import RsUI
import UWP
import WinAppSDK
import WinUI
import WindowsFoundation

/// ScrollView 的示例，对应上游 Samples/ScrollView/ScrollViewPage.xaml。
enum ScrollViewSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            contentInside(),
            constantVelocity(),
            programmaticScroll(),
        ]
    }

    private static func contentInside() -> ControlExample {
        let options: Grid = App.context.requireXaml(withString: contentOptionsXAML)
        return ControlExample(
            header: tr("Content inside of a ScrollView."),
            xaml: """
                <StackPanel Spacing="16">
                    <TextBlock TextWrapping="Wrap" Text="This ScrollView allows horizontal and vertical scrolling, as well as zooming. Change the settings on the right to alter those capabilities or the built-in scrollbars' visibility."/>
                    <ScrollView
                        Name="ScrollView1"
                        Width="400"
                        Height="266"
                        HorizontalAlignment="Left"
                        VerticalAlignment="Top"
                        ContentOrientation="None"
                        IsTabStop="True"
                        ZoomMode="Enabled">
                        <Image
                            Name="Cliff"
                            HorizontalAlignment="Center"
                            VerticalAlignment="Center"
                            AutomationProperties.Name="cliff"
                            Stretch="Uniform"/>
                    </ScrollView>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let scrollView = try root.findName("ScrollView1") as! ScrollView
                let zoomMode: ComboBox = options.requireElement("ZoomMode")
                let zoomFactor: NumberBox = options.requireElement("ZoomFactor")
                let horizontalScrollMode: ComboBox = options.requireElement("HorizontalScrollMode")
                let verticalScrollMode: ComboBox = options.requireElement("VerticalScrollMode")
                let horizontalScrollBarVisibility: ComboBox = options.requireElement("HorizontalScrollBarVisibility")
                let verticalScrollBarVisibility: ComboBox = options.requireElement("VerticalScrollBarVisibility")

                (try root.findName("Cliff") as! Image).source = sampleImage("cliff")

                // The zoom factor is shown and entered in steps of 0.1, with one decimal
                let rounder = IncrementNumberRounder()
                rounder.increment = 0.1
                rounder.roundingAlgorithm = .roundHalfUp
                let formatter = DecimalFormatter()
                formatter.integerDigits = 2
                formatter.fractionDigits = 1
                formatter.numberRounder = rounder
                zoomFactor.numberFormatter = formatter

                // Zoom to 400% once the ScrollView is loaded
                var zoomed = false
                scrollView.loaded.addHandler { sender, _ in
                    guard !zoomed else { return }
                    zoomed = true
                    _ = try? (sender as! ScrollView).zoomTo(4, nil, ScrollingZoomOptions(.enabled, .ignore))
                }

                // Each enum's values follow the order of the items listed in its combo box
                zoomMode.selectionChanged.addHandler { sender, _ in
                    scrollView.zoomMode = [ScrollingZoomMode.enabled, .disabled][Int((sender as! ComboBox).selectedIndex)]
                }
                // An emptied NumberBox reports NaN
                zoomFactor.valueChanged.addHandler { _, args in
                    guard let args, args.newValue.isFinite else { return }
                    _ = try? scrollView.zoomTo(Float(args.newValue), nil)
                }
                horizontalScrollMode.selectionChanged.addHandler { sender, _ in
                    let values: [ScrollingScrollMode] = [.enabled, .disabled, .auto]
                    scrollView.horizontalScrollMode = values[Int((sender as! ComboBox).selectedIndex)]
                }
                verticalScrollMode.selectionChanged.addHandler { sender, _ in
                    let values: [ScrollingScrollMode] = [.enabled, .disabled, .auto]
                    scrollView.verticalScrollMode = values[Int((sender as! ComboBox).selectedIndex)]
                }
                horizontalScrollBarVisibility.selectionChanged.addHandler { sender, _ in
                    let values: [ScrollingScrollBarVisibility] = [.auto, .visible, .hidden]
                    scrollView.horizontalScrollBarVisibility = values[Int((sender as! ComboBox).selectedIndex)]
                }
                verticalScrollBarVisibility.selectionChanged.addHandler { sender, _ in
                    let values: [ScrollingScrollBarVisibility] = [.auto, .visible, .hidden]
                    scrollView.verticalScrollBarVisibility = values[Int((sender as! ComboBox).selectedIndex)]
                }
                """,
            options: options,
            wire: { root in
                let scrollView: ScrollView = try root.findName("ScrollView1") as! ScrollView
                let zoomMode: ComboBox = options.requireElement("ZoomMode")
                let zoomFactor: NumberBox = options.requireElement("ZoomFactor")
                let horizontalScrollMode: ComboBox = options.requireElement("HorizontalScrollMode")
                let verticalScrollMode: ComboBox = options.requireElement("VerticalScrollMode")
                let horizontalScrollBarVisibility: ComboBox = options.requireElement("HorizontalScrollBarVisibility")
                let verticalScrollBarVisibility: ComboBox = options.requireElement("VerticalScrollBarVisibility")

                (try root.findName("Cliff") as! Image).source = sampleImage("cliff")

                let rounder = IncrementNumberRounder()
                rounder.increment = 0.1
                rounder.roundingAlgorithm = .roundHalfUp
                let formatter = DecimalFormatter()
                formatter.integerDigits = 2
                formatter.fractionDigits = 1
                formatter.numberRounder = rounder
                zoomFactor.numberFormatter = formatter

                var zoomed = false
                scrollView.loaded.addHandler { sender, _ in
                    guard !zoomed else { return }
                    zoomed = true
                    _ = try? (sender as! ScrollView).zoomTo(4, nil, ScrollingZoomOptions(.enabled, .ignore))
                }

                zoomMode.selectionChanged.addHandler { sender, _ in
                    scrollView.zoomMode = [ScrollingZoomMode.enabled, .disabled][Int((sender as! ComboBox).selectedIndex)]
                }
                zoomFactor.valueChanged.addHandler { _, args in
                    guard let args, args.newValue.isFinite else { return }
                    _ = try? scrollView.zoomTo(Float(args.newValue), nil)
                }
                horizontalScrollMode.selectionChanged.addHandler { sender, _ in
                    let values: [ScrollingScrollMode] = [.enabled, .disabled, .auto]
                    scrollView.horizontalScrollMode = values[Int((sender as! ComboBox).selectedIndex)]
                }
                verticalScrollMode.selectionChanged.addHandler { sender, _ in
                    let values: [ScrollingScrollMode] = [.enabled, .disabled, .auto]
                    scrollView.verticalScrollMode = values[Int((sender as! ComboBox).selectedIndex)]
                }
                horizontalScrollBarVisibility.selectionChanged.addHandler { sender, _ in
                    let values: [ScrollingScrollBarVisibility] = [.auto, .visible, .hidden]
                    scrollView.horizontalScrollBarVisibility = values[Int((sender as! ComboBox).selectedIndex)]
                }
                verticalScrollBarVisibility.selectionChanged.addHandler { sender, _ in
                    let values: [ScrollingScrollBarVisibility] = [.auto, .visible, .hidden]
                    scrollView.verticalScrollBarVisibility = values[Int((sender as! ComboBox).selectedIndex)]
                }
            })
    }

    private static func constantVelocity() -> ControlExample {
        let options: Grid = App.context.requireXaml(withString: velocityOptionsXAML)
        return ControlExample(
            header: tr("Constant velocity scrolling."),
            xaml: """
                <StackPanel Spacing="16">
                    <TextBlock TextWrapping="Wrap" Text="Set the vertical velocity to a value greater than 30 to scroll down, or a value smaller than -30 to scroll up at a constant speed."/>
                    <ScrollView
                        Name="ScrollView2"
                        Width="400"
                        Height="300"
                        HorizontalAlignment="Left"
                        VerticalAlignment="Top"
                        IsTabStop="True">
                        <StackPanel>
                            <Image Name="Grapes" AutomationProperties.Name="grapes" Stretch="Uniform"/>
                            <Image Name="Rainier" AutomationProperties.Name="rainier" Stretch="Uniform"/>
                            <Image Name="Sunset" AutomationProperties.Name="sunset" Stretch="Uniform"/>
                            <Image Name="Treetops" AutomationProperties.Name="treetops" Stretch="Uniform"/>
                            <Image Name="Valley" AutomationProperties.Name="valley" Stretch="Uniform"/>
                            <Image Name="Cliff" AutomationProperties.Name="cliff" Stretch="Uniform"/>
                        </StackPanel>
                    </ScrollView>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let scrollView = try root.findName("ScrollView2") as! ScrollView
                let verticalVelocity: NumberBox = options.requireElement("VerticalVelocity")

                for name in ["Grapes", "Rainier", "Sunset", "Treetops", "Valley", "Cliff"] {
                    root.image(name).source = sampleImage(name.lowercased())
                }

                verticalVelocity.valueChanged.addHandler { sender, args in
                    guard let args else { return }

                    // Cancel the previous constant-velocity scroll
                    _ = try? scrollView.scrollBy(0, 0, ScrollingScrollOptions(.disabled, .ignore))
                    // An emptied NumberBox reports NaN
                    guard args.newValue.isFinite, !args.oldValue.isNaN else { return }
                    let numberBox = sender!
                    var velocity = Float(numberBox.value)

                    // Only a value smaller than -30 or greater than 30 starts a scroll; the box then shows the velocity in use
                    if args.newValue <= 30 && args.newValue >= -30 {
                        velocity = args.newValue < args.oldValue
                            ? (scrollView.verticalOffset == 0 ? 30 : -30)
                            : (scrollView.verticalOffset == scrollView.scrollableHeight ? -30 : 30)
                    } else if args.newValue < 30 && scrollView.verticalOffset == 0 {
                        velocity = 30
                    } else if args.newValue > 30 && scrollView.verticalOffset == scrollView.scrollableHeight {
                        velocity = -30
                    }
                    numberBox.value = Double(velocity)

                    // An empty inertia decay rate keeps the velocity constant
                    _ = try? scrollView.addScrollVelocity(Vector2(x: 0, y: velocity), Vector2(x: 0, y: 0))
                }
                """,
            options: options,
            wire: { root in
                let scrollView: ScrollView = try root.findName("ScrollView2") as! ScrollView
                let verticalVelocity: NumberBox = options.requireElement("VerticalVelocity")
                for name in ["Grapes", "Rainier", "Sunset", "Treetops", "Valley", "Cliff"] {
                    root.image(name).source = sampleImage(name.lowercased())
                }
                verticalVelocity.valueChanged.addHandler { sender, args in
                    guard let args else { return }
                    _ = try? scrollView.scrollBy(0, 0, ScrollingScrollOptions(.disabled, .ignore))
                    guard args.newValue.isFinite, !args.oldValue.isNaN else { return }
                    let numberBox = sender!
                    var velocity = Float(numberBox.value)
                    if args.newValue <= 30 && args.newValue >= -30 {
                        velocity =
                            args.newValue < args.oldValue
                            ? (scrollView.verticalOffset == 0 ? 30 : -30)
                            : (scrollView.verticalOffset == scrollView.scrollableHeight ? -30 : 30)
                    } else if args.newValue < 30 && scrollView.verticalOffset == 0 {
                        velocity = 30
                    } else if args.newValue > 30 && scrollView.verticalOffset == scrollView.scrollableHeight {
                        velocity = -30
                    }
                    numberBox.value = Double(velocity)
                    _ = try? scrollView.addScrollVelocity(Vector2(x: 0, y: velocity), Vector2(x: 0, y: 0))
                }
            })
    }

    /// 上游按所选动画切换显示的 C# 片段（三份 .txt），这里一个处理器包含全部三种。
    private static func programmaticScroll() -> ControlExample {
        let options: Grid = App.context.requireXaml(withString: animationOptionsXAML)
        return ControlExample(
            header: tr("Programmatic scroll with custom animation."),
            xaml: """
                <StackPanel Spacing="16">
                    <TextBlock TextWrapping="Wrap" Text="Pick an animation type and its duration and then click the button on the right to launch a programmatic scroll."/>
                    <ScrollView
                        Name="ScrollView3"
                        Width="400"
                        Height="300"
                        HorizontalAlignment="Left"
                        VerticalAlignment="Top"
                        IsTabStop="True">
                        <StackPanel>
                            <Image Name="LandscapeImage1" AutomationProperties.Name="leaves" Stretch="Uniform"/>
                            <Image Name="LandscapeImage2" AutomationProperties.Name="carousel" Stretch="Uniform"/>
                            <Image Name="LandscapeImage3" AutomationProperties.Name="bicycles" Stretch="Uniform"/>
                            <Image Name="LandscapeImage4" AutomationProperties.Name="pond" Stretch="Uniform"/>
                            <Image Name="LandscapeImage5" AutomationProperties.Name="marina" Stretch="Uniform"/>
                            <Image Name="LandscapeImage6" AutomationProperties.Name="beach" Stretch="Uniform"/>
                            <Image Name="LandscapeImage7" AutomationProperties.Name="rampart" Stretch="Uniform"/>
                            <Image Name="LandscapeImage8" AutomationProperties.Name="mountain" Stretch="Uniform"/>
                        </StackPanel>
                    </ScrollView>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let scrollView = try root.findName("ScrollView3") as! ScrollView
                let verticalAnimation: ComboBox = options.requireElement("VerticalAnimation")
                let animationDuration: NumberBox = options.requireElement("AnimationDuration")
                let scrollWithAnimation: Button = options.requireElement("ScrollWithAnimation")

                for number in 1...8 {
                    root.image("LandscapeImage\\(number)").source = sampleImage("LandscapeImage\\(number)")
                }

                scrollWithAnimation.click.addHandler { _, _ in
                    _ = try? scrollView.scrollTo(
                        scrollView.horizontalOffset, targetVerticalOffset(of: scrollView), ScrollingScrollOptions(.enabled, .ignore))
                }

                // ScrollAnimationStarting: the Default option only re-times the stock animation, the other two replace its key frames
                scrollView.scrollAnimationStarting.addHandler { sender, args in
                    guard let args, let source = sender, let stock = args.animation as? WinAppSDK.Vector3KeyFrameAnimation else { return }
                    // An emptied NumberBox reports NaN
                    guard animationDuration.value.isFinite else { return }
                    let animation = verticalAnimation.selectedIndex == 0
                        ? stock
                        : customAnimation(stock, of: source, option: verticalAnimation.selectedIndex)
                    animation.duration = TimeSpan.make(milliseconds: Int64(animationDuration.value))
                    args.animation = animation
                }
                """,
            options: options,
            wire: { root in
                let scrollView: ScrollView = try root.findName("ScrollView3") as! ScrollView
                let verticalAnimation: ComboBox = options.requireElement("VerticalAnimation")
                let animationDuration: NumberBox = options.requireElement("AnimationDuration")
                let scrollWithAnimation: Button = options.requireElement("ScrollWithAnimation")
                for number in 1...8 {
                    root.image("LandscapeImage\(number)").source = sampleImage("LandscapeImage\(number)")
                }
                scrollWithAnimation.click.addHandler { _, _ in
                    _ = try? scrollView.scrollTo(
                        scrollView.horizontalOffset, targetVerticalOffset(of: scrollView), ScrollingScrollOptions(.enabled, .ignore))
                }
                scrollView.scrollAnimationStarting.addHandler { sender, args in
                    guard let args, let source = sender, let stock = args.animation as? WinAppSDK.Vector3KeyFrameAnimation else { return }
                    guard animationDuration.value.isFinite else { return }
                    // 上游按选项框的选中项分三份处理器；选中项 0 保留默认动画，1 是 Accordion，2 是 Teleportation。
                    let animation =
                        verticalAnimation.selectedIndex == 0
                        ? stock
                        : customAnimation(stock, of: source, option: verticalAnimation.selectedIndex)
                    animation.duration = TimeSpan.make(milliseconds: Int64(animationDuration.value))
                    args.animation = animation
                }
            })
    }

    /// 上游的 GetTargetVerticalOffset：滚到五分之一或五分之四处，取决于当前是否已过半。
    private static func targetVerticalOffset(of scrollView: ScrollView) -> Double {
        scrollView.verticalOffset > scrollView.scrollableHeight / 2 ? scrollView.scrollableHeight / 5 : 4 * scrollView.scrollableHeight / 5
    }

    /// 上游的 Accordion（选中项 1）与 Teleportation（选中项 2）两种关键帧动画，替换滚动要用的默认动画。
    private static func customAnimation(
        _ stock: WinAppSDK.Vector3KeyFrameAnimation, of scrollView: ScrollView, option: Int32
    ) -> WinAppSDK.Vector3KeyFrameAnimation {
        guard let compositor = stock.compositor, let custom = try? compositor.createVector3KeyFrameAnimation() else {
            return stock
        }
        let x = Float(scrollView.horizontalOffset)
        let target = Float(targetVerticalOffset(of: scrollView))
        let delta = target - Float(scrollView.verticalOffset)

        if option == 1 {
            // Accordion: overshoots the target, every swing half as far as the previous one and the other way
            var overshoot = 0.1 * delta
            for step in 0..<3 {
                try? custom.insertKeyFrame(1 - (0.4 / pow(2, Float(step))), Vector3(x: x, y: target + overshoot, z: 0))
                overshoot /= -2
            }
            try? custom.insertKeyFrame(1, Vector3(x: x, y: target, z: 0))
        } else {
            // Teleportation: covers 90% of the distance just before the half-time jump
            let start = try? compositor.createCubicBezierEasingFunction(Vector2(x: 1, y: 0), Vector2(x: 1, y: 0))
            let step = try? compositor.createStepEasingFunction(1)
            let end = try? compositor.createCubicBezierEasingFunction(Vector2(x: 0, y: 1), Vector2(x: 0, y: 1))
            try? custom.insertKeyFrame(0.499999, Vector3(x: x, y: target - 0.9 * delta, z: 0), start)
            try? custom.insertKeyFrame(0.5, Vector3(x: x, y: target - 0.1 * delta, z: 0), step)
            try? custom.insertKeyFrame(1, Vector3(x: x, y: target, z: 0), end)
        }
        return custom
    }

    // 三个示例的选项栏不进源码显示，经 requireXaml 加载。
    private static let contentOptionsXAML = """
        <Grid
            xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
            xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
            MinWidth="200"
            ColumnDefinitions="Auto, *"
            ColumnSpacing="12"
            RowDefinitions="Auto, Auto, Auto, Auto, Auto, Auto, Auto, Auto"
            RowSpacing="16">

            <TextBlock VerticalAlignment="Center" Text="ZoomMode" />

            <ComboBox
                Name="ZoomMode"
                Grid.Column="1"
                HorizontalAlignment="Stretch"
                AutomationProperties.Name="zoom mode"
                SelectedIndex="0">
                <ComboBoxItem>Enabled</ComboBoxItem>
                <ComboBoxItem>Disabled</ComboBoxItem>
            </ComboBox>

            <TextBlock Grid.Row="1" VerticalAlignment="Center" Text="ZoomFactor" />

            <NumberBox
                Name="ZoomFactor"
                Grid.Row="1"
                Grid.Column="1"
                AutomationProperties.Name="zoom factor"
                LargeChange="10"
                Maximum="10"
                Minimum="0.1"
                SmallChange="1"
                SpinButtonPlacementMode="Inline"
                Value="4" />

            <TextBlock Grid.Row="2" Grid.ColumnSpan="2" HorizontalAlignment="Center" Text="ScrollMode" />

            <TextBlock Grid.Row="3" VerticalAlignment="Center" Text="Horizontal" />

            <ComboBox
                Name="HorizontalScrollMode"
                Grid.Row="3"
                Grid.Column="1"
                HorizontalAlignment="Stretch"
                AutomationProperties.Name="horizontal scroll mode"
                SelectedIndex="2">
                <ComboBoxItem>Enabled</ComboBoxItem>
                <ComboBoxItem>Disabled</ComboBoxItem>
                <ComboBoxItem>Auto</ComboBoxItem>
            </ComboBox>

            <TextBlock Grid.Row="4" VerticalAlignment="Center" Text="Vertical" />

            <ComboBox
                Name="VerticalScrollMode"
                Grid.Row="4"
                Grid.Column="1"
                HorizontalAlignment="Stretch"
                AutomationProperties.Name="vertical scroll mode"
                SelectedIndex="2">
                <ComboBoxItem>Enabled</ComboBoxItem>
                <ComboBoxItem>Disabled</ComboBoxItem>
                <ComboBoxItem>Auto</ComboBoxItem>
            </ComboBox>

            <TextBlock Grid.Row="5" Grid.ColumnSpan="2" HorizontalAlignment="Center" Text="ScrollbarVisibility" />

            <TextBlock Grid.Row="6" VerticalAlignment="Center" Text="Horizontal" />

            <ComboBox
                Name="HorizontalScrollBarVisibility"
                Grid.Row="6"
                Grid.Column="1"
                HorizontalAlignment="Stretch"
                AutomationProperties.Name="horizontal scroll bar visibility"
                SelectedIndex="0">
                <ComboBoxItem>Auto</ComboBoxItem>
                <ComboBoxItem>Visible</ComboBoxItem>
                <ComboBoxItem>Hidden</ComboBoxItem>
            </ComboBox>

            <TextBlock Grid.Row="7" VerticalAlignment="Center" Text="Vertical" />

            <ComboBox
                Name="VerticalScrollBarVisibility"
                Grid.Row="7"
                Grid.Column="1"
                HorizontalAlignment="Stretch"
                AutomationProperties.Name="vertical scroll bar visibility"
                SelectedIndex="0">
                <ComboBoxItem>Auto</ComboBoxItem>
                <ComboBoxItem>Visible</ComboBoxItem>
                <ComboBoxItem>Hidden</ComboBoxItem>
            </ComboBox>
        </Grid>
        """

    private static let velocityOptionsXAML = """
        <Grid
            xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
            xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
            MinWidth="200"
            ColumnDefinitions="Auto, *"
            ColumnSpacing="12"
            RowDefinitions="Auto"
            RowSpacing="16">

            <TextBlock VerticalAlignment="Center" Text="Vertical velocity" />

            <NumberBox
                Name="VerticalVelocity"
                Grid.Column="1"
                AutomationProperties.Name="vertical velocity"
                LargeChange="30"
                Maximum="200"
                Minimum="-200"
                SmallChange="10"
                SpinButtonPlacementMode="Inline"
                Value="30" />
        </Grid>
        """

    private static let animationOptionsXAML = """
        <Grid
            xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
            xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
            MinWidth="320"
            ColumnDefinitions="Auto,*"
            ColumnSpacing="12"
            RowDefinitions="Auto, Auto, Auto"
            RowSpacing="16">

            <TextBlock VerticalAlignment="Center" Text="Scroll with animation" />

            <ComboBox
                Name="VerticalAnimation"
                Grid.Column="1"
                HorizontalAlignment="Stretch"
                AutomationProperties.Name="vertical animation options"
                SelectedIndex="0">
                <ComboBoxItem>Default</ComboBoxItem>
                <ComboBoxItem>Accordion</ComboBoxItem>
                <ComboBoxItem>Teleportation</ComboBoxItem>
            </ComboBox>

            <TextBlock Grid.Row="1" VerticalAlignment="Center" Text="Animation duration (msec)" />

            <NumberBox
                Name="AnimationDuration"
                Grid.Row="1"
                Grid.Column="1"
                AutomationProperties.Name="animation duration"
                LargeChange="1000"
                Maximum="5000"
                Minimum="1000"
                SmallChange="500"
                SpinButtonPlacementMode="Inline"
                Value="1500" />

            <Button
                Name="ScrollWithAnimation"
                Grid.Row="2"
                Grid.ColumnSpan="2"
                HorizontalAlignment="Stretch"
                AutomationProperties.Name="scroll with animation"
                Content="Scroll with animation" />
        </Grid>
        """
}
