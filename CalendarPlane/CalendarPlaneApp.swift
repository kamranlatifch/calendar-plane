import SwiftUI

@main
struct CalendarPlaneApp: App {
    @StateObject private var appState = AppState()

    var body: some Scene {
        MenuBarExtra("Calendar Plane", systemImage: "airplane") {
            MenuBarView()
                .environmentObject(appState)
        }
        .menuBarExtraStyle(.window)
    }
}
