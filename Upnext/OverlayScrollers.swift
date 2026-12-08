import AppKit
import SwiftUI

struct OverlayScrollers: NSViewRepresentable {
    func makeNSView(context: Context) -> ProbeView { ProbeView() }
    func updateNSView(_ nsView: ProbeView, context: Context) {}

    final class ProbeView: NSView {
        private var observer: NSObjectProtocol?

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            observer.map(NotificationCenter.default.removeObserver)
            observer = nil
            guard window != nil else { return }
            observer = NotificationCenter.default.addObserver(
                forName: NSScroller.preferredScrollerStyleDidChangeNotification, object: nil, queue: .main
            ) { [weak self] _ in
                MainActor.assumeIsolated { self?.scheduleOverlayStyle() }
            }
            scheduleOverlayStyle()
        }

        private func scheduleOverlayStyle() {
            Task { @MainActor [weak self] in
                guard let root = self?.window?.contentView else { return }
                Self.scrollViews(in: root).forEach { $0.scrollerStyle = .overlay }
            }
        }

        private static func scrollViews(in view: NSView) -> [NSScrollView] {
            let own = (view as? NSScrollView).map { [$0] } ?? []
            return own + view.subviews.flatMap(scrollViews)
        }
    }
}
