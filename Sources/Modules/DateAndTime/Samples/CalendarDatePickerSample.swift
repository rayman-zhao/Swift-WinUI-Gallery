import ControlsModule
import RsUI

/// CalendarDatePicker 的示例，对应上游 Samples/CalendarDatePicker/CalendarDatePickerPage.xaml。
enum CalendarDatePickerSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            ControlExample(
                header: tr("CalendarDatePicker with a header and placeholder text."),
                xaml: """
                    <CalendarDatePicker
                        Header="Calendar"
                        PlaceholderText="Pick a date"/>
                    """)
        ]
    }
}
