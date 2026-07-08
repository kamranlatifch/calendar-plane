import Foundation

@MainActor
final class AppState: ObservableObject {
    @Published var isConnected = false
    @Published var isPaused = false
    @Published var statusMessage = "Not connected"
    @Published var upcomingEventCount = 0
    @Published var pendingReminderCount = 0

    let authManager = AuthManager()
    private let scheduler = ReminderScheduler()
    private let overlay = OverlayWindowController()
    private let notifications = NotificationService()
    private lazy var calendarService = GoogleCalendarService(authManager: authManager)
    private lazy var coordinator = SyncCoordinator(
        authManager: authManager,
        calendarService: calendarService,
        scheduler: scheduler,
        overlay: overlay,
        notifications: notifications
    )

    init() {
        isConnected = authManager.isAuthenticated
        statusMessage = isConnected ? "Connected" : "Not connected"
        coordinator.onSyncUpdate = { [weak self] eventCount, pending, error in
            Task { @MainActor in
                self?.applySyncUpdate(eventCount: eventCount, pendingReminders: pending, error: error)
            }
        }
        if isConnected {
            coordinator.start()
            Task { await coordinator.syncNow() }
        }
    }

    func connectGoogle() async {
        statusMessage = "Connecting..."
        do {
            try await authManager.signIn()
            await notifications.requestPermission()
            isConnected = true
            statusMessage = "Connected — syncing..."
            coordinator.start()
            await coordinator.syncNow()
        } catch {
            statusMessage = "Connect failed: \(error.localizedDescription)"
        }
    }

    func syncNow() async {
        guard isConnected else { return }
        statusMessage = "Syncing calendar..."
        await coordinator.syncNow()
    }

    func testPlane() {
        _ = overlay.show(title: "Team Standup", timeText: "3:45 PM")
    }

    func disconnectGoogle() {
        coordinator.stop()
        authManager.signOut()
        isConnected = false
        upcomingEventCount = 0
        pendingReminderCount = 0
        statusMessage = "Not connected"
    }

    func togglePause() {
        isPaused.toggle()
        scheduler.isPaused = isPaused
        statusMessage = isPaused ? "Reminders paused" : "Reminders active"
    }

    private func applySyncUpdate(eventCount: Int, pendingReminders: Int, error: String?) {
        upcomingEventCount = eventCount
        pendingReminderCount = pendingReminders
        if let error {
            statusMessage = "Sync failed: \(error)"
            return
        }
        if isPaused {
            statusMessage = "Reminders paused"
            return
        }
        statusMessage = "Watching \(eventCount) events · \(pendingReminders) reminders queued"
    }
}
