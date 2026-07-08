import SwiftUI

struct MenuBarView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Calendar Plane")
                .font(.headline)
            Text(appState.statusMessage)
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Divider()
            Button("Connect Google Calendar") {
                Task { await appState.connectGoogle() }
            }
            .disabled(appState.isConnected)
            Button("Sync Now") {
                Task { await appState.syncNow() }
            }
            .disabled(!appState.isConnected)
            Button("Test Plane") {
                appState.testPlane()
            }
            Button(appState.isPaused ? "Resume Reminders" : "Pause Reminders") {
                appState.togglePause()
            }
            .disabled(!appState.isConnected)
            Button("Disconnect") {
                appState.disconnectGoogle()
            }
            .disabled(!appState.isConnected)
            Button("Quit") {
                NSApplication.shared.terminate(nil)
            }
        }
        .padding()
        .frame(width: 280)
    }
}
