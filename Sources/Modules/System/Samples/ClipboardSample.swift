import ControlsModule
import Foundation
import RsUI
import UWP
import WinAppSDK
import WinUI
import WindowsFoundation

/// Clipboard 的示例，对应上游 Samples/Clipboard/ClipboardPage.xaml。
/// TODO: 上游每步操作后用 UIHelper.AnnounceActionForAccessibility 向屏幕阅读器播报结果；这里没有播报（投影有 `AutomationPeer.raiseNotificationEvent`）。
enum ClipboardSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            copyText(),
            pasteText(),
            copyPasteImage(),
            copyPasteFiles(),
            historyRoamingOptions(),
            otherOperations(),
        ]
    }

    private static func copyText() -> ControlExample {
        ControlExample(
            header: tr("Copy text to the Clipboard"),
            xaml: """
                <StackPanel VerticalAlignment="Top">
                    <StackPanel Orientation="Horizontal">
                        <Button Name="CopyText" Margin="0,0,0,10" Content="Copy Text to the Clipboard"/>
                        <TextBlock Name="ConfirmationTextBlock" Padding="20,5,0,0" Text="Text copied to clipboard!"
                                   Visibility="Collapsed"/>
                    </StackPanel>
                    <RichEditBox Name="richEditBox" Width="800" Height="100" AutomationProperties.Name="editor with custom menu"/>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let richEditBox = try root.findName("richEditBox") as! RichEditBox
                let confirmationTextBlock = try root.findName("ConfirmationTextBlock") as! TextBlock
                try richEditBox.document.setText(.none, "This text will be copied to the clipboard.")

                let copyText = try root.findName("CopyText") as! Button
                copyText.click.addHandler { _, _ in
                    var text = ""
                    try? richEditBox.document.getText(.none, &text)

                    let package = DataPackage()
                    try? package.setText(text)
                    try? Clipboard.setContent(package)

                    // Hide the confirmation text again after two seconds
                    confirmationTextBlock.visibility = .visible
                    Task {
                        try? await Task.sleep(for: .seconds(2))
                        confirmationTextBlock.visibility = .collapsed
                    }
                }
                """,
            wire: { root in
                let richEditBox = try root.findName("richEditBox") as! RichEditBox
                let confirmationTextBlock = try root.findName("ConfirmationTextBlock") as! TextBlock
                try richEditBox.document.setText(.none, "This text will be copied to the clipboard.")

                let copyText = try root.findName("CopyText") as! Button
                copyText.click.addHandler { _, _ in
                    var text = ""
                    try? richEditBox.document.getText(.none, &text)

                    let package = DataPackage()
                    try? package.setText(text)
                    try? Clipboard.setContent(package)

                    // Hide the confirmation text again after two seconds
                    confirmationTextBlock.visibility = .visible
                    Task {
                        try? await Task.sleep(for: .seconds(2))
                        confirmationTextBlock.visibility = .collapsed
                    }
                }
            })
    }

    private static func pasteText() -> ControlExample {
        ControlExample(
            header: tr("Paste text from the Clipboard"),
            xaml: """
                <StackPanel VerticalAlignment="Top">
                    <Button Name="PasteText" Margin="0,0,0,10" Content="Paste Text from the Clipboard"/>
                    <TextBlock Padding="5,5,0,0">
                        <Underline>Clipboard:</Underline>
                    </TextBlock>
                    <TextBlock Name="PasteClipboard2" Padding="5,5,0,0" Text="Click the button!" TextWrapping="Wrap"/>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let pasteClipboard2 = try root.findName("PasteClipboard2") as! TextBlock

                let pasteText = try root.findName("PasteText") as! Button
                pasteText.click.addHandler { _, _ in
                    guard let package = try? Clipboard.getContent(),
                          (try? package.contains(StandardDataFormats.text)) == true
                    else { return }
                    Task {
                        if let text = try? await package.getTextAsync().get() {
                            pasteClipboard2.text = text
                        }
                    }
                }
                """,
            wire: { root in
                let pasteClipboard2 = try root.findName("PasteClipboard2") as! TextBlock

                let pasteText = try root.findName("PasteText") as! Button
                pasteText.click.addHandler { _, _ in
                    guard let package = try? Clipboard.getContent(),
                        (try? package.contains(StandardDataFormats.text)) == true
                    else { return }
                    Task {
                        if let text = try? await package.getTextAsync().get() {
                            pasteClipboard2.text = text
                        }
                    }
                }
            })
    }

    private static func copyPasteImage() -> ControlExample {
        ControlExample(
            header: tr("Copy and paste an image"),
            xaml: """
                <StackPanel VerticalAlignment="Top" Spacing="10">
                    <Image Name="SourceImage" Width="200" Height="150" HorizontalAlignment="Left"
                           AutomationProperties.Name="Source image to copy" Stretch="UniformToFill"/>
                    <StackPanel Orientation="Horizontal" Spacing="8">
                        <Button Name="CopyImage" Content="Copy Image to Clipboard"/>
                        <Button Name="PasteImage" Content="Paste Image from Clipboard"/>
                    </StackPanel>
                    <TextBlock Name="ImageStatusText" Foreground="{ThemeResource SystemFillColorSuccessBrush}" Visibility="Collapsed"/>
                    <Image Name="PastedImage" Width="200" Height="150" HorizontalAlignment="Left"
                           AutomationProperties.Name="Pasted image from clipboard" Stretch="UniformToFill" Visibility="Collapsed"/>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let imageStatusText = try root.findName("ImageStatusText") as! TextBlock
                let pastedImage = try root.findName("PastedImage") as! Image

                // rainier.jpg ships in the app's resource bundle
                (try root.findName("SourceImage") as! Image).source = sampleImage("rainier")
                let imagePath = App.context.resourceBundle.path(forResource: "rainier", ofType: "jpg")!

                let copyImage = try root.findName("CopyImage") as! Button
                copyImage.click.addHandler { _, _ in
                    Task {
                        do {
                            // CreateFromUri takes ms-appx and http(s) addresses only. The StorageFile route wants backslashes, and
                            // the bundle's path is spelled with forward slashes.
                            let file = try await StorageFile.getFileFromPathAsync(imagePath.replacingOccurrences(of: "/", with: "\\\\")).get()
                            let streamReference = try RandomAccessStreamReference.createFromFile(file)
                            let package = DataPackage()
                            try package.setBitmap(streamReference)
                            let copied = try Clipboard.setContentWithOptions(package, nil)
                            imageStatusText.text = copied ? "Image copied to clipboard." : "Error copying image to clipboard."
                        } catch {
                            imageStatusText.text = "Error copying image to clipboard: \\(error)"
                        }
                        imageStatusText.visibility = .visible
                    }
                }

                let pasteImage = try root.findName("PasteImage") as! Button
                pasteImage.click.addHandler { _, _ in
                    Task {
                        guard let package = try? Clipboard.getContent(),
                              (try? package.contains(StandardDataFormats.bitmap)) == true
                        else {
                            imageStatusText.text = "Bitmap format is not available in the clipboard."
                            imageStatusText.visibility = .visible
                            pastedImage.visibility = .collapsed
                            return
                        }
                        do {
                            guard let imageReference = try await package.getBitmapAsync().get(),
                                  let imageStream = try await imageReference.openReadAsync().get()
                            else { return }
                            defer { try? imageStream.close() }

                            let bitmapImage = BitmapImage()
                            try bitmapImage.setSource(imageStream)
                            pastedImage.source = bitmapImage
                            pastedImage.visibility = .visible
                            imageStatusText.text = "Image pasted from clipboard."
                        } catch {
                            imageStatusText.text = "Error pasting image: \\(error)"
                        }
                        imageStatusText.visibility = .visible
                    }
                }
                """,
            wire: { root in
                let imageStatusText = try root.findName("ImageStatusText") as! TextBlock
                let pastedImage = try root.findName("PastedImage") as! Image

                (try root.findName("SourceImage") as! Image).source = sampleImage("rainier")
                let imagePath = App.context.resourceBundle.path(forResource: "rainier", ofType: "jpg")!

                let copyImage = try root.findName("CopyImage") as! Button
                copyImage.click.addHandler { _, _ in
                    Task {
                        do {
                            // CreateFromUri takes ms-appx and http(s) addresses only. The StorageFile route wants backslashes, and
                            // the bundle's path is spelled with forward slashes.
                            let file = try await StorageFile.getFileFromPathAsync(imagePath.replacingOccurrences(of: "/", with: "\\")).get()
                            let streamReference = try RandomAccessStreamReference.createFromFile(file)
                            let package = DataPackage()
                            try package.setBitmap(streamReference)
                            let copied = try Clipboard.setContentWithOptions(package, nil)
                            imageStatusText.text = copied ? "Image copied to clipboard." : "Error copying image to clipboard."
                        } catch {
                            imageStatusText.text = "Error copying image to clipboard: \(error)"
                        }
                        imageStatusText.visibility = .visible
                    }
                }

                let pasteImage = try root.findName("PasteImage") as! Button
                pasteImage.click.addHandler { _, _ in
                    Task {
                        guard let package = try? Clipboard.getContent(),
                            (try? package.contains(StandardDataFormats.bitmap)) == true
                        else {
                            imageStatusText.text = "Bitmap format is not available in the clipboard."
                            imageStatusText.visibility = .visible
                            pastedImage.visibility = .collapsed
                            return
                        }
                        do {
                            guard let imageReference = try await package.getBitmapAsync().get(),
                                let imageStream = try await imageReference.openReadAsync().get()
                            else { return }
                            defer { try? imageStream.close() }

                            let bitmapImage = BitmapImage()
                            try bitmapImage.setSource(imageStream)
                            pastedImage.source = bitmapImage
                            pastedImage.visibility = .visible
                            imageStatusText.text = "Image pasted from clipboard."
                        } catch {
                            imageStatusText.text = "Error pasting image: \(error)"
                        }
                        imageStatusText.visibility = .visible
                    }
                }
            })
    }

    private static func copyPasteFiles() -> ControlExample {
        ControlExample(
            header: tr("Copy and paste files"),
            xaml: """
                <StackPanel VerticalAlignment="Top" Spacing="10">
                    <StackPanel Orientation="Horizontal" Spacing="8">
                        <Button Name="CopyFiles" Content="Copy Files to Clipboard"/>
                        <Button Name="PasteFiles" Content="Paste Files from Clipboard"/>
                    </StackPanel>
                    <TextBlock Name="FilesStatusText" TextWrapping="Wrap"/>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let filesStatusText = try root.findName("FilesStatusText") as! TextBlock

                let copyFiles = try root.findName("CopyFiles") as! Button
                copyFiles.click.addHandler { sender, _ in
                    let windowId = (sender as! Button).xamlRoot!.contentIslandEnvironment!.appWindowId
                    let filePicker = WinAppSDK.FileOpenPicker(windowId)
                    filePicker.fileTypeFilter.append("*")

                    Task {
                        // The picker returns paths; the clipboard takes storage items
                        guard let pickedFiles = try? await filePicker.pickMultipleFilesAsync().get(),
                              pickedFiles.size > 0
                        else { return }
                        var storageItems: [IStorageItem?] = []
                        for index in 0..<pickedFiles.size {
                            if let file = pickedFiles.getAt(index),
                               let storageFile = try? await StorageFile.getFileFromPathAsync(file.path).get() {
                                storageItems.append(storageFile)
                            }
                        }

                        let package = DataPackage()
                        try? package.setStorageItems(storageItems.toVector())
                        package.requestedOperation = .copy
                        if (try? Clipboard.setContentWithOptions(package, nil)) == true {
                            filesStatusText.text = "\\(pickedFiles.size) file(s) copied to clipboard."
                        } else {
                            filesStatusText.text = "Error copying files to clipboard."
                        }
                    }
                }

                let pasteFiles = try root.findName("PasteFiles") as! Button
                pasteFiles.click.addHandler { _, _ in
                    Task {
                        guard let package = try? Clipboard.getContent(),
                              (try? package.contains(StandardDataFormats.storageItems)) == true
                        else {
                            filesStatusText.text = "StorageItems format is not available in the clipboard."
                            return
                        }
                        do {
                            let storageItems = try await package.getStorageItemsAsync().get()
                            let operationName = switch package.requestedOperation {
                                case .copy: "Copy"
                                case .move: "Move"
                                case .link: "Link"
                                default: "None"
                            }
                            var output = "Requested operation: \\(operationName)\\nFile(s) on clipboard (\\(storageItems?.size ?? 0)):"
                            for index in 0..<(storageItems?.size ?? 0) {
                                output += "\\n  • \\(storageItems?.getAt(index)?.name ?? "")"
                            }
                            filesStatusText.text = output
                        } catch {
                            filesStatusText.text = "Error pasting files: \\(error)"
                        }
                    }
                }
                """,
            wire: { root in
                let filesStatusText = try root.findName("FilesStatusText") as! TextBlock

                let copyFiles = try root.findName("CopyFiles") as! Button
                copyFiles.click.addHandler { sender, _ in
                    let windowId = (sender as! Button).xamlRoot!.contentIslandEnvironment!.appWindowId
                    let filePicker = WinAppSDK.FileOpenPicker(windowId)
                    filePicker.fileTypeFilter.append("*")

                    Task {
                        guard let pickedFiles = try? await filePicker.pickMultipleFilesAsync().get(),
                            pickedFiles.size > 0
                        else { return }
                        var storageItems: [IStorageItem?] = []
                        for index in 0..<pickedFiles.size {
                            if let file = pickedFiles.getAt(index),
                                let storageFile = try? await StorageFile.getFileFromPathAsync(file.path).get()
                            {
                                storageItems.append(storageFile)
                            }
                        }

                        let package = DataPackage()
                        try? package.setStorageItems(storageItems.toVector())
                        package.requestedOperation = .copy
                        if (try? Clipboard.setContentWithOptions(package, nil)) == true {
                            filesStatusText.text = "\(pickedFiles.size) file(s) copied to clipboard."
                        } else {
                            filesStatusText.text = "Error copying files to clipboard."
                        }
                    }
                }

                let pasteFiles = try root.findName("PasteFiles") as! Button
                pasteFiles.click.addHandler { _, _ in
                    Task {
                        guard let package = try? Clipboard.getContent(),
                            (try? package.contains(StandardDataFormats.storageItems)) == true
                        else {
                            filesStatusText.text = "StorageItems format is not available in the clipboard."
                            return
                        }
                        do {
                            let storageItems = try await package.getStorageItemsAsync().get()
                            let operationName =
                                switch package.requestedOperation {
                                case .copy: "Copy"
                                case .move: "Move"
                                case .link: "Link"
                                default: "None"
                                }
                            var output = "Requested operation: \(operationName)\nFile(s) on clipboard (\(storageItems?.size ?? 0)):"
                            for index in 0..<(storageItems?.size ?? 0) {
                                output += "\n  • \(storageItems?.getAt(index)?.name ?? "")"
                            }
                            filesStatusText.text = output
                        } catch {
                            filesStatusText.text = "Error pasting files: \(error)"
                        }
                    }
                }
            })
    }

    private static func historyRoamingOptions() -> ControlExample {
        ControlExample(
            header: tr("Clipboard history and roaming options"),
            xaml: """
                <StackPanel VerticalAlignment="Top" Spacing="10">
                    <TextBox Name="HistoryRoamingTextBox" Width="400" HorizontalAlignment="Left"
                             AutomationProperties.Name="Text to copy with options"
                             PlaceholderText="Enter text to copy with options" Text="Text with clipboard options"/>
                    <StackPanel Orientation="Horizontal" Spacing="16">
                        <ToggleSwitch Name="AllowHistoryToggle" Header="Allow in History" IsOn="True"
                                      AutomationProperties.Name="Allow clipboard content in history"/>
                        <ToggleSwitch Name="AllowRoamingToggle" Header="Allow Roaming" IsOn="True"
                                      AutomationProperties.Name="Allow clipboard content to roam"/>
                    </StackPanel>
                    <Button Name="CopyWithOptions" Content="Copy with Options"/>
                    <TextBlock Name="HistoryRoamingStatusText" TextWrapping="Wrap"/>
                    <StackPanel Orientation="Horizontal" Spacing="16">
                        <TextBlock Name="HistoryEnabledText"/>
                        <TextBlock Name="RoamingEnabledText"/>
                    </StackPanel>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let historyRoamingTextBox = try root.findName("HistoryRoamingTextBox") as! TextBox
                let allowHistoryToggle = try root.findName("AllowHistoryToggle") as! ToggleSwitch
                let allowRoamingToggle = try root.findName("AllowRoamingToggle") as! ToggleSwitch
                let historyRoamingStatusText = try root.findName("HistoryRoamingStatusText") as! TextBlock

                // IsHistoryEnabled / IsRoamingEnabled may not be available on all systems
                if let historyEnabled = try? Clipboard.isHistoryEnabled(),
                   let roamingEnabled = try? Clipboard.isRoamingEnabled() {
                    (try root.findName("HistoryEnabledText") as! TextBlock).text = "Clipboard history: \\(historyEnabled ? "enabled" : "disabled")"
                    (try root.findName("RoamingEnabledText") as! TextBlock).text = "Clipboard roaming: \\(roamingEnabled ? "enabled" : "disabled")"
                }

                let copyWithOptions = try root.findName("CopyWithOptions") as! Button
                copyWithOptions.click.addHandler { _, _ in
                    let text = historyRoamingTextBox.text
                    guard !text.isEmpty else {
                        historyRoamingStatusText.text = "Please enter text to copy."
                        return
                    }

                    let package = DataPackage()
                    try? package.setText(text)

                    let options = ClipboardContentOptions()
                    options.isAllowedInHistory = allowHistoryToggle.isOn
                    options.isRoamable = allowRoamingToggle.isOn

                    if (try? Clipboard.setContentWithOptions(package, options)) == true {
                        historyRoamingStatusText.text = "Text copied to clipboard."
                            + " History: \\(options.isAllowedInHistory ? "allowed" : "excluded")."
                            + " Roaming: \\(options.isRoamable ? "allowed" : "excluded")."
                    } else {
                        historyRoamingStatusText.text = "Error copying content to clipboard."
                    }
                }
                """,
            wire: { root in
                let historyRoamingTextBox = try root.findName("HistoryRoamingTextBox") as! TextBox
                let allowHistoryToggle = try root.findName("AllowHistoryToggle") as! ToggleSwitch
                let allowRoamingToggle = try root.findName("AllowRoamingToggle") as! ToggleSwitch
                let historyRoamingStatusText = try root.findName("HistoryRoamingStatusText") as! TextBlock

                if let historyEnabled = try? Clipboard.isHistoryEnabled(),
                    let roamingEnabled = try? Clipboard.isRoamingEnabled()
                {
                    (try root.findName("HistoryEnabledText") as! TextBlock).text = "Clipboard history: \(historyEnabled ? "enabled" : "disabled")"
                    (try root.findName("RoamingEnabledText") as! TextBlock).text = "Clipboard roaming: \(roamingEnabled ? "enabled" : "disabled")"
                }

                let copyWithOptions = try root.findName("CopyWithOptions") as! Button
                copyWithOptions.click.addHandler { _, _ in
                    let text = historyRoamingTextBox.text
                    guard !text.isEmpty else {
                        historyRoamingStatusText.text = "Please enter text to copy."
                        return
                    }

                    let package = DataPackage()
                    try? package.setText(text)

                    let options = ClipboardContentOptions()
                    options.isAllowedInHistory = allowHistoryToggle.isOn
                    options.isRoamable = allowRoamingToggle.isOn

                    if (try? Clipboard.setContentWithOptions(package, options)) == true {
                        historyRoamingStatusText.text =
                            "Text copied to clipboard."
                            + " History: \(options.isAllowedInHistory ? "allowed" : "excluded")."
                            + " Roaming: \(options.isRoamable ? "allowed" : "excluded")."
                    } else {
                        historyRoamingStatusText.text = "Error copying content to clipboard."
                    }
                }
            })
    }

    private static func otherOperations() -> ControlExample {
        ControlExample(
            header: tr("Other clipboard operations"),
            xaml: """
                <StackPanel VerticalAlignment="Top" Spacing="10">
                    <StackPanel Orientation="Horizontal" Spacing="8">
                        <Button Name="ShowFormats" Content="Show Clipboard Formats"/>
                        <Button Name="ClearClipboard" Content="Clear Clipboard"/>
                    </StackPanel>
                    <ToggleSwitch Name="ContentChangedToggle" Header="Monitor ContentChanged"
                                  AutomationProperties.Name="Monitor clipboard content changed event"/>
                    <TextBlock Name="OtherOperationsStatusText" TextWrapping="Wrap"/>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let otherOperationsStatusText = try root.findName("OtherOperationsStatusText") as! TextBlock

                let showFormats = try root.findName("ShowFormats") as! Button
                showFormats.click.addHandler { _, _ in
                    let formats = clipboardFormatList()
                    otherOperationsStatusText.text = formats.isEmpty
                        ? "The clipboard is empty." : "Available formats on the clipboard:\\n\\(formats)"
                }

                let clearClipboard = try root.findName("ClearClipboard") as! Button
                clearClipboard.click.addHandler { _, _ in
                    do {
                        try Clipboard.clear()
                        otherOperationsStatusText.text = "Clipboard has been cleared."
                    } catch {
                        otherOperationsStatusText.text = "Error clearing clipboard: \\(error)"
                    }
                }

                // Clipboard raises its events off the UI thread: hop back before touching the page
                var contentChangedCleanup: EventCleanup?
                let stopMonitoring = {
                    contentChangedCleanup?.dispose()
                        contentChangedCleanup = nil
                }
                let contentChangedToggle = try root.findName("ContentChangedToggle") as! ToggleSwitch
                contentChangedToggle.toggled.addHandler { sender, _ in
                    if (sender as! ToggleSwitch).isOn {
                        contentChangedCleanup = Clipboard.contentChanged.addHandler { _, _ in
                            Task { @MainActor in
                                let formats = clipboardFormatList()
                                otherOperationsStatusText.text = formats.isEmpty
                                    ? "Clipboard content changed!\\nClipboard is now empty."
                                    : "Clipboard content changed!\\nNew formats:\\n\\(formats)"
                            }
                        }
                        otherOperationsStatusText.text = "Monitoring clipboard changes..."
                    } else {
                        stopMonitoring()
                        otherOperationsStatusText.text = "Stopped monitoring clipboard changes."
                    }
                }

                // The page may come back later: leave with monitoring off
                root.unloaded.addHandler { _, _ in
                    stopMonitoring()
                    contentChangedToggle.isOn = false
                }

                // clipboardFormatList lists the clipboard's formats one per line, empty when there is none
                // (it is a private function of this sample's source).
                """,
            wire: { root in
                let otherOperationsStatusText = try root.findName("OtherOperationsStatusText") as! TextBlock

                let showFormats = try root.findName("ShowFormats") as! Button
                showFormats.click.addHandler { _, _ in
                    let formats = clipboardFormatList()
                    otherOperationsStatusText.text =
                        formats.isEmpty
                        ? "The clipboard is empty." : "Available formats on the clipboard:\n\(formats)"
                }

                let clearClipboard = try root.findName("ClearClipboard") as! Button
                clearClipboard.click.addHandler { _, _ in
                    do {
                        try Clipboard.clear()
                        otherOperationsStatusText.text = "Clipboard has been cleared."
                    } catch {
                        otherOperationsStatusText.text = "Error clearing clipboard: \(error)"
                    }
                }

                var contentChangedCleanup: EventCleanup?
                let stopMonitoring = {
                    contentChangedCleanup?.dispose()
                    contentChangedCleanup = nil
                }
                let contentChangedToggle = try root.findName("ContentChangedToggle") as! ToggleSwitch
                contentChangedToggle.toggled.addHandler { sender, _ in
                    if (sender as! ToggleSwitch).isOn {
                        contentChangedCleanup = Clipboard.contentChanged.addHandler { _, _ in
                            Task { @MainActor in
                                let formats = clipboardFormatList()
                                otherOperationsStatusText.text =
                                    formats.isEmpty
                                    ? "Clipboard content changed!\nClipboard is now empty."
                                    : "Clipboard content changed!\nNew formats:\n\(formats)"
                            }
                        }
                        otherOperationsStatusText.text = "Monitoring clipboard changes..."
                    } else {
                        stopMonitoring()
                        otherOperationsStatusText.text = "Stopped monitoring clipboard changes."
                    }
                }

                root.unloaded.addHandler { _, _ in
                    stopMonitoring()
                    contentChangedToggle.isOn = false
                }
            })
    }

    /// 剪贴板上每种格式一行；剪贴板为空时是空串。
    private static func clipboardFormatList() -> String {
        guard let formats = try? Clipboard.getContent()?.availableFormats else { return "" }
        return (0..<formats.size).map { "  • \(formats.getAt($0))" }.joined(separator: "\n")
    }
}
