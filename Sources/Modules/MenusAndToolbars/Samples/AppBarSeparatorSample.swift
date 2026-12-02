import ControlsModule
import RsUI

/// AppBarSeparator 的示例，对应上游 Samples/AppBarSeparator/AppBarSeparatorPage.xaml。
enum AppBarSeparatorSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            ControlExample(
                header: tr("AppBarButtons separated by AppBarSeparators."),
                xaml: """
                    <CommandBar>
                        <CommandBar.PrimaryCommands>
                            <AppBarButton Icon="AttachCamera" Label="Attach Camera"/>
                            <AppBarSeparator/>
                            <AppBarButton Icon="Like" Label="Like"/>
                            <AppBarButton Icon="Dislike" Label="Dislike"/>
                            <AppBarSeparator/>
                            <AppBarButton Icon="Orientation" Label="Orientation"/>
                        </CommandBar.PrimaryCommands>
                    </CommandBar>
                    """)
        ]
    }
}
