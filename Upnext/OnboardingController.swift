import AppKit
import SwiftUI

@MainActor
final class OnboardingController {
    var onFinish: () -> Void = {}
    private let settings: AppSettings
    private let store: CalendarStore
    private let reminder: ReminderController
    private let notifier: MeetingNotifier
    private var window: NSWindow?
    private var closeObserver: NSObjectProtocol?

    init(settings: AppSettings, store: CalendarStore, reminder: ReminderController, notifier: MeetingNotifier) {
        self.settings = settings
        self.store = store
        self.reminder = reminder
        self.notifier = notifier
    }

    func show() {
        if let window {
            NSApplication.shared.activate()
            window.makeKeyAndOrderFront(nil)
            return
        }
        let window = NSWindow(
            contentRect: .zero,
            styleMask: [.titled, .closable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        window.titlebarAppearsTransparent = true
        window.titleVisibility = .hidden
        window.isReleasedWhenClosed = false
        window.contentView = NSHostingView(
            rootView: OnboardingView(
                settings: settings,
                store: store,
                reminder: reminder,
                notifier: notifier
            ) { [weak self] in self?.window?.close() }
        )
        window.center()
        closeObserver = NotificationCenter.default.addObserver(forName: NSWindow.willCloseNotification, object: window, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self?.finish() }
        }
        self.window = window
        NSApplication.shared.activate()
        window.makeKeyAndOrderFront(nil)
    }

    private func finish() {
        closeObserver.map(NotificationCenter.default.removeObserver)
        closeObserver = nil
        window = nil
        settings.lastSeenVersion = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String
        onFinish()
    }
}
