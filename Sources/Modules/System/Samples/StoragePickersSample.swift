import ControlsModule
import Foundation
import RsUI
import UWP
import WinAppSDK
import WinUI
import WindowsFoundation

/// StoragePickers 的示例，对应上游 Samples/StoragePickers/StoragePickersPage.xaml。选取器是 WinAppSDK 的
/// Microsoft.Windows.Storage.Pickers（要窗口 id）；缩略图仍走 Windows.Storage，WinAppSDK 没有对应的 API。
/// TODO: 上游选取后用 UIHelper.AnnounceActionForAccessibility 向屏幕阅读器播报结果；这里没有播报（投影有 `AutomationPeer.raiseNotificationEvent`）。
enum StoragePickersSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            ControlExample(
                header: "",
                xaml: noteXAML),
            pickSingleFile(),
            pickMultipleFiles(),
            saveFile(),
            pickFolder(),
            fileThumbnail(),
        ]
    }

    // 选项栏下拉列表的条目：名称同上游（枚举成员名），值是对应的枚举值。
    private static let pickerLocations: [(name: String, value: WinAppSDK.PickerLocationId)] = [
        ("DocumentsLibrary", .documentsLibrary),
        ("ComputerFolder", .computerFolder),
        ("Desktop", .desktop),
        ("Downloads", .downloads),
        ("MusicLibrary", .musicLibrary),
        ("PicturesLibrary", .picturesLibrary),
        ("VideosLibrary", .videosLibrary),
        ("Objects3D", .objects3D),
        ("Unspecified", .unspecified),
    ]

    private static let pickerViewModes: [(name: String, value: WinAppSDK.PickerViewMode)] = [
        ("List", .list),
        ("Thumbnail", .thumbnail),
    ]

    private static let thumbnailModes: [(name: String, value: ThumbnailMode)] = [
        ("PicturesView", .picturesView),
        ("VideosView", .videosView),
        ("MusicView", .musicView),
        ("DocumentsView", .documentsView),
        ("ListView", .listView),
        ("SingleItem", .singleItem),
    ]

    private static func pickSingleFile() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: filePickerOptionsXAML(commitButtonText: "Pick File"))
        return ControlExample(
            header: tr("Pick single file"),
            xaml: """
                <StackPanel Spacing="8">
                    <Button Name="PickSingleFileButton" Content="Pick a single file"/>
                    <TextBlock Name="PickedSingleFileTextBlock" Text="No file picked"/>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let pickedSingleFileTextBlock = try root.findName("PickedSingleFileTextBlock") as! TextBlock

                // Drop-down entries: the name shown, and the enum value it stands for
                let pickerLocations: [(name: String, value: WinAppSDK.PickerLocationId)] = [
                    ("DocumentsLibrary", .documentsLibrary), ("ComputerFolder", .computerFolder), ("Desktop", .desktop),
                    ("Downloads", .downloads), ("MusicLibrary", .musicLibrary), ("PicturesLibrary", .picturesLibrary),
                    ("VideosLibrary", .videosLibrary), ("Objects3D", .objects3D), ("Unspecified", .unspecified),
                ]
                let pickerViewModes: [(name: String, value: WinAppSDK.PickerViewMode)] = [("List", .list), ("Thumbnail", .thumbnail)]

                // Controls of this example's options panel
                let fileTypeComboBox: ComboBox = options.requireElement("FileTypeComboBox")
                let commitButtonTextTextBox: TextBox = options.requireElement("CommitButtonTextTextBox")
                let pickerLocationComboBox: ComboBox = options.requireElement("PickerLocationComboBox")
                let pickerViewModeComboBox: ComboBox = options.requireElement("PickerViewModeComboBox")
                pickerLocationComboBox.itemsSource = items(pickerLocations.map(\\.name))
                pickerLocationComboBox.selectedIndex = 0
                pickerViewModeComboBox.itemsSource = items(pickerViewModes.map(\\.name))
                pickerViewModeComboBox.selectedIndex = 0

                let pickSingleFileButton = try root.findName("PickSingleFileButton") as! Button
                pickSingleFileButton.click.addHandler { sender, _ in
                    // Disable the button to avoid double-clicking
                    let button = sender as! Button
                    button.isEnabled = false

                    let picker = WinAppSDK.FileOpenPicker(button.xamlRoot!.contentIslandEnvironment!.appWindowId)

                    // Define allowed file types ("All Files" needs no filter)
                    switch fileTypeComboBox.selectedIndex {
                    case 1: picker.fileTypeFilter.append(".txt")
                    case 2:
                        picker.fileTypeFilter.append(".jpg")
                        picker.fileTypeFilter.append(".png")
                    default: break
                    }

                    picker.commitButtonText = commitButtonTextTextBox.text
                    picker.suggestedStartLocation = pickerLocations[Int(pickerLocationComboBox.selectedIndex)].value
                    picker.viewMode = pickerViewModes[Int(pickerViewModeComboBox.selectedIndex)].value

                    Task {
                        // Show the picker dialog window
                        let file = try? await picker.pickSingleFileAsync().get()
                        pickedSingleFileTextBlock.text = file.map { "Picked: " + $0.path } ?? "No file selected."

                        button.isEnabled = true
                    }
                }
                """,
            options: options,
            wire: { root in
                let pickedSingleFileTextBlock = try root.findName("PickedSingleFileTextBlock") as! TextBlock
                let fileTypeComboBox: ComboBox = options.requireElement("FileTypeComboBox")
                let commitButtonTextTextBox: TextBox = options.requireElement("CommitButtonTextTextBox")
                let pickerLocationComboBox: ComboBox = options.requireElement("PickerLocationComboBox")
                let pickerViewModeComboBox: ComboBox = options.requireElement("PickerViewModeComboBox")
                pickerLocationComboBox.itemsSource = items(pickerLocations.map(\.name))
                pickerLocationComboBox.selectedIndex = 0
                pickerViewModeComboBox.itemsSource = items(pickerViewModes.map(\.name))
                pickerViewModeComboBox.selectedIndex = 0

                let pickSingleFileButton = try root.findName("PickSingleFileButton") as! Button
                pickSingleFileButton.click.addHandler { sender, _ in
                    let button = sender as! Button
                    button.isEnabled = false

                    let picker = WinAppSDK.FileOpenPicker(button.xamlRoot!.contentIslandEnvironment!.appWindowId)
                    switch fileTypeComboBox.selectedIndex {
                    case 1: picker.fileTypeFilter.append(".txt")
                    case 2:
                        picker.fileTypeFilter.append(".jpg")
                        picker.fileTypeFilter.append(".png")
                    default: break
                    }

                    picker.commitButtonText = commitButtonTextTextBox.text
                    picker.suggestedStartLocation = pickerLocations[Int(pickerLocationComboBox.selectedIndex)].value
                    picker.viewMode = pickerViewModes[Int(pickerViewModeComboBox.selectedIndex)].value

                    Task {
                        let file = try? await picker.pickSingleFileAsync().get()
                        pickedSingleFileTextBlock.text = file.map { "Picked: " + $0.path } ?? "No file selected."

                        button.isEnabled = true
                    }
                }
            })
    }

    private static func pickMultipleFiles() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: filePickerOptionsXAML(commitButtonText: "Pick Files"))
        return ControlExample(
            header: tr("Pick multiple files"),
            xaml: """
                <StackPanel Spacing="8">
                    <Button Name="PickMultipleFilesButton" Content="Pick multiple files"/>
                    <TextBlock Name="PickedMultipleFilesTextBlock" Text="No files picked"/>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let pickedMultipleFilesTextBlock = try root.findName("PickedMultipleFilesTextBlock") as! TextBlock

                // pickerLocations, pickerViewModes and the options panel: see "Pick single file"
                let fileTypeComboBox: ComboBox = options.requireElement("FileTypeComboBox")
                let commitButtonTextTextBox: TextBox = options.requireElement("CommitButtonTextTextBox")
                let pickerLocationComboBox: ComboBox = options.requireElement("PickerLocationComboBox")
                let pickerViewModeComboBox: ComboBox = options.requireElement("PickerViewModeComboBox")
                pickerLocationComboBox.itemsSource = items(pickerLocations.map(\\.name))
                pickerLocationComboBox.selectedIndex = 0
                pickerViewModeComboBox.itemsSource = items(pickerViewModes.map(\\.name))
                pickerViewModeComboBox.selectedIndex = 0

                let pickMultipleFilesButton = try root.findName("PickMultipleFilesButton") as! Button
                pickMultipleFilesButton.click.addHandler { sender, _ in
                    // Disable the button to avoid double-clicking
                    let button = sender as! Button
                    button.isEnabled = false

                    let picker = WinAppSDK.FileOpenPicker(button.xamlRoot!.contentIslandEnvironment!.appWindowId)

                    // Define allowed file types
                    switch fileTypeComboBox.selectedIndex {
                    case 1: picker.fileTypeFilter.append(".txt")
                    case 2:
                        picker.fileTypeFilter.append(".jpg")
                        picker.fileTypeFilter.append(".png")
                    default: picker.fileTypeFilter.append("*")
                    }

                    picker.commitButtonText = commitButtonTextTextBox.text
                    picker.suggestedStartLocation = pickerLocations[Int(pickerLocationComboBox.selectedIndex)].value
                    picker.viewMode = pickerViewModes[Int(pickerViewModeComboBox.selectedIndex)].value

                    Task {
                        // Show the picker dialog window
                        let files = try? await picker.pickMultipleFilesAsync().get()
                        var text = ""
                        for index in 0..<(files?.size ?? 0) {
                            text += "- Picked: " + (files?.getAt(index)?.path ?? "") + "\\n"
                        }
                        pickedMultipleFilesTextBlock.text = text.isEmpty ? "No files selected." : String(text.dropLast())

                        button.isEnabled = true
                    }
                }
                """,
            options: options,
            wire: { root in
                let pickedMultipleFilesTextBlock = try root.findName("PickedMultipleFilesTextBlock") as! TextBlock
                let fileTypeComboBox: ComboBox = options.requireElement("FileTypeComboBox")
                let commitButtonTextTextBox: TextBox = options.requireElement("CommitButtonTextTextBox")
                let pickerLocationComboBox: ComboBox = options.requireElement("PickerLocationComboBox")
                let pickerViewModeComboBox: ComboBox = options.requireElement("PickerViewModeComboBox")
                pickerLocationComboBox.itemsSource = items(pickerLocations.map(\.name))
                pickerLocationComboBox.selectedIndex = 0
                pickerViewModeComboBox.itemsSource = items(pickerViewModes.map(\.name))
                pickerViewModeComboBox.selectedIndex = 0

                let pickMultipleFilesButton = try root.findName("PickMultipleFilesButton") as! Button
                pickMultipleFilesButton.click.addHandler { sender, _ in
                    let button = sender as! Button
                    button.isEnabled = false

                    let picker = WinAppSDK.FileOpenPicker(button.xamlRoot!.contentIslandEnvironment!.appWindowId)
                    switch fileTypeComboBox.selectedIndex {
                    case 1: picker.fileTypeFilter.append(".txt")
                    case 2:
                        picker.fileTypeFilter.append(".jpg")
                        picker.fileTypeFilter.append(".png")
                    default: picker.fileTypeFilter.append("*")
                    }

                    picker.commitButtonText = commitButtonTextTextBox.text
                    picker.suggestedStartLocation = pickerLocations[Int(pickerLocationComboBox.selectedIndex)].value
                    picker.viewMode = pickerViewModes[Int(pickerViewModeComboBox.selectedIndex)].value

                    Task {
                        let files = try? await picker.pickMultipleFilesAsync().get()
                        var text = ""
                        for index in 0..<(files?.size ?? 0) {
                            text += "- Picked: " + (files?.getAt(index)?.path ?? "") + "\n"
                        }
                        pickedMultipleFilesTextBlock.text = text.isEmpty ? "No files selected." : String(text.dropLast())

                        button.isEnabled = true
                    }
                }
            })
    }

    private static func saveFile() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(withString: saveFileOptionsXAML)
        return ControlExample(
            header: tr("Save file"),
            xaml: """
                <StackPanel Spacing="8">
                    <TextBox Name="FileContentTextBox" Header="File content" TextWrapping="Wrap" AcceptsReturn="True"
                             Width="500" Height="200" Text="Hello, WinUI!" IsSpellCheckEnabled="False" HorizontalAlignment="Left"/>
                    <Button Name="SaveFileButton" Content="Save a file"/>
                    <TextBlock Name="SavedFileTextBlock" Text="No file saved"/>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let fileContentTextBox = try root.findName("FileContentTextBox") as! TextBox
                let savedFileTextBlock = try root.findName("SavedFileTextBlock") as! TextBlock

                // pickerLocations: see "Pick single file". Controls of this example's options panel:
                let txtCheckBox: CheckBox = options.requireElement("TxtCheckBox")
                let jsonCheckBox: CheckBox = options.requireElement("JsonCheckBox")
                let xmlCheckBox: CheckBox = options.requireElement("XmlCheckBox")
                let defaultExtensionComboBox: ComboBox = options.requireElement("DefaultExtensionComboBox")
                let suggestedFileNameTextBox: TextBox = options.requireElement("SuggestedFileNameTextBox")
                let commitButtonTextTextBox: TextBox = options.requireElement("CommitButtonTextTextBox")
                let pickerLocationComboBox: ComboBox = options.requireElement("PickerLocationComboBox")
                let suggestedFolderTextBox: TextBox = options.requireElement("SuggestedFolderTextBox")
                let defaultExtensions = [".txt", ".json", ".xml"]
                defaultExtensionComboBox.itemsSource = items(defaultExtensions)
                defaultExtensionComboBox.selectedIndex = 0
                pickerLocationComboBox.itemsSource = items(pickerLocations.map(\\.name))
                pickerLocationComboBox.selectedIndex = 0

                let saveFileButton = try root.findName("SaveFileButton") as! Button
                saveFileButton.click.addHandler { sender, _ in
                    let button = sender as! Button
                    button.isEnabled = false

                    let picker = WinAppSDK.FileSavePicker(button.xamlRoot!.contentIslandEnvironment!.appWindowId)
                    if txtCheckBox.isChecked == true {
                        _ = picker.fileTypeChoices.insert("Text Files", [".txt"].toVector())
                    }
                    if jsonCheckBox.isChecked == true {
                        _ = picker.fileTypeChoices.insert("JSON Files", [".json"].toVector())
                    }
                    if xmlCheckBox.isChecked == true {
                        _ = picker.fileTypeChoices.insert("XML Files", [".xml"].toVector())
                    }
                    picker.defaultFileExtension = defaultExtensions[Int(defaultExtensionComboBox.selectedIndex)]
                    picker.suggestedFileName = suggestedFileNameTextBox.text
                    picker.commitButtonText = commitButtonTextTextBox.text
                    picker.suggestedStartLocation = pickerLocations[Int(pickerLocationComboBox.selectedIndex)].value
                    picker.suggestedFolder = suggestedFolderTextBox.text

                    Task {
                        // Show the picker dialog window
                        if let file = try? await picker.pickSaveFileAsync().get() {
                            try? Data(fileContentTextBox.text.utf8).write(to: URL(fileURLWithPath: file.path))
                            savedFileTextBlock.text = "File saved to: " + file.path
                        } else {
                            savedFileTextBlock.text = "File save canceled."
                        }

                        button.isEnabled = true
                    }
                }

                // The suggested folder is itself chosen with a FolderPicker
                let selectSuggestedFolderButton: Button = options.requireElement("SelectSuggestedFolderButton")
                selectSuggestedFolderButton.click.addHandler { sender, _ in
                    let button = sender as! Button
                    button.isEnabled = false

                    let picker = WinAppSDK.FolderPicker(button.xamlRoot!.contentIslandEnvironment!.appWindowId)
                    picker.commitButtonText = "Select folder"

                    Task {
                        if let folder = try? await picker.pickSingleFolderAsync().get() {
                            suggestedFolderTextBox.text = folder.path
                        }

                        button.isEnabled = true
                    }
                }
                """,
            options: options,
            wire: { root in
                let fileContentTextBox = try root.findName("FileContentTextBox") as! TextBox
                let savedFileTextBlock = try root.findName("SavedFileTextBlock") as! TextBlock
                let txtCheckBox: CheckBox = options.requireElement("TxtCheckBox")
                let jsonCheckBox: CheckBox = options.requireElement("JsonCheckBox")
                let xmlCheckBox: CheckBox = options.requireElement("XmlCheckBox")
                let defaultExtensionComboBox: ComboBox = options.requireElement("DefaultExtensionComboBox")
                let suggestedFileNameTextBox: TextBox = options.requireElement("SuggestedFileNameTextBox")
                let commitButtonTextTextBox: TextBox = options.requireElement("CommitButtonTextTextBox")
                let pickerLocationComboBox: ComboBox = options.requireElement("PickerLocationComboBox")
                let suggestedFolderTextBox: TextBox = options.requireElement("SuggestedFolderTextBox")
                let defaultExtensions = [".txt", ".json", ".xml"]
                defaultExtensionComboBox.itemsSource = items(defaultExtensions)
                defaultExtensionComboBox.selectedIndex = 0
                pickerLocationComboBox.itemsSource = items(pickerLocations.map(\.name))
                pickerLocationComboBox.selectedIndex = 0

                let saveFileButton = try root.findName("SaveFileButton") as! Button
                saveFileButton.click.addHandler { sender, _ in
                    let button = sender as! Button
                    button.isEnabled = false

                    let picker = WinAppSDK.FileSavePicker(button.xamlRoot!.contentIslandEnvironment!.appWindowId)
                    if txtCheckBox.isChecked == true {
                        _ = picker.fileTypeChoices.insert("Text Files", [".txt"].toVector())
                    }
                    if jsonCheckBox.isChecked == true {
                        _ = picker.fileTypeChoices.insert("JSON Files", [".json"].toVector())
                    }
                    if xmlCheckBox.isChecked == true {
                        _ = picker.fileTypeChoices.insert("XML Files", [".xml"].toVector())
                    }
                    picker.defaultFileExtension = defaultExtensions[Int(defaultExtensionComboBox.selectedIndex)]
                    picker.suggestedFileName = suggestedFileNameTextBox.text
                    picker.commitButtonText = commitButtonTextTextBox.text
                    picker.suggestedStartLocation = pickerLocations[Int(pickerLocationComboBox.selectedIndex)].value
                    picker.suggestedFolder = suggestedFolderTextBox.text

                    Task {
                        if let file = try? await picker.pickSaveFileAsync().get() {
                            try? Data(fileContentTextBox.text.utf8).write(to: URL(fileURLWithPath: file.path))
                            savedFileTextBlock.text = "File saved to: " + file.path
                        } else {
                            savedFileTextBlock.text = "File save canceled."
                        }

                        button.isEnabled = true
                    }
                }

                let selectSuggestedFolderButton: Button = options.requireElement("SelectSuggestedFolderButton")
                selectSuggestedFolderButton.click.addHandler { sender, _ in
                    let button = sender as! Button
                    button.isEnabled = false

                    let picker = WinAppSDK.FolderPicker(button.xamlRoot!.contentIslandEnvironment!.appWindowId)
                    picker.commitButtonText = "Select folder"

                    Task {
                        if let folder = try? await picker.pickSingleFolderAsync().get() {
                            suggestedFolderTextBox.text = folder.path
                        }

                        button.isEnabled = true
                    }
                }
            })
    }

    private static func pickFolder() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(
            withString: """
                <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Spacing="8">
                    <TextBox Name="CommitButtonTextTextBox" Header="Commit button text" PlaceholderText="Select Folder" Text="Pick Folder"/>
                    <ComboBox Name="PickerLocationComboBox" Header="Suggested start location" Width="200"/>
                    <ComboBox Name="PickerViewModeComboBox" Header="View mode" Width="200"/>
                </StackPanel>
                """)
        return ControlExample(
            header: tr("Pick folder"),
            xaml: """
                <StackPanel Spacing="8">
                    <Button Name="PickFolderButton" Content="Pick a folder"/>
                    <TextBlock Name="PickedFolderTextBlock" Text="No folder picked"/>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let pickedFolderTextBlock = try root.findName("PickedFolderTextBlock") as! TextBlock

                // pickerLocations, pickerViewModes: see "Pick single file". Controls of this example's options panel:
                let commitButtonTextTextBox: TextBox = options.requireElement("CommitButtonTextTextBox")
                let pickerLocationComboBox: ComboBox = options.requireElement("PickerLocationComboBox")
                let pickerViewModeComboBox: ComboBox = options.requireElement("PickerViewModeComboBox")
                pickerLocationComboBox.itemsSource = items(pickerLocations.map(\\.name))
                pickerLocationComboBox.selectedIndex = 0
                pickerViewModeComboBox.itemsSource = items(pickerViewModes.map(\\.name))
                pickerViewModeComboBox.selectedIndex = 0

                let pickFolderButton = try root.findName("PickFolderButton") as! Button
                pickFolderButton.click.addHandler { sender, _ in
                    // Disable the button to avoid double-clicking
                    let button = sender as! Button
                    button.isEnabled = false

                    let picker = WinAppSDK.FolderPicker(button.xamlRoot!.contentIslandEnvironment!.appWindowId)
                    picker.commitButtonText = commitButtonTextTextBox.text
                    picker.suggestedStartLocation = pickerLocations[Int(pickerLocationComboBox.selectedIndex)].value
                    picker.viewMode = pickerViewModes[Int(pickerViewModeComboBox.selectedIndex)].value

                    Task {
                        // Show the picker dialog window
                        let folder = try? await picker.pickSingleFolderAsync().get()
                        pickedFolderTextBlock.text = folder.map { "Picked: " + $0.path } ?? "No folder selected."

                        button.isEnabled = true
                    }
                }
                """,
            options: options,
            wire: { root in
                let pickedFolderTextBlock = try root.findName("PickedFolderTextBlock") as! TextBlock
                let commitButtonTextTextBox: TextBox = options.requireElement("CommitButtonTextTextBox")
                let pickerLocationComboBox: ComboBox = options.requireElement("PickerLocationComboBox")
                let pickerViewModeComboBox: ComboBox = options.requireElement("PickerViewModeComboBox")
                pickerLocationComboBox.itemsSource = items(pickerLocations.map(\.name))
                pickerLocationComboBox.selectedIndex = 0
                pickerViewModeComboBox.itemsSource = items(pickerViewModes.map(\.name))
                pickerViewModeComboBox.selectedIndex = 0

                let pickFolderButton = try root.findName("PickFolderButton") as! Button
                pickFolderButton.click.addHandler { sender, _ in
                    let button = sender as! Button
                    button.isEnabled = false

                    let picker = WinAppSDK.FolderPicker(button.xamlRoot!.contentIslandEnvironment!.appWindowId)
                    picker.commitButtonText = commitButtonTextTextBox.text
                    picker.suggestedStartLocation = pickerLocations[Int(pickerLocationComboBox.selectedIndex)].value
                    picker.viewMode = pickerViewModes[Int(pickerViewModeComboBox.selectedIndex)].value

                    Task {
                        let folder = try? await picker.pickSingleFolderAsync().get()
                        pickedFolderTextBlock.text = folder.map { "Picked: " + $0.path } ?? "No folder selected."

                        button.isEnabled = true
                    }
                }
            })
    }

    private static func fileThumbnail() -> ControlExample {
        let options: StackPanel = App.context.requireXaml(
            withString: """
                <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Spacing="8">
                    <ComboBox Name="ThumbnailModeComboBox" Header="Thumbnail mode" Width="200"/>
                    <NumberBox Name="ThumbnailSizeNumberBox" Header="Requested size (px)" Value="200" Minimum="16" Maximum="1024"
                               SpinButtonPlacementMode="Inline" Width="200"/>
                </StackPanel>
                """)
        return ControlExample(
            header: tr("Pick a file and display its thumbnail"),
            xaml: """
                <StackPanel Spacing="8" Orientation="Horizontal">
                    <StackPanel Spacing="8">
                        <Button Name="PickFileForThumbnailButton" Content="Pick a file"/>
                        <TextBlock Name="ThumbnailDetailsTextBlock" Text="No file picked" TextWrapping="Wrap"/>
                    </StackPanel>
                    <Border Width="160" Height="160" Background="{ThemeResource SubtleFillColorTertiaryBrush}" CornerRadius="4"
                            HorizontalAlignment="Left">
                        <Image Name="ThumbnailImage" Stretch="Uniform" AutomationProperties.Name="File thumbnail"/>
                    </Border>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let thumbnailDetailsTextBlock = try root.findName("ThumbnailDetailsTextBlock") as! TextBlock
                let thumbnailImage = try root.findName("ThumbnailImage") as! Image

                // Drop-down entries: the name shown, and the enum value it stands for
                let thumbnailModes: [(name: String, value: ThumbnailMode)] = [
                    ("PicturesView", .picturesView), ("VideosView", .videosView), ("MusicView", .musicView),
                    ("DocumentsView", .documentsView), ("ListView", .listView), ("SingleItem", .singleItem),
                ]

                // Controls of this example's options panel
                let thumbnailModeComboBox: ComboBox = options.requireElement("ThumbnailModeComboBox")
                let thumbnailSizeNumberBox: NumberBox = options.requireElement("ThumbnailSizeNumberBox")
                thumbnailModeComboBox.itemsSource = items(thumbnailModes.map(\\.name))
                thumbnailModeComboBox.selectedIndex = 0

                let pickFileForThumbnailButton = try root.findName("PickFileForThumbnailButton") as! Button
                pickFileForThumbnailButton.click.addHandler { sender, _ in
                    let button = sender as! Button
                    button.isEnabled = false

                    // 1) Pick a file with the WinAppSDK picker, which returns a path
                    let picker = WinAppSDK.FileOpenPicker(button.xamlRoot!.contentIslandEnvironment!.appWindowId)
                    picker.fileTypeFilter.append("*")

                    Task {
                        defer { button.isEnabled = true }

                        // 2) Bridge the path to a StorageFile for the thumbnail API
                        guard let pickResult = try? await picker.pickSingleFileAsync().get(),
                              let file = try? await StorageFile.getFileFromPathAsync(pickResult.path).get() else {
                            thumbnailDetailsTextBlock.text = "No file selected."
                            thumbnailImage.source = nil
                            return
                        }

                        // 3) Request the thumbnail. ThumbnailMode hints how the system should render it
                        //    (e.g. PicturesView for photos); some modes throw for incompatible file types
                        let mode = thumbnailModes[Int(thumbnailModeComboBox.selectedIndex)]
                        // NumberBox.Value is NaN when the field is cleared; fall back to a sane default
                        let rawSize = thumbnailSizeNumberBox.value
                        let requestedSize = rawSize.isNaN || rawSize <= 0 ? 200 : uint32(rawSize)
                        do {
                            let thumbnail = try await file.getThumbnailAsync(mode.value, requestedSize, .useCurrentScale).get()
                            defer { try? thumbnail?.close() }
                            guard let thumbnail else {
                                thumbnailImage.source = nil
                                thumbnailDetailsTextBlock.text = "No thumbnail available for the selected file."
                                return
                            }

                            let bitmap = BitmapImage()
                            try await bitmap.setSourceAsync(thumbnail).get()
                            thumbnailImage.source = bitmap
                            thumbnailDetailsTextBlock.text = "File: \\(file.name)\\nMode: ThumbnailMode.\\(mode.name)"
                                + "\\nRequested size: \\(requestedSize)\\nReturned size: \\(thumbnail.originalWidth) x \\(thumbnail.originalHeight)"
                        } catch {
                            thumbnailImage.source = nil
                            thumbnailDetailsTextBlock.text = "Could not retrieve a thumbnail for \\"\\(file.name)\\""
                                + " using ThumbnailMode.\\(mode.name).\\nTry a different mode (for example, SingleItem)"
                                + " or a different file.\\n(\\(error))"
                        }
                    }
                }
                """,
            options: options,
            wire: { root in
                let thumbnailDetailsTextBlock = try root.findName("ThumbnailDetailsTextBlock") as! TextBlock
                let thumbnailImage = try root.findName("ThumbnailImage") as! Image
                let thumbnailModeComboBox: ComboBox = options.requireElement("ThumbnailModeComboBox")
                let thumbnailSizeNumberBox: NumberBox = options.requireElement("ThumbnailSizeNumberBox")
                thumbnailModeComboBox.itemsSource = items(thumbnailModes.map(\.name))
                thumbnailModeComboBox.selectedIndex = 0

                let pickFileForThumbnailButton = try root.findName("PickFileForThumbnailButton") as! Button
                pickFileForThumbnailButton.click.addHandler { sender, _ in
                    let button = sender as! Button
                    button.isEnabled = false

                    let picker = WinAppSDK.FileOpenPicker(button.xamlRoot!.contentIslandEnvironment!.appWindowId)
                    picker.fileTypeFilter.append("*")

                    Task {
                        defer { button.isEnabled = true }

                        guard let pickResult = try? await picker.pickSingleFileAsync().get(),
                            let file = try? await StorageFile.getFileFromPathAsync(pickResult.path).get()
                        else {
                            thumbnailDetailsTextBlock.text = "No file selected."
                            thumbnailImage.source = nil
                            return
                        }

                        let mode = thumbnailModes[Int(thumbnailModeComboBox.selectedIndex)]
                        let rawSize = thumbnailSizeNumberBox.value
                        let requestedSize = rawSize.isNaN || rawSize <= 0 ? 200 : uint32(rawSize)
                        do {
                            let thumbnail = try await file.getThumbnailAsync(mode.value, requestedSize, .useCurrentScale).get()
                            defer { try? thumbnail?.close() }
                            guard let thumbnail else {
                                thumbnailImage.source = nil
                                thumbnailDetailsTextBlock.text = "No thumbnail available for the selected file."
                                return
                            }

                            let bitmap = BitmapImage()
                            try await bitmap.setSourceAsync(thumbnail).get()
                            thumbnailImage.source = bitmap
                            thumbnailDetailsTextBlock.text =
                                "File: \(file.name)\nMode: ThumbnailMode.\(mode.name)"
                                + "\nRequested size: \(requestedSize)\nReturned size: \(thumbnail.originalWidth) x \(thumbnail.originalHeight)"
                        } catch {
                            thumbnailImage.source = nil
                            thumbnailDetailsTextBlock.text =
                                "Could not retrieve a thumbnail for \"\(file.name)\""
                                + " using ThumbnailMode.\(mode.name).\nTry a different mode (for example, SingleItem)"
                                + " or a different file.\n(\(error))"
                        }
                    }
                }
            })
    }

    // 选项栏的 XAML 不显示在源码页里，wire 用 requireElement 取其中的控件。
    // "Pick a single file" 和 "Pick multiple files" 两个示例共用这一栏。
    private static func filePickerOptionsXAML(commitButtonText: String) -> String {
        """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Spacing="8">
            <ComboBox Name="FileTypeComboBox" Header="File type" Width="200" SelectedIndex="0">
                <ComboBoxItem Content="All Files (*)"/>
                <ComboBoxItem Content="Text Files (*.txt)"/>
                <ComboBoxItem Content="Images (*.jpg, *.png)"/>
            </ComboBox>
            <TextBox Name="CommitButtonTextTextBox" Header="Commit button text" PlaceholderText="Open" Text="\(commitButtonText)"/>
            <ComboBox Name="PickerLocationComboBox" Header="Suggested start location" Width="200"/>
            <ComboBox Name="PickerViewModeComboBox" Header="View mode" Width="200"/>
        </StackPanel>
        """
    }

    private static let saveFileOptionsXAML = """
        <StackPanel xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Spacing="8">
            <TextBlock Text="File types:"/>
            <CheckBox Name="TxtCheckBox" Content="Text Files (*.txt)"/>
            <CheckBox Name="JsonCheckBox" Content="JSON Files (*.json)"/>
            <CheckBox Name="XmlCheckBox" Content="XML Files (*.xml)"/>
            <ComboBox Name="DefaultExtensionComboBox" Header="Default extension" Width="200"/>
            <TextBox Name="SuggestedFileNameTextBox" Header="Suggested file name" Text="NewDocument"/>
            <TextBox Name="CommitButtonTextTextBox" Header="Commit button text" PlaceholderText="Save" Text="Save File"/>
            <ComboBox Name="PickerLocationComboBox" Header="Suggested start location" Width="200"/>
            <Grid ColumnDefinitions="*,Auto">
                <TextBox Name="SuggestedFolderTextBox" Header="Suggested folder " Width="148" PlaceholderText="Optional"
                         IsReadOnly="True" Foreground="{ThemeResource AccentTextFillColorPrimaryBrush}"/>
                <Button Name="SelectSuggestedFolderButton" Grid.Column="1" Margin="8,0,0,0" VerticalAlignment="Bottom"
                        AutomationProperties.Name="Select folder" ToolTipService.ToolTip="Select folder">
                    <FontIcon Glyph="&#xF89A;"/>
                </Button>
            </Grid>
        </StackPanel>
        """

    // 上游把这段说明放在页面顶部、示例之前；这里作为第一个示例块，没有标题。
    private static let noteXAML = """
        <InfoBar IsClosable="False" IsOpen="True">
            <RichTextBlock Margin="0,12,12,12" IsTextSelectionEnabled="False">
                <Paragraph>The picker reopens in the <Run FontWeight="SemiBold">last selected location and view</Run>. The <Run FontWeight="SemiBold" FontFamily="Consolas">SuggestedStartLocation</Run> and <Run FontWeight="SemiBold" FontFamily="Consolas">ViewMode</Run> are only applied the <Run FontWeight="SemiBold">first time</Run> the picker is opened (for example, right after app installation or when no previous selection exists).</Paragraph>
            </RichTextBlock>
        </InfoBar>
        """
}
