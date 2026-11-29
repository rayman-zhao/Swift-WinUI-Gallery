import ControlsModule
import RsUI
import WinUI

public final class DateAndTimeModule: @MainActor Module {
    public let id = "dateandtime"

    public init() {
        ControlRegistry.shared.add(
            [
                ControlItem(id: "CalendarDatePicker", tags: ["date picker"], sample: { Grid() }),
                ControlItem(id: "CalendarView", tags: ["date", "month view"], sample: { Grid() }),
                ControlItem(id: "DatePicker", tags: ["date selection"], sample: { Grid() }),
                ControlItem(id: "TimePicker", tags: ["clock", "time selection"], sample: { Grid() }),
            ],
            to: .dateAndTime, table: "DateAndTimeModule")
    }
}
