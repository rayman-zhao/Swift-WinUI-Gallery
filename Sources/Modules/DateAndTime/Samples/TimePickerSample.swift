import ControlsModule
import RsUI
import UWP
import WinUI
import WindowsFoundation

/// TimePicker 的示例，对应上游 Samples/TimePicker/TimePickerPage.xaml。
enum TimePickerSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            ControlExample(
                header: tr("A simple TimePicker that uses the clock format for the user's region."),
                xaml: #"<TimePicker/>"#),
            ControlExample(
                header: tr("A TimePicker with a header and minute increments specified."),
                xaml: """
                    <TimePicker
                        Header="Arrival time"
                        MinuteIncrement="15"/>
                    """),
            // 上游用 x:Bind 把 SelectedTime 绑到当前时间；XamlReader 里没有绑定，改在 wire 里设置。
            // 时刻的分量取自 Windows.Globalization.Calendar：Foundation 在 Windows 上拿不到系统时区。
            ControlExample(
                header: tr("Use ClockIdentifier to override the regional clock format."),
                xaml: """
                    <StackPanel Spacing="8">
                        <TimePicker Name="TwelveHour" ClockIdentifier="12HourClock" Header="12-hour clock"/>
                        <TimePicker Name="TwentyFourHour" ClockIdentifier="24HourClock" Header="24-hour clock"/>
                    </StackPanel>
                    """,
                swift: #"""
                    let root = try XamlReader.load(xaml) as! StackPanel
                    let clock = Calendar()   // Windows.Globalization.Calendar: now, in the local time zone
                    // A WinRT TimeSpan counts units of 100 ns
                    let seconds = Int64(clock.hour * 60 + clock.minute) * 60
                    let now = TimeSpan(duration: seconds * 10_000_000)
                    let twelveHour = try root.findName("TwelveHour") as! TimePicker
                    let twentyFourHour = try root.findName("TwentyFourHour") as! TimePicker
                    twelveHour.selectedTime = now
                    twentyFourHour.selectedTime = now
                    """#,
                wire: { root in
                    let clock = Calendar()
                    let seconds = Int64(clock.hour * 60 + clock.minute) * 60
                    let now = TimeSpan(duration: seconds * 10_000_000)
                    let twelveHour = try root.findName("TwelveHour") as! TimePicker
                    let twentyFourHour = try root.findName("TwentyFourHour") as! TimePicker
                    twelveHour.selectedTime = now
                    twentyFourHour.selectedTime = now
                }),
        ]
    }
}
