import ControlsModule
import RsUI
import WinUI

/// PipsPager 的示例，对应上游 Samples/PipsPager/PipsPagerPage.xaml。
/// TODO: 上游在 SelectedIndexChanged 里用 UIHelper.AnnounceActionForAccessibility 播报“Page x of y selected”；这里没有播报（投影有 `AutomationPeer.raiseNotificationEvent`）。
enum PipsPagerSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            integratedFlipView(),
            withOptions(),
        ]
    }

    /// 上游用双向绑定把 SelectedPageIndex 和 FlipView 的 SelectedIndex 连起来，NumberOfPages 取图片数。
    /// 这里两个控件在各自的事件里更新对方：FlipView 的处理器持有 PipsPager，PipsPager 的处理器按名字查找 FlipView——
    /// 挂在控件自身事件上的处理器不能捕获它，两个处理器互相捕获对方的控件同样成环。
    private static func integratedFlipView() -> ControlExample {
        ControlExample(
            header: tr("PipsPager integrated with a FlipView"),
            xaml: """
                <StackPanel>
                    <FlipView
                        Name="Gallery"
                        Height="270"
                        MaxWidth="400"
                        AutomationProperties.AutomationControlType="List"
                        AutomationProperties.LocalizedControlType="list">
                        <Image Name="LandscapeImage1"/>
                        <Image Name="LandscapeImage2"/>
                        <Image Name="LandscapeImage3"/>
                        <Image Name="LandscapeImage4"/>
                        <Image Name="LandscapeImage5"/>
                        <Image Name="LandscapeImage6"/>
                        <Image Name="LandscapeImage7"/>
                        <Image Name="LandscapeImage8"/>
                    </FlipView>
                    <PipsPager
                        Name="FlipViewPipsPager"
                        Margin="0,12,0,0"
                        HorizontalAlignment="Center"
                        NumberOfPages="8"/>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let flipView = try root.findName("Gallery") as! FlipView
                let pipsPager = try root.findName("FlipViewPipsPager") as! PipsPager

                // The sample images ship in the app's resource bundle
                for number in 1...8 {
                    flipView.image("LandscapeImage\\(number)").source = sampleImage("LandscapeImage\\(number)")
                }

                // Upstream binds SelectedPageIndex to the FlipView's SelectedIndex both ways; each control updates the
                // other in its event. The FlipView is looked up by name: two handlers capturing each other's control
                // would keep both alive after the page is gone.
                flipView.selectionChanged.addHandler { sender, _ in
                    pipsPager.selectedPageIndex = (sender as! FlipView).selectedIndex
                }
                pipsPager.selectedIndexChanged.addHandler { sender, _ in
                    let pager = sender!
                    (try pager.findName("Gallery") as! FlipView).selectedIndex = pager.selectedPageIndex
                }
                """,
            wire: { root in
                let flipView: FlipView = try root.findName("Gallery") as! FlipView
                let pipsPager: PipsPager = try root.findName("FlipViewPipsPager") as! PipsPager
                for number in 1...8 {
                    flipView.image("LandscapeImage\(number)").source = sampleImage("LandscapeImage\(number)")
                }
                flipView.selectionChanged.addHandler { sender, _ in
                    pipsPager.selectedPageIndex = (sender as! FlipView).selectedIndex
                }
                pipsPager.selectedIndexChanged.addHandler { sender, _ in
                    let pager = sender!
                    (try pager.findName("Gallery") as! FlipView).selectedIndex = pager.selectedPageIndex
                }
            })
    }

    /// 选项栏是方向、上一页/下一页按钮可见性、Wrap 模式四个下拉框。上游用 Substitutions 把所选值写回显示的源码，这里的源码是静态的。
    private static func withOptions() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: optionsXAML)
        return ControlExample(
            header: tr("PipsPager with options to change its orientation, button visibility, and wrap mode."),
            xaml: """
                <PipsPager
                    Name="PipsPager2"
                    NumberOfPages="10"
                    Orientation="Horizontal"
                    PreviousButtonVisibility="Visible"
                    NextButtonVisibility="Visible"
                    WrapMode="None"/>
                """,
            swift: """
                let pipsPager = try XamlReader.load(xaml) as! PipsPager
                let orientation: ComboBox = options.requireElement("Orientation")
                let previousButtonVisibility: ComboBox = options.requireElement("PreviousButtonVisibility")
                let nextButtonVisibility: ComboBox = options.requireElement("NextButtonVisibility")
                let wrapMode: ComboBox = options.requireElement("WrapMode")

                // Each enum's values follow the order of the items listed in its combo box
                orientation.selectionChanged.addHandler { sender, _ in
                    pipsPager.orientation = [Orientation.horizontal, .vertical][Int((sender as! ComboBox).selectedIndex)]
                }
                previousButtonVisibility.selectionChanged.addHandler { sender, _ in
                    let values: [PipsPagerButtonVisibility] = [.visible, .visibleOnPointerOver, .collapsed]
                    pipsPager.previousButtonVisibility = values[Int((sender as! ComboBox).selectedIndex)]
                }
                nextButtonVisibility.selectionChanged.addHandler { sender, _ in
                    let values: [PipsPagerButtonVisibility] = [.visible, .visibleOnPointerOver, .collapsed]
                    pipsPager.nextButtonVisibility = values[Int((sender as! ComboBox).selectedIndex)]
                }
                wrapMode.selectionChanged.addHandler { sender, _ in
                    pipsPager.wrapMode = [PipsPagerWrapMode.none, .wrap][Int((sender as! ComboBox).selectedIndex)]
                }
                """,
            options: options,
            wire: { root in
                let pipsPager = root as! PipsPager
                let orientation: ComboBox = options.requireElement("Orientation")
                let previousButtonVisibility: ComboBox = options.requireElement("PreviousButtonVisibility")
                let nextButtonVisibility: ComboBox = options.requireElement("NextButtonVisibility")
                let wrapMode: ComboBox = options.requireElement("WrapMode")
                orientation.selectionChanged.addHandler { sender, _ in
                    pipsPager.orientation = [Orientation.horizontal, .vertical][Int((sender as! ComboBox).selectedIndex)]
                }
                previousButtonVisibility.selectionChanged.addHandler { sender, _ in
                    let values: [PipsPagerButtonVisibility] = [.visible, .visibleOnPointerOver, .collapsed]
                    pipsPager.previousButtonVisibility = values[Int((sender as! ComboBox).selectedIndex)]
                }
                nextButtonVisibility.selectionChanged.addHandler { sender, _ in
                    let values: [PipsPagerButtonVisibility] = [.visible, .visibleOnPointerOver, .collapsed]
                    pipsPager.nextButtonVisibility = values[Int((sender as! ComboBox).selectedIndex)]
                }
                wrapMode.selectionChanged.addHandler { sender, _ in
                    pipsPager.wrapMode = [PipsPagerWrapMode.none, .wrap][Int((sender as! ComboBox).selectedIndex)]
                }
            })
    }

    // 选项栏不进源码显示，经 requireXaml 加载。
    private static let optionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
            <ComboBox Name="Orientation" Header="Orientation" SelectedIndex="0">
                <ComboBoxItem>Horizontal</ComboBoxItem>
                <ComboBoxItem>Vertical</ComboBoxItem>
            </ComboBox>
            <ComboBox Name="PreviousButtonVisibility" Header="Previous Button Visibility" SelectedIndex="0">
                <ComboBoxItem>Visible</ComboBoxItem>
                <ComboBoxItem>VisibleOnPointerOver</ComboBoxItem>
                <ComboBoxItem>Collapsed</ComboBoxItem>
            </ComboBox>
            <ComboBox Name="NextButtonVisibility" Header="Next Button Visibility" SelectedIndex="0">
                <ComboBoxItem>Visible</ComboBoxItem>
                <ComboBoxItem>VisibleOnPointerOver</ComboBoxItem>
                <ComboBoxItem>Collapsed</ComboBoxItem>
            </ComboBox>
            <ComboBox Name="WrapMode" Header="Wrap Mode" SelectedIndex="0">
                <ComboBoxItem>None</ComboBoxItem>
                <ComboBoxItem>Wrap</ComboBoxItem>
            </ComboBox>
        </StackPanel>
        """
}
