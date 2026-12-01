import ControlsModule
import RsUI
import WinUI

func tr(_ keyAndValue: String) -> String {
    App.context.tr(keyAndValue, table: "DateAndTimeModule")
}

public final class DateAndTimeModule: @MainActor Module {
    public let id = "dateandtime"

    public init() {
        ControlRegistry.shared.add(
            [
                ControlItem(
                    id: "CalendarDatePicker",
                    tags: ["date picker"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement", "Control"],
                    docs: [
                        (
                            title: "CalendarDatePicker - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.calendardatepicker"
                        ),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/calendar-date-picker"),
                    ],
                    sourcePath: "/CommonStyles/CalendarDatePicker_themeresources.xaml",
                    sampleSource: "Samples/CalendarDatePickerSample.swift",
                    examples: CalendarDatePickerSample.examples
                ),
                ControlItem(
                    id: "CalendarView",
                    tags: ["date", "month view"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement", "Control"],
                    docs: [
                        (
                            title: "CalendarView - API",
                            url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.calendarview"
                        ),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/calendar-view"),
                    ],
                    sourcePath: "/CommonStyles/CalendarView_themeresources.xaml",
                    sampleSource: "Samples/CalendarViewSample.swift",
                    examples: CalendarViewSample.examples
                ),
                ControlItem(
                    id: "DatePicker",
                    tags: ["date selection"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement", "Control"],
                    docs: [
                        (title: "DatePicker - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.datepicker"),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/date-picker"),
                    ],
                    sourcePath: "/CommonStyles/DatePicker_themeresources.xaml",
                    sampleSource: "Samples/DatePickerSample.swift",
                    examples: DatePickerSample.examples
                ),
                ControlItem(
                    id: "TimePicker",
                    tags: ["clock", "time selection"],
                    apiNamespace: "Microsoft.UI.Xaml.Controls",
                    baseClasses: ["Object", "DependencyObject", "UIElement", "FrameworkElement", "Control"],
                    docs: [
                        (title: "TimePicker - API", url: "https://learn.microsoft.com/windows/windows-app-sdk/api/winrt/microsoft.ui.xaml.controls.timepicker"),
                        (title: "Guidelines", url: "https://learn.microsoft.com/windows/apps/develop/ui/controls/time-picker"),
                    ],
                    sourcePath: "/CommonStyles/TimePicker_themeresources.xaml",
                    sampleSource: "Samples/TimePickerSample.swift",
                    examples: TimePickerSample.examples
                ),
            ],
            to: .dateAndTime, table: "DateAndTimeModule")
    }
}
