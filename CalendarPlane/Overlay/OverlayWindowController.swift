import AppKit
import SwiftUI

@MainActor
final class OverlayWindowController {
    private var window: NSWindow?

    @discardableResult
    func show(title: String, timeText: String, duration: TimeInterval = Config.overlayDisplaySeconds) -> Bool {
        guard let screen = NSScreen.main else { return false }

        let hostingView = NSHostingView(
            rootView: PlaneOverlayView(title: title, timeText: timeText)
        )
        hostingView.frame = screen.frame

        let overlayWindow = NSWindow(
            contentRect: screen.frame,
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        overlayWindow.isOpaque = false
        overlayWindow.backgroundColor = .clear
        overlayWindow.level = .screenSaver
        overlayWindow.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle]
        overlayWindow.ignoresMouseEvents = true
        overlayWindow.contentView = hostingView
        overlayWindow.orderFrontRegardless()
        window = overlayWindow

        DispatchQueue.main.asyncAfter(deadline: .now() + duration) { [weak self] in
            self?.dismiss()
        }
        return true
    }

    func dismiss() {
        window?.orderOut(nil)
        window = nil
    }
}
