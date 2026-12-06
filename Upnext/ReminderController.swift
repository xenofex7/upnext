import AppKit
import SwiftUI

@MainActor
final class ReminderController {
    static let revealDuration = 0.3
    private static let hideDuration = 0.2
    private var panels: [NSPanel] = []
    private var queue = ReminderQueue()
    private var snoozes: [String: Task<Void, Never>] = [:]
    var scheduledMeetings: () -> [Meeting] = { [] }
    var maySurface: () -> Bool = { true }

    func show(_ meeting: Meeting, template: ReminderTemplate) {
        guard queue.offer(.init(meeting: meeting, template: template), now: Date()) else { return }
        closePanels()
        present(meeting, template: template)
    }

    func dismiss() {
        closePanels()
        guard let next = queue.advance(scheduled: scheduledMeetings(), now: Date()) else { return }
        present(next.meeting, template: next.template)
    }

    func dismissAll() {
        snoozes.values.forEach { $0.cancel() }
        snoozes = [:]
        queue.clear()
        closePanels()
    }

    func snooze(_ meeting: Meeting, template: ReminderTemplate, for delay: Duration) {
        dismiss()
        snoozes[meeting.id]?.cancel()
        snoozes[meeting.id] = Task { [weak self] in
            try? await Task.sleep(for: delay)
            guard !Task.isCancelled, let self else { return }
            snoozes[meeting.id] = nil
            guard maySurface(), let current = MeetingSchedule.stillDue(meeting, in: scheduledMeetings(), now: Date()) else { return }
            show(current, template: template)
        }
    }

    private func present(_ meeting: Meeting, template: ReminderTemplate) {
        let backgroundImage = template.backgroundImages.randomElement()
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
                rootView: ReminderView(
                    meeting: meeting,
                    template: template,
                    backgroundImage: backgroundImage,
                    onSnooze: { [weak self] delay in self?.snooze(meeting, template: template, for: delay) },
                    onDismiss: { [weak self] in self?.dismiss() }
                )
            )
            panel.setFrame(screen.frame, display: true)
            panel.alphaValue = 0
            panel.orderFrontRegardless()
            return panel
        }
        guard !panels.isEmpty else {
            queue.clear()
            return
        }
        let keyScreen = NSScreen.screens.first { NSMouseInRect(NSEvent.mouseLocation, $0.frame, false) }
        let keyPanel = panels.first { $0.screen == keyScreen } ?? panels.first
        keyPanel?.makeKey()
        NSApplication.shared.activate()
        animate(panels, to: 1, duration: Self.revealDuration)
    }

    private func closePanels() {
        let closing = panels
        panels = []
        animate(closing, to: 0, duration: Self.hideDuration) {
            closing.forEach { $0.orderOut(nil) }
        }
    }

    private func animate(_ panels: [NSPanel], to alpha: CGFloat, duration: TimeInterval, completion: (@MainActor () -> Void)? = nil) {
        guard !panels.isEmpty else { return }
        NSAnimationContext.runAnimationGroup { context in
            context.duration = duration
            context.timingFunction = CAMediaTimingFunction(name: alpha > 0 ? .easeOut : .easeIn)
            panels.forEach { $0.animator().alphaValue = alpha }
        } completionHandler: {
            MainActor.assumeIsolated { completion?() }
        }
    }
}

private final class ReminderPanel: NSPanel {
    override var canBecomeKey: Bool { true }
}
