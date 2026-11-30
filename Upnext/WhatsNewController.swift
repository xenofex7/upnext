import AppKit
import SwiftUI

@MainActor
final class WhatsNewController {
    private let settings: AppSettings
    private var window: NSWindow?

    init(settings: AppSettings) {
        self.settings = settings
    }

    func showIfNeeded() {
        guard let current = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String,
              settings.lastSeenVersion != current else { return }
        let releases = Changelog.releases(Changelog.bundled(), after: settings.lastSeenVersion, upTo: current)
        let isFirstLaunch = settings.lastSeenVersion == nil && !settings.hadLaunchedBefore
        guard !releases.isEmpty else {
            settings.lastSeenVersion = current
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
            rootView: WhatsNewView(isFirstLaunch: isFirstLaunch, releases: releases) { [weak self] in self?.close() }
        )
        window.center()
        NotificationCenter.default.addObserver(forName: NSWindow.willCloseNotification, object: window, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self?.settings.lastSeenVersion = current }
        }
        self.window = window
        NSApplication.shared.activate()
        window.makeKeyAndOrderFront(nil)
    }

    private func close() {
        window?.close()
        window = nil
    }
}
