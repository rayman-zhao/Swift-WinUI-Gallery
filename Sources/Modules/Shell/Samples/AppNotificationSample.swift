import ControlsModule
import RsUI
import UWP
import WinAppSDK
import WinUI
import WindowsFoundation

/// AppNotification 的示例，对应上游 Samples/AppNotification/AppNotificationPage.xaml。通知内容由 AppNotificationBuilder 生成，
/// 上游的示例源码只有 C#；这里演示区是触发按钮，源码页显示 Swift。上游把两条说明 InfoBar 直接放在页面里、示例之前，
/// 这里作为第一个示例块，没有标题。
/// 通知平台要求未打包进程先登记（打包后由包标识登记）；登记在应用启动时做，见 SwiftWinUIGalleryApp。
enum AppNotificationSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            ControlExample(header: "", xaml: introXAML, stretches: true),
            basic(),
            informational(),
            visual(),
            controls(),
            progressBar(),
        ]
    }

    private static func basic() -> ControlExample {
        ControlExample(
            header: tr("Basic notification"),
            xaml: """
                <Button
                    Content="Show notification"/>
                """,
            swift: """
                let show = try XamlReader.load(xaml) as! Button
                show.click.addHandler { _, _ in
                    let notification = try AppNotificationBuilder()
                        .addText("Welcome to WinUI Gallery")
                        .addText("Explore interactive samples and discover the power of modern Windows UI.")
                        .buildNotification()

                    try? AppNotificationManager.default.show(notification)
                }
                """,
            wire: { root in
                let show = root as! Button
                show.click.addHandler { _, _ in
                    let notification = try AppNotificationBuilder()
                        .addText("Welcome to WinUI Gallery")
                        .addText("Explore interactive samples and discover the power of modern Windows UI.")
                        .buildNotification()

                    try? AppNotificationManager.default.show(notification)
                }
            })
    }

    private static func informational() -> ControlExample {
        let soundEventsCombo = ComboBox()
        soundEventsCombo.header = "AppNotificationSoundEvent"
        soundEventsCombo.width = 180
        soundEventsCombo.itemsSource = items(soundEvents.map(\.name))
        soundEventsCombo.selectedIndex = 0
        return ControlExample(
            header: tr("Informational notification with logo and custom audio"),
            xaml: """
                <Button
                    Content="Show informational notification with logo and custom audio"/>
                """,
            swift: """
                let show = try XamlReader.load(xaml) as! Button

                // Upstream binds the values of the AppNotificationSoundEvent enum by name; a C enum has no cases to iterate
                let soundEvents: [(name: String, event: AppNotificationSoundEvent)] = [
                    ("Default", .default), ("IM", .im), ("Reminder", .reminder), ("SMS", .sms), ("Alarm", .alarm), ("Call", .call),
                ]
                let soundEventsCombo = ComboBox()
                soundEventsCombo.header = "AppNotificationSoundEvent"
                soundEventsCombo.width = 180
                soundEventsCombo.itemsSource = items(soundEvents.map(\\.name))
                soundEventsCombo.selectedIndex = 0

                show.click.addHandler { _, _ in
                    // Upstream addresses the logo as ms-appx:///Assets/ControlImages/PersonPicture.png
                    let logo = sampleImageURI("PersonPicture", type: "png")
                    let notification = try AppNotificationBuilder()
                        .addText("Control Highlight: PersonPicture")
                        .addText("Use the PersonPicture control to display user avatars with initials or images.")
                        .setAppLogoOverride(logo, .circle)
                        .setAudioEvent(soundEvents[Int(soundEventsCombo.selectedIndex)].event)
                        .setTimeStamp(try Calendar().getDateTime())
                        .buildNotification()

                    try? AppNotificationManager.default.show(notification)
                }
                """,
            options: soundEventsCombo,
            wire: { root in
                let show = root as! Button
                show.click.addHandler { _, _ in
                    let logo = sampleImageURI("PersonPicture", type: "png")
                    let notification = try AppNotificationBuilder()
                        .addText("Control Highlight: PersonPicture")
                        .addText("Use the PersonPicture control to display user avatars with initials or images.")
                        .setAppLogoOverride(logo, .circle)
                        .setAudioEvent(soundEvents[Int(soundEventsCombo.selectedIndex)].event)
                        .setTimeStamp(try Calendar().getDateTime())
                        .buildNotification()

                    try? AppNotificationManager.default.show(notification)
                }
            })
    }

    private static func visual() -> ControlExample {
        ControlExample(
            header: tr("Visual notification with hero image and attribution"),
            xaml: """
                <Button
                    Content="Show visual notification with hero image and attribution"/>
                """,
            swift: """
                let show = try XamlReader.load(xaml) as! Button
                show.click.addHandler { _, _ in
                    // Upstream addresses the image as ms-appx:///Assets/SampleMedia/LandscapeImage5.jpg
                    let heroImage = sampleImageURI("LandscapeImage5")
                    let notification = try AppNotificationBuilder()
                        .addText("Harbor Scene with Boats")
                        .addText("A quiet harbor with boats gently anchored in view.")
                        .setHeroImage(heroImage)
                        .setAttributionText("WinUI gallery assets")
                        .buildNotification()

                    try? AppNotificationManager.default.show(notification)
                }
                """,
            wire: { root in
                let show = root as! Button
                show.click.addHandler { _, _ in
                    let heroImage = sampleImageURI("LandscapeImage5")
                    let notification = try AppNotificationBuilder()
                        .addText("Harbor Scene with Boats")
                        .addText("A quiet harbor with boats gently anchored in view.")
                        .setHeroImage(heroImage)
                        .setAttributionText("WinUI gallery assets")
                        .buildNotification()

                    try? AppNotificationManager.default.show(notification)
                }
            })
    }

    private static func controls() -> ControlExample {
        ControlExample(
            header: tr("Notification with AppNotification controls"),
            xaml: """
                <Button
                    Content="Show notification with AppNotification controls"/>
                """,
            swift: """
                let show = try XamlReader.load(xaml) as! Button
                show.click.addHandler { _, _ in
                    let notification = try AppNotificationBuilder()
                        .addText("Survey")
                        .addText("Please select your satisfaction level and leave a comment.")
                        .addComboBox(
                            AppNotificationComboBox("satisfaction")
                                .addItem("1", "Very Bad")
                                .addItem("2", "Bad")
                                .addItem("3", "Neutral")
                                .addItem("4", "Good")
                                .addItem("5", "Excellent")
                                .setSelectedItem("3")
                        )
                        .addTextBox("comment", "Leave a comment here...", "")
                        .addButton(AppNotificationButton("Submit").addArgument("action", "submit_survey"))
                        .buildNotification()

                    try? AppNotificationManager.default.show(notification)
                }
                """,
            wire: { root in
                let show = root as! Button
                show.click.addHandler { _, _ in
                    let notification = try AppNotificationBuilder()
                        .addText("Survey")
                        .addText("Please select your satisfaction level and leave a comment.")
                        .addComboBox(
                            AppNotificationComboBox("satisfaction")
                                .addItem("1", "Very Bad")
                                .addItem("2", "Bad")
                                .addItem("3", "Neutral")
                                .addItem("4", "Good")
                                .addItem("5", "Excellent")
                                .setSelectedItem("3")
                        )
                        .addTextBox("comment", "Leave a comment here...", "")
                        .addButton(AppNotificationButton("Submit").addArgument("action", "submit_survey"))
                        .buildNotification()

                    try? AppNotificationManager.default.show(notification)
                }
            })
    }

    private static func progressBar() -> ControlExample {
        ControlExample(
            header: tr("Notification with ProgressBar"),
            xaml: """
                <Button
                    Content="Show notification with progress bar"/>
                """,
            swift: """
                let show = try XamlReader.load(xaml) as! Button
                show.click.addHandler { _, _ in
                    let progressBar = AppNotificationProgressBar()
                    progressBar.title = "Demo Progress"
                    progressBar.value = 0.6  // 60%
                    progressBar.valueStringOverride = "60%"
                    progressBar.status = "In progress..."

                    let notification = try AppNotificationBuilder()
                        .addText("Progress Bar Example")
                        .addText("This is a sample notification showing how to use a progress bar.")
                        .addProgressBar(progressBar)
                        .buildNotification()

                    try? AppNotificationManager.default.show(notification)
                }
                """,
            wire: { root in
                let show = root as! Button
                show.click.addHandler { _, _ in
                    let progressBar = AppNotificationProgressBar()
                    progressBar.title = "Demo Progress"
                    progressBar.value = 0.6  // 60%
                    progressBar.valueStringOverride = "60%"
                    progressBar.status = "In progress..."

                    let notification = try AppNotificationBuilder()
                        .addText("Progress Bar Example")
                        .addText("This is a sample notification showing how to use a progress bar.")
                        .addProgressBar(progressBar)
                        .buildNotification()

                    try? AppNotificationManager.default.show(notification)
                }
            })
    }

    /// 上游绑定的是 AppNotificationSoundEvent 的枚举值（显示为名称）；C 枚举没有 case 可枚举，按上游的顺序列出。
    private static let soundEvents: [(name: String, event: AppNotificationSoundEvent)] = [
        ("Default", .default), ("IM", .im), ("Reminder", .reminder), ("SMS", .sms), ("Alarm", .alarm), ("Call", .call),
    ]

    // 两条 InfoBar 的文字上游写死为英文，同上游保持英文。
    private static let introXAML = """
        <StackPanel Spacing="8">
            <InfoBar IsOpen="True" Severity="Informational" IsIconVisible="True" IsClosable="False">
                <InfoBar.Content>
                    <RichTextBlock Margin="0,12,12,12" IsTextSelectionEnabled="False">
                        <Paragraph>
                            <Run Text="If"/>
                            <Run Text="Do Not Disturb" FontWeight="SemiBold"/>
                            <Run Text="mode is enabled in system settings, these notifications will not appear as toast popups, but they will still be added to the notification center and can be viewed there."/>
                        </Paragraph>
                    </RichTextBlock>
                </InfoBar.Content>
            </InfoBar>
            <InfoBar IsOpen="True" Severity="Warning" Title="App notifications should not be noisy"
                     Message="App notifications are designed to convey timely and relevant information without disrupting the user experience. Excessive use of sound, prolonged durations, or overly attention-seeking visuals can lead to user fatigue and diminish the overall effectiveness of notifications."
                     IsIconVisible="True" IsClosable="False"/>
        </StackPanel>
        """
}
