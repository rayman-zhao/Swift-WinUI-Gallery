import ControlsModule
import RsUI
import WinUI

func tr(_ keyAndValue: String) -> String {
    App.context.tr(keyAndValue, table: "SystemModule")
}

public final class SystemModule: @MainActor Module {
    public let id = "system"

    public init() {
        ControlRegistry.shared.add(
            [
                ControlItem(
                    id: "Clipboard",
                    tags: ["copy", "paste", "cut"],
                    apiNamespace: "Windows.ApplicationModel.DataTransfer",
                    docs: [
                        (title: "Clipboard - API", url: "https://learn.microsoft.com/uwp/api/windows.applicationmodel.datatransfer.clipboard"),
                        (
                            title: "ClipboardContentOptions - API",
                            url: "https://learn.microsoft.com/uwp/api/windows.applicationmodel.datatransfer.clipboardcontentoptions"
                        ),
                        (title: "Copy and paste - Guide", url: "https://learn.microsoft.com/windows/apps/develop/communication/copy-and-paste"),
                    ],
                    sampleSource: "Samples/ClipboardSample.swift",
                    examples: ClipboardSample.examples,
                ),
                ControlItem(
                    id: "ContentIsland",
                    tags: ["content island", "hosting", "interop"],
                    apiNamespace: "Microsoft.UI.Content",
                    docs: [
                        (title: "ContentIsland - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.content.contentisland"),
                        (title: "Content islands", url: "https://learn.microsoft.com/windows/apps/develop/composition/content-island"),
                    ],
                    sampleSource: "Samples/ContentIslandSample.swift",
                    isNew: true,
                    examples: ContentIslandSample.examples,
                ),
                ControlItem(
                    id: "StoragePickers",
                    tags: ["file picker", "FileOpenPicker", "FileSavePicker", "FolderPicker", "file dialog"],
                    apiNamespace: "Microsoft.Windows.Storage.Pickers",
                    baseClasses: ["Object"],
                    docs: [
                        (
                            title: "FileOpenPicker - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.windows.storage.pickers.fileopenpicker"
                        ),
                        (
                            title: "FileSavePicker - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.windows.storage.pickers.filesavepicker"
                        ),
                        (
                            title: "FolderPicker - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.windows.storage.pickers.folderpicker"
                        ),
                        (title: "Open files and folders with pickers", url: "https://learn.microsoft.com/windows/apps/develop/files/using-file-folder-pickers"),
                        (title: "Save a file with a picker", url: "https://learn.microsoft.com/windows/apps/develop/files/pickers-save-file"),
                    ],
                    sampleSource: "Samples/StoragePickersSample.swift",
                    isUpdated: true,
                    examples: StoragePickersSample.examples,
                ),
            ],
            to: .system, table: "SystemModule")
    }
}
