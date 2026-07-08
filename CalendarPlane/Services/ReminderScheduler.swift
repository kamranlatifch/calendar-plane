import Foundation

@MainActor
final class ReminderScheduler {
    var onFire: ((CalendarEvent) -> Void)?
    private(set) var pendingCount = 0
    private var timers: [String: Timer] = [:]
    private var firedKeys = Set<String>()
    private var eventByKey: [String: CalendarEvent] = [:]
    var isPaused = false

    func reschedule(events: [CalendarEvent], now: Date = Date()) {
        cancelAllTimers()
        pendingCount = 0

        for event in events {
            guard let fireDate = ReminderCalculator.shouldSchedule(event: event, now: now) else { continue }
            guard !firedKeys.contains(event.reminderKey) else { continue }

            eventByKey[event.reminderKey] = event
            let interval = fireDate.timeIntervalSince(now)
            let key = event.reminderKey

            if interval <= 1 {
                fire(key: key)
                continue
            }

            let timer = Timer.scheduledTimer(withTimeInterval: interval, repeats: false) { [weak self] _ in
                Task { @MainActor in
                    self?.fire(key: key)
                }
            }
            RunLoop.main.add(timer, forMode: .common)
            timers[key] = timer
            pendingCount += 1
        }
    }

    func fire(key: String) {
        guard !isPaused else { return }
        guard !firedKeys.contains(key) else { return }
        guard let event = eventByKey[key] else { return }

        firedKeys.insert(key)
        pendingCount = max(0, pendingCount - 1)
        onFire?(event)
    }

    private func cancelAllTimers() {
        timers.values.forEach { $0.invalidate() }
        timers.removeAll()
    }
}
