import XCTest
@testable import CalendarPlane

final class EventFormatterTests: XCTestCase {
    func testOverlayTextFormat() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        let start = calendar.date(from: DateComponents(year: 2026, month: 7, day: 8, hour: 15, minute: 0))!
        let event = CalendarEvent(
            eventId: "1",
            calendarId: "primary",
            title: "Team Standup",
            startDate: start,
            isCancelled: false,
            isAllDay: false,
            recurrenceInstanceId: nil
        )
        let text = EventFormatter.overlayText(for: event, calendar: calendar)
        XCTAssertTrue(text.contains("Team Standup"))
        XCTAssertTrue(text.contains("·"))
    }
}
