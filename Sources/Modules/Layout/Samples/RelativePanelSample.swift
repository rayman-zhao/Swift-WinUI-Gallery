import ControlsModule
import RsUI
import WinUI

/// RelativePanel 的示例，对应上游 Samples/RelativePanel/RelativePanelPage.xaml。
enum RelativePanelSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            ControlExample(
                header: tr("A RelativePanel control."),
                xaml: """
                    <RelativePanel Width="300">
                        <Rectangle Name="Rectangle1" Width="50" Height="50" Fill="Red"/>
                        <Rectangle Name="Rectangle2" Width="50" Height="50" Margin="8,0,0,0" Fill="Blue"
                                   RelativePanel.RightOf="Rectangle1"/>
                        <Rectangle Name="Rectangle3" Width="50" Height="50" Fill="Green"
                                   RelativePanel.AlignRightWithPanel="True"/>
                        <Rectangle Name="Rectangle4" Width="50" Height="50" Margin="0,8,0,0" Fill="Yellow"
                                   RelativePanel.AlignHorizontalCenterWith="Rectangle3" RelativePanel.Below="Rectangle3"/>
                    </RelativePanel>
                    """)
        ]
    }
}
