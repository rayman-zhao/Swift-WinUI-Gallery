import ControlsModule
import RsUI
import WinAppSDK
import WinUI

/// BadgeNotificationManager 的示例，对应上游 Samples/BadgeNotificationManager/BadgeNotificationManagerPage.xaml。
/// 徽章通知要求包标识：上游的处理器都先判断 IsAppPackaged，未打包时什么也不做；页面顶部的提示 InfoBar 上游总是显示，
/// 这里作为第一个示例块，没有标题。徽章出在任务栏图标上。
enum BadgeNotificationManagerSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            ControlExample(header: "", xaml: unpackedXAML, stretches: true),
            count(),
            glyph(),
        ]
    }

    private static func count() -> ControlExample {
        let badgeCount = NumberBox()
        badgeCount.header = "Badge count"
        badgeCount.value = 5
        badgeCount.minimum = 1
        badgeCount.spinButtonPlacementMode = .inline
        badgeCount.smallChange = 1
        badgeCount.largeChange = 10
        badgeCount.width = 160

        return ControlExample(
            header: tr("Setting badge notifications with count"),
            xaml: """
                <StackPanel Spacing="8">
                    <Button
                        Name="SetBadgeCount"
                        Content="Set badge as count"
                        Width="160"/>
                    <Button
                        Name="ClearBadge"
                        Content="Clear badge"
                        Width="160"/>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let setBadgeCount = try root.findName("SetBadgeCount") as! Button
                let clearBadge = try root.findName("ClearBadge") as! Button

                let badgeCount = NumberBox()
                badgeCount.header = "Badge count"
                badgeCount.value = 5
                badgeCount.minimum = 1
                badgeCount.spinButtonPlacementMode = .inline
                badgeCount.smallChange = 1
                badgeCount.largeChange = 10
                badgeCount.width = 160

                // Badge notifications require package identity; unpackaged, the buttons do nothing
                var badgeIsSet = false
                setBadgeCount.click.addHandler { _, _ in
                    guard isPackaged else { return }
                    try? BadgeNotificationManager.current.setBadgeAsCount(uint32(badgeCount.value))
                    badgeIsSet = true
                }
                clearBadge.click.addHandler { _, _ in
                    guard isPackaged else { return }
                    try? BadgeNotificationManager.current.clearBadge()
                }
                // Once a badge has been set, changing the count updates it
                badgeCount.valueChanged.addHandler { sender, _ in
                    guard isPackaged, badgeIsSet else { return }
                    try? BadgeNotificationManager.current.setBadgeAsCount(uint32(sender?.value ?? 0))
                }
                """,
            options: badgeCount,
            wire: { root in
                let setBadgeCount = try root.findName("SetBadgeCount") as! Button
                let clearBadge = try root.findName("ClearBadge") as! Button

                var badgeIsSet = false
                setBadgeCount.click.addHandler { _, _ in
                    guard isPackaged else { return }
                    try? BadgeNotificationManager.current.setBadgeAsCount(uint32(badgeCount.value))
                    badgeIsSet = true
                }
                clearBadge.click.addHandler { _, _ in
                    guard isPackaged else { return }
                    try? BadgeNotificationManager.current.clearBadge()
                }
                badgeCount.valueChanged.addHandler { sender, _ in
                    guard isPackaged, badgeIsSet else { return }
                    try? BadgeNotificationManager.current.setBadgeAsCount(uint32(sender?.value ?? 0))
                }
            })
    }

    private static func glyph() -> ControlExample {
        let glyphsCombo = ComboBox()
        glyphsCombo.header = "BadgeNotificationGlyph"
        glyphsCombo.width = 160
        glyphsCombo.itemsSource = items(glyphs.map(\.name))
        glyphsCombo.selectedIndex = 1

        return ControlExample(
            header: tr("Setting badge notifications with Glyph"),
            xaml: """
                <StackPanel Spacing="8">
                    <Button
                        Name="SetBadgeGlyph"
                        Content="Set badge glyph"
                        Width="160"/>
                    <Button
                        Name="ClearBadge"
                        Content="Clear badge"
                        Width="160"/>
                </StackPanel>
                """,
            swift: """
                let root = try XamlReader.load(xaml) as! StackPanel
                let setBadgeGlyph = try root.findName("SetBadgeGlyph") as! Button
                let clearBadge = try root.findName("ClearBadge") as! Button

                // Upstream binds the values of the BadgeNotificationGlyph enum by name; a C enum has no cases to iterate
                let glyphs: [(name: String, glyph: BadgeNotificationGlyph)] = [
                    ("None", .none), ("Activity", .activity), ("Alarm", .alarm), ("Alert", .alert), ("Attention", .attention),
                    ("Available", .available), ("Away", .away), ("Busy", .busy), ("Error", .error), ("NewMessage", .newMessage),
                    ("Paused", .paused), ("Playing", .playing), ("Unavailable", .unavailable),
                ]
                let glyphsCombo = ComboBox()
                glyphsCombo.header = "BadgeNotificationGlyph"
                glyphsCombo.width = 160
                glyphsCombo.itemsSource = items(glyphs.map(\\.name))
                glyphsCombo.selectedIndex = 1  // Activity

                // Badge notifications require package identity; unpackaged, the buttons do nothing
                var badgeIsSet = false
                setBadgeGlyph.click.addHandler { _, _ in
                    guard isPackaged else { return }
                    try? BadgeNotificationManager.current.setBadgeAsGlyph(glyphs[Int(glyphsCombo.selectedIndex)].glyph)
                    badgeIsSet = true
                }
                clearBadge.click.addHandler { _, _ in
                    guard isPackaged else { return }
                    try? BadgeNotificationManager.current.clearBadge()
                }
                // Once a badge has been set, choosing another glyph updates it
                glyphsCombo.selectionChanged.addHandler { sender, _ in
                    guard isPackaged, badgeIsSet else { return }
                    let index = Int((sender as! ComboBox).selectedIndex)
                    try? BadgeNotificationManager.current.setBadgeAsGlyph(glyphs[index].glyph)
                }
                """,
            options: glyphsCombo,
            wire: { root in
                let setBadgeGlyph = try root.findName("SetBadgeGlyph") as! Button
                let clearBadge = try root.findName("ClearBadge") as! Button

                var badgeIsSet = false
                setBadgeGlyph.click.addHandler { _, _ in
                    guard isPackaged else { return }
                    try? BadgeNotificationManager.current.setBadgeAsGlyph(glyphs[Int(glyphsCombo.selectedIndex)].glyph)
                    badgeIsSet = true
                }
                clearBadge.click.addHandler { _, _ in
                    guard isPackaged else { return }
                    try? BadgeNotificationManager.current.clearBadge()
                }
                glyphsCombo.selectionChanged.addHandler { sender, _ in
                    guard isPackaged, badgeIsSet else { return }
                    let index = Int((sender as! ComboBox).selectedIndex)
                    try? BadgeNotificationManager.current.setBadgeAsGlyph(glyphs[index].glyph)
                }
            })
    }

    /// 上游绑定的是 BadgeNotificationGlyph 的全部枚举值（显示为名称），顺序即枚举顺序。
    private static let glyphs: [(name: String, glyph: BadgeNotificationGlyph)] = [
        ("None", .none), ("Activity", .activity), ("Alarm", .alarm), ("Alert", .alert), ("Attention", .attention),
        ("Available", .available), ("Away", .away), ("Busy", .busy), ("Error", .error), ("NewMessage", .newMessage),
        ("Paused", .paused), ("Playing", .playing), ("Unavailable", .unavailable),
    ]

    // 提示文字上游写死为英文，同上游保持英文。
    private static let unpackedXAML = """
        <InfoBar IsOpen="True" IsClosable="False" Severity="Warning"
                 Title="BadgeNotificationManager is not available in unpackaged mode."
                 Message="This API requires the app to be running in packaged mode (MSIX)."/>
        """
}
