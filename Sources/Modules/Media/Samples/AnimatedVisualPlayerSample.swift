import ControlsModule
import RsUI
import WinUI

/// AnimatedVisualPlayer 的示例，对应上游 Samples/AnimatedVisualPlayer/AnimatedVisualPlayerPage.xaml。
/// 上游的动画源是 Lottie-Windows 代码生成的 LottieLogo1（五千行 C#，依赖 Win2D 几何），搬不到 Swift；
/// 这里改用 WinUI 内置的动画源（AnimatedIcon 用的那一组），播放和按钮的用法与上游相同。
/// TODO: 上游四个按钮的 SymbolButtonStyle 是应用资源里的具名样式，松散 XAML 取不到，这里是按钮的默认样式。
enum AnimatedVisualPlayerSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            playback()
        ]
    }

    private static func playback() -> ControlExample {
        ControlExample(
            header: tr("Playback of an animated visual."),
            xaml: """
                <StackPanel HorizontalAlignment="Center">
                    <TextBlock Name="Intro" TextWrapping="WrapWholeWords"><Span xml:space="preserve"><Run>This AnimatedVisualPlayer plays one of the animated visual sources that ship with WinUI, the settings icon that AnimatedIcon uses. An animation created in Adobe After Effects is consumed the same way once </Run><Hyperlink NavigateUri="https://aka.ms/lottie">Lottie-Windows</Hyperlink><Run> has translated it into Microsoft.UI.Composition objects. Since the </Run><Hyperlink NavigateUri="https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.composition.compositionshape">CompositionShapes</Hyperlink><Run> used here are supported on Windows 10 version 17763+, the AnimatedVisualPlayer shows its fallback content when its Source is unavailable.</Run></Span></TextBlock>
                    <Border
                        Width="400"
                        Height="400"
                        Margin="0,20,0,20"
                        Background="{ThemeResource CardBackgroundFillColorDefaultBrush}"
                        BorderBrush="{ThemeResource CardStrokeColorDefaultBrush}"
                        BorderThickness="1">
                        <AnimatedVisualPlayer Name="Player" AutoPlay="False"/>
                    </Border>
                    <Grid
                        Width="400"
                        Margin="12"
                        VerticalAlignment="Center"
                        ColumnSpacing="8">
                        <Grid.ColumnDefinitions>
                            <ColumnDefinition/>
                            <ColumnDefinition/>
                            <ColumnDefinition/>
                            <ColumnDefinition/>
                        </Grid.ColumnDefinitions>
                        <Button
                            Name="PlayButton"
                            HorizontalAlignment="Stretch"
                            AutomationProperties.Name="Play"
                            ToolTipService.ToolTip="Play">
                            <SymbolIcon Symbol="Play"/>
                        </Button>
                        <ToggleButton
                            Name="PauseButton"
                            Grid.Column="1"
                            HorizontalAlignment="Stretch"
                            IsThreeState="False"
                            ToolTipService.ToolTip="Pause">
                            <SymbolIcon Symbol="Pause"/>
                        </ToggleButton>
                        <Button
                            Name="StopButton"
                            Grid.Column="2"
                            HorizontalAlignment="Stretch"
                            AutomationProperties.Name="Stop"
                            ToolTipService.ToolTip="Stop">
                            <SymbolIcon Symbol="Stop"/>
                        </Button>
                        <Button
                            Name="ReverseButton"
                            Grid.Column="3"
                            HorizontalAlignment="Stretch"
                            AutomationProperties.Name="Reverse"
                            ToolTipService.ToolTip="Reverse">
                            <SymbolIcon Symbol="Previous"/>
                        </Button>
                    </Grid>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let intro = try root.findName("Intro") as! TextBlock
                let player = try root.findName("Player") as! AnimatedVisualPlayer
                let playButton = try root.findName("PlayButton") as! Button
                let pauseButton = try root.findName("PauseButton") as! ToggleButton
                let stopButton = try root.findName("StopButton") as! Button
                let reverseButton = try root.findName("ReverseButton") as! Button

                // The built-in sources draw with the Foreground color an AnimatedIcon would pass in: the intro text's color
                let source = AnimatedSettingsVisualSource()
                let applyForeground = { (_ textBlock: TextBlock) in
                    try? source.setColorProperty("Foreground", (textBlock.foreground as! SolidColorBrush).color)
                }
                intro.loaded.addHandler { sender, _ in applyForeground(sender as! TextBlock) }
                intro.actualThemeChanged.addHandler { sender, _ in applyForeground(sender as! TextBlock) }
                player.source = source

                // NOTE: PlaybackRate is live, which means it takes effect even if the animation is playing.
                let play = { (rate: Double) in
                    player.playbackRate = rate
                    if pauseButton.isChecked == true {
                        // Resume playing the animation, if paused.
                        pauseButton.isChecked = false
                    } else if !player.isPlaying {
                        // Play the animation at the currently specified playback rate.
                        Task { try? await player.playAsync(0, 1, false).get() }
                    }
                }

                playButton.click.addHandler { _, _ in play(1) }
                pauseButton.checked.addHandler { _, _ in try? player.pause() }
                pauseButton.unchecked.addHandler { _, _ in try? player.resume() }
                stopButton.click.addHandler { _, _ in
                    // Stop the animation, which completes PlayAsync and resets to the initial frame.
                    try? player.stop()
                    pauseButton.isChecked = false
                }
                reverseButton.click.addHandler { _, _ in play(-1) }
                """,
            wire: { root in
                let intro = try root.findName("Intro") as! TextBlock
                let player = try root.findName("Player") as! AnimatedVisualPlayer
                let playButton = try root.findName("PlayButton") as! Button
                let pauseButton = try root.findName("PauseButton") as! ToggleButton
                let stopButton = try root.findName("StopButton") as! Button
                let reverseButton = try root.findName("ReverseButton") as! Button

                // 内置动画源的前景色不会自己取主题（AnimatedIcon 会替它传）：取说明文字的前景，主题变了再传一次。
                let source = AnimatedSettingsVisualSource()
                let applyForeground = { (_ textBlock: TextBlock) in
                    try? source.setColorProperty("Foreground", (textBlock.foreground as! SolidColorBrush).color)
                }
                intro.loaded.addHandler { sender, _ in applyForeground(sender as! TextBlock) }
                intro.actualThemeChanged.addHandler { sender, _ in applyForeground(sender as! TextBlock) }
                player.source = source

                let play = { (rate: Double) in
                    player.playbackRate = rate
                    if pauseButton.isChecked == true {
                        pauseButton.isChecked = false
                    } else if !player.isPlaying {
                        Task { try? await player.playAsync(0, 1, false).get() }
                    }
                }

                playButton.click.addHandler { _, _ in play(1) }
                pauseButton.checked.addHandler { _, _ in try? player.pause() }
                pauseButton.unchecked.addHandler { _, _ in try? player.resume() }
                stopButton.click.addHandler { _, _ in
                    try? player.stop()
                    pauseButton.isChecked = false
                }
                reverseButton.click.addHandler { _, _ in play(-1) }
            })
    }
}
