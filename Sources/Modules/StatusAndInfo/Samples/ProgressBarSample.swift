import ControlsModule
import RsUI
import WinUI

/// ProgressBar 的示例，对应上游 Samples/ProgressBar/ProgressBarPage.xaml。
/// 输出文字上游套 OutputTextBlockStyle（正文样式加 8,8,0,0 的边距），这个样式是上游应用自己的，这里直接写边距。
enum ProgressBarSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            indeterminate(),
            determinate(),
        ]
    }

    private static func indeterminate() -> ControlExample {
        let options: RadioButtons = App.context.requireXaml(withString: progressStateOptionsXAML)
        return ControlExample(
            header: tr("An indeterminate progress bar."),
            xaml: """
                <ProgressBar Width="130" Margin="10,10,0,0" VerticalAlignment="Top" IsIndeterminate="True"/>
                """,
            swift: """
                let progressBar = try XamlReader.load(xaml) as! ProgressBar

                // Options: RadioButtons "Progress state" (Running, Paused, Error)
                let progressState: RadioButtons = options.requireElement("ProgressState")
                progressState.selectionChanged.addHandler { sender, _ in
                    // A click raises SelectionChanged once with -1 before the new selection
                    let index = Int((sender as? RadioButtons)?.selectedIndex ?? 0)
                    guard (0..<3).contains(index) else { return }
                    progressBar.showPaused = index == 1
                    progressBar.showError = index == 2
                }
                """,
            options: options,
            wire: { root in
                let progressBar = root as! ProgressBar

                let progressState: RadioButtons = options.requireElement("ProgressState")
                progressState.selectionChanged.addHandler { sender, _ in
                    // A click raises SelectionChanged once with -1 before the new selection
                    let index = Int((sender as? RadioButtons)?.selectedIndex ?? 0)
                    guard (0..<3).contains(index) else { return }
                    progressBar.showPaused = index == 1
                    progressBar.showError = index == 2
                }
            })
    }

    /// 上游的 Control2Output 没有代码赋值，一直是空的，这里保持一致。
    private static func determinate() -> ControlExample {
        ControlExample(
            header: tr("A determinate progress bar."),
            xaml: """
                <StackPanel Name="Control2" Orientation="Horizontal">
                    <ProgressBar Name="ProgressBar2" Width="130" AutomationProperties.Name="Determinate progress example"/>
                    <TextBlock Name="Control2Output" Width="60" Margin="8,8,0,0" TextAlignment="Center"/>
                    <TextBlock Name="ProgressLabel" Margin="0,0,10,0" VerticalAlignment="Center" Text="Progress"/>
                    <NumberBox Name="ProgressValue" AutomationProperties.Name="NumberBox controlling ProgressBar2 value"
                               Maximum="100" Minimum="0" SpinButtonPlacementMode="Inline" Value="0"/>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let progressBar = try root.findName("ProgressBar2") as! ProgressBar
                let progressValue = try root.findName("ProgressValue") as! NumberBox
                let progressLabel = try root.findName("ProgressLabel") as! TextBlock
                // Upstream: AutomationProperties.LabeledBy="{Binding ElementName=ProgressLabel}"
                try? AutomationProperties.setLabeledBy(progressValue, progressLabel)

                progressValue.valueChanged.addHandler { sender, _ in
                    // An emptied box reports NaN, which is not a valid value: put the box back to 0
                    guard let value = sender?.value, value.isFinite else {
                        sender?.value = 0
                        return
                    }
                    progressBar.value = value
                }
                """,
            wire: { root in
                let root = root as! StackPanel
                let progressBar = try root.findName("ProgressBar2") as! ProgressBar
                let progressValue = try root.findName("ProgressValue") as! NumberBox
                let progressLabel = try root.findName("ProgressLabel") as! TextBlock
                try? AutomationProperties.setLabeledBy(progressValue, progressLabel)

                progressValue.valueChanged.addHandler { sender, _ in
                    guard let value = sender?.value, value.isFinite else {
                        sender?.value = 0
                        return
                    }
                    progressBar.value = value
                }
            })
    }

    // 选项栏不进源码显示，经 requireXaml 加载。
    private static let progressStateOptionsXAML = """
        <RadioButtons xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Name="ProgressState" Header="Progress state">
            <RadioButton Content="Running" IsChecked="True"/>
            <RadioButton Content="Paused"/>
            <RadioButton Content="Error"/>
        </RadioButtons>
        """
}
