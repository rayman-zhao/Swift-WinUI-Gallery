import ControlsModule
import RsUI
import WinUI

/// ToolTip 的示例，对应上游 Samples/ToolTip/ToolTipPage.xaml。前两个示例上游没有代码。
enum ToolTipSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            simple(),
            offset(),
            placementRect(),
        ]
    }

    private static func simple() -> ControlExample {
        ControlExample(
            header: tr("A button with a simple ToolTip."),
            xaml: """
                <Button Content="Show a simple ToolTip." ToolTipService.ToolTip="Simple ToolTip"/>
                """)
    }

    private static func offset() -> ControlExample {
        ControlExample(
            header: tr("A TextBlock with an offset ToolTip."),
            xaml: """
                <TextBlock Text="TextBlock with an offset ToolTip.">
                    <ToolTipService.ToolTip>
                        <ToolTip Content="Offset information." VerticalOffset="-80"/>
                    </ToolTipService.ToolTip>
                </TextBlock>
                """)
    }

    private static func placementRect() -> ControlExample {
        ControlExample(
            header: tr("An Image with a ToolTip using PlacementRect."),
            xaml: """
                <Image Name="textBoxToPlace" Width="400" Height="266">
                    <ToolTipService.ToolTip>
                        <ToolTip PlacementRect="0,0,400,266" AutomationProperties.FullDescription="Non-occluding tooltip"
                                 Content="Non-occluding information." Placement="Right"/>
                    </ToolTipService.ToolTip>
                </Image>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! Image
                // Upstream: Source="/Assets/SampleMedia/cliff.jpg"; sample images are loaded from the app's resource bundle
                root.source = sampleImage("cliff")
                """,
            wire: { root in
                (root as! Image).source = sampleImage("cliff")
            })
    }
}
