import XCTest
@testable import CalendarPlane

final class ReminderCalculatorTests: XCTestCase {
    func testFireDateIsTwoMinutesBeforeStart() {
        let start = Date(timeIntervalSince1970: 1_700_000_000)
        let fire = ReminderCalculator.fireDate(for: start)
        XCTAssertEqual(fire, start.addingTimeInterval(-120))
    }

    func testSkipsCancelledEvents() {
        let event = CalendarEvent(
            eventId: "1",
            calendarId: "primary",
            title: "X",
            startDate: Date().addingTimeInterval(600),
            isCancelled: true,
            isAllDay: false,
            recurrenceInstanceId: nil
        )
        XCTAssertNil(ReminderCalculator.shouldSchedule(event: event, now: Date()))
    }

    func testSchedulesImmediateReminderWhenInsideLeadWindow() {
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        let event = CalendarEvent(
            eventId: "2",
            calendarId: "primary",
            title: "Soon Event",
            startDate: now.addingTimeInterval(60),
            isCancelled: false,
            isAllDay: false,
            recurrenceInstanceId: nil
        )

        let fireDate = ReminderCalculator.shouldSchedule(event: event, now: now)
        XCTAssertEqual(fireDate, now)
    }
}
