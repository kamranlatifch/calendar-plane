import Foundation

enum EventFormatter {
    static func overlayTime(for event: CalendarEvent, calendar: Calendar = .current) -> String {
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.timeStyle = .short
        formatter.dateStyle = .none
        return formatter.string(from: event.startDate)
    }

    static func overlayText(for event: CalendarEvent, calendar: Calendar = .current) -> String {
        "\(event.title) · \(overlayTime(for: event, calendar: calendar))"
    }
}
