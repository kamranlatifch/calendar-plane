import Foundation

enum Config {
    static let googleClientID = "YOUR_CLIENT_ID.apps.googleusercontent.com"
    static let callbackScheme = "com.googleusercontent.apps.YOUR_CLIENT_ID_PREFIX"
    static let redirectURI = "\(callbackScheme):/oauthredirect"
    static let calendarScope = "https://www.googleapis.com/auth/calendar.readonly"
    static let reminderLeadSeconds: TimeInterval = 120
    static let syncWindowHours: TimeInterval = 12 * 3600
    static let syncIntervalSeconds: TimeInterval = 60
    static let overlayAnimationSeconds: TimeInterval = 10
    static let overlayDisplaySeconds: TimeInterval = 11
}
