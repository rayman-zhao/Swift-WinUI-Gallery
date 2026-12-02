import ControlsModule
import RsUI
import UWP
import WinUI

/// DatePicker 的示例，对应上游 Samples/DatePicker/DatePickerPage.xaml。
/// 日期运算用 Windows.Globalization.Calendar：Foundation 在 Windows 上 TimeZone.current 是 GMT，拿不到系统时区。
enum DatePickerSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            ControlExample(
                header: tr("A simple DatePicker with a header."),
                xaml: """
                    <DatePicker
                        Header="Pick a date"/>
                    """),
            ControlExample(
                header: tr("A DatePicker with day formatted and year hidden."),
                xaml: """
                    <DatePicker
                        Name="Control2"
                        DayFormat="{}{day.integer} ({dayofweek.abbreviated})"
                        YearVisible="False"/>
                    """,
                swift: """
                    let picker = try XamlReader.load(xaml) as! DatePicker
                    let calendar = Calendar()   // Windows.Globalization.Calendar: now, local time
                    try calendar.addMonths(2)
                    picker.date = try calendar.getDateTime()
                    try calendar.addMonths(-2)
                    picker.minYear = try calendar.getDateTime()
                    try calendar.addYears(5)
                    picker.maxYear = try calendar.getDateTime()
                    """,
                wire: { root in
                    let picker = root as! DatePicker
                    let calendar = Calendar()
                    try calendar.addMonths(2)
                    picker.date = try calendar.getDateTime()
                    try calendar.addMonths(-2)
                    picker.minYear = try calendar.getDateTime()
                    try calendar.addYears(5)
                    picker.maxYear = try calendar.getDateTime()
                }),
        ]
    }
}
