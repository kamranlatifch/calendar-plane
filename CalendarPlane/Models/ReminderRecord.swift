import Foundation

enum DeliveryMode: String, Codable {
    case overlay
    case notification
}

struct ReminderRecord: Equatable, Codable {
    let reminderKey: String
    let fireDate: Date
    var firedAt: Date?
    var deliveryMode: DeliveryMode?
}
