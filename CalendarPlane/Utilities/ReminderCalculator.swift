import Foundation

enum ReminderCalculator {
    static func fireDate(for eventStart: Date) -> Date {
        eventStart.addingTimeInterval(-Config.reminderLeadSeconds)
    }

    static func shouldSchedule(event: CalendarEvent, now: Date) -> Date? {
        guard !event.isCancelled else { return nil }
        guard event.startDate > now else { return nil }
        let fire = fireDate(for: event.startDate)
        if fire <= now {
            return now
        }
        return fire
    }
}
