import AppKit
import SwiftUI

@MainActor
final class WhatsNewController {
    private let settings: AppSettings
    private var window: NSWindow?
    private var closeObserver: NSObjectProtocol?

    init(settings: AppSettings) {
        self.settings = settings
    }

    func showIfNeeded() {
        guard let current = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String,
              settings.lastSeenVersion != current else { return }
        let releases = Changelog.releases(Changelog.bundled(), after: settings.lastSeenVersion, upTo: current)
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
            rootView: WhatsNewView(releases: releases) { [weak self] in self?.window?.close() }
        )
        window.center()
        closeObserver = NotificationCenter.default.addObserver(forName: NSWindow.willCloseNotification, object: window, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self?.finish(seen: current) }
        }
        self.window = window
        NSApplication.shared.activate()
        window.makeKeyAndOrderFront(nil)
    }

    private func finish(seen version: String) {
        closeObserver.map(NotificationCenter.default.removeObserver)
        closeObserver = nil
        window = nil
        settings.lastSeenVersion = version
    }
}
