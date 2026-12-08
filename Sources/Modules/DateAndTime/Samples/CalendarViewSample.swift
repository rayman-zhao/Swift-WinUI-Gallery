import ControlsModule
import RsUI
import WinUI

/// CalendarView 的示例，对应上游 Samples/CalendarView/CalendarViewPage.xaml：选项栏同上游，
/// 是两个开关加三个下拉框；下拉项是字符串，取值一律走 selectedIndex。
/// Language 和 CalendarIdentifier 是语言、日历两个下拉框的初始项：下拉框在 wire 挂处理器之前就选好了，selectionChanged
/// 不会因初值触发，初值写在示例 XAML 上；上游靠 x:Bind 在加载时送到控件上。
enum CalendarViewSample {
    // 同上游 Helpers/Language/LanguageList.cs 的顺序与拼写。
    private static let languages: [(name: String, code: String)] = [
        ("English", "en"), ("Arabic", "ar"), ("Afrikaans", "af"), ("Albanian", "sq"), ("Amharic", "am"),
        ("Armenian", "hy"), ("Assamese", "as"), ("Azerbaijani", "az"), ("Basque ", "eu"), ("Belarusian", "be"),
        ("Bangla", "bn"), ("Bosnian", "bs"), ("Bulgarian", "bg"), ("Catalan", "ca"), ("Chinese (Simplified)", "zh"),
        ("Croatian", "hr"), ("Czech", "cs"), ("Danish", "da"), ("Dari", "prs"), ("Dutch", "nl"),
        ("Estonian", "et"), ("Filipino", "fil"), ("Finnish", "fi"), ("French ", "fr"), ("Galician", "gl"),
        ("Georgian", "ka"), ("German", "de"), ("Greek", "el"), ("Gujarati", "gu"), ("Hausa", "ha"),
        ("Hebrew", "he"), ("Hindi", "hi"), ("Hungarian", "hu"), ("Icelandic", "is"), ("Indonesian", "id"),
        ("Irish", "ga"), ("isiXhosa", "xh"), ("isiZulu", "zu"), ("Italian", "it"), ("Japanese ", "ja"),
        ("Kannada", "kn"), ("Kazakh", "kk"), ("Khmer", "km"), ("Kinyarwanda", "rw"), ("KiSwahili", "sw"),
        ("Konkani", "kok"), ("Korean", "ko"), ("Lao", "lo"), ("Latvian", "lv"), ("Lithuanian", "lt"),
        ("Luxembourgish", "lb"), ("Macedonian", "mk"), ("Malay", "ms"), ("Malayalam", "ml"), ("Maltese", "mt"),
        ("Maori ", "mi"), ("Marathi", "mr"), ("Nepali", "ne"), ("Norwegian", "nb"), ("Odia", "or"),
        ("Persian", "fa"), ("Polish", "pl"), ("Portuguese", "pt"), ("Punjabi", "pa"), ("Quechua", "quz"),
        ("Romanian", "ro"), ("Russian", "ru"), ("Serbian (Latin)", "sr"), ("Sesotho sa Leboa", "nso"), ("Setswana", "tn"),
        ("Sinhala", "si"), ("Slovak ", "sk"), ("Slovenian", "sl"), ("Spanish", "es"), ("Swedish", "sv"),
        ("Tamil", "ta"), ("Telugu", "te"), ("Thai", "th"), ("Tigrinya", "ti"), ("Turkish", "tr"),
        ("Ukrainian", "uk"), ("Urdu", "ur"), ("Uzbek (Latin)", "uz"), ("Vietnamese", "vi"), ("Welsh", "cy"),
        ("Wolof", "wo"),
    ]

    // Windows.Globalization.CalendarIdentifiers 的值，同上游 CalendarViewPage.xaml.cs 的列表。
    private static let calendarIdentifiers = [
        "GregorianCalendar", "HebrewCalendar", "HijriCalendar", "JapaneseCalendar", "JulianCalendar", "KoreanCalendar",
        "PersianCalendar", "TaiwanCalendar", "ThaiCalendar", "UmAlQuraCalendar",
    ]
    private static let selectionModes: [CalendarViewSelectionMode] = [.none, .single, .multiple]

    static func examples(_ context: WindowContext) -> [ControlExample] {
        let groupLabel = CheckBox()
        groupLabel.content = "IsGroupLabelVisible"
        groupLabel.isChecked = true
        let outOfScope = CheckBox()
        outOfScope.content = "IsOutOfScopeEnabled"
        outOfScope.isChecked = true
        let selectionMode = makeComboBox(header: "SelectionMode", items: ["None", "Single", "Multiple"], index: 1)
        let calendarIdentifier = makeComboBox(header: "CalendarIdentifier", items: calendarIdentifiers, index: 0)
        calendarIdentifier.width = 220
        let language = makeComboBox(header: "Language", items: languages.map(\.name), index: 0)
        language.width = 220

        let options = StackPanel()
        options.margin = Thickness(left: 0, top: -5, right: 0, bottom: 0)
        for control: UIElement in [groupLabel, outOfScope, selectionMode, calendarIdentifier, language] {
            options.children.append(control)
        }
        for combo in [selectionMode, calendarIdentifier, language] {
            combo.margin = Thickness(left: 0, top: 10, right: 0, bottom: 0)
        }

        return [
            ControlExample(
                header: tr("A basic calendar view."),
                xaml: """
                    <CalendarView
                        VerticalAlignment="Top"
                        SelectionMode="Single"
                        IsGroupLabelVisible="True"
                        IsOutOfScopeEnabled="True"
                        Language="en"
                        CalendarIdentifier="GregorianCalendar"/>
                    """,
                swift: #"""
                    let calendar = try XamlReader.load(xaml) as! CalendarView

                    let selectionMode = ComboBox()
                    selectionMode.header = "SelectionMode"
                    for name in ["None", "Single", "Multiple"] {
                        let item = ComboBoxItem()
                        item.content = name
                        selectionMode.items.append(item)
                    }
                    selectionMode.selectedIndex = 1
                    selectionMode.selectionChanged.addHandler { sender, _ in
                        let index = Int((sender as? ComboBox)?.selectedIndex ?? 0)
                        calendar.selectionMode = [CalendarViewSelectionMode.none, .single, .multiple][index]
                    }
                    """#,
                options: options,
                wire: { root in
                    let calendar = root as! CalendarView
                    groupLabel.click.addHandler { _, _ in
                        calendar.isGroupLabelVisible = groupLabel.isChecked == true
                    }
                    outOfScope.click.addHandler { _, _ in
                        calendar.isOutOfScopeEnabled = outOfScope.isChecked == true
                    }
                    selectionMode.selectionChanged.addHandler { sender, _ in
                        let index = Int((sender as? ComboBox)?.selectedIndex ?? 0)
                        calendar.selectionMode = Self.selectionModes[index]
                    }
                    calendarIdentifier.selectionChanged.addHandler { sender, _ in
                        let index = Int((sender as? ComboBox)?.selectedIndex ?? 0)
                        calendar.calendarIdentifier = Self.calendarIdentifiers[index]
                    }
                    language.selectionChanged.addHandler { sender, _ in
                        let index = Int((sender as? ComboBox)?.selectedIndex ?? 0)
                        calendar.language = Self.languages[index].code
                    }
                })
        ]
    }

    private static func makeComboBox(header: String, items: [String], index: Int) -> ComboBox {
        let combo = ComboBox()
        combo.header = header
        for name in items {
            let item = ComboBoxItem()
            item.content = name
            combo.items.append(item)
        }
        combo.selectedIndex = Int32(index)
        return combo
    }
}
