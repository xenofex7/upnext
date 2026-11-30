import AppKit
import SwiftUI

@MainActor
final class ReminderController {
    private var panels: [NSPanel] = []

    func show(_ meeting: Meeting, template: ReminderTemplate) {
        dismiss()
        panels = NSScreen.screens.map { screen in
            let panel = ReminderPanel(
                contentRect: screen.frame,
                styleMask: [.borderless, .nonactivatingPanel],
                backing: .buffered,
                defer: false
            )
            panel.level = .screenSaver
            panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
            panel.isOpaque = false
            panel.backgroundColor = .clear
            panel.hidesOnDeactivate = false
            panel.sharingType = .none
            panel.contentView = NSHostingView(
                rootView: ReminderView(meeting: meeting, template: template) { [weak self] in self?.dismiss() }
            )
            panel.setFrame(screen.frame, display: true)
            panel.orderFrontRegardless()
            return panel
        }
        let keyScreen = NSScreen.screens.first { NSMouseInRect(NSEvent.mouseLocation, $0.frame, false) }
        let keyPanel = panels.first { $0.screen == keyScreen } ?? panels.first
        keyPanel?.makeKey()
        NSApplication.shared.activate()
    }

    func dismiss() {
        panels.forEach { $0.orderOut(nil) }
        panels = []
    }
}

private final class ReminderPanel: NSPanel {
    override var canBecomeKey: Bool { true }
}
