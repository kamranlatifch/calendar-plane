import Foundation
import UserNotifications

@MainActor
final class NotificationService {
    func requestPermission() async {
        _ = try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])
    }

    func notify(event: CalendarEvent) {
        let content = UNMutableNotificationContent()
        content.title = "Upcoming Event"
        content.body = EventFormatter.overlayText(for: event)
        content.sound = .default

        let request = UNNotificationRequest(identifier: event.reminderKey, content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request)
    }
}
