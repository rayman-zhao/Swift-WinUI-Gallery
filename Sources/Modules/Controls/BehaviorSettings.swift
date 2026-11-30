import RsUI
import WinUI

/// 设置页的 Behavior 组，对应上游设置页 "Appearance & behavior" 一节里除主题以外的部分（主题在 RsUI 的外观组里）。
/// 上游这一节只有 Navigation style；导航按钮是我们加的第二项——上游标题栏只有后退，用的是 TitleBar 自带的那个。
func makeBehaviorSettings(context: WindowContext) -> SettingsGroup {
    let clearRecents = makeClearButton(
        "Clear recents", isEnabled: !RecentlyVisited.current.ids.isEmpty,
        confirmTitle: "Clear recently visited samples?",
        confirmMessage: "This will remove all samples from your recent history.", confirmButton: "Clear"
    ) {
        RecentlyVisited.removeAll()
    }
    let removeFavorites = makeClearButton(
        "Remove favorites", isEnabled: !Favorites.current.ids.isEmpty,
        confirmTitle: "Remove all favorites?", confirmMessage: "This will unfavorite all your samples.", confirmButton: "Remove"
    ) {
        Favorites.removeAll()
    }

    let buttons = StackPanel()
    buttons.orientation = .horizontal
    buttons.spacing = 8
    buttons.children.append(clearRecents)
    buttons.children.append(removeFavorites)

    let manageSamples = SettingsCard(
        headerIconGlyph: "\u{E8A9}", header: tr("Manage samples"),
        description: tr("Clear your recent or favorite samples"), content: buttons)
    let style = NavigationSettings.current
    let cards: [UIElement] = [
        makeStyleChoiceCard(
            glyph: "\u{F594}", header: "Navigation style", choices: ["Left", "Top"],
            index: style.orientation == .top ? 1 : 0
        ) { index in
            var style = NavigationSettings.current
            style.orientation = index == 1 ? .top : .left
            applyStyle(style, context)
        },
        makeStyleChoiceCard(
            glyph: "\u{E72B}", header: "Navigation buttons", choices: ["Back", "Back and Forward"],
            index: style.buttons == .backAndForward ? 1 : 0
        ) { index in
            var style = NavigationSettings.current
            style.buttons = index == 1 ? .backAndForward : .back
            applyStyle(style, context)
        },
        makeSoundSettings(context: context), manageSamples,
    ]
    return SettingsGroup(title: tr("Behavior"), cards: cards, isExpandable: false)
}

/// 导航样式的两个下拉卡片：header、选项都是字符串表的 key；选中项变化时回调新的下标。
private func makeStyleChoiceCard(
    glyph: String, header: String, choices: [String], index: Int, onPick: @escaping @MainActor (Int) -> Void
) -> SettingsCard {
    let combo = ComboBox()
    // 与 RsUI 设置页外观组的两个下拉框同尺寸。
    combo.minWidth = 160
    combo.maxWidth = 220
    combo.fontSize = 14
    combo.padding = Thickness(left: 12, top: 6, right: 12, bottom: 6)
    for choice in choices {
        let item = ComboBoxItem()
        item.content = tr(choice)
        combo.items.append(item)
    }
    combo.selectedIndex = Int32(index)
    // ComboBox 无可见文字标签，给 UIA 一个与卡片标题一致的自动化名称。
    try? AutomationProperties.setName(combo, tr(header))
    combo.selectionChanged.addHandler { sender, _ in
        let index = Int((sender as? ComboBox)?.selectedIndex ?? -1)
        guard index >= 0 else { return }
        onPick(index)
    }
    return SettingsCard(headerIconGlyph: glyph, header: tr(header), content: combo)
}

/// 样式只套用到当前窗口；每个窗口构建导航菜单时也会套用保存的值（ControlsModule.navigationViewMenuItems）。
private func applyStyle(_ style: NavigationViewStyle, _ context: WindowContext) {
    NavigationSettings.save(style)
    context.navigationStyle = style
}

/// 上游的 Sound 卡片：ElementSoundPlayer.State 是进程级开关，打开后全部 WinUI 内置控件在交互时自动播放系统音效。
/// 同上游不保存，每次启动都是关闭状态。
private func makeSoundSettings(context: WindowContext) -> SettingsExpander {
    let soundOn = ElementSoundPlayer.state == .on

    let spatialSwitch = ToggleSwitch()
    spatialSwitch.isOn = soundOn && ElementSoundPlayer.spatialAudioMode == .on
    // 上游设置页的 spatialSoundBox_Toggled 判断的是总开关（写反了），这里按其示例页的逻辑：选中即开。
    spatialSwitch.toggled.addHandler { sender, _ in
        ElementSoundPlayer.spatialAudioMode = (sender as? ToggleSwitch)?.isOn == true ? .on : .off
    }

    let learnMore = HyperlinkButton()
    learnMore.content = tr("Learn more about enabling sounds in your app")
    learnMore.click.addHandler { _, _ in
        guard let url = ControlRegistry.shared.item(withID: "Sound")?.url else { return }
        context.open(url)
    }

    let spatialCard = SettingsCard(header: tr("Enable Spatial Audio"), description: learnMore, content: spatialSwitch)
    spatialCard.isEnabled = soundOn

    let soundSwitch = ToggleSwitch()
    soundSwitch.isOn = soundOn
    soundSwitch.toggled.addHandler { sender, _ in
        let on = (sender as? ToggleSwitch)?.isOn == true
        ElementSoundPlayer.state = on ? .on : .off
        spatialCard.isEnabled = on
        if !on {
            spatialSwitch.isOn = false
            ElementSoundPlayer.spatialAudioMode = .off
        }
    }

    return SettingsExpander(
        headerIconGlyph: "\u{EC4F}", header: tr("Sound"), description: tr("Controls provide audible feedback"),
        content: soundSwitch, items: [spatialCard])
}

/// 清除按钮：列表为空时禁用；点击先弹确认对话框，确认后执行 action。参数都是字符串表的 key。
private func makeClearButton(
    _ title: String, isEnabled: Bool, confirmTitle: String, confirmMessage: String, confirmButton: String,
    action: @escaping @MainActor () -> Void
) -> Button {
    let button = Button()
    button.content = tr(title)
    button.minWidth = 120
    button.isEnabled = isEnabled
    button.click.addHandler { sender, _ in
        showConfirmation(
            from: sender, title: tr(confirmTitle), message: tr(confirmMessage), primaryButtonText: tr(confirmButton)
        ) {
            action()
            (sender as? Button)?.isEnabled = false
        }
    }
    return button
}

/// 模块的 settingsGroup() 拿不到 WindowContext，对话框挂到按钮所在的 XamlRoot 上；弹出层不跟随窗口主题，
/// 钉到当前主题（同 WindowContext.showDialog）。
private func showConfirmation(
    from sender: Any?, title: String, message: String, primaryButtonText: String, onPrimary: @escaping @MainActor () -> Void
) {
    guard let xamlRoot = (sender as? FrameworkElement)?.xamlRoot else { return }
    let dialog = ContentDialog()
    dialog.title = title
    dialog.content = message
    dialog.primaryButtonText = primaryButtonText
    dialog.closeButtonText = tr("Cancel")
    dialog.defaultButton = .primary
    dialog.xamlRoot = xamlRoot
    dialog.requestedTheme = App.context.isThemeDark ? .dark : .light
    Task {
        if (try? await dialog.showAsync().get()) == .primary {
            onPrimary()
        }
    }
}
