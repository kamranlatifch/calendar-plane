import Foundation

struct GoogleCalendarService {
    let authManager: AuthManager

    func fetchUpcomingEvents(now: Date = Date()) async throws -> [CalendarEvent] {
        let token = try await authManager.validAccessToken()
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        let timeMin = formatter.string(from: now)
        let timeMax = formatter.string(from: now.addingTimeInterval(Config.syncWindowHours))

        var components = URLComponents(string: "https://www.googleapis.com/calendar/v3/calendars/primary/events")!
        components.queryItems = [
            URLQueryItem(name: "timeMin", value: timeMin),
            URLQueryItem(name: "timeMax", value: timeMax),
            URLQueryItem(name: "singleEvents", value: "true"),
            URLQueryItem(name: "orderBy", value: "startTime"),
            URLQueryItem(name: "maxResults", value: "50"),
        ]

        var request = URLRequest(url: components.url!)
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }
        guard httpResponse.statusCode == 200 else {
            let body = String(data: data, encoding: .utf8) ?? ""
            throw CalendarAPIError.httpStatus(httpResponse.statusCode, body)
        }
        return try parseEvents(from: data)
    }

    private enum CalendarAPIError: LocalizedError {
        case httpStatus(Int, String)

        var errorDescription: String? {
            switch self {
            case .httpStatus(let code, let body):
                return "Calendar API error \(code): \(body)"
            }
        }
    }

    private func parseEvents(from data: Data) throws -> [CalendarEvent] {
        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        let items = json?["items"] as? [[String: Any]] ?? []

        let iso = ISO8601DateFormatter()
        iso.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        let fallbackISO = ISO8601DateFormatter()

        return items.compactMap { item -> CalendarEvent? in
            guard let id = item["id"] as? String else { return nil }
            let status = item["status"] as? String ?? "confirmed"
            let summary = item["summary"] as? String ?? "(No title)"
            let startObject = item["start"] as? [String: Any]
            let isAllDay = startObject?["date"] != nil

            let startDate: Date?
            if let dateTime = startObject?["dateTime"] as? String {
                startDate = iso.date(from: dateTime) ?? fallbackISO.date(from: dateTime)
            } else if let dateOnly = startObject?["date"] as? String {
                startDate = fallbackISO.date(from: dateOnly + "T00:00:00Z")
            } else {
                startDate = nil
            }

            guard let startDate else { return nil }
            return CalendarEvent(
                eventId: id,
                calendarId: "primary",
                title: summary,
                startDate: startDate,
                isCancelled: status == "cancelled",
                isAllDay: isAllDay,
                recurrenceInstanceId: item["recurringEventId"] as? String
            )
        }
    }
}
