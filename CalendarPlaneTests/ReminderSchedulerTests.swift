import XCTest
@testable import CalendarPlane

@MainActor
final class ReminderSchedulerTests: XCTestCase {
    func testSchedulesOnlyFutureReminders() {
        let scheduler = ReminderScheduler()
        let now = Date()
        let events = [
            CalendarEvent(
                eventId: "past",
                calendarId: "p",
                title: "Past",
                startDate: now.addingTimeInterval(-30),
                isCancelled: false,
                isAllDay: false,
                recurrenceInstanceId: nil
            ),
            CalendarEvent(
                eventId: "future",
                calendarId: "p",
                title: "Future",
                startDate: now.addingTimeInterval(300),
                isCancelled: false,
                isAllDay: false,
                recurrenceInstanceId: nil
            ),
        ]

        scheduler.reschedule(events: events, now: now)
        XCTAssertEqual(scheduler.pendingCount, 1)
    }

    func testFiresImmediatelyWhenInsideLeadWindow() {
        let scheduler = ReminderScheduler()
        var fired = false
        scheduler.onFire = { _ in fired = true }

        let now = Date()
        let events = [
            CalendarEvent(
                eventId: "soon",
                calendarId: "p",
                title: "Soon",
                startDate: now.addingTimeInterval(60),
                isCancelled: false,
                isAllDay: false,
                recurrenceInstanceId: nil
            ),
        ]

        scheduler.reschedule(events: events, now: now)
        XCTAssertTrue(fired)
        XCTAssertEqual(scheduler.pendingCount, 0)
    }
}
