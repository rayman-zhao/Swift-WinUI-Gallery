import ControlsModule
import RsUI
import WinUI

public final class SystemModule: @MainActor Module {
    public let id = "system"

    public init() {
        ControlRegistry.shared.add(
            [
                ControlItem(id: "Clipboard", tags: ["copy", "paste", "cut"], sample: { Grid() }),
                ControlItem(
                    id: "ContentIsland",
                    tags: ["content island", "hosting", "interop"],
                    isNew: true,
                    sample: { Grid() },
                ),
                ControlItem(
                    id: "StoragePickers",
                    tags: ["file picker", "FileOpenPicker", "FileSavePicker", "FolderPicker", "file dialog"],
                    isUpdated: true,
                    sample: { Grid() },
                ),
            ],
            to: .system, table: "SystemModule")
    }
}
