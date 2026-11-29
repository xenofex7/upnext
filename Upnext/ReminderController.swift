import AppKit
import SwiftUI

@MainActor
final class ReminderController {
    private var window: NSWindow?

    func show(_ meeting: Meeting) {
        dismiss()
        guard let screen = NSScreen.main else { return }

        let window = ReminderWindow(
            contentRect: screen.frame,
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        window.level = .screenSaver
        window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        window.isOpaque = false
        window.backgroundColor = .clear
        window.contentView = NSHostingView(
            rootView: ReminderView(meeting: meeting) { [weak self] in self?.dismiss() }
        )
        window.setFrame(screen.frame, display: true)
        window.makeKeyAndOrderFront(nil)
        NSApplication.shared.activate()
        self.window = window
    }

    func dismiss() {
        window?.orderOut(nil)
        window = nil
    }
}

private final class ReminderWindow: NSWindow {
    override var canBecomeKey: Bool { true }
}
