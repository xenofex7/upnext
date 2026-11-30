import AppKit
import SwiftUI

struct MenuBarWindowAnchor: NSViewRepresentable {
    func makeNSView(context: Context) -> AnchorView { AnchorView() }
    func updateNSView(_ nsView: AnchorView, context: Context) {}

    final class AnchorView: NSView {
        private var observers: [NSObjectProtocol] = []

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            observers.forEach(NotificationCenter.default.removeObserver)
            observers = []
            guard let window else { return }
            let names: [Notification.Name] = [NSWindow.didResizeNotification, NSWindow.didBecomeKeyNotification]
            observers = names.map { name in
                NotificationCenter.default.addObserver(forName: name, object: window, queue: .main) { [weak window] _ in
                    MainActor.assumeIsolated { window.map(Self.fitBelowMenuBar) }
                }
            }
            Self.fitBelowMenuBar(window)
        }

        private static func fitBelowMenuBar(_ window: NSWindow) {
            guard let screen = window.screen, let content = window.contentView else { return }
            let height = content.fittingSize.height
            guard height > 0 else { return }
            let top = screen.visibleFrame.maxY
            let frame = NSRect(x: window.frame.minX, y: top - height, width: window.frame.width, height: height)
            guard !NSEqualRects(frame.integral, window.frame.integral) else { return }
            window.setFrame(frame, display: true)
        }
    }
}
