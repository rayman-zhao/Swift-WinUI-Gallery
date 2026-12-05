import ControlsModule
import RsUI
import WinUI

/// Sound 的示例，对应上游 Samples/Sound/SoundPage.xaml。ElementSoundPlayer 是纯代码 API，上游的示例源码只有 C#；
/// 这里演示区由代码构建（片段不进源码页），源码页只显示 Swift。
enum SoundSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        let soundToggle = ToggleSwitch()
        soundToggle.offContent = "Sound Off"
        soundToggle.onContent = "Sound On"
        soundToggle.isOn = ElementSoundPlayer.state == .on

        let spatialAudioPanel: StackPanel = App.context.requireXaml(withString: spatialAudioXAML)
        let spatialAudioBox: CheckBox = spatialAudioPanel.requireElement("SpatialAudioBox")
        spatialAudioBox.isChecked = ElementSoundPlayer.spatialAudioMode == .on && soundToggle.isOn

        soundToggle.toggled.addHandler { sender, _ in
            let on = (sender as! ToggleSwitch).isOn
            spatialAudioBox.isEnabled = on
            ElementSoundPlayer.state = on ? .on : .off
            if !on {
                spatialAudioBox.isChecked = false
                ElementSoundPlayer.spatialAudioMode = .off
            }
        }
        // 上游这两个处理器读的是示例 1 的开关；它与 ElementSoundPlayer.state 总是一起变化，读全局状态即可，两个示例互不引用。
        spatialAudioBox.checked.addHandler { _, _ in
            guard ElementSoundPlayer.state == .on else { return }
            ElementSoundPlayer.spatialAudioMode = .on
        }
        spatialAudioBox.unchecked.addHandler { _, _ in
            guard ElementSoundPlayer.state == .on else { return }
            ElementSoundPlayer.spatialAudioMode = .off
        }

        return [
            ControlExample(
                header: tr("Toggling Sound"),
                swift: """
                    ElementSoundPlayer.state = .off
                    ElementSoundPlayer.state = .on
                    """,
                make: { soundToggle }),
            ControlExample(
                header: tr("Toggling Spatial Audio"),
                swift: """
                    ElementSoundPlayer.state = .on
                    ElementSoundPlayer.spatialAudioMode = .on
                    """,
                make: { spatialAudioPanel }),
            playSpecificSystemSound(),
        ]
    }

    private static func playSpecificSystemSound() -> ControlExample {
        ControlExample(
            header: tr("Play Specific System Sound"),
            swift: """
                ElementSoundPlayer.state = .on

                try ElementSoundPlayer.play(.focus)
                try ElementSoundPlayer.play(.invoke)
                try ElementSoundPlayer.play(.show)
                try ElementSoundPlayer.play(.hide)
                try ElementSoundPlayer.play(.movePrevious)
                try ElementSoundPlayer.play(.moveNext)
                try ElementSoundPlayer.play(.goBack)
                """,
            make: {
                let panel: StackPanel = App.context.requireXaml(withString: soundsXAML)
                // 上游把 ElementSoundKind 的序号放在按钮的 Tag 里；这里按钮按序号起名，直接对应到枚举值。
                let kinds: [ElementSoundKind] = [.focus, .invoke, .show, .hide, .movePrevious, .moveNext, .goBack]
                for (index, kind) in kinds.enumerated() {
                    let button: Button = panel.requireElement("Sound\(index)")
                    button.click.addHandler { _, _ in try? ElementSoundPlayer.play(kind) }
                }
                return panel
            })
    }

    private static let spatialAudioXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
            <CheckBox Name="SpatialAudioBox" Content="Enable Spatial Audio" IsEnabled="False"/>
            <TextBlock Margin="0,5,0,0" FontStyle="Italic" Foreground="{ThemeResource TextFillColorSecondaryBrush}"
                       Style="{ThemeResource CaptionTextBlockStyle}" Text="Can only enable spatial audio when sound is on!"/>
        </StackPanel>
        """

    // ElementSoundMode="Off"：按钮自己不再播 Invoke 音效，只播处理器点的那一个。
    private static let soundsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Orientation="Vertical" Spacing="5">
            <Button Name="Sound0" Content="&#x25B6; Focus" ElementSoundMode="Off" AutomationProperties.Name="Focus"/>
            <Button Name="Sound1" Content="&#x25B6; Invoke" ElementSoundMode="Off" AutomationProperties.Name="Invoke"/>
            <Button Name="Sound2" Content="&#x25B6; Show" ElementSoundMode="Off" AutomationProperties.Name="Show"/>
            <Button Name="Sound3" Content="&#x25B6; Hide" ElementSoundMode="Off" AutomationProperties.Name="Hide"/>
            <Button Name="Sound4" Content="&#x25B6; MovePrevious" ElementSoundMode="Off" AutomationProperties.Name="MovePrevious"/>
            <Button Name="Sound5" Content="&#x25B6; MoveNext" ElementSoundMode="Off" AutomationProperties.Name="MoveNext"/>
            <Button Name="Sound6" Content="&#x25B6; GoBack" ElementSoundMode="Off" AutomationProperties.Name="GoBack"/>
        </StackPanel>
        """
}
