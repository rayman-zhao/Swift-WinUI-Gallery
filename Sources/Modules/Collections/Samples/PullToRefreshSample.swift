import ControlsModule
import CppWinRT
import RsUI
import WinAppSDK
import WinUI
import WindowsFoundation

/// PullToRefresh 的示例，对应上游 Samples/PullToRefresh/PullToRefreshPage.xaml。
enum PullToRefreshSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            basic(),
            customIcon(),
        ]
    }

    /// 下拉后 500 毫秒在列表顶部插入一项，再完成刷新。
    private static func basic() -> ControlExample {
        ControlExample(
            header: tr("Basic PullToRefresh"),
            xaml: """
                <Grid
                    xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
                    <RefreshContainer Name="RC" HorizontalAlignment="Center" VerticalAlignment="Center">
                        <ListView
                            Name="LV"
                            Height="200"
                            MinWidth="200"
                            BorderBrush="{ThemeResource TextControlBorderBrush}"
                            BorderThickness="1"/>
                    </RefreshContainer>
                </Grid>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! Grid
                let container = try root.findName("RC") as! RefreshContainer
                let listView = try root.findName("LV") as! ListView

                let items = single_threaded_observable_vector([
                    "AcrylicBrush", "ColorPicker", "NavigationView", "ParallaxView", "PersonPicture",
                    "PullToRefreshPage", "RatingsControl", "RevealBrush", "TreeView",
                ])!
                listView.itemsSource = items
                var added = 0
                container.refreshRequested.addHandler { _, args in
                    let deferral = try? args?.getDeferral()
                    // Do some work to show new content! Once the work is done, call deferral.complete()
                    Task {
                        try? await Task.sleep(for: .milliseconds(500))
                        added += 1
                        try? items.InsertAt(0, "NewControl \\(added)")
                        try? deferral?.complete()
                    }
                }
                """,
            wire: { root in
                let container = try root.findName("RC") as! RefreshContainer
                let listView = try root.findName("LV") as! ListView
                let items = single_threaded_observable_vector([
                    "AcrylicBrush", "ColorPicker", "NavigationView", "ParallaxView", "PersonPicture",
                    "PullToRefreshPage", "RatingsControl", "RevealBrush", "TreeView",
                ])!
                listView.itemsSource = items
                var added = 0
                container.refreshRequested.addHandler { _, args in
                    let deferral = try? args?.getDeferral()
                    Task {
                        try? await Task.sleep(for: .milliseconds(500))
                        added += 1
                        try? items.InsertAt(0, "NewControl \(added)")
                        try? deferral?.complete()
                    }
                }
            })
    }

    /// 刷新可视化元素换成一张太阳图：下拉后 800 毫秒在列表顶部插入一项。
    private static func customIcon() -> ControlExample {
        ControlExample(
            header: tr("Custom Icon PullToRefresh"),
            xaml: """
                <Grid
                    xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
                    <RefreshContainer Name="RC2" HorizontalAlignment="Center" VerticalAlignment="Center">
                        <RefreshContainer.Visualizer>
                            <RefreshVisualizer Name="RV2">
                                <RefreshVisualizer.Content>
                                    <Image Name="Icon" Width="35" Height="35"/>
                                </RefreshVisualizer.Content>
                            </RefreshVisualizer>
                        </RefreshContainer.Visualizer>
                        <ListView
                            Name="LV2"
                            Width="200"
                            Height="200"
                            HorizontalAlignment="Center"
                            BorderBrush="{ThemeResource TextControlBorderBrush}"
                            BorderThickness="1"/>
                    </RefreshContainer>
                </Grid>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! Grid
                let container = try root.findName("RC2") as! RefreshContainer
                let visualizer = try root.findName("RV2") as! RefreshVisualizer
                let icon = try root.findName("Icon") as! Image
                let listView = try root.findName("LV2") as! ListView

                // The sample images ship in the app's resource bundle: a black sun on light backgrounds, a white one otherwise
                let showSun = { (theme: ElementTheme) in
                    icon.source = sampleImage(theme == .dark ? "SunWhite" : "SunBlack", type: "png")
                }
                showSun(icon.actualTheme)
                icon.actualThemeChanged.addHandler { _, _ in showSun(icon.actualTheme) }
                // The sun stays upright: its own zero animation replaces the visualizer's rotation
                let keepUpright = {
                    if let visual = try? ElementCompositionPreview.getElementVisual(icon),
                        let still = try? visual.compositor.createExpressionAnimation("0")
                    {
                        try? visual.startAnimation("RotationAngle", still)
                    }
                }
                icon.loaded.addHandler { _, _ in keepUpright() }
                visualizer.refreshStateChanged.addHandler { _, _ in keepUpright() }

                let items = single_threaded_observable_vector(["Mike", "Ben", "Barbra", "Claire", "Justin", "Shawn", "Drew", "Lili"])!
                listView.itemsSource = items
                var added = 0
                container.refreshRequested.addHandler { _, args in
                    let deferral = try? args?.getDeferral()
                    Task {
                        try? await Task.sleep(for: .milliseconds(800))
                        added += 1
                        try? items.InsertAt(0, "New Friend \\(added)")
                        try? deferral?.complete()
                    }
                }
                """,
            wire: { root in
                let container = try root.findName("RC2") as! RefreshContainer
                let visualizer = try root.findName("RV2") as! RefreshVisualizer
                let icon = try root.findName("Icon") as! Image
                let listView = try root.findName("LV2") as! ListView
                let showSun = { (theme: ElementTheme) in
                    icon.source = sampleImage(theme == .dark ? "SunWhite" : "SunBlack", type: "png")
                }
                showSun(icon.actualTheme)
                icon.actualThemeChanged.addHandler { _, _ in showSun(icon.actualTheme) }
                let keepUpright = {
                    if let visual = try? ElementCompositionPreview.getElementVisual(icon),
                        let still = try? visual.compositor.createExpressionAnimation("0")
                    {
                        try? visual.startAnimation("RotationAngle", still)
                    }
                }
                icon.loaded.addHandler { _, _ in keepUpright() }
                visualizer.refreshStateChanged.addHandler { _, _ in keepUpright() }
                let items = single_threaded_observable_vector(["Mike", "Ben", "Barbra", "Claire", "Justin", "Shawn", "Drew", "Lili"])!
                listView.itemsSource = items
                var added = 0
                container.refreshRequested.addHandler { _, args in
                    let deferral = try? args?.getDeferral()
                    Task {
                        try? await Task.sleep(for: .milliseconds(800))
                        added += 1
                        try? items.InsertAt(0, "New Friend \(added)")
                        try? deferral?.complete()
                    }
                }
            })
    }
}
