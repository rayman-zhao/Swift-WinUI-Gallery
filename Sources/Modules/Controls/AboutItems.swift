import Foundation
import RsFoundation
import RsUI
import UWP
import WinAppSDK
import WinUI
import WindowsFoundation

private let repositoryURL = URL(string: "https://github.com/rayman-zhao/Swift-WinUI-Gallery")!

/// 构建所用 Swift 工具链版本。手工维护：升级工具链后按 `swift --version` 核对更新
/// （随包分发的 Swift 运行时 DLL 不带版本资源，运行时读不出来）。
private let swiftToolchainVersion = "6.4.4"

/// 设置页 About 卡展开区的条目，对应上游的克隆仓库、反馈、依赖与引用、法律四张卡。
func makeAboutItems() -> [SettingsCard] {
    let cloneCommand = "git clone \(repositoryURL.absoluteString)"
    // 同上游：命令是卡片的描述，放在标题下方。
    let cloneCard = SettingsCard(
        header: tr("To clone this repository"), description: commandText(cloneCommand),
        actionIcon: glyph("\u{E8C8}"))
    cloneCard.isClickEnabled = true
    cloneCard.click.addHandler { _, _ in
        let package = DataPackage()
        try? package.setText(cloneCommand)
        try? Clipboard.setContent(package)
    }

    let feedbackCard = SettingsCard(
        header: tr("File a bug or request new sample"), actionIcon: glyph("\u{E8A7}"))
    feedbackCard.isClickEnabled = true
    feedbackCard.click.addHandler { _, _ in
        Task {
            if (try? await Launcher.launchUriAsync(
                Uri("\(repositoryURL.absoluteString)/issues/new/choose")
            ).get()) != true {
                log.warning("About: launching the issues page failed")
            }
        }
    }

    return [
        cloneCard, feedbackCard,
        linkCard(
            tr("Dependencies & references"),
            [
                ("Windows App SDK \(RuntimeInfo.sdkVersion)", "https://aka.ms/windowsappsdk"),
                ("WinUI 3", "https://aka.ms/winui"),
                ("RsUI", "https://github.com/rayman-zhao/RsUI"),
                ("Swift/WinRT", "https://github.com/thebrowsercompany/swift-winrt"),
                ("Swift \(swiftToolchainVersion)", "https://www.swift.org"),
            ]),
        linkCard(
            tr("Privacy & licenses"),
            [
                (
                    tr("Privacy policy"),
                    "\(repositoryURL.absoluteString)/blob/main/docs/privacy-policy.md"
                ),
                (tr("MIT License"), "\(repositoryURL.absoluteString)/blob/main/LICENSE"),
                (
                    tr("Third-party notices"),
                    "\(repositoryURL.absoluteString)/blob/main/docs/third-party-notices.md"
                ),
            ]),
    ]
}

private func glyph(_ code: String) -> FontIcon {
    let icon = FontIcon()
    icon.glyph = code
    return icon
}

private func commandText(_ command: String) -> TextBlock {
    let text = TextBlock()
    text.text = command
    text.fontFamily = FontFamily("Consolas")
    text.foreground = Application.current.resources?.lookup("TextFillColorSecondaryBrush") as? Brush
    text.isTextSelectionEnabled = true
    return text
}

private func linkCard(_ header: String, _ links: [(title: String, url: String)]) -> SettingsCard {
    let list = StackPanel()
    for link in links {
        let button = HyperlinkButton()
        button.content = link.title
        button.navigateUri = Uri(link.url)
        button.padding = Thickness(left: 0, top: 4, right: 0, bottom: 4)
        list.children.append(button)
    }
    return SettingsCard(header: header, description: list)
}
