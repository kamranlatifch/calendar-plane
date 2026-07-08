import AppKit
import Foundation

@MainActor
final class SyncCoordinator {
    private let authManager: AuthManager
    private let calendarService: GoogleCalendarService
    private let scheduler: ReminderScheduler
    private let overlay: OverlayWindowController
    private let notifications: NotificationService

    private var syncTask: Task<Void, Never>?
    private var backoffSeconds: TimeInterval = 5
    private var wakeObserver: NSObjectProtocol?
    var onSyncUpdate: ((Int, Int, String?) -> Void)?

    init(
        authManager: AuthManager,
        calendarService: GoogleCalendarService,
        scheduler: ReminderScheduler,
        overlay: OverlayWindowController,
        notifications: NotificationService
    ) {
        self.authManager = authManager
        self.calendarService = calendarService
        self.scheduler = scheduler
        self.overlay = overlay
        self.notifications = notifications

        scheduler.onFire = { [weak self] event in
            self?.deliverReminder(for: event)
        }

        wakeObserver = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didWakeNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { await self?.syncNow() }
        }
    }

    deinit {
        if let wakeObserver {
            NSWorkspace.shared.notificationCenter.removeObserver(wakeObserver)
        }
    }

    func start() {
        syncTask?.cancel()
        syncTask = Task { [weak self] in
            guard let self else { return }
            while !Task.isCancelled {
                await self.syncNow()
                try? await Task.sleep(nanoseconds: UInt64(Config.syncIntervalSeconds * 1_000_000_000))
            }
        }
    }

    func stop() {
        syncTask?.cancel()
        syncTask = nil
    }

    func syncNow() async {
        guard authManager.isAuthenticated else { return }
        do {
            let events = try await calendarService.fetchUpcomingEvents()
            scheduler.reschedule(events: events)
            backoffSeconds = 5
            onSyncUpdate?(events.count, scheduler.pendingCount, nil)
        } catch {
            let message = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
            onSyncUpdate?(0, scheduler.pendingCount, message)
            let delay = backoffSeconds
            backoffSeconds = min(backoffSeconds * 2, 300)
            try? await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
        }
    }

    private func deliverReminder(for event: CalendarEvent) {
        let shown = overlay.show(
            title: event.title,
            timeText: EventFormatter.overlayTime(for: event)
        )
        if !shown {
            notifications.notify(event: event)
        }
    }
}
