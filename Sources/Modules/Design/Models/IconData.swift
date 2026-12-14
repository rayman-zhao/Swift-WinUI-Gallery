import ControlsModule
import Foundation
import RsUI

/// 图标表的一项，对应上游的 IconData（Models/IconData.cs）：IconsData.json 里的一条记录。
final class IconData {
    init(code: String, name: String, tags: [String], isSegoeFluentOnly: Bool) {
        self.code = code
        self.name = name
        self.tags = tags
        self.isSegoeFluentOnly = isSegoeFluentOnly
    }

    let code: String
    let name: String
    let tags: [String]
    /// 只在 Segoe Fluent Icons（Windows 11 的默认图标字体）里才有的字形。
    let isSegoeFluentOnly: Bool

    /// 字形本身，上游的 Character：代码点转成的字符。
    var character: String { UnicodeScalar(UInt32(code, radix: 16) ?? 0).map(String.init) ?? "" }
    /// 上游的 CodeGlyph：C# 字符串字面量里的写法。
    var codeGlyph: String { "\\u" + code }
    /// 上游的 TextGlyph：XAML 属性里的写法。
    var textGlyph: String { "&#x" + code + ";" }
    /// 图标名同时是 Symbol 枚举的成员名时，这个图标也能用 SymbolIcon 显示。上游用 Enum.TryParse 判断，区分大小写。
    var symbolName: String? { symbolNames.contains(name) ? name : nil }

    /// 上游的 IconsDataSource：图标表从资源包里的 IconsData.json 读一次。
    static let all = load()

    private static func load() -> [IconData] {
        guard
            let path = App.context.resourceBundle.path(forResource: "IconsData", ofType: "json"),
            let data = FileManager.default.contents(atPath: path),
            let records = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]]
        else { return [] }
        return records.map {
            IconData(
                code: $0["Code"] as? String ?? "", name: $0["Name"] as? String ?? "", tags: $0["Tags"] as? [String] ?? [],
                isSegoeFluentOnly: $0["IsSegoeFluentOnly"] as? Bool ?? false)
        }
    }
}

/// Symbol 枚举的全部成员名。投影把 WinRT 枚举映射成 C 枚举，运行时取不到成员名，这里按 swift-winui 生成的成员抄一份。
private let symbolNames: Set<String> = [
    "Previous", "Next", "Play", "Pause", "Edit", "Save", "Clear", "Delete", "Remove", "Add", "Cancel", "Accept", "More", "Redo", "Undo", "Home", "Up",
    "Forward", "Back", "Favorite", "Camera", "Setting", "Video", "Sync", "Download", "Mail", "Find", "Help", "Upload", "Emoji", "TwoPage", "LeaveChat",
    "MailForward", "Clock", "Send", "Crop", "RotateCamera", "People", "OpenPane", "ClosePane", "World", "Flag", "PreviewLink", "Globe", "Trim",
    "AttachCamera", "ZoomIn", "Bookmarks", "Document", "ProtectedDocument", "Page", "Bullets", "Comment", "MailFilled", "ContactInfo", "HangUp",
    "ViewAll", "MapPin", "Phone", "VideoChat", "Switch", "Contact", "Rename", "Pin", "MusicInfo", "Go", "Keyboard", "DockLeft", "DockRight",
    "DockBottom", "Remote", "Refresh", "Rotate", "Shuffle", "List", "Shop", "SelectAll", "Orientation", "Import", "ImportAll", "BrowsePhotos",
    "WebCam", "Pictures", "SaveLocal", "Caption", "Stop", "ShowResults", "Volume", "Repair", "Message", "Page2", "CalendarDay", "CalendarWeek",
    "Calendar", "Character", "MailReplyAll", "Read", "Link", "Account", "ShowBcc", "HideBcc", "Cut", "Attach", "Paste", "Filter", "Copy", "Emoji2",
    "Important", "MailReply", "SlideShow", "Sort", "Manage", "AllApps", "DisconnectDrive", "MapDrive", "NewWindow", "OpenWith", "ContactPresence",
    "Priority", "GoToToday", "Font", "FontColor", "Contact2", "Folder", "Audio", "Placeholder", "View", "SetLockScreen", "SetTile", "ClosedCaption",
    "StopSlideShow", "Permissions", "Highlight", "DisableUpdates", "UnFavorite", "UnPin", "OpenLocal", "Mute", "Italic", "Underline", "Bold",
    "MoveToFolder", "LikeDislike", "Dislike", "Like", "AlignRight", "AlignCenter", "AlignLeft", "Zoom", "ZoomOut", "OpenFile", "OtherUser", "Admin",
    "Street", "Map", "ClearSelection", "FontDecrease", "FontIncrease", "FontSize", "CellPhone", "ReShare", "Tag", "RepeatOne", "RepeatAll",
    "OutlineStar", "SolidStar", "Calculator", "Directions", "Target", "Library", "PhoneBook", "Memo", "Microphone", "PostUpdate", "BackToWindow",
    "FullScreen", "NewFolder", "CalendarReply", "UnSyncFolder", "ReportHacked", "SyncFolder", "BlockContact", "SwitchApps", "AddFriend",
    "TouchPointer", "GoToStart", "ZeroBars", "OneBar", "TwoBars", "ThreeBars", "FourBars", "Scan", "Preview", "GlobalNavigationButton", "Share",
    "Print", "XboxOneConsole",
]
