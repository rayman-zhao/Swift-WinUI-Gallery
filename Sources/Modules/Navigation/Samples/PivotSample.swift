import ControlsModule
import RsUI

/// Pivot 的示例，对应上游 Samples/Pivot/PivotPage.xaml。
enum PivotSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            basic()
        ]
    }

    private static func basic() -> ControlExample {
        ControlExample(
            header: tr("A basic pivot."),
            xaml: """
                <Pivot Title="EMAIL" MinHeight="400">
                    <PivotItem Header="All">
                        <TextBlock Text="all emails go here."/>
                    </PivotItem>
                    <PivotItem Header="Unread">
                        <TextBlock Text="unread emails go here."/>
                    </PivotItem>
                    <PivotItem Header="Flagged">
                        <TextBlock Text="flagged emails go here."/>
                    </PivotItem>
                    <PivotItem Header="Urgent">
                        <TextBlock Text="urgent emails go here."/>
                    </PivotItem>
                </Pivot>
                """)
    }
}
