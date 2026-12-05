import ControlsModule
import CppWinRT
import Foundation
import RsUI
import UWP
import WinUI
import WindowsFoundation

/// CaptureElementPreview 的示例，对应上游 Samples/CaptureElementPreview/CaptureElementPreviewPage.xaml：
/// MediaCapture 打开摄像头，预览经 MediaSource 交给 MediaPlayerElement 显示。上游的 code-behind（字段和方法）这里是 Camera 对象，
/// 页面显示时启动，离开时释放。
enum CaptureElementPreviewSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        let options: StackPanel = App.context.requireXaml(withString: optionsXAML)
        return [
            ControlExample(
                header: tr("A MediaCapture preview displayed via a MediaPlayerElement."),
                xaml: """
                    <Grid
                        MinWidth="400"
                        MinHeight="300"
                        ColumnDefinitions="*,100"
                        ColumnSpacing="4"
                        RowDefinitions="Auto,*"
                        RowSpacing="10">
                        <TextBlock
                            Name="FrameSourceName"
                            VerticalAlignment="Center"/>
                        <MediaPlayerElement
                            Name="CaptureElement"
                            Grid.Row="1"
                            AutoPlay="True"
                            Stretch="Uniform"/>
                        <TextBlock
                            Name="CapturedText"
                            Grid.Column="1"
                            VerticalAlignment="Center"
                            Text="Captured:"
                            Visibility="Collapsed"/>
                        <Grid
                            Name="CaptureContainer"
                            Grid.Row="1"
                            Grid.Column="1">
                            <ScrollViewer VerticalScrollMode="Enabled">
                                <StackPanel Name="Snapshots" Spacing="2"/>
                            </ScrollViewer>
                        </Grid>
                    </Grid>
                    """,
                swift: """
                    private var groups: [MediaFrameSourceGroup] = []
                    private var mediaCapture: MediaCapture?

                    private func startCaptureElement() async throws {
                        let found = try await MediaFrameSourceGroup.findAllAsync().get()
                        groups = found?.compactMap { $0 } ?? []
                        if groups.isEmpty {
                            frameSourceName.text = "No camera devices found."
                            return
                        }
                        // The box lists the names; the cameras stay in groups, by index
                        cameraSourceComboBox.itemsSource = single_threaded_vector_inspectable(groups.map(\\.displayName))
                        cameraSourceComboBox.selectedIndex = 0
                    }

                    private func cameraSourceComboBox_SelectionChanged(_ sender: Any?) {
                        let index = Int((sender as! ComboBox).selectedIndex)
                        guard groups.indices.contains(index) else { return }
                        Task { await startCapture(groups[index]) }
                    }

                    private func startCapture(_ sourceGroup: MediaFrameSourceGroup) async throws {
                        if let previous = mediaCapture {
                            captureElement.source = nil
                            mediaCapture = nil
                            try? previous.close()
                        }

                        frameSourceName.text = "Viewing: " + sourceGroup.displayName
                        let capture = MediaCapture()
                        let settings = MediaCaptureInitializationSettings()
                        settings.sourceGroup = sourceGroup
                        settings.sharingMode = .sharedReadOnly
                        settings.streamingCaptureMode = .video
                        settings.memoryPreference = .cpu
                        try await capture.initializeAsync(settings).get()
                        mediaCapture = capture

                    // Set the MediaPlayerElement's Source property to the MediaSource for the mediaCapture.
                    let sourceID = sourceGroup.sourceInfos.getAt(0)?.id
                    if let sourceID, let frameSource = try capture.frameSources.lookup(sourceID) {
                            captureElement.source = try MediaSource.createFromMediaFrameSource(frameSource)
                        }
                    }

                    private func capturePhoto_Click() async throws {
                        guard let mediaCapture else { return }

                        // Capture a photo to a stream
                        let format = try ImageEncodingProperties.createJpeg()
                        let stream = InMemoryRandomAccessStream()
                        try await mediaCapture.capturePhotoToStreamAsync(format, stream).get()
                        try stream.seek(0)

                        // Show the photo in an Image element
                        let bitmap = BitmapImage()
                        try await bitmap.setSourceAsync(stream).get()
                        let image = Image()
                        image.source = bitmap
                        try snapshots.children.insertAt(0, image)

                        capturedText.visibility = .visible
                    }

                    private func mirrorToggleSwitch_Toggled(_ sender: Any?) {
                        if (sender as! ToggleSwitch).isOn {
                            // Mirror the preview
                            let scale = ScaleTransform()
                            scale.scaleX = -1
                            captureElement.renderTransform = scale
                            captureElement.renderTransformOrigin = Point(x: 0.5, y: 0.5)
                        } else {
                            captureElement.renderTransform = nil
                        }
                    }
                    """,
                options: options,
                wire: { root in
                    let preview: MediaPlayerElement = root.requireElement("CaptureElement")
                    let camera = Camera(
                        name: root.requireElement("FrameSourceName"), preview: preview,
                        snapshots: root.requireElement("Snapshots"), captured: root.requireElement("CapturedText"))

                    // 快照栏先按固定高度度量，排列时再撑满所在行，照片再多也不会把示例撑高（上游的 ExpandToFillContainer）。
                    let container: Grid = root.requireElement("CaptureContainer")
                    let scroller = container.children[0]
                    container.children.removeAt(0)
                    let expandToFill = ExpandToFillContainer()
                    container.children.append(expandToFill)
                    expandToFill.children.append(scroller)

                    let cameraSource: ComboBox = options.requireElement("CameraSource")
                    // 换数据源时选中项先被清掉，这个 -1 不是选择
                    cameraSource.selectionChanged.addHandler { sender, _ in
                        let index = Int((sender as! ComboBox).selectedIndex)
                        guard index >= 0 else { return }
                        Task { await camera.startCapture(at: index) }
                    }
                    root.loaded.addHandler { sender, _ in
                        let grid = sender as! Grid
                        Task { await camera.findCameras(for: cameraSource, in: grid.xamlRoot) }
                    }
                    root.unloaded.addHandler { _, _ in camera.dispose() }

                    let mirror: ToggleSwitch = options.requireElement("Mirror")
                    mirror.toggled.addHandler { sender, _ in
                        if (sender as! ToggleSwitch).isOn {
                            let scale = ScaleTransform()
                            scale.scaleX = -1
                            preview.renderTransform = scale
                            preview.renderTransformOrigin = Point(x: 0.5, y: 0.5)
                        } else {
                            preview.renderTransform = nil
                        }
                    }
                    let capture: Button = options.requireElement("Capture")
                    capture.click.addHandler { _, _ in Task { await camera.capturePhoto() } }
                })
        ]
    }

    // 选项栏不进源码显示，经 requireXaml 加载。
    private static let optionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Spacing="16">
            <ComboBox Name="CameraSource" Header="Camera source"/>
            <ToggleSwitch Name="Mirror" Header="Mirror preview" ToolTipService.ToolTip="Mirrors only the preview, not captured photos"/>
            <Button Name="Capture" Content="Capture Photo"/>
        </StackPanel>
        """

    /// 摄像头的枚举、打开、拍照和释放。事件处理器都捕获它，它只持有不带事件处理器的元素，不成环。
    private final class Camera {
        private var groups: [MediaFrameSourceGroup] = []
        private var mediaCapture: MediaCapture?
        private let name: TextBlock
        private let preview: MediaPlayerElement
        private let snapshots: StackPanel
        private let captured: TextBlock

        init(name: TextBlock, preview: MediaPlayerElement, snapshots: StackPanel, captured: TextBlock) {
            self.name = name
            self.preview = preview
            self.snapshots = snapshots
            self.captured = captured
        }

        /// 页面显示时枚举摄像头，第一个开始预览。被拒绝访问时给出隐私设置的入口。
        func findCameras(for cameraSource: ComboBox, in xamlRoot: XamlRoot?) async {
            do {
                let found = try await MediaFrameSourceGroup.findAllAsync().get()
                groups = found?.compactMap { $0 } ?? []
                if groups.isEmpty {
                    name.text = "No camera devices found."
                    return
                }
                // DisplayMemberPath 要靠 XAML 元数据读条目的属性，这里没有：组合框显示名字，摄像头按序号留在 groups 里
                cameraSource.itemsSource = single_threaded_vector_inspectable(groups.map(\.displayName))
                cameraSource.selectedIndex = 0
            } catch let error as WindowsFoundation.Error where error.hr == E_ACCESSDENIED {
                let dialog = ContentDialog()
                dialog.title = "Camera access denied"
                dialog.content = "Please enable camera access in the privacy settings."
                dialog.primaryButtonText = "Privacy Settings"
                dialog.closeButtonText = "Cancel"
                dialog.defaultButton = .primary
                dialog.xamlRoot = xamlRoot
                dialog.requestedTheme = name.actualTheme
                let result = try? await dialog.showAsync().get()
                if result == .primary {
                    _ = try? Launcher.launchUriAsync(Uri("ms-settings:privacy-webcam"))
                }
            } catch {
                let dialog = ContentDialog()
                dialog.title = "Error"
                dialog.content = String(describing: error)
                dialog.closeButtonText = "OK"
                dialog.xamlRoot = xamlRoot
                dialog.requestedTheme = name.actualTheme
                _ = try? await dialog.showAsync().get()
            }
        }

        func startCapture(at index: Int) async {
            guard groups.indices.contains(index) else { return }
            do {
                if let previous = mediaCapture {
                    preview.source = nil
                    mediaCapture = nil
                    try? previous.close()
                }

                let group = groups[index]
                name.text = "Viewing: " + group.displayName
                let capture = MediaCapture()
                let settings = MediaCaptureInitializationSettings()
                settings.sourceGroup = group
                settings.sharingMode = .sharedReadOnly
                settings.streamingCaptureMode = .video
                settings.memoryPreference = .cpu
                try await capture.initializeAsync(settings).get()
                mediaCapture = capture

                // Set the MediaPlayerElement's Source property to the MediaSource for the mediaCapture.
                if let sourceID = group.sourceInfos.getAt(0)?.id,
                    let frameSource = capture.frameSources.lookup(sourceID)
                {
                    preview.source = try MediaSource.createFromMediaFrameSource(frameSource)
                }
            } catch {
                name.text = "Error: " + String(describing: error)
            }
        }

        func capturePhoto() async {
            guard let mediaCapture else { return }
            do {
                let format = try ImageEncodingProperties.createJpeg()
                let stream = InMemoryRandomAccessStream()
                try await mediaCapture.capturePhotoToStreamAsync(format, stream).get()
                try stream.seek(0)

                let bitmap = BitmapImage()
                try await bitmap.setSourceAsync(stream).get()
                let image = Image()
                image.source = bitmap
                snapshots.children.insertAt(0, image)
                captured.visibility = .visible
            } catch {
                // 拍照在 Task 里进行，错误不会自己冒到界面上
                name.text = "Error: " + String(describing: error)
            }
        }

        /// 离开页面时释放设备。推迟到离开页面的处理结束之后再关，导航不被它挡住。
        /// 上游把 Dispose 放到后台线程；TODO: 这里不行——投影的接口视图在首次使用时才 QI，只能在创建它的线程上做，
        /// MediaCapture 换线程调用报 RPC_E_WRONG_THREAD，所以在主线程关（约 0.36 秒）。
        func dispose() {
            guard let capture = mediaCapture else { return }
            mediaCapture = nil
            preview.source = nil
            Task {
                try? capture.close()
            }
        }
    }

    /// 上游的 ExpandToFillContainer：按固定高度度量，排列时撑满行给的高度。
    private final class ExpandToFillContainer: Grid, @unchecked Sendable {
        nonisolated override init() {
            super.init()
        }

        override func measureOverride(_ availableSize: Size) throws -> Size {
            // Measure with the minimum height so it will just expand to whatever space is available.
            try super.measureOverride(Size(width: availableSize.width, height: 100))
        }
    }
}
