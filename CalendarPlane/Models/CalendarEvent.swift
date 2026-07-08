import Foundation

struct CalendarEvent: Identifiable, Equatable, Codable {
    let eventId: String
    let calendarId: String
    let title: String
    let startDate: Date
    let isCancelled: Bool
    let isAllDay: Bool
    let recurrenceInstanceId: String?

    var id: String { reminderKey }

    var reminderKey: String {
        let instance = recurrenceInstanceId ?? "\(Int(startDate.timeIntervalSince1970))"
        return "\(calendarId)|\(eventId)|\(instance)"
    }
}
