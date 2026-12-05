import ControlsModule
import Foundation
import RsUI
import UWP
import WinAppSDK
import WinUI
import WindowsFoundation

/// MediaPlayerElement 的示例，对应上游 Samples/MediaPlayerElement/MediaPlayerElementPage.xaml。视频在资源包里，ms-appx 寻址不到，源在代码里建。
/// 上游在页面的 OnNavigatedTo / OnNavigatedFrom 里播放和暂停，这里对应元素的 loaded / unloaded。
enum MediaPlayerElementSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            transportControls(),
            autoplay(),
        ]
    }

    private static func transportControls() -> ControlExample {
        let openFile = Button()
        openFile.content = "Open a file"
        return ControlExample(
            header: tr("A MediaPlayerElement with transport controls."),
            xaml: """
                <MediaPlayerElement
                    Name="Player1"
                    MaxWidth="400"
                    AreTransportControlsEnabled="True"
                    AutoPlay="False"/>
                """,
            swift: """
                let player = try XamlReader.load(xaml) as! MediaPlayerElement
                // ladybug.wmv ships in the app's resource bundle
                let path = App.context.resourceBundle.path(forResource: "ladybug", ofType: "wmv")!
                player.source = try MediaSource.createFromUri(Uri(URL(fileURLWithPath: path).absoluteString))

                let openFile = Button()
                openFile.content = "Open a file"
                openFile.click.addHandler { sender, _ in
                    let windowId = (sender as! Button).xamlRoot!.contentIslandEnvironment!.appWindowId
                    let picker = WinAppSDK.FileOpenPicker(windowId)
                    Task {
                        guard let file = try? await picker.pickSingleFileAsync().get(),
                              let storageFile = try? await StorageFile.getFileFromPathAsync(file.path).get()
                        else { return }
                        player.source = try? MediaSource.createFromStorageFile(storageFile)
                    }
                }

                // Pause while the page is not on screen
                player.unloaded.addHandler { sender, _ in
                    try? (sender as! MediaPlayerElement).mediaPlayer?.pause()
                }
                """,
            options: openFile,
            wire: { root in
                let player = root as! MediaPlayerElement
                let path = App.context.resourceBundle.path(forResource: "ladybug", ofType: "wmv")!
                player.source = try MediaSource.createFromUri(Uri(URL(fileURLWithPath: path).absoluteString))
                openFile.click.addHandler { sender, _ in
                    let windowId = (sender as! Button).xamlRoot!.contentIslandEnvironment!.appWindowId
                    let picker = WinAppSDK.FileOpenPicker(windowId)
                    Task {
                        guard let file = try? await picker.pickSingleFileAsync().get(),
                            let storageFile = try? await StorageFile.getFileFromPathAsync(file.path).get()
                        else { return }
                        player.source = try? MediaSource.createFromStorageFile(storageFile)
                    }
                }
                player.unloaded.addHandler { sender, _ in
                    try? (sender as! MediaPlayerElement).mediaPlayer?.pause()
                }
            })
    }

    private static func autoplay() -> ControlExample {
        ControlExample(
            header: tr("A MediaPlayerElement that autoplays the video."),
            xaml: """
                <MediaPlayerElement
                    Name="Player2"
                    MaxWidth="400"
                    AutoPlay="True"/>
                """,
            swift: """
                let player = try XamlReader.load(xaml) as! MediaPlayerElement
                // fishes.wmv ships in the app's resource bundle
                let path = App.context.resourceBundle.path(forResource: "fishes", ofType: "wmv")!
                player.source = try MediaSource.createFromUri(Uri(URL(fileURLWithPath: path).absoluteString))

                // Pause while the page is not on screen, play again when it returns
                player.loaded.addHandler { sender, _ in
                    try? (sender as! MediaPlayerElement).mediaPlayer?.play()
                }
                player.unloaded.addHandler { sender, _ in
                    try? (sender as! MediaPlayerElement).mediaPlayer?.pause()
                }
                """,
            wire: { root in
                let player = root as! MediaPlayerElement
                let path = App.context.resourceBundle.path(forResource: "fishes", ofType: "wmv")!
                player.source = try MediaSource.createFromUri(Uri(URL(fileURLWithPath: path).absoluteString))
                player.loaded.addHandler { sender, _ in
                    try? (sender as! MediaPlayerElement).mediaPlayer?.play()
                }
                player.unloaded.addHandler { sender, _ in
                    try? (sender as! MediaPlayerElement).mediaPlayer?.pause()
                }
            })
    }
}
